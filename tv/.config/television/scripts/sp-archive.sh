#!/usr/bin/env bash
# usage: sp-archive.sh <id> — archive the task; the channel reloads the source after it.
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
"$HOME/.local/bin/sp" archive "$id" >/dev/null 2>&1
