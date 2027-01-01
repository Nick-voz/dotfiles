# opencode — config + skills

`stow opencode` links into `~/.config/opencode/`:

- `opencode.json` — server config: default model and agent model tiers
  (root default DeepSeek V4.1 Flash at `high` reasoning; `plan` and the
  `planner` subagent DeepSeek V4 Pro; `explore` the cheap Muse Ember;
  `vision` subagent Gemini 4 Argon for image input/OCR, with edit, shell,
  and subagent denied);
  permission rules (V2 `permissions` list; shell patterns end in ` *`
  so they match the bare command too; git status/diff/log, ls/pwd are
  `allow`; git push/commit/add are `ask`; the base policy already
  allows everything else), the
  `firefox-devtools` MCP server (`npx -y @mozilla/firefox-devtools-mcp@latest`
  with `--auto-profile`) and the `nelson` remote MCP server at
  `http://localhost:8766/mcp` — the nelson-mcp LibreOffice extension,
  installed outside dotfiles via `unopkg add` from the release `.oxt`;
  it serves only while LibreOffice is open; and the `gimp-mcp` MCP server
  (`gimp-mcp serve`), installed outside dotfiles via
  `uv tool install gimp-mcp`; its GIMP 3.2 bridge plug-in lives in
  `~/.config/GIMP/3.2/plug-ins/gimp-mcp-bridge` (`gimp-mcp setup
  --clients none`), and GIMP must be restarted after a plug-in update.
  The `blender` MCP server (`blender-mcp`) is the official Blender Lab
  server, installed via `uv tool install
  "git+https://projects.blender.org/lab/blender_mcp.git#subdirectory=mcp"`;
  its `mcp` extension lives in
  `~/.config/blender/5.3/extensions/user_default/mcp` (release
  `mcp-1.0.3.zip` via `blender --command extension install-file -r
  user_default -e`). The add-on auto-starts the bridge on
  `127.0.0.1:9876` while Blender is open, so Blender's *Allow Online
  Access* preference must stay enabled (`use_online_access` saved in
  `userpref.blend`).
  Subagent models apply strictly; a primary agent's `model` is only a
  preference — switching agent in a live session keeps its model
  (docs/agents), so the `planner` subagent is the enforced planning
  path.
- Firefox MCP `--firefox-arg=--class --firefox-arg=firefox-mcp`: WM_CLASS
  of the MCP window becomes `firefox-mcp`, which is how awesome keeps
  its title changes out of the firefox focus grab (`awesome/AGENTS.md`).
  Firefox honors this only as double-dash `--class` (X11, checked on 159).
  Applies after an OpenCode restart; a stale old-class MCP firefox holding
  the profile must be killed first, or the new launch fails on the lock.
- Firefox MCP `--auto-profile`: persistent dedicated profile under
  `~/.firefox-devtools-mcp/` — log in once per site (e.g. Moodle);
  cookies and saved logins survive restarts. It is isolated from the
  everyday profile by design; passwords are never readable by the agent.
- `AGENTS.md` — global instructions: model tiers, Plan-mode skill
  loading, subagent-delegation rules and the
  verified tool inventory (topdf/pandoc+eisvogel, poppler/qpdf/gs,
  silicon, ImageMagick/GIMP, diagrams d2+graphviz, LibreOffice headless,
  archive and
  terminal utils) — inlined, not referenced, so sessions need no
  project files to know the tools; OpenCode loads it into every session
  everywhere, watches it, applies edits live.
  Not ignored by `.stowrc` — its pattern is anchored to the package root,
  so only `opencode/AGENTS.md` itself stays unstowed.
- `skills/plan-dialogue/` — local (not vendored) interactive planning
  protocol: one focused question per message, explicit assumptions ledger,
  progressive depth L0-L3 (frame → approach → aspects → stages), replies
  scoped to the current topic, full staged plan only at final
  confirmation. All replies use ASD-STE100 Simplified Technical English
  style and can load the `asd-ste100` skill for dictionary checks.
  For images, the skill sends absolute paths to the `vision` subagent
  because the text-only planning model cannot see attachments. It also
  requires checking documentation, manuals, specs, or relevant articles
  (with cited source) for version-dependent facts; other research stays
  optional at the agent's discretion.
  Global `AGENTS.md` tells Plan mode to load it explicitly.
  Experimental while the built-in `plan` prompt stays untouched (its base
  prompt still pushes terse replies).
- `skills/superproductivity/` — local skill teaching the agent to manage
  tasks through the `sp` CLI (package `scripts`, Local REST API of the
  Super Productivity desktop app): commands, dates, subtasks, limits
  (no timers/time logging, no estimates, no repeats) and error handling.
  The matching tv channel is documented in `tv/AGENTS.md`.
- `skills/beamer/` — vendored Beamer LaTeX slide skill from
  <https://github.com/Noi1r/beamer-skill> (the `beamer/` dir). OpenCode
  auto-discovers skills at `~/.config/opencode/skills/<id>/SKILL.md`.
