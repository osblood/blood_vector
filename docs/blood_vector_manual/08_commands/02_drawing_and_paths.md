# Drawing, Shapes & Path Commands

This page documents all **19 commands** for creating vector primitives, Bezier paths, typography, and technical dimensions (`draw.*`, `text.*`, `dimension.*`), as well as modifying geometry with Pathfinder booleans and path operations (`path.*`).

Every `draw.*` command appends the new item to the active layer, selects it automatically (`selected = [id]`), and returns `{"id": <u64>}` in `data_json`. Optional `opacity` (`0..1`) is also accepted by all `draw.*` commands via the shared style parser.

## Drawing Primitives (`draw.*`)

| Command ID | Shortcut | Parameters | Description |
|---|---|---|---|
| `draw.rect` | `M` | `{name?, x, y, w, h, rx?, ry?, fill?, stroke?, stroke_width?}` | Add a rectangle or rounded rectangle (`rx`/`ry` corner radii; defaults `160x110`, `#e8573f` fill, `2px` stroke) |
| `draw.ellipse` | `L` | `{name?, cx, cy, rx, ry?, fill?, stroke?, stroke_width?}` | Add an ellipse or circle (`ry` defaults to `rx`; defaults `rx=65`, `#14b8a6` fill) |
| `draw.polygon` | `G` | `{name?, cx, cy, radius, sides?, rotation?, fill?, stroke?, stroke_width?}` | Add a regular N-sided polygon (`sides >= 3`, default `6`; `rotation` in degrees, default `-90`) |
| `draw.star` | `S` | `{name?, cx, cy, outer_r, inner_r?, points?, fill?, stroke?, stroke_width?}` | Add a star polygon (`points >= 3`, default `5`; `inner_r` defaults to `outer_r * 0.42`) |
| `draw.line` | `\` | `{name?, x1, y1, x2, y2, stroke?, stroke_width?}` | Add a stroked line segment (default `fill="none"`, `#1e293b` stroke, `3px` width) |
| `draw.path` | `P` | `{name?, d, fill?, stroke?, stroke_width?}` | Add a Bezier path parsed from an SVG `d` string (`M/L/H/V/C/S/Q/T/A/Z`) |
| `draw.text` | `T` | `{name?, x, y, content, font_size?, bold?, fill?}` | Add a vector text item (`font_size >= 6`, default `36`; `bold` defaults to `true`) |
| `draw.dimension` | `D` | `{x1, y1, x2, y2, offset?, kind?, unit?, precision?}` | Add a linear, radius, or angle dimension annotation (`offset` default `-28`, `kind`: `linear\|radius\|angle`, `unit`: `px\|mm\|in`, `precision`: `0..3`) |

### Examples: Primitives, SVG Path, and Annotations

```sh
hvector run \
  --cmd draw.rect --params '{"name":"Card","x":60,"y":60,"w":240,"h":140,"rx":16,"fill":"#1e293b","stroke":"#38bdf8","stroke_width":2}' \
  --cmd draw.path --params '{"name":"Wave","d":"M60 260 C140 200 220 320 300 260","fill":"none","stroke":"#f43f5e","stroke_width":4}' \
  --cmd draw.dimension --params '{"x1":60,"y1":60,"x2":300,"y2":60,"offset":-24,"kind":"linear","unit":"px","precision":0}' \
  --out card.bvec --export card.png
```

## Text & Dimension Updates (`text.*`, `dimension.*`)

<!-- mdbooklet:avoid-break-start -->
| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `text.update` | Type | `{content?, font_size?, letter_spacing?, bold?}` | Update content, font size (`8..240`), letter spacing (`-8..40`), or bold weight on selected text items |
| `dimension.update` | Draw | `{unit?, precision?, kind?}` | Update unit (`px\|mm\|in`), decimal precision (`0..3`), or kind (`linear\|radius\|angle`) on selected dimension items |
<!-- mdbooklet:avoid-break-end -->

### Example: Styling Selected Text and Dimensions

```json
[
  { "cmd": "draw.text", "params": { "x": 80, "y": 140, "content": "BLOOD VECTOR", "font_size": 32, "fill": "#0f172a" } },
  { "cmd": "text.update", "params": { "font_size": 52, "letter_spacing": 3.5, "bold": true } },
  { "cmd": "draw.dimension", "params": { "x1": 80, "y1": 180, "x2": 380, "y2": 180, "offset": 28 } },
  { "cmd": "dimension.update", "params": { "unit": "mm", "precision": 2, "kind": "linear" } }
]
```

## Pathfinder & Path Operations (`path.*`)

Boolean commands (`path.union`, `path.subtract`, `path.intersect`, `path.exclude`) require at least two selected shapes, replace them with the resulting compound path, select the new item, and return `{"id": <u64>}` in `data_json`.

| Command ID | Parameters | Description |
|---|---|---|
| `path.union` | `{}` | Unite the first two selected shapes into one merged path |
| `path.subtract` | `{}` | Subtract the second selected shape from the first |
| `path.intersect` | `{}` | Keep only the overlapping area of the first two selected shapes |
| `path.exclude` | `{}` | XOR-exclude the overlapping area of the first two selected shapes |
| `path.offset` | `{delta}` | Expand (`delta > 0`) or inset (`delta < 0`) selected shape outlines by `delta` px (default `8.0`) |
| `path.simplify` | `{eps?}` | Reduce vertices on selected paths using Ramer-Douglas-Peucker simplification (`eps >= 0.2`, default `2.0`) |
| `path.reverse` | `{}` | Reverse subpath winding direction on selected items |
| `path.convert_to_path` | `{}` | Convert selected primitive shapes (`Rect`, `Ellipse`, `Polygon`, `Star`, `Line`, `Text`) into editable Bezier paths |
| `path.outline_stroke` | `{}` | Expand a stroked item's stroke into a filled outline path |

### Example: Pathfinder Boolean & Offset Pipeline

```json
[
  { "cmd": "draw.rect", "params": { "name": "Base", "x": 120, "y": 120, "w": 180, "h": 180, "rx": 24, "fill": "#3b82f6" } },
  { "cmd": "draw.ellipse", "params": { "name": "Cutout", "cx": 210, "cy": 210, "rx": 54, "fill": "#ffffff" } },
  { "cmd": "select.all", "params": {} },
  { "cmd": "path.subtract", "params": {} },
  { "cmd": "path.offset", "params": { "delta": 6.0 } }
]
```
