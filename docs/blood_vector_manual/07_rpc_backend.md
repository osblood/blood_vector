# Headless OSchema RPC Backend

Blood Vector ships a two-program architecture following the Hero `blood-one-binary` standard:

| Binary | Package | Dependencies | Role |
|---|---|---|---|
| **`hvector`** | `server/` (`vector_server`) | `vec_*`, `rpcbin`, `command_line` only — **zero UI/GPU libraries** | Headless binary RPC server (`--server`), standard service lifecycle (`--start`, `--stop`, `--status`, `--logs`, `--health`, `--meta`), and full CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`) |
| **`hvector_ui`** | `ui/` (`hvector_ui`) | `vec_*`, `ui`, `poraui.*`, `ui_debug` | Native GPU PoraUI desktop editor window, `--scene`/`--snap` visual capture, and `--debug` live inspection |

Because `hvector` links no X11, Wayland, Vulkan, OpenGL, or EGL libraries (verifiable via `ldd target/hvector`), it runs cleanly on headless servers, CI runners, and containers.

## OSchema Service Contract (`services/blood_vector/`)

The full contract lives under `services/blood_vector/` and is embedded directly into the `hvector` binary at build time via `oschema meta` (`hvector --meta`):

- `services/blood_vector/service.otoml` — `hero.service/1` manifest (`name = "blood_vector"`, `args = ["--server"]`).
- `services/blood_vector/oschemas/intent.otoml` — module-level intent for `hero_router`.
- `services/blood_vector/oschema` — symlink to `oschemas`.

### Domain 1: `blood_vector.document` (11 methods)

Manages open vector documents in the server's multi-document workspace (`std.sync.Mutex<WorkspaceState>`), persistence, and rendering.

| Method | Access | Purpose |
|---|---|---|
| `document_create` | `@auth("vector.document")` | Create a blank or preset (`empty`, `poster`, `shapes`) document and return `DocumentInfo` |
| `document_open` | `@auth("vector.document")` | Open a `.bvec`, `.bvecz`, or `.svg` file into the workspace |
| `document_list` | `@auth("vector.document") @readonly` | List all currently open documents |
| `document_info` | `@auth("vector.document") @readonly` | Return dimensions, layers, item count, version, and undo/redo flags |
| `document_layers` | `@auth("vector.document") @readonly` | List all layers with visibility, lock, opacity, and badge color |
| `document_save` | `@auth("vector.document")` | Save an open document back to its path or a new save-as path |
| `document_export` | `@auth("vector.document")` | Export to `.svg`, `.bvec`, `.bvecz`, `.pdf`, `.png`, `.jpeg`, `.bmp`, or `.qoi` |
| `document_export_svg` | `@auth("vector.document") @readonly` | Return standalone SVG XML string directly over RPC |
| `document_render` | `@auth("vector.document") @readonly` | Rasterize the active artboard headlessly and return base64-encoded PNG bytes |
| `document_undo` | `@auth("vector.document")` | Undo (`redo: false`) or redo (`redo: true`) the last document change |
| `document_close` | `@auth("vector.document")` | Close an open document and release its workspace slot |

### Domain 2: `blood_vector.draw` (19 methods)

Provides typed drawing, styling, transform, Pathfinder boolean, layer, and command-batch operations against any open `document_id`.

| Method Group | Methods |
|---|---|
| Inspection & Primitives | `item_list`, `add_rect`, `add_ellipse`, `add_polygon`, `add_star`, `add_line`, `add_path`, `add_text`, `item_delete` |
| Transform, Style & Align | `item_transform`, `item_style`, `item_align` |
| Pathfinder & Layers | `path_boolean` (`union`/`subtract`/`intersect`/`exclude`), `path_offset`, `layer_add`, `layer_toggle` |
| Unified Command Engine | `command_run`, `command_batch` (atomic multi-step undo), `command_list` |

### Domain 3: `blood_vector.system` (2 methods)

| Method | Access | Purpose |
|---|---|---|
| `ping` | `@auth(public)` | Fast liveness check returning `true` |
| `health` | `@readonly` | Authenticated health readout (`version`, `uptime`, `open_documents`, `total_items`, `commands`) |

## Running Headlessly

Start the binary RPC server in the foreground or under `hero_proc`:

```sh
# Foreground headless server (binds ~/hero/var/sockets/local/blood_vector/rpc_bin.sock)
hvector --server

# Isolated test instance on its own socket
hvector --server test_blood_vector

# Smoke-test a running headless server over rpc_bin.sock
hvector try test_blood_vector

# Standard Hero lifecycle & metadata commands
hvector --meta
hvector --version
hvector --start
hvector --status
hvector --stop
```

`hvector --server` registers `rpcbin.stop_signals()` before spawning worker tasks so `SIGTERM` and `SIGINT` exit cleanly and remove `rpc_bin.sock`.
