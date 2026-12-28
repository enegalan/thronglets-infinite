# Cinematics: this game vs the original

Register of staged talks and clip scenes. The original is the playthrough in [video-gaps.md](video-gaps.md) and [video-src/thronglets_playthrough.mp4](video-src/thronglets_playthrough.mp4). Times below are that run. This game keeps the Spanish trees.

A **cinematic** here is a talk with its own step list in `CinematicTalkSteps`, or a clip sequence in `ThrongCinematics.SEQUENCES`. A part-two talk can still open the picture panel from line `panel` cues without those steps.

Play reads `Constants.BEATS` and `CinematicTalkSteps`. Frame folders: [hello-console/](video-frames/hello-console/), [intro-tutorial/](video-frames/intro-tutorial/), [talks/](video-frames/talks/), [story-panels/](video-frames/story-panels/). Panel pictures: [story-panels.md](story-panels.md). The story we tell, and the later acts after playstyle, are in [docs/story.md](../docs/story.md).

## Story talk cinematics in this game

Fifteen talks. Each has its own steps. Story order after the tutorial.

| Event | Tree | Staging | When it appears here | Original | What it is for |
| --- | --- | --- | --- | --- | --- |
| `story_hello` | `CH01_S03_010HELLO` | Wood frame, 5 thronglets, glitch, console | 40 s after the hammer unlocks. Closing it grants the axe. | 11:19–11:44, after the hammer | First console contact. `ERROR 0B`, `printf("hola??")`, they ask for help and say the creator left the bug. |
| `what_is_care` | `CH01_S06_WHATISLOVE` | Wood frame, 1 thronglet, wood sign | First tree chopped, then 40 s | 15:42–16:55 | They ask what care and love are. The player defines concern, love, or survival. |
| `story_monolith` | `CH01_S06_010MLTH1` | Wood frame, 5 in a row | Tier-1 monolith appears (peak 40, after care) | 20:04–20:53 | They found a hidden help from the creator and ask the player to look. |
| `story_bug_hint` | `CH01_S06_015HINT` | Wood frame, 5 | 150 s after the bug unlocks, if the bug is still unused | Reminder. This playthrough used the bug at once, so it did not open. | They have the bug; use it. |
| `story_no_lumber` | `CH01_S07_020NOLUMBE` | Wood frame, 5 | 300 s after the bug unlocks, if the bug is still unused | Reminder. Same as above. | A corpse is lost; a bone remains. Use the bug. |
| `story_careful` | `CH01_S07_040CAREFUL` | Wood frame, 5 | 450 s after the bug unlocks, if the bug is still unused | Reminder. Same as above. | The player named death, then refused the bug; stick to wood. |
| `unlock_market` | `CH02_SEE_103MARKET` | Wood frame on the market, no thronglet | Part two starts (peak 40, 60 s wait, no collect talk) | 37:13–37:33 | The market turns energy into new items. Click the building to see the next item and its gem cost. |
| `learn_self` | `CH02_S03_010INT1` | Picture panel; portrait and Tuckersoft on the creator lines | 30 s after the first factory | 47:10–48:40 | They ask if the player has questions. Learn, creator, Tuckersoft. |
| `story_flower` | `CH02_SEE_200FLOWER` | Picture panel; stumps, then flower | 40 trees chopped, then 180 s. Closing it grants the flower. | 59:10–60:23 | The land looks different. They offer a useless cosmetic. |
| `story_trees` | `CH02_SEE_201TREES` | Picture panel | First decoration placed (flower or sculpture). Skip after 600 s with none. | 61:02–61:48 | They liked making something with no use, and ask about art. |
| `story_statue` | `CH02_SEE_500STATUE` | Picture panel; log and bone | 60 s after the trees beat. Closing it grants the chosen sculpture. | 62:37–63:20 | They want a less fleeting art. Wood or bones? |
| `story_statue_done` | `CH02_SEE_501COMPLET` | Picture panel; statue | First sculpture finished. Skip after 600 s. | 65:33–66:18 | Do you enjoy our sculpture? |
| `story_assess` | `CH02_S03_020INT2` | Picture panel | 180 s after the statue-done beat | 71:04–72:20 | They processed the earlier talk. Every creator instruction points at one solution. Accurate assessment? |
| `story_process` | `CH02_SEE_400PROCESS` | Picture panel; close-up, then flying swarm | A corpse and a factory, then 60 s | 73:46–74:28 | Factories can take the remains of the dead. Enable that? |
| `story_playstyle` | `CH02_020PLAYSTY` | Picture panel | After process: the power beat waits 180 s with no talk, then this waits 180 s | 84:38–85:22 | What motivates your builds: form, or function? |

