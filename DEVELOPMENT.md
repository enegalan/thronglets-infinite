# Development

Local setup, run modes, art pipeline, and checks for **Thronglets: Infinite**.

Architecture and folder layout live in [ARCHITECTURE.md](ARCHITECTURE.md). Design goals live in [docs/spec.md](docs/spec.md). The story we tell, the current horizon, and the proposed later acts live in [docs/story.md](docs/story.md). Dialogue trees, HUD goals, and `lines.json` templates live in [docs/dialogue.md](docs/dialogue.md).

## Requirements

- **Godot 4.7** (project features: `4.7`, Forward Plus). Open `project.godot` in the editor, or set `GODOT_BIN` to the binary.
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

Title → settings (cog) → **DEV** (debug builds only; hidden in release exports, as is the Hitboxes toggle). Opens the layout playground (`scripts/dev/dev_bench.gd`): prop footprints, anim/effect labs, path lab (`dev/path_lab.json`), island lab (`dev/island_lab.json`), cinematic scene lab (`dev/cinematic_lab.json`), starter pen lab (`dev/starter_pen.json` — authored trees/rocks/gate for the intro clearing). **Ocultar UI** / **Mostrar UI** (top right, every bench view) hides the rails and bars so the stage stays visible. Drag a panel by its top strip, resize it from the edges, scale it with the wheel on that strip, and double-click the strip to dock it again. The sculpture lab (`scripts/dev/sculpture_lab.gd`; `--sculpture-lab` boots straight into it) runs a real build on the starter island (bone or wood, a progress slider that holds the sim) and moves the progress bar and its line; Guardar writes them into `scenes/hud/SculptureBar.tscn`. `--sculpture-lab-shot` saves `shots/sculpture_lab_live.png` and `sculpture_lab_half.png`, checks that Guardar round-trips (into `user://`, not the real scene) and quits. Esc / quit in the bench returns to the title. Starter island (`land_tier` 0) has no lake/pond water and does not spawn ore rocks or mine nodes until the island expands.

Sandbox mode (title → sandbox island) unlocks terrain props and island resize from the pause menu (`ISLA +` / `ISLA -`).

## CLI test modes

Pass user args after `--`. CLI test modes are parsed by `DevMode` and only work in debug builds (editor binary or debug export). Most modes use a fixed seed and write under `shots/` (gitignored).

Shot modes keep the game window out of sight: once the game has loaded, the window moves off every screen and gives focus back to the app you were using, while frames still render for the captures. While the engine starts, macOS still brings Godot to the front for a few seconds, and a thin edge of the window may show at a screen border. Add `--shot-window` to any shot mode to watch the run in a normal window, as before. A visible window covered by others stops rendering on macOS, so a `--shot-window` run waits until it is uncovered.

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
"$GODOT_BIN" --path . -- --shot-discovery
"$GODOT_BIN" --path . -- --shot-story
"$GODOT_BIN" --path . -- --shot-story-panel
"$GODOT_BIN" --path . -- --shot-market
"$GODOT_BIN" --path . -- --shot-unlock-card
"$GODOT_BIN" --path . -- --shot-outline
"$GODOT_BIN" --path . -- --shot-blood
"$GODOT_BIN" --path . -- --shot-ghost
"$GODOT_BIN" --path . -- --shot-sculpture
"$GODOT_BIN" --path . -- --shot-cinematic
"$GODOT_BIN" --path . -- --shot-tutorial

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

## Headless probes

