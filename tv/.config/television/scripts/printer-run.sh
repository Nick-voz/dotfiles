#!/usr/bin/env bash
# usage: printer-run.sh <action> [row-key]
set -u
QUEUE="L130-Series"
export LC_ALL=C

PDF_TEST="$HOME/Documents/printer-tests/l130-combined.pdf"
PDF_QUAD="$HOME/Documents/printer-tests/quad-colors-25pct.pdf"
EWR="$HOME/Documents/printer-tests/ewr-1.6.2/ewr"

notify() {
  notify-send -a "Epson L130" "${1:-}" "${2:-}" >/dev/null 2>&1 || true
}

confirm() {
  [ -t 0 ] || return 0
  local ans
  read -r -p "$1 [y/N] " ans || return 1
  case "$ans" in
    y | Y | yes | Yes | д | Д) return 0 ;;
    *) return 1 ;;
  esac
}

reload() {
  if [ -t 1 ] && command -v tv >/dev/null 2>&1; then
    exec tv printer
  fi
}

active_jobs() {
  lpstat -o "$QUEUE" 2>/dev/null || true
}

require_idle() {
  if [ -n "$(active_jobs)" ]; then
    notify 'Принтер занят' 'В очереди есть задания — дождись их завершения или отмени.'
    return 1
  fi
  if [ ! -e /dev/usb/lp0 ]; then
    notify 'Принтер недоступен' 'Нет /dev/usb/lp0 — проверь USB и питание.'
    return 1
  fi
}

print_pdf() { # <title> <path>
  local title=$1 path=$2 out
  if [ ! -r "$path" ]; then
    notify 'Нет файла' "$path"
    return 1
  fi
  if ! out=$(lp -d "$QUEUE" -t "$title" "$path" 2>&1); then
    notify 'Ошибка печати' "$out"
    return 1
  fi
  notify 'Печать' "$out"
}

do_test_page() {
  print_pdf 'Epson L130 test page' "$PDF_TEST"
}

do_quad_page() {
  print_pdf 'Epson L130 25% quadrants' "$PDF_QUAD"
}

do_nozzle_check() {
  require_idle || return 1
  local out
  if ! out=$(timeout 20 escputil -m escp2-l130 -n -r /dev/usb/lp0 2>&1); then
    notify 'Ошибка проверки дюз' "$out"
    return 1
  fi
  notify 'Проверка дюз' 'Отправлено на печать — проверь шаблон на листе.'
}

do_head_clean() {
  require_idle || return 1
  confirm 'Запустить очистку головки?' || return 0
  local out
  if ! out=$(timeout 20 escputil -m escp2-l130 -c -r /dev/usb/lp0 2>&1); then
    notify 'Ошибка очистки' "$out"
    return 1
  fi
  notify 'Очистка головки' 'Запущена. Дождись тишины, затем выключи и включи принтер.'
}

do_queue_toggle() {
  local state
  state=$(lpstat -p "$QUEUE" 2>&1 || true)
  if printf '%s\n' "$state" | grep -q 'disabled'; then
    cupsaccept "$QUEUE" >/dev/null 2>&1 || true
    if cupsenable "$QUEUE" >/dev/null 2>&1; then
      notify 'Очередь' 'Включена и принимает задания.'
    else
      notify 'Очередь' 'Не удалось включить очередь.'
    fi
  else
    if cupsdisable "$QUEUE" >/dev/null 2>&1; then
      notify 'Очередь' 'Поставлена на паузу.'
    else
      notify 'Очередь' 'Не удалось поставить на паузу.'
    fi
  fi
}

do_cancel_all() {
  local jobs ids
  jobs=$(active_jobs)
  if [ -z "$jobs" ]; then
    notify 'Очередь' 'Очередь уже пуста.'
    return 0
  fi
  ids=$(printf '%s\n' "$jobs" | awk '{print $1}')
  confirm "Отменить все задания ($(printf '%s\n' "$ids" | wc -l))?" || return 0
  while read -r id; do
    [ -n "$id" ] && cancel "$id" >/dev/null 2>&1 || true
  done <<<"$ids"
  notify 'Очередь' 'Задания отменены.'
}

do_cancel_job() {
  local id=${1:-}
  id=${id#job:}
  case "$id" in
    "$QUEUE"-[0-9]*) ;;
    *)
      notify 'Задание' 'Выбери строку задания в списке.'
      return 1
      ;;
  esac
  confirm "Отменить задание $id?" || return 0
  if cancel "$id" >/dev/null 2>&1; then
    notify 'Задание' "$id отменено."
  else
    notify 'Задание' "Не удалось отменить $id."
  fi
}

do_manager() {
  (trap '' HUP; setsid system-config-printer --show-jobs "$QUEUE" </dev/null >/dev/null 2>&1 &)
}

do_cups_web() {
  (trap '' HUP; setsid xdg-open "http://localhost:631/printers/$QUEUE" </dev/null >/dev/null 2>&1 &)
}

do_ewr() {
  require_idle || return 1
  if [ ! -x "$EWR" ]; then
    notify 'EWR' "Не найден $EWR"
    return 1
  fi
  if [ -t 1 ] && command -v less >/dev/null 2>&1; then
    "$EWR" --model L130 --status --no-update 2>&1 | less -R
  else
    "$EWR" --model L130 --status --no-update 2>&1
  fi
}

do_action() {
  case "$1" in
    test-page) do_test_page ;;
    quad-page) do_quad_page ;;
    nozzle-check) do_nozzle_check ;;
    head-clean) do_head_clean ;;
    queue-toggle) do_queue_toggle ;;
    cancel-all) do_cancel_all ;;
    cancel-job) do_cancel_job "${2:-}" ;;
    manager) do_manager ;;
    cups-web) do_cups_web ;;
    ewr-counter) do_ewr ;;
    *) notify 'Принтер' "Неизвестное действие: $1" ;;
  esac
}

action=${1:-run}
key=${2:-}
case "$action" in
  run)
    case "$key" in
      action:*) do_action "${key#action:}" ;;
      job:*) do_cancel_job "$key" ;;
      *) notify 'Принтер' 'Выбери действие или задание.' ;;
    esac
    ;;
  cancel-job) do_cancel_job "$key" ;;
  *) do_action "$action" ;;
esac

case "$action:${key#action:}" in
  manager:* | cups-web:*) ;;
  *) reload ;;
esac
