#!/usr/bin/env bash
# usage: sp-add.sh — prompt for a title and add it to the Inbox (input window).
SP="$HOME/.local/bin/sp"
printf 'New task:\n'
IFS= read -er title || exit 0
[ -n "${title//[[:space:]]/}" ] || exit 0
if ! out=$("$SP" add --plain --project INBOX_PROJECT "$title" 2>&1); then
  printf '%s\nPress Enter to close...' "${out#sp: }"
  read -r _ || true
  exit 0
fi
"$HOME/.config/awesome/scripts/menu" --send "$HOME/.config/television/scripts/sp-reopen.sh"
