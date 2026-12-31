# References inventory

Working checklist: evidence in `references/` vs what this project has.
Mark items as you verify or ship them.

| Mark | Meaning |
| ---- | ------- |
| `[ ]` | Open — not done yet (missing, or packed but still to wire); always say why |
| `[~]` | Partial — something already works, not finished / not video-parity; always say why |
| `[x]` | Done in project |
| `[c]` | Cancelled / out of scope for Infinite |

Detail / frame citations stay in [`video-gaps.md`](video-gaps.md), [`thronglet-animations.md`](thronglet-animations.md), and [`video-frames/intro-tutorial/README.md`](video-frames/intro-tutorial/README.md). This file is the markable board.

Last audited against code: 2026-12-13.

**Full asset lists** (every anim / audio / video / FX / building): [`ASSETS_INVENTORY.md`](ASSETS_INVENTORY.md).

---

## 0. Corpus map

| Ref path | Role | Runtime / project counterpart | Status |
| -------- | ---- | ----------------------------- | ------ |
| `Assets/` | Unity dump (Sprite JSON, Texture2D atlases, SEQ timelines, Venice UI, AudioClip, VideoClip) | Hand-copied into `resources/` only | quarry |
| `thronglet-anims/` | Doc mirror of throng strips | `ThrongClips` / `world_iso` pack | [x] |
| `thronglet-animations.md` | Situation → clip map (issue #37) | `ThrongAnimFrames` + `throng_cinematics.gd` | [x] |
| `video-frames/` | Playthrough stills | Evidence only | — |
| `video-frames/intro-tutorial/` | Intro stills / strips / clips (issue #4) | `Constants.STEPS` + `TutorialHand` + cinematics | see §1 |
| `cinematics.md` | Our cinematics vs the original, when they appear, what they say | `CinematicTalkSteps` + `Constants.BEATS` + `ThrongCinematics.SEQUENCES` | register |
| `docs/story.md` | Story we tell, current horizon, proposed later acts after playstyle | `Constants.BEATS` + talks | story |
| `video-gaps.md` | Gaps narrative + long checklist | This inventory | — |
| `ASSETS_INVENTORY.md` | Per-file anim / audio / video / FX / buildings | `resources/` + code usage | markable |
| `video-src/` | Source playthrough mp4 | Evidence only | — |

---

## 1. Intro tutorial (1:05–6:00)

Refs: [`video-frames/intro-tutorial/`](video-frames/intro-tutorial/). Code: `constants.gd` (`STEPS`), `tutorial_hand.gd`, `tutorial.gd`.

### Beats

- [x] Glitch / world flash before first wood frame (~1:15)
- [x] Egg drop, shine, shake into wood frame (~1:16)
- [x] Egg crack clicks → hatch (~1:22)
- [x] Intro signs inside frame (~1:30)
- [x] Heart bubble + puppy eyes + “What’s that” (~1:44)
- [x] Sad + apple bubble + hungry sign (~1:51)
- [x] Frame shrink out + HUD pop in (~1:59)
- [x] Hand points kit; kit opens with apple + `!` (~2:00) — sequential apple → ball → sponge
- [x] Apple drag demo, red X on HUD drop, apple eat (~2:03)
- [x] Frame grow enter again (~2:18)
- [x] Ball bubble / wants to play / drag demo / play (~2:22)
- [x] Sponge bubble / needs clean / scrub demo / soap bubbles (~2:55)
- [x] Happy heart bubble (~3:11)
- [x] Tap-to-see-needs signs + hand tap demo (~3:22)
- [x] Needs panel (FED / AMUSED / CLEAN card) (~3:33)
- [x] Goal `CARE FOR THEM` + kit collapse (~3:37)
- [x] First mitosis in frame + signs (~3:45)
- [x] Accountability Yes/No modal + autosave (~4:00)
- [x] Free play to four + red X on HUD drops (~4:08)
- [x] Four-thronglet signs (~4:59)
- [x] Glitch bursts, kit/HUD hide, trapped / fear / help-them-out signs (~5:17)
- [x] Goal `HELP THEM ESCAPE`, camera reveal, rock pinch, escape (~5:38)
- [x] Wider world / zoom-pan signs (~5:50)
- [x] Post-tutorial grow goal — `goal_line()` → `GOALS.ACT1` “Multiplica a los tropeles.” (`GROW THRONGLET NUMBERS`)

### Visual / timing polish

- [c] Intro glitch flash shows pop `9999` / `FEED THE THRONGLET` world (ref still `1m15_85_…`)
- [x] Hand bob / scrub / pinch / tap / drag demos (`TutorialHand` + `Sprites-UITutorial/`)
- [x] Needs panel in/out — `_slide_need_card` (`NEED_CARD_T` / `NEED_SLIDE_T`, tuned to video 3:32–3:35)
- [x] Rock lift shadow vs `5m45_00_rock_lifted_with_shadow` — held rock leaves its shadow on the drop point
- [ ] Rock dust cloud vs `5m44_40_rock_grab_drop_dust` — no drop dust FX

---

## 2. Playthrough gaps still open

### HUD / tools / UX

- [x] Tutorial pointing hand (`TutorialHand`)
- [x] Sequential starter kit: apple → ball → sponge
- [x] Charge arc + green target outline — `PlacementOverlay` / charge ring; area tools + hammer/axe/pick/saw/grab
- [x] Green reach ellipse + in-range outlines — same overlay; sponge excluded on purpose (scrub, not radius tool); apple/ball are drops
- [x] `Learned discovery` window + moral-choice knowledge lines (`>> data == ♥…`) — `DiscoveryWindow` / `SimDiscoveries`; see [learned-discovery.md](learned-discovery.md)
- [x] Unlock parchment card `New Item!` (picture, text, `Continue` / `&&continue`) — `UnlockCard` (`scenes/hud/UnlockCard.tscn`), texts from `SYS.ITEMS`, `Constants.UNLOCK_CARD`
  - [x] Card order / copy table in video-gaps (APPLE TREE → … → MOP; cannon cancelled)
  - [x] BUG card uses `&&continue`, shows up stuck and glitched, then drops into the middle
- [x] Market parchment layout (`MarketPanel` / offer rows; cart + orange select on building)
- [x] Console object drawings (ball / apple / thronglet / ore panels) for some talks — `StoryPanel` (`scenes/hud/StoryPanel.tscn`): thronglet clip, props over its head, ▸ chains, scenes; cues in the talk trees (`panel`); see [story-panels.md](story-panels.md)
- [x] Floating `+N` gem prize text on factory cycles — `PrizeBadge` (`scenes/hud/PrizeBadge.tscn`), wood plank + gem icon. Its `show` animation follows the playthrough (Mk I `+50` near 67:29.7, Mark II `+500` near 80:29.9, frame by frame): fixed in place, no scale; fades in over ~0.10 s, holds ~0.50 s, fades out over ~0.08 s (~0.7 s total); the gem starts white and returns to its colour over ~0.25 s
- [x] Factory pay by ore grade — `FACTORY_ORE_PAY` 10 / 50 / 150 / 500 (basic / super / mega / ultra) on a Mk I, ×`FACTORY2_PAY_MULT` 10 on a Mark II (video: `+50` green Mk I, `+500` green Mark II, `+1500` gold Mark II); the pile, the haul and loose ore show their grade
- [~] Credits — settings page exists (`settings_credits`); missing green-on-black roll + team/localization list

### Already done (do not reopen)

- [x] Opening DOS boot, settings/CRT, framed tutorial, `?` counter, player name
- [x] Anim atlas + tiered situation selection + cinematic beats (not full Unity SEQ player)
- [x] Needs card, save floppy, level box, want-bubbles, FULL/capacity marks, factory pile/wedges
- [x] Market order known; cart icon; orange select; blue/red price badge

---

## 3. Progression / catalog vs refs

| Id | In catalog | Notes |
| -- | ---------- | ----- |
| apple / ball / sponge | [x] | Tutorial sequential unlock |
| bathtub / apple_tree / roundabout | [x] | |
| hammer / axe | [x] | |
| pickaxe / mine / dwelling / factory | [x] | Market path |
| chainsaw / grabber / mop | [x] | |
| theatre / flower / sculpture | [x] | |
| factory2 / mine2 / fancy | [x] | |
| bug / swarm | [x] | |
| orbital cannon | [c] | Cancelled for Infinite |
| endgame uplink / void / captcha / report | [c] | Cancelled |

- [x] Unlock-card presentation for gifts and market buys (`Constants.UNLOCK_CARD`)
- [x] Infinite cost multipliers intentional — `costMultiplier` / `baseGemCost` in `ProgressionCatalog` + `ProgressionManager.placement_cost`

---

## 4. Assets quarry (summary)

Copy into `resources/` only when needed. Never load `references/` at runtime.

**Tickable per-file board:** [`ASSETS_INVENTORY.md`](ASSETS_INVENTORY.md) (anims, audio, video, FX, buildings).

| Family | Ref | Copied / packed | Selected in play |
| ------ | --: | --------------: | ---------------: |
| Throng anim strips | 110 | 99 in `ThrongClips` | 72 (+ eggs) |
| Audio | 372 | 339 in `resources/audio/` | all 339 banked (`_fill_loose_clips`); 33 ref-only |
| Video | 9 | 8 `.ogv` (+ logo) | SEQ 1–8 in video library; ConsoleText still ref-only |
| FX sheets | 25 | cropped to `sprites/world/fx` | soap/splash/fire/glitch/shadow in; dust still open |
| Buildings | — | PNGs in `structures/` | listed in assets inventory |

| Asset family | Status |
| ------------ | ------ |
| Thronglets + DirtTex / UI Tutorial / Console / Icons | [x] |
| Structures + props (used set) | [x] |
| FX soap/splash/fire/glitch/shadow | [x] — rock dust still [ ] |
| CAPTCHA / Maw / Act3 / portal | [c] |
| Venice splash → boot/title | [x] |
| Fonts (VT323, Calistoga, Perfect DOS VGA 437) | [x] — VT323 is the original pixel face for goals, needs, counters, gems, market title/description/price, unlock body and Continue, signs, Yes/No, captions, game-over body, title buttons, kit prices, and console/speech. Perfect DOS VGA 437 is the original DOS face for boot, settings, and the video library. Calistoga stays on unlock title, market item names, game-over title, and building names, without antialiasing. Goal, needs, counters, gems, market title, Yes/No, boot, settings, captions, unlock card, market names and kit prices use the sizes measured on the original frames |
| `SEQ_*` Unity timelines → simplified `cinematic_seq` | [~] — beats/holds ship; full Unity SEQ player [c] |
| Theatre body masks / `Rotund` | [ ] packed, unwired — theatre guests hide indoors; Rotund open if post-feed wanted — [`ASSETS_INVENTORY.md`](ASSETS_INVENTORY.md) |

---

## 5. Out of scope (keep marked `[c]`)

- [c] Netflix / shop / SHARE / recorder channel label / this playthrough’s island layout
- [c] English dialogue book (project stays Spanish)
- [c] Mailbox + UK Network News banner
- [c] OverflowException Game Over, world-replacing glitch, NEW DATA DECRYPTED report, captcha, THRONG.PACKAGE panel
- [c] Orbital cannon, uplink void arc, trivia wall, network-log hack bit, last-gift ending films
- [c] Personality result card / credits as endgame (settings credits page still wanted in §2)

---

## 6. How to use

1. Features / gaps: tick here (`INVENTORY.md`).
2. Individual assets (clip, wav, video, FX): tick [`ASSETS_INVENTORY.md`](ASSETS_INVENTORY.md).
3. If you cancel something, set `[c]` and one-line why. `[ ]` and `[~]` also need one-line why. Packed-but-unused with intent to wire → `[ ]`, not `[~]`.
4. Frame evidence stays in `video-gaps.md` / intro-tutorial README.
5. Animation situation mismatches: `thronglet-animations.md`, then tick the asset board.
