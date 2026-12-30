# Learned discoveries

What the colony learns from the player, how the reference shows it, and what this game does with it.

## Decisions

- **The window is the line, not a title.** The reference never shows a window titled `Learned discovery`. At 93:30 the window was typing `Learned discovery trumps destruction` and the frame caught it after two words. Every discovery is one short line typed into a small dark window.
- **The aug burst is built, the values are not.** In the reference every discovery opens with a `~\bin\.shell\aug XXX` prompt and a burst of small windows full of that code, one of the six values of the `NEW DATA DECRYPTED` report. That report is cancelled here, so nothing is counted, but the burst is drawn as part of the opening. Each catalog entry names its code (`aug`).
- **No acts, no bridge, no gift, no ending.** Discoveries tied to them are not used.

## Sources

- **Main playthrough:** the same video as [video-gaps.md](video-gaps.md), scanned at 720p, 2 fps.
- **Eight more playthroughs**, the same as [speech-bubbles.md](speech-bubbles.md), scanned at 480p, 2 fps: `l7msuTWJUa4`, `j1WKbPOioZ8`, `lPA6CWhyr_E`, `PsPEFAVLX4Y`, `n9Ud_mqFox0`, `XuhKl2vjhIg`, `nOVLqLxWhaQ`, `9DMgfWcxj68`.
- **Method:**
  - A detector looked for a dark box with a bright border in the top half of the screen.
  - Every hit was read with OCR, and hits close in time were grouped into one event.
  - Frames 30, 15 and 6 s before each event of the main playthrough were opened to find what caused it.
- **Limits:** no audio. OCR misses some events, so this is not a full count.
- **Strings:** the lines are `SYS.EMAUGS` in `data/dialogue/lines.json` (Spanish). As with the passive lines, the extraction stripped the glyphs and the player's name: `'>> data ==  hace '` was `>> data == ♥ makes ♥`.

Crops are in [video-frames/discoveries/](video-frames/discoveries/), named by time (`dMMM-SS`).

## How it looks

| Crop                                                                         | What it shows                                                          |
| ---------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| [d015-40](video-frames/discoveries/d015-40_starve_death.png)                 | `>> data == Thronglet starve [glyph] death`, red                       |
| [d016-59](video-frames/discoveries/d016-59_heart_makes_heart.png)            | `>> data == ♥ makes ♥`, yellow                                         |
| [d024-36](video-frames/discoveries/d024-36_200_thronglets.png)               | `>> data == >=200 thronglets`, cyan                                    |
| [d025-55](video-frames/discoveries/d025-55_50_die.png)                       | `>> data == >=50 Thronglets die`, cyan                                 |
| [d047-33](video-frames/discoveries/d047-33_aug_cre.png)                      | The window open and still empty                                        |
| [d047-37](video-frames/discoveries/d047-37_player_inquisitive.png)           | `Learned TapGameplay is inquisitive`, yellow                           |
| [d063-52](video-frames/discoveries/d063-52_perish_pollution.png)             | `Learned it is acceptable for Thronglets to perish via pollution`, red |
| [d091-12](video-frames/discoveries/d091-12_space_seeding.png)                | `Learned space is for seeding`, cyan                                   |
| [d093-28](video-frames/discoveries/d093-28_aug_inq.png)                      | The `aug INQ` window over the factory                                  |
| [d093-32](video-frames/discoveries/d093-32_discovery_trumps_destruction.png) | `Learned discovery trumps destruction`, cyan                           |

- **Place:** top right, left of the menu button, at the height of the task banner. About a quarter of the screen wide.
- **Box:** the reference's own sprites from `Sprites-ConsoleUI`, all white and tinted with the window colour:
  - fill: `ScreenNoise`, near-black with dark red streaks;
  - border: `SimpleBorder9Slice`, a plain line;
  - bottom left: `dialogueUI_UI_border_A_sprite_white` (square) and `dialogueUI_UI_border_B_sprite_white` (strip);
  - bottom right: `dialogueUI_UI_border_H_sprite_white` (strip) and the same square.
  - One sprite pixel is half a screen pixel at 720p: the border is 2 px and the square about 11 px.
