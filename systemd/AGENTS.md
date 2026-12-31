# systemd — user units

All user units live here (`~/.config/systemd/user/`): `clipcat`, `discord`,
`firefox`, `hyperbox`, `input`, `menu`, `obsidian`, `picom`, `polkit-gnome`,
`steam`, `superproductivity`, `telegram`, `throne`, `udisksie`, `xremap`,
`epson-l130-test-print.service` + `.timer`, `nextcloud-sync@.service` +
timers, and the targets `graphical-login.target` / `graphical-apps.target`.

Enablement state (`*.target.wants/`) is machine-local and gitignored.

## Applying changes

After `stow systemd`, enable explicitly:

```sh
systemctl --user daemon-reload && systemctl --user enable --now clipcat.service
```

**NEVER run `systemctl --user disable`/re-enable on stow-managed units:**
disable cannot tell the stow symlink apart from an enablement symlink and
deletes `~/.config/systemd/user/<unit>` itself. Recover with
`stow systemd` + `daemon-reload` + `enable`. To move a unit between targets:
`enable` the new target and `rm` the old `*.target.wants/` symlink manually.

**Stow folding trap:** stow folds a package dir into one symlink when the
target path is new. If `~/.config/systemd/user` ever becomes a single
symlink into the repo, `systemctl enable` will write absolute symlinks into
the repo. Fix: `stow -D systemd`, `mkdir -p ~/.config/systemd/user`,
`stow systemd` (per-file symlinks), then enable again.

A stow-symlinked unit that has not been enabled reports state `linked` with
an empty `FragmentPath` — normal (`nextcloud-sync@.service` looks the same),
not a broken symlink.

## Two-phase startup

No in-`rc.lua` autostart of system services; two phases:

- **Infra** (picom, clipcatd, xremap): user units
  `WantedBy=graphical-session.target`, pulled in via the
  `graphical-login.target` wrapper from `~/.xprofile` (stow package
  `xprofile`, sourced by SDDM Xsession before the WM). Stock
  `graphical-session.target` has `RefuseManualStart=yes`: it can only be
  activated as a dependency (`Requires=` in the wrapper), never via
  `systemctl start` directly.
- **GUI apps** (throne, telegram, discord, steam, superproductivity,
  firefox, obsidian, hyperbox, menu, input): units
  `WantedBy=graphical-apps.target`,
  started by a hook at the end of `rc.lua` (package `awesome`) so they
  never race WM init (cursor theme, EWMH, tray).

## Restart policy

All app units use `Restart=always` + `StartLimitIntervalSec=0` — a closed
window comes back; stop for real with `systemctl --user stop <name>`.
`StartLimitIntervalSec=0` means a unit that dies at startup would otherwise
crash-loop at the GUI rate and burn a core on compositor/input/clipboard
respawns.

`RestartSec` by class:

- `100ms` — GUI app units (`graphical-apps.target`), a closed window is back
  essentially instantly;
- `500ms` — throne (it re-creates a TUN device, `100ms` races the teardown);
- `1s` — infra units (`graphical-session.target`: picom, clipcat, xremap).

## polkit-gnome

Polkit authentication agent for `pkexec` and GUI apps using polkit.
Before it there was no agent in the session, so `pkexec` could not
prompt. Runs as `polkit-gnome.service` in `graphical-apps.target`;
binary `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1`.
Its "Authenticate" dialog is handled by an awesome rule
(`awesome/AGENTS.md`). Cancelling or aborting a polkit prompt counts as
a failed PAM login (`pam_faillock`, source `polkit-1`): three lock the
account for 10 minutes; reset with `faillock --user nik --reset`.

## throne

- Installed from AUR `throne-bin` (1.5.0+, `ExecStart=/usr/bin/throne`),
  config lives in `~/.config/Throne/config/`. Earlier 1.2.4 was a manual
  tree in `~/Desktop/Throne` launched as root; that tree and its sudoers
  entries were removed after the migration.
