---
name: verify-game
description: Run Thronglets: Infinite checks after a change — GODOT_BIN, gdformat/gdlint, headless probes, --smoke, --shot-* captures, and CHANGELOG. Use when finishing gameplay, HUD, art, story, tutorial, lab, or sim work, or when the user asks to run tests, probes, smoke, or screenshots.
---

# Verify the game

Do not report a change as done until the matching commands below have run and their full output is in the reply. List every related check that was not run.

## Resolve Godot

```bash
export GODOT_BIN="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
# or: export GODOT_BIN="$(command -v godot)"
```

Godot 4.7. User args go after `--`. `shots/` and `dev/` are gitignored. Smoke, shots and probes use a fixed seed and must not touch the player's `user://` save except probes that write their own `user://probe_*` files and delete them.

## GDScript style

After any `.gd` edit under `scripts/` or `tools/`:

```bash
tools/gdscript_style.sh          # format in place, then lint
# CI: tools/gdscript_style.sh check && tools/gdscript_style.sh lint
```

GDScript is tab-indented (`gdformatrc`, `.editorconfig`). Do not reformat with spaces.

## Pick the checks

Run the smallest set that covers the change. Add `--smoke` when a gameplay loop, save, tutorial walk, or HUD bind moved.

| Change | Probe | Visual |
| --- | --- | --- |
| HUD / scene binds | `probe_hud_scenes.gd` | matching `--shot-*` |
| Intro tutorial | `probe_intro_tutorial.gd` | `--shot-tutorial` |
| Tutorial hand drag | `probe_tutorial_hand_drag.gd` | `--shot-tutorial` |
| Story beats / talks | `probe_story.gd` | `--shot-story`, `--shot-story-panel` |
| HUD goals | `probe_goals.gd` | — |
| Cinematic lab / hello | `probe_cinematic_lab.gd` | `--shot-cinematic` |
| Passive barks | `probe_passive_lines.gd` | `--shot-bld-info` |
| Discoveries | `probe_discoveries.gd` | `--shot-discovery` |
| Sculpture | `probe_sculpture.gd` | `--shot-sculpture`, `--shot-unlock-card` |
| Dirt / wash art | — | `--shot-dirt`, `--shot-wash` |
| Throng clips | — | `--shot-anims` |
| Buildings / goo | `probe_building_goo.gd` | `--shot-bld-goo` |
| Paths / forest | `probe_path_forest.gd` | `--shot` |
| Island lab / props | `probe_island_lab_*.gd`, `probe_island_props.gd` | sandbox / lab |
| Starter pen | `probe_starter_pen_lab.gd` | bench |
| Pause / settings | `probe_pause_settings.gd` | — |
| Gem / capacity HUD | `probe_gem_hud.gd`, `probe_visit_capacity.gd` | `--shot-capacity` |
| Roundabout | `probe_roundabout.gd`, `probe_round_clump.gd` | `--shot-round` |
| Homes / theatre | `probe_home_enter.gd`, `probe_theatre_enter.gd`, `probe_indoors_pick.gd` | — |

Full lists: [DEVELOPMENT.md](../../../DEVELOPMENT.md). Other probes live in `tools/probes/`; run the one whose header names the system you changed.

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_<name>.gd
"$GODOT_BIN" --path . -- --smoke
"$GODOT_BIN" --path . -- --shot-<flag>
```

Shot modes hide the window. Add `--shot-window` only when the user wants to watch. A covered window stops rendering on macOS. Probes print `PROBE PASS` / `PROBE FAIL` (or a SUMMARY) and exit non-zero on failure. Smoke exits 0 on `SMOKE OK`.

Inspect the PNGs under `shots/` (and `shots/tutorial/`, `shots/story/`, `shots/story-panels/`) when the change is visual. Compare with `references/video-frames/` when the task is fidelity to the original.

## CHANGELOG

Player-facing work: add a bullet under `[Unreleased]` in `CHANGELOG.md`, using today's date as a `### YYYY-MM-DD` heading, matching the existing style. Do not bump `config/version` in `project.godot`; CI does that.

## Report

Paste the full command output. Then list checks that were not run (other probes, shots, perf, a real editor session).
