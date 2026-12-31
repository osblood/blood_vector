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

The `hvector_ui` desktop studio is built natively on **PoraUI (`poraui.*`)** using `ThemeBuilder` (`.Poracode` studio palette in Dark and Light appearances) and full-resolution GPU-uploaded artwork textures:

| Region | Controls |
|---|---|
| Top Bar | File actions (`New`, `Open`, `Save`, `Export` modals), multi-document tabs with unsaved `*` dirty indicator, `Undo` / `Redo`, Zoom (`-`, `100%`, `+`), `Grid`, `Snap`, and `Smart Guides` toggles, searchable **Command Palette**, and `Light` / `Dark` theme toggle |
| Left Tool Rail | 14 icon tools (`Select`, `Direct Select`, `Pen`, `Pencil`, `Rectangle`, `Ellipse`, `Polygon`, `Star`, `Line`, `Text`, `Dimension`, `Eyedropper`, `Hand`, `Zoom`) plus active Fill and Stroke swatch indicators |
| Center Viewport | Full-resolution GPU-textured artboard canvas with interactive click/drag drawing, hit-test selection, Smart Guides, pan/zoom wheel support, 8-handle selection boxes, Bezier anchor & tangent handles, and a floating PoraUI contextual toolbar (`Offset`, `Outline`, `Duplicate`, `Clip`, `Flip`, `Delete`) |
| Right Dock | Underlined **Props** (Quick Insert, contextual **Character / Typography** editor & **Dimension Annotation** inspector, Transform, Appearance with Gradient Stops/Angle, Stroke Cap/Join/Dash, Blend Mode, Opacity, Align/Distribute, Group/Ungroup, Clip Mask, Pathfinder), **FX** (Live **Outer Glow**, **Drop Shadow**, **Live Blend** ribbons, **Radial & Grid Repeat**, **Envelope Distort / Warp**), **Layers** (search filter, visibility/lock, Z-order stack), and **Boards** (Multi-Artboard Add/Duplicate/Delete/Resize/Background + Undo/Redo History) |
| Overlays | PoraUI `modal` dialogs for **New Document** (6 starter templates including Neon Drive, Live Blends Ribbons, and Radial Mandala), **Open File** (directory browser & recent files), **Save / Save As** (`.bvec`, `.bvecz`, `.svg`), **Export As** (`SVG`, `PNG`, `JPEG`, `BMP`, `QOI`, `PDF` with `1x`/`2x`/`3x` scale & transparent background), searchable `command_palette`, and `toast_region` notifications |

## Pathfinder and Path Operations

Pathfinder operates on the world-space flattened rings of the first two selected items (`vec_geom.path_boolean`):

- **Union (`path.union`):** Combines overlapping shapes into their outer silhouette.
- **Subtract (`path.subtract`):** Cuts the second shape out of the first (used to construct the crescent moon in the Shapes showcase).
- **Intersect (`path.intersect`):** Retains only the overlapping region (using exact Sutherland-Hodgman half-plane clipping for convex clips).
- **Exclude (`path.exclude`):** Produces the symmetric difference (XOR) of both shapes.
- **Offset (`path.offset`):** Expands or contracts a closed path along vertex normals with miter-limit bevel fallback.
- **Simplify (`path.simplify`):** Reduces path vertices via Ramer-Douglas-Peucker simplification.
- **Reverse (`path.reverse`):** Reverses subpath winding direction.
- **Convert to Path (`path.convert_to_path`) & Outline Stroke (`path.outline_stroke`):** Bakes transforms into editable Bezier paths or expands strokes into filled silhouettes.
