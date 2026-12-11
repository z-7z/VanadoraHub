#!/usr/bin/env bash
# Luau-only protection tests.
#
# Every case is valid Luau and must compile with luau-compile before it is
# sealed. A case that fails to compile is a test bug, not a protection result,
# so the script stops and says so instead of reporting a false pass.
set -uo pipefail
export LUAU_COMPILE="${LUAU_COMPILE:-/tmp/luau-0.744/luau-compile}"
export DARKLUA="${DARKLUA:-/tmp/fakedarklua/darklua}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LUAU_RUN="${LUAU_RUN:-/tmp/luau-0.744/luau}"
LUAU_COMPILE_BIN="${LUAU_COMPILE:-/tmp/luau-0.744/luau-compile}"
PASS=0; FAIL=0

check() {
  local name="$1" file="$2"
  if "$LUAU_COMPILE_BIN" --binary "$file" >/dev/null 2>&1; then
    printf '  %-28s source compiles\n' "$name"
  else
    printf '  %-28s SOURCE FAILS TO COMPILE\n' "$name"; FAIL=$((FAIL+1)); return
  fi
  for L in 1 2 3; do
    node -e "
const {obfuscate}=require('$ROOT/ForgeFuscator/index.js');
const fs=require('node:fs');
const LV={1:{protection:'fortress',cipherRounds:10,quadrupleEncryption:false},
          2:{protection:'fortress',cipherRounds:11,quadrupleEncryption:true},
          3:{protection:'fortress',cipherRounds:16,quadrupleEncryption:true}};
const L=$L;
const out=obfuscate(fs.readFileSync('$file','utf8'),LV[L]);
fs.writeFileSync('/tmp/__pt_'+L+'.lua',out,'utf8');
" 2>/dev/null || { printf '  %-28s L%s SEAL FAILED\n' "$name" "$L"; FAIL=$((FAIL+1)); continue; }
    "$LUAU_COMPILE_BIN" --binary /tmp/__pt_$L.lua >/dev/null 2>&1 \
      && { printf '  %-28s L%s sealed+compiles\n' "$name" "$L"; PASS=$((PASS+1)); } \
      || { printf '  %-28s L%s FAILS TO COMPILE\n' "$name" "$L"; FAIL=$((FAIL+1)); }
  done
}

URL_CASES=$(cd "$ROOT/tests" && ls *.lua 2>/dev/null)
[ -z "$URL_CASES" ] && { echo "no cases found"; exit 1; }

for c in $URL_CASES; do
  check "${c%.lua}" "$ROOT/tests/$c"
done

echo
echo "passed: $PASS   failed: $FAIL"
[ "$FAIL" -eq 0 ] || exit 1
