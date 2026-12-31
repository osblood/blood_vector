# Document, Artboards, Layers & View

This page documents the remaining **38 engine commands** covering documents (`doc.*`), artboards (`artboard.*`), layers (`layer.*`), selection (`select.*`), editing (`edit.*`), transforms (`transform.*`), arrangement (`arrange.*`), and viewport controls (`view.*`), followed by the complete `hvector` CLI flag reference.

## Document Commands (`doc.*`)

| Command ID | Shortcut | Parameters | Description |
|---|---|---|---|
| `doc.new` | `Ctrl+N` | `{title?, width?, height?, background?}` | Create a blank document with one artboard (`800x600` default; returns `DocSummary` JSON) |
| `doc.demo_neon` | — | `{}` | Load the Neon Drive synthwave poster showcase |
| `doc.demo_ribbons` | — | `{}` | Load the Live Blends smooth ribbons showcase |
| `doc.demo_mandala` | — | `{}` | Load the Radial Repeat Mandala showcase |
| `doc.demo_poster` | — | `{}` | Load the multi-layer Dusk Poster showcase |
| `doc.demo_shapes` | — | `{}` | Load the Pathfinder & Shapes showcase |
| `doc.info` | — | `{}` | Return `DocSummary` JSON (`title`, `artboards`, `width`, `height`, `layers`, `items`, `selected`) |
| `doc.set_title` | — | `{title}` | Update the document title |
| `doc.resize_artboard` | — | `{width, height}` | Resize the active artboard (`width >= 16`, `height >= 16`) |

## Artboards & Layers (`artboard.*`, `layer.*`)

<!-- mdbooklet:avoid-break-start -->
| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `artboard.add` | Artboards | `{name?, width?, height?}` | Append a new artboard beside the primary artboard and make it active |
| `artboard.duplicate` | Artboards | `{}` | Duplicate the active artboard |
| `artboard.delete` | Artboards | `{}` | Remove the active artboard if more than one artboard exists |
| `layer.add` | Layers | `{name?}` | Add a new layer, make it active, and return `{"id": <u64>}` |
| `layer.toggle_visible` | Layers | `{id}` | Show or hide a layer by numeric `id` (defaults to active layer) |
| `layer.toggle_locked` | Layers | `{id}` | Lock or unlock a layer by numeric `id` (defaults to active layer) |
<!-- mdbooklet:avoid-break-end -->

## Selection & Edit History (`select.*`, `edit.*`)

<!-- mdbooklet:avoid-break-start -->
| Command ID | Shortcut | Parameters | Description |
|---|---|---|---|
| `select.item` | — | `{id, add?}` | Select an item by numeric `id` (`add: true` appends to current selection) |
| `select.all` | `Ctrl+A` | `{}` | Select all visible, unlocked items on visible, unlocked layers |
| `select.none` | `Escape` | `{}` | Clear the current selection |
| `edit.undo` | `Ctrl+Z` | `{}` | Undo the previous operation |
| `edit.redo` | `Ctrl+Shift+Z` | `{}` | Redo the previously undone operation |
| `edit.delete` | `Delete` | `{id?}` | Delete selected items, or delete a specific item when `id` is provided |
| `edit.duplicate` | `Ctrl+D` | `{dx?, dy?}` | Duplicate selected items offset by `(dx, dy)` px (defaults `20, 20`) and select the copies |
<!-- mdbooklet:avoid-break-end -->

## Transforms & Arrangement (`transform.*`, `arrange.*`)