- `diagram-style.md` — house style for diagrams, shared by the `d2` and
  `graphviz` skills: Catppuccin in two norms (Latte for light
  deliverables, Mocha for dark), JetBrains Mono (D2 via CLI `--font-*`
  flags, Graphviz via fontconfig `fontname`), PNG output by default;
  palette tables plus copy-paste D2 / DOT snippets.
- `skills/humanizer/` — vendored anti-AI-writing skill from
  <https://github.com/jooray/humanizer> (54 patterns, voice calibration,
  Slovak/Czech section; SKILL.md at repo root, plus the
  `scripts/forensic_residue.py` tool for mechanical residue cleanup
  on drafts).
- `skills/asd-ste100/` — vendored ASD-STE100 Simplified Technical
  English (Issue 9) writing/checking skill from
  <https://github.com/nuelcyoung/asd-ste100>. `SKILL.md` and
  `references/dictionary-access.md` were locally patched to check the
  converted official Issue 9 workspace first. A local
  `references/russian-instructions.md` adds an STE-inspired Russian
  instructions guide (no compliance claims), and `SKILL.md` now also triggers
  on Russian instructions. The workspace
  (`assets/ASD-STE100_ISSUE9/`, Markdown + manifest, no PDF) is
  gitignored because the standard is copyrighted; the original PDF lives
  at `~/Documents/ASD-STE100_ISSUE9.pdf`. Re-vendoring wipes the patch
  and workspace; regenerate with `read-pdfs` from that PDF.
- `skills/read-pdfs/` — vendored token-efficient PDF reader from
  <https://github.com/brainqub3/read-pdfs> (the `skills/read-pdfs/`
  dir): converts a PDF once to a Markdown workspace, figures become
  `[[fig:pN:M]]` placeholders, `render_page.py` PNGs only the needed
  page. Deps live in the skill's `.venv/` (untracked, gitignored);
  SKILL.md and its references were locally patched to call scripts via
  `<skill-dir>/.venv/bin/python`, and `pdf_to_markdown.py` gained a
  `_ocr_lang_available()` guard — pymupdf4llm defaults to `use_ocr=True`
  and hard-fails the whole structured pass when tesseract lacks
  `eng.traineddata` (the box initially shipped only afr/osd; eng+rus
  installed since via tesseract-data-eng/rus). Re-vendoring loses
  both patches; reapply them (and `python3 -m venv .venv &&
  .venv/bin/pip install -r requirements.txt`).
- `skills/groundcheck/` — vendored evidence-grounded claim-verification
  skill from <https://github.com/zhjai/groundcheck> (v0.1.2, MIT):
  extracts atomic claims, grounds each in dated evidence (tests, docs,
  source, web, RAG), emits a Claim Ledger with verdicts and actions
  `keep/revise/retract/send_back`. Repo `interop/` is copied inside the
  skill dir and the two `../../interop/` links in `SKILL.md` are
  patched to `interop/`; re-vendoring loses that patch.
- `skills/d2/` — vendored D2 diagram skill from
  <https://github.com/d2lang/d2> (`skills/d2/` dir: `SKILL.md` +
  `references/`): declarative text → architecture, sequence, SQL/UML
  and animated diagrams; loops `d2 validate` → render PNG → visual
  review. The `d2` renderer (0.12.1) is installed via pacman outside
  dotfiles; it is the default diagram tool. Local patch: **Fallback**
  line pointing to the `graphviz` skill and a **House style** line
  pointing to `diagram-style.md`; re-vendoring loses both.
- `skills/graphviz/` — vendored Graphviz DOT skill from
  <https://github.com/markdown-viewer/skills> (CC-BY-4.0), pinned at
  `ee9acf158600` — the last revision before the repo dropped the
  `graphviz/` skill in its `documd-visuals` refactor. `SKILL.md` +
  `references/syntax.md`; Graphviz `dot` 16.1.3 stays installed via
  pacman as the D2 fallback. Local patches: a "D2 first, Graphviz as
  fallback" routing section, a CLI render/review workflow (`dot -Tpng`
  default, JetBrains Mono for Cyrillic, GOST 19.701 block symbols) and a
  House style line pointing to `diagram-style.md`. Re-vendoring means
  fetching `graphviz/` at that commit and reapplying the patch.

## cli.json — TUI settings, tracked but never stowed

- `keybinds.prompt.paste` = `ctrl+v,super+v`: OpenCode then reads the
  system clipboard itself (text or image → attachment). `super+v`
  matches the machine-wide "win+v pastes, ctrl+v never does" rule
  (`xremap`); on a text clipboard kitty's own paste still supplies the
  text; the image-only case is routed to this keybind by
  `scripts/smart-paste` (`kitty/AGENTS.md`). `ctrl+v` is kept as the
  macOS fallback: Mac terminal apps swallow Cmd+V before OpenCode can
  see it, so press Control+V there.
