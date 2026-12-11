#!/usr/bin/env bash
# Full verification. Run before every release.
#
# Each check exists because something got past a different one:
#   verify-crypto   the build seals with node:crypto, the runtime opens with
#                   Luau; a disagreement looks exactly like tampering
#   audit-probes    a probe that accuses a clean host traps every real executor
#   run-core        a core that parses but hangs or needs a missing global
#   v7 suite        the structural invariants the obfuscator promises
#
# Usage:  bash Tmp/tools/verify-all.sh
#         bash Tmp/tools/verify-all.sh --quick    (skip the build)
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT" || exit 1

fail=0
step() {
  printf '\n=== %s ===\n' "$1"
}

[ -x ForgeFuscator/.tools/luau ] || { echo "tools missing -- run Tmp/tools/restore-tools.sh"; exit 2; }

step "crypto primitives vs Node and the RFCs"
node Tmp/harness/verify-crypto.js || fail=1

step "anti-tamper probes vs host shapes"
node Tmp/harness/audit-probes.js || fail=1

if [ "${1:-}" != "--quick" ]; then
  step "build"
  node tools/build-cores.js || fail=1
fi

step "artifacts under a restricted host"
node Tmp/harness/run-core.js || fail=1

step "compile check"
for f in Util Elements Library Bundle; do
  printf '%-9s ' "$f"
  if ForgeFuscator/.tools/luau-compile --binary "VanadoraHub/$f.lua" >/dev/null 2>&1; then
    echo "compile OK"
  else
    echo "COMPILE FAIL"
    fail=1
  fi
done

step "watermark"
want='do local F={n=[[ForgeFuscator]],v=[[6.0-beta]]}'
for f in Util Elements Library Bundle; do
  got=$(head -c ${#want} "VanadoraHub/$f.lua")
  if [ "$got" = "$want" ]; then
    printf '%-9s verbatim\n' "$f"
  else
    printf '%-9s WRONG: %s\n' "$f" "$got"
    fail=1
  fi
done

step "vanadora hub"
node Tmp/tools/build-vanadora.js >/dev/null || fail=1
node Tmp/harness/run-vanadora.js > /tmp/vh-run.txt 2>&1
if grep -q '^RUN OK' /tmp/vh-run.txt && \
   grep -q '^bridgeErrors=0$' /tmp/vh-run.txt && \
   ! grep -q '=false$' /tmp/vh-run.txt; then
  echo "hub OK ($(grep -c '^check .*=true$' /tmp/vh-run.txt) checks)"
else
  echo "HUB FAIL"
  grep -E '^(RUN|check|ERR|STDERR)' /tmp/vh-run.txt | head -12
  fail=1
fi

step "structural suite"
( cd ForgeFuscator/tests && node --test v7-forge-vm.test.js 2>&1 | grep -E '^# (pass|fail)' ) || fail=1

printf '\n'
if [ "$fail" -ne 0 ]; then
  echo "VERIFY FAILED"
  exit 1
fi
echo "all checks passed"
