# Dialogue, goals, and line tables

Internal manual for the runtime text templates under `data/dialogue/`. Play reads these files with `FileAccess`. There is no old-format support: when a shape changes, change the writer and the reader together.

Story order, talks, and the cinematic lab are in [`.agents/skills/story-dialogue/SKILL.md`](../.agents/skills/story-dialogue/SKILL.md). Our cinematics vs the original are in [`references/cinematics.md`](../references/cinematics.md). The story we tell and the later acts are in [`docs/story.md`](story.md). Barks and discoveries are in [`.agents/skills/colony-voice/SKILL.md`](../.agents/skills/colony-voice/SKILL.md). Tutorial signs are in [`.agents/skills/intro-tutorial/SKILL.md`](../.agents/skills/intro-tutorial/SKILL.md).

## Files

| Path | Role |
| --- | --- |
| `data/dialogue/lines.json` | Named string tables. `LineBook` loads `tables`. |
| `data/dialogue/trees/<id>.json` | One talk tree. |
| `data/dialogue/trees/_index.json` | Tree ids, source table, status, part splits. |
| `data/dialogue/goals/<id>.json` | One campaign HUD goal. |
| `data/dialogue/goals/_index.json` | Goal ids in HUD priority order. First match wins. |
| `data/dialogue/profanity.txt` | Banned player names. |
| `data/dialogue/name_chars.txt` | Allowed player-name characters. |

Loaders: `scripts/data/line_book.gd`, `scripts/data/dialogue/dialogue_book.gd`, `scripts/data/dialogue/goal_book.gd`.

## `lines.json`

Root object: `{ "tables": { "<TABLE>": [ "line", ... ] } }`.

A table is an ordered pool. `LineBook.row(table, index)` returns one row. `LineBook.lines_for(event)` uses `Constants.GAZE[event].tree`, then `LineBook.POOL`.

Tokens:

- `{name}` / `[NAME]` — player name.
- `{heart}`, `{bug}`, `{gem}`, … — `Constants.BARK_GLYPH` and `Constants.TALK_GLYPH`. Unknown tokens are dropped.
- Goal banners may use `{have}`, `{need}`, `{label}`, `{living}`, `{gems}`, `{tier}`.

Goal tables:

| Table | Use |
| --- | --- |
| `GOALS.ACT1` | Original early-colony banners. Tutorial, story beats, and grow/escape campaign goals. |
| `GOALS.ACT2` | Original part-two banners. Story beat `questions` uses row 0. |
| `GOALS.ACT3` | Original later banners. Unused by the current HUD ladder. |
| `GOALS` | Campaign banners with no matching ACT row (egg, build, chop, market, factory, theatre, sandbox, free play). |

Prefer an existing `GOALS.ACT1` / `GOALS.ACT2` row when the banner is the same beat. HUD code uppercases those rows (`trim_suffix(".").to_upper()`).

`GOALS.ACT1` rows used on the HUD:

| Row | Text | Who shows it |
| --- | --- | --- |
| 3 | Cuida a los tropeles. | Tutorial care; `grow_first` |
| 4 | 'Ayúdalos a escapar. ' | Tutorial escape (quotes stripped) |
| 5 | Multiplica a los tropeles. | Grow goals and pop milestones |
| 7 | Toca el monolito. | Story beat `bug`, until the monolith is touched |
| 8 | Usa la anomalía. | Story beat `bones` |
| 11 | Ayúdalos a escapar. | Land milestone `escape` |

Other tables the game speaks: `SYS.MESSAGES` (tutorial signs), `SYS.PASSIVEDIALOGUE.CH1` (early barks), `SYS.EMAUGS` (discoveries), `SYS.MARKET`, plus the talk tables named like the trees.

## Talk trees

One file per talk. `id` matches the file stem and `Constants.GAZE[event].tree`.

```json
{
  "id": "CH01_S06_015HINT",
  "source": "CH01_S06_015HINT",
  "status": "curated",
  "start": "n0",
  "nodes": {
    "n0": {
      "lines": [
        {"who": "them", "text": "tienes {bug}"}
      ],
      "choices": [
        {"label": "¡Ya, ya, lo usaré!", "next": "", "moral": 0}
      ]
    }
  }
}
```

Tree keys: `id`, `source`, `status` (`curated`, `draft`, `skipped`), `start` (default `n0`), `nodes`. Optional extract counts `lines_in`, `lines_used`, `part` are ignored at play time. `status: skipped` trees do not open.

Node `lines[]`:

| Key | Meaning |
| --- | --- |
| `text` | Console line. Empty text is skipped. |
| `who` | `them` (default) or `player`. |
| `hold` | Seconds this line stays up. Else the console fallback. |
| `tap` | Wait for a player tap. |
| `hook` | Line hook: expand this node's lines into one Pasos `line` each so clip beats can sit between them. |
| `panel` | Part-two picture. Sticky until the next line with a `panel`. Keys: `clip`, `props`, `scene`, `close`, `chain`, `one_by_one`, `mark`, `layout`. See [references/story-panels.md](../references/story-panels.md). |

