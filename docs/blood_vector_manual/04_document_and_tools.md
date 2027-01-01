# Document Model and Desktop Studio

This reference chapter documents the core data types in `vec_doc`, the `hvector_ui` desktop studio layout and menus, vector/typography/dimension inspectors, Live FX generators, multi-artboards, the PoraUI file browser, and preference persistence.

## Coordinate System, Artboards, and Shapes

Blood Vector uses a top-left origin coordinate system (`+X` right, `+Y` down) measured in logical document points, matching SVG and screen layout conventions. A `vec_doc.Document` holds one or more `Artboard` entries (`x`, `y`, `width`, `height`, `background`) and a stack of `Layer` entries (`visible`, `locked`, `opacity`).

<!-- mdbooklet:avoid-break-start -->
| Shape Variant | Fields | Notes |
|---|---|---|
| `Rect` | `x`, `y`, `w`, `h`, `rx`, `ry` | Sharp or rounded corners approximated with `KAPPA` cubic Beziers |
| `Ellipse` | `cx`, `cy`, `rx`, `ry` | Four-segment cubic Bezier ellipse |
| `Polygon` | `cx`, `cy`, `radius`, `sides`, `rotation_deg` | Regular `N`-gon (`sides >= 3`) |
| `Star` | `cx`, `cy`, `outer_r`, `inner_r`, `points`, `rotation_deg` | Alternating outer/inner vertices |
| `Line` | `x1`, `y1`, `x2`, `y2` | Open line segment |
| `Path` | `path: vec_geom.Path` | Arbitrary sequence of `Move`, `Line`, `Quad`, `Cubic`, and `Close` segments |
| `Text` | `x`, `y`, `content`, `font_size`, `font_family`, `bold`, `letter_spacing`, `align` | Vector text exported natively to SVG/PDF and stroke-rendered in raster previews |
| `Dimension` | `x1`, `y1`, `x2`, `y2`, `offset`, `dim_kind`, `unit`, `precision` | Technical linear, radius, or angle measurement annotation |
| `Group` | `children: Vec<u64>`, `clip_first: bool` | Logical grouping and clipping-mask metadata |
<!-- mdbooklet:avoid-break-end -->

## Desktop Studio Layout & Menu Bar

`hvector_ui` is built natively on **PoraUI (`poraui.*`)** using the `.Poracode` studio theme (resolved once in `Model.theme` and updated on theme toggle).

<!-- mdbooklet:avoid-break-start -->
| Region | Controls |
|---|---|
| Top Header (`46 px`) | macOS traffic-light spacer, desktop menu bar (`File \| Edit \| Object \| Path \| Effect \| View`), `Undo` / `Redo`, Zoom (`-`, `100%`, `+`), **Command Palette**, `Light` / `Dark` theme toggle, and primary **Export** button |
| Context Options Bar (`40 px`) | Active tool chip (`Select (V)`), `Grid`, `Snap to Grid`, and `Smart Guides` toggles, multi-document tabs with unsaved `•` dirty indicator, and active artboard dimensions chip |
| Left Tool Rail | 14 vector tools (`Select`, `Direct Select`, `Pen`, `Pencil`, `Rectangle`, `Ellipse`, `Polygon`, `Star`, `Line`, `Text`, `Dimension`, `Eyedropper`, `Hand`, `Zoom`) plus live Fill/Stroke swatch indicators and Swap button (automatically switches to 2 columns on short windows `< 680 px`) |
| Center Viewport | Full-resolution GPU-textured artboard canvas with interactive click/drag drawing, hit-test selection, pan/zoom wheel support, 8-handle transform boxes, Bezier anchor & tangent handles, Smart Guides, and floating contextual toolbar (`Offset`, `Outline`, `Duplicate`, `Clip`, `Flip`, `Delete`) |
| Split Right Inspector (`356 px`) | Top dock tabs (**Props**, **FX**, **Color**, **Boards**) stacked above the always-visible bottom dock (**Layers** with search filter, visibility/lock toggles, Z-order list, and quick actions; **History** with Undo/Redo stack) |
<!-- mdbooklet:avoid-break-end -->

### Desktop Menus

- **File:** `New Document…`, `Open…`, `Save`, `Save As…`, `Export As…`, and starter demos (`Neon Drive`, `Radial Mandala`, `Live Blends`).
- **Edit:** `Undo`, `Redo`, `Duplicate`, `Delete`, `Select All`, `Deselect`, `Command Palette…`.
- **Object:** Insert primitives (`Rectangle`, `Ellipse`, `Polygon`, `Star`, `Bezier Curve`, `Text`), `Group` / `Ungroup`, `Make / Release Clipping Mask`, `Flip Horizontal / Vertical`, `Rotate ±15°`, `Align Left / Center X / Right`, `Distribute Horizontally`.
- **Path:** Pathfinder booleans (`Unite`, `Subtract`, `Intersect`, `Exclude`), `Offset Path (+8px)`, `Convert to Path`, `Outline Stroke`, `Reverse Path Direction`.
- **Effect:** `Create Live Blend`, `Radial Repeat (Mandala)`, `Grid Repeat`, `Apply Envelope Warp`, `Enable/Disable Outer Glow`, `Enable/Disable Drop Shadow`, `Add Artboard`, `Duplicate Artboard`.
- **View:** `Zoom In`, `Zoom Out`, `Reset Zoom (100%)`, `Show/Hide Grid`, `Enable/Disable Snap to Grid`, `Show/Hide Smart Guides`, `Command Palette…`, `Light / Dark Appearance`.

