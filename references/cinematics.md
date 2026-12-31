# Cinematics: this game vs the original

Register of staged talks and clip scenes. The original is the playthrough in [video-gaps.md](video-gaps.md) and [video-src/thronglets_playthrough.mp4](video-src/thronglets_playthrough.mp4). Times below are that run. This game keeps the Spanish trees.

A **cinematic** here is a talk with its own step list in `CinematicTalkSteps`, or a clip sequence in `ThrongCinematics.SEQUENCES`. The picture-panel thronglet follows the talk's `clip` steps. Line `panel` cues still set the props, scene, layout and whether the living thronglet is shown.

Play reads `Constants.BEATS` and `CinematicTalkSteps`. Frame folders: [hello-console/](video-frames/hello-console/), [intro-tutorial/](video-frames/intro-tutorial/), [talks/](video-frames/talks/), [story-panels/](video-frames/story-panels/). Panel pictures: [story-panels.md](story-panels.md). The story we tell, and the later acts after playstyle, are in [docs/story.md](../docs/story.md).

## Story talk cinematics in this game

Seventeen staged scenes. Each has its own steps. Story order after the tutorial.

| Event | Tree | Staging | When it appears here | Original | What it is for |
| --- | --- | --- | --- | --- | --- |
| `story_hello` | `CH01_S03_010HELLO` | Wood frame, 5 thronglets, glitch, console | 40 s after the hammer unlocks. Closing it grants the axe. | 11:19–12:24, after the hammer | First console contact. `ERROR 0B`, `printf("hola??")`, they ask for help and say the creator left the bug. |
| `what_is_care` | `CH01_S06_WHATISLOVE` | Wood frame, 1 thronglet, wood sign | First tree chopped, then 40 s | 15:42–16:55 | They ask what care and love are. The player defines concern, love, or survival. |
| `monolith_appear` | — | Wood frame, 8 thronglets, no console | Peak 40 after care | 19:07–19:21 | They gather while the stone rises. The frame closes, then the goal is touch the monolith. |
| `story_monolith` | `CH01_S06_010MLTH1` | Wood frame, 5 in a row | After the player touches the tier-1 monolith and the bug unlocks | 20:04–20:53 | They found a hidden help from the creator and ask the player to look. |
| `story_bug_hint` | `CH01_S06_015HINT` | Wood frame, 5 | 150 s after the bug unlocks, if the bug is still unused | Reminder. This playthrough used the bug at once, so it did not open. | They have the bug; use it. |
| `story_no_lumber` | `CH01_S07_020NOLUMBE` | Wood frame, 5 | 300 s after the bug unlocks, if the bug is still unused | Reminder. Same as above. | A corpse is lost; a bone remains. Use the bug. |
| `story_careful` | `CH01_S07_040CAREFUL` | Wood frame, 5 | 450 s after the bug unlocks, if the bug is still unused | Reminder. Same as above. | The player named death, then refused the bug; stick to wood. |
| `unlock_market` | `CH02_SEE_103MARKET` | Wood frame on the market, no thronglet | After the player places the market (part two starts at peak 40, 60 s wait, no collect talk) | 37:13–37:33 | The market turns energy into new items. Click the building to see the next item and its gem cost. |
| `story_mine_placed` | `CH02_SEE_120MINE2` | Wood frame on the mine, no thronglet | First mine placed in part two | 40:08–40:16, wood frame zooms to the mine, console text | An operating mine. |
| `story_dwelling_placed` | `CH02_SEE_102DWELL` | Picture panel; talk, then dwelling, gem with ↓, then talk | First dwelling placed in part two | 43:42–44:05, thronglet alone, then dwelling, gem with ↓, then thronglet alone | Dwellings feed and clean. Buildings cost gems. |
| `learn_self` | `CH02_S03_010INT1` | Picture panel; portrait and Tuckersoft on the creator lines | 30 s after the first factory | 47:10–48:40 | They ask if the player has questions. Learn, creator, Tuckersoft. |
| `story_flower` | `CH02_SEE_200FLOWER` | Picture panel; stump ring around the thronglet | 40 trees chopped, then 180 s. Closing it grants the flower. | 59:10–60:23 | The land looks different. They offer a useless cosmetic. |
| `story_statue` | `CH02_SEE_500STATUE` | Picture panel; theatre, then log and bone | 60 s after the trees beat. Closing it grants the chosen sculpture. | 62:08–63:20 | They enjoy the theatres, then want a less fleeting art. Wood or bones? |
| `story_statue_done` | `CH02_SEE_501COMPLET` | Picture panel; statue | First sculpture finished. Skip after 600 s. | 65:33–66:18 | Do you enjoy our sculpture? |
| `story_assess` | `CH02_S03_020INT2` | Picture panel | 180 s after the statue-done beat | 71:04–72:20 | They processed the earlier talk. Every creator instruction points at one solution. Accurate assessment? |
| `story_process` | `CH02_SEE_400PROCESS` | Picture panel; close-up, then dead thronglets around the living one | A corpse and a factory, then 60 s | 73:46–74:28 | Factories can take the remains of the dead. Enable that? |
| `story_playstyle` | `CH02_020PLAYSTY` | Picture panel | After process: the power beat waits 180 s with no talk, then this waits 180 s | 84:38–85:22 | What motivates your builds: form, or function? |

