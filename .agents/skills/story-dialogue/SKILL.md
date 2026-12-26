---
name: story-dialogue
description: Edit Thronglets story beats, gaze talks, dialogue trees, cinematic scenes, console lines, hooks, taps, and the cinematic lab. Use when changing Constants.BEATS, Constants.GAZE, data/dialogue/trees, CinematicLabTune, hello_steps, FocusOverlay, story panels, or LAB ESCENA.
---

# Story, talks, and cinematics

After the tutorial, `SimStory` walks `Constants.BEATS` (`scripts/data/constants.gd`). Each beat can open a `Constants.GAZE` event. Trees live in `data/dialogue/trees/`. Campaign HUD goals live in `data/dialogue/goals/`. Lines come from `data/dialogue/lines.json` through `LineBook`. Template keys are in [docs/dialogue.md](../../../docs/dialogue.md).

Early-colony talks use the wood frame (`scenes/hud/FocusOverlay.tscn`, inner chrome in `scenes/hud/Console.tscn`). Part two (`sim.part_two`) uses the picture panel (`scenes/hud/StoryPanel.tscn`). See [references/story-panels.md](../../../references/story-panels.md).

## Where to edit

| What | Where |
| --- | --- |
| Beat order, `when`, `wait`, `nags`, `then`, `goal` | `Constants.BEATS` |
| Event → tree | `Constants.GAZE` |
| Tree nodes, choices, `learn` / `moral` / `sculpture` | `data/dialogue/trees/<id>.json` |
| HUD goal order, `when`, `line`, `fill` | `data/dialogue/goals/<id>.json` |
| Hello typed steps | `CinematicLabTune.hello_steps()` |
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

Keep `_index.json` in sync when adding a tree id.

## HUD goals

`sim.dialogue.goal_line()` still prefers the tutorial, sandbox, then a story beat. After that, `GoalBook` walks `data/dialogue/goals/_index.json` and returns the first goal whose `when` matches. Prefer an existing `GOALS.ACT1` / `GOALS.ACT2` row when the banner is the same beat; otherwise use the `GOALS` table. Keep `_index.json` in sync when adding a goal id.

## Cinematic lab vs play

- **Play always reads code.** `CinematicLabTune.lab_draft` is true only while LAB ESCENA is open.
- **Guardar** writes the draft to `dev/cinematic_lab.json` (gitignored) and tree JSON under `data/dialogue/trees/`.
- **`→ .gd`** writes `story_hello` into `hello_steps()`. **`← .gd`** restores code defaults into the draft.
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
