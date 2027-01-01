#!/usr/bin/env bash
# usage: sp-request.sh edit <id> — queue the input-window prompt for a real task
# (placeholder rows empty/error are ignored so no window flashes). Skips when an
# sp-edit.sh session is already running: otherwise every press queues another
# sp-edit request that reopens the editor right after the current one exits.
action=${1:-} id=${2:-}
case "$id" in ''|empty|error) exit 0 ;; esac
case "$action" in
  edit) script=sp-edit.sh ;;
  *) exit 0 ;;
esac
pgrep -f 'sp-edit\.sh' >/dev/null && exit 0
exec "$HOME/.config/awesome/scripts/menu" --class input --send \
  "$HOME/.config/television/scripts/$script $id"
