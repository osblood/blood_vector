# Architecture

Blood Vector follows the Blood Hero library-first workspace model: every reusable subsystem lives under `lib/<name>/` with strict one-way dependencies, while `server/` builds the headless `hvector` binary and `ui/` builds the native GPU `hvector_ui` desktop studio.

## System Topology

The workspace separates pure vector mathematics, document state, rendering, format codecs, command execution, headless RPC serving, and GPU presentation into cleanly isolated layers:

```mindmap
# Blood Vector
- Core Libraries
  - L0 vec_geom (Beziers, Booleans, SVG d)
  - L1 vec_doc (Artboards, Layers, Shapes, FX)
  - L2 vec_render (4x AA Rasterizer, Encoders)
  - L2 vec_io (SVG, BVEC, BVECZ, Vector PDF)
  - L3 vec_engine (Session, 73 Commands, Batch)
- Headless CLI & RPC
  - OSchema Binary RPC Server (--server)
  - Lifecycle CLI (--start, --stop, --meta)
  - Headless CLI (new, render, convert, batch)
- Desktop Studio
  - PoraUI Elm Model/draw/on Shell
  - GPU Canvas Texture & Vector Overlays
  - File Browser, Color Picker, FX & Layers
  - Headless Capture (--snap) & --debug Hook
- OSchema Contract
  - document (11 methods)
  - draw (19 methods)
  - system (2 methods)
```

<!-- mdbooklet:page-break -->

## Package Layering

Each layer depends strictly on packages below it and never pulls UI or GPU libraries into geometry, document, rendering, I/O, or headless server packages:

<!-- mdbooklet:avoid-break-start -->
| Package (Layer) | Workspace Path | Direct Dependencies | Responsibility |
|---|---|---|---|
| `vec_geom` (L0) | `lib/vec_geom` | `std` only | Points, bounding rects, affine matrices, Beziers, flattening, hit testing, booleans, offset, SVG `d` |
| `vec_doc` (L1) | `lib/vec_doc` | `vec_geom` | Colors, gradients, strokes, styles, effects, shapes, dimensions, layers, artboards, swatches, alignment, history, demos |
| `vec_render` (L2) | `lib/vec_render` | `vec_geom`, `vec_doc`, `image` | Stroke expansion, vector stroke glyphs, Outer Glow & Drop Shadow, 4x AA scanline rasterizer, PNG/JPEG/BMP/QOI encoding |
| `vec_io` (L2) | `lib/vec_io` | `vec_geom`, `vec_doc`, `xml`, `zip` | SVG reader/writer, `.bvec` JSON, `.bvecz` ZIP archive, native vector PDF 1.4 writer |
| `vec_engine` (L3) | `lib/vec_engine` | `vec_geom`, `vec_doc`, `vec_render`, `vec_io` | Editing session, selection, tool state, 73-command JSON registry, atomic batch execution |
| `vector_server` (L4) | `server/` | `vec_*`, `rpcbin`, `command_line` | Headless `hvector` binary: OSchema binary RPC server (`--server`), Hero lifecycle flags, and CLI subcommands |
| `hvector_ui` (L4) | `ui/` | `vec_*`, `ui`, `poraui.*`, `command_line`, `ui_debug` | Native GPU `hvector_ui` desktop studio, `--scene`/`--snap` capture, and `--debug` live inspection |
<!-- mdbooklet:avoid-break-end -->

## Desktop UI Module Breakdown (`ui/`)

`hvector_ui` follows an Elm-style `Model` / `draw` / `on` architecture with pure hostless state transitions so all disk I/O runs cleanly inside `ui/main.blood` via `IoJob`:

<!-- mdbooklet:avoid-break-start -->
| File | Responsibility |
|---|---|
| `ui/main.blood` | Entry point, `--snap` headless GPU capture, `IoJob` filesystem executor, the shared light/dark setting (`command_line.Shade`) and recent-files persistence |
| `ui/window.blood` | `Model`, `Msg`, `update_model`, `studio_theme`, header, options bar, tool rail, `Props` inspector, split dock, and named `scene()` builders |
| `ui/menus.blood` | Desktop menu bar (`File \| Edit \| Object \| Path \| Effect \| View`), `poraui.popover` dropdowns, compact `studio_btn` / `slim_slider` helpers, and `declare_keys` shortcuts |
| `ui/panels.blood` | Top dock tabs (`FX`, `Color`, `Boards`) and always-visible bottom dock tabs (`Layers`, `History`) |
| `ui/canvas_view.blood` | GPU viewport: artboard backdrop, full-resolution uploaded RGBA artwork texture, grid, 8-handle selection boxes, Bezier tangents, pointer drag/wheel editing, and floating contextual toolbar |
| `ui/files.blood` | PoraUI file browser (`Places`, `poraui.breadcrumbs`, `poraui.search_field`, `poraui.list_box`), `Open`, `Save As`, `Export Artwork`, and `Unsaved Changes` modals |
| `ui/modals.blood` | `ModalKind`, `ExportFormat`, `IoJob`, `New Document` modal, and root overlay stack (`draw_overlays`) |
| `ui/hvector_tests.blood` | Hostless `poraui.scene.Harness` tests exercising menus, tools, inspector tabs, file browser, modals, and shortcuts |
<!-- mdbooklet:avoid-break-end -->

## Shared Libraries via `lib.mk`

Shared Hero and UI packages are mirrored on demand into `lib/` by `make libs` from `../blood_lib` and `../poraui`, while the five repository-owned libraries are listed in `lib.own` and tracked in Git:

- **Own libraries (in Git):** `vec_geom`, `vec_doc`, `vec_render`, `vec_io`, `vec_engine`.
- **Shared mirrors (gitignored):** `rpcbin`, `command_line`, `ui_debug_api`, `ui_debug`, `poraui_core`, `poraui_theme`, `poraui`, `poraui_scene`, `poraui_capture`.

## Unified Command & GPU Rendering Pipeline

Interactive UI controls, CLI flags, and binary RPC calls all execute through `vec_engine.Session.execute(cmd_id, params_json)`. Every mutating command snapshots the previous `vec_doc.Document` into `vec_doc.History` before applying edits, guaranteeing identical undo/redo behavior across menus, inspector sliders, Pathfinder booleans, and atomic batch scripts.

In `hvector_ui`, the active artboard is rasterized with `vec_render.render_document` whenever `dirty_canvas` is set and uploaded to the GPU via `Window.upload_image` (in both the live window loop and headless `--snap` capture). Crisp vector overlays—artboard frame, grid, 8-handle selection boxes, Bezier control tangents, Smart Guides, and live drag previews—are painted directly over the GPU texture in `ui/canvas_view.blood`.
