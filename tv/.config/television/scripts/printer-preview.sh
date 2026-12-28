#!/usr/bin/env bash
# usage: printer-preview.sh <key>
# Preview printer state, queue, selected action help, or selected job details.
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
lpstat -a "$QUEUE" 2>&1 || true
echo
echo 'Очередь:'
jobs=$(lpstat -o "$QUEUE" 2>/dev/null || true)
if [ -n "$jobs" ]; then
  printf '%s\n' "$jobs"
else
  echo '  (пусто)'
fi
echo

case "$key" in
action:test-page)
  echo 'Действие: напечатать тестовую страницу'
  echo 'Файл: ~/Documents/printer-tests/l130-combined.pdf'
  echo 'Enter — напечатать.'
  ;;
action:quad-page)
  echo 'Действие: напечатать страницу с 4 прямоугольниками по 25%'
  echo 'Файл: ~/Documents/printer-tests/quad-colors-25pct.pdf'
  echo 'Enter — напечатать.'
  ;;
action:nozzle-check)
  echo 'Действие: проверка дюз (escputil -n)'
  echo 'Требует пустую очередь и доступный /dev/usb/lp0; печатает служебный лист.'
  ;;
action:head-clean)
  echo 'Действие: очистка головки (escputil -c)'
  echo 'После запуска дождись тишины и перезагрузи принтер кнопкой питания.'
  ;;
action:queue-toggle)
  echo 'Действие: поставить очередь на паузу или включить её'
  echo 'Enter — переключить состояние очереди L130-Series.'
  ;;
action:cancel-all)
  echo 'Действие: отменить все задания очереди'
  echo 'Спросит подтверждение.'
  ;;
action:manager)
  echo 'Действие: открыть system-config-printer --show-jobs L130-Series'
  echo 'Откроется отдельное окно управления принтером.'
  ;;
action:cups-web)
  echo 'Действие: открыть http://localhost:631/printers/L130-Series'
  echo 'Откроется веб-интерфейс CUPS в браузере.'
  ;;
action:ewr-counter)
  echo 'Действие: счётчик отработанных чернил (EWR)'
  echo 'Требует пустую очередь; результат откроется в less.'
  ;;
job:*)
  jid=${key#job:}
  echo "Выбранное задание: $jid"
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
  echo 'Enter — отменить задание (с подтверждением).'
  ;;
esac
