#!/usr/bin/env bash
# usage: sp-preview.sh <id> — preview a task (sp show).
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
"$HOME/.local/bin/sp" show "$id" 2>&1
