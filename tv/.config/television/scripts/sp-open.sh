#!/usr/bin/env bash
# usage: sp-open.sh <id> — open the task in the Super Productivity window and
# switch to it: the protocol URL alone does not change the visible tag.
id=${1:-}
case "$id" in ''|empty|error) exit 0 ;; esac
(trap '' HUP; setsid xdg-open "superproductivity://open-task?id=$id" </dev/null >/dev/null 2>&1 &)
awesome-client "for _, c in ipairs(client.get()) do if c.class == 'superproductivity' then c:emit_signal('request::activate', 'sp-open', { raise = true }); c:jump_to() end end" >/dev/null 2>&1 || true
