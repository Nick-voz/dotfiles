# Global instructions

## Model tiers (set in global opencode.json)

- Main work: `build` and `general` on the main model
  (`opencode-go/deepseek-v4.1-flash#high`); a child with no configured model
  inherits the parent's.
- Heavy planning: `plan` and the `planner` subagent on
  (`opencode-go/deepseek-v4-pro`), read-only.
- Throwaway lookups: `explore` subagent on the weak model
  (`opencode-go/muse-ember-1.1`).
- Images: `vision` subagent on `opencode-go/gemini-4-argon`; it reads
  image paths and returns a text report (OCR, layout, visual details).

## Plan mode

- In Plan mode, load the `plan-dialogue` skill before the first reply and
  follow it for the whole planning conversation.

## Subagent delegation

- When a task splits into 2+ independent pieces (separate modules,
  per-file review, unrelated research questions), launch `subagent`
  calls with `background: true` — one per piece — and combine results.
  Prefer this over sequential grep/read wandering across areas.
- Complex or ambiguous multi-file task: launch `planner` first with
  the full goal and paths; then execute its plan yourself or split it
  across `general` children. Skip planning for small obvious edits.
- Cheap read-only digging (where is X, what files match Y) goes to
  `explore`, not to your own main-model context.
- Images: when the current model cannot see them, use the `vision`
  subagent with the absolute image path(s) and a specific question.
- Delegate only what does not depend on your current context. A child
  starts empty: its prompt must be self-contained — goal, exact paths,
  relevant conventions, expected output shape.
- Do not delegate a single small step, or anything you can answer from
  context you already hold; restating context costs more than doing.
- Do not run parallel children editing overlapping files. Parallel
  work is for reads, research, and disjoint file sets.
- `explore` for read-only code/web search; `general` for multi-step
  work. While a background child runs, keep doing independent work;
  never poll for it.

## Verified tools (this machine, Oct–Nov 2026)

Project `AGENTS.md` rules override this section; explicit project bans
(e.g. no PDF builds in `~/Documents/rgpu/webinar/`) stay in force.

- md→PDF: `topdf FILE.md [key=value ...] [-- raw-pandoc-args]`
  (`~/.local/bin/topdf`) — pandoc + eisvogel + xelatex; bare `key=value`
  become pandoc metadata; author defaults to `Возисов Н.С.`, date to
  today dd.mm.yyyy. Runs detached: returns at once, PDF lands when
  pandoc finishes; `-F` converts in foreground — prefer
  `topdf -F <file.md>`.
- Cyrillic `~~strikeout~~` silently disappears under xelatex (soul
  limitation) — fix: `topdf -F FILE.md strikeout=true --
  --pdf-engine=lualatex` (eisvogel then loads lua-ul). Emoji are tofu
  boxes under both engines — keep them out of documents.
- TeX Live 2026: `xelatex`, `lualatex`, `pdflatex`, `latexmk`, beamer,
  `soul.sty`. pandoc templates in `~/.local/share/pandoc/templates/`
  (`eisvogel.latex`, `eisvogel.beamer`), found by name;
  `--pdf-engine=xelatex` is mandatory — without it images/fonts break.
  Beamer from md: `pandoc x.md -o x.pdf -t beamer --template=eisvogel
  --pdf-engine=xelatex`.
- PDFs: poppler-utils — `pdfinfo` page counts, `pdftotext [-layout]`,
  `pdfimages`, `pdftoppm` page→PNG, `pdfseparate`/`pdfunite`; `qpdf`
  for structural edits, `gs` for compression. Scans without a text
  layer give empty `pdftotext`; tesseract 5.5 now has `eng` and `rus`
  traineddata (tesseract-data-eng/rus) for OCR. To read a PDF as an
  agent without burning context, use the `read-pdfs` skill (md
  workspace + per-page PNG render). Two-column ФИПИ PDFs: physical
  pages are twice the printed ones.
- Code screenshots: `silicon` 0.5.2, house style:

  ```
  silicon --font "JetBrains Mono" --theme "OneHalfLight" --background "#FFFFFF" \
          --pad-vert 34 --pad-horiz 34 --line-pad 4 -l python -o out.png in.py
  ```

  `--window-title` caption; `--line-offset N` + `sed -n '10,25p'`
  fragment for mid-file numbering; `--highlight-lines 6-22` dims the
  rest; `-l bash` over `<(python3 file.py)` captures run output.
- Images: ImageMagick 7.1 — call as `magick`; GIMP 3.2.6 — batch via
  Script-Fu. Diagrams: D2 first (`d2` skill); Graphviz `dot`
  (`graphviz` skill) only when D2 can't: exact ranks/ports/invisible
  nodes, Graphviz-only shapes, other layout engines
  (neato/fdp/sfdp/twopi), very large graphs. House style:
  `~/.config/opencode/diagram-style.md` — Catppuccin Latte (light) /
  Mocha (dark), JetBrains Mono, PNG output.
- Office: LibreOffice 26.2 headless converts formats (`soffice
  --headless --convert-to csv <file.ods>`); if the GUI is open the
  headless call may attach to it instead. No openpyxl/pandas/odfpy —
  `.xlsx`/`.ods` are zips, inspect with `unzip -l` or convert.
- Archives: `zip`/`unzip`, `7z`, `unrar`. Terminal: `rg`, `fd`, `bat`,
  `eza`, `jq`, `fzf`, `rename`; `tldr` (tealdeer) needs one-time
  `tldr --update` before use. Toolchains: python3, node/npm,
  gcc/make/cmake, cargo/rustc.
- Remote sudo: `rsudo HOST 'cmd'` takes the sudo password from the
  Vaultwarden automation profile (scoped to `homelab/ssh-sudo`); if
  locked run `bw-automation-unlock` (askpass dialog, key in tmpfs).
  Never raw `ssh HOST sudo`; details/host onboarding —
  `~/dotfiles/scripts/AGENTS.md`.
