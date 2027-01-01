#!/usr/bin/env bash
# usage: sp-move.sh <id> — move the task to a project picked in tv sp-projects.
SP="$HOME/.local/bin/sp"
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
reopen() { if [ -t 1 ]; then exec "$HOME/.config/television/scripts/sp-reopen.sh"; fi; exit 0; }
project=$(tv sp-projects 2>/dev/null | cut -f1)
[ -n "$project" ] || reopen
"$SP" edit "$id" --project "$project" >/dev/null 2>&1
reopen
