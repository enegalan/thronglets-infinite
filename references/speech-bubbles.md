# Speech bubbles

What a thronglet's world bubble says, when, and how it looks: what the reference playthroughs show, and what this game does with it.

## Decisions

- **No bridge, no gift, no ending.** The reference has a bridge scene, a find-the-gift goal, gift lines and an ending with a parting gift. This game has none of them, so nothing tied to them is built. The original gift lines (extract rows 17 and 19) are not used. The ending lines (`ACT3_S075*`) and scripted text bubbles are out of scope.
- **No acts.** The reference's story acts are its own internal structure. Here moments are named by game state: early colony, before the axe, before part two (`sim.part_two`).
- **Steady size.** Bubbles keep the same size on screen at every zoom, at the reference size.

## Sources

- **Main playthrough:** the same video as [video-gaps.md](video-gaps.md), scanned at 720p, 2 fps.
- **Eight more complete playthroughs**, scanned at 480p, 2 fps, to recover the proto-language lines: `l7msuTWJUa4`, `j1WKbPOioZ8`, `lPA6CWhyr_E`, `PsPEFAVLX4Y`, `n9Ud_mqFox0`, `XuhKl2vjhIg`, `nOVLqLxWhaQ`, `9DMgfWcxj68` (1:32–2:44 h each).
- **Method:**
  - A detector looked for the bubble fill (`#BED5DD`, from `speech_bubble_*`) inside its dark navy border.
  - Hits were grouped into events by place and time, and every crop was checked by eye.
  - Full frames were opened around each new kind of bubble to read the situation.
  - Scripted lines were read from 1 fps filmstrips and OCR.
- **Limits:** no audio, and a bubble shorter than 0.5 s can slip between samples.
- **Glyph names:** the glyphs come from the reference's text sprite atlas, now split into `resources/ui/hud/glyphs/`. The atlas settles the less clear ones: the coloured disc is the roundabout, and there are six emoji faces (happy, crying, thinking, angry, grumpy, sick).

Crops are in [video-frames/bubbles/](video-frames/bubbles/):
- Main playthrough files start with the time (`bMMM-SS`).
- Files from the other playthroughs start with the first four letters of the video id, then the time (`l7ms_007-03`).
- Times below without a prefix are from the main playthrough.

## Kinds of bubble

| Kind | When (reference) | Content | ▼ mark | In this game |
| ---- | ---------------- | ------- | ------ | ------------ |
| **Tutorial** | 1:44–3:00, inside the wood frame | One glyph: heart, ball, sponge | Yes | Yes (`FocusViewport` tutorial bubble) |
| **Need** | 4:40 → ~85 min | One item or building glyph | No | Yes |
| **Proto-language** (passive lines) | ~6–8 min → ~30 min | Glyph rebuses, broken words and glyphs mixed | No | Yes, early colony |
| **Scripted** | Ending | Full lines typed in letter by letter | Yes | Out of scope |

From ~85 min to the ending the reference shows no bubbles at all; the colony talks through the console.

## 1. Tutorial bubbles

| Time | Content | Situation |
| ---- | ------- | --------- |
| 1:44 | heart ▼ | First thronglet, puppy eyes, "what's that" beat ([crop](video-frames/bubbles/b001-47_tut_heart.png)) |
| 2:22 | ball ▼ | Wants to play, before the drag demo ([crop](video-frames/bubbles/b002-22_tut_ball.png)) |
| 2:55 | sponge ▼ | Needs a clean, before the scrub demo ([crop](video-frames/bubbles/b002-55_tut_sponge.png)) |

They look bigger (~90 px wide at 720p) because the camera is zoomed in on the frame. They carry ▼ because the player taps to go on.

## 2. Need bubbles

One glyph, no text, no ▼, over a thronglet with an unmet need. Only for things the colony already has.

