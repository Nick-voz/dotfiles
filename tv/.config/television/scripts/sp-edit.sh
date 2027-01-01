#!/usr/bin/env bash
# usage: sp-edit.sh <id> — edit title and notes in $EDITOR (input window),
# then write back via sp edit and reopen tv sp.
SP="$HOME/.local/bin/sp"
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
json=$("$SP" show "$id" --json 2>/dev/null) || exit 0
title=$(printf '%s' "$json" | jq -r '.title // ""')
notes=$(printf '%s' "$json" | jq -r '.notes // ""')
file=$(mktemp /tmp/sp-edit.XXXXXX.md)
trap 'rm -f "$file"' EXIT
{
  printf '# Title\n%s\n\n# Notes\n' "$title"
  [ -n "$notes" ] && printf '%s\n' "$notes"
} >"$file"
"${EDITOR:-nvim}" "$file"
new_title=$(awk '
  /^# Title$/ { sect="title"; next }
  /^# Notes$/ { exit }
  sect=="title" && NF { print; exit }
' "$file")
new_notes=$(awk '
  /^# Notes$/ { sect="notes"; next }
  sect=="notes" { print }
' "$file")
if [ -z "${new_title//[[:space:]]/}" ]; then
  printf 'Empty title — nothing changed.\nPress Enter to close...'
  read -r _ || true
  exit 0
fi
if [ "$new_title" != "$title" ] || [ "$new_notes" != "$notes" ]; then
  if ! out=$("$SP" edit "$id" --title "$new_title" --notes "$new_notes" 2>&1); then
    printf '%s\nPress Enter to close...' "${out#sp: }"
    read -r _ || true
    exit 0
  fi
fi
"$HOME/.config/awesome/scripts/menu" --send "$HOME/.config/television/scripts/sp-reopen.sh"
