# Blood Vector (`hvector`)

Native vector graphics editor and headless CLI written in Blood (`0.0.28`) on BloodHeroUI (PoraUI) — a clean-room port inspired by [VectorCraft](https://github.com/storytold/vectorcraft).

## Architecture

`blood_vector` separates reusable engine libraries under `lib/` from the desktop/CLI application under `app/`:

| Package | Role |
|---|---|
| `lib/vec_geom` | 2D points, bounding rects, 2x3 affine transforms, cubic/quadratic Beziers, adaptive flattening, hit testing, Pathfinder boolean & offset ops, SVG `d` parser/serializer |
| `lib/vec_doc` | Artboards, layers, shapes (Rect, Ellipse, Polygon, Star, Line, Path, Text, Group), solid & linear/radial gradients, strokes with caps/joins/dashes, swatches, alignment, undo/redo history |
| `lib/vec_render` | 4x subpixel anti-aliased CPU RGBA8 rasterizer (fills, gradients, dashed/capped/joined strokes, blend modes, vector stroke text) + PNG, JPEG, BMP, QOI encoding via Blood `image` |
| `lib/vec_io` | SVG 1.1/2.0 reader & writer (`xml`), native `.bvec` JSON and `.bvecz` ZIP (`zip`) project persistence, native vector PDF 1.4 cubic Bezier exporter |
| `lib/vec_engine` | Unified VectorCraft-style JSON command registry, editing session, selection, atomic batch execution (`execute_batch`), and tool state |
| `app/` (`hvector`) | Single native binary combining the PoraUI GPU desktop editor (`--scene`/`--snap`, `--debug`) and headless CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`) |

## Quick Start

```sh
make check          # Type-check, lint, unit tests, and hostless UI harness tests
make build          # Build target/hvector
make install        # Install hvector to ~/hero/bin/hvector
make snap           # Render headless light/dark PNG captures into target/snaps/
make docs-build     # Build docs/blood_vector_manual with hdocs --strict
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

### Desktop Editor & Headless Visual Capture

```sh
hvector                                              # Launch native GPU editor
hvector poster.bvec                                  # Open a document directly
hvector --scene canvas --theme dark --snap out.png   # Headless UI snapshot
hvector --debug hvector                              # Launch with ui_debug inspection hook
```

## Documentation

The full user and engineering manual lives in [docs/blood_vector_manual/](docs/blood_vector_manual/booklet.toml) and builds with `hdocs build docs/blood_vector_manual --strict`.

## License & Attribution

Licensed under the Apache License, Version 2.0 ([LICENSE](LICENSE)). See [NOTICE](NOTICE) for attribution to the upstream VectorCraft project.
