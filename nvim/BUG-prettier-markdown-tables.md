# prettier breaks pandoc column widths in markdown tables

Status: open, workaround in place (2026-12-20).

## Symptom

- A markdown pipe table with a narrow first column (URLs) renders fine in
  the PDF built by `topdf`.
- After the file is saved in nvim, the first column is squeezed and long
  URLs overlap the next column.
- The cause is not the alignment itself: pandoc reads the column widths
  from the separator row, and prettier rewrites that row on every save.

## Cause

1. `lazyvim.json` enables `lazyvim.plugins.extras.lang.markdown`.
2. The extra configures conform:
   `formatters_by_ft.markdown = { "prettier", "markdownlint-cli2",
   "markdown-toc" }`
   (`~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/extras/lang/markdown.lua`).
3. LazyVim's default `vim.g.autoformat = true` formats on `BufWritePre`.
4. `prettier` (mason, `~/.local/share/nvim/mason/bin/prettier`, 3.9.5)
   reformats markdown tables: it pads every cell to the widest cell of its
   column and rewrites the separator row to match.
5. pandoc takes pipe-table column widths from the relative dash counts in
   that row, so a hand-tuned wide column collapses to the width of its
   longest cell. URLs do not wrap or hyphenate in plain text, so they
   overflow into the next column.

`markdownlint-cli2` and `markdown-toc` do not touch column widths.

## Reproduce

Fixture `repro.md` (first column deliberately wide):

```markdown
---
title: "Repro: prettier ломает ширину колонок"
date: 20.12.2026
---

## Таблица

| Адрес                     | Аннотация                                                                               | Потенциал для тренда              |
| :------------------------ | :-------------------------------------------------------------------------------------- | :-------------------------------- |
| fipi.ru                   | Открытые банки заданий ЕГЭ и ОГЭ, демоверсии, кодификаторы, навигатор подготовки        | Оценивание по эталону            |
| sdamgia.ru                | «Сдам ГИА»: каталоги заданий ЕГЭ, ОГЭ и ВПР по информатике с разбором, пробные варианты | Тематические подборки             |
```

```sh
topdf -F repro.md fontsize=10pt          # renders fine
~/.local/share/nvim/mason/bin/prettier --stdin-filepath repro.md < repro.md > pretty.md
topdf -F pretty.md fontsize=10pt         # sdamgia.ru overlaps the annotation column
```

Measured first-column share: 17.2 % before prettier, 8.5 % after.
In nvim the same rewrite happens on `:w` (format on save).

## Expected

The table keeps the authored column widths.

## Actual

The first column shrinks to the width of its longest cell and the URL text
overflows into the annotation column.

## Workarounds

- Addresses as markdown links — `[fipi.ru](https://fipi.ru)`. The raw cell
  text becomes long, prettier aligns by source text, and the column stays
  wide (verified: 30 % share, no overlap). Fragile: it depends on the link
  being longer than the surrounding cells.
- `.prettierignore` with `*.md` in the directory prettier runs from. Conform
  calls `prettier --stdin-filepath $FILENAME`, cwd is the nearest prettier
  config or `package.json` root; the file stays byte-identical (verified).
- Restore the separator rows by hand after every save.

## Fix options (not applied)

1. Drop prettier for markdown, keep the other two formatters. Use a
   function, not a list: list values merge index-wise through lazy's opts
   merge and produce garbage.

   ```lua
   {
     "stevearc/conform.nvim",
     opts = {
       formatters_by_ft = {
         markdown = function() return { "markdownlint-cli2", "markdown-toc" } end,
         ["markdown.mdx"] = function() return { "markdownlint-cli2", "markdown-toc" } end,
       },
     },
   }
   ```

2. No format on save for markdown (manual `<leader>cf` stays):

   ```lua
   vim.api.nvim_create_autocmd("FileType", {
     pattern = { "markdown", "markdown.mdx" },
     callback = function(args) vim.b[args.buf].autoformat = false end,
   })
   ```

3. The same, scoped to one repository (e.g. `~/Documents/rgpu`).

## Environment

- nvim 0.13.0, LazyVim with extras: markdown, json, python, toml,
  typescript, mini-surround, mini-move
- conform.nvim `016802d`, prettier 3.9.5 (mason)
- pandoc 3.11, eisvogel template, xelatex (TeX Live 2026), `topdf`

## Where it bit

`~/Documents/rgpu/e-resources-prospects`, assignment 10 (2026-12-20):
tables of URLs with long annotations, rebuilt and re-submitted after every
prettier pass.