- 1.5.0+ must run as the normal user, never via `sudo` (it refuses root
  and only the core needs privileges). Tun mode needs `/opt/Throne/ThroneCore`
  owned by root with the SUID bit (`chown root:root` + `chmod u+s`), or the
  five capabilities from the Throne docs. The GUI can set SUID itself via
  `pkexec`; package upgrades replace the binary without SUID, so re-apply.
- A package install also ships system units `throne.service` /
  `throne-web.service` (headless), separate from this user unit; they are not
  enabled.
- Traps: `config/logs/throne.log` is buffered and only flushes on exit —
  never judge startup by tailing it; `throne-tun` exists only while Tun Mode
  is enabled in the app's UI, which is what `discord.service`'s
  `ExecStartPre` gates on.
- SMTP bypass: the VPN node kills TLS on ports 25/465/587, so the active
  routing profile (`Default`, live DB `~/.config/Throne/config/throne.db`)
  has a rule `SMTP direct`: TCP 25,465,587 -> Direct. It is not inside the
  subscription profiles, so re-importing/updating them does not remove it.
  `port_json` is a JSON array of strings; numbers make the rule match all
  traffic. The UI route editor shows/edits the same rule.
- discord additionally waits for `throne-tun` via `ExecStartPre` +
  `Wants=throne.service` (start ordering only, no stop propagation). The gate
  polls (`timeout 60` + 0.5s loop): `throne-tun` goes `connected` ~2s after
  `throne.service` starts, so a one-shot check fails the boot race and
  floods the journal with `Failed to start Discord` while `RestartSec`
  retries.

## hyperbox

- `hyperbox.service` starts the client with its window via
  `~/.local/bin/hyperbox` (wrapper package `scripts` sets
  `QT_SCALE_FACTOR=1.5`; D-Bus activation is redirected there by package
  `xdg`). AUR `hyperbox-bin`, mail/settings in `~/.hyperbox`.
- The account password is in the GNOME keyring default alias, which now
  points to `login`: `pam_gnome_keyring` at SDDM login unlocks it with
  the user's login password, so Hyperbox does not ask again. Keep the
  secret in `login.keyring`; the old `Default.keyring` is empty.
- Replaces Betterbird (`betterbird-bin` removed); its `~/.thunderbird`
  data is kept temporarily.

## epson-l130-test-print

Oneshot user service on a timer (`OnCalendar=*-*-* 12..21:00/10:00`,
`Persistent=true`) that drives `~/.local/bin/epson-l130-test-print` (scripts
package): weekly test page to `L130-Series`, primary check daily 12:00 but
not more than once per ISO week; missed date catches up at first run in
window. Retries 10/20/40/80/120 min clamped to 12:00–22:00; CUPS job waits
up to 10 min, then `cancel` + retry. After 3 consecutive errors `notify-send`
+ journal, repeat every 12 h. State in `~/.local/state/epson-l130-test/`.
Do not enable by default for all machines if printer absent; enable manually:
`stow scripts systemd`, `systemctl --user daemon-reload`,
`systemctl --user enable --now epson-l130-test-print.timer`.

## firefox print default reverse

`firefox.service` sets `LD_PRELOAD=~/.local/lib/libgtk-print-reverse.so`
(scripts package): defaults GtkPrintSettings reverse=true for printer
`L130-Series` so the system GTK dialog opens with Reverse checked. Do NOT
set CUPS `outputorder=reverse` instead: GTK only sends OutputOrder=Reverse
when checked and never sends Normal when unchecked, so the checkbox would
stop working. Firefox's `print.printer_*.print_reversed` pref is ignored
by the system-dialog code.

## nextcloud-sync

