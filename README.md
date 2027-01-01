# Blood Vector (`hvector` & `hvector_ui`)

Native vector graphics editor, headless OSchema binary RPC service, and CLI written in Blood (`0.0.29`) on BloodHeroUI (PoraUI) — a clean-room port inspired by [VectorCraft](https://github.com/storytold/vectorcraft).

## Architecture

`blood_vector` follows the Hero two-program service split (`blood-one-binary`), keeping all reusable libraries under `lib/`, the headless RPC server + CLI under `server/` (`hvector`, zero UI/GPU dependencies), and the desktop PoraUI editor under `ui/` (`hvector_ui`):

| Package | Role |
|---|---|
| `lib/vec_geom` | 2D points, bounding rects, 2x3 affine transforms, cubic/quadratic Beziers, adaptive flattening, hit testing, Pathfinder boolean & offset ops, SVG `d` parser/serializer |
| `lib/vec_doc` | Artboards, layers, shapes (Rect, Ellipse, Polygon, Star, Line, Path, Text, Group), solid & linear/radial gradients, strokes with caps/joins/dashes, swatches, alignment, undo/redo history |
| `lib/vec_render` | 4x subpixel anti-aliased CPU RGBA8 rasterizer (fills, gradients, dashed/capped/joined strokes, blend modes, vector stroke text) + PNG, JPEG, BMP, QOI encoding via Blood `image` |
| `lib/vec_io` | SVG 1.1/2.0 reader & writer (`xml`), native `.bvec` JSON and `.bvecz` ZIP (`zip`) project persistence, native vector PDF 1.4 cubic Bezier exporter. SVG and PDF do not have glow, shadow, blend modes and clipping masks yet; a PDF has one colour for a gradient, and only the first artboard |
| `lib/vec_engine` | Unified VectorCraft-style JSON command registry (`73` commands), editing session, selection, atomic batch execution (`execute_batch`), and tool state |
| `services/blood_vector/` | OSchema service contract (`document`, `draw`, `system` domains — 32 RPC methods) embedded into `hvector` via `oschema meta` |
| `server/` (`hvector`) | Headless binary RPC server (`--server`, `--start`, `--stop`, `--status`, `--meta`, `try`) + headless CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`) with **zero UI/GPU dependencies** |
| `ui/` (`hvector_ui`) | Native GPU PoraUI desktop editor window, `--scene`/`--snap` headless capture, and `--debug` live inspection |

## Quick Start

```sh
make check          # Generate OSchema bindings, gen-check, lint, and server tests
make test-libs      # Run unit tests for all 5 lib/vec_* libraries
make test-app       # Run hostless PoraUI harness tests for hvector_ui
make build          # Build headless target/hvector
make ui             # Build native GPU desktop target/hvector_ui
make install        # Install both hvector and hvector_ui into ~/hero/bin
make snap           # Render headless light/dark PNG captures into target/snaps/
make docs-build     # Build docs/blood_vector_manual with hdocs --strict
```

### Headless RPC Server

```sh
hvector --server                     # Start headless RPC server on rpc_bin.sock
hvector --server test_blood_vector   # Start isolated test instance
hvector try test_blood_vector        # Smoke-test running headless RPC server
hvector --meta                       # Inspect embedded OSchema metadata
hvector --start / --status / --stop  # Standard Hero lifecycle commands
```

### Headless CLI Examples

```sh
# Create a poster document and inspect it
hvector new poster.bvec --preset poster
hvector info poster.bvec

# Convert between SVG, PDF, .bvec, .bvecz, and raster formats
hvector convert poster.bvec poster.svg
hvector convert poster.bvec poster.pdf
hvector render poster.bvec poster.png --width 1200 --height 960

# Drive the unified command engine from the command line
hvector run --cmd draw.rect --params '{"x":40,"y":40,"w":200,"h":120,"fill":"#e8573f"}' \
            --cmd draw.star --params '{"cx":220,"cy":160,"outer_r":70,"fill":"#ffb347"}' \
            --out scene.bvec --export scene.png

# Inspect available engine commands
hvector commands
```

### Desktop Editor & Visual Capture

```sh
hvector_ui                                              # Launch native GPU editor
hvector_ui poster.bvec                                  # Open a document directly
hvector_ui --scene canvas --theme dark --snap out.png   # Headless UI snapshot
hvector_ui --debug hvector_ui                           # Launch with ui_debug hook
```

## Documentation

The full user and engineering manual lives in [docs/blood_vector_manual/](docs/blood_vector_manual/booklet.toml) and builds with `hdocs build docs/blood_vector_manual --strict`.

## License & Attribution

Licensed under the Apache License, Version 2.0 ([LICENSE](LICENSE)). See [NOTICE](NOTICE) for attribution to the upstream VectorCraft project.
