# Styling, Effects & Generators

This page documents all **16 commands** for fill, gradient, stroke, opacity, and blend mode styling (`style.*`), live raster/geometry effects (`effect.*`), and grouping, clipping masks, and procedural generators (`object.*`).

All `style.*` and `effect.*` commands operate on every currently selected item. Colors accept `#rgb`, `#rrggbb`, `#rrggbbaa`, or named CSS hex equivalents; pass `"none"` to clear a fill or stroke.

## Paint, Stroke & Compositing (`style.*`)

| Command ID | Parameters | Description |
|---|---|---|
| `style.set_fill` | `{color}` | Set a solid fill color (`#hex`) or `"none"` on selected items |
| `style.set_gradient` | `{kind?, from, to, angle?}` | Apply a `linear` (default) or `radial` two-stop gradient fill (`from`, `to` hex colors; `angle` in degrees, default `45`) |
| `style.set_stroke` | `{color, width?}` | Set stroke color (`"none"` removes stroke) and width in px (default `2.0`; `width <= 0` removes stroke) |
| `style.set_stroke_style` | `{cap?, join?, dashed?}` | Configure stroke cap (`butt\|round\|square`), join (`miter\|round\|bevel`), and dashed toggle (`true` applies `[8, 5]` dash pattern) |
| `style.set_opacity` | `{opacity}` | Set item opacity clamped to `0.0..1.0` |
| `style.set_blend` | `{mode}` | Set Porter-Duff compositing blend mode (`normal\|multiply\|screen\|overlay\|darken\|lighten`). Not in an exported SVG or PDF yet |

### Example: Gradient Fill, Dashed Stroke & Blend Mode

```sh
hvector run \
  --cmd draw.ellipse --params '{"cx":200,"cy":200,"rx":110,"ry":110}' \
  --cmd style.set_gradient --params '{"kind":"linear","from":"#ff5e62","to":"#3b82f6","angle":135}' \
  --cmd style.set_stroke --params '{"color":"#f8fafc","width":4}' \
  --cmd style.set_stroke_style --params '{"cap":"round","join":"round","dashed":true}' \
  --cmd style.set_opacity --params '{"opacity":0.92}' \
  --cmd style.set_blend --params '{"mode":"screen"}' \
  --out styled.bvec --export styled.png
```

## Live Effects & Warp (`effect.*`)

Glow and shadow stay adjustable, and are drawn on the screen and in PNG, JPEG, BMP and QOI. They are not in an exported SVG or PDF yet. `effect.warp` changes the shape itself.

<!-- mdbooklet:avoid-break-start -->
| Command ID | Parameters | Description |
|---|---|---|
| `effect.outer_glow` | `{enabled, color?, radius?, opacity?}` | Configure live Outer Glow (`radius` `0..48`, `opacity` `0..1`, hex `color`) |
| `effect.drop_shadow` | `{enabled, dx?, dy?, radius?, opacity?}` | Configure live Drop Shadow (`dx`/`dy` `-64..64`, `radius` `0..48`, `opacity` `0..1`) |
| `effect.warp` | `{style, bend?}` | Apply Envelope Distort / Warp to selected shape geometry (`style`: `arc\|flag\|bulge\|rise`, default `arc`; `bend` default `0.35`) |
<!-- mdbooklet:avoid-break-end -->

### Example: Neon Outer Glow and Arc Warp

```json
[
  { "cmd": "draw.rect", "params": { "name": "Banner", "x": 100, "y": 180, "w": 320, "h": 72, "rx": 14, "fill": "#ec4899" } },
  { "cmd": "effect.warp", "params": { "style": "arc", "bend": 0.25 } },
  { "cmd": "effect.outer_glow", "params": { "enabled": true, "color": "#f472b6", "radius": 20, "opacity": 0.85 } },
  { "cmd": "effect.drop_shadow", "params": { "enabled": true, "dx": 0, "dy": 8, "radius": 12, "opacity": 0.45 } }
]
```

## Groups, Clipping Masks & Generators (`object.*`)

`object.blend`, `object.repeat_radial` and `object.repeat_grid` make ordinary new shapes. They do not follow when you change the first shape later. A clipping mask is not in an exported SVG or PDF yet: there the whole shape is shown.

| Command ID | Shortcut | Parameters | Description |
|---|---|---|---|
| `object.group` | `Ctrl+G` | `{}` | Group two or more selected items into one `Group` item (returns `{"id": <gid>}`) |
| `object.ungroup` | `Ctrl+Shift+G` | `{}` | Ungroup the selected `Group` item and select its child items |
| `object.make_clip_mask` | `Ctrl+7` | `{}` | Clip selected shapes to the topmost selected shape (requires `>= 2` selected items) |
| `object.release_clip_mask` | `Ctrl+Alt+7` | `{}` | Release clipping masks on selected clipped items or mask shapes |
| `object.blend` | `Ctrl+Alt+B` | `{steps?}` | Interpolate `steps` (default `12`) smooth blended shapes between 2 selected shapes (returns `{"created": <n>}`) |
| `object.repeat_radial` | — | `{count?, radius?}` | Repeat the selected shape radially around a ring (`count` default `8`, `radius` default `90.0` px) |
| `object.repeat_grid` | — | `{rows?, cols?, spacing_x?, spacing_y?}` | Tile the selected shape in a `rows x cols` grid (defaults `2x3`, `spacing_x=20`, `spacing_y=20`; requires `rows * cols >= 2`) |

### Example: Radial Mandala and Live Blend Ribbon

```json
[
  { "cmd": "doc.new", "params": { "title": "Mandala", "width": 600, "height": 600, "background": "#0f172a" } },
  { "cmd": "draw.polygon", "params": { "name": "Petal", "cx": 300, "cy": 300, "radius": 36, "sides": 3, "fill": "#38bdf8", "stroke": "#e0f2fe", "stroke_width": 2 } },
  { "cmd": "object.repeat_radial", "params": { "count": 12, "radius": 130 } },
  { "cmd": "object.group", "params": {} }
]
```
