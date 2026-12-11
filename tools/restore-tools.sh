#!/usr/bin/env bash
# Restore the build toolchain.
#
# Why this exists: the sandbox resets and /tmp is wiped between sessions. Every
# time that happened the Luau binaries and the darklua bridge had to be rebuilt
# from scratch -- about two minutes of compiling plus a few minutes of
# rediscovering that GitHub's release assets (objects.githubusercontent.com) are
# blocked here while codeload.github.com is not. This script encodes the working
# path so it is one command, not an investigation.
#
# What it installs into ForgeFuscator/.tools/ (the path tools.js looks at):
#   luau, luau-compile   built from luau-lang/luau source, tag configurable
#   darklua              a shim over darklua-wasm (npm), which is the real Rust
#                        engine compiled to WebAssembly
#
# Usage:  bash Tmp/tools/restore-tools.sh [luau-tag]
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TAG="${1:-0.749}"
DEST="$ROOT/ForgeFuscator/.tools"
BUILD="$ROOT/Tmp/.build"

echo "== restoring toolchain (Luau $TAG, darklua via wasm) =="
mkdir -p "$DEST" "$BUILD"

# ── Luau ────────────────────────────────────────────────────────────────────
# The release ZIPs live on objects.githubusercontent.com, which this sandbox
# cannot reach (curl exit 35, SSL). codeload serves the source tarball fine, and
# the project carries a plain Makefile, so building from source is the reliable
# route here. It takes ~90 s with make -j.
if [ ! -x "$BUILD/luau-$TAG/luau" ]; then
  echo "-- fetching luau $TAG source"
  curl -sL "https://codeload.github.com/luau-lang/luau/tar.gz/refs/tags/$TAG" -o "$BUILD/luau.tgz" || {
    echo "!! download failed"; exit 1; }
  tar xzf "$BUILD/luau.tgz" -C "$BUILD"
  echo "-- building (about 90s)"
  ( cd "$BUILD/luau-$TAG" && make -j"$(nproc)" config=release luau luau-compile > /dev/null 2>&1 ) || {
    echo "!! build failed"; exit 1; }
fi
ln -sfn "$BUILD/luau-$TAG/luau" "$DEST/luau"
ln -sfn "$BUILD/luau-$TAG/luau-compile" "$DEST/luau-compile"
echo "-- luau ok"

# ── darklua ─────────────────────────────────────────────────────────────────
# The native release binary is also on the blocked host, and there is no Rust
# toolchain here to build it. darklua-wasm on npm is the same engine, so the
# shim below reproduces `darklua process <in> <out> --config <json>` exactly.
if [ ! -d "$BUILD/dlw/node_modules/darklua-wasm" ]; then
  echo "-- installing darklua-wasm from npm"
  mkdir -p "$BUILD/dlw"
  ( cd "$BUILD/dlw" && npm init -y > /dev/null 2>&1 && npm install darklua-wasm > /dev/null 2>&1 ) || {
    echo "!! npm install failed"; exit 1; }
fi

cat > "$DEST/darklua" <<SHIM
#!/usr/bin/env node
// darklua process <in> <out> --config <json>, backed by darklua-wasm.
const fs = require('node:fs');
const path = require('node:path');
const [, , cmd, input, output, , cfgPath] = process.argv;
if (cmd !== 'process' || !input || !output || !cfgPath) {
  console.error('usage: darklua process <in> <out> --config <json>');
  process.exit(2);
}
const { process_code } = require(path.join('$BUILD', 'dlw/node_modules/darklua-wasm/darklua_wasm.js'));
const cfg = JSON.parse(fs.readFileSync(cfgPath, 'utf8'));
const code = fs.readFileSync(input, 'utf8');
let out;
try { out = process_code(code, cfg); }
catch (e) { console.error(String(e && e.message ? e.message : e)); process.exit(1); }
fs.writeFileSync(output, out, 'utf8');
SHIM
chmod +x "$DEST/darklua"
echo "-- darklua ok"

# ── smoke test ──────────────────────────────────────────────────────────────
echo "== smoke test =="
"$DEST/luau" -h 2>&1 | head -1
printf 'local x=1 print(x)\n' > "$BUILD/smoke.luau"
"$DEST/darklua" process "$BUILD/smoke.luau" "$BUILD/smoke.out.luau" --config "$ROOT/ForgeFuscator/.darklua.json" \
  && echo "-- darklua output: $(cat "$BUILD/smoke.out.luau")"

echo
echo "Done. Build with:  node tools/build-cores.js"
