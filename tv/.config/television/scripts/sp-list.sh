#!/usr/bin/env bash
# usage: sp-list.sh — rows for the current source (state: ~/.cache/tv-sp/source).
# Rows: id<TAB>title  [project]; placeholders empty/error are guarded by actions.
SP="$HOME/.local/bin/sp"
state="${XDG_CACHE_HOME:-$HOME/.cache}/tv-sp/source"
src=$(cat "$state" 2>/dev/null || printf 'inbox')
case "$src" in
  inbox) args=(list --inbox) ;;
  today) args=(list --today) ;;
  all)   args=(list) ;;
  done)  args=(list --done) ;;
  *)     src=inbox; args=(list --inbox) ;;
esac
out=$("$SP" "${args[@]}" 2>&1); rc=$?
if [ $rc -ne 0 ]; then
  printf 'error\t%s\n' "${out#sp: }"
  exit 0
fi
if [ -z "$out" ]; then
  printf 'empty\tНет задач (%s)\n' "$src"
  exit 0
fi
printf '%s\n' "$out"
