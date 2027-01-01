#!/usr/bin/env bash
# usage: sp-copy.sh <id> — copy the task (id line + sp show output) to the clipboard.
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
text=$(printf 'id: %s\n\n' "$id"; "$HOME/.local/bin/sp" show "$id" 2>&1)
clipcatctl insert "$text" >/dev/null 2>&1
