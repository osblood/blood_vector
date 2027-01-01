# File Formats and Rendering Engine

Blood Vector reads and writes open vector and raster formats without external C libraries, relying on Blood's first-party `xml`, `zip`, and `image` packages alongside its own geometry and scanline engines.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 9: Export Artwork modal supporting 8 vector and raster formats, 1x/2x/3x scaling, transparent PNG/QOI backgrounds, and live pixel dimensions." -->
![Export Artwork Modal with Vector and Raster Presets](img/export_modal_light.png)

## Supported Formats

<!-- mdbooklet:avoid-break-start -->
| Extension | Direction | Implementation | Details |
|---|---|---|---|
| `.bvec` | Read & Write | `vec_io` + `std.json` | Pretty-formatted versioned JSON envelope (`format: "blood_vector"`, `version: 1`) preserving full document state losslessly |
| `.bvecz` | Read & Write | `vec_io` + `zip` | Deflated ZIP archive containing `manifest.json`, `document.json`, and an embedded `preview.svg` |
| `.svg` | Read & Write | `vec_io` + `xml` | SVG 1.1/2.0 shapes, Bezier paths (`M/L/H/V/C/S/Q/T/A/Z`), `<defs>` linear/radial gradients, `transform`, inline `style`, groups, and `<text>`. See below what it misses |
| `.pdf` | Write | `vec_io` | Native vector PDF 1.4 with cubic Bezier operators (`m`, `l`, `c`, `h`), even-odd and non-zero fills, stroke caps/joins/dashes, `/ExtGState` opacity, and Helvetica text. See below what it misses |
| `.png` | Write | `vec_render` + `image` | Lossless 8-bit RGBA PNG (supports optional transparent background in `hvector render` and the Export modal) |
| `.jpg` / `.jpeg` | Write | `vec_render` + `image` | Configurable quality (`1..100`, default `90`) |
| `.bmp` / `.qoi` | Write | `vec_render` + `image` | Uncompressed BMP and fast lossless QOI |
<!-- mdbooklet:avoid-break-end -->

### What SVG and PDF do not have yet

| In your drawing | `.bvec`, `.bvecz` | PNG, JPEG, BMP, QOI | SVG | PDF |
|---|---|---|---|---|
| Outer Glow, Drop Shadow | yes | yes | no | no |
| Blend modes | yes | yes | no | no |
| Clipping masks | yes | yes | no, the whole shape is shown | no, the whole shape is shown |
| Gradients | yes | yes | yes | no, one colour |
| Text | yes | drawn with simple lines | as text | as text, in Helvetica |

A PDF has only the first artboard. Keep your work as `.bvec`, and take a large PNG when the effects must be seen.

In the desktop **Export Artwork** modal (`Opt+⇧⌘S`), raster formats support `1x`, `2x`, and `3x` resolution scaling with live output pixel dimensions and an optional **Transparent BG** toggle.

## Anti-Aliased CPU Rasterizer

`vec_render.render_document` renders any artboard at arbitrary width, height, or scale factor into a straight-alpha RGBA8 `Canvas`:

1. **Path Flattening:** Quadratic and cubic Beziers are adaptively subdivided via de Casteljau's algorithm until control-point deviation falls below the geometric flatness tolerance (`0.35 px` in screen space).
2. **Stroke Expansion:** Stroked paths are first split by `apply_dash` when a dash array is present, then expanded into closed polygons with `Butt`, `Round`, or `Square` caps and `Miter`, `Round`, or `Bevel` joins.
3. **Live Outer Glow & Drop Shadow:** When enabled on an item, soft offset shadow and multi-ring blurred glow halos are composited beneath the primary shape geometry.
4. **4x Subpixel Scanline Coverage:** Each output pixel row is sampled across 4 vertical sub-scanlines with analytical horizontal span coverage per pixel, supporting both `NonZero` and `EvenOdd` winding rules.
5. **Paint & Compositing:** Each covered pixel evaluates its `Paint` (`Solid`, `Linear`, or `Radial`) in document space and composites over the destination buffer using Porter-Duff `SrcOver` combined with the selected `BlendMode` (`Normal`, `Multiply`, `Screen`, `Overlay`, `Darken`, `Lighten`) and effective `item.opacity * layer.opacity`.
6. **Fallback Text Strokes:** Text items and Dimension annotations convert to built-in geometric stroke outlines so headlines and measurements render crisply in raster exports without requiring external font binaries.

## SVG Path Data Parser

`vec_geom.Path.parse_svg_d` implements the full SVG path grammar, including implicit repeated commands after `M`/`m`, smooth reflected control points for `S`/`s` and `T`/`t`, and exact conversion of elliptical arcs (`A`/`a`) into cubic Bezier curves via center parameterization.