- The live file is service-owned: the running service rewrites it on
  settings changes and replaces any symlink with a regular file.
- `.stowrc`'s `--ignore=cli\.json$` keeps it unlinked; the repo copy is
  a backup of intent only.
- After changing TUI settings, resync manually:
  `cp ~/.config/opencode/cli.json opencode/.config/opencode/`

## Untracked live files (machine-local by design)

- `package.json`, `package-lock.json`, `node_modules/` — plugin deps,
  auto-managed by OpenCode; its own `.gitignore` there excludes them.
- `service.json`; auth, session db and logs live under
  `~/.local/share/opencode/`.

## Updating vendored skills

Beamer:

```sh
git clone --depth 1 https://github.com/Noi1r/beamer-skill /tmp/beamer-skill
rm -rf opencode/.config/opencode/skills/beamer
cp -r /tmp/beamer-skill/beamer opencode/.config/opencode/skills/
rm -rf /tmp/beamer-skill
stow -R opencode
```

Humanizer — SKILL.md sits at the repo root (not in a `skills/` subdir):

```sh
git clone --depth 1 https://github.com/jooray/humanizer /tmp/humanizer
rm -rf opencode/.config/opencode/skills/humanizer
mkdir -p opencode/.config/opencode/skills/humanizer
cp -r /tmp/humanizer/. opencode/.config/opencode/skills/humanizer/
rm -rf opencode/.config/opencode/skills/humanizer/.git* /tmp/humanizer
stow -R opencode
```

Asd-ste100 — re-vendoring wipes the local patch and the gitignored
workspace (regenerate it from `~/Documents/ASD-STE100_ISSUE9.pdf` with
the read-pdfs skill, then reapply the dictionary-access patch):

```sh
git clone --depth 1 https://github.com/nuelcyoung/asd-ste100 /tmp/asd-ste100
rm -rf opencode/.config/opencode/skills/asd-ste100
mkdir -p opencode/.config/opencode/skills/asd-ste100
cp -r /tmp/asd-ste100/. opencode/.config/opencode/skills/asd-ste100/
rm -rf opencode/.config/opencode/skills/asd-ste100/.git /tmp/asd-ste100
stow -R opencode
```

Read-pdfs — re-vendoring wipes `.venv/` and the local patches (see above):

```sh
git clone --depth 1 https://github.com/brainqub3/read-pdfs /tmp/read-pdfs
rm -rf opencode/.config/opencode/skills/read-pdfs
cp -r /tmp/read-pdfs/skills/read-pdfs opencode/.config/opencode/skills/
rm -rf /tmp/read-pdfs
cd opencode/.config/opencode/skills/read-pdfs
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
cd ~/dotfiles && stow -R opencode
```

Groundcheck — the repo keeps `SKILL.md` under `skills/groundcheck/`
and the Claim Ledger schema under root `interop/`; the local copy moves
`interop/` into the skill dir and patches the two relative links in
`SKILL.md`:

```sh
git clone --depth 1 https://github.com/zhjai/groundcheck /tmp/groundcheck
rm -rf opencode/.config/opencode/skills/groundcheck
mkdir -p opencode/.config/opencode/skills/groundcheck
cp -r /tmp/groundcheck/skills/groundcheck/SKILL.md \
  /tmp/groundcheck/interop /tmp/groundcheck/LICENSE \
  opencode/.config/opencode/skills/groundcheck/
rm -rf /tmp/groundcheck
sed -i 's|(\.\./\.\./interop/claim-ledger\.md)|(interop/claim-ledger.md)|g' \
  opencode/.config/opencode/skills/groundcheck/SKILL.md
cd ~/dotfiles && stow -R opencode
```

D2 — `skills/d2/` lives inside the repo's `skills/` subdir; re-vendoring
wipes the local Fallback line (see above):

```sh
git clone --depth 1 https://github.com/d2lang/d2 /tmp/d2
rm -rf opencode/.config/opencode/skills/d2
cp -r /tmp/d2/skills/d2 opencode/.config/opencode/skills/
rm -rf /tmp/d2
cd ~/dotfiles && stow -R opencode
```

Graphviz — the upstream repo no longer ships `graphviz/`, so pin the last
revision that did; the copy fetches raw files because the dir is gone from
the default branch:

```sh
mkdir -p opencode/.config/opencode/skills/graphviz/references
B=https://raw.githubusercontent.com/markdown-viewer/skills/ee9acf158600
curl -sL "$B/graphviz/SKILL.md" \
  -o opencode/.config/opencode/skills/graphviz/SKILL.md
curl -sL "$B/graphviz/references/syntax.md" \
  -o opencode/.config/opencode/skills/graphviz/references/syntax.md
# then reapply the routing + CLI workflow patch to SKILL.md
cd ~/dotfiles && stow -R opencode
```
