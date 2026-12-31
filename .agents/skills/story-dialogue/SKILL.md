---
name: story-dialogue
description: Edit Thronglets story beats, gaze talks, dialogue trees, cinematic scenes, console lines, hooks, taps, and the cinematic lab. Use when changing Constants.BEATS, Constants.GAZE, data/dialogue/trees, CinematicLabTune, hello_steps, FocusOverlay, story panels, or LAB ESCENA.
---

# Story, talks, and cinematics

After the tutorial, `SimStory` walks `Constants.BEATS` (`scripts/data/constants.gd`). Each beat can open a `Constants.GAZE` event. Talk text lives in `data/dialogue/trees/`. Campaign HUD goals live in `data/dialogue/goals/`. HUD, tutorial, bark, and system strings come from `data/dialogue/lines.json` through `LineBook`. Template keys are in [docs/dialogue.md](../../../docs/dialogue.md).

Early-colony talks use the wood frame (`scenes/hud/FocusOverlay.tscn`, inner chrome in `scenes/hud/Console.tscn`). Most part-two talks use the picture panel (`scenes/hud/StoryPanel.tscn`). `unlock_market` boxes the market in a wood frame with no thronglet. `story_mine_placed` boxes the mine in a wood frame, zooms to it, and types the line in the console. `monolith_appear` boxes the rising stone in a wood frame with no console. Each talk has its own step list keyed from `references/video-frames/talks/<event>/strips/`; do not reuse one list across events. Playthrough strips live under `references/video-frames/talks/<event>/strips/`. See [references/story-panels.md](../../../references/story-panels.md). The register of our cinematics vs the original, with when each appears and what it is for, is [references/cinematics.md](../../../references/cinematics.md). The story we tell, the current horizon, and the proposed later acts are in [docs/story.md](../../../docs/story.md). `story_bones`, `story_collect`, `story_econ`, `story_trees` and `story_power` stay cancelled: the first bug use, peak 40, the first decoration and the power beat open no talk, and part two asks to place the market before `unlock_market`.

## Where to edit

| What | Where |
| --- | --- |
| Beat order, `when`, `wait`, `nags`, `then`, `goal` | `Constants.BEATS` |
| Event → tree | `Constants.GAZE` |
| Tree nodes, choices, `learn` / `moral` / `sculpture` | `data/dialogue/trees/<id>.json` |
| HUD goal `order`, `when`, `line`, `fill` | `data/dialogue/goals/<id>.json` |
| Hello and other talk typed steps | `CinematicTalkSteps` (`hello_steps()`, `care_steps()`, `market_steps()`, `steps_for(id)`) |
| Other clip scenes | `ThrongCinematics.SEQUENCES` |
| Player-act notes | `sim.story.note(key)` |

Beat keys are documented on `Constants.BEATS`. Game code tells the story about acts it waits on with `note`.

## Dialogue tree shape

A tree has `id` and `nodes`. A node has `lines` (`text`, `who`, optional `hold`, `tap`, `hook`) and `choices` (`label`, `next`, `moral`, optional `learn`, `hook`, `sculpture`).

- `tap: true` waits for a player tap (blink `_` and `ConsoleTapArrow`).
- Line **Hook** expands that node's lines into one Pasos `line` each so clip beats can sit between them.
- Option **Hook** adds a Pasos `choice` step after `choices`. Same **H** group shares the step.
- Glyphs in lines are `{heart}`, `{bug}`, `{gem}`, … from `Constants.BARK_GLYPH` and `Constants.TALK_GLYPH`.
- A `"learn"` on a choice calls `sim.discoveries.learn`.

`DialogueBook` loads every `data/dialogue/trees/<id>.json`. Point `Constants.GAZE` at the new tree id.

## HUD goals

`sim.dialogue.goal_line()` still prefers the tutorial, sandbox, then a story beat. After that, `GoalBook` sorts the goal files by `order` and returns the first goal whose `when` matches. Prefer an existing `GOALS.ACT1` / `GOALS.ACT2` row when the banner is the same beat; otherwise use the `GOALS` table. Give each new goal a unique `order`.

## Cinematic lab vs play

- **Play always reads code.** `CinematicLabTune.lab_draft` is true only while LAB ESCENA is open.
- **Guardar** writes the draft to `dev/cinematic_lab.json` (gitignored) and tree JSON under `data/dialogue/trees/`.
- **`→ .gd`** writes the selected talk into its `CinematicTalkSteps` function. **`← .gd`** restores code defaults into the draft.
- A talk scene has `cast` and `subject`. Clip steps hold one track per cast member. Joiners wait at home until a track gives them a `dest` (world offset from the subject).
- One authored `line` step walks every pending row. Several `line` steps are one pending each.
- Testing skips the cinematic and uses code defaults.

Do not make play load `dev/cinematic_lab.json`. Do not add a second source of truth for beats.

## Verify

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_cinematic_lab.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_story.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_goals.gd
"$GODOT_BIN" --path . -- --shot-cinematic
"$GODOT_BIN" --path . -- --shot-story
"$GODOT_BIN" --path . -- --shot-story-panel
```

Then [verify-game](../verify-game/SKILL.md).