| Glyph | First seen | Situation |
| ----- | ---------- | --------- |
| sponge | 4:40 | Dirty ([crop](video-frames/bubbles/b004-40_need_sponge.png)) |
| ball | 5:59 | Bored. The most common bubble of the whole game ([crop](video-frames/bubbles/b007-26_need_ball.png)) |
| apple | 15:36 | Hungry ([crop](video-frames/bubbles/b015-36_need_apple.png)) |
| dwelling (red house) | 54:53 | No home; common 55–84 min ([crop](video-frames/bubbles/b054-53_need_dwelling.png)) |
| theatre masks | 59:55 | Wants the theatre, as soon as it is unlocked; common 60–88 min ([crop](video-frames/bubbles/b059-55_need_theatre.png)) |
| market | 80:47 | Wants the market ([crop](video-frames/bubbles/b080-47_need_market.png)) |
| sick face (green) | `n9Ud` 82:17 | Over purple crystals, seen once ([crop](video-frames/bubbles/n9Ud_082-17_need_sick.png)) |

What the frames show:

- **Working does not stop the bubble:** the ball bubble shows over thronglets carrying ore to the factory ([45:31](video-frames/bubbles/b045-31_ball_carrying.png)).
- **Glyphs follow progress:** ball and sponge early, then apple, then dwelling and theatre once those exist.
- **Few at once:** usually one need bubble on screen, two at most, each ~1–3 s.

**In this game** (`SimDialogue._thought_icon`), the glyphs that already existed stay: fire, rock (penned in), sponge, apple, tub, roundabout, ball, ore and flower. Added:

- **Dwelling:** for a dirty thronglet once dwellings are unlocked. Checked before tub and sponge.
- **Theatre:** for a bored thronglet once the theatre is unlocked. Checked before roundabout and ball.
- **Market:** for a content thronglet while the market has an item not yet bought that the colony can afford (`SimBuildings.market_has_stock`). This trigger is an inference; the reference shows the glyph only once.
- **Cap:** at most 2 need bubbles at once (`NEED_BARKS_MAX`).

The sick face is not used.

## 3. Proto-language lines

**What they are.** From ~7–8 min up to ~30 min, idle thronglets in the reference speak short lines: glyph equations and broken words with glyphs in them. The words get better over that stretch: only glyphs, then `hard to [abc]`, then `creator?`, then `be best`.

**Where they live.** The lines are `SYS.PASSIVEDIALOGUE.CH1` (22 rows) in `data/dialogue/lines.json`. Their glyphs had been stripped when the strings were extracted: `' es mejor'` was `[skull] be best`.

**What was recovered.** The nine playthroughs gave back 27 rows, and the 22 used here are now written with `{glyph}` tokens.

**Shared strings.** Some rows share a stripped string: #1/#3/#5/#11, #4/#7, #8/#10 and #14/#20. Video cannot tell them apart. One assignment was picked; any other gives the same set of lines. Original extract row 2 shared a stripped string with unused extract row 13.

