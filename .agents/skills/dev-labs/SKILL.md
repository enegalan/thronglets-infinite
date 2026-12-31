---
name: dev-labs
description: Add or change Thronglets debug benches and labs — DevMode, DevClient, DevBench, path/island/cinematic/dirt/sculpture/starter-pen labs, lab JSON tunes, and CLI shot/smoke flags. Use when working in scripts/dev, scenes/dev, res://dev/*.json, or debug-only tooling.
---

# Dev benches and labs

Dev code lives in `scripts/dev/` and `scenes/dev/`. Core and presentation must not reference it. It exists only in debug builds (`OS.is_debug_build()`). Architecture: [ARCHITECTURE.md](../../../ARCHITECTURE.md) (Development layer).

## Seams

- **Sim:** `DevMode` (`scripts/dev/dev_mode.gd`) — `ThrongletSimServer.dev`, null in release. Parses `--smoke`, `--shot-*`, `--perf`, `--save-perf`, `--pick-zoom-repro`. Owns `SimHarness`.
- **Client:** `DevClient` (`scripts/dev/dev_client.gd`) — `Main.dev_client`, null in release. Bench lifecycle, `ShotCapture`, benches, F8 debug spawn.
- Core reads only the neutral knobs DevMode sets: `testing`, `smoke_hold`, `save_perf_mode`, `save_path`, `world_seed`.

A new CLI mode is parsed in `DevMode` and, if it draws, handled from `DevClient` / `ShotCapture`. Do not add shot flags to `Main.gd` or the sim server.

## Labs and JSON

Tune modules live in `scripts/data/tune/`. Each lab JSON is under `res://dev/` and gitignored:

| Lab | Tune | File |
| --- | --- | --- |
| Path | `path_lab_tune.gd` | `dev/path_lab.json` |
| Island | `island_lab_tune.gd` | `dev/island_lab.json` |
| Cinematic | `cinematic_lab_tune.gd` | `dev/cinematic_lab.json` |
| Starter pen | `starter_pen_tune.gd` | `dev/starter_pen.json` |
| Anim / FX / props / throng / tiovivo | matching `*_tune.gd` | `dev/*.json` |

Play reads code or the shipped defaults, not an unsaved lab draft. Cinematic play ignores `cinematic_lab.json` unless LAB ESCENA set `lab_draft`. When a JSON shape changes, change writer and reader together; no migrations ([AGENTS.md](../../../AGENTS.md)).

## Lab UI

Reuse `LabChrome` / `LabFloat` and `scenes/dev/LabPanel*.tscn`. New panels are scenes, not trees built in GDScript ([hud-scenes](../hud-scenes/SKILL.md)).

Sculpture lab **Guardar** writes progress-bar layout into `scenes/hud/SculptureBar.tscn`. `--sculpture-lab-shot` round-trips into `user://`, not the real scene.

## Verify

Run the probe that belongs to the lab (`probe_cinematic_lab.gd`, `probe_starter_pen_lab.gd`, `probe_island_lab_*.gd`, …) and any shot flag you added. Then [verify-game](../verify-game/SKILL.md).
