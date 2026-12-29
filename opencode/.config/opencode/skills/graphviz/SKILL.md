---
name: graphviz
description: Create directed/undirected graphs using DOT language with automatic layout. Best for dependency trees, call graphs, package hierarchies, and module relationships requiring fine-grained edge routing.
metadata:
  author: Graphviz is powered by Markdown Viewer — the best multi-platform Markdown extension (Chrome/Edge/Firefox/VS Code) with diagrams, formulas, and one-click Word export. Learn more at https://docu.md
---

# Graphviz DOT Diagram Generator

## When to use — D2 first, Graphviz as fallback

The default diagram tool here is **D2** (the `d2` skill). Reach for Graphviz
`dot` only when D2 cannot express the job:

- exact rank/position control: `{rank=same}`, `constraint=false`, `minlen`,
  invisible layout nodes and edges, explicit ports (`a:e -> b:w`);
- Graphviz-only symbols and labels: `peripheries=2`, `shape=record` /
  HTML-table labels, the wider `shape` catalog (`component`, `folder`,
  `house`, `point`, ...);
- non-hierarchical layout engines: `neato`, `fdp`, `sfdp`, `twopi`, `circo`,
  or fixed `pos` with `neato -n`;
- very large graphs (100+ nodes).

Otherwise stay with D2.

## CLI workflow (render + review)

**House style:** `~/.config/opencode/diagram-style.md` — Catppuccin Latte
(light) / Mocha (dark) palette, JetBrains Mono (`fontname="JetBrains Mono"`),
PNG output.

`dot` is installed; write `diagram.dot`, render it, and look at the PNG:

```bash
dot -Tpng diagram.dot -o diagram.png    # PNG is the house default
dot -Tsvg diagram.dot -o diagram.svg    # only when asked
```

- Syntax errors come back on stderr with line numbers — fix and rerun.
- Always inspect the rendered PNG before delivering (arrows, crossings,
  clipped labels).
- Cyrillic labels: set `fontname="JetBrains Mono"` on `graph`, `node` and
  `edge` (it has Cyrillic glyphs; `Arial` also works).
- GOST 19.701-style block diagrams: `rankdir=TB`, `splines=ortho`, ellipse
  for start/end, `shape=parallelogram` for I/O, `shape=diamond` for
  decisions, `shape=box` for process, `peripheries=2` for predefined
  process; force branches with `{rank=same}` plus invisible nodes
  (`~/Documents/rgpu/numerical-methods/imgs/*.dot` are working examples).

> For Markdown embedding, use ` ```dot ` as the code fence identifier, NOT
> ` ```graphviz `.

**Quick Start:** Choose `digraph` (directed) or `graph` (undirected) → Define nodes with attributes (shape, color, label) → Connect with `->` or `--` → Set layout (rankdir, spacing) → Wrap in ` ```dot ` fence. Default: top-to-bottom (`rankdir=TB`), cluster names must start with `cluster_`, use semicolons.

---

## Critical Syntax Rules

### Rule 1: Cluster Naming
```
❌ subgraph backend { }      → Won't render as box
✅ subgraph cluster_backend { }  → Must start with cluster_
```

### Rule 2: Node IDs with Spaces
```
❌ API Gateway [label="API"];    → Invalid ID
✅ "API Gateway" [label="API"];  → Quote the ID
✅ api_gateway [label="API Gateway"];  → Use underscore ID
```

### Rule 3: Edge Syntax Difference
```
digraph: A -> B;   → Directed arrow
graph:   A -- B;   → Undirected line
```

### Rule 4: Attribute Syntax
```
❌ node [shape=box color=red]    → Missing comma
✅ node [shape=box, color=red];  → Comma separated
```

### Rule 5: HTML Labels
```
✅ shape=plaintext for HTML labels
✅ Use < > not " " for HTML content
```

---

## Common Pitfalls

| Issue | Solution |
|-------|----------|
| Nodes overlapping | Increase `nodesep` and `ranksep` |
| Poor layout | Change `rankdir` or add `{rank=same}` |
| Edges crossing | Use `splines=ortho` or adjust node order |
| Cluster not showing | Name must start with `cluster_` |
| Label not displaying | Check quote escaping |

---

## Output Format

````markdown
```dot
digraph G {
    [diagram code]
}
```
````

---

## Related Files

> For advanced layout control and complex styling, refer to references below:

- [syntax.md](references/syntax.md) — Layout control (rankdir, splines, rank), HTML labels, edge styles, cluster subgraphs, and record-based nodes
