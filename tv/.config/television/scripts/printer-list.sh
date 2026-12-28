#!/usr/bin/env bash
# usage: printer-list.sh — rows for tv printer channel ("key<TAB>display").
set -u
QUEUE="L130-Series"
export LC_ALL=C

state=$(lpstat -p "$QUEUE" 2>/dev/null || true)
if printf '%s\n' "$state" | grep -q 'disabled'; then
  toggle_label='Очередь: включить / возобновить'
else
  toggle_label='Очередь: поставить на паузу'
fi

jobs=$(lpstat -o "$QUEUE" 2>/dev/null || true)
job_count=$(printf '%s\n' "$jobs" | grep -c '[^[:space:]]' || true)

printf 'action:test-page\tПечать: тестовая страница\n'
printf 'action:quad-page\tПечать: 4 прямоугольника 25%%\n'
printf 'action:nozzle-check\tПроверка дюз\n'
printf 'action:head-clean\tОчистка головки\n'
printf 'action:queue-toggle\t%s\n' "$toggle_label"
if [ "$job_count" -gt 0 ]; then
  printf 'action:cancel-all\tОтменить все задания (%s)\n' "$job_count"
else
  printf 'action:cancel-all\tОтменить все задания\n'
fi
printf 'action:manager\tОткрыть менеджер принтера (GUI)\n'
printf 'action:cups-web\tОткрыть веб-интерфейс CUPS\n'
printf 'action:ewr-counter\tСчётчик подушек (EWR)\n'

while read -r id user size _rest; do
  [ -n "${id:-}" ] || continue
  human_size=$(numfmt --to=iec -- "${size:-0}" 2>/dev/null || printf '%s' "${size:-}")
  printf 'job:%s\tЗадание %s  %s  %s\n' "$id" "$id" "$user" "$human_size"
done <<<"$jobs"