## Contextual Inspectors: Type, Dimensions, Transform & Pathfinder

The **Props** tab adapts automatically to the active selection:

- **Character & Type:** Appears when a `Text` item is selected, providing live text editing, `Bold` toggle, `Size (pt)` slider (`10–120 pt`), and `Tracking` slider (`-4..20`).
- **Dimension Annotation:** Appears when a `Dimension` item is selected, switching between `linear`, `radius`, and `angle` modes, units (`px`, `mm`, `in`), and decimal precision (`.0`, `.1`, `.2`).
- **Transform & Appearance:** Nudge (`±10 px`), scale (`0.9×` / `1.1×`), rotate (`±15°`), flip, fill swatches, stroke width (`0/1/2/4/8`), cap (`Butt`/`Round`), join (`Miter`/`Bevel`), dashed stroke switch, blend modes (`Normal`/`Multiply`/`Screen`, not in an exported SVG or PDF yet), and opacity slider.
- **Pathfinder & Path Ops:** `Unite`, `Subtract`, `Intersect`, `Exclude` booleans on two selected shapes, plus `Clip Mask` / `Release` (not in an exported SVG or PDF yet), `To Path`, `Reverse`, and `Outline` stroke expansion.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 6: Radial Mandala artwork with a selected Radius Dimension annotation showing the contextual Dimension Annotation inspector." -->
![Radial Mandala Artwork with Dimension Annotation Inspector](img/mandala_light.png)

<!-- mdbooklet:page-break -->

## Live FX and Color Controls

### FX Tab

The **FX** tab provides non-destructive style effects (glow and shadow) and generators that make new shapes. The names say *Live*, but the new shapes do not follow when you change the first one:

- **Outer Glow & Drop Shadow:** Toggle switches, glow color swatches, Soft/Hard shadow presets, and Blur / Opacity sliders. You can change them at any time. They are not in an exported SVG or PDF yet.
- **Live Blend (Ribbons):** Select 2 shapes, choose step count (`2–24`), and make the shapes between them.
- **Live Repeat:** Makes copies: **Radial Repeat** mandalas (`3–24` copies, `20–220 px` radius) or **Grid Repeat** arrays (`2×3`, `3×3`, `4×4`).
- **Envelope Distort / Warp:** Apply `Arc`, `Flag`, `Bulge`, or `Rise` deformations with bend strength from `-100%` to `+100%`. This changes the shape itself: a circle or a text becomes a path.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 7: FX tab with the shapes that Live Blend made between two lines, Outer Glow/Drop Shadow switches, and Radial/Grid Repeat controls." -->
![Live FX Inspector and Blend Ribbons](img/fx_panel_light.png)

### Color Tab

The **Color** tab embeds PoraUI's native color widgets (`poraui.color_area`, `poraui.color_slider`, `poraui.color_field`, and `poraui.color_swatch_picker`) with a **Fill / Stroke** target toggle, **Swap**, **None** (clear fill), and **Linear / Radial Gradient** controls with secondary stop swatches and angle slider (`0–360°`). In an exported PDF a gradient becomes one colour. See Figure 5 in [Your First Poster and Icon in 5 Minutes](03_first_project_guide.md) for the live Color Picker layout.

## Multi-Artboards, File Browser, and Theme Persistence

- **Boards Tab:** Add, duplicate, select, or delete artboards, apply quick size presets (`800×600`, `600×700`, `1080×1080`), and set per-artboard background colors. An exported PDF has only the first artboard.
- **PoraUI File Browser (`Open`, `Save As`, `Export Artwork`):** Features a `Places` sidebar (`Home`, `Desktop`, `Documents`, `Downloads`, `Pictures`), `Recent` files list, parent folder button, clickable `poraui.breadcrumbs`, live `poraui.search_field` filtering, `poraui.list_box` directory view showing folders and supported vector files (`.bvec`, `.bvecz`, `.svg`), and overwrite warnings when replacing an existing file.
- **Unsaved Changes Guard:** Attempting to load a demo preset while the active document has unsaved edits (`dirty == true`) opens a confirmation modal (`Don't Save`, `Cancel`, `Save…`) before discarding work.
- **Light / Dark:** one setting for all Blood windows, kept in `~/.config/hero-blood/theme.env` (`THEME_DARK=true` or `false`). Recent file paths are kept in `$PATH_VAR/hvector_ui_recent.txt`.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 8: Native PoraUI Open Vector File browser modal with Places sidebar, Recent list, breadcrumb path bar, and live filename filtering." -->
![Open Vector File Browser Modal](img/open_modal_light.png)
