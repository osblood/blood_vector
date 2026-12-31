# Development and Testing

Blood Vector enforces strict compiler checking, zero lint warnings, pixel-level rendering tests, hostless UI harness verification, and deterministic visual snapshots.

## Build Targets

All workflows are driven from the repository `Makefile` using Blood `0.0.28`:

| Target | Command | Description |
|---|---|---|
| `make libs` | Mirrors shared libs | Synchronizes `../blood_lib` and `../poraui` mirrors into `lib/` |
| `make check` | Check + lint + test | Runs `blood --all-errors check`, `blood lint` on all packages, library unit tests, and hostless UI harness tests |
| `make build` | Builds `target/hvector` | Stages Linux window build via `build_window.py` (or native `blood build` on macOS) |
| `make install` | Installs binary | Atomically copies `target/hvector` into `~/hero/bin/hvector` |
| `make snap` | Captures UI PNGs | Renders `empty`, `canvas`, `shapes`, `dark`, and `canvas_dark` scenes to `target/snaps/` and validates PNG headers/dimensions |
| `make docs-check` | Checks manual | Runs `hdocs check docs/blood_vector_manual` |
| `make docs-build` | Builds manual | Runs `hdocs build docs/blood_vector_manual --strict` |

## Three-Layer Verification Strategy

Blood Vector applies the Hero Blood UI testing pyramid alongside library unit tests:

1. **Library Unit Tests (`*_tests.blood`):**
   - `lib/vec_geom/vec_geom_tests.blood`: Affine inversion, de Casteljau splitting, bounds, hit testing, boolean area checks, path offset, and SVG `d` round-trips.
   - `lib/vec_doc/vec_doc_tests.blood`: Color parsing, gradient interpolation, CRUD, hit test, alignment, undo/redo, and demo builders.
   - `lib/vec_render/vec_render_tests.blood`: Pixel-level verification of solid fills, linear gradients, stroked lines, Dusk poster colors, and PNG/JPEG/BMP/QOI magic bytes.
   - `lib/vec_io/vec_io_tests.blood`: `.bvec`, `.bvecz`, `.svg`, and `.pdf` round-trips and structure checks.
   - `lib/vec_engine/vec_engine_tests.blood`: Command registry execution, Pathfinder union, undo/redo, and atomic batch rollback.
2. **Hostless UI Harness Tests (`app/hvector_tests.blood`):** Drives `poraui.scene.Harness` with zero GPU/window overhead, asserting both `Model` state and `speak()` accessibility text for tool switching, shape insertion, undo/redo, layer management, theme toggling, and grid controls.
3. **Headless GPU Capture & Live Debug:** `hvector --scene <name> --theme <light|dark> --snap <file.png>` captures repeatable screenshots across scenes, and `hvector --debug <name>` exposes the live window over `ui_debug` for automated inspection.

## Adding a New Command or Tool

1. Add geometric or document helpers in `lib/vec_geom` or `lib/vec_doc` with unit tests.
2. Register the `CommandSpec` in `vec_engine.list_commands()` and handle it in `Session.execute(...)` with undo recording (`record_undo`).
3. Wire any new UI control in `app/window.blood` to dispatch through `s.session.execute(...)` and mark `s.dirty_canvas = true`.
4. Add a harness test in `app/hvector_tests.blood`, run `make check && make snap`, and verify the rendered PNGs in `target/snaps/`.
