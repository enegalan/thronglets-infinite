# resources/

Every asset the game loads at runtime. Copy new art and sound here from `references/` by hand; nothing at runtime reads `references/`.

## Layout

| Folder | What goes there |
| --- | --- |
| `audio/music/` | Music beds and stingers |
| `audio/ambience/` | Ambient beds, spot loops and scattered ambient one-shots |
| `audio/voice/` | Thronglet voices (`vo_*`) |
| `audio/ui/` | Interface sounds (`ui_*`) |
| `audio/sfx/` | Every other sound effect |
| `fonts/` | Fonts and their licences |
| `shaders/` | Every `.gdshader` |
| `models/<model>/` | One folder per 3D model, with the textures its importer extracts |
| `video/` | Story clips and the boot logo |
| `tiles/` | Terrain tileset and tile overlays |
| `structures/` | Building sprites (`buildings/`) and the 16 px icon atlas |
| `sprites/world/` | Thronglet, prop and effect frames drawn in the world (see below) |
| `ui/<screen>/` | Interface art, one folder per screen or widget: `common`, `console`, `faces`, `hud`, `icons`, `market`, `menu`, `settings`, `toolbar`, `tooltip`, `tutorial`, `video` |

## Naming

- Files and folders are `snake_case`. Keep a source name only where the code reads it as data, such as audio clip names or video ids.
- An animation is a folder of frames named `00.png`, `01.png`, … (for example `ui/hud/speech_bubble/` or `ui/icons/tool_anim/axe/`).
- A single sheet holding many images is only for what Godot slices itself, such as the terrain tileset.

## Adding an asset

- **Sound:** drop the file in its `audio/` folder. Clips are found by file name in any of those folders, so `play("sfx_axe_chop")` works wherever the file sits.
- **Interface image:** put it in the folder of the screen that uses it and point the scene at it in the editor.
- **Animation:** add a folder with numbered frames next to the others of its kind.
- **Model:** add a folder under `models/` with the model and its textures.

## Not yet in this layout

`sprites/world/world_cells/` and `world_cells_dirt/` still hold frames numbered by their place in the original world sheet (`0024.png` … `0860.png`; 0–23 were terrain tiles, now in `tiles/`). The code reads them by number through `AssetFrames`, `ThrongClips` and `24 + icon id`. Moving them to named folders is the next step.
