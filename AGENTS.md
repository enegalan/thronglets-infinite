# Agent guidelines

Rules for AI coding agents working on **Thronglets: Infinite**. Architecture lives in [ARCHITECTURE.md](ARCHITECTURE.md); setup and checks in [DEVELOPMENT.md](DEVELOPMENT.md).

Task workflows live in [`.agents/skills/`](.agents/skills/) ([`.claude/skills/`](.claude/skills/) points at the same files). Read the matching `SKILL.md` before changing that area: `verify-game`, `hud-scenes`, `world-art`, `story-dialogue`, `intro-tutorial`, `colony-voice`, `dev-labs`, `sim-code`.

## Visuals live in scenes, not code

Build anything graphic (UI, HUD panels, popups, effects, sprites, layout) as a `.tscn` scene under `scenes/`, so it can be tuned visually in the Godot editor.

- Set positions, sizes, anchors, margins, colors, fonts, textures and theme overrides as node properties in the scene.
- If a scene for that element already exists, extend it instead of creating another one.
- Scripts instantiate the scene, connect signals and drive runtime behaviour. They do not build node trees with `Node.new()` / `add_child()` for static visuals, and they do not hold visual constants (pixel offsets, colors, font sizes) that could live in the scene.
- When a value must change at runtime, expose it with `@export` or a theme property so the default is still editable in the editor.
- When changing existing code that builds visuals by hand, move it into a scene as part of the change, or flag it if that is out of scope.

## Static values live in Constants

Shared static game values go in `scripts/data/constants.gd` (`class_name Constants`). Sim, presentation, labs and probes read `Constants.NAME`. Do not keep a second copy of the same value in another file.

Put in Constants:

- numbers, vectors, bools and colors
- static arrays and tables of game data (`FACTORY_ORE_PAY`, `FIRST_PLACED_TALK`, `BEATS`, `STEPS`, `PASSIVE_ROWS`)
- a new const needs a `##` comment that describes the value

Leave in the owning file:

- identity ids and enumerations: `Catalog` ids (`ST_`, `CARRY_`, `FEAT_`, `ITEM_`, `BLD_`, `TOOL_*` ids, `ICON_`, terrain `TILE_*` except size `TILE`), `AssetFrames` atlas indices, `ThrongletSimServer.ACT_*`, `ThrongClips` `BASE` / `FALLBACK_FRAME`. Names collide across catalogs; do not merge them into Constants
- strings and paths (`user://`, `res://`), including save paths such as `SaveSystem.SANDBOX_PATH`
- `preload` / `load` of scripts, scenes and shaders
- tune modules in `scripts/data/tune/` own lab JSON paths and live tune clamps; benches read those clamps
- graphic layout that belongs in a `.tscn` scene (see Visuals live in scenes)

```gdscript
# stays in save_system.gd
const SANDBOX_PATH := "user://thronglets_sandbox.save"

# belongs in Constants
const FIRST_PLACED_TALK := {
	Catalog.BLD_MINE: "story_mine_placed",
}
```

## Generic helpers live in Catalog

Shared lookup and table helpers go in `scripts/data/catalog.gd` (`class_name Catalog`). Callers read `Catalog.NAME(...)`. Do not put functions on `Constants`.

- Generic table helpers: `Catalog.index_of(rows, id)`, `Catalog.kind_val(table, kind, key, fallback)`
- Do not add a per-table `index_of`
- Domain rules stay in the owning sim, presentation, or lab file
- `Catalog` still owns identity ids (see Static values live in Constants)

```gdscript
# belongs in Catalog
static func index_of(rows: Array, id: String) -> int:
	...
```

## No legacy support

The game is in active development and has no players, so no old files exist anywhere that need to keep working. Every format (saves, `res://dev/*.json` lab tunes, configs, data tables) starts fresh with each change.

- Do not write migrations, backward-compatibility shims, fallbacks or defaults for data written by an older version of the code.
- Do not bump a format version, add version gates or add checks just to detect or reject old data.
- When a format changes, change the writer and the reader together and drop the old shape.
- Removing existing legacy paths is welcome.
- If a review finding asks to handle "old", "legacy" or "pre-existing" saves or files, do not apply it: reply that the project is pre-release and old data is not supported.
