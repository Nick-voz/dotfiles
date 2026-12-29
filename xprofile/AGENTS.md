# xprofile — X session startup

`.xprofile` is sourced by SDDM's Xsession before the WM. It runs the
`graphical-login.target` wrapper that pulls in the infra units
(`graphical-session.target`) and imports DISPLAY/XAUTHORITY/cursor plus
`SUDO_ASKPASS`/`SSH_ASKPASS` into systemd and D-Bus so user units and
GUI apps get the askpass helper for ssh too. `.Xresources` holds X
resources.

Unit details: `systemd/AGENTS.md`.