| # | On screen (EN) | `lines.json` now | Stage | First seen | Crop |
| - | -------------- | ---------------- | ----- | ---------- | ---- |
| 0 | `[skull] [heart]` | `{skull} {heart}` | 3 | 23:19 | [b023-19](video-frames/bubbles/b023-19_skull_heart.png) |
| 1 | `[bathtub] [strong arm] [sponge]` | `{tub} {arm} {sponge}` | 2 | 8:12 | [b008-12](video-frames/bubbles/b008-12_tub_strong_sponge.png) |
| 2 | `[tree] = [apple] *3` | `{tree} = {apple} *3` | 2 | `l7ms` 7:03 | [l7ms_007-03](video-frames/bubbles/l7ms_007-03_tree_eq_apple_x3.png) |
| 3 | `[apple] [tree] [heart]` | `{apple} {tree} {heart}` | 2 | `9DMg` 7:39 | [9DMg_007-39](video-frames/bubbles/9DMg_007-39_apple_tree_heart.png) |
| 4 | `[tree] = [apple]` | `{tree} = {apple}` | 2 | `l7ms` 7:05 | [l7ms_007-05](video-frames/bubbles/l7ms_007-05_tree_eq_apple.png) |
| 5 | `[note] [note] [note]` | `{note} {note} {note}` | 2 | 19:56 | [b019-56](video-frames/bubbles/b019-56_note_x3.png) |
| 6 | `[abc] [abc] = [angry face]` | `{abc} {abc} = {angry}` | 1 | `l7ms` 9:12 | [l7ms_009-12](video-frames/bubbles/l7ms_009-12_abc_abc_eq_angry.png) |
| 7 | `[note] = [abc]` | `{note} = {abc}` | 2 | 17:44 | [b019-38](video-frames/bubbles/b019-38_note_eq_abc.png) |
| 8 | `[abc] [thinking face]?` | `¿{abc} {think}?` | 1 | 9:21 | [b009-21](video-frames/bubbles/b009-21_abc_think.png) |
| 9 | `[abc] + [thronglet] =?` | `{abc} + {thronglet} =¿?` | 1 | `j1WK` 7:57 | [j1WK_007-57](video-frames/bubbles/j1WK_007-57_abc_plus_thronglet_eq_q.png) |
| 10 | `[abc] [angry face]?` | `¿{abc} {angry}?` | 1 | `j1WK` 6:53 | [j1WK_006-53](video-frames/bubbles/j1WK_006-53_abc_angry.png) |
| 11 | `[skull] [skull] [note]` | `{skull} {skull} {note}` | 3 | 22:19 | [b022-19](video-frames/bubbles/b022-19_skull_skull_note.png) |
| 12 | `[skull] be best` | `{skull} es mejor` | 3 | 22:43 | [b022-43](video-frames/bubbles/b022-43_skull_be_best.png) |
| 13 | `lovely [skull] [note]` | `{skull} {note} encantadora` | 3 | 22:24 | [b022-24](video-frames/bubbles/b022-24_lovely_skull_note.png) |
| 14 | `[axe] + [tree] = [log]` | `{axe} + {tree} = {log}` | 2 | 17:06 | [b017-06](video-frames/bubbles/b017-06_axe_tree_log.png) |
| 15 | `more [thronglet] = help` | `más {thronglet} = ayudar` | 1 | `PsPE` 12:18 | [PsPE_012-18](video-frames/bubbles/PsPE_012-18_more_thronglet_eq_help.png) |
| 16 | `hard to [abc]` | `{abc} es difícil` | 1 | 12:27 | [b012-27](video-frames/bubbles/b012-27_hard_to_abc.png) |
| 17 | `creator? [thinking face]` | `¿creador? {think}` | 1 | 12:46 | [b012-46](video-frames/bubbles/b012-46_creator_think.png) |
| 18 | `creator = [happy face]` | `creador = {happy}` | 2 | `XuhK` 12:55 | [XuhK_012-55](video-frames/bubbles/XuhK_012-55_creator_eq_happy.png) |
| 19 | `[roundabout] > [ball]!` | `¡{round} > {ball}!` | 3 | `j1WK` 9:08 | [j1WK_009-08](video-frames/bubbles/j1WK_009-08_round_gt_ball.png) |
| 20 | `[thronglet] + [roundabout] = [happy face]` | `{thronglet} + {round} = {happy}` | 3 | `lPA6` 8:15 | [lPA6_008-15](video-frames/bubbles/lPA6_008-15_thronglet_plus_round_eq_happy.png) |
| 21 | `[skull] = 20` | `{skull} = 20` | 3 | 22:14 | [b022-14](video-frames/bubbles/b022-14_skull_eq_20.png) |

Not used, and dropped from `lines.json`:

- **Gift rows, by decision:** extract rows 17 `[skull] help reAch [gift]` ([b022-32](video-frames/bubbles/b022-32_skull_help_reach_gift.png)) and 19 `[gift]!` ([b012-57](video-frames/bubbles/b012-57_gift_bang.png)).
- **Never seen in nine playthroughs**, so their glyphs cannot be recovered:
  - extract rows 0, 1, 28: one glyph each; they may look like a need bubble;
  - extract row 13: two glyphs;
  - extract rows 24 `más [?] es mayor`, 25 `¿dónde está [?]?`, 30 `[?] = 5`.

What the frames show:

- **Lines follow story progress, not needs.** The order is the same in every playthrough:
  1. glyph-only equations;
  2. `hard to [abc]`, `creator…` and `more [thronglet] = help`, around the reference's gift;
  3. axe and notes;
  4. the skull lines last.

  Each line shows over a window of a few minutes, and the windows overlap.
