#!/usr/bin/env bash
# usage: sp-open.sh <id> — open the task in the Super Productivity window.
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
(trap '' HUP; setsid xdg-open "superproductivity://open-task?id=$id" </dev/null >/dev/null 2>&1 &)
