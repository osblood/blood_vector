# Document Model and Desktop Tools

This chapter describes the core data types in `vec_doc` and the interactive panels of the `hvector` desktop editor.

## Coordinate System and Artboards

Blood Vector uses a top-left origin coordinate system (`+X` right, `+Y` down) measured in logical document points, matching SVG and screen layout conventions. A `vec_doc.Document` contains one or more `Artboard` entries, each defining its origin (`x`, `y`), dimensions (`width`, `height`), and background `Color`.

## Layers and Vector Items

Every drawable object is a `vec_doc.Item` assigned to a `Layer` by `layer_id`. Layers control group visibility, editing locks, and multiplier opacity.

| Shape Variant | Fields | Notes |
|---|---|---|
| `Rect` | `x`, `y`, `w`, `h`, `rx`, `ry` | Sharp or rounded corners approximated with `KAPPA` cubic Beziers |
| `Ellipse` | `cx`, `cy`, `rx`, `ry` | Four-segment cubic Bezier ellipse |
| `Polygon` | `cx`, `cy`, `radius`, `sides`, `rotation_deg` | Regular `N`-gon (`sides >= 3`) |
| `Star` | `cx`, `cy`, `outer_r`, `inner_r`, `points`, `rotation_deg` | Alternating outer/inner vertices |
| `Line` | `x1`, `y1`, `x2`, `y2` | Open line segment |
| `Path` | `path: vec_geom.Path` | Arbitrary sequence of `Move`, `Line`, `Quad`, `Cubic`, and `Close` segments |
| `Text` | `x`, `y`, `content`, `font_size`, `font_family`, `bold`, `align` | Vector text exported natively to SVG/PDF and stroke-rendered in raster previews |
| `Group` | `children: Vec<u64>`, `clip_first: bool` | Logical grouping and clipping metadata |

## Paints, Gradients, and Strokes

Each item carries a `Style` with `fill: Paint`, `fill_rule` (`NonZero` or `EvenOdd`), optional `stroke: Stroke`, `opacity` (`0.0..1.0`), and `blend: BlendMode`.

- **Solid paint:** 8-bit sRGB RGBA color with `#rrggbb`, `#rrggbbaa`, `rgb(...)`, `rgba(...)`, and CSS named color parsing.
- **Linear and radial gradients:** Multi-stop `GradStop` tables evaluated in either `userSpaceOnUse` or `objectBoundingBox` coordinates.
- **Strokes:** Configurable `width`, `cap` (`Butt`, `Round`, `Square`), `join` (`Miter`, `Round`, `Bevel`), `miter_limit`, `dash` pattern array, and `dash_offset`.

## Desktop Editor Layout

The `hvector` desktop window is organized into four docked regions built with PoraUI:

| Region | Controls |
|---|---|
| Top Bar | Document title chip, `New` / `Poster` / `Shapes` presets, `Undo` / `Redo`, Zoom (`-`, `100%`, `+`), `Grid` toggle, and `Light` / `Dark` theme switch |
| Left Tool Rail | Tool selectors (`Select`, `Pen`, `Rectangle`, `Ellipse`, `Polygon`, `Star`, `Line`, `Text`, `Pan`) plus quick shape insertion shortcuts |
| Center Viewport | Artboard canvas with optional grid, live artwork rendering, and 8-handle selection bounding boxes |
| Right Dock | Tabbed **Inspector** (geometry readout, Duplicate/Delete, nudge & rotate, alignment, opacity slider, stroke width stepper, fill swatches, Quick Insert, Pathfinder `Union`/`Sub`/`Int`/`XOR`, JSON Command Runner) and **Layers** (layer add, visibility/lock toggles, object stack selection) |

## Pathfinder Operations

Pathfinder operates on the world-space flattened rings of the first two selected items (`vec_geom.path_boolean`):

- **Union:** Combines overlapping shapes into their outer silhouette.
- **Subtract:** Cuts the second shape out of the first (used to construct the crescent moon in the Shapes showcase).
- **Intersect:** Retains only the overlapping region (using exact Sutherland-Hodgman half-plane clipping for convex clips).
- **Exclude:** Produces the symmetric difference (XOR) of both shapes.
- **Offset (`path.offset`):** Expands or contracts a closed path along vertex normals with miter-limit bevel fallback.
