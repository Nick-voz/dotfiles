# librecad — LibreCAD settings

LibreCAD 2.2.1.6 is Qt5; `QT_QPA_PLATFORMTHEME=gtk3` (`xdg/.profile`)
does not give it the GTK palette, so the app is themed with its own
custom Qt style sheet:

- `LibreCAD.conf` sets `[Widgets] AllowStyle=1`, `Style=Fusion`,
  `AllowTheme=1` (themed Papirus toolbar icons; the bundled dark icons
  vanish on the dark chrome) and `StyleSheet=` pointing at
  `catppuccin-mocha.qss` (an absolute path — LibreCAD feeds the value
  straight to `QFile`, no `~` expansion). `[LayerTree]` overrides the
  model's hardcoded white/light-gray row colors to Catppuccin surfaces.
- `catppuccin-mocha.qss` is the Catppuccin Mocha palette with the mauve
  accent matching the GTK theme; menubar/toolbars/docks/statusbar use
  the Mantle and Crust tones, controls and item views use Base/Surface.
  LibreCAD keeps its own black drawing canvas. `QG_CommandEdit` needs
  its own selector because it sets a selection-only style sheet.

After editing the QSS, reload it in LibreCAD with `Ctrl+T` (Options →
Reload Style Sheet); config changes in `LibreCAD.conf` need an app
restart.

## Machine-local config

LibreCAD rewrites `LibreCAD.conf` on exit with window geometry, dock
layout, recent files and last paths. To keep that state out of the repo:

- `LibreCAD.conf` is tracked as a seed only and ignored by `.stowrc`
  (`--ignore=LibreCAD\.conf$`), alongside `opencode`'s `cli.json`.
- The live file is a regular file at `~/.config/LibreCAD/LibreCAD.conf`;
  `~/.config/LibreCAD` must be a real directory with per-file symlinks
  (only `catppuccin-mocha.qss` is linked into it). Don't let stow fold
  the directory into one symlink; if `~/.config/LibreCAD` is recreated,
  `mkdir -p ~/.config/LibreCAD` before re-stowing.
- Seed or restore the live file with:
  `cp ~/dotfiles/librecad/.config/LibreCAD/LibreCAD.conf ~/.config/LibreCAD/`
- Don't copy the live file back wholesale: it contains runtime state.
  Port intended setting changes into the repo copy manually.
