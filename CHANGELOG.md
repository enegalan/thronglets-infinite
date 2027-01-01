# Changelog

## [Unreleased](https://github.com/enegalan/thronglets-infinite/compare/v4.8.5...HEAD)

### 2027-01-01

- The desktop window uses the thronglet app icon.
- The market talk wood frame paints the land around the stall wherever it stands, including ground that sits on a neighbouring chunk.
- Picture-panel talks such as the grabber unlock keep that panel even before part two, so the console no longer shows the editor hammer and radius arrows.
- Dragging a thronglet waits until the intro tutorial is over. Tapping still works once that tap is taught.
- The camera whoosh plays while WASD or a mouse drag actually moves the view.
- Wood signs play a slide clip when they rise and when they leave. The tutorial speech bubble plays its open clip, and tapping it plays the advance clip.
- The hello talk plays the talk-open clip only.
- Opening the dialogue console plays the code-layer sting and loop; closing it plays the exit sting.
- Field music sits under tool hits. Colony chatter plays quieter and less often, so chopping and mining stay audible.
- Pickaxe, chainsaw, grabber, and ore-pile holds keep charging while the pointer moves, so the hit clips play.
- Hammer, axe, pickaxe, and chainsaw play their hit clip when the strike sprite reaches the bottom.
- Hammer and pickaxe hit the drawn rock or stump sprite, so aiming at the prop starts the strike and plays the clip.
- Hammer and pickaxe only break the visible prop pixels, so empty space around a stump or rock no longer smashes a distant target outside the tool area.
- Leaving a talk restores the ambient of the current spot, and going to the title from a talk lets the title theme start.
- Pausing holds a queued tool strike until play resumes. Leaving to the title drops that strike.
- Zooming during a cutscene no longer brings field music back over the video.
- Playing a video while the dialogue console is open fades the code-layer loop, then restores it when the clip ends.
- The hammer shows its radius only while aiming at an ore pile. Taking it out no longer draws an area around rocks, stumps, or buildings.

### 2026-12-31

- Unused kit, market, glitch, talk, unlock, fire, camera, DOS and UI sounds now play at those moments.
  
- The wood dialogue frame plays its in and out clips when it opens and closes.
  
- Grabbing a rock plays a lift clip, and the rock plays a drop clip when it lands.
  
- Empty dirt masks are gone. Only thronglet frames that can look dirty keep a `_dirt.png`.
  
- The axe no longer leaves a mountain stump. Mountain, rubble and dirt tiles are gone; the pickaxe still breaks rocks, stumps and ore.
  
- Rare healing shrines no longer appear on the island.
  
- The jackhammer prop is gone.
  
- The swarm toolbar icon is the hive.
  
- Each tool keeps its world art, toolbar icon and bar animation in `sprites/world/tools/<tool>/`.
  
- Buildings draw only from `resources/structures/`, including when held, previewed or shown in the wood frame. Their toolbar icons live there too.
  
- Tapping a thronglet keeps the needs card on screen until that thronglet is no longer selected. The card hides while the tutorial hides the HUD, and again on the wipe screen.
  
- Tapping a selectable building keeps the sprite colors and only adds the orange outline. A selected thronglet uses that same orange outline.
  
- In the tutorial, tapping a thronglet still zooms and follows it once that tap is taught; leaving that focus returns the camera to the tutorial lock. Player zoom and pan stay blocked. Moving a rock waits until the escape step. The gate reveal keeps the camera on the rocks.
  
- The monolith rise cinematic finishes even when the gather dests sit across water.
  
- Saving and loading during a talk cinematic keeps the dest pose and the current step.
  
- The first factory talk waits for a tap on each line, and the cycle picture matches the dwelling, mine and factory corners.
  
- The first decoration no longer opens the trees talk.
  
- The first theatre talk: the building sits over a happy thronglet, and they say they enjoy the theatres.
  
- A picture-panel glitch uses the same screen overlay as the rest of the game.
  

### 2026-12-30

- The finished-sculpture talk shows the finished wood Y or the finished bone Y over the thronglet, matching the material chosen in the statue talk.
- The first mine talk boxes the mine in the wood frame, zooms to it, and types the line in the console.
- The flower talk shows: six flower stumps and the bone pile appear around the thronglet and stay for the whole talk.
- The first factory talk: the thronglet talks alone, then the dwelling, mine and factory appear with cycle arrows while the console hides, then the last line.
- The process talk shows dead thronglets around the living one: the first bodies appear together, then the rest fill in, and they stay through the question. The field appears without a glitch.
- The process-talk corpse field appears once, on the remains line. The bodies no longer hide and fill in a second time.
- Unlocking the swarm opens a picture-panel talk: a more efficient tool, radial effects, the bug now covering a radius, then mass defleshing.
- The monolith rise is a wood-frame gather with no console text.

### 2026-12-29

- VT323 letters use grayscale antialiasing and redraw at the window scale, so small sizes stay readable.
- Buying a dwelling, chainsaw, theatre, Mine Mark II or fancy dwelling opens only the new-item card. The pickaxe, mine, factory and Factory Mark II buys open the picture-panel talk.
- LAB ESCENA lists every unlock talk that has a tree, including the market buys, from the same tables play uses.
- The pickaxe talk shows the four radius arrows one by one. Dialog panel can change the panel layout, that reveal, and the prop position on each line.
- The first-dwelling talk is a cinematic in LAB ESCENA. Placing a house opens the picture-panel steps, and the dialog panel can change the thronglet clip, the props and the mark on each line.
- The first neglect death opens the original death talk on the picture panel: the corpse in blood, then a living thronglet beside it, then the living one alone. LAB ESCENA lists that talk, and the dialog panel can change the panel scene and whether the living thronglet is shown.
- The picture-panel thronglet keeps its feet. The crop no longer cuts the bottom of the sprite.
- Editing a dialogue line in LAB ESCENA no longer crashes when that line has no panel cue yet.
- Picture-panel talks have their own clip steps in LAB ESCENA.
- Thronglet clip steps on the story talks now follow the playthrough strips, including Talk, Happy, Sad, InAwe, Shrug, Think, the side-face talk, FreakOut and the possessed glow. The first mine and the act 3 maw lines stay without a thronglet.