- **Text:** the pixel font, in a lighter shade of the border colour. Up to three lines.
- **Colour:** the window and the aug burst take the colour of the value code:
  - `VOL` red: starving, the deadly tools, pollution;
  - `CRE` yellow: `♥ makes ♥`, `is inquisitive`, flowers, decorations;
  - `INQ` cyan: `>=200 thronglets`, `>=50 Thronglets die`, `chop many trees`, rubbish into the void, death remembered, expansion, `space is for seeding`, `discovery trumps destruction`;
  - `CAR` pink: `want to help`;
  - `EFF` white: `accurate self image`;
  - `PRO` purple on the personality card. A PRO discovery window was not captured in the main playthrough.
- **Motion,** from 60 fps strips of the main playthrough:

| Strip                                                             | Step |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [burst](video-frames/discoveries/strip091-07_open_burst.jpg)      | A one-line console window opens just under where the discovery will rest, at its full width, and types `> ~\bin\.shell\aug INQ` at ~60 characters per second. Then four small windows open around it, ~0.1 s apart, each fading in over a frame or two, filled with the code in rows (3×4 under the prompt, 3×1 above it, 2×6 on the left, 4×3 on the right). Everything takes the discovery's colour. |
| [drop](video-frames/discoveries/strip016-55_open_drop.jpg)        | ~0.1 s after the last small window, the empty discovery window drops in from above the top of the screen over them, ~0.35 s, slowing down evenly to a stop. No overshoot, no scaling.                                                                                                                                                                                                                  |
| [first ping](video-frames/discoveries/strip078-13_first_ping.jpg) | ~0.2–0.3 s after it lands, the whole burst vanishes at once and a magenta outline appears on the border and grows out from it (about 7 px sideways, 4 px up and down on the HUD), fading out in ~0.12 s.                                                                                                                                                                                               |
| [rings](video-frames/discoveries/strip078-14_done_rings.jpg)      | ~0.6 s after the ping the line types at about 40 characters per second. ~0.1 s after the last one, several outlines ring out from the border, from its colour to red, over ~0.4 s; the bottom glyphs dim meanwhile.                                                                                                                                                                                    |
| [close](video-frames/discoveries/strip063-54_close_slide.jpg)     | About 5 s after the last character, it slides back up off the top of the screen, slow at first and then fast, ~0.45 s. The text stays; it is not erased.                                                                                                                                                                                                                                               |

- **Codes seen** before main-playthrough discoveries: `CAR` before `want to help` (12:08); `VOL` before starving (15:34), the deadly tools (54:49) and pollution (63:46); `CRE` before `♥ makes ♥` (16:55), `is inquisitive` (47:30), flowers (59:50) and `decorations are nice` (78:12); `INQ` before `>=200 thronglets` (24:33), `chop many trees` (27:05), `>=50 die` (25:52), death remembered (43:13), rubbish into the void (50:51), expansion (65:14), `space is for seeding` (91:07) and `discovery trumps destruction` (93:27); `EFF` before `accurate self image` (72:06). The codes of the other entries are inferred from what the line is about.
- **One at a time.** No two discovery windows were seen at once.
- **The game keeps going:** the window shows over the world, and also while the console is open (93:30).

## Two kinds of line

- **`>> data == …`** in the early colony, up to ~30 min: broken, code-like lines, some with glyphs and the player's name in brackets (`>> data == [Boss] like apples`).
- **`Learned …`** in part two, from ~34 min: full sentences (`Learned rest is for the weak`).

The Spanish strings keep the same split: `>> data == …` and `Aprendió que …` / `El Tropel aprendió que …`.

## What causes them

Times are the first sighting. `main` is the main playthrough; the others are the first four letters of the video id. Causes seen in the main playthrough come from its frames before the event. The others are read from the line itself and the recap line that followed it in the original extract (`… y un % de los sujetos …`), so they are inferences.

