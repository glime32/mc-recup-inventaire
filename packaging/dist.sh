#!/bin/sh
# Builds the release files in dist/: source archive, wheel, sdist and a Windows zip with Python inside.
# ZIG=/path/to/zig PYEMBED=/path/to/python-*-embed-amd64.zip sh packaging/dist.sh
set -eu
cd "$(dirname "$0")/.."
ZIG=${ZIG:-$(command -v zig)}
: "${PYEMBED:?the Windows embeddable Python zip from python.org}"
v=$(sed -n 's/^version = "\(.*\)"/\1/p' pyproject.toml)
export SOURCE_DATE_EPOCH=0
rm -rf dist build mc_recup_inventaire.egg-info
mkdir -p dist/src/mc-recup-inventaire-$v dist/win/runtime

src=dist/src/mc-recup-inventaire-$v
cp LICENSE README.md README.fr.md pyproject.toml recup_inventaire.py tests.py "$src"/
tar --sort=name --owner=0 --group=0 --numeric-owner --mtime=@0 --mode=u=rwX,go=rX -C dist/src -cf - mc-recup-inventaire-$v | gzip -9n > dist/mc-recup-inventaire-$v.tar.gz

python3 -B -c 'from setuptools import build_meta as b; b.build_wheel("dist"); b.build_sdist("dist")' > /dev/null

python3 -B -m zipfile -e "$PYEMBED" dist/win/runtime
cp recup_inventaire.py dist/win/runtime/
"$ZIG" cc -target x86_64-windows-gnu -mcpu=x86_64 -municode -Os -s -o dist/win/mc-recup-inventaire.exe packaging/windows/launcher.c
rm -f dist/win/mc-recup-inventaire.pdb
cp LICENSE README.md README.fr.md dist/win/
{ printf 'runtime/ is the official Python distribution, its licence is runtime/LICENSE.txt.\nmc-recup-inventaire.exe contains the mingw-w64 runtime.\n\n'
  cat "$(dirname "$ZIG")"/lib/libc/mingw/COPYING; } > dist/win/LICENCES-TIERS.txt
python3 -B - dist/win dist/mc-recup-inventaire-$v-windows-x86_64.zip <<'PY'
import os, sys, zipfile
src, out = sys.argv[1:]
files = sorted(os.path.relpath(os.path.join(d, f), src) for d, _, names in os.walk(src) for f in names)
with zipfile.ZipFile(out, "w") as z:
    for f in files:
        i = zipfile.ZipInfo(f.replace(os.sep, "/"), (1980, 1, 1, 0, 0, 0))
        i.compress_type = zipfile.ZIP_DEFLATED
        i.external_attr = 0o644 << 16
        with open(os.path.join(src, f), "rb") as h:
            z.writestr(i, h.read())
PY
rm -rf build mc_recup_inventaire.egg-info dist/src dist/win
