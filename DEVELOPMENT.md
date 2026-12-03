# Development

Local setup, run modes, art pipeline, and checks for **Thronglets: Infinite**.

Architecture and folder layout live in [ARCHITECTURE.md](ARCHITECTURE.md). Design goals live in [docs/spec.md](docs/spec.md).

## Requirements

- **Godot 4.7** (project features: `4.7`, Forward Plus). Open `project.godot` in the editor, or set `GODOT_BIN` to the binary.
- **Python 3** with **Pillow** for art/asset scripts under `tools/`.
- Optional: **gdtoolkit** (`gdformat` + `gdlint`) for GDScript style — `pip3 install "gdtoolkit==4.*"`.
- Optional: VS Code with the Godot extension (see `.vscode/launch.json`).

Default binary resolution on macOS:

```bash
export GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
# or: export GODOT_BIN="$(command -v godot)"
```

## Run the game

```bash
# Editor
# File → Open → project.godot → F5 (main scene: scenes/main/Main.tscn)

# CLI
"$GODOT_BIN" --path .
```

Autoload: `ThrongletSimServer` (`scripts/core/ThrongletSimServer.gd`). Presentation entry: `scripts/presentation/Main.gd`.

### In-game hotkeys

| Key | Action                                                         |
| --- | -------------------------------------------------------------- |
| F5  | Save progress                                                  |
| F8  | Debug-spawn 10000 thronglets at the camera (debug builds only) |
| F9  | Toggle save slots                                              |
| Esc | Pause menu / close slots                                       |

### Dev bench

Title → settings (cog) → **DEV** (debug builds only; hidden in release exports, as is the Hitboxes toggle). Opens the layout playground (`scripts/dev/dev_bench.gd`): prop footprints, anim/effect labs, path lab (`dev/path_lab.json`). Esc / quit in the bench returns to the title.

Sandbox mode (title → sandbox island) unlocks terrain props and island resize from the pause menu (`ISLA +` / `ISLA -`).

## CLI test modes

Pass user args after `--`. CLI test modes are parsed by `DevMode` and only work in debug builds (editor binary or debug export). Most modes use a fixed seed and write under `shots/` (gitignored).

```bash
# Smoke assertion suite (exit 0 = SMOKE OK)
"$GODOT_BIN" --path . -- --smoke

# Screenshot / visual harnesses → shots/*.png
"$GODOT_BIN" --path . -- --shot
"$GODOT_BIN" --path . -- --shot-fx
"$GODOT_BIN" --path . -- --shot-carry
"$GODOT_BIN" --path . -- --shot-round
"$GODOT_BIN" --path . -- --shot-apple
"$GODOT_BIN" --path . -- --shot-needs
"$GODOT_BIN" --path . -- --shot-anims
"$GODOT_BIN" --path . -- --shot-dirt
"$GODOT_BIN" --path . -- --shot-ball
"$GODOT_BIN" --path . -- --shot-wash
"$GODOT_BIN" --path . -- --shot-bld-goo
"$GODOT_BIN" --path . -- --shot-bld-info
"$GODOT_BIN" --path . -- --shot-market
"$GODOT_BIN" --path . -- --shot-outline
"$GODOT_BIN" --path . -- --shot-blood

# FPS bench (wrapper writes shots/perf_report.json)
tools/perf_bench.sh                  # 50 thronglets, 4s
tools/perf_bench.sh 50 4 --headless
tools/perf_bench.sh 500 3 --busy --busy-scale=3

# Or call Godot directly
"$GODOT_BIN" --path . -- --perf --perf-count=50 --perf-seconds=4
"$GODOT_BIN" --path . -- --perf --perf-busy --perf-busy-scale=2

# Save-slot step timing
"$GODOT_BIN" --path . -- --save-perf --save-slot=0 --perf-seconds=3

# Zoom/pick stress
"$GODOT_BIN" --path . -- --pick-zoom-repro --pick-count=5000
```

