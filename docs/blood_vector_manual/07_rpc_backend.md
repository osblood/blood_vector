# Headless OSchema RPC Backend

Blood Vector ships a two-program architecture following the Hero `blood-one-binary` standard so headless servers, CI runners, and containers never pull in windowing or GPU dependencies.

<!-- mdbooklet:avoid-break-start -->
| Binary & Package | Dependencies | Role |
|---|---|---|
| **`hvector`** (`server/` · `vector_server`) | `vec_*`, `rpcbin`, `command_line` only — **zero UI/GPU libraries** | Headless binary RPC server (`--server`), standard service lifecycle (`--start`, `--stop`, `--status`, `--logs`, `--health`, `--meta`), and full CLI (`new`, `info`, `render`, `convert`, `run`, `batch`, `commands`) |
| **`hvector_ui`** (`ui/` · `hvector_ui`) | `vec_*`, `ui`, `poraui.*`, `ui_debug` | Native GPU PoraUI desktop editor window, `--scene`/`--snap` visual capture, and `--debug` live inspection |
<!-- mdbooklet:avoid-break-end -->

## Service Manifest and Running Headlessly

The complete OSchema service contract lives under `services/blood_vector/` (`service.otoml`, `oschemas/intent.otoml`, and the three domain folders `document`, `draw`, and `system`) and is embedded directly into the `hvector` binary at build time via `oschema meta` (`hvector --meta`).

Start the binary RPC server in the foreground or manage it through `hero_proc`:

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

## Live OSchema Contract Diagrams

The following pages are rendered directly from `services/blood_vector/oschemas/` at build time, documenting every type, error, capability tag, and `input → method → output` flow across `document` (11 methods), `draw` (19 methods), and `system` (2 methods).

!!oschemas path:../../services/blood_vector/oschemas order:document,draw,system name:'OSchema Contract Diagrams'
