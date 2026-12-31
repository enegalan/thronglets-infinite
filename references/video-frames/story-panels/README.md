# Story panel references (issue #66)

Crops of the reference picture panel from [thronglets_playthrough.mp4](../../video-src/thronglets_playthrough.mp4) (640×360). Spec and scene table: [story-panels.md](../../story-panels.md).

- Root `pMMM-SS_*.jpg`: one still per picture kind (366×248), named by playthrough time.
- `strips/`: filmstrips for parity with `--shot-story-panel`.
  - `ref_kinds.jpg` — static kinds in story order.
  - `open_line.jpg`, `ram_bars.jpg`, `chain_hammer_ore_gem.jpg`, `flying_swarm.jpg`, `bones_dark.jpg` — short animated beats. The 74:03 beat is the corpse field.

Regenerate strips:

```bash
tools/story_panel_strips.sh
```

Panel crop in the playthrough: `366:248:4:69`.
