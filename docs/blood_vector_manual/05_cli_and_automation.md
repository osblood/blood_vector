# CLI and Automation

`hvector` provides a complete headless command-line interface designed for CI pipelines, asset generation, format conversion, and AI agent workflows—linking zero UI or GPU libraries.

## Subcommand Reference

<!-- mdbooklet:avoid-break-start -->
| Command | Syntax | Purpose |
|---|---|---|
| `new` | `hvector new OUT [--preset empty\|poster\|shapes] [--width W] [--height H] [--title T]` | Create a new `.bvec`, `.bvecz`, `.svg`, `.pdf`, or raster file |
| `info` | `hvector info FILE [--json]` | Print artboard dimensions, layer list, and item counts |
| `render` | `hvector render IN OUT [--width W] [--height H] [--scale S] [--quality Q] [--bg #hex\|transparent]` | Rasterize a vector file to `.png`, `.jpg`, `.bmp`, or `.qoi` |
| `convert` | `hvector convert IN OUT [--width W] [--height H] [--scale S]` | Convert between `.bvec`, `.bvecz`, `.svg`, `.pdf`, and raster formats |
| `run` | `hvector run [--in FILE] [--cmd ID [--params JSON]]... [--out FILE] [--export FILE]` | Execute one or more engine commands sequentially and save/export |
| `batch` | `hvector batch SCRIPT.json [--in FILE] [--out FILE] [--export FILE]` | Run a JSON array of commands atomically as one undo step |
| `commands` | `hvector commands [--json]` | List every registered command ID, category, shortcut, and parameter schema |
<!-- mdbooklet:avoid-break-end -->

The other examples of the window are commands: `hvector run --cmd doc.demo_neon --out neon.bvec`, and in the same way `doc.demo_mandala` and `doc.demo_ribbons`. As a `--preset` they do not work: you get an empty file.

Make a poster, look what is in it, and export it:

```sh
hvector new demo.bvec --preset poster
hvector info demo.bvec
hvector render demo.bvec demo.png --width 1200 --height 960
hvector convert demo.bvec demo.svg
hvector convert demo.bvec demo.pdf
```

## Engine Command Catalog

The unified engine exposes **73 registered commands** across 14 categories, shared verbatim by the desktop studio, the CLI (`hvector run` / `hvector batch`), and the OSchema RPC backend (`draw.command_run` / `draw.command_batch`).

```chart
type  = "bar"
title = "Registered Engine Commands by Functional Area (73 Total)"
x     = ["Doc/Board", "Draw/Type", "Pathfinder", "Obj/FX", "Style", "Transform", "Edit/Layer", "View"]

[[series]]
name = "Commands"
data = [12, 10, 9, 10, 6, 10, 10, 6]
```

All commands accept a JSON parameter object (default `{}`) and return `CommandResult { ok, message, data_json }`:

<!-- mdbooklet:avoid-break-start -->
| Category | Command IDs |
|---|---|
| Document & Artboards (12) | `doc.new`, `doc.demo_poster`, `doc.demo_shapes`, `doc.demo_neon`, `doc.demo_mandala`, `doc.demo_ribbons`, `doc.info`, `doc.set_title`, `doc.resize_artboard`, `artboard.add`, `artboard.duplicate`, `artboard.delete` |
| Draw & Type (10) | `draw.rect`, `draw.ellipse`, `draw.polygon`, `draw.star`, `draw.line`, `draw.path`, `draw.text`, `draw.dimension`, `dimension.update`, `text.update` |
| Selection & Layers (6) | `select.item`, `select.all`, `select.none`, `layer.add`, `layer.toggle_visible`, `layer.toggle_locked` |
| Edit & History (4) | `edit.undo`, `edit.redo`, `edit.delete`, `edit.duplicate` |
| Transform & Arrange (10) | `transform.translate`, `transform.scale`, `transform.rotate`, `transform.flip_h`, `transform.flip_v`, `arrange.bring_front`, `arrange.send_back`, `arrange.align`, `arrange.distribute_h`, `arrange.distribute_v` |
| Style (6) | `style.set_fill`, `style.set_gradient`, `style.set_stroke`, `style.set_stroke_style`, `style.set_blend`, `style.set_opacity` |
| Object & Live Effects (10) | `object.group`, `object.ungroup`, `object.make_clip_mask`, `object.release_clip_mask`, `object.blend`, `object.repeat_radial`, `object.repeat_grid`, `effect.outer_glow`, `effect.drop_shadow`, `effect.warp` |
| Pathfinder & Paths (9) | `path.union`, `path.subtract`, `path.intersect`, `path.exclude`, `path.offset`, `path.convert_to_path`, `path.outline_stroke`, `path.reverse`, `path.simplify` |
| View (6) | `view.zoom_in`, `view.zoom_out`, `view.zoom_reset`, `view.toggle_grid`, `view.toggle_snap`, `view.toggle_smart_guides` |
<!-- mdbooklet:avoid-break-end -->

Run `hvector commands --json` at any time to inspect the live machine-readable catalog and exact parameter schemas, or see the complete parameter-by-parameter reference in [Command Engine & CLI Overview](08_commands/01_overview.md).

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

Run the batch script and export both SVG and PNG in two commands:

```sh
hvector batch badge.json --out badge.bvec --export badge.png
hvector convert badge.bvec badge.svg
```