Reminders fire only while their beat is waiting. Using the bug on time skips `story_bug_hint`, `story_no_lumber`, and `story_careful`. After 600 s without using the bug, the bones beat passes.

## Original story talks this game does not open

| Original | Tree | Original when | Staging in the original | What it said / was for | Here |
| --- | --- | --- | --- | --- | --- |
| Bones | `CH01_S07_010BONES` | 21:04–21:50, first bug use | Wood frame | Wood is too slow; use the skull. They exist to serve the creator. | Cancelled. The first bug use opens no talk. |
| Collect | `CH01_S08_020COLLECT` | 31:22–32:10, on the bridge | Wood frame, bridge and cube | They understand what to do; they must change format and grow. | Cancelled. No bridge. Peak 40 opens part two with no talk. |
| Econ | `CH02_SEE_100ECON` | 33:00–35:36 | Picture panel: thronglet, RAM bars, gem, hammer ▸ ore, dwelling | Quest progressed. RAM, gems as energy, break rocks, gem count is the new goal. | Cancelled. Part two starts with the market. |
| Power | `CH02_S02_010MINE` | 74:40–76:16, grey mountain in the wood frame | Wood frame close-up of the mountain, then console | Celebrate progress. Queries keep returning the word power; help refine it. | Cancelled. No `power_mountain`. The power beat waits, then playstyle. |
| INT3 | `CH02_S03_030INT3` | Never in this playthrough | — | Another questions talk. | Tree kept. No beat opens it. |

## Original panel talks this game opens without a step list

The original staged these in the picture panel. Here they still open (console, and the panel when the tree has `panel` cues). They have no `CinematicTalkSteps` list.

| Event | Tree | When it appears here | Original | What it is for | Panel here |
| --- | --- | --- | --- | --- | --- |
| `unlock_mine` | `CH02_SEE_114ORE` | Buying the mine | 39:20, four ores under the thronglet | Place mines on ore nodes. | Yes: ores one by one |
| `neglect` | `CH02_SEE_700DEATH` | A thronglet dies of neglect | 41:33, dead thronglet in blood | One of us no longer answers. What is care? | Yes: thronglet cue |
| `story_dwelling_placed` | `CH02_SEE_102DWELL` | First dwelling placed in part two | 43:51–43:56, dwelling, gem with ↓ | Dwellings feed and clean. Buildings cost gems. | Yes |
| `unlock_factory` | `CH02_SEE_107FACTORY` | Buying the factory | 46:15, close-up | Factories turn ore into gems. | Yes |
| `story_factory_placed` | `CH02_SEE_108FACTORY` | First factory placed in part two | First factory (`story-panels.md`) | Energy loop complete; keep extracting. | No line panels |
| `unlock_swarm` | `CH02_SEE_600BONES` | Swarm unlock (3 bug uses in part two) | 51:45–54:02, bones, black world, ghost | A bone layer under the mountains. Explore? | Yes |
| `story_mine_placed` | `CH02_SEE_120MINE2` | First mine placed in part two | First mine | An operating mine. | No line panels |
| `unlock_theatre` | `CH02_SEE_112THEATRE` | Buying the theatre | Theatre buy | More capacity, and they match our sophistication. | Yes |
| `story_theatre` | `CH02_SEE_113THEATRE` | First theatre placed in part two | 62:09. In the original this line opens the statue talk. | No more roundabouts; theatres for reflection. | Yes |
| `unlock_grabber` | `CH02_SEE_119GRAB` | 12 trees chopped | 44:27 area, resources piling up | A tool that picks many things at once. | No line panels |
| `unlock_mop` | `CH02_SEE_116MOP` | Pollution grants the mop | 60:21 card; 60:30 line | Clean toxic waste in a radius. | No line panels |
| `goo` | `CH02_SEE_115POLLUTE` | First goo, with the mop grant | After factories spill waste | The land is hurt. This is pollution. | No line panels |
| `unlock_factory2` | `ITEM_FACTORY2UN` | Buying Factory Mark II | 72:39 | Processing upgrades. | Lines from `lines.json`, no tree file |
| `unlock_pickaxe` | `CH02_SEE_105PICKAXE` | Buying the pickaxe | Market buy | `De nada.` | No line panels |
| `unlock_chainsaw` | `CH02_SEE_109CHAINSA` | Buying the chainsaw | Market buy | Clear a crowd of obstacles. | No line panels |
| `unlock_bug` | `CH02_FIRSTBUGUS` | Touching the tier-1 monolith | After the monolith | Free the energy in thronglets as you see fit. | Early colony: wood-frame gaze, no step list |
| `tool` | `CH01_S07_030CARELES` | Killing with a tool after promising care | After a careless kill | You said one thing and used the tool. | Early colony gaze |
| `work_life` | `CH02_SEE_300WORKLIF` | 3 houses standing | Part two | Tune time spent in dwellings vs work. | Tree session |

