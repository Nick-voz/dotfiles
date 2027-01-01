#!/usr/bin/env bash
set -euo pipefail

SHPATH=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
THEMES_DIR=${THEMES_DIR:-/usr/share/sddm/themes}
FONTS_DIR=${FONTS_DIR:-/usr/share/fonts}
SRC="$SHPATH/theme"
DST="$THEMES_DIR/silent"

if [[ ! -f "$SRC/Main.qml" ]]; then
    echo "Theme source not found: $SRC" >&2
    exit 1
fi

sudo mkdir -p "$DST"
sudo cp -rf "$SRC"/. "$DST"/

sudo mkdir -p "$FONTS_DIR/redhat" "$FONTS_DIR/redhat-vf"
sudo cp -r "$SRC/fonts/redhat/." "$FONTS_DIR/redhat/"
sudo cp -r "$SRC/fonts/redhat-vf/." "$FONTS_DIR/redhat-vf/"
sudo chown -R root:root "$FONTS_DIR/redhat" "$FONTS_DIR/redhat-vf"
sudo fc-cache -f "$FONTS_DIR/redhat" "$FONTS_DIR/redhat-vf"

echo "Installed SilentSDDM from $SRC into $DST"
echo "Installed RedHat fonts into $FONTS_DIR/{redhat,redhat-vf}"
echo "Test with: $DST/test.sh"
echo "A running SDDM greeter picks up changes after sddm is restarted."