Situation probe (script main loop, not the main scene):

```bash
"$GODOT_BIN" --headless --path . -s res://scripts/dev/probe_throng_situations.gd
```

## Headless probes

`tools/probes/*.gd` are `SceneTree` scripts. Many load the local `user://` save (`thronglets_slot_0.save`); paths may be machine-specific inside older probes.

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_eat_sticky.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_building_goo.gd
```

Print `PROBE PASS` / `PROBE FAIL` (or similar) and exit non-zero on failure.

## Art and asset pipeline

Source art for tools: `tools/art_source/` (ignored by Godot via `.gdignore`). Runtime textures/audio: `resources/`. Plain JSON/TXT read via `FileAccess`: `data/`.

| Command                                    | Role                                                                                  |
| ------------------------------------------ | ---------–--------------------------------------------------------------------------- |
| `python3 tools/make_art.py`                | Build atlas, terrain, frames, font, world cells, HUD                                  |
| `python3 tools/export_throng_anims.py`     | Per-clip strips → `resources/sprites/throng_anims/` (+ `references/thronglet-anims/`) |
| `python3 tools/pack_extra_throng_clips.py` | Pack extra Unity clips into the world atlas                                           |
| `python3 tools/home_throng_atlas.py`       | Align body cells to a shared foot baseline                                            |
| `python3 tools/fill_throng_dirt.py`        | Fill missing dirt masks from clean cells                                              |
| `python3 tools/wire_assets.py`             | Copy/wire reference media into `resources/`                                           |
| `python3 tools/draft_dialogue_trees.py`    | Dialogue tree drafting helpers                                                        |

After art changes that touch throng cells, verify with the matching `--shot-*` flag (e.g. dirt → `--shot-dirt`, wash → `--shot-wash`).

Reference capture notes: `references/video-gaps.md`, `references/thronglet-animations.md`.

## Where to change what

| Kind of change                                | Prefer                                   |
| --------------------------------------------- | ---------------------------------------- |
| Simulation rules, AI, buildings, tools, saves | `scripts/core/` / `scripts/core/sim/`    |
| Rendering, camera, HUD, kit, menus            | `scripts/presentation/`                  |
| Catalogs, clips, dialogue books, tune knobs   | `scripts/data/` (+ `scripts/data/tune/`) |
| Runtime JSON/TXT                              | `data/`                                  |
| Importable assets                             | `resources/`                             |
| Dev UI / benches / shot capture               | `scripts/dev/`                           |
| Build scripts / probes                        | `tools/`                                 |

Keep new logic out of the large orchestrators when a domain module already exists. See [ARCHITECTURE.md](ARCHITECTURE.md).

## GDScript format and lint

Uses [gdtoolkit](https://github.com/Scony/godot-gdscript-toolkit) (`gdformat` / `gdlint`). Config: `gdlintrc`, `gdformatrc`.

```bash
pip3 install "gdtoolkit==4.*"

tools/gdscript_style.sh          # format + lint
tools/gdscript_style.sh format   # rewrite .gd in place
tools/gdscript_style.sh check    # CI-style format check (no write)
tools/gdscript_style.sh lint     # gdlint only
```

CI: `.github/workflows/gdscript-style.yml` runs `check` + `lint` on PRs/pushes that touch `.gd` files.

## Release and versioning

- App version: `config/version` in `project.godot` (currently synced by CI on tag/push to `main`).
- Push to `main` (excluding changelog-only commits) or push a `v*` tag → `.github/workflows/release.yml` bumps/tags, creates a GitHub Release, then triggers changelog update.
- Changelog: keep unreleased notes under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md); the `update changelog` workflow moves them on release.

Commit messages follow Conventional Commits (`feat:`, `fix:`, `chore:`, …).

## Ignore / local-only paths

Do not commit: `.godot/`, `shots/`, `dev/`, `references/video-src/`, `.vscode/settings.json` (see `.gitignore`).
