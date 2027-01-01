# Your First Poster and Icon in 5 Minutes

This hands-on walkthrough guides a first-time user from launching `hvector_ui` to drawing vector shapes, combining geometry with Pathfinder booleans, applying gradients and Live FX, adding crisp typography, organizing layers, and exporting production SVG, PNG, and PDF files.

## Launch and Workspace Tour

Start the studio from any terminal (after running `make install` once so `~/hero/bin` is on your `PATH`):

```sh
hvector_ui              # opens the starter artwork
hvector_ui demo.bvec    # opens a .bvec, .bvecz, or .svg file
```

Blood Vector opens directly into the **Neon Drive** starter artwork so you can immediately explore live shapes, glows, and layers. Notice five clean studio zones:

1. **Top Menu & Action Bar:** Desktop menus (`File | Edit | Object | Path | Effect | View`), `Undo` / `Redo`, Zoom controls, **Command Palette** (`⌘K`), **Light / Dark** toggle, and the primary **Export** button.
2. **Context Options Bar:** Active tool badge, `Grid`, `Snap to Grid`, and `Smart Guides` toggles, open document tabs (with a `•` dot when unsaved), and the artboard size readout.
3. **Left Tool Rail:** 14 vector tools (`V`, `A`, `P`, `N`, `R`, `E`, `Y`, `S`, `L`, `T`, `D`, `I`, `H`, `Z`) plus Fill/Stroke swatches and Swap (`X`).
4. **Center Canvas & Contextual Bar:** Interactive GPU artboard with 8-handle transform boxes, Bezier anchor handles, and a floating bottom bar (`Offset`, `Outline`, `Duplicate`, `Clip`, `Flip`, `Delete`).
5. **Split Right Inspector:** Top tabs (`Props | FX | Color | Boards`) stacked above the always-visible bottom dock (`Layers | History`).

<!-- mdbooklet:image width="100%" align="center" caption="Figure 3: Desktop File menu popover showing New, Open, Save, Export shortcuts and built-in starter demos." -->
![Desktop File Menu and Inspector Overview](img/menu_light.png)

## Step 1: Create a New Document and Draw Shapes

Press `⌘N` (or choose **File → New Document…**) to open the New Document dialog:

1. Set the title to `Hero Badge`, choose `800 × 600` (or `1080 × 1080` for a square icon), pick a deep navy background (`#0F172A`), and click **Create**.
2. Press `Y` (Polygon tool) or click **Poly** under **Props → Quick Insert** to place a regular hexagon emblem on the artboard.
3. Press `E` (Ellipse tool) and drag two overlapping circles on the canvas to form a crescent silhouette.
4. Press `P` (Pen tool) or click **Curve** to insert a smooth cubic Bezier wave, then switch to **Direct Select (`A`)** to inspect its blue anchor points and tangent handles directly on the canvas.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 4: Direct Select (A) mode editing a dashed cubic Bezier wave alongside a crescent boolean, hexagon badge, and star primitive." -->
![Vector Shapes and Bezier Handle Editing](img/shapes_light.png)

## Step 2: Combine Shapes with Pathfinder Booleans

Pathfinder booleans let you build complex icons cleanly from simple primitives:

1. Switch to **Select (`V`)** and select two overlapping ellipses (for example, click the first circle, then use **Edit → Select All** or select both shapes in the Layers dock).
2. Open the **Path** menu (or scroll to **Pathfinder** in the **Props** tab) and pick:
   - **Unite (Union)** to merge two shapes into one clean silhouette.
   - **Subtract** to carve the top circle out of the bottom circle, creating a crisp crescent moon.
   - **Intersect** to keep only the overlapping lens region.
   - **Exclude (XOR)** to punch out the overlap while keeping both outer lobes.
3. Click **Offset** on the floating canvas bar (or **Path → Offset Path (+8px)**) to expand a clean outer badge contour around your new boolean shape.

## Step 3: Apply Gradients in the Color Picker

Select your emblem or crescent, then switch the top-right inspector to the **Color** tab:

1. Confirm **Fill** is active at the top of the Color tab (click **Stroke** or press `X` to swap Fill and Stroke at any time).
2. Drag inside the 2D saturation/brightness area and hue slider, type a hex value such as `#E8573F`, or tap a studio swatch.
3. Click **Linear** or **Radial** under **Gradient**, pick your secondary stop swatch, and adjust the **Angle** slider (`0–360°`) until the highlight catches the top-left edge of your badge.
4. Switch back to **Props** to set a `2 px` or `4 px` light stroke with `Round` caps or toggle a dashed stroke for technical accents.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 5: Full 2D HSB Color Picker with Fill/Stroke toggle, hex entry, preset swatches, and Linear/Radial gradient controls." -->
![2D HSB Color Picker and Gradient Controls](img/color_light.png)

## Step 4: Add Outer Glow, Drop Shadow, and Live FX

Switch the top-right inspector to the **FX** tab to add depth without flattening your vectors:

1. **Outer Glow:** Toggle **Outer Glow** on, pick a vibrant cyan or magenta swatch, and raise **Blur** and **Opacity** for a crisp neon halo behind your emblem or headline. Glow and shadow are in a PNG or JPEG, and not in an SVG or PDF yet.
2. **Drop Shadow:** Toggle **Drop Shadow** on and choose the **Soft** or **Hard** preset to lift the badge cleanly off dark or light backgrounds.
3. **Live Generators (optional).** They make ordinary new shapes. When you change the first shape later, the new ones do not follow:
   - Select any two curves and click **Create Live Blend (2 shapes)** to interpolate smooth multi-step color ribbons.
   - Select a petal or bead and click **Radial Repeat** to generate a symmetrical mandala in one click, or **Grid 2×3** for tiled icon sheets.
   - Use **Effect → Apply Envelope Warp** (`Arc`, `Flag`, `Bulge`, `Rise`) to bend text banners or ribbons. It changes the shape itself; undo brings the old one back.

## Step 5: Add Typography and Arrange Layers

1. Press `T` (Text tool) or click **Props → Quick Insert → Text** to place a headline below your emblem.
2. With the text selected, use the contextual **Character & Type** panel in **Props** to edit the text string (for example, `HERO VECTOR`), enable **Bold**, set **Size (pt)** to `54`, and tune **Tracking** for balanced letter spacing.
3. In the always-visible bottom **Layers** dock:
   - Click the `+` button to add separate layers (`Backdrop`, `Emblem`, `Typography`).
   - Use the **eye** icon to toggle layer visibility and the **lock** icon to protect finished background layers while editing foreground details.
   - Use the **Filter objects…** search bar to locate any item immediately in complex posters.
   - Click the **History** tab beside **Layers** whenever you want to review or step back through Undo/Redo states (`⌘Z` / `⇧⌘Z`).

## Step 6: Save and Export to SVG, PNG, and PDF

1. **Save your editable source project:** Press `⌘S` (or `⇧⌘S` for **Save As…**) and save as `.bvec` (plain JSON) or `.bvecz` (compressed ZIP bundle with an embedded SVG preview).
2. **Export final assets:** Press `Opt+⇧⌘S` (or click the blue **Export** button in the top-right corner):
   - Choose **SVG** for scalable web icons and UI assets. Glow, shadow, blend modes and clipping masks are not in it yet.
   - Choose **PNG** at **2x** or **3x** scale—and toggle **Transparent BG** on—for crisp HiDPI app icons.
   - Choose **PDF** for a poster in plain colours. It misses the same things as the SVG, a gradient becomes one colour, and only the first artboard is in it. For a poster with effects, take a large PNG.

Prefer to reproduce the same badge automatically from the terminal? Run a one-line CLI export right after saving:

```sh
hvector render hero_badge.bvec hero_badge_2x.png --scale 2 --bg transparent
hvector convert hero_badge.bvec hero_badge.svg
hvector convert hero_badge.bvec hero_badge.pdf
```

## Full Keyboard Shortcuts Quick-Card

Keyboard shortcuts are automatically suppressed while any modal, dropdown menu, or Command Palette is open:

<!-- mdbooklet:avoid-break-start -->
| Shortcut | Action | Shortcut | Action |
|---|---|---|---|
| `V` | Select tool | `⌘N` | New Document modal |
| `A` | Direct Select (Bezier nodes) | `⌘O` | Open File browser |
| `P` / `N` | Pen / Pencil tool | `⌘S` / `⇧⌘S` | Save / Save As |
| `R` / `E` | Rectangle / Ellipse tool | `Opt+⇧⌘S` | Export Artwork modal |
| `Y` / `S` | Polygon / Star tool | `⌘Z` / `⇧⌘Z` | Undo / Redo |
| `L` / `T` / `D` | Line / Text / Dimension tool | `⌘D` / `⌫` | Duplicate / Delete selection |
| `I` / `H` / `Z` | Eyedropper / Hand / Zoom tool | `⌘A` / `Esc` | Select All / Clear selection |
| `X` | Swap Fill & Stroke colors | `⌘G` / `⇧⌘G` | Group / Ungroup |
| `⌘+` / `⌘−` / `⌘0` | Zoom In / Out / Reset 100% | `⌘K` | Open Command Palette |
<!-- mdbooklet:avoid-break-end -->

## Troubleshooting

<!-- mdbooklet:avoid-break-start -->
| Symptom | Cause | Fix |
|---|---|---|
| `hvector: command not found` or `hvector_ui: command not found` | `~/hero/bin` is not in your shell `PATH` or binaries have not been installed | Run `make install` in the repo and add `export PATH="$HOME/hero/bin:$PATH"` to your shell profile |
| Pathfinder booleans (`Unite`, `Subtract`, `Intersect`, `Exclude`) or **Live Blend** are disabled | These operations require at least two selected shapes | Select two overlapping shapes (or use `⌘A` when testing on a two-shape canvas) and retry |
| Shortcuts (`V`, `R`, `⌘Z`) do not trigger while editing | A dropdown menu, modal dialog, or the Command Palette (`⌘K`) is open | Press `Esc` or click outside the popover to return focus to the canvas |
| The theme changes by itself, or is not kept | All Blood windows share `~/.config/hero-blood/theme.env` | Click the Light/Dark icon in the top bar once. When it is not kept, check that the file is no symlink and can be written |
| Imported `.svg` looks slightly different in font rendering | Raster previews draw built-in geometric stroke glyphs without external system fonts | Export to `.svg` or `.pdf` for native text elements, or convert stylized display text via `Path → Convert to Path` |
| `hvector try` reports connection refused | The headless RPC server is not running on the target socket | Start it first with `hvector --server` (or `hvector --start`) before calling `hvector try` |
<!-- mdbooklet:avoid-break-end -->
