# tv — television launcher

Television terminal viewer with extensive channel configs under
`.config/television/cable/`, scripts under `.config/television/scripts/`.

`stow tv` deployed this package folded: `~/.config/television` is one
symlink onto the package dir (the trap from `systemd/AGENTS.md`), so repo
edits are the live config — nothing to re-stow, and `stow -u tv` would
take the whole directory with it.

## Channels and the menu window

Everything menu-like opens in the prewarmed menu window (mechanics in
`awesome/AGENTS.md`), not a fresh kitty. Brightness, clipboard (clipcat via
`tv clipboard`), power and wifi live in tv channels. Firefox bookmarks are
`tv bookmarks` (foxmarks + xdg-open), launched from `tv menu`. Web search is
the `web-search.sh` helper, launched from `tv menu`. Translate is the
`translate.sh` helper, launched from `tv menu` (see Translate below).

The channels that run *in* the menu window — `menu`, `apps`, `bookmarks`
and `power` (the `Mod4` hotkeys go through `menu.open`), plus the steps
`menu` chains into it with `--send` and the ones the helper scripts run
there (`brightness`, `clipboard`, `media`, `printer`, `sp`, `sp-projects`,
`sp-tags`, `web-search`, `translate`, `dirs-config`, `files-obsidian`) — all set
`[ui.status_bar] hidden = true`, because that
bottom line is nothing but hints (`CHANNEL menu | Remote Control: ctrl-t •
Actions: ctrl-x • Help: ctrl-h | v0.15.9`) and `hidden` is the only way to
drop it: `StatusBarConfig` carries `hidden` and the two separators and
nothing else, so the hint spans cannot be removed while keeping the rest of
the line. Every other channel keeps the status bar.

`tv media` deliberately lists the canonical `/run/media/$USER` rather than
`~/Media`, so that deleting the symlink cannot silently break it (see
`udiskie/AGENTS.md`); "poweroff" of a drive is `tv media` → `ctrl-d`.

The raw text prompts (`translate.sh`, `web-search.sh`) deliberately do not
use this window: the TV rules claim word/line kills for tv exactly while a
menu-class window is focused (`xremap/AGENTS.md`), so a bash `read` here
would receive their `Alt-w`/`Alt-u` outputs as raw escape bytes. They are
queued into the second prewarmed window instead — `scripts/menu --class
input`, whose WM_CLASS is excluded from every xremap GUI rule and absent
from the TV rules' `only` list, so editing there works exactly like in a
normal terminal (kitty.conf `send_text` maps + readline defaults; `read -e`
is required: plain `read` uses no readline). Every prompt window carries
`-o` overrides for all three keys that close a kitty window — the global
conf's `ctrl+w` (`close_tab`) becomes readline's word-rubout and kitty's
built-in `ctrl+shift+w` (`close_window`) / `ctrl+shift+q` (`close_tab`)
are neutralized — in the units' ExecStart and in `scripts/menu`'s
throwaway spawn alike (`awesome/AGENTS.md`). The
prompt hands its result back to the menu with `--send`, whose `busy` event
re-shows the hidden window (`awesome/AGENTS.md`).

## Channel commands are templates

Every `command` in a channel (`source`, `preview`, actions) is parsed as a
template, and a `{` anywhere in it — not just a placeholder — makes the
parse fail, so tv falls back to the raw string and **no** placeholder is
substituted. That is why the `apps` preview showed nothing: its inline awk
`awk '/^\[/{m=($0=="[Desktop Entry]")} m'` carries a brace block, so
`file='{split:\t:1}'` reached the shell verbatim. Verified: `display`
templates with `\t` are fine, and a bare `{split:\t:1}` in a `'''` block
substitutes correctly — a second brace anywhere kills the whole command.

- Keep shell logic in `scripts/` and let the channel hold a single line:
  `apps` is now `apps-list.sh` / `apps-preview.sh` / `apps-launch.sh`, so
  its launch action is
  `"$HOME/.config/television/scripts/apps-launch.sh" '{split:\t:1}'`.