Reminders fire only while their beat is waiting. Using the bug on time skips `story_bug_hint`, `story_no_lumber`, and `story_careful`. After 600 s without using the bug, the bones beat passes.

## Original story talks this game does not open

| Original | Tree | Original when | Staging in the original | What it said / was for | Here |
| --- | --- | --- | --- | --- | --- |
| Bones | `CH01_S07_010BONES` | 21:04–21:50, first bug use | Wood frame | Wood is too slow; use the skull. They exist to serve the creator. | Cancelled. The first bug use opens no talk. |
| First bug | `CH02_FIRSTBUGUS` | Touching the tier-1 monolith | Wood frame | Free the energy in thronglets as you see fit. | Cancelled. Touching the monolith opens the bug card, then `story_monolith`. |
| Collect | `CH01_S08_020COLLECT` | 31:22–32:10, on the bridge | Wood frame, bridge and cube | They understand what to do; they must change format and grow. | Cancelled. No bridge. Peak 40 opens part two with no talk. |
| Econ | `CH02_SEE_100ECON` | 33:00–35:36 | Picture panel: thronglet, RAM bars, gem, hammer ▸ ore, dwelling | Quest progressed. RAM, gems as energy, break rocks, gem count is the new goal. | Cancelled. Part two starts with the market. |
| Power | `CH02_S02_010MINE` | 74:40–76:16, grey mountain in the wood frame | Wood frame close-up of the mountain, then console | Celebrate progress. Queries keep returning the word power; help refine it. | Cancelled. No `power_mountain`. The power beat waits, then playstyle. |
| Trees | `CH02_SEE_201TREES` | 61:02–61:48, first decoration placed | Picture panel | They liked making something with no use, asked about art, and offered an ornamental apple tree. | Cancelled. No ornamental tree. The trees beat waits for the first decoration, then the statue talk. |
| INT3 | `CH02_S03_030INT3` | Never in this playthrough | — | Another questions talk. | Cancelled. No beat opens it. |
| Bones layer | `CH02_SEE_600BONES` | 51:45–54:02, after the swarm unlock talk in the main playthrough | Picture panel: bones, black world, ghost | A bone layer under the mountains. Explore? | Cancelled. Swarm unlock opens `ITEM_SUPERBUGUN` only. |

## Original panel talks this game opens with a step list from the tree

The original staged these in the picture panel. Here they open on that panel. Each has its own `CinematicTalkSteps` list: a `clip` step before every living line, matching the thronglet clip in the playthrough strip for that line. LAB ESCENA Pasos edits those clips. `→ .gd` writes the list into that talk's function. 

