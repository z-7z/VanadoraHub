#!/usr/bin/env bash
# One-command build + verify.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT" || exit 1
[ -x ForgeFuscator/.tools/luau ] || { echo "tools missing -- run Tmp/tools/restore-tools.sh first"; exit 2; }
echo "== build =="
node tools/build-cores.js ${BUILD_FLAGS:-} || exit 1
echo
echo "== run under a Roblox-shaped harness =="
node Tmp/harness/run-core.js
echo
echo "== package =="
bash tools/pack-release.sh
