// Generates samples/Sample-L{1,2,3}.lua from the CURRENT obfuscator.
//
// Reads the same LEVELS table tools/build-cores.js uses, so the samples cannot
// drift from the build.
const path = require('node:path');
const fs = require('node:fs');
const ROOT = path.resolve(__dirname, '..');
const { obfuscate } = require(path.join(ROOT, 'ForgeFuscator', 'index.js'));

const LEVELS = {
  1: { protection: 'fortress', cipherRounds: 10, quadrupleEncryption: false },
  2: { protection: 'fortress', cipherRounds: 11, quadrupleEncryption: true },
  3: { protection: 'fortress', cipherRounds: 16, quadrupleEncryption: true },
};

const src = fs.readFileSync(path.join(__dirname, '_source.lua'), 'utf8');

for (const [L, cfg] of Object.entries(LEVELS)) {
  const out = obfuscate(src, cfg);
  fs.writeFileSync(path.join(__dirname, 'Sample-L' + L + '.lua'), out, 'utf8');
  console.log('L' + L + '  ' + Buffer.byteLength(out) + ' B');
}