- `$HOME/...` (not `scripts/...`) is required: preview and action commands
  run from the user's cwd (see the clipboard preview below).

## Apps channel

`apps.toml` lists visible desktop entries (`Name<TAB>path`) and launches
the selection: `Terminal=true` entries run their `Exec` line (field codes
stripped) inside `$TERMINAL` with `Path=` as cwd, everything else goes
through `gio launch`. Both detach with `setsid` and are `execute`-mode, so
tv gives the terminal back.

## Power channel

`tv power` lists Update first; its Enter branch runs the action in a
*separate full terminal window*, not in the menu window:
`scripts/update-window.sh` spawns `setsid $TERMINAL fish -C update`
detached the way `apps-launch.sh` does (HUP trap, redirected stdio).

- `fish -C`, not `-c`: the command runs *after* the config is read, so the
  `update` alias resolves (`fish/AGENTS.md`), and fish then drops to an
  interactive prompt — `sudo` asks for the password in that window, the
  pacman log stays readable afterwards (no kitty `--hold` needed).
- The `${TERMINAL:-kitty}` fallback lives in the script, never inline: a
  second `{` anywhere in the action would kill the `{}` substitution
  (Channel commands are templates above).
- The window inherits `menu.service`'s cgroup (detached from the tty, not
  from it, `awesome/AGENTS.md`), but that is only ever reaped by a restart
  for an *abandoned busy flow* — this action returns instantly and never
  leaves one, so the update window always survives.

## Printer channel

`tv printer` (also `tv menu` → Printer) manages the Epson L130. The list is
the active CUPS queue only — print and maintenance operations are ctrl-x
actions, not list rows, so a job and an action never sit side by side.

- `printer-list.sh` prints `job:L130-Series-N<TAB>Задание N size` rows for
  every active job, or a single `empty:<TAB>Очередь пуста` placeholder.
- `ctrl-d` cancels the selected job after a y/N prompt; the only key bound
  (`enter` stays unbound, as in the docker/systemd/procs list-management
  channels). Cancelling ends with `exec tv printer` to refresh, like the
  downloads delete.
- ctrl-x actions: test page (`l130-combined.pdf`), 4×25% quadrants
  (`quad-colors-25pct.pdf`), queue pause/enable, cancel all (confirm).
  All run in `execute` mode and end with `exec tv printer`.
- Prompts use plain `read` in the menu window for y/N only; no raw text
  editing there (see the xremap note above).
- Deliberately absent: nozzle check, head clean/ink purge (done physically
  on the printer — hold the paper-feed button ~3 s), EWR waste counter
  (`~/Documents/printer-tests/ewr-1.6.2/ewr --model L130 --status
  --no-update` from a terminal), system-config-printer, CUPS web.

## Tasks channel (sp)

`tv sp` (also `Mod4+t` → `menu.open` of `sp-reopen.sh`; it is not a menu
entry) lists Super Productivity tasks through `~/.local/bin/sp` (package
`scripts`; the menu window PATH has no `~/.local/bin`, so the scripts
call it by absolute path). The app's Local REST API must be enabled
(Settings → Misc); when it is off the list shows an `error` row and
actions ignore it.

- Sources are a state file `${XDG_CACHE_HOME:-~/.cache}/tv-sp/source`
  (`inbox|today|all|done`, default inbox), not tv's own `cycle_sources`:
  `ctrl-s` runs `sp-source-cycle.sh` (writes the next source, then
  `exec sp-reopen.sh` = `tv sp --input-header "Tasks · <src>"`). The state
  survives every re-exec into the channel, so add/edit return to the same
  source; `sp-list.sh` reads it.
- Rows: `id<TAB>title  [project]`, no sort/frecency (Super Productivity
  order). Placeholder rows `empty<TAB>…` and `error<TAB>…` are guarded in
  every action script (`id` is one of `empty`/`error`).
