#!/usr/bin/env bash
# usage: sp-reopen.sh — reopen tv sp with the current source shown as input header.
src=$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/tv-sp/source" 2>/dev/null || printf 'inbox')
exec tv sp --input-header "Tasks · $src"
