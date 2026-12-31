# Introduction

Blood Vector (`hvector`) is a native vector graphics editor and headless command-line processor written in Blood `0.0.28` on BloodHeroUI (PoraUI). It ports the core architecture and workflow of VectorCraft into the Hero ecosystem: a clean layered engine, a unified command registry shared by the desktop UI and CLI, an anti-aliased CPU rasterizer, and lossless vector format I/O.

## Core Capabilities

Blood Vector delivers both interactive desktop illustration and deterministic headless automation from a single binary (`hvector`).

| Area | Capabilities |
|---|---|
| Geometry & Curves | 2D affine transforms, quadratic and cubic Beziers, SVG elliptical arcs, adaptive flattening, hit testing, Pathfinder booleans (`Union`, `Subtract`, `Intersect`, `Exclude`), and polygon offsetting |
| Document Model | Multi-artboard documents, layers with visibility/lock/opacity, primitives (`Rect`, `Ellipse`, `Polygon`, `Star`, `Line`, `Path`, `Text`), solid and linear/radial gradients, dashed strokes with caps/joins, swatches, and bounded undo/redo history |
| Rendering | 4x vertical subpixel anti-aliased RGBA8 CPU rasterizer with blend modes (`Normal`, `Multiply`, `Screen`, `Overlay`, `Darken`, `Lighten`) and PNG, JPEG, BMP, and QOI export |
| File Formats | SVG 1.1/2.0 import and export, native `.bvec` JSON and `.bvecz` ZIP project archives, and native cubic-Bezier PDF 1.4 export |
| Automation | Unified JSON command registry (`40+` commands), atomic batch scripts, headless CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`), and `--scene`/`--snap` capture |

## Relationship to VectorCraft

VectorCraft established the design principle that every editor action should be a structured command executed against a pure data document model, allowing the desktop UI, CLI, and agents to drive the exact same operations. Blood Vector implements this architecture from scratch in Blood using first-party packages (`image`, `xml`, `zip`, `ui`) and BloodHeroUI (`poraui.*`).

## Quick Start

Install `hvector` into `~/hero/bin` and verify a full round-trip from the terminal:

```sh
make install
hvector new demo.bvec --preset poster
hvector info demo.bvec
hvector render demo.bvec demo.png --width 1200 --height 960
hvector convert demo.bvec demo.svg
hvector convert demo.bvec demo.pdf
```

To launch the native GPU desktop window, run `hvector` with no arguments or pass a `.bvec`, `.bvecz`, or `.svg` file path. See [Architecture](02_architecture.md) for the package layout and [CLI and Automation](04_cli_and_automation.md) for full command reference.