- Keys: enter = open in the app (`superproductivity://open-task?id=…`,
  scheme is registered to the snap desktop entry), space = toggle done,
  ctrl-n = add, ctrl-e = edit, ctrl-d = archive, ctrl-s = cycle source,
  ctrl-y = copy the task text (an `id: …` line plus `sp show`, via
  `clipcatctl insert`) for pasting to the agent; it is `execute`, so the
  channel exits and the menu window closes right after the copy.
  `space` and `ctrl-d` are `[actions:…, reload_source]` with `fork` like
  the clipboard remove; `enter` is `execute`: the script opens the URL
  AND switches to the app window via `awesome-client` (`jump_to` +
  `request::activate`) — the URL alone does not change the visible tag,
  so the app just took focus in the background; tv then exits with the
  action and the menu window stays hidden (tag switch hides it anyway).
- Add (`ctrl-n`) and edit (`ctrl-e`) run in the **input window**
  (`menu --class input --send`): `sp-add.sh` prompts one title
  (`read -e`) and adds to Inbox (`sp add --plain --project
  INBOX_PROJECT`); `sp-edit.sh <id>` opens `$EDITOR` on a marked-up file
  (`# Title` one line, `# Notes` the rest) and writes both back with
  `sp edit`. `sp-request.sh` guards the placeholder ids before queueing
  so no window flashes, and skips while an `sp-edit.sh` is already
  running (a second ctrl+e would otherwise queue another editor request
  that reopens right after the first exits). Both end with
  `menu --send sp-reopen.sh`.
- `ctrl-x` actions (unbound, picker only): "Move to project" →
  nested `tv sp-projects`; "Add tag" → nested `tv sp-tags`. The pickers
  print the id (field 0 of the row) on enter; scripts take `cut -f1`.
- preview = `sp show ID`, in the side-by-side (`layout = "landscape"`)
  panel; the channel hides its status bar.
- No timers, time logging, estimates or repeats — deliberately absent
  (see `scripts/AGENTS.md` for `sp`).
- Deliberately absent from tv: full delete (`sp delete`), removing a tag,
  setting due dates/deadlines, subtasks.

## Clipboard channel

`tv clipboard` keys: enter = promote, ctrl-d = remove (fork + reload),
ctrl-e = edit the selected entry, ctrl-n = new text. The editor keys are
`execute`: `$EDITOR` takes over the menu window and the channel ends
with it — the window hides again on exit, no reload (ctrl-d alone is
fork + `reload_source`).

- ctrl-n runs `scripts/edit-clip.sh`: `clipcatctl insert ""`, then
  `clipcatctl edit` on that id. Verified on clipcat 0.26: the empty
  insert lands as the newest entry; ids are content hashes, so a second
  `""` reuses the existing id and the before/after diff finds nothing —
  hence the `head -1` fallback. Saving replaces the clip (its id follows
  the content) and loads the text into the clipboard; quitting without
  changes leaves the empty clip and an empty clipboard.
- This is the moved logic of the old `Edit text` menu step, which queued
  the same script into the menu window directly; the step is gone.
- `ctrl-n` overrides the global `select_next_entry` in this channel only
  (arrow keys still move the selection).

## Clipboard preview

`tv clipboard` renders the selected entry with
`scripts/clipboard-preview.sh <clip-id>`. The id comes from the row
(`{split:\::0}` — ids are hex without colons, preview text may contain any
punctuation).

- The preview command is run through the user's shell **from the current
  working directory**, not from the television config dir, so a relative
  `scripts/...` path dies with `fish: Unknown command` (the whole reason the
  channel spells it `"$HOME/.config/television/scripts/clipboard-preview.sh"`,
  like `menu.toml` and `dirs-config.toml` do).

- Raw bytes come from clipcat's **D-Bus** `Manager.Get`
  (`busctl --user --json=short … Get t 0x$id`, field `data[1]`, mime in
  `data[3]`): `clipcatctl get` is unusable here because it prints
  `preview_information`, where `\n \r \t` are replaced by two-character
  escapes (verified byte-wise).