| Event | Tree | When it appears here | Original | What it is for | Panel here |
| --- | --- | --- | --- | --- | --- |
| `unlock_mine` | `CH02_SEE_114ORE` | Buying the mine | 39:20–39:34, four ores under the thronglet | Extract energy from below; place the mine on a seam. | Yes: ores one by one, then stay |
| `neglect` | `CH02_SEE_700DEATH` | A thronglet dies of neglect | 41:33–43:15, corpse in blood, then a living thronglet beside it, then the living one alone | What is death? Grief, or a natural process that ends in being remembered. | Yes: corpse alone, then corpse and living, then living alone |
| `unlock_factory` | `CH02_SEE_107FACTORY` | Buying the factory | 46:08 Talk alone; 46:11 factory over InAwe; 46:16 close-up Sad | Factories turn ore into gems. | Yes: Talk, factory InAwe, close-up Sad |
| `story_factory_placed` | `CH02_SEE_108FACTORY` | First factory placed in part two | 46:28–46:52, thronglet alone, then dwelling, mine and factory with cycle arrows, console hidden, then the last line | Energy loop complete; keep extracting. | Yes: thronglet alone, then dwelling, mine and factory with cycle arrows |
| `unlock_swarm` | `ITEM_SUPERBUGUN` | Swarm unlock (3 bug uses in part two) | 51:38–51:44, Talk then Happy; card after the talk | A more efficient tool: the bug now covers a radius. | Yes: Talk, Talk, Talk, Happy |
| `story_theatre` | `CH02_SEE_113THEATRE` | First theatre placed in part two | 62:09. In the original this line opens the statue talk. | They enjoy the theatres. The theatre building sits over the thronglet. | Yes: theatre over Happy |
| `unlock_grabber` | `CH02_SEE_119GRAB` | 12 trees chopped | 44:27 area, resources piling up | A tool that picks many things at once. | Yes: Talk, Happy, InAwe, Sad, Shrug, Talk |
| `unlock_mop` | `CH02_SEE_116MOP` | Pollution grants the mop | 60:21 card; 60:30 line | Clean toxic waste in a radius. | Yes: Happy, then Talk |
| `goo` | `CH02_SEE_115POLLUTE` | First goo, with the mop grant | After factories spill waste | The land is hurt. This is pollution. | Yes: goo, then mop |
| `unlock_factory2` | `ITEM_FACTORY2UN` | Buying Factory Mark II | 72:40–72:52, clip changes, no props | Processing upgrades. | Yes: Talk, side face, Talk, Talk, Talk |
| `unlock_pickaxe` | `CH02_SEE_105PICKAXE` | Buying the pickaxe | 37:40–37:53, pick, then four radius arrows | Rock breaking is slow; the pickaxe hits a radius. | Yes: pick, then radius arrows one by one |
| `tool` | `CH01_S07_030CARELES` | Killing with a tool after promising care | After a careless kill | You said one thing and used the tool. | Early colony gaze |
| `work_life` | `CH02_SEE_300WORKLIF` | 3 houses standing | Part two | Tune time spent in dwellings vs work. | Yes: dwelling |

Unlock cards (`New Item!`) are a separate HUD card, not a talk cinematic. Buying a dwelling, chainsaw, theatre, Mine Mark II or fancy dwelling opens only that card.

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
| Story talk cinematics with their own steps | 16 hand-timed, plus the other picture-panel talks | Those 16, plus bones, collect, econ, power |
| Other talks the original staged | Picture panel with clip steps from the tree | Mine, death, factory, swarm, theatre, … |
| Clip sequences in play | Hatch, 6 tutorial ids, unlock celebrate | Tutorial frame scenes, hatch, celebrate |
| Cancelled story talks | bones, collect, econ, power | — |
| Out of scope after playstyle | Not opened | TNT through the ending |
