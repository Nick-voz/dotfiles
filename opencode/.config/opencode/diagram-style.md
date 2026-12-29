# Diagram house style

Common style for every diagram. Use **D2** by default (`d2` skill);
**Graphviz `dot`** (`graphviz` skill) only when D2 cannot express the job.

- **Palette:** Catppuccin, two norms — **Latte** for light deliverables
  (PDF, LaTeX, white pages) and **Mocha** for dark ones (slides, terminal).
- **Font:** JetBrains Mono (`/usr/share/fonts/TTF/JetBrainsMono-*.ttf`).
- **Output:** PNG by default; SVG/PDF only when explicitly asked.
- Calm surfaces, one accent (`mauve`) on 1–2 focal shapes/edges; other
  accents only when meaning needs it (red = error, green = success, ...).

## Palette

| Role | Latte (light) | Mocha (dark) |
|---|---|---|
| canvas `base` | `#eff1f5` | `#1e1e2e` |
| node fill | `#e6e9ef` (mantle) | `#313244` (surface0) |
| container fill | `#dce0e8` (crust) | `#181825` (mantle) |
| border `surface2` | `#acb0be` | `#585b70` |
| text | `#4c4f69` | `#cdd6f4` |
| muted text / edge label | `#5c5f77` | `#a6adc8` |
| edges `overlay1` | `#8c8fa1` | `#7f849c` |
| accent / focal `mauve` | `#8839ef` | `#cba6f7` |

Extra Catppuccin accents if categories need colour:

| Name | Latte | Mocha |
|---|---|---|
| red | `#d20f39` | `#f38ba8` |
| peach | `#fe640b` | `#fab387` |
| yellow | `#df8e1d` | `#f9e2af` |
| green | `#40a02b` | `#a6e3a1` |
| teal | `#179299` | `#94e2d5` |
| sky | `#04a5e5` | `#89dceb` |
| blue | `#1e66f5` | `#89b4fa` |
| lavender | `#7287fd` | `#b4befe` |

## D2

Paste the flavour block at the top of the diagram (globs set defaults for
every shape/edge; `class: accent` on the focal shape; direct properties
override the class, the class overrides the globs).

### Latte

```d2
vars: {
  d2-config: {
    layout-engine: tala
    theme: "Neutral Default"
    theme-overrides: {N7: "#eff1f5"}
  }
}

style.fill: "#eff1f5"

classes: {
  accent: {
    style.stroke: "#8839ef"
    style.stroke-width: 2
  }
}

**: {
  &leaf: true
  style.fill: "#e6e9ef"
  style.stroke: "#acb0be"
  style.stroke-width: 1.2
  style.font-color: "#4c4f69"
}

**: {
  &leaf: false
  style.fill: "#dce0e8"
  style.stroke: "#acb0be"
  style.font-color: "#5c5f77"
}

(** -> **)[*]: {
  style.stroke: "#8c8fa1"
  style.stroke-width: 1.2
  style.font-color: "#5c5f77"
}
```

### Mocha

```d2
vars: {
  d2-config: {
    layout-engine: tala
    theme: "Neutral Default"
  }
}

style.fill: "#1e1e2e"

classes: {
  accent: {
    style.stroke: "#cba6f7"
    style.stroke-width: 2
  }
}

**: {
  &leaf: true
  style.fill: "#313244"
  style.stroke: "#585b70"
  style.stroke-width: 1.2
  style.font-color: "#cdd6f4"
}

**: {
  &leaf: false
  style.fill: "#181825"
  style.stroke: "#45475a"
  style.font-color: "#a6adc8"
}

(** -> **)[*]: {
  style.stroke: "#7f849c"
  style.stroke-width: 1.2
  style.font-color: "#a6adc8"
}
```

### Render (D2)

Validate, then render PNG (the house default) with the JetBrains Mono
fonts passed on the CLI — D2 has no source-level font-family setting:

```sh
F=/usr/share/fonts/TTF
d2 validate diagram.d2
d2 --font-regular  $F/JetBrainsMono-Regular.ttf \
   --font-bold     $F/JetBrainsMono-Bold.ttf \
   --font-semibold $F/JetBrainsMono-SemiBold.ttf \
   --font-italic   $F/JetBrainsMono-Italic.ttf \
   diagram.d2 diagram.png
```

SVG/PDF only when asked — same command with a `.svg`/`.pdf` output path.
Look at the rendered PNG before delivering.

## Graphviz

Same palette through graph/node/edge defaults; accent via per-node
`color` + `penwidth`.

### Latte

```dot
digraph G {
  graph [rankdir=LR, splines=ortho, newrank=true, bgcolor="#eff1f5",
         pad=0.4, nodesep=0.55, ranksep=0.9, dpi=150,
         fontname="JetBrains Mono", fontcolor="#4c4f69"];
  node  [fontname="JetBrains Mono", fontsize=12, shape=box,
         style="rounded,filled", fillcolor="#e6e9ef", color="#acb0be",
         fontcolor="#4c4f69", penwidth=1.2, margin="0.14,0.09"];
  edge  [fontname="JetBrains Mono", fontsize=11, color="#8c8fa1",
         fontcolor="#5c5f77", arrowsize=0.7];
}
```

### Mocha

```dot
digraph G {
  graph [rankdir=LR, splines=ortho, newrank=true, bgcolor="#1e1e2e",
         pad=0.4, nodesep=0.55, ranksep=0.9, dpi=150,
         fontname="JetBrains Mono", fontcolor="#cdd6f4"];
  node  [fontname="JetBrains Mono", fontsize=12, shape=box,
         style="rounded,filled", fillcolor="#313244", color="#585b70",
         fontcolor="#cdd6f4", penwidth=1.2, margin="0.14,0.09"];
  edge  [fontname="JetBrains Mono", fontsize=11, color="#7f849c",
         fontcolor="#a6adc8", arrowsize=0.7];
}
```

Focal node: `review [color="#8839ef", penwidth=2]` (Mocha: `#cba6f7`).
Cluster: `style="rounded,filled"; fillcolor` = container fill, `color` =
border colour, `fontcolor` = muted text.

### Render (Graphviz)

```sh
dot -Tpng diagram.dot -o diagram.png
```

SVG/PDF only when asked: `-Tsvg` / `-Tpdf` with a matching output path.
Check the PNG before delivering.
