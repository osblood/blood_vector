# Architecture

Blood Vector follows the Blood Hero library-first workspace model: every reusable subsystem lives under `lib/<name>/` with explicit one-way dependencies, while `app/` contains only the `hvector` entry point, CLI dispatcher, and PoraUI desktop window.

## Package Layering

Each layer depends strictly on packages below it and never imports UI code into the core document, geometry, rendering, or I/O libraries.

| Layer | Package | Workspace Path | Direct Dependencies | Responsibility |
|---|---|---|---|---|
| L0 | `vec_geom` | `lib/vec_geom` | `std` only | Points, bounding rects, affine matrices, Beziers, flattening, hit testing, booleans, offset, SVG `d` |
| L1 | `vec_doc` | `lib/vec_doc` | `vec_geom` | Colors, gradients, strokes, styles, shapes, layers, artboards, swatches, alignment, history, demos |
| L2 | `vec_render` | `lib/vec_render` | `vec_geom`, `vec_doc`, `image` | Stroke expansion, vector stroke glyphs, 4x AA scanline rasterizer, PNG/JPEG/BMP/QOI encoding |
| L2 | `vec_io` | `lib/vec_io` | `vec_geom`, `vec_doc`, `xml`, `zip` | SVG reader/writer, `.bvec` JSON, `.bvecz` ZIP archive, native vector PDF 1.4 writer |
| L3 | `vec_engine` | `lib/vec_engine` | `vec_geom`, `vec_doc`, `vec_render`, `vec_io` | Editing session, selection, tool state, JSON command registry, atomic batch execution |
| L4 | `hvector` | `app/` | `vec_*`, `ui`, `poraui.*`, `command_line`, `ui_debug` | Headless CLI subcommands, PoraUI desktop editor, `--scene`/`--snap` capture, `--debug` live hook |

## Shared Libraries via `lib.mk`

Shared Hero and UI packages are mirrored on demand into `lib/` by `make libs` from `../blood_lib` and `../poraui`, while the five repository-owned libraries are listed in `lib.own` and tracked in Git:

- **Own libraries (in Git):** `vec_geom`, `vec_doc`, `vec_render`, `vec_io`, `vec_engine`.
- **Shared mirrors (gitignored):** `rpcbin`, `command_line`, `ui_debug_api`, `ui_debug`, `poraui_core`, `poraui_theme`, `poraui`, `poraui_scene`, `poraui_capture`.

## Unified Command Architecture

Both interactive UI controls and headless CLI flags execute through `vec_engine.Session.execute(cmd_id, params_json)`. Every mutating command snapshots the previous `vec_doc.Document` into `vec_doc.History` before applying edits, guaranteeing consistent undo/redo behavior across menus, inspector controls, Pathfinder operations, and batch scripts.

## Dual Rendering Path in the Desktop Window

The center canvas viewport supports two complementary presentation paths:

1. **Live Window (`ui_debug.run_with_window`):** Whenever the document changes (`dirty_canvas == true`), the window loop rasterizes the active artboard with `vec_render.render_document` and uploads the RGBA8 buffer to the GPU via `ui_debug.Wish.images` (`Window.upload_image`), then draws crisp GPU vector overlays for the artboard frame, grid, and 8-handle selection bounding boxes.
2. **Headless Capture (`poraui.capture`):** In deterministic offscreen snapshots (`--scene ... --snap ...`) where no interactive turn callback runs, the viewport triangulates filled polygons with per-vertex linear/radial gradient shading and draws GPU strokes directly via `ui.View.canvas_static`, ensuring accurate visual captures in light and dark themes.
