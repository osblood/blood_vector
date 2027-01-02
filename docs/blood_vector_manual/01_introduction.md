# Introduction

**Blood Vector is a drawing app for posters, logos and icons: you draw with lines and shapes, and the result is sharp at any size.** It works in a window, and also without one, for a script or an agent. It runs on your own machine.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hvector` is one of them.

## Why we made it

A photo is made of dots. Make it large, and you see them. So a logo that looks good on a phone is ugly on a wall. A drawing of shapes does not have that problem: the computer draws the shapes again for each size. This is called a *vector* drawing.

The second problem is work that comes back. The same icon is needed in five sizes, or the same poster with another date. A script or an agent must be able to do that, with the same result as by hand.

Blood Vector follows [VectorCraft](https://github.com/storytold/vectorcraft), which is open source. We thank its makers. The code is written anew, in Blood, the language of our apps.

## What it does

| You can | With |
|---|---|
| draw rectangles, circles, stars, lines and curves | 14 [tools](04_document_and_tools.md) |
| add shapes together, or cut one out of the other | the menu [Path](04_document_and_tools.md) |
| give a shape a colour, a colour that flows into another, or a dashed line | the tab [Color](04_document_and_tools.md) |
| add a glow or a shadow, bend a shape, repeat it in a circle or a grid | the tab [FX](04_document_and_tools.md) |
| add text, and sizes with their numbers | [Type and Dimension](04_document_and_tools.md) |
| keep more than one drawing in a file, and put it in layers | [boards and layers](04_document_and_tools.md) |
| save as SVG, PDF, PNG, JPEG, BMP or QOI | [Export](06_formats_and_rendering.md) |

<!-- mdbooklet:image width="100%" align="center" caption="Figure 1: Blood Vector Studio in Light appearance showing Neon Drive artwork, Character & Type inspector, floating contextual toolbar, and always-visible Layers dock." -->
![Blood Vector Studio in Light Appearance](img/canvas_light.png)

The tools are at the left. At the right are the settings of the chosen shape, and below them the layers. The button with the moon makes the window dark.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 2: Blood Vector Studio in Dark appearance with full contrast across the tool rail, canvas overlays, and split right inspector." -->
![Blood Vector Studio in Dark Appearance](img/canvas_dark.png)

## How it fits together

<!-- mdbooklet:image width="100%" align="center" caption="The window and the program without a window have the same code, and work on the same files" -->
![Who uses it, the two programs, the code that they share, and your files](svg/parts.svg)

1. There are two programs. `hvector_ui` is the window. `hvector` has no window: you give it commands, or it runs as a service for other apps.
2. Both contain the same code. The window does not need the service to run.
3. Both use the same list of 73 commands, such as `draw.star` and `path.union`. Each change can be undone.
4. The drawing is kept as shapes. Only for the screen, or for a file such as PNG, does the app make dots of them, in the size that you ask.
5. Your work is a `.bvec` file. That is text, with all shapes in it.

More in [Architecture](02_architecture.md).

## What makes it different

- **It also works without a window.** `hvector` needs no screen and no graphics card, so it runs on a server.
- **An agent uses the same commands as you.** It does not have to click in a window. `hvector commands` lists all of them.
- **A list of commands is done as a whole, or not at all.** When one step fails, the drawing is as it was before. See [Commands and scripts](05_cli_and_automation.md).
- **Your drawing is text that you can read.** You can put a `.bvec` file in Git and see what changed.

Older drawing apps do other things better: real fonts, and an exported file that has all effects in it. See below.

## How far it is

- **It works:** shapes, curves, cutting and adding, colours, layers, boards, undo up to 100 steps, and the files in [Formats](06_formats_and_rendering.md). Automatic tests cover the library, the service and the window: see [Testing](08_development_and_testing.md).
- **Open work of the service stays open over a stop:** it is written some seconds after each change. Only what you could undo is gone then.
- **SVG and PDF do not have everything yet.** A glow, a shadow, a way of mixing and a cut-out by another shape (*clipping mask*) are missing in them. In a PDF, a colour that flows becomes one colour, and only the first board is there. A PNG does have the effects.
- **No fonts.** On the screen and in a PNG, letters are drawn with simple lines of our own. In an SVG they are text, so another app shows them with its own font. In a PDF they are in Helvetica.
- **Repeat, blend and bend make new shapes.** When you change the first shape later, the others do not follow.
- **An SVG from another app** can look a little different here.
- It is new, and we know of nobody who has made a real poster with it.

## Where to go

| You want to | Read |
|---|---|
| make your first drawing, or find a key | [Your first poster and icon in 5 minutes](03_first_project_guide.md) |
| know every tool, panel and effect | [The drawing and the window](04_document_and_tools.md) |
| write a script, or let an agent draw | [Commands and scripts](05_cli_and_automation.md), [All commands](08_commands/01_overview.md) |
| know which files it reads and writes | [Files and pictures](06_formats_and_rendering.md) |
| use it from another app | [The service](07_rpc_backend.md) |
| know how it is built, or work on it | [Architecture](02_architecture.md), [Building and testing](08_development_and_testing.md) |
