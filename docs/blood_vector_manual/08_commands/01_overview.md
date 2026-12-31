# Command Engine & CLI Overview

Every editing action in Blood Vector—whether triggered from the desktop studio (`hvector_ui`), the headless CLI (`hvector`), or the OSchema binary RPC server (`hvector --server`)—executes through the same unified command engine in `lib/vec_engine/engine.blood`.

The registry exposes **73 commands** across **14 categories**. Each command takes a string ID (such as `draw.rect` or `effect.outer_glow`) and a JSON parameter object (default `{}`), records an undo snapshot before mutating the document, and returns a structured result:

```json
{
  "ok": true,
  "message": "Added Rectangle #1",
  "data_json": "{\"id\":1}"
}
```

## Four Ways to Run Commands

<!-- mdbooklet:avoid-break-start -->
| Surface | Entry Point | Undo Behavior | Best For |
|---|---|---|---|
| Desktop Studio (`hvector_ui`) | Menus, Inspector, Tool Rail, or Command Palette (`⌘K`) | One undo step per command | Interactive illustration, visual inspection, keyboard-first workflows |
| Headless CLI — Single / Chained | `hvector run [--in FILE] --cmd ID [--params JSON]...` | One undo step per `--cmd` | Shell scripts, CI asset pipelines, quick edits |
| Headless CLI — Atomic Batch | `hvector batch SCRIPT.json [--in FILE]` | One atomic undo step; full rollback on any error | Procedural artwork generation, deterministic builds |
| OSchema Binary RPC | `draw.command_run` and `draw.command_batch` | Single step (`command_run`) or atomic batch (`command_batch`) | AI agents, remote Hero services, live multi-step automation |
<!-- mdbooklet:avoid-break-end -->

## Command Palette (`⌘K`) in `hvector_ui`

Press `⌘K` (or click **Command Palette** in the top header) inside `hvector_ui` to open the live command launcher backed by `vec_engine.list_commands()`. Typing filters across command IDs, labels, and categories; pressing `Enter` dispatches the selected command through `Session.execute` with its default parameters.

## Single vs. Atomic Batch Execution for AI Agents

When driving Blood Vector over binary RPC (`rpc_bin.sock`), prefer `draw.command_batch` for multi-step scenes and `draw.command_run` for single interactive edits:

- **`draw.command_run(CommandRun)`** accepts `{ document_id, cmd, params_json? }` and returns `CommandReply { ok, message, data_json }`.
- **`draw.command_batch(CommandBatch)`** accepts `{ document_id, batch_json }` where `batch_json` is a JSON array of `{ "cmd": "...", "params": { ... } }` steps. `Session.execute_batch` snapshots the document before step 0, runs every command with `record_history = false`, and either commits one combined undo entry (`Batch (N cmds)`) or rolls the entire document back to its pre-batch state if any step fails.
- **`draw.command_list()`** returns the live `[CommandInfo]` catalog (`id`, `label`, `category`, `shortcut`, `description`, `params_doc`) so agents can discover available commands without hardcoding schemas.

### Example: Single RPC Call (`draw.command_run`)

```json
{
  "document_id": "doc_1",
  "cmd": "draw.star",
  "params_json": "{\"name\":\"Badge Star\",\"cx\":200,\"cy\":200,\"outer_r\":80,\"inner_r\":34,\"points\":5,\"fill\":\"#ffb347\"}"
}
```

### Example: Atomic Batch (`draw.command_batch` or `hvector batch`)

```json
[
  { "cmd": "doc.new", "params": { "title": "Hero Emblem", "width": 512, "height": 512, "background": "#0f172a" } },
  { "cmd": "draw.polygon", "params": { "name": "Hex", "cx": 256, "cy": 256, "radius": 180, "sides": 6, "fill": "#14b8a6", "stroke": "#ffffff", "stroke_width": 6 } },
  { "cmd": "effect.outer_glow", "params": { "enabled": true, "color": "#38bdf8", "radius": 18, "opacity": 0.75 } },
  { "cmd": "draw.text", "params": { "name": "Title", "x": 140, "y": 270, "content": "VECTOR", "font_size": 48, "bold": true, "fill": "#f8fafc" } }
]
```

## Discovering Commands from the Terminal

Inspect the complete live registry from any shell in tabular or pretty-printed JSON format:

```sh
# Tab-separated table (id, category, label [shortcut], params_doc)
hvector commands

# Machine-readable JSON catalog
hvector commands --json
```

## Chapter Guide

- [Drawing, Shapes & Path Commands](02_drawing_and_paths.md) — `draw.*`, `text.*`, `dimension.*`, and `path.*` (`19` commands).
- [Styling, Effects & Generators](03_styling_and_effects.md) — `style.*`, `effect.*`, and `object.*` (`16` commands).
- [Document, Artboards, Layers & View](04_document_layers_and_view.md) — `doc.*`, `artboard.*`, `layer.*`, `select.*`, `edit.*`, `transform.*`, `arrange.*`, `view.*` (`38` commands) plus CLI subcommands and flags.