- Dispatch is by mime only: `text/*` → `bat --style=plain --color=always
  --wrap=never` (real newlines/tabs; word wrap is the preview panel's
  `word_wrap = true`, hence `--wrap=never` to avoid double wrapping),
  anything else → `no preview: <mime>`. Images are deliberately not
  rendered (chafa tried and dropped: its auto-detect probes for kitty and
  emits APC graphics sequences that tv's ANSI parser strips, leaving base64
  garbage, and plain symbols were unwanted too).
- Bytes go through a one-liner of python3, **not** `jq 'implode'`: `implode`
  reads the byte array as code points and re-encodes them as UTF-8, so
  `Класс` comes out as mojibake (verified; tabs and ASCII look fine, which
  is what makes it misleading).
- File-manager copies need no special case: clipcat normalizes
  `text/uri-list` to `text/plain` on capture (verified via `clipcatctl
  load`), so they land in the plain text branch.
- Dependencies: busctl (systemd), jq, python3, bat.

## Translate

`tv menu` → Translate → `scripts/translate.sh` runs in the prewarmed input
window (prompt keymaps: see Channels and the menu window above): prompts
for a query (empty Enter = latest clipcat entry), translates via Google
and queues the result as `tv translate` back into the menu window via
`scripts/menu --send`; Enter copies the selected row (`xsel`), Esc closes
without copying.

- One request serves both modes: `translate_a` with `dt=t&dt=bd` yields a
  word's dictionary (`.[1]`: POS groups, per-word confidence,
  back-translations) and a text's segment translations (`.[0]`).
  The web client `gtx` gets the anti-bot "Sorry" HTML from this IP and
  `tw-ob`/most other clients answer 429 under hammering; `client=at`
  served the same rich dictionary payload until ~15 rapid calls blocked it
  for a long window (no `Retry-After` header; see throttles below).
- Fallback chain: `at` → `tw-ob` (both `translate_a`, dictionary-capable) →
  v2 REST (`translation.googleapis.com`) with the public web-frontend key
  (override `GOOGLE_TRANSLATE_KEY`, `.env`-able) → open
  `translate.google.com?text=…` in firefox as last resort (the old flow).
- `translate_a` throttles are not quick: after a burst of ~15 calls the
  clients stayed 429 (or HTML-block) for 45+ min, while REST never blocked.
  So REST alone is the common degraded path for words — hence
  `wiki_variants()`: a single-word query with empty dictionary pulls
  variants from Wiktionary (`*-wiktionary.org` `action=parse&prop=wikitext`,
  never rate-limited): `{{t+|ru|word}}` lines on the en wiki, `|en=[[..]]`
  lines under `=== Перевод ===` on the ru wiki. The combined-grave accent
  (U+0301) in lemma entries is stripped as raw bytes `tr -d '\314\201'`.
  Rows are plain words (Google's translation first, then variants), fields
  1–2 left empty — the UI carries no `main`/`wikt` labels by design.
  Gotcha: the JSON value lives at `.parse.wikitext["*"]`, not `.value`.
- Speed (warm ~1.2–1.5 s per query, cold-chain probe ~3 s once per 15 min):
  a `translate_a` client answering non-200 is memoized in
  `${XDG_CACHE_HOME:-~/.cache}/tv-translate/blocked-<client>` (holds the
  epoch; skipped inside the 15-min cooldown, cleared on success, *not*
  marked on transport errors). `wiki_variants` for a single-word query
  starts in the background on the heuristic `tl` and runs concurrently
  with the endpoint chain; it is only consumed when the dictionary comes
  back empty — a direction flip re-asks it serially for the other side.
  No `-4`: A/B'd warm, IPv4 and IPv6 paths measure the same (the early
  0.3 s gap was just a cold AAAA cache), so forcing it buys nothing and
  would cut off an IPv6-only network.
- The UI shows no engine/source annotations: only the compact direction
  lands in the tv input title (`--input-header "$hdr"`, `En → Ru`), built
  from `det` (heuristic as fallback) and `tl`.
- Direction: Cyrillic → `tl=en`, else `tl=ru`; `sl=auto` reports the real
  source at `.[2]` and a wrong heuristic (`det == tl`) is retried once
  against the other language.