- **`[skull] = 20` is a fixed line**, not a live count. The same `20` shows at 22:14, 24:16, 26:44, 27:43, 28:42 and 29:21 while the colony grows from 152 to 340.
- **Frequent and chorus-like.** From 22 to 30 min a line is on screen almost all the time, often 2–3 at once over different thronglets, each ~1.5–3 s. Five at a peak.
- **Mixed with needs:** need bubbles keep showing in between.
- **Any zoom:** lines show at any zoom, also over a zoomed-out crowd.
- **No CH2:** no `SYS.PASSIVEDIALOGUE.CH2` line was seen in any playthrough. After ~30 min only need bubbles show.

**In this game:**

- **Stages** (`Constants.PASSIVE_ROWS`, picked by `SimDialogue.passive_stage()`; stages 0–2 in code) replace the reference's story with this game's own early goals:
  1. Before the axe: the abc and creator lines.
  2. From the axe until a roundabout stands: tree, apple, axe, tub, notes.
  3. From the roundabout until part two: the roundabout and skull lines.
- **Silent:**
  - before the first mitosis;
  - during the tutorial;
  - under a modal or while frozen;
  - in part two and in sandbox.
- **Rate** (`SimDialogue._tick_passive`):
  - before the hammer, one line every 28–52 s; before the axe, every 18–36 s; until part two, every 8–16 s;
  - each line lasts 3.6 s, and a line already on screen is never picked again;
  - at most 1 line at once early, 2 once the axe is unlocked; need bubbles still share the 3-bubble cap (`BARKS_MAX`).
  - In the 6:00–25:00 stretch of the main playthrough, early lines land tens of seconds to a couple of minutes apart, usually one on screen, each ~3.5–4 s. `creador?` and `es difícil` show up around 12:27–13:04, not every few seconds.
- **Drawing:**
  - `LineBook.glyph_parts` splits a line into words and `Constants.BARK_GLYPH` glyphs;
  - `WorldMarks` draws them in one row;
  - words use the VT323 pixel font;
  - glyphs are cropped from `text_sprites_new.png`, keeping their shape.

## 4. Scripted bubbles (out of scope)

**In the reference:** full sentences typed in letter by letter with ▼, opening with a short vertical squash. They carry the ending: the last thronglet's farewell (`ACT3_S075TT`, `ET`), with an answer that depends on the parting gift (`GG`, `GB`, `GS`, …).

**In this game:** neither the ending nor the parting gift exists, so there is nothing to build.

## Look and size

- **Steady size on screen.** In the 1280×720 playthrough a one-glyph bubble is ~80×57 px including the border, from the zoomed-in early game to the zoomed-out late colony. It neither grows nor shrinks with zoom. Lines sit in a squat pill ~160–170 px wide and ~50 px tall.
  - `panel.scale = hud_zoom_scale()` cancels the zoom.
  - `WorldMarks.BUBBLE_SCREEN_SCALE` keeps the one-glyph width; tighter padding and 14 px type keep the body short.
  - `--shot-bld-info` now lands a need bubble near 86×54 px and lines near 178–190×48–61 px.
- **Tail.** The tail keeps its native shape on wide bubbles and sits right of centre, as in the reference.
  - The right 9-slice margin holds the whole tail (`UiAssets.bubble_margins`, `BUBBLE_TAIL_LEFT`).
  - The bubble is anchored on the tail tip (`UiAssets.bubble_tip_x`).
  - The tutorial bubble uses the same anchoring.
- **Layering.** Bubbles draw above building capacity bars (`WorldMarks.Z_BUBBLE`) and below the building info card.

## Checks

- `tools/probes/probe_passive_lines.gd` checks that:
  - every pooled row uses only known glyphs;
  - the parser splits words and glyphs in order;
  - stages follow the goals and go silent in part two;
  - lines spawn without passing the cap or repeating;
  - dwelling and theatre need glyphs show once unlocked.
- `--shot-bld-info` captures a need bubble and two lines at mid, far and near zoom (`shots/bubbles_zoom_*.png`).

## Open questions

- **The seven never-seen CH1 rows** (original extract rows 0, 1, 13, 24, 25, 28, 30). Only another source with the original strings could give their glyphs back.
- **CH2 passive lines:** whether they ever show in the reference. None did in nine playthroughs.
