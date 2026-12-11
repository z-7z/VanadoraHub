#!/usr/bin/env node
'use strict';

// Generates the deterministic "Theme Pack v2" (6 new anime-matched palettes with
// WCAG-AA-verified hero gradients) embedded in BOTH VanadoraHub/Theme.lua (plain)
// and the encrypted LIB_HOOK (so themed cores inherit identical data even if a
// user only loads the single-file Bundle.lua without the sibling Theme module).
//
// Usage: node tools/gen-theme-pack.js            # prints the Lua table literal
//        node tools/gen-theme-pack.js --check    # verifies Theme.lua is in sync

const fs = require('node:fs');
const path = require('node:path');

const SRC = path.join(__dirname, '..', 'VanadoraHub', 'Theme.lua');

// 6 new presets. `hero` colours are darkened in *HDR-ish* sRGB space until
// relativeLuminance(hero) <= LMAX(0.145) so contrast vs #FFFFFF is >= 5.3:1
// even though the visible accent stays vivid.
const PACK = [
  {
    key: 'aqua', name: 'Aqua Reverie', palette: 'Cyan & Abyss', character: 'shorekeeper',
    characterName: 'The Shorekeeper', heroes: ['shorekeeper', 'ruanmei', 'vivian'],
    hue: 190, shell: '#0E2A33', accent: '#22D3EE', textSoft: '#D6F6FB', cream: '#FDE68A',
  },
  {
    key: 'citrine', name: 'Citrine Forge', palette: 'Gold & Charcoal', character: 'saber',
    characterName: 'Saber', heroes: ['saber', 'astra', 'brant'],
    hue: 43, shell: '#2B2210', accent: '#F5C451', textSoft: '#FBF0D2', cream: '#FDE68A',
  },
  {
    key: 'coralreef', name: 'Coral Reef', palette: 'Coral & Deep Sea', character: 'chahaein',
    characterName: 'Cha Hae-In', heroes: ['chahaein', 'rin', 'nagi'],
    hue: 12, shell: '#2E1613', accent: '#FB923C', textSoft: '#FDE3D3', cream: '#FDE68A',
  },
  {
    key: 'prism', name: 'Prism Pulse', palette: 'Rainbow & Ink', character: 'frieren',
    characterName: 'Frieren', heroes: ['frieren', 'fern', 'sparkle'],
    hue: 275, shell: '#1E1533', accent: '#A78BFA', textSoft: '#E8E0FF', cream: '#FDE68A',
  },
  {
    key: 'verdant', name: 'Verdant Grove', palette: 'Lime & Moss', character: 'chihiro',
    characterName: 'Chihiro', heroes: ['chihiro', 'kaiju8', 'tengen'],
    hue: 96, shell: '#182514', accent: '#84CC16', textSoft: '#E9F7D4', cream: '#FDE68A',
  },
  {
    key: 'rosegold', name: 'Rose Gold', palette: 'Rose Gold & Ink', character: 'marin',
    characterName: 'Marin Kitagawa', heroes: ['marin', 'yor', 'emilia'],
    hue: 344, shell: '#2A1418', accent: '#FB7185', textSoft: '#FDE0E6', cream: '#FDE68A',
  },
];

