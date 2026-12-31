# xdg — base-directory defaults

- `.profile` — sourced by SDDM's Xsession before the WM; exports
  `TERMINAL=kitty` (consumed by `rc.lua` and tv channels, see
  `kitty/AGENTS.md`) and, on Linux, prepends `~/.local/bin` to PATH
  (package `scripts`) and exports `SUDO_ASKPASS`/`SSH_ASKPASS` to
  `~/.local/bin/askpass`. `.xprofile` imports them into systemd/D-Bus.
- `.config/mimeapps.list` — default applications.
- `.local/share/applications/nvim.desktop` — shadows the packaged
  `nvim.desktop` (`Terminal=true` → relies on the caller's terminal)
  with `Exec=kitty nvim -- %F`, so it always opens in a fresh kitty
  window. It is the default for `text/*`, json, yaml, toml, xml
  (thunar, `xdg-open`, anything XDG-aware); `text/plain` catches
  extensionless/unknown text. html/csv deliberately untouched (browser /
  LibreOffice stay default). After edits: re-stow +
  `update-desktop-database ~/.local/share/applications`.
- `.local/share/dbus-1/services/email.hyperbox.Hyperbox.service` —
  shadows Hyperbox's D-Bus activation so desktop/mailto launches go
  through `~/.local/bin/hyperbox` (package `scripts`, sets
  `QT_SCALE_FACTOR=1.5` for the UI).
- `.config/user-dirs.dirs` — XDG user dirs.
- `.config/environment.d/10-xdg.conf` — env for user services.

Fish never sources `.profile`, so it gets `set -q` guards via
`fish/.config/fish/conf.d/xdg.fish` (package `fish`).