| Command ID | Shortcut | Parameters | Description |
|---|---|---|---|
| `transform.translate` | — | `{dx, dy}` | Translate selected items by `(dx, dy)` px |
| `transform.scale` | — | `{sx, sy?}` | Scale selected items around their bounding-box center (`sy` defaults to `sx`; default `1.1`) |
| `transform.rotate` | — | `{deg}` | Rotate selected items in degrees around their bounding-box center (default `15.0`) |
| `transform.flip_h` | — | `{}` | Mirror selected items horizontally |
| `transform.flip_v` | — | `{}` | Mirror selected items vertically |
| `arrange.bring_front` | `Ctrl+]` | `{}` | Move the first selected item to the top of the paint stack |
| `arrange.send_back` | `Ctrl+[` | `{}` | Move the first selected item to the bottom of the paint stack |
| `arrange.align` | — | `{mode}` | Align selected items (`left\|center_x\|right\|top\|center_y\|bottom`) |
| `arrange.distribute_h` | — | `{}` | Evenly distribute 3 or more selected items horizontally |
| `arrange.distribute_v` | — | `{}` | Evenly distribute 3 or more selected items vertically |

## Viewport Controls (`view.*`)

<!-- mdbooklet:avoid-break-start -->
| Command ID | Shortcut | Parameters | Description |
|---|---|---|---|
| `view.zoom_in` | `Ctrl+=` | `{}` | Multiply canvas zoom by `1.25` (clamped to `0.25..8.0`) |
| `view.zoom_out` | `Ctrl+-` | `{}` | Divide canvas zoom by `1.25` (clamped to `0.25..8.0`) |
| `view.zoom_reset` | `Ctrl+0` | `{}` | Reset canvas zoom to `100%` and pan offset to `(0, 0)` |
| `view.toggle_grid` | `Ctrl+'` | `{}` | Show or hide the canvas grid |
| `view.toggle_snap` | — | `{}` | Enable or disable snapping to the grid |
| `view.toggle_smart_guides` | `Ctrl+U` | `{}` | Show or hide smart alignment guides while dragging |
<!-- mdbooklet:avoid-break-end -->

## Headless CLI Subcommands & Flags (`hvector`)

`server/cli.blood` and `server/main.blood` expose both headless document subcommands and standard Hero service lifecycle flags:

| Invocation | Flags & Arguments | Behavior |
|---|---|---|
| `hvector new OUT` | `[--preset empty\|poster\|shapes] [--width W] [--height H] [--title T]` | Create a new `.bvec`, `.bvecz`, `.svg`, `.pdf`, or raster file (`800x600` default) |
| `hvector info FILE` | `[--json]` | Print artboard dimensions, layer list, and item counts (plain text or JSON) |
| `hvector render IN OUT` | `[--width W] [--height H] [--scale S] [--quality Q] [--bg #hex\|transparent]` | Rasterize a vector file to `.png`, `.jpg`, `.bmp`, or `.qoi` (`--background` aliases `--bg`; `quality` default `90`) |
| `hvector convert IN OUT` | `[--width W] [--height H] [--scale S] [--quality Q] [--bg #hex\|transparent]` | Convert between `.bvec`, `.bvecz`, `.svg`, `.pdf`, and raster formats |
| `hvector run` | `[--in FILE] [--cmd ID [--params JSON]]... [--out FILE] [--export FILE] [--width W] [--height H] [--scale S]` | Execute one or more engine commands sequentially and save/export the result |
| `hvector batch SCRIPT.json` | `[--in FILE] [--out FILE] [--export FILE] [--width W] [--height H] [--scale S]` | Run a JSON command array atomically as one undo step with rollback on error |
| `hvector commands` | `[--json]` | Print all 73 registered engine commands as TSV or pretty-printed JSON |
| `hvector try [NAME]` | Optional service name (default `blood_vector`) | Smoke-test a running `hvector --server` over `rpc_bin.sock` (`ping` + authenticated round-trip if `hero_router` is running) |
| `hvector --server [NAME]` | Optional service name (default `blood_vector`) | Run the headless OSchema binary RPC server on `rpc_bin.sock` |
| `hvector --start \| --stop \| --status \| --logs \| --health \| --meta \| --version` | Standard Hero `command_line` flags | Manage the background service via `hero_proc` or print embedded service metadata and version |
