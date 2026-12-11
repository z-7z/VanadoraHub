#!/usr/bin/env node
'use strict';

// Rebuild the four protected VanadoraHub cores from plain sources in `src/`.
//
// Two build modes:
//   (default)          obfuscate() the plain source, then append the v1.8.0
//                      runtime hook when the core carries an export table.
//   --from-v32         re-encrypt a `[v3.2]` core with reencryptToV52() (the
//                      historical path used by tools/reencrypt-cores.js).
//
//   node tools/build-cores.js                 # all four cores
//   node tools/build-cores.js Elements        # just one
//   node tools/build-cores.js --protection maximum
//
// The obfuscator needs two external tools. Both are resolved through the
// ForgeFuscator tool layer, which honours environment overrides:
//
//   LUAU_COMPILE   path to `luau-compile`  (official Luau build)
//   DARKLUA        path to `darklua`       (source transformer)
//
// `npm run setup` inside ForgeFuscator/ installs pinned builds of both when the
// release assets are reachable. When they are not, point the env vars at any
// working build — the output only depends on the Luau version being compatible.

const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.join(__dirname, '..');
const SRC_DIR = path.join(ROOT, 'src');
const OUT_DIR = path.join(ROOT, 'VanadoraHub');

const CORES = ['Util', 'Elements', 'Library', 'Bundle'];

const PROTECTIONS = new Set([
  'fast', 'balanced', 'max', 'roblox', 'executor', 'safe', 'maximum', 'fortress', 'v33',
]);

// Three strength tiers, as requested.
// fortress leaves six guards off. All six are cheap on the client (measured:
// +1.7% bytes, no measurable load cost on Util.lua) and each one closes a real
// gap: per-chunk integrity headers, dumper traps, the executor logger probe,
// coroutine isolation and a randomised VM.
const GUARDS = {
  antiTamper: true,
  antiDumper: true,
  dumperGuard: true,
  antiLogger: true,
  coroutineIsolate: true,
  randomVM: true,
  shardCount: 16,
  shardDecoys: 6,
};

const LEVELS = {
  1: { protection: 'fortress', cipherRounds: 10, quadrupleEncryption: false, ...GUARDS },
  2: { protection: 'fortress', cipherRounds: 11, quadrupleEncryption: true, ...GUARDS },
  3: { protection: 'fortress', cipherRounds: 16, quadrupleEncryption: true, ...GUARDS },
};

function parseArgs(argv) {
  const out = { targets: [], protection: 'executor', level: null, hideVm: false };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--level' || a === '-l') {
      const n = parseInt(argv[++i], 10);
      if (!LEVELS[n]) { console.error('build-cores: --level must be 1, 2 or 3'); process.exit(1); }
      out.level = n;
    } else if (a === '--hide-vm') {
      out.hideVm = true;
    } else if (a === '--no-hide-vm') {
      out.hideVm = false;
    } else if (a === '--protection' || a === '-p') {
      out.protection = argv[++i];
    } else if (a.startsWith('--protection=')) {
      out.protection = a.slice('--protection='.length);
    } else if (!a.startsWith('-')) {
      out.targets.push(a);
    }
  }
  if (!PROTECTIONS.has(out.protection)) {
    throw new Error(
      'unknown protection "' + out.protection + '" (valid: ' + [...PROTECTIONS].join(', ') + ')'
    );
  }
  return out;
}

// Rewrite the module's final `return X` so the hook runs between building the
// export table and handing it back:
//
//   return X            ->  local _vh_r = X  <hook(_vh_r)>  return _vh_r
//
// Wrapping the hook in pcall keeps a missing Theme table from breaking a core.
function injectHook(source, hookLua, name) {
  const lines = source.split('\n');
  let idx = -1;
  for (let i = lines.length - 1; i >= 0; i--) {
    if (/^return\s+[A-Za-z_][A-Za-z0-9_.]*\s*$/.test(lines[i])) {
      idx = i;
      break;
    }
  }
  if (idx === -1) {
    throw new Error(name + ': no top-level `return <name>` found to attach the hook to');
  }
  const ret = lines[idx].trim().replace(/^return\s+/, '');
  const patched = [
    'local _vh_r = ' + ret,
    'pcall(' + hookLua + ', _vh_r)',
    'return _vh_r',
  ];
  return lines.slice(0, idx).concat(patched, lines.slice(idx + 1)).join('\n');
}

