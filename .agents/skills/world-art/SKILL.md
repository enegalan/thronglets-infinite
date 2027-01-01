---
name: world-art
description: Add or change Thronglets world sprites, thronglet clips, dirt masks, props, tools, structures, UI images, audio, and world_frames.tres frame ids. Use when working with 128x128 world PNGs, *_dirt.png masks, ThrongClips, AssetFrames, resources/sprites, tiles, or art copied from references/.
---

# World art and assets

`resources/` is the source of truth. `references/` is a quarry: copy files by hand; runtime never reads it. Layout and naming: [resources/README.md](../../../resources/README.md).

## World sprites

Everything drawn in the world is a 128×128 PNG under `resources/sprites/world/`, drawn bottom-centered. Thronglet frames that can look dirty have a dirt mask beside them named `<name>_dirt.png`. Props, tools, effects and shadows have no dirt mask.

- Thronglet clips: `thronglet/<clip>/00.png`, `01.png`, … plus `00_dirt.png`, … when that frame can look dirty.
- Props: `props/<prop>/small.png` and `big.png` (and extra frames when needed). Buildings are not stored here.
- Tools: `tools/<tool>/small.png` and `use/` (and `run/` when it exists), plus `icon.png`, `icon_small.png` and `bar/` for the toolbar.
- Thronglet body frames keep feet on y = 126 and share one horizontal offset across the clip. The dirt mask sits exactly over the body.

One image per PNG. No atlases. Files and folders are `snake_case`.

## Register a new world animation

1. Add the numbered frames under `resources/sprites/world/`. Thronglet clips that can look dirty also need their `_dirt.png` masks.
2. Read `resources/sprites/world/world_frames.tres`. Take the highest `first + count` already in use; the new clip's `first` starts after that.
3. Add a `WorldClip` sub-resource: `first`, `path` relative to `sprites/world/`, `count`. Append it to the table's `clips` array.
4. Register the id range: a `"Name": Vector2i(start, count)` row in `ThrongClips.CLIPS` (`scripts/data/throng_clips.gd`), or `NAME` / `NAME_N` plus a `SLOTS` row in `scripts/data/asset_frames.gd`.
5. Wire presentation (`ThrongAnimFrames`, prop/tool draw) only after the ids exist.

Do not invent a second id table. Code talks in frame ids; the `.tres` maps ids to files.

## Other assets

- UI art: `resources/ui/<screen>/`. Icons: `ui/icons/`, `ui/icons/small/`, `ui/hud/glyphs/`, listed in `Catalog`. Tool icons live under `sprites/world/tools/<tool>/`. Building icons live under `structures/icons/` and `structures/icons/small/`.
- Terrain: PNG in `tiles/terrain/` and a source on `terrain.tres`.
- Sound: drop in the matching `audio/` folder; clips are found by file name.
- Structures: `resources/structures/` only, including toolbar icons. Do not keep a second copy under `sprites/world/props/` or `ui/icons/`.

## Verify

- Dirt: `--shot-dirt` (`shots/dirt_in_world.png`, `dirt_walk_vs_held.png`). Bench **LAB DIRT** can nudge masks.
- Wash: `--shot-wash`.
- Clips: `--shot-anims`.
- Follow [verify-game](../verify-game/SKILL.md).