Node `choices[]`:

| Key | Meaning |
| --- | --- |
| `label` | Button text. |
| `next` | Node id. `""`, `"null"`, or `"end"` closes the talk. |
| `moral` | Colony moral delta. |
| `learn` | `DiscoveryCatalog` id. Calls `sim.discoveries.learn`. |
| `hook` | Option hook group. Same **H** number shares one Pasos `choice` step. |
| `sculpture` | `"wood"` or `"bone"` on the statue talk. |

A node with no choices ends the talk after its lines.

To add a tree: write `data/dialogue/trees/<id>.json`, add the id to `trees/_index.json`, point `Constants.GAZE` at it, and open it from a story beat or gaze event. Keep `_index.json` in sync.

`trees/_index.json` lists `tables` (`id`, `source`, `status`, extract counts), `skipped`, and `parts` for trees split across files (`CH02_SEE_100ECON__p0`, …).

## HUD goals

`sim.dialogue.goal_line()` returns, in order:

1. Tutorial `goal_text()` (`Constants.STEPS` `goal_row`).
2. Sandbox: `GOALS` row `SANDBOX  ISLA {tier}`.
3. Story beat `goal` while that beat waits and the talk is unanswered.
4. First matching file in `data/dialogue/goals/_index.json`.

```json
{
  "id": "factory_short",
  "when": {
    "part_two": true,
    "factory_missing": true,
    "place_gem_short": "factory"
  },
  "line": ["GOALS", 7],
  "fill": {
    "have": "gems",
    "need": {"place": "factory"},
    "label": ["GOALS", 9]
  }
}
```

Goal keys: `id` (file stem), `when`, `line` (`[table, row]`), optional `fill`, optional `upper`.

Empty `when` matches every colony. That is the last goal (`free`).

### `when` (all listed keys must match)

| Key | Match |
| --- | --- |
| `egg` | `true` when nobody is living and an egg is on the island. |
| `before_first_mitosis` | `true` while `peak < GOAL_FIRST_MITOSIS_PEAK` (2). |
| `unlock_missing` | Unlock id is still false. |
| `unlock` | Unlock id is true. |
| `building_missing` | No live building of that catalog unlock id (`bathtub`, `apple_tree`, `roundabout`, `market`, `theatre`, …). |
| `factory_missing` | `true` when neither factory nor factory2 stands. |
| `trees_chopped` | `trees_chopped` is at most this number. |
| `stumps_cleared` | `stumps_cleared` is at most this number. |
| `part_two` | Colony is / is not in part two. |
| `wood_lt` / `wood_ge` | Wood count vs a need spec. Need `0` never matches. |
| `place_gem_short` / `place_gem_ready` | Next placement of that id costs gems and the colony is short / ready. |
| `place_wood_short` / `place_wood_ready` | Same for wood placement. |
| `place_free` | Next placement of that id has no resource cost. |
| `milestone` | Current land milestone kind: `pop`, `gem`, or `escape`. |
| `ore` | `true` when at least one ore item is on the ground. |

Unlock ids are the catalog strings (`bathtub`, `apple_tree`, `hammer`, `axe`, `theatre`, `factory2`, …).

### `fill`

| Key | Meaning |
| --- | --- |
| `have` | Counter: `living`, `peak`, `wood`, `gems`, `gems_peak`. |
| `need` | Literal number, or a spec (below). |
| `cap` | Clamp `have` to `need`. |
| `label` | `[table, row]` or a literal, written into `{label}`. |

Need specs:

| Spec | Value |
| --- | --- |
| `{"pop": "<unlock id>"}` | Population gate on that `ProgressionCatalog` row. |
| `{"wood": "<unlock id>"}` | `Constants.BUILD_INFO` wood cost. |
| `{"place": "<unlock id>"}` | `ProgressionManager.placement_cost` amount. |
| `{"market": "<market key>"}` | `Constants.MARKET` gem price. |
| `{"collect": "peak"}` | `Constants.MONOLITH1_PEAK` until the tier-1 monolith exists, then `Constants.COLLECT_PEAK`. |
| `{"milestone": "n"}` | Current land milestone target. |

`{living}`, `{gems}`, and `{tier}` are always replaced, even without `fill`.

To add a goal: write `data/dialogue/goals/<id>.json`, insert the id in `_index.json` at the priority you want, and add any new banner to `lines.json` if no ACT row fits.

## Checks

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_story.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_goals.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_intro_tutorial.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_passive_lines.gd
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_discoveries.gd
```

Talk pictures: `--shot-story`, `--shot-story-panel`. Tutorial: `--shot-tutorial`.