- Timers fire every minute — `obsidian` at :05, `obsidian-dnd` at :25,
  `Documents` at :35 (staggered: all share the one client account store
  `~/.config/Nextcloud/nextcloud.cfg`, touched during sync runs) — oneshot
  WebDAV `nextcloudcmd`; the `nmcli` connectivity gate `exit 0`s silently
  when offline. Runs are additionally serialized by an exclusive `flock` on
  `%t/nextcloud-sync.lock` in `nextcloud-sync@.service`: a second concurrent
  trigger exits 0 (skip) instead of racing the shared cfg, and retries next
  minute.
- Installed client is a dev/daily build: under systemd its Qt journald
  backend ships all internal info/debug logging to the journal (~200
  lines/run, ~65k/boot). In a terminal the same command prints nothing,
  and `--silent` does not gate the journald path — only
  `QT_LOGGING_RULES=*.debug=false;*.info=false;nextcloud.sync.propagator=false`
  in the unit silences it (verified: 0 lines/run, sync still `Finished`).
- `Environment=` quoting trap: single/double quotes around the value are
  passed literally into the env, and Qt then ignores the whole rules
  string (flood returns). Write the value unquoted (no spaces needed).
- `nextcloud.sync.propagator=false` kills the per-sync
  `Could not complete propagation of ".obsidian" ... ignore list` warning:
  `.obsidian` is deliberately excluded via a manual edit of
  `/etc/Nextcloud/sync-exclude.lst` (untracked, flagged by `pacman -Qkk`),
  and the client logs every ignored file as if it were an error.
  Real failures still surface: unit exit code + systemd
  `Failed with result` lines + warnings from other categories.

## Other unit notes

- Electron units (`discord`, `obsidian`) need `KillSignal=SIGINT`: on
  SIGTERM Discord ignores it (full `TimeoutStopSec`, then SIGKILL +
  `Failed with result 'timeout'` + cores), Obsidian dumps a SIGTRAP core
  (`Failed with result 'core-dump'`). Both stop cleanly in <1s via SIGINT.
  SuperProductivity (Electron too) is fine as-is — the `snap run` wrapper
  handles the signal.
- `clipcat.service` cleans its pid file in `ExecStopPost` to avoid stale-pid
  wait loops after unclean stops.
- Graphical-session-bound services (`clipcat`, `xremap`) are pulled in via
  the `graphical-login.target` wrapper (see Two-phase startup).
- steam — expected `journalctl -p err` line, one per boot:
  `steam-runtime-steam-remote: E: Steam is not running: No such device or
  address`. `bin_steam.sh` first probes whether Steam is *already* open by
  writing its command line into `~/.steam/steam.pipe` — a FIFO Steam never
  deletes, so the probe fires every launch. At boot no Steam is holding the
  reading end yet, so the write fails with `ENXIO`. That message *is* the
  correct answer ("not running"); the script then starts Steam normally.
  err-priority only because the runtime logs straight to journald, bypassing
  the script's `2>/dev/null`. Not a fault.
- steam also logs `Looks like steam didn't shutdown cleanly` next boot —
  `KillMode=control-group` SIGTERMs the client on stop/logout, so Steam
  schedules an update check on the next start. Benign.
- Latent steam hazard: if Steam is somehow already running when the unit
  starts, `bin_steam.sh` forwards the command line and exits 0, and
  `Restart=always` + `RestartSec=100ms` + no rate limit re-probes the pipe
  ~10x/s. Safe only because nothing else launches Steam here.

## Logout

Logout is the `logout` fish alias (package `fish`): stops the target, then
`awesome-client 'awesome.quit()'` for a graceful WM shutdown. Invoked
directly and from the `tv power` Logout action via `fish -c` — no
per-service `start`/`restart` calls anywhere, no helper scripts, and no bare
`awesome.quit` keybinding.

Rejected alternatives: `loginctl terminate-session` (the harsh SIGKILL made
Discord dump a ~10 GB core, freezing the machine under systemd-coredump);
`systemctl --user exit` (only quits the user manager, leaving Awesome/X
running).
