---
name: intro-tutorial
description: Change the Thronglets intro tutorial — Constants.STEPS, SimTutorial, egg hatch, starter pen, wood frame, tutorial hand, Yes/No panel, and tutorial cinematics. Use when editing the guided introduction, starter clearing, gate rocks, tutorial bubbles, or start_at step ids.
---

# Intro tutorial

A new game runs `Constants.STEPS` (`scripts/data/constants.gd`), played by `SimTutorial` (`scripts/core/sim/tutorial.gd`). Step lookup is `Catalog.index_of(Constants.STEPS, id)`. The current step is saved with the game.

## Pieces

| Role | File |
| --- | --- |
| Step list | `Constants.STEPS` in `scripts/data/constants.gd` |
| State machine | `scripts/core/sim/tutorial.gd` |
| Starter egg | `scripts/core/sim/egg_hatch.gd` |
| Closed clearing and rock gate | `scripts/core/sim/tutorial_pen.gd` |
| Wood frame, signs, bubbles | `scripts/presentation/hud/focus_viewport.gd`, `frame_morph.gd` |
| Hand | `scripts/presentation/hud/tutorial_hand.gd` |
| Yes/No panel | `scenes/hud/AcceptPanel.tscn` + `accept_panel.gd` |
| Held poses | `tutorial_*` sequences in `scripts/data/throng_cinematics.gd` |

Texts come from `data/dialogue/lines.json` via `LineBook`. Template keys are in [docs/dialogue.md](../../../docs/dialogue.md). Visual chrome stays in scenes ([hud-scenes](../hud-scenes/SKILL.md)).

## Behaviour to keep

- A step ends on a sign tap, a bubble tap, a timer, or a sim event (`tutorial.notify` / `notify_by`).
- While the tutorial runs, talks and progression unlocks wait.
- Thronglets only split between the first mitosis scene and the colony of four.
- Opening the gate is the first island milestone. The player-name prompt follows the last sign.
- Optional cinematic beat `move: [dx, dy]` walks at `MOVE_SPEED`, or `BUFF_SPEED` when `run` is true. `dur` is max beat time (or HOLD when 0), not travel time.
- Camera is locked during the tutorial and freed at the end. Tapping a thronglet stays blocked until `tap_subject`. After that, a tap may zoom and follow; leaving that focus restores the tutorial camera. Dragging a thronglet stays blocked until the tutorial ends. Moving a rock stays blocked until `escape_goal`.

To jump to a step: `ThrongletSimServer.tutorial.start_at("<step id>")`.

Starter pen authoring is the bench lab (`dev/starter_pen.json`, gitignored). Play reads the tune defaults / saved lab file according to `StarterPenTune`; do not add a legacy reader for old pen JSON.

## Verify

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_intro_tutorial.gd
"$GODOT_BIN" --path . -- --smoke
"$GODOT_BIN" --path . -- --shot-tutorial
```

`--shot-tutorial` plays the whole tutorial in real time and writes `shots/tutorial/`. Hand-drag work also needs `probe_tutorial_hand_drag.gd`. Then [verify-game](../verify-game/SKILL.md).
