# Architecture

Blood Vector follows the Blood Hero library-first workspace model: every reusable subsystem lives under `lib/<name>/` with explicit one-way dependencies, while `server/` produces the headless `hvector` binary and `ui/` produces the native GPU `hvector_ui` desktop studio.

## Package Layering

Each layer depends strictly on packages below it and never imports UI or GPU libraries into the core document, geometry, rendering, I/O, or server packages.

| Layer | Package | Workspace Path | Direct Dependencies | Responsibility |
|---|---|---|---|---|
| L0 | `vec_geom` | `lib/vec_geom` | `std` only | Points, bounding rects, affine matrices, Beziers, flattening, hit testing, booleans, offset, SVG `d` |
| L1 | `vec_doc` | `lib/vec_doc` | `vec_geom` | Colors, gradients, strokes, styles, effects, shapes, dimensions, layers, artboards, swatches, alignment, history, demos |
| L2 | `vec_render` | `lib/vec_render` | `vec_geom`, `vec_doc`, `image` | Stroke expansion, vector stroke glyphs, Outer Glow & Drop Shadow, 4x AA scanline rasterizer, PNG/JPEG/BMP/QOI encoding |
| L2 | `vec_io` | `lib/vec_io` | `vec_geom`, `vec_doc`, `xml`, `zip` | SVG reader/writer, `.bvec` JSON, `.bvecz` ZIP archive, native vector PDF 1.4 writer |
| L3 | `vec_engine` | `lib/vec_engine` | `vec_geom`, `vec_doc`, `vec_render`, `vec_io` | Editing session, selection, tool state, JSON command registry, atomic batch execution |
| L4 | `vector_server` | `server/` | `vec_*`, `rpcbin`, `command_line` | Headless `hvector` binary: OSchema binary RPC server (`--server`), Hero lifecycle flags, and CLI subcommands |
| L4 | `hvector_ui` | `ui/` | `vec_*`, `ui`, `poraui.*`, `command_line`, `ui_debug` | Native GPU `hvector_ui` desktop studio, `--scene`/`--snap` capture, and `--debug` live inspection |

## Desktop UI Module Breakdown (`ui/`)

`hvector_ui` follows an Elm-style `Model` / `draw` / `on` architecture with pure hostless state transitions so all disk I/O runs in `main.blood` via `IoJob`:

| File | Responsibility |
|---|---|
| `ui/main.blood` | Entry point, `--snap` headless GPU capture, `IoJob` filesystem executor, `$PATH_VAR/studio_theme.txt` and recent-files persistence |
| `ui/window.blood` | `Model`, `Msg`, `update_model`, `studio_theme`, header, options bar, tool rail, `Props` inspector, split dock, and named `scene()` builders |
| `ui/menus.blood` | Desktop menu bar (`File \| Edit \| Object \| Path \| Effect \| View`), `poraui.popover` dropdowns, compact `studio_btn` / `slim_slider` helpers, and `declare_keys` shortcuts |
| `ui/panels.blood` | Top dock tabs (`FX`, `Color`, `Boards`) and always-visible bottom dock tabs (`Layers`, `History`) |
| `ui/canvas_view.blood` | GPU viewport: artboard backdrop, full-resolution uploaded RGBA artwork texture, grid, 8-handle selection boxes, Bezier tangents, pointer drag/wheel editing, and floating contextual toolbar |
| `ui/files.blood` | PoraUI file browser (`Places`, `poraui.breadcrumbs`, `poraui.search_field`, `poraui.list_box`), `Open`, `Save As`, `Export Artwork`, and `Unsaved Changes` modals |
| `ui/modals.blood` | `ModalKind`, `ExportFormat`, `IoJob`, `New Document` modal, and root overlay stack (`draw_overlays`) |
| `ui/hvector_tests.blood` | Hostless `poraui.scene.Harness` tests exercising menus, tools, inspector tabs, file browser, modals, and shortcuts |

## Shared Libraries via `lib.mk`

Shared Hero and UI packages are mirrored on demand into `lib/` by `make libs` from `../blood_lib` and `../poraui`, while the five repository-owned libraries are listed in `lib.own` and tracked in Git:

- **Own libraries (in Git):** `vec_geom`, `vec_doc`, `vec_render`, `vec_io`, `vec_engine`.
- **Shared mirrors (gitignored):** `rpcbin`, `command_line`, `ui_debug_api`, `ui_debug`, `poraui_core`, `poraui_theme`, `poraui`, `poraui_scene`, `poraui_capture`.

## Unified Command & GPU Rendering Pipeline

Both interactive UI controls, CLI flags, and RPC calls execute through `vec_engine.Session.execute(cmd_id, params_json)`. Every mutating command snapshots the previous `vec_doc.Document` into `vec_doc.History` before applying edits, guaranteeing consistent undo/redo behavior across menus, inspector controls, Pathfinder operations, and batch scripts.

In `hvector_ui`, the active artboard is rasterized with `vec_render.render_document` whenever `dirty_canvas` is set and uploaded to the GPU via `Window.upload_image` (in both the live window loop and headless `--snap` capture). Crisp vector overlays—artboard frame, grid, 8-handle selection boxes, Bezier control tangents, Smart Guides, and live drag previews—are painted directly over the GPU texture in `ui/canvas_view.blood`.
