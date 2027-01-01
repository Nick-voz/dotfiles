# scripts — standalone helper commands

bash, not fish functions, so they work from any shell, script or
service. Stowed per-file into `~/.local/bin`; that dir must stay a
real directory (mkdir before first `stow scripts`, else stow folds it
into a symlink into the repo — same trap as `systemd/AGENTS.md`).

- `topdf FILE [key=value ...] [-- raw-args]`: markdown → PDF via
  pandoc/eisvogel/xelatex.
- `sp`: Super Productivity CLI over the desktop app's Local REST API
  (`127.0.0.1:3876`, Bearer token read from the snap profile's
  `local-rest-api-token`; `SP_API_TOKEN`/`SP_API_URL` override). Python 3
  stdlib, one file; subcommands `list/show/projects/tags` + `add/edit/
  done/undone/toggle/archive/restore/delete`, `--json` for raw entities,
  default output `id<TAB>title  [project]`. No timers/time logging,
  estimates or repeats. Used by the `tv` `sp` channel and the OpenCode
  `superproductivity` skill; the API must be enabled in Settings → Misc.
- `screenshot [-s]`: timestamped PNG into `~/Documents/screenshots` +
  clipboard; `sh` by design (invoked from Karabiner `shell_command` on
  the mac). Linux branch = `scrot`/`scrot -s` + `clipcatctl` (mirrors
  the fish `scrot` alias, the behavior being copied); mac branch =
  `screencapture`/`-i` + osascript `«class PNGf»` onto the pasteboard
  (`-c` alone would skip the file). No `-x`: both mac branches keep the
  native shutter sound — extra sounds are wrong (`-i` is the system
  capture UI itself, so an added chime just double-dings). `-i` cancel
  (Esc) exits 0 silently.
- `.local/lib/libgtk-print-reverse.so` (source `gtk-print-reverse.c`): tiny
  LD_PRELOAD shim for `firefox.service`; makes new GtkPrintSettings default
  reverse for printer `L130-Series`, so the GTK system-dialog Reverse checkbox
  starts checked and can still be unchecked. Rebuild from `.local/lib`:
  `gcc -shared -fPIC -O2 -o libgtk-print-reverse.so gtk-print-reverse.c -ldl`.
  `~/.local/lib` must be a real directory before `stow scripts`.
- `epson-l130-test-print`: weekly Epson L130 test print via CUPS queue
  `L130-Series` (`~/Documents/printer-tests/l130-combined.pdf`), driven by
  `epson-l130-test-print.timer` (package systemd). Prints at daily 12:00
  check, at most once per ISO week; missed date catches up at first allowed
  run. Retries 10/20/40/80/120 min only 12:00–22:00; job timeout 10 min
  (cancel + retry); after 3 errors notify-send + journal, repeat every 12 h.
  State: `~/.local/state/epson-l130-test/state`; logs in user journal.
- Default mode detaches: the script re-executes itself under
  `nohup &` (`_TOPDF_WORKER=1`), so the conversion outlives the
  terminal; launch itself is silent, progress/result arrive as
  notify-send notifications (awesome); the mac has no notify-send,
  so there detached runs are silent by design. pandoc output goes to
  a `mktemp` log; the error popup names it (latest: `ls -t
  /tmp/topdf.*.log | head -1`).
- topdf is deliberately GNU/BSD-neutral, no OS branches: mktemp
  template ends in `X` (BSD ignores mid-template ones) and is then
  renamed to `.log`; `nohup &` instead of `setsid -f` (absent on
  the mac).
- `-F`: synchronous, no notifications, pandoc's exit code propagates
  — the scripting interface.
- Bare `key=value` args become `-M` metadata (`--` switches to raw
  pandoc args); defaults apply unless overridden: `author=` →
  `Возисов Н.С.`, `date=` → today in `dd.mm.yyyy`.
- Pandoc's `-M` beats document metadata, so the two defaults are
  skipped for any key the file already sets itself: top-level YAML
  front matter keys and a leading `% title / % author / % date` block
  (awk scan; keys are emitted only once the YAML block is closed — an
  unterminated `---` is body text to pandoc). Blank lines and a UTF-8
  BOM may precede the YAML block, and a BOM the `%` block, exactly as
  pandoc allows; the scan runs under `LC_ALL=C` so the byte-wise BOM
  test holds. Raw `-M/--metadata author=|date=` after `--` suppresses
  the default too; `--metadata-file` is not inspected.
