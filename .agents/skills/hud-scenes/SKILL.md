---
name: hud-scenes
description: Build or change Thronglets HUD, menus, popups, lab chrome, and other graphic UI as Godot .tscn scenes under scenes/. Use when adding or editing HUD panels, cards, consoles, overlays, title/settings screens, tutorial chrome, or any visual layout that currently lives in GDScript.
---

# HUD and graphic UI live in scenes

Follow [AGENTS.md](../../../AGENTS.md): anything graphic is a `.tscn` under `scenes/` so it can be tuned in the Godot editor.

## Before writing code

1. Search `scenes/` for an existing scene for that widget (`NeedCard`, `UnlockCard`, `FocusOverlay`, `LabPanelTitle`, …). Extend it.
2. Put positions, sizes, anchors, margins, colors, fonts, textures and theme overrides on the scene nodes.
3. Keep animation timings that must stay editable as `@export` on the scene script (see `UnlockCard`).
4. Do not add pixel offsets, colors or font sizes as script constants when they can live on the node.

## How scripts use a scene

Pick the pattern the surrounding code already uses:

- **Instanced in the parent scene.** HUD widgets hang under `UI/Root` in `scenes/main/Main.tscn`. `Main.gd` binds with `get_node(...)`.
- **Script instantiates the PackedScene.** `preload("res://scenes/hud/AcceptPanel.tscn").instantiate()`, add as child, then `get_node` / `@onready` and connect signals. Example: `scripts/presentation/hud/accept_panel.gd`.
- **Scene root is the widget script.** `UnlockCard` extends `Control`, `@onready` the children, `bind(host)` from Main.

Scripts drive visibility, text, signals and runtime motion. They do not call `Node.new()` / `add_child()` to build a static visual tree.

Repeated instances (market rows, story-panel props) instantiate a child scene; they do not construct those rows in code.

## Lab chrome

Dev bench panel title, resize and scroll chrome are `scenes/dev/LabPanel*.tscn`. `lab_float.gd` attaches those scenes. New lab chrome belongs there, not as hand-built ColorRects.

## Migrating hand-built UI

When touching code that still builds a panel in GDScript, move that tree into a scene in the same change. If the rest of the screen is out of scope, say so.

## Verify

- Bind changes: `probe_hud_scenes.gd`.
- Look: the matching `--shot-*` from [verify-game](../verify-game/SKILL.md) (`--shot-needs`, `--shot-unlock-card`, `--shot-discovery`, `--shot-market`, `--shot-cinematic`, `--shot-tutorial`, `--shot-story-panel`, …).
- Run [verify-game](../verify-game/SKILL.md) before finishing.
