#!/usr/bin/env node
'use strict';

// VanadoraHub v1.7.0 — re-encrypt the [v3.2] clean cores with ForgeFuscator v5.2.
//
//   node tools/reencrypt-cores.js            # rebuild all 4 cores
//   node tools/reencrypt-cores.js Bundle     # rebuild selected cores
//
// Sources come from the pristine `[v3.2]` backup directory (/tmp/vh_v32_bak by
// default, override with VH_V32_DIR) so repeated runs are idempotent and never
// double-wrap an already encrypted core.

const fs = require('node:fs');
const path = require('node:path');

const { reencryptToV52 } = require('../ForgeFuscator/index');
const { buildHook } = require('./vh-hook');

const ROOT = path.join(__dirname, '..');
const SRC_DIR = process.env.VH_V32_DIR || '/tmp/vh_v32_bak';
const OUT_DIR = path.join(ROOT, 'VanadoraHub');

// Only the modules that ship a full standalone export table need the hook.
const CORES = {
  Util: { minBlobLen: 500, decoyMethodCount: 42, hook: true },
  Elements: { minBlobLen: 500, decoyMethodCount: 46, hook: false },
  Library: { minBlobLen: 500, decoyMethodCount: 46, hook: true },
  Bundle: { minBlobLen: 500, decoyMethodCount: 46, hook: true },
};

function main() {
  const wanted = process.argv.slice(2).filter((a) => !a.startsWith('-'));
  const targets = wanted.length ? wanted : Object.keys(CORES);
  const hook = buildHook();
  const report = [];
  for (const name of targets) {
    const cfg = CORES[name];
    if (!cfg) throw new Error('unknown core: ' + name);
    const srcPath = path.join(SRC_DIR, name + '.lua');
    const source = fs.readFileSync(srcPath, 'latin1');
    const t0 = Date.now();
    const result = reencryptToV52(source, {
      minBlobLen: cfg.minBlobLen,
      decoyMethodCount: cfg.decoyMethodCount,
      rounds: 6,
      cooperativeYield: true,
      enableHoneypots: true,
      postReturnHookLua: cfg.hook ? hook : undefined,
    });
    const out = result.code;
    // Guard: never ship a core that still exposes the v3.2 loader or the hook source.
    const leaks = {
      v32Tail: /LUAU-VM:3/.test(out),
      // Only *string literals* must vanish; identifier names like `Extras.PackKeys`
      // are plain Lua syntax and cannot be encrypted by construction.
      hookSource: out.includes('Aqua Reverie') || out.includes('Citrine Forge') ||
        out.includes('Coral Reef') || out.includes('Prism Pulse') ||
        out.includes('Verdant Grove') || out.includes('Rose Gold') ||
        out.includes('#000000'),
      arrays: (out.match(/\{(?:\s*(?:0x[0-9a-fA-F]+|\d+)\s*,){11,}\s*(?:0x[0-9a-fA-F]+|\d+)\s*\}/g) || []).length,
      escapes: (out.match(/\\(?:[0-9]+|x[0-9a-fA-F]{2})/g) || []).length,
    };
    if (leaks.v32Tail || leaks.hookSource || leaks.arrays || leaks.escapes) {
      throw new Error(`${name}: leak guard failed ${JSON.stringify(leaks)}`);
    }
    fs.writeFileSync(path.join(OUT_DIR, name + '.lua'), out, 'latin1');
    report.push({
      name,
      bytes: Buffer.byteLength(out),
      ms: Date.now() - t0,
      shards: result.stats.totalShards,
      decoys: result.stats.decoyBlobs,
      checks: result.stats.antiTamperChecks,
      hook: !!cfg.hook,
      entries: result.stats.tableEntries,
      encoded: result.encoded ? undefined : undefined,
      totalDecoyShards: result.stats.totalDecoyShards,
    });
  }
  let total = 0;
  for (const r of report) {
    total += r.bytes;
    console.log(
      `${r.name.padEnd(9)} ${String(r.bytes).padStart(9)} B  ${String(r.ms).padStart(6)} ms  ` +
        `shards=${r.shards}+${r.totalDecoyShards}d  AT=${r.checks}  entries=${r.entries}  hook=${r.hook}`
    );
  }
  console.log('total'.padEnd(9) + ' ' + String(total).padStart(9) + ' B');
}

if (require.main === module) main();
module.exports = { CORES };
