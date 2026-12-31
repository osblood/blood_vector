# CLI and Automation

`hvector` provides a complete headless command-line interface designed for CI pipelines, asset generation, format conversion, and AI agent workflows.

## Subcommand Reference

| Subcommand | Syntax | Purpose |
|---|---|---|
| `new` | `hvector new OUT [--preset empty\|poster\|shapes] [--width W] [--height H] [--title T]` | Create a new `.bvec`, `.bvecz`, `.svg`, `.pdf`, or raster file |
| `info` | `hvector info FILE [--json]` | Print artboard dimensions, layer list, and item counts |
| `render` | `hvector render IN OUT [--width W] [--height H] [--scale S] [--quality Q] [--bg #hex\|transparent]` | Rasterize a vector file to `.png`, `.jpg`, `.bmp`, or `.qoi` |
| `convert` | `hvector convert IN OUT [--width W] [--height H] [--scale S]` | Convert between `.bvec`, `.bvecz`, `.svg`, `.pdf`, and raster formats |
| `run` | `hvector run [--in FILE] [--cmd ID [--params JSON]]... [--out FILE] [--export FILE]` | Execute one or more engine commands sequentially and save/export |
| `batch` | `hvector batch SCRIPT.json [--in FILE] [--out FILE] [--export FILE]` | Run a JSON array of commands atomically as one undo step |
| `commands` | `hvector commands [--json]` | List every registered command ID, shortcut, and parameter schema |

## Engine Command Catalog

All commands accept a JSON parameter object (default `{}`) and return `CommandResult { ok, message, data_json }`.

| Category | Command IDs |
|---|---|
| Document | `doc.new`, `doc.demo_poster`, `doc.demo_shapes`, `doc.info`, `doc.set_title`, `doc.resize_artboard` |
| Draw | `draw.rect`, `draw.ellipse`, `draw.polygon`, `draw.star`, `draw.line`, `draw.path`, `draw.text` |
| Selection | `select.item`, `select.all`, `select.none` |
| Edit & History | `edit.undo`, `edit.redo`, `edit.delete`, `edit.duplicate` |
| Transform | `transform.translate`, `transform.scale`, `transform.rotate` |
| Style | `style.set_fill`, `style.set_stroke`, `style.set_opacity` |
| Arrange | `arrange.bring_front`, `arrange.send_back`, `arrange.align` |
| Pathfinder | `path.union`, `path.subtract`, `path.intersect`, `path.exclude`, `path.offset` |
| Layers | `layer.add`, `layer.toggle_visible`, `layer.toggle_locked` |
| View | `view.zoom_in`, `view.zoom_out`, `view.zoom_reset`, `view.toggle_grid` |

## Atomic Batch Automation

A batch script is a JSON array of `{ "cmd": "...", "params": { ... } }` objects. If any step fails, `Session.execute_batch` rolls the document back to its pre-batch snapshot and exits non-zero.

```json
[
  { "cmd": "doc.new", "params": { "title": "Badge", "width": 400, "height": 400, "background": "#0f172a" } },
  { "cmd": "draw.polygon", "params": { "name": "Shield", "cx": 200, "cy": 200, "radius": 140, "sides": 6, "fill": "#14b8a6", "stroke": "#ffffff", "stroke_width": 6 } },
  { "cmd": "draw.star", "params": { "name": "Emblem", "cx": 200, "cy": 200, "outer_r": 74, "inner_r": 32, "points": 5, "fill": "#ffb347", "stroke": "none" } },
  { "cmd": "draw.text", "params": { "name": "Label", "x": 115, "y": 365, "content": "BLOOD", "font_size": 44, "bold": true, "fill": "#f8fafc" } }
]
```

Run the batch script and export both SVG and PNG:

```sh
hvector batch badge.json --out badge.bvec --export badge.png
hvector convert badge.bvec badge.svg
```
