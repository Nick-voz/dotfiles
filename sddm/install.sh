#!/usr/bin/env bash
set -euo pipefail

SHPATH=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
THEMES_DIR=${THEMES_DIR:-/usr/share/sddm/themes}
SRC="$SHPATH/theme"
DST="$THEMES_DIR/silent"

if [[ ! -f "$SRC/Main.qml" ]]; then
    echo "Theme source not found: $SRC" >&2
    exit 1
fi

sudo mkdir -p "$DST"
sudo cp -rf "$SRC"/. "$DST"/

echo "Installed SilentSDDM from $SRC into $DST"
echo "Test with: $DST/test.sh"
echo "A running SDDM greeter picks up changes after sddm is restarted."
