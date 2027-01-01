#!/usr/bin/env bash
# usage: sp-source-cycle.sh — advance source inbox->today->all->done->inbox, reopen sp.
dir="${XDG_CACHE_HOME:-$HOME/.cache}/tv-sp"
mkdir -p "$dir"
case "$(cat "$dir/source" 2>/dev/null || printf 'inbox')" in
  inbox) next=today ;;
  today) next=all ;;
  all)   next=done ;;
  *)     next=inbox ;;
esac
printf '%s\n' "$next" >"$dir/source"
exec "$HOME/.config/television/scripts/sp-reopen.sh"
