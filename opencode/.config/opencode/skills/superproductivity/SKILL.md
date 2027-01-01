---
name: superproductivity
description: |
  Manage tasks in the Super Productivity desktop app through the local `sp`
  CLI (Local REST API on 127.0.0.1:3876). Use when the user asks to see,
  add, edit, complete, reschedule, tag, move, archive or delete tasks or
  to-do items in Super Productivity, or asks what is planned for today /
  in the Inbox / overdue. Do not use for time tracking or timers: the
  integration has no timer support.
---

# Super Productivity (`sp` CLI)

The local `sp` helper talks to the running desktop app's Local REST API
(`http://127.0.0.1:3876`, Bearer token read automatically from the snap
profile). The app must be open with **Settings → Misc → Enable local
REST API** on; otherwise `sp` exits with a clear message.

## Commands

Read:

```
sp list [--today|--inbox|--done|--archived] [--project ID] [--tag ID]
        [--query TEXT] [--include-subtasks] [--json]
sp show ID [--json]
sp projects [--json]
sp tags [--json]
```

Write:

```
sp add TITLE [--project ID] [--tag ID]… [--notes TEXT]
             [--due YYYY-MM-DD] [--deadline YYYY-MM-DD]
             [--parent ID] [--plain]
sp edit ID [--title TEXT] [--notes TEXT] [--project ID]
           [--add-tag ID] [--remove-tag ID]
           [--due YYYY-MM-DD | --clear-due] [--deadline YYYY-MM-DD]
sp done ID | sp undone ID | sp toggle ID
sp archive ID | sp restore ID | sp delete ID
```

- Default output: tab-separated `id<TAB>title  [project]` rows (the id is
  field 0). `--json` prints the raw task entities for details.
- `--today` asks the server for `tagId=TODAY`; `--inbox` for
  `projectId=INBOX_PROJECT`; `--done` is tasks completed today;
  `--archived` reads the archive.
- `TODAY` is a virtual tag computed by the app from the due day: to plan
  a task for today use `--due $(date +%F)` (or `--due YYYY-MM-DD`), not
  `--tag TODAY` — the app drops TODAY from `tagIds` on add/edit.
- Subtasks are hidden from plain `list`; use `--include-subtasks`, and
  create one with `sp add "…" --parent <parent-id>` (an existing task
  cannot be reparented through the API — delete and recreate instead).
- Dates are `YYYY-MM-DD`. `--due` schedules for a day; `--deadline` sets
  the deadline. `--clear-due` removes the planned day.
- `sp add` passes the title through Super Productivity short syntax unless
  `--plain` is given (then the title is stored literally).
- `sp edit` with `--notes` replaces the notes field entirely; read the
  current text with `sp show ID --json` first.
- `sp archive` is reversible (`sp restore`); `sp delete` is permanent.
  Prefer archive.
- Projects and tags take IDs from `sp projects` / `sp tags`.

## Limits

- No timers, focus sessions or time logging — intentionally not exposed.
- No estimates, no repeating-task configs.
- Timestamped scheduling (`dueWithTime`) is not exposed; day-level
  `--due` only.

## Errors

`sp` prints `sp: <message>` to stderr and exits non-zero:

- exit 2 — app unreachable / API disabled. Do not retry blindly; tell the
  user to enable Settings → Misc → Local REST API.
- exit 3 — token stale (401). Tell the user to regenerate the Access
  Token in Settings → Misc.
- exit 4 — no token file found.

## Workflow tips

- For "what should I do today": `sp list --today --json` and
  `sp list --inbox --json`.
- To capture a new task: `sp add "…" --plain --notes "…"` (goes to the
  Inbox unless `--project` is given).
- To close a task: `sp done ID`; to reopen: `sp undone ID`.
- To reschedule: `sp edit ID --due YYYY-MM-DD`.
