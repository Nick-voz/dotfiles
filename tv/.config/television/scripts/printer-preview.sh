#!/usr/bin/env bash
# usage: printer-preview.sh <key>
# Right panel: printer state + queue, plus the selected job's details or a
# hint for the empty placeholder. Operations are in ctrl-x (printer.toml).
set -u
QUEUE="L130-Series"
export LC_ALL=C
key=${1:-}

if ! command -v lpstat >/dev/null 2>&1; then
  echo 'CUPS (lpstat) не найден'
  exit 0
fi

echo "Принтер: $QUEUE"
lpstat -p "$QUEUE" 2>&1 || true
echo

case "$key" in
  job:*)
    jid=${key#job:}
    echo "Задание: $jid"
    block=$(lpstat -W not-completed -l -o "$QUEUE" 2>/dev/null | awk -v id="$jid" '
      $1 == id { show = 1 }
      show {
        if (seen && $0 !~ /^[[:space:]]/) exit
        print
        seen = 1
      }
    ')
    if [ -n "$block" ]; then
      printf '%s\n' "$block"
    else
      echo '  (задания уже нет в очереди)'
    fi
    echo
    echo 'Ctrl-d — отменить задание'
    echo 'Ctrl-x — действия (тестовая, 4×25%, очередь)'
    ;;
  *)
    jobs=$(lpstat -o "$QUEUE" 2>/dev/null || true)
    echo 'Очередь:'
    if [ -n "$jobs" ]; then
      printf '%s\n' "$jobs"
    else
      echo '  (пусто)'
    fi
    echo
    echo 'Ctrl-x — действия: тестовая страница, 4×25%,'
    echo 'пауза/включить очередь, отменить все задания.'
    ;;
esac