- PATH: plain `set -gx` in `fish/config.fish` on both Linux and the mac
  (deliberately not `fish_add_path` — see `fish/AGENTS.md`); for the
  Linux GUI session `~/.profile` (package `xdg`) prepends it too. On
  the mac, Karabiner calls helpers by absolute path, not PATH.
- `hyperbox`: launcher wrapper for `/opt/hyperbox/AppRun`
  (`hyperbox-bin`); sets `QT_SCALE_FACTOR=1.5` (override via
  `HYPERBOX_SCALE_FACTOR`) because Hyperbox's own `textSize` stops at
  1.125. D-Bus activation is redirected to it by package `xdg`.
- `rsudo HOST COMMAND...`: `ssh -T HOST` + `sudo -S`; password comes from
  Vaultwarden automation profile (`ssh/<host>` in org `homelab` /
  collection `ssh-sudo`). Hosts with entries: `foundry`, `foundry-nik`,
  `nextcloud`, `misc`; `router`/`proxmox` are root over key, no sudo.
  For opencode: sudo on servers goes through `rsudo`, never raw
  `ssh HOST sudo`. On `misc` (cloud-init VPS) the generated
  `/etc/sudoers.d/90-cloud-init-users` `NOPASSWD:ALL` rule was removed
  2027-01-01; sudo there is password-only via `rsudo`.
  - Session missing/expired (`rsudo` says locked): run
    `bw-automation-unlock`; askpass asks for the automation master
    password, key goes to `$XDG_RUNTIME_DIR/bw-automation-session`.
  - Syntax: `rsudo HOST 'cmd'`; password stays out of argv/ps/history.
  - Add a host: add the alias in package `ssh` and a login item
    `ssh/<host>` (username = remote sudo user, password = sudo
    password) to `homelab` / `ssh-sudo`; automation sees only that
    collection.
- `bw-automation-unlock`: unlocks the Vaultwarden automation profile via
  askpass and writes the session key to
  `$XDG_RUNTIME_DIR/bw-automation-session` (tmpfs; gone after reboot).
  CLI = official `@bitwarden/cli` 2026.11.2 via npm in `~/.local`
  (pacman's 2026.2.0 is too old for Vaultwarden v2 encryption). Appdata:
  `~/.config/bitwarden-cli-automation` (server
  `https://vault.misc.nikvoz.ru`, read-only `ssh-sudo`); main profile
  default `~/.config/Bitwarden CLI`. Profile repair (if logged out):
  set `BITWARDENCLI_APPDATA_DIR=$HOME/.config/bitwarden-cli-automation`,
  run `bw config server https://vault.misc.nikvoz.ru`, then `bw login`.
  `rbw` was removed — v1.15.0 cannot log into v2 accounts (hardcoded
  client version 2024.12.0).
- `askpass`: zenity password dialog for `SUDO_ASKPASS`/`SSH_ASKPASS`;
  the prompt (`$1`) goes into the title because `zenity --password`
  has no `--text`. `/etc/sudo.conf` points `Path askpass` at
  `/home/nik/.local/bin/askpass` — not in dotfiles; bootstrap appends
  that line once (backup `/etc/sudo.conf.bak.askpass`). It makes plain
  `sudo` without a TTY (opencode, GUI apps, systemd units) prompt even
  without env; `sudo -A` forces the dialog. `SUDO_ASKPASS`/`SSH_ASKPASS`
  are exported by fish and `~/.profile` and imported in `.xprofile`
  (systemd/D-Bus). `SSH_ASKPASS_REQUIRE` is not set, so ssh in a
  terminal still prompts there. Sudoers timestamps stay default:
  without a TTY sudo keys the ticket by parent PID, and opencode's
  fresh `bash -c` per call can prompt on every sudo command. Polkit is
  a separate agent (`systemd/AGENTS.md`, `awesome/AGENTS.md`).