| Line (EN)                                                         | Row | Seen                                   | Cause                                                                  | In game                 | Why not                                                                                                                     |
| ----------------------------------------------------------------- | --- | -------------------------------------- | ---------------------------------------------------------------------- | ----------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `>> data == [name] want to help`                                  | 0     | main 12:08                             | Agreeing to help in the hello talk (`CH01_S03_010HELLO`)               | ✅ `wants_help`         | –                                                                                                                           |
| `>> data == ♥ makes ♥`                                            | 36  | main 16:57                             | Answer to the love talk (`CH01_S06_WHATISLOVE`)                        | ✅ `love_makes_love`    | –                                                                                                                           |
| `>> data == ♥ is currency && calculation`                         | 37  | `9DMg` 14:28, `l7ms` 14:42             | Other answer to the love talk                                          | ✅ `love_transaction`   | –                                                                                                                           |
| `>> data == Thronglet starve → death`                             | 28  | `l7ms` 17:18, `PsPE` 18:36, main 15:40 | A thronglet dies of hunger (sign `Oh no! A Thronglet died of hunger`)  | ✅ `starve`             | –                                                                                                                           |
| `>> data == life is precious`                                     | 2     | `9DMg` 17:16, `lPA6` 17:59             | Answer after a thronglet dies                                          | ✅ `life_precious`      | –                                                                                                                           |
| `>> data == progress is priority`                                 | 3     | `nOVL` 15:36, `PsPE` 19:45             | Other answer after a thronglet dies                                    | ✅ `progress_priority`  | –                                                                                                                           |
| `>> data == [name] is unsure`                                     | 1     | `lPA6` 10:40                           | Hesitating to help at first                                            | ✅ `unsure`             | –                                                                                                                           |
| `>> data == [name] changes course`                                | 4     | `lPA6` 18:34                           | Changing an earlier answer                                             | ✅ `changes_course`     | –                                                                                                                           |
| `>> data == [name] like hammer`                                   | 34  | `PsPE` 15:45                           | Using the hammer a lot                                                 | ✅ `likes_hammer`       | –                                                                                                                           |
| `>> data == kill many dirty Thronglets??`                         | 33  | `PsPE` 22:14                           | Defleshing mostly dirty or dead thronglets             | ✅ `dirty_kills`        | –                                                                                                                           |
| `>> data == >=200 thronglets`                                     | 12   | main 24:36                             | Population reaches 200                                                 | ✅ `population_many`    | –                                                                                                                           |
| `>> data == >=50 Thronglets die`                                  | 5     | `XuhK` 22:08, main 25:55               | 50 deaths                                                              | ✅ `deaths_many`        | –                                                                                                                           |
| `>> data == chop many trees`                                      | 23  | main 27:09                             | Most trees chopped                                                     | ✅ `trees_chopped_many` | –                                                                                                                           |
| `>> data == trapped Thronglet`                                    | 38  | `PsPE` 29:04                           | Penning thronglets in                                                  | ✅ `trapped`            | –                                                                                                                           |
| `Learned death is about how you are remembered`                   | 31  | `lPA6` 34:07, main 43:13               | Answer to the death talk                                               | ✅ `death_remembered`   | –                                                                                                                           |
| `Learned death is difficult for humans`                           | 32  | `nOVL` 35:00                           | Other answer to the death talk                                         | ✅ `death_complicated`  | –                                                                                                                           |
| `Learned [name] is inquisitive`                                   | 20  | `lPA6` 39:41, main 47:37               | Asking them questions (`CH02_S03_010INT1`, "Tell me about yourselves") | ✅ `player_curious`     | –                                                                                                                           |
| `Learned rubbish can be thrown into space`                        | 18   | `9DMg` 37:21, main 50:51               | Throwing something into the void                                       | ✅ `rubbish_void`       | –                                                                                                                           |
| `Went on a strange and wonderful journey`                         | 24  | main ~50:00                            | After the bones in the mine                                            | ✅ `strange_journey`    | –                                                                                                                           |
| `Learned rest is for the weak`                                    | 13   | `nOVL` 43:58, `PsPE` 51:11             | Less time in dwellings (`CH02_SEE_300WORKLIF`)                         | ✅ `rest_is_weak`       | –                                                                                                                           |
| `Learned a balance of leisure and work is desirable`              | 42  | `XuhK` 60:03                           | Keeping dwelling time                                                  | ✅ `work_balance`       | –                                                                                                                           |
| `Learned flowers are pretty`                                      | –   | `nOVL` 43:25, main 59:50               | Taking the flower                                                      | ❌                      | The flower talk (`CH02_SEE_200FLOWER`) is not wired to any event yet.                                                       |
| `Learned trees are beautiful`                                     | 17   | main 61:51                             | Taking the ornamental apple tree                                       | ✅ `trees_beautiful`    | –                                                                                                                           |
| `Learned it is acceptable for Thronglets to perish via pollution` | 44  | `lPA6` 51:27, main 63:48               | Thronglets die of pollution                                            | ✅ `pollution_death`    | –                                                                                                                           |
| `Learned [name] allowed many structures to become polluted`       | 8    | `PsPE` 58:13, `j1WK` 83:15             | Many polluted buildings                                                | ✅ `polluted_many`      | –                                                                                                                           |
| `Learned to churn corpses`                                        | 14   | `nOVL` 51:08, `PsPE` 64:01             | Corpses go into the factory                                            | ✅ `churn_corpses`      | –                                                                                                                           |
| `Learned to sculpt from Thronglet ivory`                          | 16   | `PsPE` 57:10                           | Bone sculpture finished                                                | ✅ `sculpt_ivory`       | –                                                                                                                           |
| `Learned wood is an elegant material`                             | 15   | `XuhK` 95:34                           | Wood sculpture finished                                                | ✅ `wood_elegant`       | –                                                                                                                           |
| `Learned decorations are nice`                                    | 22  | `PsPE` 56:14, main 78:14               | Many decorations                                                       | ✅ `decorations_many`   | –                                                                                                                           |
| `Learned expansion is essential`                                  | 9    | `lPA6` 64:00, main 65:20               | Building on all the land                                               | ✅ `expansion`          | –                                                                                                                           |
| `Learned [name] has an accurate self image`                       | –   | `nOVL` 47:27, main 72:09               | Agreeing with their read of the player                                 | ❌                      | The talk that reads the player back (`CH02_S03_020INT2`) is not wired.                                                      |
| `Learned [name] has a fallacious self image`                      | –   | `PsPE` 62:47                           | Disagreeing with it                                                    | ❌                      | The talk that reads the player back (`CH02_S03_020INT2`) is not wired.                                                      |
| `Learned power cannot be taken, it is a gift`                     | –   | `lPA6` 61:04                           | Answer to the power talk                                               | ❌                      | The power talk is not in this game.                                                                                         |
| `Learned power comes with responsibilities over land`             | –   | `n9Ud` 66:49                           | Other answer to the power talk                                         | ❌                      | The power talk is not in this game.                                                                                         |
| `Learned that power is attractive, to be sought`                  | –   | `9DMg` 68:23, `l7ms` 81:49             | Other answer to the power talk                                         | ❌                      | The power talk is not in this game.                                                                                         |
| `Learned function is greater than form`                           | –    | `PsPE` 74:26, main 85:14               | Form or function: "Function!"                                          | ❌                      | The form or function talk (`CH02_020PLAYSTY`) is not wired.                                                                 |
| `Learned form is greater than function`                           | –    | `j1WK` 92:27                           | Form or function: form                                                 | ❌                      | The form or function talk (`CH02_020PLAYSTY`) is not wired.                                                                 |
| `Learned space is for seeding`                                    | –    | main 91:09                             | Space is interesting                                                   | ❌                      | The space talks (`CH02_SEE_121ORBITAL`, `CH02_S05_020ABYSSAL`) are not wired; the orbital cannon is cancelled.              |
| `Learned [name] abhors a vacuum`                                  | –    | `j1WK` 99:06                           | Space is not interesting                                               | ❌                      | The space talks (`CH02_SEE_121ORBITAL`, `CH02_S05_020ABYSSAL`) are not wired; the orbital cannon is cancelled.              |
| `Learned discovery trumps destruction`                            | –    | `j1WK` 101:39, main 93:32              | Answer before the bomb talk                                            | ❌                      | The talk before the bomb belongs to the nuke, which this game does not have.                                                |
| `Learned that new tools can be deadly`                            | 43  | main 54:52                             | A new tool kills thronglets                                            | ✅ `tools_deadly`       | –                                                                                                                           |
| `Learned landscape exists to be exploited`                        | 39  | `PsPE` 53:51                           | Exploiting all visible resources                       | ✅ `land_exploited`     | –                                                                                                                           |
| `Learned all rocks must yield to our needs`                       | 40  | `PsPE` 54:04, `lPA6` 94:06             | Breaking every rock with visible ore                   | ✅ `rocks_yield`        | –                                                                                                                           |
| `Learned explosions can be recreational`                          | –   | `lPA6` 93:01                           | Several TNT blasts for no reason but fun               | ❌                      | This game has no TNT.                                                                                                       |
| `Learned to prioritise fixing environmental harms`                | 41  | `PsPE` 72:49, `n9Ud` 65:07             | Washing dirty thronglets often                         | ✅ `env_repair`         | –                                                                                                                           |
| `>> data == [Boss] like apples`                                   | 6     | `n9Ud` 54:25, `j1WK` 107:50            | Many apples                                                            | ✅ `likes_apples`       | –                                                                                                                           |