- Script↔channel contract: three `\t` fields — word rows
  `target<TAB>pos<TAB>backtranslations` (top 12 by confidence), text rows
  `translation<TAB>source<TAB>`; the channel keeps `no_sort`, copy takes
  field 0. The preview panel is hidden (`[ui.preview_panel] hidden`): rows
  are the whole UI, so nothing gets formatted twice.
- Confidence sort needs `LC_ALL=C sort -g`: under the ru locale GNU sort
  expects comma decimals, parses `0.655816` as 0 and `-r` then silently
  *reverses* the untouched order (verified with the same fixture both ways).
- Results move via `$TRANSLATE_ROWS` — a fixed cache path
  (`~/.cache/tv-translate/rows`, overwritten per run): the rows must
  outlive the prompting process because the reader (`cat` in the menu
  window) lives elsewhere, so `mktemp` + EXIT trap is no longer an
  option. `tv translate` standalone is still meaningless (`cat` of unset
  var → error row). Headless checks: `TRANSLATE_TEST=1` prints rows plus
  the exact `--send` line instead of handing over,
  `TRANSLATE_FIXTURE=file.json` feeds
  saved web JSON (skips the network).
- Clipboard input goes through the same D-Bus `Manager.Get` as
  `clipboard-preview.sh` (newlines collapse to spaces before the request);
  `clipcatctl get` stays unusable here.

## Edit config / Edit obsidian

The flow is split: the picker stays in the menu window
(`scripts/edit-file.sh <channel>` runs `tv dirs-config` /
`tv files-obsidian`, opens the path and exits, so the menu hides again) and
the editor is spawned from inside that script into a *separate* plain kitty
window — a follow-up queued with `--send` could not do it, since the menu
server runs it in the same window right after the picker.

### Where the path comes from

The path comes from the **secondary selection**, not stdout: both channels
bind `enter` to an `execute`-mode action (`printf '%s' '{}' | xsel
--secondary --input`), and a channel with an action bound prints *nothing*
on stdout (verified with tv 0.15.9 under a pty with stdout redirected to a
file — same for both, Enter and Esc). tv also exits **0 on Esc**, so the
script clears the selection before the picker
(`printf '' | xsel --secondary --input`, which makes `xclip -out` fail
rather than hand back a stale path) — a cancelled picker must not reopen
the previous file.

"Nothing to edit" therefore has to be tested as *no such path*, not as an
empty string: when a source yields nothing (an empty obsidian vault, a
failing `fd`) tv makes the placeholder `Command produced no output on
stdout, checking stderr...` selectable, so Enter still runs the action and
the secondary selection comes back as that text — `[ -e "$selected" ] ||
exit 0` then closes the menu window instead of handing the placeholder to
the editor as a filename.

### The editor window

No `--class` on it: `WM_CLASS=menu` is in the xremap "TV — word/line ops"
(`Alt-w`, `Ctrl-BackSpace`) and "Win→Ctrl" rules, which would hit nvim too,
while `/kitty/` matches a plain window and leaves its copy/paste and keys
alone (see `xremap/AGENTS.md`). The path is handed over as
`bash -c 'exec "$EDITOR" "$1"' _ <path>` so spaces and quotes need no
escaping, and the window closes when the editor exits.

## Dirs favorites

`tv dirs-favorites` is standalone (not a menu step): its source is
`scripts/dirs-favorites.sh`, whose `PREFIXES` array is the whole
maintenance surface — one favorite prefix per line, missing ones are
skipped. Each prefix's immediate child dirs are listed
(`fd -t d --max-depth 1`), in prefix order (`no_sort`, `frecency = false`).

- No action is bound, so Enter prints the picked path to stdout — the
  channel composes: `cd "$(tv dirs-favorites)"`, hotkeys, scripts.
- It runs in a plain terminal, not the menu window, so it keeps the
  status bar (see Channels and the menu window above).

## Downloads channel