`tools/probes/*.gd` are `SceneTree` scripts that build a fresh seeded world (no `user://` save needed) and exit non-zero on failure.

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_building_goo.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_path_forest.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_throng_situations.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_intro_tutorial.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_passive_lines.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_discoveries.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_story.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_goals.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_cinematic_lab.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_sculpture.gd
```

The passive lines thronglets speak early in the colony are rows of `SYS.PASSIVEDIALOGUE.CH1` in `lines.json` with glyph tokens such as `{skull} es mejor`. Token names are `Constants.BARK_GLYPH`, and `Constants.PASSIVE_ROWS` says which rows each stage speaks (before the axe, until a roundabout stands, until part two). After changing them, run `probe_passive_lines.gd`, and `--shot-bld-info` to see the bubbles at three zoom levels.

What the colony learns from the player are rows of `SYS.EMAUGS`, listed in `Constants.ENTRIES` with their aug code. The discovery window takes that code's colour. A talk choice teaches one with a `"learn"` key next to `moral`; world events call `sim.discoveries.learn(id)`. After changing them, run `probe_discoveries.gd`, and `--shot-discovery` to see the window. See [references/learned-discovery.md](references/learned-discovery.md).

Print `PROBE PASS` / `PROBE FAIL` (or similar) and exit non-zero on failure.

## Art and asset pipeline

`resources/` is the source of truth for every runtime asset: edit or add PNG/audio files there directly, following the layout in [resources/README.md](resources/README.md). Plain JSON/TXT read via `FileAccess`: `data/`.

`references/Assets/` (Unity export: `Sprite/*.json` rects + `Texture2D/` atlases) is only a quarry: copy what you need into `resources/` by hand. Nothing at runtime reads it.

Everything drawn in the world (thronglets, props, tools, effects, shadows) is 128×128 PNGs under `resources/sprites/world/`, drawn bottom-centered. Thronglet frames that can look dirty keep a dirt mask beside them as `<name>_dirt.png`. Code refers to them by frame id; `world_frames.tres` (`WorldFrameTable`) says which file or folder starts at each id (see [resources/README.md](resources/README.md)). To add an animation, add its folder, add a clip to `world_frames.tres` starting after the highest id in use, and register it: a `"Name": Vector2i(start, count)` row in `ThrongClips.CLIPS` (`scripts/data/throng_clips.gd`), or `NAME`/`NAME_N` constants plus a `SLOTS` row in `scripts/data/asset_frames.gd`. Thronglet body frames keep their feet on y = 126 and share one horizontal offset across the clip; the dirt mask must sit exactly over the body. Tool toolbar icons live in the same `sprites/world/tools/<tool>/` folder. Buildings live only in `resources/structures/`, including their toolbar icons.

After art changes that touch throng cells, verify with the matching `--shot-*` flag (e.g. dirt → `--shot-dirt`, which saves `dirt_in_world.png` and the `dirt_walk_vs_held.png` board; wash → `--shot-wash`). Dev bench **LAB DIRT** previews each clip dirty and can nudge/save each frame's `_dirt.png` mask.

Reference capture notes: `references/video-gaps.md`, `references/thronglet-animations.md`.

## Where to change what

| Kind of change                                | Prefer                                   |
| --------------------------------------------- | ---------------------------------------- |
| Simulation rules, AI, buildings, tools, saves | `scripts/core/` / `scripts/core/sim/`    |
| Rendering, camera, HUD, kit, menus            | `scripts/presentation/`                  |
| Catalogs, clips, dialogue books, tune knobs   | `scripts/data/` (+ `scripts/data/tune/`) |
| Intro tutorial steps                          | `Constants.STEPS` in `scripts/data/constants.gd` |
| Runtime JSON/TXT                              | `data/`                                  |
| Importable assets                             | `resources/`                             |
| Dev UI / benches / shot capture               | `scripts/dev/`                           |
| Build scripts / probes                        | `tools/`                                 |

Keep new logic out of the large orchestrators when a domain module already exists. See [ARCHITECTURE.md](ARCHITECTURE.md).

## Intro tutorial

A new game runs the intro tutorial: a list of steps in `Constants.STEPS` (`scripts/data/constants.gd`), played by `SimTutorial` (`scripts/core/sim/tutorial.gd`). The keys a step can use are listed at the top of that file. Each step ends on a sign tap, a bubble tap, a timer or a sim event (`tutorial.notify` / `notify_by`). The current step is saved with the game; a save without one has finished the tutorial. While it runs, talks and progression unlocks wait, and thronglets only split between the first mitosis scene and the colony of four. Opening the gate is the first island milestone, and the player-name prompt follows the last sign.

- Starter egg: `scripts/core/sim/egg_hatch.gd`.
- Closed clearing and rock gate: `scripts/core/sim/tutorial_pen.gd`.
- Wood frame, signs and bubbles: `scripts/presentation/hud/focus_viewport.gd` and `frame_morph.gd`.
- Hand: `scripts/presentation/hud/tutorial_hand.gd`.
- Yes/No panel: `scripts/presentation/hud/accept_panel.gd`.
- Held poses / scene motion: `tutorial_*` sequences in `ThrongCinematics` (`scripts/data/throng_cinematics.gd`). Optional beat `move: [dx, dy]` walks at `MOVE_SPEED`, or `BUFF_SPEED` when `run` is true; `dur` is max beat time (or HOLD when 0), not travel time.

Texts come from `data/dialogue/lines.json` through `LineBook`. Campaign HUD goals are `data/dialogue/goals/` (priority in each file's `order`); after changing them, run `probe_goals.gd`. To try a step without playing up to it, call `ThrongletSimServer.tutorial.start_at("<step id>")`. After changing steps, run `probe_intro_tutorial.gd`; the smoke run (`--smoke`) also walks every step. To see it, `--shot-tutorial` plays the whole tutorial in real time with the HUD, acting like a player, and saves a screenshot per step plus frame series of the animations under `shots/tutorial/`.

## Story after the tutorial

Once the tutorial ends, `SimStory` (`scripts/core/sim/story.gd`) walks the story beats one at a time. Play reads `Constants.BEATS` (`scripts/data/constants.gd`). Each beat opens a talk (a `story_*` event, or an existing one such as `what_is_care` or `unlock_market`, in `Constants.GAZE`) once the game reaches its `when`, after its `wait`. While it waits it can play reminder talks (`nags`), show a goal banner (`goal`) and, if the player can refuse it, pass on its own (`skip`). Its `then` acts once the talk is answered: the hello talk grants the axe even if the player first refuses help, peak 40 opens part two with no talk, and later beats unlock the flower and the sculpture. Game code tells the story about player acts it waits on with `sim.story.note(key)`. The current beat is saved with the game. Talks that the first mine, dwelling or theatre opens are in `Constants.FIRST_PLACED_TALK`. Each story talk plays its own typed step list (`glitch`, `frame`, `clip`, `console`, `line`, `choices`, `sign`, `panel`) from `CinematicTalkSteps.steps_for`. Talks do not share a step list. Each talk scene has `cast` (how many thronglets) and `subject` (the still one the wood frame opens on). The whole cast stays in the scene from the open; the wood frame follows the subject. Joiners wait at their homes until a clip track gives them a `dest` (world offset from the subject); they walk there with that track's clip. Each `clip` step holds one track per cast member, so every thronglet can play its own clip and move at that moment. In the lab, clip and Mover edit the selected T#; another T# can dest in the same step. Talks pace the console the same way: each line types, then waits its `hold` (or the default pause) or a player tap when the line has `tap: true` (blinking `_` and the green triangle in `scenes/hud/ConsoleTapArrow.tscn`). Choices appear only after the last line of that node has finished, even when later nodes already have clip steps after that line; the `choices` step waits for the player (it has no duration). One authored `line` step still walks every pending row; several `line` steps are one pending each so you can put `clip` beats between them. In the dialogue tab, **Hook** on a line expands that node's lines into one Pasos `line` each (and clears back to a single looping `line` when no line has Hook). Each dialogue node keeps its own line steps; selecting another node does not relabel or rewrite the previous node's lines. **Hook** on an option adds a Pasos `choice` step (`O1`, `O2`, …) after `choices`; options with the same **H** group share that step. After the player picks a hooked option, those following steps play before the next node's lines. **Tap** and `hold` are per line. Testing skips the cinematic and uses the code defaults.

Early-colony unlocks follow the reference: bathtub at 6 living, apple tree at 10 once a bathtub stands, roundabout at 15 once an apple tree stands, hammer at 20 once a roundabout stands. Those grants and the axe open only the New item card. The first story talk waits 40 s after the hammer, then opens with the wood-frame cinematic (reference 11:19–11:44, strips in `references/video-frames/hello-console/`); the care talk waits 40 s after the first tree is chopped (reference 15:04–15:44); the tier-1 monolith appears at peak 40 after the care talk, with a screen glitch; the monolith talk waits until the player touches it. The cinematic console layout is edited in `scenes/hud/FocusOverlay.tscn`: the editor shows the real console on `TalkConsoleRect` (wood frame, chrome, tap arrow). `FocusHoleRect` is the zoomed camera inside the wood frame; it fills the frame and the console draws on top. Turn on **Preview Part Two** on the FocusOverlay root for the picture-panel layout. Inner console pieces live in `scenes/hud/Console.tscn`. **LAB ESCENA** edits story beats, typed scene steps (hello and every other cinematic), and dialogue trees. The lab list is built from beat talks, `Constants.FIRST_PLACED_TALK`, `Constants.UNLOCK_TALK` and the other picture-panel talks in `Constants.GAZE` that have a tree, so a new panel talk shows up without a second id list. Picture-panel talks each have their own step list. Pasos shows a `clip` step before every living line, and the panel thronglet follows that clip. Diálogo still edits the tree and the picture-panel cues, including the props, scene and whether the living thronglet is shown. Talks with no tree steps left use the dialogue pacing in Pasos. Reproducir stages the talk the same way play does, from the unsaved lab draft: early-colony talks open the wood frame, part-two talks open the picture panel, and the market and first-mine talks box the building in the wood frame. Guardar writes the lab draft to `dev/cinematic_lab.json` and the tree JSON under `data/dialogue/trees/` (including per-line `hold`, `tap`, `hook` and the picture-panel `clip`, `props`, `mark`, `layout`, `one_by_one`, `ox` and `oy`, and per-option `hook`). Play reads code, not that draft. `→ .gd` writes the selected talk into its `CinematicTalkSteps` function. `← .gd` restores the code defaults into the draft. After changing the lab or story, run `probe_cinematic_lab.gd` and `probe_story.gd`.

## Sculptures

The statue talk (`story_statue`, tree `CH02_SEE_500STATUE`) asks for wood or bones. The answer's `"sculpture"` key (`"wood"` or `"bone"`) sets `sim.sculpture_material`, and the beat's `grant_sculpture` unlocks only that sculpture: `sculpture_wood` (`BLD_WOOD`) or `sculpture_bone` (`BLD_STATUE`), each with its own card. A placed sculpture is a site, not a finished statue: `SimSculpture` (`scripts/core/sim/sculpture.gd`) gives it a `built` count, and work-ready thronglets with free hands carry bones or wood lying nearby to it, after ore for a factory. A penned thronglet (PanicRun) picks nothing up. It shows four stages (`resources/structures/statue/` and `wood/`, `00` the sign to `03` finished) and a progress bar (`scenes/hud/SculptureBar.tscn`) drawn with the original's sprites from the Misc atlas, `UI_BridgeProgress_BlackFill_SpriteSheet_0` (frame, nine-sliced) and `_1` (line), cut to `resources/ui/hud/sculpture_bar_frame.png` and `sculpture_bar_line.png` and tinted green; tune where they sit in the sculpture lab. When it is finished the `built` key goes away, the colony learns `sculpt_ivory` or `wood_elegant`, and the beat that asks whether the player enjoys it (`statue_done`) can open. That talk's picture panel shows the finished wood Y (`resources/structures/wood/03.png`) or the finished bone Y (`resources/structures/statue/03.png`), matching `sim.sculpture_material` (or the finished sculpture when the talk was never answered). After changing it, run `probe_sculpture.gd`, and `--shot-sculpture` to see every stage of both sculptures (`shots/sculpture.png`, `sculpture_far.png`) and a bone sculpture that thronglets build (`sculpture_build_carry.png`, `sculpture_build_stage1..3.png`). `--shot-unlock-card` also saves both sculpture cards.

The trees were rebuilt from the console of the reference playthrough; glyph tokens in their lines (`{heart}`, `{bug}`, `{gem}`, …) are drawn as icons in the console (`Constants.BARK_GLYPH` and `Constants.TALK_GLYPH`). Campaign HUD banners after the tutorial and story goals come from `data/dialogue/goals/`, using `GOALS.ACT1` / `GOALS.ACT2` when that row already exists and the `GOALS` table otherwise. After changing beats or story talks, run `probe_story.gd`. After changing HUD goals, run `probe_goals.gd`. To see them, `--shot-story` opens every node of every story talk (and the other part-two talks of the reference) in the console and saves one screenshot per node under `shots/story/`; the reference crops are under `references/video-frames/story-panels/`. Part-two talks use the picture panel (issue #66), except the market and the first mine, which box the building in the wood frame; `--shot-story-panel` saves full in-game screenshots (world + HUD + console + picture panel) under `shots/story-panels/`, to set beside `references/video-frames/story-panels/ingame/` and the panel strips. See [references/story-panels.md](references/story-panels.md). The register of our cinematics vs the original is [references/cinematics.md](references/cinematics.md).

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
