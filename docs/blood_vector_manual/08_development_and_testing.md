# Development and Testing

Blood Vector enforces strict compiler checking, zero lint warnings, pixel-level rendering tests, hostless PoraUI harness verification, and deterministic full-resolution GPU snapshots.

## Build and Verification Targets

All workflows are driven from `hlab.toml` and the standard `Makefile`, using Blood `0.0.29`:

<!-- mdbooklet:avoid-break-start -->
| Target | Description |
|---|---|
| `make libs` | Mirrors shared `../blood_lib` and `../poraui` libraries into `lib/` |
| `make build` / `make release` | Builds the headless `target/hvector` RPC server & CLI binary |
| `make ui` / `make app` | Builds the native GPU desktop studio `target/hvector_ui` |
| `make install` | Builds and atomically installs both `hvector` and `hvector_ui` into `~/hero/bin` |
| `make run` | Installs both binaries, restarts `hvector`, and opens `hvector_ui` |
| `make test-libs` | Runs `blood test --guard` across all five `lib/vec_*` packages (`22` tests) |
| `make test-server` | Runs `blood test --guard server` for the headless OSchema RPC server (`2` tests) |
| `make test-app` | Runs hostless PoraUI harness tests in `ui/hvector_tests.blood` (`12` tests) |
| `make snap` | Renders 20 full-resolution GPU PNGs (10 scenes × dark/light) into `target/snaps/` and verifies PNG headers and `1280×820` dimensions |
| `make docs-check` | Validates chapter ordering with `hdocs check docs/blood_vector_manual` |
| `make docs-build` | Strictly compiles PDF & EPUB outputs with `hdocs build docs/blood_vector_manual --strict` |
<!-- mdbooklet:avoid-break-end -->

## Three-Layer Verification Strategy

Blood Vector combines fast deterministic unit tests, hostless UI harness checks, and full-resolution headless GPU visual captures:

```chart
type  = "bar"
title = "Automated Verification Coverage by Layer (56 Checks)"
x     = ["Lib Units", "RPC Server", "UI Harness", "GPU Snaps"]

[[series]]
name = "Verified Checks"
data = [22, 2, 12, 20]
```

1. **Library & Server Unit Tests (`*_tests.blood`):**
   - `lib/vec_geom/vec_geom_tests.blood`: Affine inversion, de Casteljau splitting, bounds, hit testing, boolean area checks, path offset, and SVG `d` round-trips.
   - `lib/vec_doc/vec_doc_tests.blood`: Color parsing, gradient interpolation, CRUD, hit test, alignment, undo/redo, and demo builders.
   - `lib/vec_render/vec_render_tests.blood`: Pixel-level verification of solid fills, linear gradients, stroked lines, Dusk poster colors, and PNG/JPEG/BMP/QOI magic bytes.
   - `lib/vec_io/vec_io_tests.blood`: `.bvec`, `.bvecz`, `.svg`, and `.pdf` round-trips and structure checks.
   - `lib/vec_engine/vec_engine_tests.blood`: Command registry execution, Pathfinder union, undo/redo, and atomic batch rollback.
   - `server/server_tests.blood`: Headless OSchema RPC workspace, document, draw, and system health tests.
2. **Hostless UI Harness Tests (`ui/hvector_tests.blood`):** Drives `poraui.scene.Harness` with zero GPU/window overhead, asserting both `Model` state and `speak()` accessibility text across 12 studio workflows: tool rail, Quick Insert & undo/redo, always-visible Layers & History dock, all desktop menus (`File`, `Object`, `Effect`, `View`), Color tab (`Fill`/`Stroke` swap, 2D color updates, gradients, clear fill), FX tab (Outer Glow, Drop Shadow, Live Blend, Radial & Grid Repeat, Envelope Warp), file browser (`Places`, breadcrumbs, search filtering, folder navigation, Save As format switching, Export scale/transparency), Boards tab, Unsaved Changes guard, Command Palette, keyboard shortcuts, and Light/Dark theme switching.
3. **Headless GPU Capture & Live Debug:** `hvector_ui --scene <name> --theme <light|dark> --size 1280x820 --snap <file.png>` captures repeatable screenshots across all 10 named scenes (`canvas`, `menu`, `color`, `fx_panel`, `mandala`, `shapes`, `layers`, `export_modal`, `open_modal`, `empty`), and `hvector_ui --debug <name>` exposes the live window over `ui_debug`.

## Adding a New Command or Tool

1. Add geometric or document helpers in `lib/vec_geom` or `lib/vec_doc` with unit tests.
2. Register the `CommandSpec` in `vec_engine.list_commands()` and handle it in `Session.execute(...)` with undo recording.
3. Wire any new UI control in `ui/window.blood`, `ui/panels.blood`, or `ui/menus.blood` to dispatch through `s.session.execute(...)` and call `s.mark_edited()`.
4. Add a harness test in `ui/hvector_tests.blood`, run `blood check ui && make test-libs && make test-server && make test-app && make snap`, and visually inspect the rendered PNGs in `target/snaps/`.