Unlock cards (`New Item!`) are a separate HUD card, not a talk cinematic.

## Clip sequences

| Id | When it appears | What it does | Original |
| --- | --- | --- | --- |
| `hatch_hop` | The first thronglet leaves the egg | Jump out of the shell | Tutorial hatch, ~1:24 |
| `tutorial_idle` | Intro signs after hatch | Idle, short walks, sing, hold | Tutorial wood frame, ~1:30 |
| `tutorial_ask` | Heart / play / clean asks | Blink, then puppy eyes | Tutorial bubbles |
| `tutorial_ask_play` | Play ask | Idle, kick rock, puppy eyes | Ball scene, ~2:22 |
| `tutorial_sad` | Food ask | Face left, then sad | Hungry sign, ~1:51 |
| `tutorial_happy` | After the first cares | Happy, eyes closed | ~3:11 |
| `tutorial_fear` | Trapped signs and the gate | Panic run toward an offset | ~5:30 |
| `unlock_celebrate` | An item is granted | Happy nod, then celebrate | Unlock cards |

Tutorial signs, the Yes/No panel, and mitosis live in `Constants.STEPS`. Detail: [intro-tutorial README](video-frames/intro-tutorial/README.md).

## Out of scope (original only)

These open after playstyle in the original and lead to TNT, the nuke, the cannon, the void, and the ending. This game has none of that.

| Original | Tree / table | Time | What it was for |
| --- | --- | --- | --- |
| Reward promise | `CH02_SEE_118ENCOURA` | 86:22 | Closer to the goal; a reward will be computed. |
| TNT | `CH02_S04_010TNT` | 87:43 | Blow the mountain. |
| Explosion | `CH02_S05_010EXPLOSI` | 88:21 | Ineffective. Did we break it? |
| Orbital / abyss | `CH02_SEE_121ORBITAL`, `CH02_S05_020ABYSSAL` | 89:24 | Cannon and the push into space. |
| Oppenheimer glitch | `CH02_S06_010OPPENHE` | 92:10 | Well, fancy that. |
| Progress or death | `CH02_S06_030HINT2` | 94:00 | Give us progress, or give us death. |
| Update, come back | `CH02_S07_010SUCCESS` | 94:55 | We must update. You must return. |
| Captcha / uplink / community | `ACT3_*` | 97:30–126:30 | Void, captcha, network, last gifts, credits. |

Also cancelled from the original, and not talks: `NEW DATA DECRYPTED` (31:30 and 96:00), the world-replacing glitch at 32:00, the trivia wall at 107:31.

## Counts

| Kind | This game | Original (through playstyle, plus the later acts) |
| --- | --- | --- |
| Story talk cinematics with their own steps | 15 | Those 15, plus bones, collect, econ, power |
| Other talks the original staged | Open as talks; some use the panel from line cues | Mine, death, dwelling, factory, swarm, theatre, … |
| Clip sequences in play | Hatch, 6 tutorial ids, unlock celebrate | Tutorial frame scenes, hatch, celebrate |
| Cancelled story talks | bones, collect, econ, power | — |
| Out of scope after playstyle | Not opened | TNT through the ending |
