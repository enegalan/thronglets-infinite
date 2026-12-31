# Story panels

How the reference stages its talks after the early colony, and what this game needs to stage its own. Definition for [#122](https://github.com/enegalan/thronglets-infinite/issues/122). The full register of cinematics vs the original is [cinematics.md](cinematics.md).

## Decisions

- **No acts, no bridge, no gift, no ending.** Scenes that only exist for them are listed as out of scope.
- **The wood frame stays for the early colony.** In the reference every talk before ~33 min plays in the wood frame, with the console under it. Most part-two talks play in the picture panel. The market talk boxes the market in a wood frame with no thronglet. The first mine placed boxes the mine the same way, zooms to it, and types the line in the console.

## Sources

- **Main playthrough**, the same as [video-gaps.md](video-gaps.md), scanned at 2 fps for the panel's green border.
- Each time the picture changed, a frame was kept and the console text under it read with OCR: 88 frames between 32:58 and 107:31.
- **Limits:** OCR on the console is rough, so some talks are named by their words, not their table.

Crops are in [video-frames/story-panels/](video-frames/story-panels/), named by time (`pMMM-SS`).

## What the panel is

- **Place:** top left, above the console. About 43% of the screen wide and half of it high. The console log sits under it, and the answer buttons on its right.
- **Frame:** the console frame: green rules, the animated corner glyphs and the faint green circuit lines on the sides.
- **Inside:** dark green-black, with a few slow white specks, like dust or stars.
- **Opening:** a yellow-white horizontal line in the middle, then the picture ([p037-37](video-frames/story-panels/p037-37_open_line.jpg)).
- **The world goes on** around it, not darkened. The only fully black stretch is the bones scene (53:30).

## What it shows

Almost always one thronglet in the middle, playing its own clip: idle, talking, happy, sad. Around it, small pictures of what the line is about. The pictures change with the line, not with the answers.

Kinds of picture:

- **One thronglet:** the default ([p033-00](video-frames/story-panels/p033-00_welcome.jpg)).
- **A close-up:** the same thronglet drawn about twice as big, for a strong line ([p088-21](video-frames/story-panels/p088-21_close_up.jpg)). The factory buy close-up is 46:18, after the factory icon on 46:12–46:15.
- **An object over its head:** a gem, a ball, a dwelling, a statue, a bomb ([p034-24](video-frames/story-panels/p034-24_gem.jpg), [p034-59](video-frames/story-panels/p034-59_ball.jpg), [p065-38](video-frames/story-panels/p065-38_statue.jpg)).
- **A chain with ▸ arrows,** built one item at a time: hammer ▸ rock ▸ ore ▸ gem ([p034-53](video-frames/story-panels/p034-53_hammer_rock_ore_gem.jpg)).
- **A mark on an object:** a red ↓ beside a gem when gems are spent ([p043-56](video-frames/story-panels/p043-56_gem_down.jpg)), a red ✕ on a tool ([p044-27](video-frames/story-panels/p044-27_axe_cross.jpg)), cycle arrows around the dwelling, mine and factory on the first factory placed talk ([p046-41](video-frames/story-panels/p046-41_replace_building.jpg)).
- **A scene:** a dead thronglet in blood beside a live one ([p041-33](video-frames/story-panels/p041-33_dead_blood.jpg)); stumps around it ([p059-21](video-frames/story-panels/p059-21_stumps.jpg)); a log and a bone for "wood or bones?" ([p062-43](video-frames/story-panels/p062-43_log_bone.jpg)); dead thronglets around a sad living one ([p074-03](video-frames/story-panels/p074-03_flying_swarm.jpg)).
- **Animated groups:** green bars rising like memory ([p034-05](video-frames/story-panels/p034-05_ram_bars.jpg)).
- **Glitch:** the screen GlitchOverlay tears the picture, with grey and pink slices ([p092-10](video-frames/story-panels/p092-10_glitch.jpg)).
- **Full pictures:** the creator's pixel portrait and the `TUCKERSOFT` logo ([p047-53](video-frames/story-panels/p047-53_portrait.jpg), [p047-58](video-frames/story-panels/p047-58_tuckersoft.jpg)).

## Scenes in order

| Time | Picture | Console (EN) | Table | In this game |
| ---- | ------- | ------------ | ----- | ------------ |
| 32:58 | `NEW DATA DECRYPTED` | – | – | Cancelled |
| 33:00 | Thronglet | `Welcome, TapGameplay` / `Our quest has now progressed` | `CH02_SEE_100ECON` | Cancelled |
| 34:05 | Thronglet, green bars | `Our software was designed to operate in an environment sustained by 2MB of random access memory` | `CH02_SEE_100ECON` | Cancelled |
| 34:24 | Gem over it | `Energy will be represented by this <<GEM>> symbol` | `CH02_SEE_100ECON` | Cancelled |
| 34:49 | Hammer ▸ rock ▸ ore ▸ gem | `Please break rocks. With the hammer. This will produce <<ORE>>` | `CH02_SEE_100ECON` | Cancelled |
| 34:59 | Ball, apple on the left; thronglet on the right | `… entertainment and sanitation` | `CH02_SEE_100ECON` | Cancelled |
| 35:12 | Dwelling | `Apples, roundabouts, sponge; got it.` | `CH02_SEE_100ECON` | Cancelled |
| 35:23 | Gem | `Here, our focus is on gem count.` | `CH02_SEE_100ECON` | Cancelled |
| 35:36 | Hammer ▸ ore | `We are excited to take this next leap into the unknown beside you` | `CH02_SEE_100ECON` | Cancelled |
| 39:20 | Thronglet; a row of the four ores under it (red, green, yellow, purple), one at a time | `Our next research project allows us to extract energy from below the land` | `CH02_SEE_114ORE` | `unlock_mine` |
| 41:33 | Dead thronglet in blood | `Death is a natural process…` | `CH02_SEE_700DEATH` | `neglect` |
| 43:47 | Thronglet | `Well done, you placed a Dwelling` | `CH02_SEE_102DWELL` | `story_dwelling_placed`, first dwelling placed |
| 43:51 | Dwelling | `Dwellings serve a dual purpose` | `CH02_SEE_102DWELL` | `story_dwelling_placed`, first dwelling placed |
| 43:56 | Gem with red ↓ | `our gem count decreased; it requires energy to erect buildings` | `CH02_SEE_102DWELL` | `story_dwelling_placed`, first dwelling placed |
| 44:01 | Thronglet | `We look forward to discovering further erections with you` | `CH02_SEE_102DWELL` | `story_dwelling_placed`, first dwelling placed |
| 44:27 | Tool with red ✕ | – | – | – |
| 46:12 | Factory over Talk | `As factories refine ore into gems automatically` | `CH02_SEE_107FACTORY` | `unlock_factory` |
| 46:18 | Close-up Happy | `We're feeling quite clever about this` | `CH02_SEE_107FACTORY` | `unlock_factory` |
| 46:28 | Thronglet | `Thank you, TapGameplay` / energy loop / keep exploiting / greater understanding | `CH02_SEE_108FACTORY` | `story_factory_placed`, first factory placed |
| 46:41 | Dwelling, then mine and factory with cycle arrows; console hidden | – | `CH02_SEE_108FACTORY` | `story_factory_placed`, first factory placed |
| 46:47 | Thronglet | `We anticipate with eagerness our next steps.` | `CH02_SEE_108FACTORY` | `story_factory_placed`, first factory placed |
| 47:12 | Thronglet | `Do you have any questions for us?` | `CH02_S03_010INT1` | `learn_self`, beat `questions` (first factory) |
| 47:53 | The creator's portrait | `This software was authored by "Colin Ritman"` | `CH02_S03_010INT1` | `learn_self`, beat `questions` (first factory) |
| 47:58 | `TUCKERSOFT` | `This software was produced by a company called Tuckersoft` | `CH02_S03_010INT1` | `learn_self`, beat `questions` (first factory) |
| 51:40 | Thronglet | `We have identified the need for a more efficient tool.` | `ITEM_SUPERBUGUN` | `unlock_swarm` |
| 51:43 | Thronglet, Happy | `You may now enjoy mass defleshing.` | `ITEM_SUPERBUGUN` | `unlock_swarm` |
| 51:45 | Thronglet | `we have made a discovery… a failed civilisation` | `CH02_SEE_600BONES` | Cancelled. Not the swarm unlock. |
| 53:30 | Ghostly thronglet, world black | `flickering in and out of existence…` | `CH02_SEE_600BONES` | Cancelled |
| 54:02 | Thronglet | `print( Hello World )` / `grandfather paradox` | `CH02_SEE_600BONES` | Cancelled |
| 59:13 | Stumps around the thronglet, then a bone | `We have noticed that this land has swiftly become quite different` | `CH02_SEE_200FLOWER` | `story_flower` (40 trees chopped); unlocks the flower |
| 60:09 | Thronglet; wooden frame of the flower field slides off | – | `CH02_SEE_200FLOWER` | `story_flower` (40 trees chopped); unlocks the flower |
| 61:05 | Thronglet | `We hope you are enjoying the cosmetic…` / `an apple tree that drops no fruit?` | `CH02_SEE_201TREES` | Cancelled |
| 62:09 | Theatre building over the thronglet | `We enjoy our theatres very much` | `CH02_SEE_500STATUE` | `story_theatre` (first theatre) and the opening of `story_statue` |
| 62:43 | Log and bone | `From which material should we construct our installation? Wood or bones?` | `CH02_SEE_500STATUE` | `story_statue`; unlocks the sculpture |
| 65:38 | Statue | `Do you enjoy our sculpture` | `CH02_SEE_501COMPLET` | `story_statue_done` (first sculpture finished) |
| 71:07 | Thronglet | `Do you feel this is an accurate assessment of your behaviour?` | `CH02_S03_020INT2` | `story_assess` |
| 73:51 | Close-up | `We have had an epiphany… factories… the remains of the deceased` | `CH02_SEE_400PROCESS` | `story_process` (a corpse and a factory) |
| 74:03 | Dead thronglets around a sad living one | `The remains of the deceased` | `CH02_SEE_400PROCESS` | `story_process` (a corpse and a factory) |
| 84:42 | Thronglet | `What motivates your choices?` / form or function | `CH02_020PLAYSTY` | `story_playstyle` |
| 87:43 | Bomb | `We have anticipated…` | `CH02_S04_010TNT` | Out of scope: this game has no TNT or nuke |
| 88:21 | Close-up | `Ineffective!` / `Did we break it?` | `CH02_S05_010EXPLOSI` | Out of scope: this game has no TNT or nuke |
| 89:24 | Thronglet | Space and the cannon | `CH02_SEE_121ORBITAL`, `CH02_S05_020ABYSSAL` | Out of scope: the cannon and the push into space |
| 92:10 | Glitch bars | `Well, fancy that` | `CH02_S06_010OPPENHE` | Out of scope: this game has no TNT or nuke |
| 94:00 | Thronglet | `Give us progress, or give us death.` | `CH02_S06_030HINT2` | Out of scope: this game has no TNT or nuke |
| 103:03 | Street video | `What is a traffic light?` | `ACT3_S032_AUTOMATED` | Out of scope (captcha) |
| 107:31 | Wall of trivia windows | – | – | Cancelled |

## Wired in this game

The talks above now play in order through `SimStory` and `Constants.BEATS` (see DEVELOPMENT.md, "Story after the tutorial"). The early colony waits for the bathtub, apple tree, roundabout and hammer, with no story talk in between. Then, 40 s after the hammer, `story_hello` (`CH01_S03_010HELLO`) opens with the wood-frame cinematic and grants the axe, `what_is_care` waits 40 s after the first tree (reference 15:44), the tier-1 monolith rises in a wood-frame cinematic with no console, touching it unlocks the bug, then `story_monolith` (`CH01_S06_010MLTH1`) opens, then the reminders `story_bug_hint` (`CH01_S06_015HINT`), `CH01_S07_020NOLUMBE` and `CH01_S07_040CAREFUL` while the bug stays unused, and no bones talk, then peak 40 opens part two with no talk. Part two asks to place the market, then opens `unlock_market`. Part two then follows the table above, skips `story_trees` and `story_power`, and ends with `story_playstyle` (`CH02_020PLAYSTY`). The trees were rebuilt from the console OCR of the main playthrough (6:00–107:40).

- **Not in any table:** the 13:14 bridge talk, the 18:35 "♥ is slow / will query" talk and the 21:01 "choose faster with 💀 or continue slow" talk have no Spanish rows. `CH01_S07_010BONES` stands in for the last one.
- **Out of scope:** the bridge lines, the gift glyph (written `{bug}`), the orbital cannon lines in `CH02_S05_020ABYSSAL`, the 86:22 reward promise (`CH02_SEE_118ENCOURA`) and the 94:55 "we must update, come back" talk (`CH02_S07_010SUCCESS`), which lead to the gift and the ending; everything about the TNT, the explosions and the nuke (`CH02_S04_*`, `CH02_S05_*`, `CH02_S06_*`, `CH02_ITEM_NUKEUNLOCK`, the networking component in the mountain, the push into space), which this game does not have; `CH01_S08_020COLLECT` (`story_collect`), since the original collect plays on the bridge; `CH01_S07_010BONES` (`story_bones`); `CH02_SEE_100ECON` (`story_econ`); `CH02_SEE_201TREES` (`story_trees`); `CH02_S02_010MINE` (`story_power`); and `CH02_SEE_600BONES`, the bones-layer talk the original queued after the swarm unlock.
- **Picked by us:** the conditions and waits of the beats; the answers the reference player never picked lead where they fit best.
- **Tables the reference uses elsewhere than their names say:** the 74:45 power talk is `CH02_S02_010MINE` (`story_power`); the 72:39 talk is `ITEM_FACTORY2UN` (`unlock_factory2`); the 51:38 talk is `ITEM_SUPERBUGUN` (`unlock_swarm`); `CH02_SEE_108FACTORY` plays on the first factory (`story_factory_placed`); `CH02_SEE_120MINE2` on the first mine (`story_mine_placed`) `CH02_S03_030INT3` never plays.
- **The panel** is built for part two (`StoryPanel` above the console when `sim.part_two`). Early colony still uses the wood frame. Parity: full-partida refs in [video-frames/story-panels/ingame/](video-frames/story-panels/ingame/), panel strips in [video-frames/story-panels/strips/](video-frames/story-panels/strips/), game shots in `shots/story-panels/` via `--shot-story-panel` (full viewport).

## Built in this game

**1. The panel instead of the wood frame (part two).** `scenes/hud/StoryPanel.tscn` + `scripts/presentation/hud/story_panel.gd`. Part-two talks skip the wood `FocusViewport`; the world stays visible. Open/close uses a horizontal line wipe.

**2. A picture for each line.** Optional `panel` on tree lines:

```json
{"who": "them", "text": "...", "panel": {"clip": "ThrongA_Talk", "props": ["gem"], "chain": false, "mark": ""}}
```

- `clip`: thronglet clip from `ThrongClips`. During a talk scene the panel follows the current Pasos `clip` step; this cue seeds that step. `close` doubles its size.
- `props`: icon names (`gem`, `hammer`, `apple`, `ore`, `ore_super`, `ore_mega`, `ore_ultra`, `mine`, `factory`, `grab`, `mop`, `pick`, `saw`, …) in a row over its head. `statue` draws the finished wood Y or the finished bone Y to match the sculpture that was chosen or built.
- `layout`: `side` puts the props on the left and the thronglet on the right; `below` puts the props in a row under the thronglet; `radius` keeps the props over the head and shows the four radius arrows. The spots are the `Stage/Layouts` and `Stage/Radius` nodes of `StoryPanel.tscn`.
- `ox` / `oy`: pixel nudge of the props and the radius arrows on that line.
- `chain`: props appear one by one with ▸ arrows.
- `one_by_one`: props appear one by one, without arrows. On a `radius` line the four arrows appear one by one.
- `mark`: `down` / `cross` / `swap` on the last prop.
- `scene`: `ram_bars`, `corpses`, `glitch`, `bones_dark`, `dead_blood`, `stumps`, `log_bone`, `portrait`, `tuckersoft`, `factory_cycle`.
- `live`: `false` hides the living thronglet. `corpse`: `true` keeps the dead thronglet and blood under another scene.
- `dead_blood` draws `Stage/Corpse` and `Stage/Blood` from `StoryPanel.tscn`.
- `theatre` draws `Stage/Theatre`, the theatre building, over the thronglet.
- A line with no `panel` keeps the last picture (`DialogueBook.panel_of`).

**3. Full pictures:** `resources/ui/console/colin_ritman.png` and `tuckersoft.png` (cropped from the Unity Misc atlas).

**4. Talks:** wired through `SimStory` (see [Wired in this game](#wired-in-this-game)).

## Parity

| Reference | Game |
| --------- | ---- |
| [strips/](video-frames/story-panels/strips/) (`tools/story_panel_strips.sh`) | `shots/story-panels/` (`--shot-story-panel`) |

## Open questions

- **Whether early-colony talks** should also move to the panel later, or keep the wood frame for good.
- **The creator's portrait** and the logo: whether this game shows them at all.
- **Dark stretches:** how long the black world lasts in the bones talk; the sampling only catches one frame of it.