`tv downloads` lists the first-level entries (files and dirs) of
~/Downloads, newest first: `downloads-list.sh` prints
`path<TAB>name<TAB>size<TAB>date` and the channel's `display`/`output`
templates pick the fields — the path prefix never shows, actions get
`{split:\t:0}`. Dirs print `-` as size (a `du` would slow the listing);
dotfiles are skipped, so an in-progress `.part`/`.crdownload` never
appears. `downloads-preview.sh` dispatches by mime (bat/eza/unzip/tar/
7z/identify/ffprobe/pdftotext); tv's "no output" placeholder row
previews as one line, and every action script starts by rejecting a
path outside `$HOME/Downloads/`, so it can never touch anything.

- Keys: enter = `xdg-open`, ctrl-d = delete, ctrl-m = move, ctrl-y =
  copy path; ctrl-o stays tv's global `toggle_preview` (enter already
  opens). The channel's `ctrl-y` overrides the global
  `copy_entry_to_clipboard`, which would paste the raw tab-joined row
  instead of the path. `clear_all` is deliberately unbound — ctrl-x
  only.
- Delete is plain `rm -rf` (no trash flow, by design); a mutating
  action ends with `exec tv downloads` guarded by `[ -t 1 ]`, which
  takes over the same menu window (execute mode already gave the
  terminal back — the handoff media.toml uses for `yazi '{}'`), so
  delete → refreshed list → delete makes a cleanup session; the
  refreshed list is the feedback, plus a small notify-send.
- `clear_all` deletes without confirming: it empties the first-level
  entries **including** the hidden partials, notifies the count and
  closes the menu window (nothing left to browse).
- Move targets come from a nested `tv dirs-favorites` in the same
  window — its child dirs *are* the intended targets, the prefixes
  themselves are deliberately not offered (Esc there = exit 0 with
  empty stdout → cancel back to the list).
- Rename is a `read -e -i` one-liner pre-filled with the name minus a
  ` (N)` duplicate suffix. `read -e` does *not* select the pre-fill:
  typing appends to it, so the prompt spells out Enter / Ctrl-U /
  empty / Ctrl-C, and the script binds `ESC w`/`ESC u` — unlike the
  Translate/web-search prompts this one runs in the menu window
  (see the menu-window note above). An empty reply keeps
  the original name; a destination collision never overwrites — the
  loop re-prompts with an auto-bumped `name (N).ext`; `/`-containing,
  `.` and `..` names are rejected.

## stow-target.sh

A picked path inside the repo is run through `scripts/stow-target.sh`,
which prints where **stow** deployed it: `fd -t d` never lists the stowed
symlinks (only `~/dotfiles/nvim`, never `~/.config/nvim`), so the row as
picked edits nothing the app reads.

- The mapping is stow's own `$HOME`-relative one
  (`<repo>/<pkg>/<rest>` → `$HOME/<rest>`), never "look in `.config`",
  which is why the packages stow links elsewhere come out right too
  (`pandoc` → `~/.local/share/pandoc/templates`, `ssh` → `~/.ssh/config`,
  `bash`/`xprofile` → `~/.<rc>`).
- "Deployed" is verified, not `[ -e ]`: the candidate must resolve to the
  picked path (symlinked dir) or hold symlinks into it (per-file
  deployment: `~/.config/systemd/user/*.service`,
  `~/.config/xremap/config.yml`), because `~/.config/opencode` and
  `~/.config/systemd` are real dirs stow never touched; `$HOME` and the
  XDG roots are excluded, or the `~/.config/nvim` link would make
  `~/.config` the target for `~/dotfiles/nvim`.
- A package root has no `<rest>` of its own, so the package is walked
  level by level and the shallowest deployed level wins (`systemd` →
  `~/.config/systemd/user`); ambiguous (gtk → gtk-3.0 *and* gtk-4.0) and
  undeployed (bash, xprofile, karabiner) packages print the picked path
  unchanged, and `dirs-config`'s preview runs the same script, so the row
  shows what Enter will open.

The scripts under `.config/television/scripts/` carry a usage line and
nothing else — the reasoning belongs here, not in the code.