### 2026-12-28

- Part-two side talks open the picture panel with the thronglet. Buying a dwelling, Mine Mark II or the fancy dwelling no longer plays as a bare console, and the letterbox no longer cuts the counters while the menu stays.
- The first-dwelling talk matches the original picture: the thronglet talks alone, then the dwelling appears, then the gem with a red down arrow, then the thronglet talks alone again. Each line waits for a tap.
- Part two asks to place the market before cracking rocks. The stall appears in the kit with the new-item badge, and leaves the tray once it is placed.
- The monolith glitches the screen as it rises. The five-thronglet talk waits until the player touches it and the bug unlocks.
- Talk cinematics keep the cast in place when the game saves. A save no longer lines them up somewhere else on the island.
- A talk cinematic starts on land that can hold its dests. The subject steps inland when the shore would put actors, ores or rocks off the island.
- Each apple bite restores part of hunger. One bite no longer fills the meter.
- After the bug unlocks, the colony asks to use it and says a bone makes room for more thronglets. The reminders no longer say that wood is not enough.
- The first monolith still rises when trees sit near its tile. The colony can reach the bug and grow the island again.
- Thronglets no longer play the mitosis animation when the island has no room for another thronglet.
- Buying something from the market closes its window.

### 2026-12-26

- Each story talk plays its own cinematic steps from the playthrough strips. The market talk boxes the market in a wood frame with no thronglet. The care talk walks one thronglet in, types the player name, and shows the wood sign. The questions talk shows the creator portrait and the Tuckersoft logo.
- The first bug use no longer opens the bones talk. Part two starts with the market talk. The bones and econ talks stay cancelled.
- The care talk waits until the first tree is chopped, then 40 s of play. It no longer opens as soon as the hello talk ends.
- Answering the last care question closes the wood-frame cinematic. The talk no longer stays open after the final reply.
- `>> data == {name} no se decide` waits until the answers have been on screen for 25 s. Time spent on the talk cinematic or its lines no longer counts.
- The trapped discovery waits until a thronglet cannot walk out. A gap by trees, rocks or the shore no longer teaches it.
- The save icon appears next to the menu button when the game saves.
- Totems and flowers are decoration only. A totem no longer raises fun.

### 2026-12-25

- Thronglets keep their sprite colours. Talk choices no longer rewrite colony rules or body tints.
- The white HUD lines for game events are gone: no toast for a new game, a failed place, an unlock, or a save.
- Settings uses the previous Perfect DOS face again.

### 2026-12-24

- Story panel chains use a white triangle sprite between props, matching the original picture.
- The in-game menu icon stays hidden during the boot animation and the title screen.
- Video captions stay inside the black contrast plate, including lines that break in two.
- DOS boot text uses Perfect DOS VGA 437 at its native 16 px size, so the letters stay even and sharp.
- Player-facing letters now use: VT323 for goals, needs, counters, gems, market title, descriptions and prices, unlock body and Continue, tutorial signs, Yes/No, captions, game-over body, title buttons, kit prices, pollution, prize badges, and building descriptions. Boot, settings, and the video library use Perfect DOS VGA 437. Calistoga stays on the unlock title, market item names, game-over title, and building names, rasterized without antialiasing like the original bitmap.
- Goal, needs, counter, gem, market title, Yes/No, boot, settings, caption, unlock title, unlock body, Continue, market item names and kit prices sizes have been tuned. Captions sit on a tight black plate, without the thick outline. The prize badge digits have no black shadow now.

### 2026-12-23

- Agreeing to help in the first talk teaches `>> data == {name} quiere ayudar`.
- The discovery window shows over the talk wood frame.
- The discovery window and its aug burst use the colour of the discovery's value code. The hello line `quiere ayudar` is pink.
- The kit item row draws one wood rim around the whole tray. Each icon sits in an inner slot without that rim.
- Kit tabs use the same wood rim: the open tab has a dark fill, the others a light fill. A tab with a new item shows the "!" badge.
- Kit tabs sit apart, and the open tab is taller than the others.
- Kit items line up from the start of the tray. The open tab uses the light frame and the others the dark frame.
- When the kit tray is wider than its items, the empty space is a dark well, as in the original.
- The kit tray stays open until the player closes it.
- Field birds chirp during play.
- Field music rotates at random among fieldwork and the two MegaFM beds.
- HUD text uses the same pixel font and nearest textures in the editor as in play.
- When every thronglet dies, a wipe card appears. ¡Ups! keeps the island and drops a new egg.

### 2026-12-11

