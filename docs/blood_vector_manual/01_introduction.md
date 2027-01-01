# Introduction

Blood Vector is a native GPU vector graphics studio (`hvector_ui`) and headless binary RPC / CLI engine (`hvector`) written in Blood `0.0.29` on BloodHeroUI (`poraui.*`). Inspired by Adobe Illustrator, Affinity Designer, Inkscape, and Figma, it brings a clean layered geometry kernel, a unified 73-command registry shared across the desktop studio, CLI, and OSchema RPC backend, an anti-aliased CPU rasterizer, and lossless vector/raster format I/O into the Hero ecosystem.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hvector` is one of them.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 1: Blood Vector Studio in Light appearance showing Neon Drive artwork, Character & Type inspector, floating contextual toolbar, and always-visible Layers dock." -->
![Blood Vector Studio in Light Appearance](img/canvas_light.png)

## Core Capabilities

Blood Vector splits its headless backend and CLI (`hvector`, zero UI/GPU dependencies) from its native GPU desktop studio (`hvector_ui`) while sharing the exact same `lib/vec_*` engine:

<!-- mdbooklet:avoid-break-start -->
| Area | Capabilities |
|---|---|
| Geometry & Curves | 2D affine transforms, quadratic and cubic Beziers, SVG elliptical arcs, adaptive de Casteljau flattening, hit testing, Pathfinder booleans (`Union`, `Subtract`, `Intersect`, `Exclude`), and polygon offsetting |
| Document Model | Multi-artboard documents, layers with visibility/lock/opacity, primitives (`Rect`, `Ellipse`, `Polygon`, `Star`, `Line`, `Path`, `Text`, `Dimension`, `Group`), solid and linear/radial gradients, dashed strokes with caps/joins, swatches, and bounded undo/redo history |
| Live Effects | Outer Glow, Drop Shadow, Live Blends (Ribbons), Radial Repeat (Mandala), Grid Repeat, and Envelope Distort / Warp (`Arc`, `Flag`, `Bulge`, `Rise`) |
| Desktop Studio (`hvector_ui`) | Native GPU PoraUI window with desktop menu bar (`File \| Edit \| Object \| Path \| Effect \| View`), 14-tool rail, full 2D HSB Color Picker, split `Props \| FX \| Color \| Boards` + always-visible `Layers \| History` inspector, PoraUI file browser, Command Palette (`⌘K`), and persistent Light/Dark theme |
| Rendering & Formats | 4x vertical subpixel anti-aliased RGBA8 CPU rasterizer with blend modes (`Normal`, `Multiply`, `Screen`, `Overlay`, `Darken`, `Lighten`), SVG 1.1/2.0 import/export, native `.bvec` JSON and `.bvecz` ZIP archives, native cubic-Bezier PDF 1.4, and PNG/JPEG/BMP/QOI export |
| Automation & RPC | Unified JSON command registry (`73` commands across 14 categories), atomic batch scripts, headless CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`), and a 32-method OSchema binary RPC server (`hvector --server`) |
<!-- mdbooklet:avoid-break-end -->

<!-- mdbooklet:image width="100%" align="center" caption="Figure 2: Blood Vector Studio in Dark appearance with full contrast across the tool rail, canvas overlays, and split right inspector." -->
![Blood Vector Studio in Dark Appearance](img/canvas_dark.png)

## Quick Start

Install both `hvector` and `hvector_ui` into `~/hero/bin`, restart the headless backend, and launch the desktop studio window:

```sh
make run
```

To install without launching the window, or to run a headless CLI round-trip immediately from any terminal:

```sh
make install
hvector new demo.bvec --preset poster
hvector info demo.bvec
hvector render demo.bvec demo.png --width 1200 --height 960
hvector convert demo.bvec demo.svg
hvector convert demo.bvec demo.pdf
```

Open any `.bvec`, `.bvecz`, or `.svg` file directly in the desktop studio:

```sh
hvector_ui demo.bvec
```

## How to Read This Manual

- New to Blood Vector? Follow [Your First Poster and Icon in 5 Minutes](03_first_project_guide.md) for a step-by-step walkthrough, keyboard shortcuts, and troubleshooting.
- Need a full UI, Live FX, and Document Model reference? Read [Document Model and Desktop Studio](04_document_and_tools.md).
- Automating exports in CI, scripts, or AI agents? Jump to [CLI and Automation](05_cli_and_automation.md), [File Formats and Rendering Engine](06_formats_and_rendering.md), and the full [Command Engine & CLI Overview](08_commands/01_overview.md).
- Integrating over Hero binary RPC or contributing code? See [Architecture](02_architecture.md), [Headless OSchema RPC Backend](07_rpc_backend.md), and [Development and Testing](08_development_and_testing.md).
