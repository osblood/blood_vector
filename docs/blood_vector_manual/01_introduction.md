# Introduction

Blood Vector is a native vector graphics studio (`hvector_ui`) and headless binary RPC / CLI processor (`hvector`) written in Blood `0.0.28` on BloodHeroUI (`poraui.*`). It ports the core architecture and studio workflow of VectorCraft into the Hero ecosystem: a clean layered engine, a unified command registry shared by the desktop UI, CLI, and OSchema RPC backend, an anti-aliased CPU rasterizer, and lossless vector format I/O.

![Blood Vector Studio in Light Appearance](img/canvas_light.png)

## Core Capabilities

Blood Vector separates its headless server/CLI (`hvector`) from its native GPU desktop studio (`hvector_ui`) while sharing the exact same `lib/vec_*` engine:

| Area | Capabilities |
|---|---|
| Geometry & Curves | 2D affine transforms, quadratic and cubic Beziers, SVG elliptical arcs, adaptive flattening, hit testing, Pathfinder booleans (`Union`, `Subtract`, `Intersect`, `Exclude`), and polygon offsetting |
| Document Model | Multi-artboard documents, layers with visibility/lock/opacity, primitives (`Rect`, `Ellipse`, `Polygon`, `Star`, `Line`, `Path`, `Text`, `Dimension`, `Group`), solid and linear/radial gradients, dashed strokes with caps/joins, swatches, and bounded undo/redo history |
| Live Effects | Outer Glow, Drop Shadow, Live Blends (Ribbons), Radial Repeat (Mandala), Grid Repeat, and Envelope Distort / Warp (`Arc`, `Flag`, `Bulge`, `Rise`) |
| Desktop Studio (`hvector_ui`) | Native GPU PoraUI window with desktop menu bar (`File \| Edit \| Object \| Path \| Effect \| View`), 14-tool rail, full 2D HSB Color Picker, split `Props \| FX \| Color \| Boards` + always-visible `Layers \| History` inspector, PoraUI file browser, Command Palette, and persistent Light/Dark theme |
| Rendering & Formats | 4x vertical subpixel anti-aliased RGBA8 CPU rasterizer with blend modes (`Normal`, `Multiply`, `Screen`, `Overlay`, `Darken`, `Lighten`), SVG 1.1/2.0 import/export, native `.bvec` JSON and `.bvecz` ZIP archives, native cubic-Bezier PDF 1.4, and PNG/JPEG/BMP/QOI export |
| Automation & RPC | Unified JSON command registry (`40+` commands), atomic batch scripts, headless CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`), and a 32-method OSchema binary RPC server (`hvector --server`) |

![Blood Vector Studio in Dark Appearance](img/canvas_dark.png)

## Quick Start

Build and install both `hvector` and `hvector_ui` into `~/hero/bin`, restart the headless backend, and launch the desktop studio window:

```sh
make run
```

To build and install without launching the window, or to run a headless CLI round-trip from the terminal:

```sh
make install
hvector new demo.bvec --preset poster
hvector info demo.bvec
hvector render demo.bvec demo.png --width 1200 --height 960
hvector convert demo.bvec demo.svg
hvector convert demo.bvec demo.pdf
```

You can also open any `.bvec`, `.bvecz`, or `.svg` file directly in the desktop studio:

```sh
hvector_ui demo.bvec
```

See [Architecture](02_architecture.md) for the package layout, [Document Model and Desktop Studio](03_document_and_tools.md) for the UI and shortcut reference, and [Headless OSchema RPC Backend](07_rpc_backend.md) for the service API.
