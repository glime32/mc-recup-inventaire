#!/bin/sh
# Needs packaging/appimage/icon.png (or ICON=file). Run from the repository root on x86-64 Linux.
set -e
out=${1:-dist}
icon=${ICON:-packaging/appimage/icon.png}
work=$(mktemp -d)
python=python3.13.17-cp313-cp313-manylinux2014_x86_64.AppImage
curl -fsSL --max-filesize 100M -o "$work/python.AppImage" "https://github.com/niess/python-appimage/releases/download/python3.13/$python"
curl -fsSL --max-filesize 100M -o "$work/tool" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
chmod +x "$work/python.AppImage" "$work/tool"
(cd "$work" && ./python.AppImage --appimage-extract >/dev/null)
app=$work/squashfs-root
rm "$app"/*.desktop "$app"/*.png "$app/.DirIcon"
install -m644 recup_inventaire.py "$app/recup_inventaire.py"
printf '#!/bin/sh\nhere=$(dirname "$(readlink -f "$0")")\nexec "$here/usr/bin/python3" "$here/recup_inventaire.py" "$@"\n' > "$app/AppRun"
chmod +x "$app/AppRun"
cp "$icon" "$app/mc-recup-inventaire.png"
printf '[Desktop Entry]\nType=Application\nName=mc-recup-inventaire\nExec=mc-recup-inventaire\nIcon=mc-recup-inventaire\nCategories=Utility;\nTerminal=true\n' > "$app/mc-recup-inventaire.desktop"
mkdir -p "$out"
ARCH=x86_64 "$work/tool" --appimage-extract-and-run "$app" "$out/mc-recup-inventaire-x86_64.AppImage"
"$out/mc-recup-inventaire-x86_64.AppImage" --appimage-extract-and-run --help
rm -r "$work"