- New intro tutorial ([#4](https://github.com/enegalan/thronglets-infinite/issues/4)):
  
  - **Egg:** it falls after a short glitch, shines and hatches with two taps.
  - **Wood frame:** it grows and shrinks around the thronglet, and the HUD hides while it is up.
  - **Care steps:** the thronglet asks with bubbles; the apple, ball and sponge unlock one by one with a "!" badge, and an animated hand shows how to drag them.
  - **Needs:** a tap shows the needs card, which slides out after a few seconds. The kit closes by itself after 8 s unused.
  - **First mitosis:** it plays as a scene inside the frame, followed by a Yes/No panel whose "No" dodges three times; "Yes" saves the game.
  - **Four thronglets:** signs, short glitches, and every thronglet looks scared once they see they are trapped.
  - **Escape:** the clearing is closed by trees and a gate of rocks. The camera pans to the gate, the hand pinches a rock, and moving one grows the island and lets the thronglets walk out in a few seconds.
  - **Camera:** it is locked during the tutorial and freed at the end.
  - **Name:** once the tutorial is over the console asks the player's name; it replaces the old first-thronglet talk.
  
- Talks and progression unlocks wait for the end of the tutorial.
  

### 2026-12-04

- Art pipeline removed: `resources/` is now the source of truth. `tools/make_art.py`, the throng strip/packing/homing/dirt scripts, `tools/art_source/` and `resources/sprites/throng_anims/` are gone. `references/` is only a quarry to copy files from by hand. `--shot-anims` builds its strips from the world cells.
- Unused audio, video, UI art and dead GDScript removed; `TitleBackdrop.tscn` references its PNGs instead of embedding them (37 MB → 8 KB). `godot -s` scripts no longer write to the player's saves.
- Thought bubbles take every glyph from `text_sprites_new.png`: thronglets on goo ask for the sponge (no more mop), and the egg bubble before mitosis is gone.
- The DEV bench prop palette shows the same icons as the in-game toolbar (HQ PNG when there is one).

### 2026-12-03

- Development features are separated from core: CLI test modes, the smoke/shot harness and debug spawn live behind `DevMode` (sim) and `DevClient` (Main) in `scripts/dev/`. The DEV bench button, Hitboxes toggle and F8 debug spawn are only available in debug builds. ([#74](https://github.com/enegalan/thronglets-infinite/issues/74))

### 2026-11-28

- Tapping a thronglet eases the camera zoom in (`CameraRig.SELECT_ZOOM`); deselecting eases back. Buildings stay focused without zoom and show an i-tooltip from `Sprites-Tooltip`. Speech bubbles and that card scale inversely with camera zoom. ([#30](https://github.com/enegalan/thronglets-infinite/issues/30))
- Buildings now display an information card on tap
- Goo probability has been decreased from 25% to 2.5%
- Tree spawn decreased

### 2026-11-27

- Worn paths use blob-aware tiles: thin trails stay on the 4-neighbor set, while solid patches (2x2, 2xN, 4x4, stepped stubs) pick fill corners, edges, T junctions, and interiors from the unused atlas tiles (including tile 9 / 14).

### 2026-11-26

- The colony simulation code is organized into clearer pieces so the game is easier to maintain and keep stable.
- Fixed a crash that could happen when closing or refreshing the dialogue console.

### 2026-11-25

- `Main.gd` presentation split by domain under `scripts/presentation/`; Main is the thin orchestrator.
- Eat body clip no longer sticks after the apple claim is lost: `ACT_EAT` is sticky only in bite range, the full AI path continues/clears chew via `_continue_eat`, and expired non-sticky acts clear even when `act_t` is already 0.
- Sponge scrub reads `stroke_min` / `stroke_cap` / `gain` / `radius` from `EffectTune` (defaults match the live gentle scrub).
- Building goo pollution is cached on the building and invalidated when goo tiles change, so draw/HUD no longer rescan footprints every frame.

### 2026-11-24

- Goo on a building footprint shuts houses, fancy houses, theatres, mines, and factories until it is mopped; those buildings also switch to active and goo sprite variants.
- Capacity marks now show occupancy for houses, fancy houses, and theatres plus mine stock, while factories keep their progress wedges. Full visit buildings read `LLENO`.
- World art is split into per-tile sprites and separate structure frames; the art tools and runtime drawing were updated to match, including the roundabout and flower strips. Prop draws can tint instances through the thronglet shader.
- Bath-exit sparkles now draw at 0.28 scale with a (9, 9) offset; wash sparkles use the same offset and sponge suds draw at 0.45 scale with a (7, 7) offset.
- Violent deaths (saw, TNT, nuke, axe splash) leave a blood pool under the corpse; neglect deaths do not. The bloody state is saved and restored.
- Flower buildings use updated art and animation offsets, can be placed from the sandbox terrain props, and factory pollution goo now spills on 25% of completed cycles instead of every cycle.
- Thronglets inside visit buildings do not show thought bubbles while hidden indoors.
- Kit building placement previews use the same loose Sprite2D frames as placed buildings, so flower and roundabout ghosts match what lands on the island.
- Factories now use a 4x4 footprint; statues and wood sculptures draw at 1.03 scale. The axe hint notes it can kill nearby multis.
- Added bench probes and shot modes for building goo, visit capacity, flower placement, no indoor barks, and corpse blood; video-gap notes record the verified building UI.

### 2026-11-23

- Dirty thronglets stay dirty while walking at default zoom: far-view LOD no longer zeroes the dirt factor (held already kept it). Missing dirt masks filled via `python3 tools/fill_throng_dirt.py`; check with `--shot-dirt`.
- Grabbing a thronglet no longer draws a giant walk sprite on top: FX (hand, bubbles, fire, …) were restored after the throng extras that had overwritten those atlas cells.
- Thronglet body clips share one foot baseline in the atlas (no more floating FreakOut / clipped walks); hop clips keep their air. Re-home with `python3 tools/home_throng_atlas.py`.
- Thronglet animations follow situation pools (idle / mood / peer talk-sing / console stare / possessed / celebrate / panic) with a tiered `_frame` selector; Unity panic, carry, mood-walk, puppy, and awe sheets are packed into the atlas and wired.
- Post-feed `Rotund` and eat→`Celebrate` cheer removed: playthrough frames show Happy stand after a bite, not a fat walk or cheer hop. Unlock celebrate is `sim.cinematic_seq.start("unlock_celebrate")`.
- `ACT_WASH` is no longer sticky after scrub ends (was looping `Happy` forever).
- Full situation wiring audit vs playthrough: `_begin_gaze` no longer forces `glitch_t` (POSSESSED was firing on every talk; inject frames stay Default). Dead `cheer_t` body path removed; Celebrate/Panic pools trimmed to live clips.
- Ball play no longer pops a giant thronglet: pack-extra clips (`Happy_Walk`, `FreakOut`, carry, …) were missing from `ThrongTune.SCALE` and drew at 1.0 instead of 0.4. Check with `--shot-ball` → `shots/ball_kick_scale.png`.
- Sponge wash: one bubble atlas cell (no stacked sheets); suds only on the thronglet under the sponge; prior targets clear when the sponge moves on; sparkles on release. Shot: `wash_scrub_vs_sparkle.png`.
- Thought-bubble barks pick a random `SingB`/`SingC`/`SingD`/`SingE` while free; the thronglet stands still for one full clip (bark life = frames/8fps).

### 2026-11-22

- Zooming out keeps performance steadier: distant thronglets and static props use lighter rendering paths, simulation ticks batch living agents and throttle compaction, and idle ground items skip unnecessary physics checks.
- Added performance bench and repro scripts for zoom-out, save, and pick/zoom scenarios.

### 2026-11-20

- Tapping a thronglet opens a HUD needs card instead of three bars over its head.

### 2026-11-19

- New eating system for apples: Thronglets can now bite into apples up to 3 times.
- The hand tool shows a single sprite in the kit and plays the pickup strip while dragging over something it can collect; idle drags stay on the first frame.
- Runtime animations follow their `AnimTune` entries: per-clip fps, frame scale, offset, and rotation now drive the hand, egg, bubbles and foam, splash and clean pops, fire, fumes, anomaly rays, biome features, and the roundabout instead of hardcoded timings.
- The progression milestone that required 100 gems now requires 20 gems.
- Island expansions are larger: early land-tier growth is doubled and later tiers expand to the chunk edge.
- Kit tab icons have been updated.
- Kit buildings now show their price with the correspondent icon.
- Removed remaining bridge remnants: bridge dialogues/trees and related lines, bridge audio and art/sprite assets, and leftover bridge code, probes, spec text, catalog/gaze references, and reference assets.

### 2026-11-18

- Dropped and thrown items now use a physics system: they arc, bounce, collide with obstacles and each other, can be thrown from the hand, and react to terrain edges and water instead of stopping instantly.
- Tool use shows an area-of-effect preview with dashed reach, target outlines, and clearer feedback for affected items, features, buildings, and thronglets.
- Mine footprints act as walkable ground pads, and item/thronglet drop handling is safer around blocked tiles, water, fog, and void edges.
- The axe tutorial unlock is gated on reaching a peak colony of six thronglets, and the hammer unlocks from cutting trees; sponge, mop, and swarm use consistent tuned interaction radii.
- Splash effects use tuned frame scales for the new item/water interactions.
- Thronglets leaving the bathtub sparkle on exit, monoliths rise vertically with an appearance cinematic, and occupied theatre, dwelling, and fancy-house windows switch to their active sprites.
- Bridge construction and bridge-driven island progression were removed. The starting island now grows into a larger single landmass over time, with progression, saves, and world logic updated for the bridge-free flow.

### 2026-11-17

- Thronglet pathing avoids getting stuck on building corners and blocked goals: they peel sideways around convex obstacles, stop camping at occupied tubs or full buildings, and resume seeking elsewhere until a spot is free.
- Thought bubbles no longer suggest a tub or roundabout while a thronglet is already using one, and ambient barks appear less often.
- Trees, rocks, and other placed features snap to the tile grid on spawn, load, and reindex to stay aligned with terrain.
- Save data remains compatible with the new pathing state.
- Water tiles animate by cycling frames over game time, and several visual timers (eggs, bubbles, plates, gaze glyphs) now follow paused game time instead of the real clock.
- Thronglet draw sorting uses their ground position so large animations such as mitosis no longer sort too far forward.
- Thronglets stay still while the mitosis animation plays (including the charge-up), so they no longer walk through the split.
- The development bench releases lab drags correctly on mouse release, and the FPS overlay applies when entering play or the bench.

### 2026-11-16

- Thronglets in the mitosis animation can no longer be interacted with: autonomous actions remain paused during `mito_t`, scrubbing and mopping skip them, and grabbing them is blocked until the animation ends (their thought bubble also closes when picked up).
- Dragged thronglets released on water or on blocked/construction tiles are displaced to a nearby safe spot instead of dying; releasing them outside the island (`TILE_VOID`/`TILE_FOG`) still kills them.
- Infinite progression is now driven by a decoupled catalog and manager: tool/building unlocks evaluate live metrics (population, total gems earned, pollution, deaths, trees cut) with systemic conditions instead of one-off narrative triggers.
- Improved tools replace their base versions in the HUD and active selection (hammer→pickaxe, axe→chainsaw, sponge→mop, bug→swarm), and repeatable buildings use exponentially scaled placement costs.
- Simulation telemetry tracks cumulative gems earned, deaths, and pollution state for progression; catalog-driven unlocks and progression hooks (narrative/world side effects) are centralized in the progression manager.
- The development bench includes a tiovivo lab for trying carousel layouts and ride timing. Its saved tuning is shared with the game so ride spacing, spin, and fun rates stay in step.
- Mines act as walkable pads. When a factory exists, miners take ore into their hands for delivery instead of dropping it on the ground, and mines no longer block movement.
- Clicking a thronglet selects it and keeps the camera following until you click elsewhere. Sponge scrubbing responds to movement over dirty thronglets, and expired ground items and some chop feedback no longer spawn extra poofs.
- Dropped thronglets avoid unsafe tiles (water, fog, void, or blocked land) by falling back to a nearby safe spot when possible.
- Presentation code was split into dedicated camera, UI, and media helpers; save and shot-capture scripts moved under core/dev, and monolith props moved into the props folder.
- Progression, tuning, and probe scripts were adjusted to match the reorganized systems.
- Animation and effect tuning values were adjusted, including mitosis and clean/suds frames, feature footprints, and effect preview options.
- Added a VS Code launch configuration for running the main Godot scene.

### 2026-11-15

- Needs drain faster, while baths clean more slowly and rides take longer to satisfy. A thronglet keeps bathing or riding until the stay is done and the need is topped up.
- Hauling and mine work can continue while basic needs are steady, so unfinished loads and ore runs are less likely to stall. Mitosis also respects a colony space cap.
- Islands start and refill with more trees and ore, and biome scatter yields more resources.
- Carried goods use item-sized sprites, roundabout riders sit and orbit on the ride, and ore deliveries no longer pop an extra marker at the factory.
- The development bench, effects, tuning values, and shot probes gained more options for checking carry and ride behaviour.

### 2026-11-13

- The bars open the original Tuckersoft settings: black panel, logo, close chip, and four tabs for mail, cog, sound, and edit. Captions, CRT, language, volumes, support, credits, and reset live there; development and quit stay on the cog tab. Blue buttons use the blue rim and white inner frame; the close chip is the original `cancel` asset; the version line follows the project tag.
- One run only: it autosaves, `Comenzar` resumes that save, and game over can restore the latest autosave history. Pause no longer offers save or load slots.
- The title opens ready to play: a wooden `Comenzar` plate resumes the last save when there is one, otherwise starts a run. The bars open settings, and the video plate opens the OldOS shell `C:\BIN\.SHELL\` with eight MOV slots (unlocked thumbs after watching) and EXIT.
- The task banner uses the original goal plate: a white frame, a cyan inner ring, and a drop shadow, sitting beside the population badge.

### 2026-11-12

- The task banner uses the OldOS goal frame: a cyan tag and a stretchable body. Letters use the Aline font, with the DOS face as a fallback. The wood panel is filled solid.
- Thronglets draw smaller, and so do the tub, roundabout, egg, rocks, ore, and carried goods. Each kind has its own scale.
- Talk follows trees drafted from the Spanish book. The console uses the original panel and border. Choices walk the tree, and ambient lines can open when nothing else is waiting.
- On the development bench, you can pick several props at once and nudge them together.
- Grass stays grass. A path sprite is laid on top where they have walked.
- The kit is the original wood tray. Each group has its own icon, and the selected group uses the same slot as the items. The hammer fills the round button.
- The counter, the need gauges, and the pollution marks use the original art. A market shows the new-item sign when something there can be bought.
- The console sits across the bottom, over the wood frame. The log and each choice have their own glyphs and swirls, and the border is a solid line. Opening a talk glitches the screen.
- Speech uses the original animated bubble, with the tail aimed at the thronglet.
- A factory fills one wedge per ore, up to eight, and then it takes no more. Ore stacks beside it in the order it arrived, and the factory spends the oldest first.
- The development bench lists every strip on the sprite sheet. The egg and the roundabout stay off that list, because the sheet does not own them.
- The population badge is the native counter cell. The ring and the face use the soft filter, so the cream ring stays whole.
- After the Tuckersoft logo, a green DOS session types itself out: `TS-DOZ`, `TUCK96.IMG`, `HIMEM`, and the `.COM` directory. A click skips it.
- The title has settings: video captions, a CRT overlay, and the language row with the original icons. Captions and the overlay are remembered.
- The first minutes stay inside the wood frame. A plank sign steps through the opening lines before the tray and the counter appear. The counter reads `?` until that stretch ends. The first talk waits. A hatch pops a spark.
- After that talk, the game asks what the thronglets should call you, asks you to confirm, and refuses an empty, unknown, or banned name.
- The title is a painted scene: sky, sun flare, drifting clouds, grass, thronglets, an egg, and the logo. The menu sits on the grass.
- The pause button uses the original bars icon. When a save lands, a disk flashes beside it.
- The CRT filter starts on, covers the whole screen including menus, and the scanlines read harder.

### 2026-11-11

- Buildings claim a footprint: the tub takes two tiles, homes and mines take a square, the theatre takes a wider pad. Ghost and place marks follow that shape.
- A thronglet can sit in the bathtub and soak. The roundabout is a real ride. Apple trees grow fruit in the canopy and drop it nearby.
- Trees grow back more slowly after you cut them.
- Hold the hand tool on a thronglet to pick it up. A short click still opens its status.
- Speech uses the old bubble shape and colors. Dirty thronglets show dirt on their fur.
- Bridge tiles match the grass diamonds, with plank seams on the wood span.
- Thronglets path with more curiosity, keep clearer thoughts over their heads, and the talk and tool copy is tighter Spanish.
- Debug shots land under `shots/` and stay out of git.
- Pads were measured again. The factory is a short pad, mines and the theatre take a square, the market is wider, and homes take a larger square. Sprites sit on the middle of that pad. Several thronglets can ride the roundabout at once.
- Grass wears down to a path, then to dirt, where they walk. Rivers and the wasteland use their own ground tiles.
- Later, the world opens a mountain, a glitch land, an anomaly, and an epilogue. Each has its own props, music, and a short film the first time the camera arrives. A click skips a film. The Tuckersoft logo plays before the title.
- The monolith is the original model. Anomaly and epilogue land show a plate over the chunk.
- Talk quotes a line from the Spanish book, then the choice. The interface uses the DOS font, the wood frame, and the epilogue faces.
- Mines and the market have their own ambience. Singing, splashes, and the rest of the original effects are in the bank. Thronglets also play the extra original clips, including the bored kick.
- The anomaly is a pile with a ray above it, instead of one picture swapping for the other.
- Thronglets use their original sprites and stand on their feet. Kicking a rock, the fire, and the hand no longer include a piece of another sprite.
- The title opens a development bench for placing props and nudging each animation. Scale, position, and rotation can apply to the frame you see, or to every frame. Those notes stay out of the repository.
- Title menu letters stay dark on the wood.

### 2026-11-10

- Thronglets act out what they are doing: walk, eat, bathe, play, work, talk, or stand still. A sad one looks sad. A happy one looks happy. Going west turns them to face west.
- The circle above their head is gone. Click one to see food, play, and clean.
- When the last thronglet dies, the run ends. You can start over, or load the last save of that game.
- The game saves itself every minute.
- A falling egg stays in front of the trees.
- The island is bigger, with a coast, a lake, forests, and rocks, and enough wood and ore to get started. The egg lands in an open clearing.
- Flowers are something you build.
- Rocks, ore, and decorations no longer pile on top of each other. Trees can stand close together.
- A mine sits in open grass, with nothing grown against it.
- Big rocks and ore rocks are smaller.
- Mitosis waits about a minute once they are well fed, entertained, and clean, then takes a short while to finish. They get hungry more slowly.
- Tools show up as you follow the tasks. The orbital cannon is gone. The second monolith cleans a whole area and the game keeps going.
- They visit homes, baths, the roundabout, and the theatre. Apple trees drop fruit. They talk.
- Title screen, save slots, drag to build, and the original music and sounds.
- The window can grow to fill the monitor. You see more of the island, and the pixels stay sharp.
- Hold a tool and it charges before it acts. You can zoom in and out further.
- The game starts with one egg. Tap it four times. Only the first hatch brings a thronglet.
- They go after apples and balls, trees grow back, and they get out of corners.
- One conversation at a time. The colony turns to look at you, and you choose.
- A bridge of wood and bone leads to another island. The rest of the world stays hidden until a path opens.
- Mines, and some ore ready from the start.

### 2026-11-09

- Eating has its own little animation.
- Land outside the home island stays hidden until the world opens.
- First playable version: care for the thronglets, use tools and buildings, and grow the island.

## [v4.8.5](https://github.com/enegalan/thronglets-infinite/compare/v4.8.0...v4.8.5) - 2027-01-01

### What's Changed

* Update CHANGELOG for v4.8.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/194
* core: game logo by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/195
* chore: set application version to 4.8.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/196

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.8.0...v4.8.5

## [v4.8.0](https://github.com/enegalan/thronglets-infinite/compare/v4.7.5...v4.8.0) - 2027-01-01

### What's Changed

* Update CHANGELOG for v4.7.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/188
* feat: add missing SFX by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/190
* chore: set application version to 4.8.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/193

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.7.5...v4.8.0

## [v4.7.5](https://github.com/enegalan/thronglets-infinite/compare/v4.7.0...v4.7.5) - 2026-12-31

### What's Changed

* Update CHANGELOG for v4.7.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/184
* fix(tutorial): refine thronglet selection, needs card duration, and tutorial gating by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/186
* chore: set application version to 4.7.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/187

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.7.0...v4.7.5

## [v4.7.0](https://github.com/enegalan/thronglets-infinite/compare/v4.6.5...v4.7.0) - 2026-12-31

### What's Changed

* Update CHANGELOG for v4.6.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/177
* tune: cinematics animations by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/182
* chore: set application version to 4.7.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/183

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.6.5...v4.7.0

## [v4.6.5](https://github.com/enegalan/thronglets-infinite/compare/v4.6.0...v4.6.5) - 2026-12-18

### What's Changed

* Update CHANGELOG for v4.6.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/175
* docs(agents): forbid legacy support, migrations and version gates by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/173
* chore: set application version to 4.6.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/176

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.6.0...v4.6.5

## [v4.6.0](https://github.com/enegalan/thronglets-infinite/compare/v4.5.5...v4.6.0) - 2026-12-18

### What's Changed

* Update CHANGELOG for v4.5.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/169
* feat(sim): grade factory prizes by ore and show a +N prize badge by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/172
* chore: set application version to 4.6.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/174

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.5.5...v4.6.0

## [v4.5.5](https://github.com/enegalan/thronglets-infinite/compare/v4.5.0...v4.5.5) - 2026-12-17

### What's Changed

* Update CHANGELOG for v4.5.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/166
* feat(sim): implement buildable sculptures with wood and bone materials by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/167
* chore: set application version to 4.5.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/168

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.5.0...v4.5.5

## [v4.5.0](https://github.com/enegalan/thronglets-infinite/compare/v4.4.5...v4.5.0) - 2026-12-17

### What's Changed

* Update CHANGELOG for v4.4.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/163
* feat(hud): unlock card (#67) by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/164
* chore: set application version to 4.5.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/165

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.4.5...v4.5.0

## [v4.4.5](https://github.com/enegalan/thronglets-infinite/compare/v4.4.0...v4.4.5) - 2026-12-17

### What's Changed

* Update CHANGELOG for v4.4.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/159
* fix(sim): make flowers and sculptures decoration only by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/161
* chore: set application version to 4.4.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/162

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.4.0...v4.4.5

## [v4.4.0](https://github.com/enegalan/thronglets-infinite/compare/v4.3.5...v4.4.0) - 2026-12-16

### What's Changed

* Update CHANGELOG for v4.3.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/156
* feat(hud): cinematic story panel (#66) by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/157
* chore: set application version to 4.4.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/158

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.3.5...v4.4.0

## [v4.3.5](https://github.com/enegalan/thronglets-infinite/compare/v4.3.0...v4.3.5) - 2026-12-16

### What's Changed

* Update CHANGELOG for v4.3.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/154
* chore: restructure resources/ — one image per PNG, named folders by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/152
* chore: set application version to 4.3.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/155

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.3.0...v4.3.5

## [v4.3.0](https://github.com/enegalan/thronglets-infinite/compare/v4.2.5...v4.3.0) - 2026-12-16

### What's Changed

* Update CHANGELOG for v4.2.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/149
* feat: learned discoveries and the story after the tutorial by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/151
* chore: set application version to 4.3.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/153

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.2.5...v4.3.0

## [v4.2.5](https://github.com/enegalan/thronglets-infinite/compare/v4.2.0...v4.2.5) - 2026-12-15

### What's Changed

* Update CHANGELOG for v4.2.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/147
* tune(prop): apply BLD_MARKET footprint, offset and reach from bench by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/145
* chore: set application version to 4.2.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/148

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.2.0...v4.2.5

## [v4.2.0](https://github.com/enegalan/thronglets-infinite/compare/v4.1.5...v4.2.0) - 2026-12-15

### What's Changed

* Update CHANGELOG for v4.1.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/144
* fix(sim): shuffle island scatter visit order to avoid row stripes by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/140
* chore: set application version to 4.2.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/146

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.1.5...v4.2.0

## [v4.1.5](https://github.com/enegalan/thronglets-infinite/compare/v4.1.0...v4.1.5) - 2026-12-15

### What's Changed

* Update CHANGELOG for v4.1.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/142
* fix(anim): use PanicRun for penned thronglets and bank FreakOut by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/139
* chore: set application version to 4.1.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/143

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.1.0...v4.1.5

## [v4.1.0](https://github.com/enegalan/thronglets-infinite/compare/v4.0.5...v4.1.0) - 2026-12-15

### What's Changed

* Update CHANGELOG for v4.0.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/137
* fix(ui): retune TitleHud start button texture margins by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/138
* chore: set application version to 4.1.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/141

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.0.5...v4.1.0

## [v4.0.5](https://github.com/enegalan/thronglets-infinite/compare/v4.0.0...v4.0.5) - 2026-12-15

### What's Changed

* Update CHANGELOG for v4.0.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/134
* feat(sim): update thronglet mitosis split positioning and shot capture by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/135
* chore: set application version to 4.0.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/136

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v4.0.0...v4.0.5

## [v4.0.0](https://github.com/enegalan/thronglets-infinite/compare/v3.9.5...v4.0.0) - 2026-12-15

### What's Changed

* Update CHANGELOG for v3.9.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/131
* feat(sim): add early-colony proto-language speech bubbles and glyph support by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/132
* chore: set application version to 4.0.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/133

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.9.5...v4.0.0

## [v3.9.5](https://github.com/enegalan/thronglets-infinite/compare/v3.9.0...v3.9.5) - 2026-12-15

### What's Changed

* Update CHANGELOG for v3.9.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/127
* feat(presentation): add shadow layer and dynamic shadows for world sprites by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/129
* chore: set application version to 3.9.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/130

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.9.0...v3.9.5

## [v3.9.0](https://github.com/enegalan/thronglets-infinite/compare/v3.8.5...v3.9.0) - 2026-12-14

### What's Changed

* Update CHANGELOG for v3.8.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/124
* feat(audio): add camera zoom-based audio gain scaling and update assets inventory by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/125
* chore: set application version to 3.9.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/126

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.8.5...v3.9.0

## [v3.8.5](https://github.com/enegalan/thronglets-infinite/compare/v3.8.0...v3.8.5) - 2026-12-14

### What's Changed

* Update CHANGELOG for v3.8.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/121
* chore(refs): add intro tutorial
* chore: set application version to 3.8.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/123

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.8.0...v3.8.5

## [v3.8.0](https://github.com/enegalan/thronglets-infinite/compare/v3.7.5...v3.8.0) - 2026-12-10

### What's Changed

* Update CHANGELOG for v3.7.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/117
* feat: cinematic sequence director for unlock celebrations by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/119
* chore: set application version to 3.8.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/120

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.7.5...v3.8.0

## [v3.7.5](https://github.com/enegalan/thronglets-infinite/compare/v3.7.0...v3.7.5) - 2026-12-10

### What's Changed

* Update CHANGELOG for v3.7.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/113
* feat: make thronglets drop carry item when entering to buildings or when they are grabbed by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/115
* chore: set application version to 3.7.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/116

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.7.0...v3.7.5

## [v3.7.0](https://github.com/enegalan/thronglets-infinite/compare/v3.6.5...v3.7.0) - 2026-12-09

### What's Changed

* Update CHANGELOG for v3.6.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/111
* chore: set application version to 3.7.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/112

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.6.5...v3.7.0

## [v3.6.5](https://github.com/enegalan/thronglets-infinite/compare/v3.6.0...v3.6.5) - 2026-12-09

### What's Changed

* Update CHANGELOG for v3.6.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/107
* refactor: remove cosmetic features and enhance island generation tuning by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/108
* chore: set application version to 3.6.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/110

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.6.0...v3.6.5

## [v3.6.0](https://github.com/enegalan/thronglets-infinite/compare/v3.5.5...v3.6.0) - 2026-12-08

### What's Changed

* Update CHANGELOG for v3.5.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/104
* feat: enhance camera rig functionality with pan goal management by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/105
* chore: set application version to 3.6.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/106

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.5.5...v3.6.0

## [v3.5.5](https://github.com/enegalan/thronglets-infinite/compare/v3.5.0...v3.5.5) - 2026-12-08

### What's Changed

* Update CHANGELOG for v3.5.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/99
* fix: progress bars by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/100
* chore: set application version to 3.5.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/103

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.5.0...v3.5.5

## [v3.5.0](https://github.com/enegalan/thronglets-infinite/compare/v3.4.5...v3.5.0) - 2026-12-07

### What's Changed

* Update CHANGELOG for v3.4.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/95
* feat: implement title screen transition effects by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/97
* chore: set application version to 3.5.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/98

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.4.5...v3.5.0

## [v3.4.5](https://github.com/enegalan/thronglets-infinite/compare/v3.4.0...v3.4.5) - 2026-12-07

### What's Changed

* Update CHANGELOG for v3.4.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/88
* feat: add new tool animation assets and implement blood tracking mechanics by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/93
* chore: set application version to 3.4.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/94

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.4.0...v3.4.5

## [v3.4.0](https://github.com/enegalan/thronglets-infinite/compare/v3.3.5...v3.4.0) - 2026-12-06

### What's Changed

* Update CHANGELOG for v3.3.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/85
* Add pollution-related assets and HUD integration by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/86
* chore: set application version to 3.4.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/87

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.3.5...v3.4.0

## [v3.3.5](https://github.com/enegalan/thronglets-infinite/compare/v3.3.0...v3.3.5) - 2026-12-06

### What's Changed

* Update CHANGELOG for v3.3.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/82
* refactor(settings): enhance pause settings integration and video library access by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/83
* chore: set application version to 3.3.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/84

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.3.0...v3.3.5

## [v3.3.0](https://github.com/enegalan/thronglets-infinite/compare/v3.2.5...v3.3.0) - 2026-12-04

### What's Changed

* Update CHANGELOG for v3.2.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/79
* core(remove): root asset frames by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/80
* chore: set application version to 3.3.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/81

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.2.5...v3.3.0

## [v3.2.5](https://github.com/enegalan/thronglets-infinite/compare/v3.2.0...v3.2.5) - 2026-12-03

### What's Changed

* Update CHANGELOG for v3.2.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/76
* refactor(core): separate development features from core by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/77
* chore: set application version to 3.2.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/78

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.2.0...v3.2.5

## [v3.2.0](https://github.com/enegalan/thronglets-infinite/compare/v3.1.5...v3.2.0) - 2026-12-03

### What's Changed

* Update CHANGELOG for v3.1.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/72
* Refactor building and collision logic for improved item handling by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/73
* chore: set application version to 3.2.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/75

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.1.5...v3.2.0

## [v3.1.5](https://github.com/enegalan/thronglets-infinite/compare/v3.1.0...v3.1.5) - 2026-12-03

### What's Changed

* Update CHANGELOG for v3.1.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/62
* feat: market window by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/63
* chore: set application version to 3.1.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/71

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.1.0...v3.1.5

## [v3.1.0](https://github.com/enegalan/thronglets-infinite/compare/v3.0.5...v3.1.0) - 2026-11-29

### What's Changed

* Update CHANGELOG for v3.0.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/59
* Enhance GDScript formatting and linting setup by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/60
* chore: set application version to 3.1.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/61

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.0.5...v3.1.0

## [v3.0.5](https://github.com/enegalan/thronglets-infinite/compare/v3.0.0...v3.0.5) - 2026-11-29

### What's Changed

* Update CHANGELOG for v3.0.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/56
* Update CHANGELOG and add new sprite assets by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/57
* chore: set application version to 3.0.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/58

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v3.0.0...v3.0.5

## [v3.0.0](https://github.com/enegalan/thronglets-infinite/compare/v2.9.5...v3.0.0) - 2026-11-28

### What's Changed

* Update CHANGELOG for v2.9.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/53
* clean: remove unused sprite assets and constants related to various spectacle art and biomes by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/54
* chore: set application version to 3.0.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/55

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.9.5...v3.0.0

## [v2.9.5](https://github.com/enegalan/thronglets-infinite/compare/v2.9.0...v2.9.5) - 2026-11-28

### What's Changed

* Update CHANGELOG for v2.9.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/50
* Enhance pathing system and update related components by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/51
* chore: set application version to 2.9.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/52

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.9.0...v2.9.5

## [v2.9.0](https://github.com/enegalan/thronglets-infinite/compare/v2.8.5...v2.9.0) - 2026-11-26

### What's Changed

* Update CHANGELOG for v2.8.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/46
* core: avoid monolithic files by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/48
* chore: set application version to 2.9.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/49

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.8.5...v2.9.0

## [v2.8.5](https://github.com/enegalan/thronglets-infinite/compare/v2.8.0...v2.8.5) - 2026-11-25

### What's Changed

* Update CHANGELOG for v2.8.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/44
* feat: thronglet situation animations by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/41
* chore: set application version to 2.8.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/45

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.8.0...v2.8.5

## [v2.8.0](https://github.com/enegalan/thronglets-infinite/compare/v2.7.5...v2.8.0) - 2026-11-24

### What's Changed

* Update CHANGELOG for v2.7.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/40
* chore: set application version to 2.8.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/43

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.7.5...v2.8.0

## [v2.7.5](https://github.com/enegalan/thronglets-infinite/compare/v2.7.0...v2.7.5) - 2026-11-23

### What's Changed

* Update CHANGELOG for v2.7.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/35
* fix: performance drops when zooming out by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/38
* chore: set application version to 2.7.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/39

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.7.0...v2.7.5

## [v2.7.0](https://github.com/enegalan/thronglets-infinite/compare/v2.6.5...v2.7.0) - 2026-11-20

### What's Changed

* Update CHANGELOG for v2.6.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/33
* chore: set application version to 2.7.0 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/34

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.6.5...v2.7.0

## [v2.6.5](https://github.com/enegalan/thronglets-infinite/compare/7851ab6...v2.6.5) - 2026-11-20

### What's Changed

* feat(ui): implement new HUD needs card for thronglets, replacing needbars with a card by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/29
* fix(ci): sync app version via pull request by [@enegalan](https://github.com/enegalan) in https://github.com/enegalan/thronglets-infinite/pull/31
* chore: set application version to 2.6.5 by [@github-actions](https://github.com/github-actions)\[bot\] in https://github.com/enegalan/thronglets-infinite/pull/32

### New Contributors

* [@github-actions](https://github.com/github-actions)\[bot\] made their first contribution in https://github.com/enegalan/thronglets-infinite/pull/32

**Full Changelog**: https://github.com/enegalan/thronglets-infinite/compare/v2.6.0...v2.6.5