function main() {
  const { targets, protection, level, hideVm } = parseArgs(process.argv.slice(2));
  const wanted = targets.length ? targets : CORES;
  for (const name of wanted) {
    if (!CORES.includes(name)) {
      throw new Error('unknown core "' + name + '" (valid: ' + CORES.join(', ') + ')');
    }
  }

  const { obfuscate } = require('../ForgeFuscator/index');

  // The runtime hook patches the module export table after the core returns.
  // Util/Library/Bundle ship one; Elements has no standalone export table.
  const HOOKED = new Set(['Util', 'Library', 'Bundle']);
  const hookFactory = require('./vh-hook');

  const report = [];
  for (const name of wanted) {
    const srcPath = path.join(SRC_DIR, name + '.lua');
    if (!fs.existsSync(srcPath)) {
      throw new Error('missing plain source: ' + path.relative(ROOT, srcPath));
    }
    let source = fs.readFileSync(srcPath, 'utf8');

    // Cores that own an export table receive the v1.8.0 runtime layer (Theme API
    // v2, Pack v2 presets, profile/chrome helpers). The hook is injected *inside*
    // the source, before obfuscation, so every preset name and hex string it
    // carries lands in the encrypted string pool instead of shipping readable.
    if (HOOKED.has(name)) {
      source = injectHook(source, hookFactory.buildHook(), name);
    }

    const t0 = Date.now();
    const obfOptions = level
      ? { ...LEVELS[level] }
      : { protection };
    if (level) delete obfOptions.label;
    // --hide-vm: ship the VM as an authenticated encrypted chunk instead of an
    // inline function body. The preset leaves hideVM off because the historical
    // path demanded a host `loadstring`; the current engine chunk is also
    // loadable without one, and the fallback path stays intact, so this is
    // opt-in rather than a default flip. Verified under a host with no
    // loadstring, getfenv, setfenv or debug (see Tmp/docs/FINDINGS.md).
    if (hideVm) obfOptions.hideVM = true;
    const code = obfuscate(source, obfOptions);
    const ms = Date.now() - t0;

    const payload = code;
    const outPath = path.join(OUT_DIR, name + '.lua');
    fs.writeFileSync(outPath, payload, 'utf8');
    report.push({
      name, bytes: Buffer.byteLength(payload, 'utf8'), ms,
      source: source.length, hooked: HOOKED.has(name),
    });

    // The banner is a real statement now, not a comment: `do local F={...} end;`
    // carrying the release label. Check for the label, not for an engine number
    // that intentionally no longer matches it.
    if (!code.includes('[[ForgeFuscator]]')) {
      throw new Error(name + ': protected output is missing the ForgeFuscator banner');
    }
    if (!HOOKED.has(name) && code.includes('\n')) {
      throw new Error(name + ': protected output is not a single line');
    }
  }

  for (const r of report) {
    console.log(
      r.name.padEnd(10) +
      String(r.bytes).padStart(9) + ' B' +
      String(r.ms).padStart(7) + ' ms' +
      '   from ' + String(r.source).padStart(7) + ' B' +
      (r.hooked ? '   +hook' : '')
    );
  }
  console.log('total      ' + String(report.reduce((n, r) => n + r.bytes, 0)).padStart(9) + ' B');
}

if (require.main === module) {
  try {
    main();
  } catch (e) {
    console.error('build-cores: ' + e.message);
    process.exit(1);
  }
}

module.exports = { CORES, parseArgs };
