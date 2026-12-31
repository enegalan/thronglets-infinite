---
name: sim-code
description: Place and change Thronglets simulation rules, AI, buildings, tools, saves, and colony state without growing the Main.gd or ThrongletSimServer.gd monoliths. Use when adding gameplay logic, save fields, jobs, needs, island generation, or progression.
---

# Simulation code

`ThrongletSimServer` holds colony/world state. `Main.gd` is presentation. New rules go in `scripts/core/` or a domain module under `scripts/core/sim/`, not into those two files unless the change is a thin wire-up.

Existing modules: `agent_tick`, `agent_move`, `building_sim`, `player_tools`, `progression_manager`, `dialogue`, `story`, `tutorial`, `discoveries`, `sculpture`, `save_system`, `island_gen`, `paths`, `world_tick`, `world_entities`, …

## Placement

| Kind | Prefer |
| --- | --- |
| Simulation rules, AI, buildings, tools, saves | `scripts/core/sim/` |
| Catalogs, clips, shared static constants, tune knobs | `scripts/data/` (+ `tune/`) |
| Runtime JSON/TXT | `data/` |
| HUD / camera / drawing | `scripts/presentation/` |
| Debug / CLI / benches | `scripts/dev/` |

Shared static game values live in `scripts/data/constants.gd`. Generic table helpers live in `scripts/data/catalog.gd`. Identity ids, strings, paths and preloads stay in the owning file. See [AGENTS.md](../../../AGENTS.md).

If a domain module already exists, extend it. Extract from the monoliths when touching those areas.

## Saves and data

The project does not support old formats. When a save or data shape changes, update writer and reader together. No version gates, no fallbacks for files written by older code.

Dev/test flags stay behind `DevMode`. The sim may read `testing`, `smoke_hold`, `save_perf_mode`, `save_path`, `world_seed` only.

## Verify

Pick the probe for the system (`tools/probes/`) and `--smoke` when a play loop or save changed. Follow [verify-game](../verify-game/SKILL.md).
