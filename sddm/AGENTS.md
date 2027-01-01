# sddm

Source package for the SDDM login theme. Not a Stow package in the usual
sense: the theme lives under `/usr/share`, not `$HOME`, so it is deployed
with `sddm/install.sh` instead of `stow`. `.stow-local-ignore` makes
`stow sddm` a no-op if run by mistake.

## Layout

- `theme/` — vendored SilentSDDM 1.5.1 (tag `v1.5.1`, commit `d477613`)
  from https://github.com/uiriansan/SilentSDDM (GPL-3.0-or-later).
- `theme/configs/catppuccin-mocha.conf` — active config, local edits on
  top of upstream (scale 1.5, etc.). `theme/metadata.desktop` selects it
  via `ConfigFile=configs/catppuccin-mocha.conf`.
- `silent-login-empty-password.patch` — local fix, explained below.
- `install.sh` — copies `theme/` to `/usr/share/sddm/themes/silent/`
  and `theme/fonts/{redhat,redhat-vf}` to `/usr/share/fonts/`, then
  refreshes the font cache.

## Deploy

```sh
sddm/install.sh
```

No `/etc/sddm.conf` changes: `Current=silent` and `GreeterEnvironment`
are already set there. Test without rebooting:

```sh
cd sddm/theme && ./test.sh
```

Restart SDDM (`systemctl restart sddm` from a TTY, or reboot) to apply.

## Empty password guard

Upstream `login()` calls `sddm.login()` whenever the username is non-empty,
even if the password field is empty or whitespace. The patch in
`silent-login-empty-password.patch` (applied in `theme/components/LoginScreen.qml`)
refuses that when `userNeedsPassword` is true and shows the English
message `Please enter a password!`. Passwordless accounts have
`userNeedsPassword == false` and still log in with Enter.

The patch was generated against upstream `v1.5.1`. `install.sh` installs
the already-patched file, so the patch is only needed when importing a new
upstream release.

## Updating the theme

1. Download the new upstream tag tarball into `/tmp/opencode` and unpack.
2. Copy `Main.qml`, `metadata.desktop`, `qmldir`, `LICENSE`, `test.sh`,
   `components/`, `configs/`, `icons/`, `fonts/`, `backgrounds/` into
   `sddm/theme/`, skipping `*.mp4` in `backgrounds/` (background is a
   solid color, video files are dead weight).
3. Overlay the local `configs/catppuccin-mocha.conf` from the previous
   commit if it was touched by upstream.
4. Re-select the config in `metadata.desktop`.
5. Re-apply (or re-introduce) the empty-password guard in
   `LoginScreen.qml` and refresh `silent-login-empty-password.patch`
   with `diff -u` against the upstream `components/LoginScreen.qml`.
6. Run `./test.sh` and check Enter with empty password.

RedHat fonts are required for the intended look: the configs request
`font-family = "RedHatDisplay"`, and without the bundled fonts the greeter
falls back to Noto Sans. `install.sh` installs them like upstream; check
with `fc-match RedHatDisplay`.

Background videos `ken.mp4`, `rei.mp4`, `silvia.mp4` are omitted.
`configs/{ken,rei,silvia}.conf` are kept for reference but rely on
missing video files and will fall back to a placeholder/color.

`docs/`, `nix/`, `flake*`, `default.nix`, `change_avatar.sh` and
upstream `README.md` are not vendored.

## Network notes

- Upstream latest: 1.5.1 (2026-10-13), installed before this vendoring was
  1.4.0. No CVEs/security advisories; 1.5.x is a bug-fix release.
- Upstream installs into `/usr/share/sddm/themes/silent/`; theme edits only
  take effect there.
- Earlier manual install: `/etc/sddm.conf` has `Current=silent`,
  `InputMethod=qtvirtualkeyboard`,
  `GreeterEnvironment=QML2_IMPORT_PATH=/usr/share/sddm/themes/silent/components/,QT_IM_MODULE=qtvirtualkeyboard`.
