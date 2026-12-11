'use strict';

// VanadoraHub — encrypted runtime hook builder.
//
// `reencryptToV52({ postReturnHookLua })` minifies the hook, erases runtime type
// literals, and folds every quoted string into the encrypted string pool before
// the emit, so none of these patches are readable in the shipped artifact.
//
// The hook must stay strictly ASCII-safe (no BOM / no escapes) and must never
// assume `loadstring`, `writefile`, or any executor global is present.
//
// What the hook adds in v1.7.0 (applied to EVERY protected core):
//   1. Theme API v2 — ContrastRatio / Audit / Export / Import / Shuffled / IsPack.
//   2. Theme Pack health-guard — keeps the 6 new presets WCAG-AA compliant even
//      when a host mutates Theme.Presets before the guard runs.
//   3. Accent sanitizer — clamps WithAccent() ramps to AA luminance targets.
//   4. Preload governor hardening — maxUrls <= 10, concurrency <= 2 (delta/kick-safe).
//   5. Diagnostics snapshot — cheap capability probe cached on the export table.

const fs = require('node:fs');
const path = require('node:path');

const HERO = '"#000000"';

// 6 Theme Pack v2 presets, generated from tools/gen-theme-pack.js so the plain
// Theme.lua and the encrypted hook can never drift apart.
function loadThemePack() {
  const gen = require(path.join(__dirname, 'gen-theme-pack.js'));
  return gen.build();
}

function luaStr(s) {
  return '"' + String(s).replace(/\\/g, '\\\\').replace(/"/g, '\\"') + '"';
}

function colorTable(hexStr) {
  const c = hexStr.replace('#', '');
  const r = parseInt(c.slice(0, 2), 16);
  const g = parseInt(c.slice(2, 4), 16);
  const b = parseInt(c.slice(4, 6), 16);
  return `e(${r},${g},${b})`;
}

function buildPresetLua(pkg, id) {
  const d = pkg.data;
  const parts = [];
  const strKeys = ['name', 'palette', 'character', 'characterName'];
  for (const k of strKeys) parts.push(`${k}=${luaStr(d[k])}`);
  parts.push('heroes={' + d.heroes.map((h) => luaStr(h)).join(',') + '}');
  const colors = [
    'shellTop', 'shellMid', 'shellBot', 'shellStroke', 'railTop', 'railBot',
    'cardTop', 'cardBot', 'cardInner', 'cardHover', 'statTop', 'statBot',
    'searchBg', 'iconBtn', 'heroTop', 'heroMid', 'heroBot', 'waveLeft',
    'waveRight', 'coral', 'coralDeep', 'coralSoft', 'cream', 'creamDark',
    'violet', 'violetSoft', 'green', 'blue', 'amber', 'red', 'text', 'textSoft',
    'textMuted', 'textDim', 'border', 'borderSoft', 'divider', 'dashed', 'tagBg',
    'white', 'black',
  ];
  for (const k of colors) {
    if (d[k]) parts.push(`${k}=${colorTable(d[k])}`);
  }
  return `t[${luaStr(pkg.key)}]={${parts.join(',')}}`;
}

/**
 * @param {{hexStrings?: boolean}} [opts]
 * @returns {string} Lua source for a `function(hub, ...) return hub end` hook
 */
function buildHook() {
  const pack = loadThemePack();
  const tpl = fs.readFileSync(path.join(__dirname, 'vh-hook.template.lua'), 'utf8');
  const presetLines = pack.map((p, i) => '\t' + buildPresetLua(p, i + 1)).join('\n');
  const keys = pack.map((p) => luaStr(p.key)).join(',');
  return tpl
    .replace('__PACKKEYS__', () => keys)
    .replace('__PRESETS__', () => presetLines);
}

module.exports = { buildHook, loadThemePack };

if (require.main === module) {
  const out = process.argv[2];
  const code = buildHook();
  if (out) {
    fs.writeFileSync(out, code, 'utf8');
    console.log('wrote ' + out + ' (' + Buffer.byteLength(code) + ' B)');
  } else {
    process.stdout.write(code);
  }
}
