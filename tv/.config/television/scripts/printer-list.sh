#!/usr/bin/env bash
# usage: printer-list.sh — rows for tv printer channel ("key<TAB>display").
# The list is the active CUPS queue only; print/maintenance operations live
# in the channel's ctrl-x actions (see printer.toml).
set -u
QUEUE="L130-Series"
export LC_ALL=C

jobs=$(lpstat -o "$QUEUE" 2>/dev/null || true)

if [ -z "$jobs" ]; then
  printf 'empty:\tОчередь пуста\n'
  exit 0
fi

while read -r id user size _rest; do
  [ -n "${id:-}" ] || continue
  human_size=$(numfmt --to=iec -- "${size:-0}" 2>/dev/null || printf '%s' "${size:-}")
  printf 'job:%s\tЗадание %s  %s\n' "$id" "$id" "$human_size"
done <<<"$jobs"
