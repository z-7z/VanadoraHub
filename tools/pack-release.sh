#!/usr/bin/env bash
# Rebuild VanadoraHub-v1.8.2.zip from the CURRENT VanadoraHub/ directory.
#
# The archive is what most users download, but nothing used to regenerate it:
# sync-public.sh only copied whatever zip happened to be on disk. That is how
# the published archive drifted to builds several commits behind the cores it
# shipped beside. sync-public.sh now calls this script before copying, so the
# archive can never be older than the cores again.
#
# Contents match the public release: the VanadoraHub/ tree plus LICENSE.
# ForgeFuscator/ is never included.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ZIP="${ROOT}/VanadoraHub-v1.8.2.zip"
SRC="${ROOT}/VanadoraHub"

[ -d "$SRC" ] || { echo "pack-release: missing $SRC" >&2; exit 1; }

rm -f "$ZIP"

if command -v zip >/dev/null 2>&1; then
  ( cd "$ROOT" && zip -q -r -9 "VanadoraHub-v1.8.2.zip" VanadoraHub -x '*.DS_Store' && zip -q -j "VanadoraHub-v1.8.2.zip" LICENSE )
else
  python3 - "$ZIP" "$ROOT" <<'PY_ZIP'
import os, sys, zipfile

zip_path, root = sys.argv[1], sys.argv[2]
src = os.path.join(root, 'VanadoraHub')
with zipfile.ZipFile(zip_path, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for dirpath, dirnames, filenames in os.walk(src):
        dirnames.sort()
        rel_dir = os.path.relpath(dirpath, root)
        if rel_dir != '.':
            z.write(dirpath, rel_dir.replace(os.sep, '/') + '/')
        for name in sorted(filenames):
            full = os.path.join(dirpath, name)
            z.write(full, os.path.relpath(full, root).replace(os.sep, '/'))
    lic = os.path.join(root, 'LICENSE')
    if os.path.exists(lic):
        z.write(lic, 'LICENSE')
print('wrote', zip_path)
PY_ZIP
fi

# Report what landed, so a stale archive is visible in the sync log.
python3 - "$ZIP" <<'PY_VERIFY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    names = {n.replace('\\', '/'): i.file_size for n, i in ((x, z.getinfo(x)) for x in z.namelist())}
for core in ('Bundle', 'Library', 'Elements', 'Util'):
    key = 'VanadoraHub/%s.lua' % core
    if key in names:
        print('  %-22s %9d B' % (key, names[key]))
PY_VERIFY
echo "pack-release: rebuilt $(basename "$ZIP")"