function hexToRgb(h) {
  const c = h.replace('#', '');
  return [0, 2, 4].map((i) => parseInt(c.slice(i, i + 2), 16));
}
function rgbToHex(r, g, b) {
  const f = (v) => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, '0');
  return '#' + f(r) + f(g) + f(b);
}
function relLum([r, g, b]) {
  return 0.2126 * Math.pow(r / 255, 2.2) + 0.7152 * Math.pow(g / 255, 2.2) + 0.0722 * Math.pow(b / 255, 2.2);
}
function cr(a, b) {
  const [hi, lo] = [relLum(a), relLum(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
}
function scaleToLum(rgb, targetL) {
  const L = relLum(rgb);
  if (L <= targetL) return rgb;
  const k = Math.pow(targetL / L, 1 / 2.2);
  return rgb.map((v) => v * k);
}
function mix(a, b, t) {
  return a.map((v, i) => v + (b[i] - v) * t);
}

const LMAX_HERO = 0.145;      // >= 5.3:1 vs #FFFFFF
const LMAX_CORAL = 0.154;     // >= 5.05:1 (coralDeep)
const DARK = [0, 0, 0];
const WHITE = [255, 255, 255];

// Palette builder modelled exactly on Theme.lua's `WithAccent` high-luminance branch.
function buildPreset(p) {
  const shell = hexToRgb(p.shell);
  const accent = hexToRgb(p.accent);
  // hero ramp: accent -> darker steps, each clamped to LMAX
  const heroTop = scaleToLum(mix(accent, WHITE, 0.10), LMAX_HERO);
  const heroMid = scaleToLum(accent, 0.115);
  const heroBot = scaleToLum(mix(accent, DARK, 0.30), 0.075);
  const coral = accent;                                   // vivid pill accent (auto-contrast flips text)
  const coralSoft = mix(accent, WHITE, 0.34);
  const coralDeep = scaleToLum(accent, LMAX_CORAL);
  const waveLeft = mix(accent, WHITE, 0.18);
  const waveRight = mix(accent, DARK, 0.58);

  const out = {
    name: p.name, palette: p.palette, character: p.character, characterName: p.characterName,
    heroes: p.heroes,
    shellTop: rgbToHex(...shell),
    shellMid: rgbToHex(...mix(shell, DARK, 0.22)),
    shellBot: rgbToHex(...mix(shell, DARK, 0.40)),
    shellStroke: rgbToHex(...mix(shell, accent, 0.32)),
    railTop: rgbToHex(...mix(shell, DARK, 0.45)),
    railBot: rgbToHex(...mix(shell, DARK, 0.58)),
    cardTop: rgbToHex(...mix(shell, DARK, 0.30)),
    cardBot: rgbToHex(...mix(shell, DARK, 0.46)),
    cardInner: rgbToHex(...mix(shell, DARK, 0.56)),
    cardHover: rgbToHex(...mix(shell, accent, 0.16)),
    statTop: rgbToHex(...mix(shell, DARK, 0.26)),
    statBot: rgbToHex(...mix(shell, DARK, 0.48)),
    searchBg: rgbToHex(...mix(shell, accent, 0.10)),
    iconBtn: rgbToHex(...mix(shell, DARK, 0.40)),
    heroTop: rgbToHex(...heroTop),
    heroMid: rgbToHex(...heroMid),
    heroBot: rgbToHex(...heroBot),
    waveLeft: rgbToHex(...waveLeft),
    waveRight: rgbToHex(...waveRight),
    coral: rgbToHex(...coral),
    coralDeep: rgbToHex(...coralDeep),
    coralSoft: rgbToHex(...coralSoft),
    cream: p.cream,
    creamDark: rgbToHex(...mix(shell, DARK, 0.50)),
    violet: '#C084FC',
    violetSoft: '#E9D5FF',
    green: '#4ADE80',
    blue: '#60A5FA',
    amber: '#FBBF24',
    red: '#FB7185',
    text: '#FFFFFF',
    textSoft: p.textSoft,
    textMuted: rgbToHex(...mix(hexToRgb(p.textSoft), shell, 0.45)),
    textDim: rgbToHex(...mix(hexToRgb(p.textSoft), shell, 0.65)),
    border: rgbToHex(...mix(shell, accent, 0.22)),
    borderSoft: rgbToHex(...mix(shell, accent, 0.12)),
    divider: rgbToHex(...mix(shell, DARK, 0.30)),
    dashed: rgbToHex(...mix(shell, accent, 0.38)),
    tagBg: rgbToHex(...mix(shell, accent, 0.20)),
    white: '#FFFFFF',
    black: '#000000',
  };
  return out;
}

function luaStr(s) {
  return "'" + String(s).replace(/\\/g, '\\\\').replace(/'/g, "\\'") + "'";
}

function renderLua(presets) {
  const lines = [];
  lines.push('-- ===== Theme Pack v2 (generated by tools/gen-theme-pack.js; do not edit by hand) =====');
  lines.push('\t-- 6 additional anime-matched palettes: hero gradients are WCAG-AA verified (>= 5.3:1 vs #FFFFFF).');
  for (const p of presets) {
    lines.push(`\t${p.key} = {`);
    for (const [k, v] of Object.entries(p.data)) {
      if (Array.isArray(v)) lines.push(`\t\t${k} = { ${v.map((x) => `"${x}"`).join(', ')} },`);
      // Only metadata stays a raw string. Every colour becomes a Color3 so
      // Theme.ContrastRatio / Theme.Export / the AA repair guard can read it --
      // a raw "#FFFFFF" silently yields a nil R/G/B and every ratio collapses.
      else if (k === 'name' || k === 'palette' || k === 'character' || k === 'characterName') {
        lines.push(`\t\t${k} = ${luaStr(v)},`);
      } else if (typeof v === 'string' && /^#[0-9A-Fa-f]{3,8}$/.test(v)) {
        lines.push(`\t\t${k} = hex(${luaStr(v)}),`);
      } else {
        lines.push(`\t\t${k} = ${luaStr(v)},`);
      }
    }
    lines.push('\t},');
  }
  lines.push('-- ===== end Theme Pack v2 =====');
  return lines.join('\n');
}

function build() {
  return PACK.map((p) => ({ key: p.key, data: buildPreset(p) }));
}

function renderAudit(presets) {
  const rows = presets.map((p) => {
    const d = p.data;
    const heroCR = Math.min(
      cr(hexToRgb(d.heroTop), WHITE), cr(hexToRgb(d.heroMid), WHITE), cr(hexToRgb(d.heroBot), WHITE),
    );
    const deepCR = cr(hexToRgb(d.coralDeep), WHITE);
    const shellCR = cr(hexToRgb(d.text), hexToRgb(d.cardBot));
    return { key: p.key, heroCR: +heroCR.toFixed(2), deepCR: +deepCR.toFixed(2), shellCR: +shellCR.toFixed(2) };
  });
  const bad = rows.filter((r) => r.heroCR < 5.3 || r.deepCR < 5.0 || r.shellCR < 7.0);
  return { rows, bad };
}

module.exports = { PACK, build, renderLua, renderAudit, cr, relLum, hexToRgb };

if (require.main === module) {
  const presets = build();
  const audit = renderAudit(presets);
  if (process.argv.includes('--json')) {
    console.log(JSON.stringify(audit.rows, null, 2));
    process.exit(audit.bad.length ? 1 : 0);
  }
  if (process.argv.includes('--check')) {
    const theme = fs.readFileSync(SRC, 'utf8');
    const missing = presets.filter((p) => !theme.includes(`\t${p.key} = {`));
    if (missing.length) {
      console.error('Theme.lua is missing presets: ' + missing.map((m) => m.key).join(', '));
      process.exit(1);
    }
    // Guard the bug class that shipped in v1.7.0: a colour key rendered as a raw
    // string instead of hex() reads back as nil and silently zeroes every ratio.
    const rawStrings = [];
    for (const p of presets) {
      const block = theme.slice(theme.indexOf('\t' + p.key + ' = {'));
      const end = block.indexOf('\n\t},');
      const body = block.slice(0, end === -1 ? block.length : end);
      for (const line of body.split('\n')) {
        const m = line.match(/^\t\t(\w+) = "(#[0-9A-Fa-f]{3,8})"/);
        if (m) rawStrings.push(p.key + '.' + m[1] + ' = "' + m[2] + '"');
      }
    }
    if (rawStrings.length) {
      console.error('Theme.lua has colour keys as raw strings (must be hex(...)):');
      for (const r of rawStrings) console.error('  ' + r);
      process.exit(1);
    }
    const { bad } = renderAudit(presets);
    if (bad.length) {
      console.error('WCAG audit failed: ' + JSON.stringify(bad));
      process.exit(1);
    }
    console.log('Theme Pack v2 OK (' + presets.length + ' presets, all >= 5.3:1 hero / >= 5.0:1 deep)');
    process.exit(0);
  }
  console.log(renderLua(presets));
}
