---
name: colony-voice
description: Change Thronglets speech bubbles, passive proto-language lines, glyph tokens, and learned discoveries. Use when editing SYS.PASSIVEDIALOGUE, Catalog.PASSIVE_ROWS, BARK_GLYPH, TALK_GLYPH, SYS.EMAUGS, DiscoveryCatalog, SimDiscoveries, or discovery window art.
---

# Colony voice: barks and discoveries

Two systems. Do not mix their tables.

## Speech bubbles

What a thronglet says in the world. Reference notes: [references/speech-bubbles.md](../../../references/speech-bubbles.md).

- Early-colony proto-language is `SYS.PASSIVEDIALOGUE.CH1` in `data/dialogue/lines.json`. Table and token rules: [docs/dialogue.md](../../../docs/dialogue.md).
- Rows that actually speak are `Catalog.PASSIVE_ROWS` (before the hammer, hammer-until-axe, until part two). Rows not listed are never spoken.
- Glyphs are `{name}` tokens. Names live in `Catalog.BARK_GLYPH`. Talks may also use `Catalog.TALK_GLYPH`. Unknown tokens are dropped.
- Glyph art: `resources/ui/hud/glyphs/`.
- Bubbles keep the same on-screen size at every zoom.

After changing passive lines or glyphs:

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_passive_lines.gd
"$GODOT_BIN" --path . -- --shot-bld-info
```

## Learned discoveries

What the colony learns from the player. Reference notes: [references/learned-discovery.md](../../../references/learned-discovery.md).

- Lines are rows of `SYS.EMAUGS` in `lines.json`.
- Catalog: `DiscoveryCatalog.ENTRIES` — `id -> {row, aug}`. The window and aug burst use the colour of that code: `VOL` red, `CRE` yellow, `INQ` cyan, `CAR` pink, `EFF` white, `PRO` purple.
- A talk choice teaches one with `"learn": "<id>"`. World events call `sim.discoveries.learn(id)`. Counted acts go through `DiscoveryCatalog.COUNTED` and `SimDiscoveries.count`.
- Each discovery is learned at most once per run. Sandbox mode does not learn.
- The window is the typed line, not a title. Layout lives in `scenes/hud/DiscoveryWindow.tscn`.

After changing discoveries:

```bash
"$GODOT_BIN" --headless --path . -s res://tools/probes/probe_discoveries.gd
"$GODOT_BIN" --path . -- --shot-discovery
```

Then [verify-game](../verify-game/SKILL.md).
