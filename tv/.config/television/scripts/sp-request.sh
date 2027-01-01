#!/usr/bin/env bash
# usage: sp-request.sh edit <id> — queue the input-window prompt for a real task
# (placeholder rows empty/error are ignored so no window flashes).
action=${1:-} id=${2:-}
case "$id" in ''|empty|error) exit 0 ;; esac
case "$action" in
  edit) script=sp-edit.sh ;;
  *) exit 0 ;;
esac
exec "$HOME/.config/awesome/scripts/menu" --class input --send \
  "$HOME/.config/television/scripts/$script $id"
