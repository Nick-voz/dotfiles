#!/usr/bin/env bash
# usage: sp-tag-add.sh <id> — add a tag picked in tv sp-tags.
SP="$HOME/.local/bin/sp"
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
reopen() { if [ -t 1 ]; then exec "$HOME/.config/television/scripts/sp-reopen.sh"; fi; exit 0; }
tag=$(tv sp-tags 2>/dev/null | cut -f1)
[ -n "$tag" ] || reopen
"$SP" edit "$id" --add-tag "$tag" >/dev/null 2>&1
reopen
