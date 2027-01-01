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
| `tiles/` | Terrain tiles (`terrain/`, registered in `terrain.tres`), path tiles (`path/`) and the starfield |
| `structures/` | Building sprites and toolbar icons; animated ones are folders of frames (`flower/`, `round/`) |
| `sprites/world/` | Everything drawn in the world: `thronglet/`, `props/`, `tools/`, `fx/`, `shadows/` (see below) |
| `ui/<screen>/` | Interface art, one folder per screen or widget: `brand`, `common`, `console`, `faces`, `hud`, `icons`, `market`, `menu`, `settings`, `toolbar`, `tooltip`, `tutorial`, `video` |

## Naming

- Files and folders are `snake_case`. Keep a source name only where the code reads it as data, such as audio clip names or video ids.
- An animation is a folder of frames named `00.png`, `01.png`, … (for example `ui/hud/speech_bubble/` or `sprites/world/tools/axe/bar/`).
- One image per PNG: no sprite sheets or atlases. Where code or Godot needs a set (a TileSet, an icon map), it lists the separate files.

## Adding an asset

- **Sound:** drop the file in its `audio/` folder. Clips are found by file name in any of those folders, so `play("sfx_axe_chop")` works wherever the file sits.
- **Interface image:** put it in the folder of the screen that uses it and point the scene at it in the editor. Icons go in `ui/icons/` (toolbar), `ui/icons/small/` (16 px) or `ui/hud/glyphs/` (speech bubbles), each listed by icon id in `Catalog`. Tool icons live with the tool under `sprites/world/tools/<tool>/`. Building icons live under `structures/icons/` and `structures/icons/small/`.
- **Terrain tile:** add the PNG to `tiles/terrain/` and add it to `terrain.tres` as a new source whose id is the tile id.
- **Animation:** add a folder with numbered frames next to the others of its kind.
- **Model:** add a folder under `models/` with the model and its textures.

## World sprites

World sprites drawn on the island (`thronglet/`, prop `small.png` / `big.png`, tool `small.png` / `use/` / `run/`, `fx/`, `shadows/`) are 128×128 PNGs drawn bottom-centered. Toolbar pictures under `tools/<tool>/` (`icon.png`, `icon_small.png`, `bar/`) keep their own small sizes; `hammer/icon_small.png` is 16×16. Thronglet frames that can look dirty keep a dirt mask next to them as `<name>_dirt.png` (for example `thronglet/sing_b/00.png` and `00_dirt.png`). Props, tools, effects and shadows have no dirt mask.

- `thronglet/<clip>/`: one folder per thronglet animation.
- `props/<prop>/`: `small.png` (carried or held), `big.png` (placed in the world) and any extra frames, such as `apple/bitten/` or `egg/hatch/`. Buildings are not stored here.
- `tools/<tool>/`: world art (`small.png`, `use/`, `run/` when it exists) plus the toolbar pictures (`icon.png`, `icon_small.png`, `bar/`).
- `fx/`: effects. `shadows/`: ground shadows.

The code refers to these images by frame id, a number kept from the original world sheet: `AssetFrames`, `ThrongClips.CLIPS`, and props at `24 + icon id` (small) or `96 + row` (big). `world_frames.tres` lists each image or folder with the id it starts at (`first`), its `path` and its frame `count`; open it in the Godot inspector to see or edit it.

To add a world animation: add its folder of numbered frames, add a clip to `world_frames.tres` whose `first` is past the highest id in use, then register that id in `AssetFrames` or `ThrongClips`. Buildings live only in `structures/`, including their toolbar icons.