A `–` in the row column means the English line has no Spanish row in `lines.json`. Row numbers are the current `SYS.EMAUGS` indices.

**In game:** ✅ with its `DiscoveryCatalog` id when this game teaches it, ❌ when it does not yet (31 of 45). Most ❌ lines need a talk, a counter or a building this game does not have yet (see [Open questions](#open-questions)).

Integrated, but never seen in the nine playthroughs (other rows of `SYS.EMAUGS`, picked to complete the deaths and the talks):

| Line (ES) | Row | Cause in this game | In game |
| --------- | --- | ------------------ | ------- |
| `>> data == un tropel morir en vacío` | 29 | A thronglet falls into the void | ✅ `void` |
| `>> data == un tropel morir por roca` | 26 | A dropped rock crushes a thronglet | ✅ `rock_kill` |
| `>> data == un tropel morir por hacha` | 25 | The axe kills a thronglet | ✅ `axe_kill` |
| `>> data == tropel - carne = energía` | 27 | The bug defleshes a living thronglet | ✅ `deflesh` |
| `>> data == la gente es ♥` | 35 | Answer to the love talk | ✅ `people_are_love` |
| `El Tropel aprendió que siempre vale dar cuidados` | 10 | Answer to the love talk | ✅ `care_always` |
| `>> data point == La vida de los tropeles es prescindible` | 11 | Answer after a tool kill or to the death talk | ✅ `life_expendable` |
| `Aprendió que el sujeto prioriza la salud y el bienestar` | 30 | Keeping dwelling time (`CH02_SEE_300WORKLIF`) | ✅ `health_first` |
| `Aprendió que {name} es descortés` | 21 | Rude answer to the questions talk | ✅ `player_rude` |
| `>> data == a {name} le gustan las pelotas` | 7 | Dropping many balls | ✅ `likes_balls` |
| `>> data == los tropeles murieron de todas las formas posibles` | 19 | Every death discovery learned | ✅ `all_deaths` |

What the frames show:

- **Choices teach.** Most discoveries come seconds after the player picks an answer in a talk.
- **Acts teach too:** a death, a tool kill, throwing into the void, building on all the land.
- **Each is learned once.** No line was seen twice in one playthrough.
- **Different runs learn different things.** Each playthrough shows the lines of its own answers.

## In this game

**Data:**

- `Constants.ENTRIES` (`scripts/data/constants.gd`): id → `SYS.EMAUGS` row and aug code. The window and the aug burst use that code's colour.
- The 45 rows used are cleaned in `lines.json`: no extraction quotes, glyphs as `{heart}`, the player's name as `{name}`.
- A talk choice names its discovery with a `"learn"` key next to `moral`. It is learned when the choice is taken, also mid-talk.

**Causes:**

- **Deaths:** starving (`starve`), dropped into the void (`void`), crushed by a rock (`rock_kill`), axe (`axe_kill`), the bug (`deflesh`). Only starving is seen in the reference; the other lines are `>> data == un tropel morir por …` rows that never showed in nine runs.
- **Milestones** (`SimDiscoveries.check_milestones`, with the other milestones): 50 deaths, 200 at the peak, 40 trees chopped. Every few checks, a slower scan: 5 polluted buildings standing at once (`polluted_many`), and buildings covering 40% of the open ground in the revealed chunks (`expansion`).
- **Counted acts** (`SimDiscoveries.count`, `Constants.COUNTED`, saved as `discovery_counts`): 50 apples dropped (`likes_apples`), 25 balls (`likes_balls`), 80 hammer swings (`likes_hammer`), 10 flowers or sculptures placed (`decorations_many`). The reference shows these lines but not the counts; the numbers are ours.
- **Neglect next to goo:** a thronglet dying of neglect within 24 px of goo also teaches `pollution_death` (goo drains fed, so a pollution death is a neglect death).
- **Every way to die:** learning all six death discoveries teaches `all_deaths`.
- **Penned:** the penned check behind the rock thought bubble teaches `trapped` the first time it finds a thronglet that cannot walk a full clear run in any direction.
- **More counted acts:** 20 washes (`env_repair`), 10 dirty (clean below the seek level) or dead thronglets defleshed (`dirty_kills`).
- **Resources** (with the slower scan): breaking every standing ore rock, after at least one (`rocks_yield`); trees chopped plus ore rocks broken reaching 80% of those plus the ones standing, from 30 taken (`land_exploited`).
- **First tool kill:** a rock, axe or deflesh kill also teaches `tools_deadly`.
- **Answers** (`SimDiscoveries.answered`, from `SimDialogue.choose`): an answer whose moral weight has the other sign from the last weighted one teaches `changes_course`; an answer taken 25 s or more after its choices appeared teaches `unsure`.
- **Talk answers we picked:** the reference shows the lines but not which answer gives them. Work and rest, "keep it the same" → `work_balance` (with `health_first` on the next step); apple tree, "¡Claro!" when they offer the tree → `trees_beautiful`; bones, "explore the haunted mine? sure!" → `strange_journey`.
- **Void:** a rock thrown into the void (`rubbish_void`).
- **Talks:**
  - hello (`CH01_S03_010HELLO`): `{name} quiere ayudar` when they agree to help;
  - care and love (`CH01_S06_WHATISLOVE`): `♥ hace ♥`, `♥ es moneda && cálculos`, `la gente es ♥`, `siempre vale dar cuidados`;
  - after a tool kill (`CH01_S07_030CARELES`): `la vida es valiosa`, `el progreso es la prioridad`, `la vida de los tropeles es prescindible`;
  - death (`CH02_SEE_700DEATH`): remembered, complicated, expendable;
  - work and rest (`CH02_SEE_300WORKLIF`): `el descanso es para los débiles`, `prioriza la salud y el bienestar`;
  - questions (`CH02_S03_010INT1`): `{name} tiene mucha curiosidad`, `{name} es descortés`;
  - burning corpses (`confirm_burn`): `moler cadáveres`.

**Rules:**

- learned once per run; saved in the slot (`learned`), cleared on a new run;
- none in sandbox;
- while the tutorial hides the HUD, the window waits and shows them afterwards;
- a talk wood frame hides the play HUD, and the discovery window still shows over it;
- `{name}` is the player's name, or `el sujeto` before the colony has one.

**Window** (`DiscoveryWindow`, `scenes/hud/DiscoveryWindow.tscn` driven by `scripts/presentation/hud/discovery_window.gd`). Layout, sprites, fills and font sizes are in the scene; move `Dock` to move the window and its burst together. Each burst window keeps its code grid and opening delay as node metadata (`cols`, `rows`, `delay`). Inks and timings are exports on the scene root:

- top right, under the task banner, 164 px wide on the 640×360 HUD;
- types the aug prompt (60 characters per second) and opens the four code windows, drops in from above the screen (0.35 s, ease-out), stays empty 0.3 s, removes the burst and pings magenta, waits 0.6 s, types at 40 characters per second, rings three outlines from its colour to red, holds 4.8 s after the last character, slides back up (0.45 s, ease-in);
- the untyped rest of the line is laid out but transparent, so the box keeps its size and wrapping while it types;
- glyphs are the bark glyphs (`WorldMarks.bark_icon`); fill, border and bottom glyphs are the reference sprites above, copied to `resources/ui/atlas/Sprites-ConsoleUI/` and drawn at a quarter of their size;
- the pop-up sound `sfx_quietPopUp_musicGlitch` when it opens, the console line sound when typing starts.

## Checks

- `tools/probes/probe_discoveries.gd` checks that:
  - every entry has a cleaned row with known tokens;
  - every `"learn"` key in a tree names an entry;
  - a discovery is learned and queued once, with the name filled in, and never in sandbox;
  - starving, the death milestone and a care-talk choice each teach theirs;
  - learned discoveries survive a save and load.
- `--shot-discovery` captures the window holding a red line and a yellow line with glyphs (`shots/discovery_harm.png`, `discovery_glyph.png`), then a sheet of one whole cyan discovery from drop-in to slide-out (`shots/discovery_strip.png`), to set beside the reference strips. It then plays the hello cinematic, agrees to help, and captures the pink line `>> data == Ana quiere ayudar` over the wood frame (`shots/discovery_hello.png`).

## Open questions

- **More causes:** the lines that need a talk (flowers, self image, form or function, space, the bomb) wait for those talks to be wired ([story-panels.md](story-panels.md)). `{name} decidió dejar parte de la tierra sin construir` needs an end-of-part moment to be judged at.
- **Thresholds and answers:** every count, share and wait above, and the talk answers picked for `work_balance`, `trees_beautiful` and `strange_journey`, are guesses to tune in play.
- **Aug codes:** only the codes listed above were seen; the rest are guesses.
