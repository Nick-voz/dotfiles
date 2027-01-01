#!/usr/bin/env bash
# usage: sp-toggle.sh <id> — flip done; the channel reloads the source after it.
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
"$HOME/.local/bin/sp" toggle "$id" >/dev/null 2>&1
