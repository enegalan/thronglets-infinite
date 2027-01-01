class_name Constants

## Static game values. Sim, presentation, labs, and probes read these.

## Tile edge length in world pixels.
const TILE := 16

## Half a tile edge, used as the cell-center offset in world pixels.
const HALF_TILE := TILE / 2

## Half-width of an iso diamond in world pixels (equals TILE).
const ISO_HALF_W := float(TILE)

## Half-height of an iso diamond in world pixels (equals HALF_TILE).
const ISO_HALF_H := float(HALF_TILE)

## Iso X divisor when converting footing screen coords back to cells (TILE * 2).
const ISO_DIV_X := float(TILE * 2)

## Iso Y divisor when converting footing screen coords back to cells (TILE).
const ISO_DIV_Y := float(TILE)

## Screen Y step between iso footing rows (TILE).
const FOOTING_ROW_STEP := float(TILE)

## Search radius (px) when picking a building under a world point (TILE).
const BUILDING_PICK_R := float(TILE)

## Grid size (px) used to key tool stroke cells (HALF_TILE).
const KEY_CELL := float(HALF_TILE)

## Iso cell the cinematic lab and bench use as the preview stage.
const STAGE_CELL := Vector2i(HALF_TILE, TILE)

## Cell radius cleared of props around a seeded mine node.
const MINE_CLEAR_SPAN := 3

## Maximum value of a thronglet need (fed, clean, amused).
const NEED_MAX := 100.0

## Fed below this marks the thronglet sad.
const MOOD_SAD_FED := 25.0

## Clean below this marks the thronglet sad.
const MOOD_SAD_CLEAN := 12.0

## Fun below this marks the thronglet bored.
const MOOD_BORED_FUN := 25.0

## Clean restored per second while a thronglet bathes.
const BATH_CLEAN_RATE := 3.0

## Clean level at which a bath may finish once the minimum stay is met.
const BATH_DONE := 95.0

## Seconds a thronglet must stay in the tub before leaving.
const BATH_MIN_STAY := 8.0

## Seconds of the bath enter animation before the soak loop.
const BATH_ENTER_T := 1.2

## Bites a dropped apple lasts before it is gone.
const APPLE_BITES := 3

## Fed points restored by one apple bite (percent of NEED_MAX).
const APPLE_BITE_FED := 33.0

## Times the swarm bug tool can be used before it is spent.
const SWARM_USES := 3

## Hits needed to break an ore rock.
const ORE_ROCK_HP := 2

## Radius (px) in which a fire counts as nearby for panic and thoughts.
const NEAR_FIRE_R := 48.0

# TODO: We should delegate this to the initial pen scene
## Radius (px) around island center kept clear of trees, rocks and groves.
const SPAWN_CLEAR := 110.0

## Seconds of the monolith spawn animation.
const MONOLITH_SPAWN_DUR := 1.4

## Default playback rate of thronglet and prop clips when no tune overrides it.
const CLIP_FPS := 8.0

## Lift (px) above which a carried apple draws in front of the thronglet.
const APPLE_FRONT_LIFT := 14.0

## Milliseconds per speech-bubble frame variant.
const BUBBLE_FRAME_MS := 160.0

## Number of speech-bubble frame variants.
const BUBBLE_FRAMES := 5

## Converts microseconds to milliseconds.
const USEC_TO_MS := 0.001

## Snap step for lab tune values.
const TUNE_SNAP := 0.01

## Lowest clip FPS a lab tune may set.
const TUNE_FPS_MIN := 0.5

## Highest clip FPS a lab tune may set.
const TUNE_FPS_MAX := 24.0

## Lowest sprite scale a lab tune may set.
const TUNE_SCALE_MIN := 0.01

## Highest sprite scale a lab tune may set.
const TUNE_SCALE_MAX := 3.0

## Largest absolute sprite offset (px) a lab tune may set.
const TUNE_OFFSET_MAX := 160.0

## Largest absolute sprite rotation (degrees) a lab tune may set.
const TUNE_ROT_MAX := 180.0

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_PATH_FOREST_SEED := 4242

## Fixed world / RNG seed so the story probe is reproducible.
const PROBE_STORY_SEED := 4243

## Fixed world / RNG seed so the sculpture probe is reproducible.
const PROBE_SCULPTURE_SEED := 5151

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_ROUND_CLUMP_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_ISLAND_INFINITE_SEED := 7777

## Fixed world / RNG seed so the indoors-pick probe is reproducible.
const PROBE_INDOORS_PICK_SEED := 4242

## Fixed world / RNG seed so the goals probe is reproducible.
const PROBE_GOALS_SEED := 4244

## Fixed world / RNG seed so the island-lab scatter probe is reproducible.
const PROBE_ISLAND_LAB_SCATTER_SEED := 7

## Fixed world / RNG seed so the home-enter probe is reproducible.
const PROBE_HOME_ENTER_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_MITOSIS_STILL_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_DISCOVERIES_SEED := 4242

## Fixed world / RNG seed so the tool-hit probe is reproducible.
const PROBE_TOOL_HIT_SEED := 4243

## Fixed world / RNG seed so the audio-mix probe is reproducible.
const PROBE_AUDIO_MIX_SEED := 4243

## Fixed world / RNG seed so the tool-strike audio probe is reproducible.
const PROBE_TOOL_STRIKE_AUDIO_SEED := 4243

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_VISIT_CAPACITY_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_PASSIVE_LINES_SEED := 4242

## Fixed world / RNG seed so the rock-drop probe is reproducible.
const PROBE_ROCK_DROP_SEED := 4243

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_ENCLOSURE_GAP_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_ENTER_CARE_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_THEATRE_ENTER_SEED := 4242

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_ROUNDABOUT_SEED := 4242

## Fixed world / RNG seed so the mitosis-mine probe is reproducible.
const PROBE_MITOSIS_MINE_SEED := 9090

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_MINE_CYCLE_SEED := 7777

## Fixed world / RNG seed so the drop-settle probe is reproducible.
const PROBE_DROP_SETTLE_SEED := 4243

## Fixed world / RNG seed so the probe is reproducible.
const PROBE_ISLAND_PROPS_SEED := 7777

## Distance (px) to the goal that ends a walk loop.
const PROBE_PATH_FOREST_ARRIVE_DIST := 2.0

## Distance (px) to the goal that ends the walk loop.
const PROBE_ENCLOSURE_GAP_ARRIVE_DIST := 3.0

## Final distance (px) to the goal above which a case missed it.
const PROBE_PATH_FOREST_GOAL_TOL := 3.0

## Final distance (px) to the goal above which the walk missed it.
const PROBE_ENCLOSURE_GAP_GOAL_TOL := 4.0

## Per-step x motion (px) below which a step is ignored for zig-zag sign flips.
const STEP_DX_EPS := 0.05

## Max sideways x drift (px) on the straight-line case before it counts as zig-zag.
const MAX_X_DRIFT := 1.6

## Max x-direction sign flips tolerated on the straight-line case.
const MAX_SIGN_FLIPS := 2

## Fixed frame dt (s, ~1/60) for the single building tick.
const PROBE_BUILDING_GOO_FRAME_DT := 0.016

## Fixed frame dt (s, ~1/60) for manual focus-sync and building ticks during shots.
const SHOT_CAPTURE_FRAME_DT := 0.016

## Seconds per story tick in the walk (larger than any beat wait).
const BIG_STEP := 2000.0

## Answers a talk may take before the walk gives up on it.
const MAX_ANSWERS := 60

## Fixed sim step (s): 30 fps.
const PROBE_SCULPTURE_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_ROUND_CLUMP_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_HOME_ENTER_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_MITOSIS_STILL_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_PASSIVE_LINES_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_ENTER_CARE_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_THEATRE_ENTER_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_ROUNDABOUT_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_MITOSIS_MINE_DT := 1.0 / 30.0

## Fixed sim step (s): 30 fps.
const PROBE_MINE_CYCLE_DT := 1.0 / 30.0

## Egg step length the probe ticks with (s).
const PROBE_INTRO_TUTORIAL_DT := 0.05

## Sim seconds the thronglets get to finish the sculpture.
const BUILD_SECONDS := 180.0

## Workers moved next to the site.
const WORKERS := 6

## Frames simulated (10 s at DT).
const PROBE_ROUND_CLUMP_RUN_FRAMES := 300

## Max frames simulated waiting for the split.
const PROBE_MITOSIS_STILL_RUN_FRAMES := 500

## Frames simulated while waiting for passive lines (20 s at DT).
const PROBE_PASSIVE_LINES_RUN_FRAMES := 600

## Frames simulated (12 s at DT).
const PROBE_ENTER_CARE_RUN_FRAMES := 360

## Frames simulated (2 s at DT).
const PROBE_THEATRE_ENTER_RUN_FRAMES := 60

## Frames simulated (14 s at DT).
const PROBE_ROUNDABOUT_RUN_FRAMES := 420

## Frames between progress log lines.
const PROBE_ROUND_CLUMP_LOG_EVERY := 30

## Frames between progress log lines.
const PROBE_ENTER_CARE_LOG_EVERY := 30

## Frames between progress log lines.
const PROBE_THEATRE_ENTER_LOG_EVERY := 30

## Frames between progress log lines.
const PROBE_ROUNDABOUT_LOG_EVERY := 30

## Fed low enough that an indoor guest still seeks care.
const PROBE_INDOORS_PICK_FED_LOW := 60.0

## Fed low enough to seek home, fun below NEED_FUN so the old leave fired.
const PROBE_HOME_ENTER_FED_LOW := 60.0

## Fun low enough that an indoor guest is bored for the pick check.
const PROBE_INDOORS_PICK_FUN_LOW := 50.0

## Fun below NEED_FUN so the old early leave would have fired.
const PROBE_HOME_ENTER_FUN_LOW := 50.0

## Clean held high so dirt does not drive the indoor guest.
const PROBE_INDOORS_PICK_CLEAN_OK := 95.0

## Clean held high so dirt does not drive the home guest.
const PROBE_HOME_ENTER_CLEAN_OK := 95.0

## Need level for a content thronglet fixture (all needs comfortably met).
const PROBE_THRONG_SITUATIONS_NEED_CONTENT := 95.0

## Need level that leaves a staged thronglet content.
const PROBE_PASSIVE_LINES_NEED_CONTENT := 95.0

## Fed / clean held every frame so only fun drives the seeker.
const PROBE_THEATRE_ENTER_NEED_CONTENT := 95.0

## Peer-social attempts before the pairing check fails.
const PEER_SOCIAL_TRIES := 40

## Sim time sampled for far-LOD clip checks.
const FAR_LOD_T := 0.2

## dt (s) for single _tick_life steps in the sticky-act checks.
const LIFE_DT := 0.05

## act_t just above zero so one _tick_life step expires the act.
const ACT_T_EXPIRING := 0.01

## Teleport-class jump size (~PUSH_OUT_DIST).
const PROBE_HOME_ENTER_JUMP_PX := 18.0

## Teleport-class jump size (~PUSH_OUT_DIST).
const PROBE_MITOSIS_MINE_JUMP_PX := 18.0

## Slack under scheduled stay that still counts as honoring the timer.
const PROBE_HOME_ENTER_STAY_SLACK := 0.35

## Slack (s) under TiovivoLabTune.DEFAULT_MIN_STAY still accepted as a long ride.
const PROBE_ROUNDABOUT_STAY_SLACK := 0.05

## Max position drift (px) allowed while charging / splitting.
const DRIFT_TOL := 0.01

## Thronglets staged in view as possible speakers.
const SPEAKERS := 6

## Need level low enough to trigger a need glyph.
const PROBE_PASSIVE_LINES_NEED_LOW := 10.0

## Staged low need so the effect visibly refills it.
const DEV_BENCH_NEED_LOW := 20.0

## Need level held on fixtures so needs do not interrupt the rock drop.
const PROBE_ROCK_DROP_NEED_OK := 90.0

## Need level held on fixtures so needs do not interrupt the drop settle.
const PROBE_DROP_SETTLE_NEED_OK := 90.0

## Wellness threshold treated as comfortably satisfied for routine AI.
const NEED_OK := 85.0

## Sim step (s) used by the rock-drop and drop-settle probes.
const TICK_DT := 0.05

## Radius (px) cleared of features around the rock-drop fixture.
const PROBE_ROCK_DROP_CLEAR_R := 80.0

## Radius (px) cleared of features around the drop-settle fixture.
const PROBE_DROP_SETTLE_CLEAR_R := 160.0

## Walk steps allowed before giving up on the goal.
const MAX_STEPS := 500

## A single step longer than this many normal steps (SPEED * DT) counts as a teleport.
const TELEPORT_STEPS := 2.5

## Teleports tolerated before flagging an unstick loop.
const MAX_TELEPORTS := 2

## Angular samples when searching for a test pad.
const PAD_ANGLES := 64

## Minimum theatre visit stay (s) expected from the visit rule.
const THEATRE_STAY := 30.0

## dt (s) of the one building tick before riders spawn.
const WARM_DT := 0.2

## Per-frame rider move (px) above this after mounting counts as a snap.
const SNAP_DIST := 28.0

## Tolerance (rad) on each rider keeping its angle relative to the spin.
const SEP_TOL := 0.15

## Needs that pass _work_ready but trip restorative guest leave.
const NEED_WORK_LOW := 70.0

## Frames to hold mid-dig (under MINE_DIG_TIME) without need-based eject.
const HOLD_FRAMES := 45

## Sim seconds allowed for the dig / haul / gems phase.
const PHASE_BC_SECONDS := 90.0

## Most egg steps the probe runs while waiting for a stage.
const STEPS_MAX := 200

## Ore units carried in the drop-settle haul fixture.
const HAUL_VALUE := 3

## Extra ticks after the drop lands, to catch a double spawn.
const TICK_AFTER := 20

## Per-second drain on the fed need while a thronglet is alive.
const DECAY_FED := 0.24

## Per-second drain on the amusement need.
const DECAY_FUN := 0.14

## Per-second drain on the cleanliness need.
const DECAY_CLEAN := 0.16

## Default walking speed in world units per second.
const MOVE_SPEED := 26.0

## Maximum cells expanded in one pathfinding query.
const PATH_BFS_MAX := 256

## Wellness time required before mitosis can begin.
const MITOSIS_CHARGE := 6.0

## Length of the mitosis split presentation.
const MITOSIS_ANIM := 0.45

## Normalized split timeline when the child agent is spawned.
const MITOSIS_SPLIT_ALONG := 0.72

## World offset from the splitting thronglet's spot to each daughter (parent minus, child plus).
## The last mitosis frame shows both bodies side by side, 14 iso px either side of the anchor.
const MITOSIS_SPLIT_OFFSET := Vector2(7.0, -7.0)

## Delay after hunger reaches zero before starvation death.
const STARVE_GRACE := 30.0

## Taps the starter egg needs to hatch (first cracks it, second opens it).
const EGG_NEED := 2

## Drop height for the tutorial egg prop.
const EGG_FALL := 140.0

## Lifetime of an unattended ball item before despawn.
const BALL_LIFE := 60.0

## Lifetime of a corpse pile before cleanup.
const CORPSE_LIFE := 60.0

## The ring art is eight wedges: a time meter for one ore→energy cycle, not stock.
const FACTORY_WEDGES := 8

## Duration of one Mk I factory smelt cycle.
const FACTORY_PROCESS_TIME := 8.0

## Duration of one Mk II factory smelt cycle.
const FACTORY_PROCESS_TIME2 := 4.0

## Gems a Mk I factory pays per ore unit, indexed by ore grade (Catalog.ORE_GRADE_*).
const FACTORY_ORE_PAY := [0, 10, 50, 150, 500]

## Mark II pay over Mk I for the same ore.
const FACTORY2_PAY_MULT := 10

## Chance that a finished factory cycle spills goo.
const FACTORY_GOO_CHANCE := 0.025

## Ore units stored on one factory. Caps the pile array and the drawn stack.
const FACTORY_QUEUE_CAP := 120

## Mine ore stock (blue bar). Fills on a timer; diggers enter and leave with a load.
const MINE_STOCK_CAP := 5

## Maximum ore units stored in a Mk II mine.
const MINE_STOCK_CAP2 := 8

## Seconds to add one ore unit to mine stock.
const MINE_FILL_TIME := 8.0

## In-mine work time per ore haul.
const MINE_DIG_TIME := 2.5

## Grace before a queued modal talk may take focus.
const TALK_OPEN_DELAY := 1.0

# TODO: What does this do?
## Amusement passed to neighbors during play animations.
const PLAY_AURA_FUN := 6.0

## Amusement added when a thronglet strikes a ball.
const BALL_KICK_FUN := 8.0

## Frame counter wraps back to 1 past this to avoid unbounded growth.
const FRAME_I_WRAP := 1000000

## Bitmask on frame_i: entity lists compact every (mask + 1) frames even when not dirty.
const COMPACT_EVERY_MASK := 7

## Seconds between milestone checks.
const MILESTONE_COOL := 0.35

## Save-perf mode prints its step breakdown every this many frames.
const SAVE_PERF_LOG_EVERY := 30

## Lowest land tier allowed in sandbox sliders.
const SANDBOX_TIER_MIN := 0

## Highest land tier allowed in sandbox sliders.
const SANDBOX_TIER_MAX := 16

## Gem balance granted in sandbox for free building.
const SANDBOX_GEMS := 99999

## Footsteps on a grass cell needed for a fully opaque path.
const WEAR_NEED := 120

## Fraction of WEAR_NEED at which the path sprite starts fading in.
const WEAR_SHOW_FRAC := 0.4

## Path sprite opacity when wear first crosses WEAR_SHOW_FRAC of WEAR_NEED.
const WEAR_ALPHA_MIN := 0.2

## Radius to pair thronglets for talk or sing peer beats.
const PEER_R := 25.0

## Radius within which agents react to a violent death.
const REACT_KILL_R := 72.0

## Length of the death-shock reaction animation.
const REACT_DUR := 0.85

## One ThrongA_Happy loop @ 6fps (5 frames) — matches CLEAN sparkle life.
const WASH_FX_LIFE := 5.0 / 6.0

## World units of sponge motion per frame to count as scrub (clean gain + start wash).
## Kept low: at zoom 2 a gentle rub is often < 1.0 world/frame; 2.0 never lit suds in play.
const SCRUB_STROKE_MIN := 0.35

## Length of a voluntary nap animation.
const SLEEP_DUR := 3.2

## Length of a paired social interaction.
const PEER_DUR := 2.4

## One-shot timer after placing a carried haul (DropProp 4f).
const DROP_DUR := 0.5

## One-shot timer while raising a haul to the head (LiftProp 7f).
const LIFT_DUR := 0.7

## Mine dig body: pickaxe swing then Twiddle wait (seconds each).
const MINE_SWING_T := 0.7

## Idle twiddle time between pickaxe swings in a mine.
const MINE_WAIT_T := 0.55

## Full AI while the colony fits — LOD budgets only above this (50k–120k scale).
const AGENT_FULL_CAP := 220

## Agents allowed to keep chasing their current goal each frame once population exceeds full AI.
const AGENT_STICKY_BUDGET := 160

## Fresh seek-job assignments permitted per frame under population LOD.
const AGENT_SEEK_BUDGET := 48

## Agents that may run the lightweight think pass per frame when the colony is huge.
const AGENT_CHEAP_BUDGET := 256

## Agents near the camera that still get full interaction and collision work per frame.
const AGENT_NEAR_BUDGET := 420

## World padding added around the view rect when classifying near-camera agents.
const AGENT_NEAR_PAD := 160.0

## Cap on neighbor slots examined while sticking to an existing target under LOD.
const AGENT_STICKY_SCAN_CAP := 4000

## A queued tree seed is dropped if any feature lies within this radius (px).
const PLANT_FEATURE_CLEAR := 6.0

## A queued tree seed is dropped if any building lies within this radius (px).
const PLANT_BUILDING_CLEAR := 10.0

## Minimum scatter distance of a spilled goo tile from the factory (px, one tile).
const GOO_SPILL_MIN := 16.0

## Maximum scatter distance of a spilled goo tile from the factory (px, ~3.4 tiles).
const GOO_SPILL_MAX := 54.0

## Radius in which a campfire soils living throngs (px).
const FIRE_RADIUS := 28.0

## Cleanliness lost per second while inside a campfire's radius.
const FIRE_SOIL_RATE := 8.0

## Downward acceleration of a falling rock (px/s^2). Lands with no bounce.
const ROCK_GRAVITY := 380.0

## Gravity on the falling egg (world px/s^2).
const GRAVITY := 220.0

## Seconds the egg holds in the sky before falling: the intro glitch, the wood frame
## growing (0.5 s) and a short empty frame, as in the video (1:15.7 to 1:16.9).
const FALL_DELAY := 1.0

## Length of the intro glitch before the first wood frame (s).
const INTRO_GLITCH_T := 0.2

## Length of the landing shine and sparkle (s).
const SHINE_T := 0.6

## Length of the glow outline after each tap (s).
const GLOW_T := 0.1

## Seconds the thronglet peeks out of the shell before hopping.
const INSIDE_T := 0.2

## Length of the hop out of the shell (s).
const HOP_T := 0.5

## Hop landing point from the egg (world px): up and right on screen.
const HOP_OFFSET := Vector2(2.0, -24.0)

## Seconds the empty shell stays after the hop starts.
const SHELL_T := 0.7

## Fed and fun of the first hatched thronglet.
const FIRST_BORN_NEED := 50.0

## Initial cooldown of the first hatched thronglet.
const FIRST_BORN_COOL := 4.0

## Radius for picking a world feature under the cursor (< one tile).
const FEATURE_PICK_R := 14.0

## Radius for picking a thronglet with the bug / grab tools.
const THRONG_PICK_R := 14.0

## Radius for picking a thronglet with the eye tool (tighter than THRONG_PICK_R).
const EYE_THRONG_PICK_R := 12.0

## Radius for picking a loose item into the hand.
const ITEM_PICK_R := 10.0

## Radius for finding the ore node a mine is placed on.
const ORE_NODE_PICK_R := 12.0

## Agents within this radius of a felled tree are splash-killed.
const AXE_SPLASH_R := 20.0

## Horizontal offset of the wood drop from the tree trunk.
const WOOD_DROP_OFFSET_X := 8.0

## Initial height of wood / ore loot launched from chopped or broken features.
const LOOT_LAUNCH_AIR := 6.0

## Min upward velocity of launched loot.
const LOOT_LAUNCH_VZ_MIN := 85.0

## Max upward velocity of launched loot.
const LOOT_LAUNCH_VZ_MAX := 115.0

## Symmetric horizontal velocity range (-K..K) of launched loot.
const LOOT_LAUNCH_SPREAD := 34.0

## Trees chopped that unlock the grabber tool.
const TREES_FOR_GRABBER := 12

## Minimum ore dropped by a broken rock.
const ROCK_ORE_MIN := 3

## Angle step in radians between scooped entries orbiting the cursor.
const SCOOP_ORBIT_STEP := 0.85

## Inner orbit radius of scooped items.
const SCOOP_ORBIT_R_MIN := 3.0

## Number of item orbit rings before the radius pattern repeats.
const SCOOP_ORBIT_RINGS := 3

## Radius added per item orbit ring.
const SCOOP_ORBIT_R_STEP := 2.0

## Orbit radius of scooped corpses.
const SCOOP_CORPSE_ORBIT_R := 4.0

## Attempts to find a valid release spot per scooped entry.
const SCOOP_DROP_TRIES := 8

## Symmetric scatter (-K..K) of release attempts around the cursor.
const SCOOP_DROP_SCATTER := 30.0

## Fallback scatter for items when every release attempt failed.
const SCOOP_DROP_FALLBACK := 12.0

## Fallback scatter for corpses when every release attempt failed.
const SCOOP_CORPSE_FALLBACK := 10.0

## Min horizontal toss speed of released items.
const SCOOP_TOSS_SPEED_MIN := 24.0

## Max horizontal toss speed of released items.
const SCOOP_TOSS_SPEED_MAX := 58.0

## Min release height of tossed items.
const SCOOP_TOSS_AIR_MIN := 18.0

## Max release height of tossed items.
const SCOOP_TOSS_AIR_MAX := 30.0

## Min upward velocity of tossed items.
const SCOOP_TOSS_VZ_MIN := 25.0

## Max upward velocity of tossed items.
const SCOOP_TOSS_VZ_MAX := 65.0

## Symmetric clamp (-K..K) on hand throw velocity per axis.
const HAND_THROW_MAX := 180.0

## Release height when dropping into void, fog, or water.
const HAND_VOID_DROP_AIR := 14.0

## Release height when dropping on ground.
const HAND_DROP_AIR := 16.0

## Upward velocity when dropping on ground.
const HAND_DROP_VZ := 20.0

## Rings in the spiral search for a safe thronglet release spot.
const SAFE_SPOT_RINGS := 32

## Rays per ring (after the center) in the safe-spot spiral.
const SAFE_SPOT_RAYS := 12

## Radius step between safe-spot spiral rings.
const SAFE_SPOT_RING_STEP := 10.0

## Height (px) a released rock starts falling from. Matches the held ghost lift.
const ROCK_DROP_AIR := 24.0

## Living agents within this radius of a placed rock are crushed.
const ROCK_CRUSH_R := 16.0

## Default per-frame stroke cap for clean gain (overridable by "act:sponge" tune).
const SPONGE_STROKE_CAP := 6.0

## Default clean gain per unit of stroke (overridable by "act:sponge" tune).
const SPONGE_GAIN_MUL := 1.25

## Seconds the sponge target lock persists after the last scrub.
const SPONGE_HOLD := 0.55

## Minimum wash act timer while the sponge rests without scrubbing.
const SPONGE_IDLE_ACT_HOLD := 0.35

## Wash act timer set on each scrubbing frame.
const SPONGE_ACT_T := 0.85

## Scrub sound plays every this many frames while scrubbing.
const SCRUB_SFX_EVERY := 3

## Radius of features removed when painting sandbox water.
const SANDBOX_WATER_CLEAR_R := 8.0

## Fed, fun, and clean of a sandbox-placed thronglet.
const SANDBOX_THRONG_NEED := 90.0

## Initial cooldown of a sandbox-placed thronglet.
const SANDBOX_THRONG_COOL := 8.0

## Penned check runs once every this many frames per agent (staggered by slot).
const PENNED_CHECK_EVERY := 45

## Max bark bubbles on screen at once (need glyphs plus passive lines).
const BARKS_MAX := 3

## Max need-glyph bark bubbles on screen at once.
const NEED_BARKS_MAX := 2

## BARK_COOL multiplier when the agent is off screen (retries sooner).
const BARK_OFFSCREEN_COOL_MUL := 0.5

## Per-check bark chance for urgent thought icons.
const BARK_CHANCE_URGENT := 0.0015

## Per-check bark chance for non-urgent thought icons.
const BARK_CHANCE := 0.0003

## Bark bubble life in seconds for urgent icons.
const BARK_LIFE_URGENT := 1.2

## Bark bubble life in seconds for non-urgent icons.
const BARK_LIFE := 1.4

## Min/max seconds between two passive lines, by stage (before hammer, before axe, until part two).
## Early playthrough lines land tens of seconds apart; later skull lines come a bit closer.
const PASSIVE_WAIT := [
	Vector2(28.0, 52.0),
	Vector2(18.0, 36.0),
	Vector2(8.0, 16.0),
]

## Seconds a passive line stays up.
const PASSIVE_LIFE := 3.6

## Max passive lines on screen at once, by stage.
const PASSIVE_LINES_MAX := [1, 1, 2]

## Living agents sampled when looking for a free speaker.
const PASSIVE_PICK_TRIES := 12

## Target number of living agents sampled per voice tick.
const VOICE_SAMPLE_N := 64

## Clean below this makes a sampled agent count as upset.
const VOICE_UPSET_CLEAN := 20.0

## |dir_x| + |dir_y| below this counts as idle.
const VOICE_IDLE_DIR := 0.01

## |dir_x| + |dir_y| above this counts as moving fast.
const VOICE_FAST_DIR := 0.85

## Min seconds between ambient voice ticks.
const VOICE_WAIT_MIN := 12.0

## Max seconds between ambient voice ticks.
const VOICE_WAIT_MAX := 20.0

## Chance of the idle "prrr" voice when an idle agent was sampled.
const VOICE_PRRR_CHANCE := 0.2

## Fast sampled agents needed before the speed sound may play.
const VOICE_SPEED_MIN_FAST := 10

## Chance of the speed sound once VOICE_SPEED_MIN_FAST is exceeded.
const VOICE_SPEED_CHANCE := 0.35

## Max player name length in characters.
const NAME_MAX_LEN := 24

## Banned substrings shorter than this are ignored by the profanity filter.
const NAME_BAN_MIN_LEN := 3

## Symmetric clamp (-K..K) on the moral score.
const MORAL_MAX := 5

## Default floating pop icon life in seconds.
const POP_LIFE := 0.55

## Rise speed of detached pop icons (world units per second).
const POP_RISE_SPEED := 22.0

## Life of the gem prize badge over a factory that finished a cycle; matches the length
## of the `show` animation in PrizeBadge.tscn.
const PRIZE_POP_LIFE := 0.68

## Columns in the gaze formation grid.
const GAZE_COLS := 4

## Rows in the gaze formation grid.
const GAZE_ROWS := 2

## Max agents staged for gaze (GAZE_COLS * GAZE_ROWS); also a perfect clearing score.
const GAZE_MAX := 8

## Center column offset of the gaze grid ((GAZE_COLS - 1) / 2).
const GAZE_COL_CENTER := 1.5

## Horizontal spacing between gaze columns.
const GAZE_COL_GAP := 22.0

## Distance of the first gaze row in front of the focus point.
const GAZE_ROW_FRONT := 36.0

## Spacing between gaze rows.
const GAZE_ROW_GAP := 18.0

## Fallback clearing seed when the view rect is unknown.
const GAZE_DEFAULT_CENTER := Vector2(256, 256)

## Rings in the clearing search around the view center.
const GAZE_CLEAR_RINGS := 10

## Rays per ring (after the center) in the clearing search.
const GAZE_CLEAR_RAYS := 8

## Radius step between clearing search rings.
const GAZE_CLEAR_RING_STEP := 28.0

## Steps walked outward from a blocked gaze grid slot.
const GAZE_SPOT_STEPS := 24

## Sideways offset of the left / right probes at each gaze slot step.
const GAZE_SPOT_SIDE := 14.0

## Horizontal drift per gaze slot step.
const GAZE_SPOT_STEP_X := 6.0

## Vertical drift per gaze slot step.
const GAZE_SPOT_STEP_Y := 12.0

## Rings in the fallback gaze spiral.
const GAZE_SAFE_RINGS := 24

## Rays per ring in the fallback gaze spiral.
const GAZE_SAFE_RAYS := 8

## Radius step between fallback gaze spiral rings.
const GAZE_SAFE_RING_STEP := 12.0

## Staged agents closer than this to a point mark it as taken.
const GAZE_TAKEN_R := 12.0

## Rings searched around a talk subject when the cinematic dests do not fit on land.
const SCENE_FIT_RINGS := 24

## Rays per ring in the talk-scene origin search.
const SCENE_FIT_RAYS := 8

## Radius step between talk-scene origin search rings.
const SCENE_FIT_RING_STEP := 12.0

## Half-width of a thronglet body rect in iso space for cover tests.
const THRONG_BODY_HALF_W := 12.0

## Height of a thronglet body rect in iso space for cover tests.
const THRONG_BODY_H := 22.0

## World distance scanned behind (-x) a gaze point for covering features.
const COVER_SCAN_BACK_X := 80.0

## World distance scanned behind (-y) a gaze point for covering features.
const COVER_SCAN_BACK_Y := 48.0

## World distance scanned in front (+x, +y) of a gaze point for covering features.
const COVER_SCAN_FWD := 176.0

## Canopy rect half-width in iso px for trees and buildings.
const CANOPY_HALF_W := 32.0

## Canopy rect height in iso px for trees and buildings.
const CANOPY_H := 62.0

## Canopies whose base is this far above the body (iso px) never cover it.
const CANOPY_BASE_SLACK := 2.0

## Half-size of the cursor tip rect for axe canopy picking.
const CURSOR_TIP_HALF := 2.0

## World distance scanned behind the cursor for canopy picking.
const AXE_SCAN_BACK := 64.0

## World distance scanned in front of the cursor for canopy picking.
const AXE_SCAN_FWD := 96.0

## World distance scanned around the cursor for drawn prop sprite picking.
const PROP_SPRITE_SCAN := 192.0

## Minimum pixel alpha treated as solid when hit-testing a drawn prop sprite.
const PROP_HIT_ALPHA := 0.03

## Base population target for extrapolated milestones past the static ladder.
const MILESTONE_EXTRA_POP_BASE := 40

## Population added per extrapolated pop milestone.
const MILESTONE_EXTRA_POP_STEP := 10

## Base gem target for extrapolated milestones past the static ladder.
const MILESTONE_EXTRA_GEM_BASE := 20

## Gems added per extrapolated gem milestone.
const MILESTONE_EXTRA_GEM_STEP := 25

## Safety cap on land tiers advanced in one milestone check.
const MILESTONE_GUARD := 64

## Peak population that summons the tier-1 monolith.
const MONOLITH1_PEAK := 40

## Peak population before the first mitosis goal is considered done.
const GOAL_FIRST_MITOSIS_PEAK := 2

## Early ore deposits seeded on entering part two.
const PART_TWO_EARLY_ORE := 6

## Preferred monolith x for tier 0 (offset by MONOLITH_X_STEP per tier).
const MONOLITH_X0 := 168.0

## Preferred monolith x spacing per tier.
const MONOLITH_X_STEP := 78.0

## Preferred monolith y.
const MONOLITH_Y := 168.0

## Fallback monolith x when the preferred spot is blocked.
const MONOLITH_ALT_X := 256.0

## Fallback monolith y for tier 0 (offset by MONOLITH_ALT_Y_STEP per tier).
const MONOLITH_ALT_Y0 := 150.0

## Fallback monolith y spacing per tier.
const MONOLITH_ALT_Y_STEP := 20.0

## Cell radius searched when the monolith's preferred and fallback tiles are taken.
const MONOLITH_PLACE_R := 8

## Monolith feature hit points.
const MONOLITH_HP := 4

## Minimum glitch effect time after touching a monolith.
const MONOLITH_GLITCH_T := 0.75

## Screen glitch while a monolith rises from the ground (s).
const MONOLITH_APPEAR_GLITCH_T := 1.4

## Radius (world px) around a neglect death searched for goo.
const POLLUTION_DEATH_R := 24.0

## Milestone checks between the slower scans (polluted buildings, land use).
const SLOW_CHECK_EVERY := 4

## Number of rotating campaign checkpoint files on disk.
const SLOT_COUNT := 4

## Index of the live autosave slot that always mirrors current play.
const LIVE_SLOT := 0

## Save-format version written to "v"; load_game rejects files with any other value.
const SAVE_VERSION := 1

## World-space X and Y of the home island centre (px; = half of chunk 0,0).
const ISLAND_MID := 256.0

## Home island centre as a world point (px).
const ISLAND_POS := Vector2(ISLAND_MID, ISLAND_MID)

## Shoreline radius at land tier 0 (px).
const ISLAND_BASE_REACH := 170.0

## Extra shoreline radius per land tier (px, 3 tiles).
const ISLAND_TIER_GROWTH := 48.0

## Margin beyond the reach used to decide which chunks get island rules / get scanned (px).
const ISLAND_CHUNK_PAD := 40.0

## Land tier forced when the super island opens (part two).
const SUPER_ISLAND_TIER := 3

## World seed is reduced modulo this before scaling to a shoreline wobble phase (628 * 0.01 ~ TAU).
const PHASE_SEED_MOD := 628

## Scale from the reduced seed to a wobble phase (radians).
const PHASE_SEED_SCALE := 0.01

## Shoreline wobble lobe 1: lobes around the island (low frequency).
const WOBBLE_FREQ_1 := 2.0

## Shoreline wobble lobe 1 amplitude (px).
const WOBBLE_AMP_1 := 20.0

## Shoreline wobble lobe 2: lobes around the island (mid frequency).
const WOBBLE_FREQ_2 := 5.0

## Seed-phase multiplier for lobe 2 so it is decorrelated from lobe 1.
const WOBBLE_PHASE_2 := 1.4

## Shoreline wobble lobe 2 amplitude (px).
const WOBBLE_AMP_2 := 10.0

## Shoreline wobble lobe 3: high-frequency ripple.
const WOBBLE_FREQ_3 := 7.0

## Fixed (seed-independent) phase of lobe 3 (radians).
const WOBBLE_PHASE_3 := 0.8

## Shoreline wobble lobe 3 amplitude (px).
const WOBBLE_AMP_3 := 5.0

## Mine nodes (first is a super node) seeded per chunk.
const MINE_NODES_WANT := 3

## Random placement attempts before the deterministic fallback scan.
const MINE_PLACE_TRIES := 400

## Random mine spots must be at least this far from the chunk centre (px).
const MINE_MID_MIN := 58.0

## Ore value of a super mine node (standard nodes use 1).
const SUPER_NODE_ORE := 2

## No building may be within this radius of any cell in the mine clearing (px).
const MINE_BUILDING_CLEAR := 10.0

## Lake centre offset from the chunk centre along the side axis (px).
const LAKE_SIDE_OFFSET := 78.0

## Lake centre offset from the chunk centre along the away axis (px).
const LAKE_AWAY_OFFSET := 24.0

## Lake cells must be at least this far from the chunk centre (px).
const LAKE_CAMP_CLEAR := 64.0

## Lake ellipse semi-axis along the away axis (px).
const LAKE_RX := 34.0

## Lake ellipse semi-axis across the away axis (px).
const LAKE_RY := 26.0

## If the lake pass made fewer water cells than this, a fallback pond is carved.
const LAKE_MIN_CELLS := 10

## Fallback pond centre offset from the chunk centre along the side axis (px).
const POND_SIDE_OFFSET := 64.0

## Fallback pond cells must be at least this far from the chunk centre (px).
const POND_CAMP_CLEAR := 58.0

## Fallback pond radius (px).
const POND_RADIUS := 40.0

## Water is not painted within this radius of a feature (px).
const WATER_FEATURE_CLEAR := 6.0

## Water is not painted within this radius of a building (px).
const WATER_BUILDING_CLEAR := 8.0

## Sampling attempts per pick_points call.
const PICK_POINT_TRIES := 40

## Anchor cells stay this many cells away from the chunk's low edge.
const PICK_EDGE_MARGIN := 3

## Range of anchor cell offsets past PICK_EDGE_MARGIN (cells, as float).
const PICK_SPAN := 26.0

## RNG salt (passed as _rand's ly) for the anchor X roll.
const PICK_SALT_X := 51

## RNG salt (passed as _rand's ly) for the anchor Y roll.
const PICK_SALT_Y := 52

## Offset added to the caller's salt for the Y roll.
const PICK_SALT_Y_OFFSET := 3

## Sentinel "no anchor nearby" distance (px).
const NEAREST_NONE := 10000.0

## Tree grove anchors sampled per chunk.
const GROVE_COUNT := 6

## Grove anchors keep this much beyond Constants.SPAWN_CLEAR from the chunk centre (px).
const GROVE_SPAWN_PAD := 8.0

## Minimum spacing between grove anchors (px).
const GROVE_APART := 52.0

## pick_points salt for grove anchors.
const GROVE_SALT := 2

## Rock cluster anchors sampled per chunk (centers for rock/ore density).
const ROCK_CLUSTER_COUNT := 5

## Rock anchors keep this much beyond Constants.SPAWN_CLEAR from the chunk centre (px).
const ROCK_CLUSTER_SPAWN_PAD := 12.0

## Minimum spacing between rock cluster anchors (px).
const ROCK_CLUSTER_APART := 72.0

## pick_points salt for rock cluster anchors.
const ROCK_CLUSTER_SALT := 6

## Lowest per-cell tree density multiplier (range JITTER_MIN .. JITTER_MIN + JITTER_SPAN, mean 1.0).
const JITTER_MIN := 0.25

## Width of the per-cell tree density multiplier range.
const JITTER_SPAN := 1.5

## RNG salt for tree density jitter.
const SALT_TREE_JITTER := 19

## Dense grove ring radius before per-cell jitter (px).
const GROVE_INNER_BASE := 85.0

## Random extra added to the dense grove ring radius (px).
const GROVE_INNER_JITTER := 50.0

## Sparse grove ring radius before per-cell jitter (px).
const GROVE_OUTER_BASE := 120.0

## Random extra added to the sparse grove ring radius (px).
const GROVE_OUTER_JITTER := 50.0

## RNG salt for the dense grove ring radius.
const SALT_GROVE_INNER := 23

## RNG salt for the sparse grove ring radius.
const SALT_GROVE_OUTER := 29

## RNG salt for the per-cell tree roll.
const SALT_TREE := 1

## wants_tree chance (times jitter) inside the dense grove ring.
const WANT_TREE_P_INNER := 0.15

## wants_tree chance (times jitter) inside the sparse grove ring.
const WANT_TREE_P_OUTER := 0.07

## wants_tree chance (times jitter) beyond both grove rings.
const WANT_TREE_P_FAR := 0.01

## scatter_island tree chance (times jitter) inside the dense grove ring.
const SCATTER_P_INNER := 0.18

## scatter_island tree chance (times jitter) inside the sparse grove ring.
const SCATTER_P_OUTER := 0.09

## Within this distance of a rock anchor, cells roll for an ore rock (px).
const ROCK_ORE_RING := 64.0

## Chance of an ore rock inside ROCK_ORE_RING.
const ROCK_ORE_P := 0.48

## Within this distance of a rock anchor, cells roll for a plain/ore rock (px).
const ROCK_RING := 88.0

## Chance of a rock inside ROCK_RING.
const ROCK_P := 0.55

## Chance that a ROCK_RING rock carries ore.
const ROCK_ORE_ODDS := 0.62

## RNG salt for the ROCK_ORE_RING roll.
const SALT_ROCK_ORE_ROLL := 2

## RNG salt for the ROCK_RING roll.
const SALT_ROCK_ROLL := 3

## RNG salt deciding whether a ROCK_RING rock carries ore.
const ISLAND_GEN_SALT_ORE := 7

## RNG salt for the biome ore-rock roll.
const WORLD_ENTITIES_SALT_ORE := 2

## Cells farther than this from any grove may get a rare prop scatter (px).
const COSMETIC_MIN_GROVE_DIST := 140.0

## Golden angle (radians, ~137.5 deg) between successive spiral probes.
const GOLDEN_ANGLE := 2.399

## Spiral probe distance from its anchor at ring 0 (px).
const SPIRAL_BASE_DIST := 12.0

## Spiral probe index wraps over this many rings.
const SPIRAL_RINGS := 6

## Extra probe distance per ring (px, one tile).
const SPIRAL_RING_STEP := 16.0

## Spiral spots within this radius of a feature are rejected (px).
const FREE_LAND_FEATURE_CLEAR := 10.0

## Inland cells per desired tree.
const TREES_CELLS_PER := 16

## Minimum tree quota per chunk.
const TREES_MIN := 3

## Maximum tree quota per chunk.
const TREES_MAX := 22

## Inland cells per desired stone.
const STONES_CELLS_PER := 8

## Minimum stone quota per chunk.
const STONES_MIN := 8

## Maximum stone quota per chunk.
const STONES_MAX := 50

## Inland cells per desired ore rock.
const ORE_CELLS_PER := 12

## Minimum ore rock quota per chunk.
const ORE_MIN := 4

## Maximum ore rock quota per chunk.
const ORE_MAX := 28

## Attempts to place missing trees in top_up_island.
const TOP_UP_TREE_TRIES := 160

## Attempts to place missing stones / ore rocks in top_up_island.
const TOP_UP_ROCK_TRIES := 140

## Spiral index offset for the stone pass so it probes different spots than trees.
const TOP_UP_STONE_SPIRAL_OFFSET := 3

## Spiral index offset for the ore pass so it probes different spots than stones.
const TOP_UP_ORE_SPIRAL_OFFSET := 7

## Every Nth top-up stone is plain (no ore).
const TOP_UP_PLAIN_STONE_EVERY := 3

## RNG salt (lx slot) for Fisher–Yates scatter visit order.
const SALT_SCATTER_SHUFFLE := 61

## RNG salt (ly slot) for Fisher–Yates scatter visit order.
const SALT_SCATTER_SHUFFLE_B := 67

## RNG salt for the fresh-cell roll.
const SALT_FRESH_ROLL := 41

## Tree chance (times jitter); following cuts are added on top of it.
const FRESH_TREE_P := 0.13

## Cumulative cut for an ore rock.
const FRESH_ORE_ROCK_CUT := 0.20

## Cumulative cut for a plain rock.
const FRESH_ROCK_CUT := 0.30

## Cumulative cut for a rare-prop scatter roll.
const FRESH_COSMETIC_CUT := 0.34

## Downward acceleration applied to airborne items.
const ITEM_GRAVITY := 520.0

## Bounce coefficient when items hit solid ground.
const ITEM_RESTITUTION := 0.38

## Minimum downward speed required to register a bounce.
const ITEM_MIN_BOUNCE_VZ := 32.0

## Horizontal velocity multiplier after a ground bounce.
const ITEM_BOUNCE_H_DAMP := 0.62

## Exponential drag while an item is airborne.
const ITEM_AIR_DRAG := 0.9

## Exponential drag while an item slides on the ground.
const ITEM_GROUND_DRAG := 5.5

## Normal impulse factor when items hit obstacle walls.
const ITEM_WALL_BOUNCE := 0.30

## Collision radius for item-vs-obstacle and item-vs-item tests.
const ITEM_RADIUS := 5.5

## Separation bounce when two items overlap.
const ITEM_PAIR_RESTITUTION := 0.34

## Impulse imparted when a walking thronglet kicks a ball.
const ITEM_THRONG_PUSH := 56.0

## Default release height when spawning dropped haulables.
const ITEM_DROP_HEIGHT := 26.0

## Air altitude below which void-falling items despawn.
const ITEM_VOID_KILL_AIR := -84.0

## Upward speed given to an item that starts sliding into the void (px/s, negative = down).
const VOID_FALL_START_VZ := -15.0

## Exponential horizontal drag while falling into the void.
const ITEM_VOID_DRAG := 0.4

## Upper bound on the physics step so long frames do not tunnel (s).
const MAX_STEP_DT := 0.05

## Velocity below which an item counts as not moving (px/s).
const ITEM_MOVE_EPS := 0.05

## Grounded items slower than this (|vx|+|vy|, px/s) snap to rest.
const ITEM_STOP_SPEED := 1.5

## Minimum air kept after a ground bounce so the item stays airborne one more step.
const BOUNCE_MIN_AIR := 0.05

## Ground impact speed above which a ball plays its bounce SFX (> ITEM_MIN_BOUNCE_VZ).
const BALL_BOUNCE_SFX_VZ := 65.0

## Idle items run the void/water ground check once every (mask + 1) frames.
const IDLE_CHECK_FRAME_MASK := 7

## Balls emit their fun aura once every (mask + 1) frames.
const BALL_FUN_FRAME_MASK := 3

## Radius of a ball's ambient fun aura (px).
const BALL_FUN_RADIUS := 28.0

## Max throngs boosted by one ball per pulse.
const BALL_FUN_LIMIT := 2

## Fun per second near a ball (times step_dt, pulsed every BALL_FUN_FRAME_MASK + 1 frames).
const BALL_FUN_RATE := 80.0

## Height of tree tops (tree features and apple-tree buildings); apples above it pass over.
const TREE_TOP_H := 18.0

## Height of non-tree blocking features (rocks, nodes, ...).
const FEATURE_TOP_H := 16.0

## Height of non-tree blocking buildings.
const BUILDING_TOP_H := 22.0

## Items this far above an obstacle's top_h fly over it.
const OBSTACLE_TOP_CLEARANCE := 2.0

## Fraction of ITEM_RADIUS added past the box edge when ejecting an embedded item.
const EMBED_EJECT_RADIUS_FRAC := 0.65

## Fraction of prior |vz| kept when an embedded item pops out.
const EMBED_POP_VZ_KEEP := 0.45

## Base upward speed when an embedded item pops out (px/s).
const EMBED_POP_VZ := 52.0

## Horizontal ejection speed along the escape normal (px/s).
const EMBED_EJECT_SPEED := 42.0

## Floor for the wall restitution (overrides ITEM_WALL_BOUNCE when lower).
const WALL_BOUNCE_MIN := 0.55

## Wall hit speed (or downward vz) above which the item hops upward (px/s).
const WALL_HOP_SPEED := 18.0

## Fraction of prior |vz| kept in a wall hop.
const WALL_HOP_VZ_KEEP := 0.35

## Fraction of the wall hit speed converted to hop vz.
const WALL_HOP_SPEED_GAIN := 0.45

## Base hop vz added on a wall hit (px/s).
const WALL_HOP_BASE := 22.0

## Cap on the speed-derived part of a wall hop (px/s).
const WALL_HOP_MAX := 54.0

## Minimum air after a wall hop.
const WALL_HOP_MIN_AIR := 0.6

## Wall hit speed above which a ball plays its bounce SFX (px/s).
const WALL_BALL_SFX_SPEED := 28.0

## Items whose heights differ by more than this do not collide.
const PAIR_AIR_GAP := 11.0

## Above this air an item is separated without checking obstacles.
const PAIR_AIRBORNE_FREE := 12.0

## Sideways scatter speed when one item lands on another (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_SCATTER := 26.0

## Min height advantage for the upper item to count as landing on the lower one.
const PAIR_STACK_AIR_GAP := 1.5

## Min downward speed for a stacking landing (px/s, compared as vz < -this).
const PAIR_STACK_DROP_VZ := 20.0

## Base fraction of |vz| kept by the upper item when bouncing off another item.
const PAIR_TOP_KEEP := 0.2

## Extra |vz| fraction kept per unit of ITEM_PAIR_RESTITUTION.
const PAIR_TOP_KEEP_RES := 0.3

## Upward pop of the upper item (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_TOP_POP := 20.0

## Upward pop of the lower item (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_BOTTOM_POP := 18.0

## Minimum air given to the lower item when struck from above.
const PAIR_BOTTOM_MIN_AIR := 0.3

## Overlap (as fraction of min distance) below which items get a side nudge.
const PAIR_NUDGE_OVERLAP := 0.75

## Side nudge speed for deeply overlapping items (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_NUDGE := 12.0

## Balls higher than this cannot be kicked.
const KICK_MAX_AIR := 10.0

## Spatial query radius for kickers around a ball (px, > KICK_RADIUS).
const KICK_QUERY_RADIUS := 12.0

## Kicker must be at most this close to the ball (px; compared squared).
const KICK_RADIUS := 9.5

## Minimum |dir_x|+|dir_y| for a throng to count as walking.
const KICK_MIN_DIR := 0.1

## Upward speed given to a kicked ball (px/s).
const KICK_VZ := 68.0

## Minimum air given to a kicked ball.
const KICK_MIN_AIR := 0.5

## Seconds a kicked ball ignores further kicks.
const KICK_REST := 0.35

## Fraction of sim.BALL_KICK_FUN granted to the kicker.
const KICK_FUN_SCALE := 0.5

## Value a step's "low" need drops to on the subject, below the seek threshold.
const LOW_NEED := 30.0

## Seconds of mitosis charge left when the "charging" event goes out, so the wood frame
## grows while the thronglet charges (video 3:44.8 to the split at 3:46.6).
const MITOSIS_LEAD := 1.8

## Seconds of each short glitch burst listed in a step's "bursts".
const BURST_T := 0.15

## How far from the clearing's middle the subject wanders while the gate is shut (world px).
const LEASH_R := 56.0

## How far from the clearing center to the gate the camera looks in the reveal (0..1).
const CAMERA_GATE := 0.75

## Min seconds on a scene-exit step before auto-advance (lets the last sign be read).
const SCENE_EXIT_READ_T := 1.0

## Inner radius of the wall band from the clearing center (world px). The starting island
## reaches about 170 px, and trees only grow past Constants.SPAWN_CLEAR (110 px).
const PEN_R := 96.0

## Width of the wall band (world px).
const WALL := 28.0

## World direction of the gate: screen up in the isometric view.
const GATE_DIR := Vector2(-0.70710678, -0.70710678)

## Loose rocks in the gate.
const GATE_ROCKS := 5

## Angle between gate rocks (rad).
const GATE_STEP := 0.2

## Half angle of the gate sector kept free of trees (rad).
const GATE_HALF := 0.55

## Distance of gate rocks and trees from the wall's inner edge (world px).
const RING_OUT := 12.0

## Angle between ring trees (rad). Tighter than scatter so the clearing reads as closed.
const TREE_STEP := 0.09

## Second tree ring outside the first (world px past the inner tree ring).
const TREE_RING_OUT := 14.0

## Distance a gate rock must move from its slot to open the gap (world px).
const OPEN_DIST := 10.0

## Half angle of the gap the moved rock leaves (rad). Wide enough for a thronglet tile.
const GAP_HALF := 0.28

## Seconds an escaping thronglet keeps one heading before aiming at the gap again.
const LURE_T := 0.25

## Look-ahead for a blocked escape heading (world px).
const DODGE_LOOK := 10.0

## Within this much of the mouth's radius an escaper off the gap's line goes to the mouth.
const MOUTH_NEAR := 12.0

## Headings a thronglet walks.
const AXES := [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]

## Seconds a queued talk may fail to show up before its beat counts as played.
const LOST_TALK_T := 10.0

## Stepped wood price of the Nth mine (index = mines already built).
const MINE_WOOD_STEPS := [0, 56, 137, 272, 461, 703]

## Growth of the step delta per mine beyond MINE_WOOD_STEPS.
const MINE_WOOD_DELTA_GROW := 54

## Stepped gem price of the Nth factory (index = factories already built).
const FACTORY_GEM_STEPS := [20, 24, 39, 69, 96, 254]

## Growth of the step delta per factory beyond FACTORY_GEM_STEPS.
const FACTORY_GEM_DELTA_GROW := 15

## Gem price of the first dwelling.
const DWELL_FIRST := 10

## Quadratic coefficient of the dwelling price: DWELL_QUAD * n^2 + DWELL_BASE.
const DWELL_QUAD := 4

## Constant term of the dwelling price for n >= 1.
const DWELL_BASE := 9

## Quadratic coefficient of the theatre price: (THEATRE_QUAD * n^2 - n + THEATRE_BASE) / 2.
const THEATRE_QUAD := 15

## Constant term of the theatre price before halving (first theatre costs half of this).
const THEATRE_BASE := 400

## Flat gem price of flowers and sculptures.
const DECOR_GEM_COST := 10

## Peak population at which the tier-1 monolith is ensured, after the care talk.
const MONOLITH_PEAK := 40

## Houses (dwellings + fancy) that trigger the "work_life" ethics talk.
const WORK_LIFE_HOUSES := 3

## Peak population that enables ambient talks.
const AMBIENT_TALK_PEAK := 8

## Living thronglets needed for ambient talks.
const AMBIENT_TALK_MIN_LIVING := 2

## Units of material one sculpture takes. The reference shows the bar, not the count.
const SCULPTURE_NEED := 10

## Need level staged on cinematic-lab preview thronglets.
const CINEMATIC_LAB_NEED := 95.0

## Sprite stage of a site nobody has brought anything to (the sign).
const STAGE_SIGN := 0

## Sprite stage of the finished sculpture.
const STAGE_DONE := 3

## Progress from which a site shows its second building stage.
const STAGE_2_AT := 0.5

## How far (world px) a free thronglet looks for material to bring to a site.
const FETCH_RANGE := 360.0

## World px from the rim spot at which a hauler hands over its load.
const ARRIVE := 12.0

## World px from the site center that also counts as arrived.
const SITE_NEAR := 40.0

## Frames a thronglet skips re-picking an unreachable material piece after a failed walk.
const FETCH_SKIP_FRAMES := 90

## Radius of the 8-direction probe ring that decides whether an agent is boxed in (half a tile).
const CORNER_TRAP_PROBE := 8.0

## Squared facing length above which the current heading counts as a real "backward" to avoid.
const UNSTICK_BACK_MIN_LEN_SQ := 0.2

## Score bonus per unit of alignment with the preferred (shore/inland) escape direction.
const UNSTICK_PREFER_WEIGHT := 6.0

## Score penalty per unit of alignment with the reversed heading (discourages bouncing back).
const UNSTICK_BACK_PENALTY := 10.0

## Wander timer range (s) given after a successful unstick so the agent commits to the escape.
const UNSTICK_WANDER_MIN := 0.7

## Longest wander timer (s) given after a successful unstick.
const UNSTICK_WANDER_MAX := 1.6

## Number of radial fallback rings searched when no hop distance worked.
const UNSTICK_RINGS := 8

## Radius growth per fallback ring (px); max reach = UNSTICK_RINGS * UNSTICK_RING_STEP.
const UNSTICK_RING_STEP := 8.0

## Sampling step (px) when measuring walkable run along a ray.
const CLEAR_RUN_STEP := 8.0

## Longest run measured (px); a ray clear this far reports exactly this value.
const CLEAR_RUN_MAX := 32.0

## Radius (px) used to find a ground item occupying a pad cell.
const PAD_ITEM_PROBE := 10.0

## Extra px past the carousel seat ring still treated as the ride (seats overhang the 2x2 pad).
const RIDE_SEAT_SLACK := 3.0

## Number of outward retries when no point on the reach ellipse is walkable.
const APPROACH_GROW_RINGS := 2

## Px added to the ellipse radii per outward retry.
const APPROACH_GROW_STEP := 8.0

## Px added around query_rect boxes so agents whose sprites straddle the edge are included.
const QUERY_RECT_PAD := 8.0

## Colony cap never drops below this many living thronglets.
const MIN_COLONY_CAP := 2

# TO-EVALUATE: May be a good idea to this feature based on each prop sprite size? If calculation too complex, we can do a lab to define each prop span (actionable area).
## Half-width / height (px) sampled for rocks, flowers, and stumps.
const SMALL_FEATURE_SPAN := Vector2(8.0, 14.0)

## Half-width / height (px) sampled for trees and other tall features.
const TALL_FEATURE_SPAN := Vector2(16.0, 52.0)

## Launch height for dropped carried loads and bug-tool bones (px).
const DROP_TOSS_AIR := 6.0

## Minimum upward speed of a dropped carried load (px/s).
const CARRY_DROP_VZ_MIN := 70.0

## Maximum upward speed of a dropped carried load (px/s).
const CARRY_DROP_VZ_MAX := 100.0

## Max horizontal speed per axis of a dropped carried load (px/s).
const CARRY_DROP_SPREAD := 28.0

## Minimum upward speed of a bone dropped by the bug tool (px/s).
const BONE_DROP_VZ_MIN := 80.0

## Maximum upward speed of a bone dropped by the bug tool (px/s).
const BONE_DROP_VZ_MAX := 110.0

## Max horizontal speed per axis of a bug-tool bone (px/s).
const BONE_DROP_SPREAD := 30.0

## Rising `ThrongA_Default_Ghost` pop after starve, rock crush, or void drop (s).
const GHOST_POP_LIFE := 2.0

## Default radius for has_living_peer (px).
const PEER_NEAR_R := 30.0

## Peer social is attempted once every this many frames per agent (staggered by id).
const PEER_TRY_EVERY := 75

## Chance an eligible peer-social attempt proceeds.
const PEER_TRY_P := 0.35

## Chance a peer social beat is a sing (vs talk).
const PEER_SING_P := 0.55

## Minimum initial wander timer for a new agent (s).
const INITIAL_WANDER_MIN := 0.2

## Maximum initial wander timer for a new agent (s).
const INITIAL_WANDER_MAX := 1.2

## Default sandbox island tier when none is given.
const SANDBOX_DEFAULT_TIER := 2

## Default number of early ore rocks seeded on the home chunk.
const EARLY_ORE_WANT := 12

## Random placement attempts for early ore rocks.
const EARLY_ORE_TRIES := 120

## Early ore rocks need this radius free of features and buildings (px).
const EARLY_ORE_CLEAR := 14.0

## Ore value of an early ore rock.
const EARLY_ORE_VALUE := 3

## Special-biome patch radius^2 as a fraction of (half chunk)^2.
const SPECIAL_PATCH_R2_FRAC := 0.72

## Campaign crowding check radius (cells) around a new tree.
const TREE_CROWD_REACH := 1

## Campaign crowding check radius (cells) around other non-node features.
const PROP_CROWD_REACH := 2

## RNG salt for the rare-prop roll in _scatter_one.
const SALT_RARE_PROP := 31

## Cumulative cut for a mega ore node.
const RARE_ORE_MEGA_CUT := 0.007

## Cumulative cut for a super ore node.
const RARE_ORE_SUPER_CUT := 0.009

## Cumulative cut for an ultra ore node.
const RARE_ORE_ULTRA_CUT := 0.011

## Cumulative cut for a campfire.
const RARE_FIRE_CUT := 0.014

## Cumulative cut for a totem.
const RARE_TOTEM_CUT := 0.017

## Ore value of a super ore node.
const ORE_SUPER_VALUE := 3

## Ore value of a mega ore node.
const ORE_MEGA_VALUE := 4

## Ore value of an ultra ore node.
const ORE_ULTRA_VALUE := 5

## RNG salt for the biome plain-rock roll.
const SALT_ROCK := 3

## RNG salt for the biome super-node roll.
const SALT_SUPER := 4

## RNG salt for the biome node roll.
const SALT_NODE := 5

## Mitosis charge drain multiplier (x dt) while needs are not all met.
const MITOSIS_CHARGE_DRAIN := 1.5

## Need-decay multiplier when moral is positive.
const DECAY_CARE_MUL := 0.9

## Need-decay multiplier when moral is negative.
const DECAY_HARD_MUL := 1.12

## Any need below this counts the agent as "freak".
const MOOD_FREAK_BELOW := 8.0

## Goo tile check runs when (frame + id) & mask == 0, i.e. every GOO_CHECK_STRIDE frames.
const GOO_CHECK_MASK := 7

## Damage multiplier compensating for the sparse goo check (= GOO_CHECK_MASK + 1).
const GOO_CHECK_STRIDE := 8.0

## Clean lost per second on goo.
const GOO_CLEAN_HIT := 0.9

## Fed lost per second on goo.
const GOO_FED_HIT := 0.35

## Bark roll runs when (frame + id) & mask == 0 (every 16 frames).
const BARK_CHECK_MASK := 15

## Nap roll runs every this many frames per agent (phased by id).
const SLEEP_CHECK_PERIOD := 180

## Chance per nap roll that a fully content idle agent falls asleep.
const SLEEP_CHANCE := 0.08

## Activity clip hold refreshed every tick while eating, bathing, riding or playing.
const ACT_HOLD := 0.55

## Floor applied with maxf() to keep sticky wash/play/work clips from lapsing.
const ACT_REFRESH_MIN := 0.35

## Wash clip hold while a shake timer runs.
const WASH_ACT_HOLD := 0.2

## Clip hold when entering a building visit (home, theatre, guest building).
const VISIT_ACT_HOLD := 0.4

## Clip hold after stepping out of a finished bath.
const BATH_EXIT_ACT := 0.35

## Work clip hold while hauling ore to a factory.
const HAUL_ACT_HOLD := 0.3

## Work clip hold while commuting to or digging at a mine.
const MINE_ACT_HOLD := 0.5

## Lifetime (s) of the clean sparkle pop after a bath.
const BATH_POP_LIFE := 0.9

## Walk speed (px/s) while a speed buff is active (vs sim.MOVE_SPEED).
const BUFF_SPEED := 36.0

## Search radius (px) for ground apples.
const FOOD_APPLE_RANGE := 240.0

## Search radius (px) for dwellings used as food or bath alternatives.
const HOME_SEEK_RANGE := 280.0

## A home wins over an apple only if it is closer by more than this (px).
const FOOD_HOME_BIAS := 8.0

## Distance (px) within which a claimed apple can be bitten.
const APPLE_BITE_R := 12.0

## Seconds per bite.
const APPLE_BITE_TIME := 0.45

## Hunger-time difference (s) below which two claimants tie on that criterion.
const FOOD_TIE_HUNGRY_T := 0.05

## Fed difference below which two claimants tie on that criterion.
const FOOD_TIE_FED := 0.5

## Distance (px) to an approach rim that counts as arrived for homes, tubs and rides.
const RIM_ARRIVE := 10.0

## Distance (px) to a ground item at which a hauler picks it up (reach area, not exact feet).
const PICKUP_R := 20.0

## Distance (px) to a mine approach spot at which the digger enters.
const MINE_ENTER_R := 8.0

## Items higher than this in the air (px) are not offered for pickup.
const ITEM_PICKUP_MAX_AIR := 4.0

## Score weight of angular separation from seated riders vs approach alignment.
const RIDE_SEP_WEIGHT := 100.0

## Px past the seat ring used to find a fallback exit spot when the rim is blocked.
const RIDE_EXIT_PAD := 10.0

## Px past the seat ring where the fixed boarding gate sits.
const RIDE_GATE_PAD := 14.0

## Px past the seat ring beyond which the agent is still approaching (not seated).
const RIDE_BOARD_SLACK := 2.0

## Distance (px) to the reserved gate at which the agent steps onto its seat.
const RIDE_GATE_ARRIVE := 5.0

## Radians per slot id used as a fallback approach angle when dead-centre on the hub
## (arbitrary spread so stacked agents pick different seats).
const RIDE_FALLBACK_ANG_STEP := 1.7

## Search radius (px) for carousels.
const FUN_ROUND_RANGE := 320.0

## Search radius (px) for free balls.
const FUN_BALL_RANGE := 260.0

## Search radius (px) for theatre / aura fun buildings.
const FUN_PLAY_RANGE := 320.0

## Interaction radius (px) for a carousel target.
const FUN_ROUND_R := 18.0

## Interaction radius (px) for a ball; sticky ball play walks back beyond this distance.
const BALL_PLAY_R := 16.0

## Interaction radius (px) for a show building (theatre).
const FUN_SHOW_R := 52.0

## Ball kick launch velocities (px/s): horizontal x, horizontal y, and vertical.
const BALL_KICK_VX := 96.0

## Ball kick launch velocity on the world Y axis (px/s).
const BALL_KICK_VY := 78.0

## Ball kick launch vertical velocity (px/s).
const BALL_KICK_VZ := 105.0

## Cooldown (s) before the same ball can be kicked again.
const BALL_KICK_REST := 0.7

## Px above the agent where the ball kick pop appears.
const BALL_KICK_POP_LIFT := 6.0

## While the ball rests, the kicker keeps chasing it if farther than this (px).
const BALL_DRIBBLE_MIN := 4.0

## Speed multiplier while chasing a resting ball.
const BALL_CHASE_SPEED_MUL := 1.15

## Distance (px) to the factory rim spot that counts as delivered (< SimAgentMove.HAUL_NEAR).
const HAUL_ARRIVE := 12.0

## Distance (px) to the factory anchor that also counts as delivered.
const HAUL_FACTORY_NEAR := 72.0

## Search radius (px) for mines.
const MINE_SEEK_RANGE := 360.0

## Max diggers (inside + assigned) per mine tier.
const MINE_DIG_CAP := 2

## Max diggers (inside + assigned) on a Mark II mine.
const MINE2_DIG_CAP := 6

## Heading magnitude above which an idle agent's facing ray is drawn.
const DEBUG_MOVING_MIN := 0.05

## Length (px) of the debug facing ray.
const DEBUG_HEADING_LEN := 28.0

## Squared px below which consecutive debug path points are merged.
const DEBUG_DEDUPE_SQ := 0.25

## Debug task priorities (only their ordering matters).
const PRIO_FOOD_URGENT := 1000.0

## Debug task priority while a thronglet is bathing.
const PRIO_IN_TUB := 950.0

## Debug task priority for an urgent clean seek.
const PRIO_CLEAN_URGENT := 900.0

## Debug task priority while a thronglet is carrying a haul.
const PRIO_HAUL_CARRYING := 800.0

## Debug task priority while a thronglet is on the roundabout.
const PRIO_ON_RIDE := 750.0

## Debug task priority for an urgent fun seek.
const PRIO_FUN_URGENT := 700.0

## Debug task priority for a thronglet assigned to a mine.
const PRIO_MINE_ASSIGNED := 550.0

## Debug task priority for seeking a mine.
const PRIO_MINE := 500.0

## Base priority for topping up any need between its seek threshold and NEED_OK.
const PRIO_TOPUP := 300.0

## Debug task priority for picking up a haul.
const PRIO_HAUL_PICKUP := 50.0

## Debug task priority for idle wander.
const PRIO_WANDER := 10.0

## Distance (px) of the far point fed to _move_cardinal_toward when drifting along a heading
## (2 tiles); only its direction matters, it just has to exceed one frame's step.
const MOVE_LOOKAHEAD := 32.0

## Squared length above which the current facing counts as a real heading for scoring.
const FACING_MIN_LEN_SQ := 0.2

## Goals within this many tiles count as "reached" when BFS has no better cell.
## SimAgentTick door/theatre rim checks use the same factor so arrivals agree with _walk.
const WALK_GIVE_UP_TILES := 1.25

## Minor-axis offset (px) ignored in free steering so straight walks do not zigzag.
const STEER_AXIS_DRIFT := 1.5

## Sampling step (px) for straight-line clearance checks in _axis_clear.
const AXIS_SAMPLE_STEP := 4.0

## Haul target closer than this skips the blocked-path scan (> SimAgentTick.HAUL_ARRIVE,
## ~1.25 tiles) so a hauler does not request a waypoint hop right as it arrives.
const HAUL_NEAR := 20.0

## Length (px) of a local haul waypoint hop; also caps the blocked-path scan distance
## (which _goal_path_blocked further clamps to GOAL_SCAN_MAX).
const HAUL_HOP := 56.0

## Seek time remaining above which the previous waypoint hop is kept (anti-flip).
const HAUL_HOP_KEEP_SEEK := 0.15

## A kept hop must still be at least this far away (px) to be worth keeping.
const HAUL_HOP_KEEP_MIN := 14.0

## Minimum alignment (dot) between the kept hop and the goal direction.
const HAUL_HOP_KEEP_DOT := 0.05

## Waypoint score weights: goal direction, distance gained, facing, inland and shore bias.
## Relative magnitudes.
const HAUL_W_GOAL_DIR := 3.0

## Haul waypoint score weight for distance gained toward the goal.
const HAUL_W_PROGRESS := 2.0

## Haul waypoint score weight for alignment with current facing.
const HAUL_W_FACING := 12.0

## Haul waypoint score weight for inland bias.
const HAUL_W_INLAND := 8.0

## Haul waypoint score weight for shore bias.
const HAUL_W_SHORE := 10.0

## Fallback inland hop length (px) when no ring hop is walkable.
const HAUL_INLAND_HOP := 48.0

## Px ahead probed for a blocker before continuing a wander heading.
const WANDER_PROBE := 12.0

## Chance per wander pick to stand still instead of walking.
const WANDER_PAUSE_CHANCE := 0.35

## Idle pause duration range (s) for a voluntary stop.
## Long enough for IDLE_CALM clips (HOLD_CONTENT / HOLD_IDLE ≈ 2.2–2.8s) to read.
const WANDER_PAUSE_MIN := 2.0

## Longest idle pause (s) for a voluntary stop.
const WANDER_PAUSE_MAX := 5.0

## Pause duration range (s) when no open direction exists (boxed in).
const WANDER_BOXED_MIN := 0.8

## Longest pause (s) when no open wander direction exists.
const WANDER_BOXED_MAX := 2.0

## Walk duration range (s) for a fresh wander heading.
const WANDER_WALK_MIN := 0.9

## Longest walk (s) on a fresh wander heading.
const WANDER_WALK_MAX := 2.8

## Pause chance / duration when needs are low — bored thronglets prefer standing.
const WANDER_LOW_PAUSE_CHANCE := 0.62

## Shortest idle pause (s) while needs are low.
const WANDER_LOW_PAUSE_MIN := 4.0

## Longest idle pause (s) while needs are low.
const WANDER_LOW_PAUSE_MAX := 9.0

## Shorter walk legs while low-mood so they do not pace for nothing.
const WANDER_LOW_WALK_MIN := 0.45

## Longest walk (s) while needs are low.
const WANDER_LOW_WALK_MAX := 1.3

## Comfort radius (px, ~1 tile). Neighbors inside this nudge idle wander apart.
const IDLE_SEP_R := 16.0

## Stronger repulsion inside this radius (px).
const IDLE_SEP_HARD_R := 10.0

## Cap neighbors scored per agent so dense crowds stay cheap.
const IDLE_SEP_MAX_N := 6

## How much repulsion blends into a fresh wander heading (0–1).
const IDLE_SEP_BLEND := 0.8

## Chance to refuse a voluntary pause when someone is inside IDLE_SEP_R.
const IDLE_SEP_SKIP_PAUSE := 0.9

## Short walk duration when breaking a crowded idle pause (s).
const IDLE_SEP_WALK_MIN := 0.55

## Longest walk (s) when breaking a crowded idle pause.
const IDLE_SEP_WALK_MAX := 1.2

## Chance to follow the shore push when one exists.
const CURIOUS_SHORE_CHANCE := 0.75

## Chance to head for a curiosity spot when one is found.
const CURIOUS_SPOT_CHANCE := 0.65

## Blend of random exploration vs inland bias for the fallback heading (sum 1.0).
const CURIOUS_EXPLORE_W := 0.8

## Inland bias weight of the fallback curiosity heading (pairs with CURIOUS_EXPLORE_W).
const CURIOUS_INLAND_W := 0.2

## Farthest building (px) considered a curiosity spot.
const CURIOSITY_MAX_DIST := 200.0

## Buildings closer than this (px) are ignored as already visited.
const CURIOSITY_MIN_DIST := 36.0

## Chance each in-range building is accepted while scanning.
const CURIOSITY_PICK_CHANCE := 0.4

## Distance range (px) of the random open-map point when no building is chosen.
const CURIOSITY_REACH_MIN := 48.0

## Farthest random open-map curiosity point (px) when no building is chosen.
const CURIOSITY_REACH_MAX := 130.0

## Probe radius (px) for water/blocker detection around the agent.
const SHORE_PROBE := 10.0

## Push weight for a solid blocker relative to water (1.0).
const SHORE_BLOCK_WEIGHT := 0.55

## World px of the island interior point used as the inland bias target
## (equals TILE * CHUNK / 2, i.e. the middle of chunk 0,0).
const ISLAND_CENTER := 256.0

## Minimum clear run (px) for the main 8-way pass; a 1-tile tree gap clears ~8px.
const OPEN_RUN_MIN := 6.0

## Minimum clear run (px) for the offset (22.5 deg) fallback pass.
const OPEN_RUN_MIN_OFFSET := 4.0

## Score weights for clear run length and alignment with the preferred bearing.
const OPEN_W_RUN := 2.5

## Open-heading score weight for alignment with the preferred bearing.
const OPEN_W_BEARING := 5.0

## Clear-run bonus (px) for the tangent matching the current facing (keeps peel side stable).
const SIDE_KEEP_BONUS := 6.0

## Default seconds replanned seeks are suppressed by _hold_avoid.
const AVOID_HOLD_DEFAULT := 0.2

## Hold (s) after committing to one axis at a convex corner.
const AVOID_CORNER_HOLD := 0.95

## Hold (s) after an unstick triggered from _move.
const AVOID_UNSTICK_HOLD := 1.1

## Probe offset (px) for convex-corner detection on diagonal steps.
const CORNER_PROBE := 4.0

## Max distance (px) scanned ahead by _goal_path_blocked.
const GOAL_SCAN_MAX := 40.0

## Scan step (px); spans shorter than one step only test the immediate corner.
const GOAL_SCAN_STEP := 4.0

## |dir| above this on one axis (with the other below DIR_MINOR) means a committed heading.
const DIR_DOMINANT := 0.7

## Axis magnitude at or below which a heading is not committed on that axis.
const DIR_MINOR := 0.3

## Dwelling guest cap.
const VISIT_DWELL_CAP := 4

## Dwelling base stay in seconds.
const VISIT_DWELL_STAY := 18.0

## Seconds before a guest may re-enter the same dwelling.
const VISIT_DWELL_COOL := 14.0

## Fed restored per second inside a dwelling.
const VISIT_DWELL_FED := 8.0

## Clean restored per second inside a dwelling.
const VISIT_DWELL_CLEAN := 8.0

## Fancy home guest cap (upgrade of the dwelling).
const VISIT_FANCY_CAP := 10

## Fancy home base stay in seconds.
const VISIT_FANCY_STAY := 24.0

## Seconds before a guest may re-enter the same fancy home.
const VISIT_FANCY_COOL := 12.0

## Fed restored per second inside a fancy home.
const VISIT_FANCY_FED := 10.0

## Clean restored per second inside a fancy home.
const VISIT_FANCY_CLEAN := 12.0

## Theatre audience cap.
const VISIT_THEATRE_CAP := 18

## Theatre show length in seconds.
const VISIT_THEATRE_STAY := 30.0

## Seconds before a guest may re-enter the same theatre.
const VISIT_THEATRE_COOL := 10.0

## Amusement restored per second while watching a show.
const VISIT_THEATRE_FUN := 9.0

## Simultaneous diggers in a basic mine.
const VISIT_MINE_CAP := 2

## Seconds before a digger may re-enter the same basic mine.
const VISIT_MINE_COOL := 0.6

## Simultaneous diggers in an upgraded mine.
const VISIT_MINE2_CAP := 6

## Upgraded mine dig time as a fraction of MINE_DIG_TIME.
const VISIT_MINE2_STAY_MUL := 0.7

## Seconds before a digger may re-enter the same upgraded mine.
const VISIT_MINE2_COOL := 0.4

## Re-entry cooldown used when a building kind has no visit rule.
const VISIT_COOL_DEFAULT := 8.0

## Buff timer kept topped up while a guest gains fun inside a visit building.
const VISIT_FUN_BUFF := 1.2

## Default fed / fun / clean threshold before an agent may start ACT_WORK.
const WORK_NEED := 50.0

## Distance a guest is pushed out from a building on exit (~1.4 tiles).
const PUSH_OUT_DIST := 22.0

## Clear radius required when placing a building of unknown kind (< one tile).
const BUILDING_SPOT_CLEAR := 14.0

## Max distance at which an agent looks for a bathtub.
const TUB_SEEK_MAX := 280.0

## Occupant within this distance of the tub counts as soaking (tub animates).
const TUB_ACTIVE_R := 22.0

## Roundabout seat claims are kept for claimers within this distance of the center.
const RIDE_CLAIM_KEEP_R := 40.0

## Attempts to find valid landing ground before falling back.
const APPLE_LAND_TRIES := 8

## Initial growth of a newly sprouted fruit (1.0 = ripe).
const APPLE_FRUIT_START := 0.15

## Fruit growth per second toward ripe (1.0).
const APPLE_GROW_RATE := 0.28

## Seconds between ripe fruit drops.
const APPLE_DROP_INTERVAL := 2.2

## Radius around the tree scanned for apples already on the ground.
const APPLE_GROUND_R := 36.0

## Tree stops dropping while this many apples lie within APPLE_GROUND_R.
const APPLE_GROUND_MAX := 4

## Vertical offset of the gem pop icon above a factory.
const GEM_POP_LIFT := 6.0

## Goo spill amount from an upgraded factory (basic spills 1).
const FACTORY2_GOO_SPILL := 2

## Factory timer when idle or after the buffer empties.
const FACTORY_IDLE_TIMER := 0.25

## Seconds of burning before an incinerating factory consumes a corpse.
const INCINERATE_BURN_T := 3.0

## Radius in which an incinerating factory pulls the nearest corpse.
const INCINERATE_R := 90.0

## Gems per incinerated corpse.
const INCINERATE_GEMS := 3

## Ore value from an upgraded mine on a tier-2 node.
const MINE2_SUPER_VALUE := 3

## Ore value for mine/node combinations without a specific rule.
const MINE_VALUE_DEFAULT := 2

## Minimum act timer kept on agents marked by an aura.
const AURA_ACT_HOLD := 0.35

## Fixed RNG seed for smoke, shot, and save-perf runs so captures are reproducible.
const TEST_WORLD_SEED := 12345

## Single-step dt (s) for one-shot deliver / building-tick calls in the factory and mine checks.
const DELIVER_DT := 0.05

## Coarse sim step dt (s) for smoke checks (mitosis loop, mine seek, ore deliver, ride).
const SMOKE_DT := 0.2

## Per-step dt (s) for the tree-corner and water-cove walk checks.
const WALK_DT := 0.08

## Max dialogue choices taken while draining a talk modal before giving up.
const MODAL_GUARD := 80

## Max egg steps while waiting for a hatch to finish (well over its ~1 s of stages).
const HATCH_GUARD := 60

## Max dialogue choices taken while draining modals after the super-island expansion.
const MODAL_DRAIN_GUARD := 128

## Max SMOKE_DT steps to wait for the first mitosis.
const MITOSIS_MAX_STEPS := 40

## Comfortable need level (above Constants.NEED_OK) for mine-check fixtures.
const NEED_HEALTHY := 90.0

## Tolerance (px) for "feature sits on the snap grid".
const GRID_EPS := 0.01

## Walk steps toward the blocking tree in the tree-corner check.
const CORNER_WALK_STEPS := 90

## Min distance (px) the walker must slide past the tree corner, else "stuck".
const CORNER_MIN_PROGRESS := 12.0

## Walk steps toward the water in the water-cove check.
const COVE_WALK_STEPS := 120

## Min distance (px) the walker must slide along the water corner, else "stuck".
const COVE_MIN_PROGRESS := 28.0

## Slack (px) beyond the ride radius before a rider counts as off the roundabout pad.
const RIDE_PAD_SLACK := 6.0

## Second factory for the split check must sit at least this far (px) from the first.
const FACTORY_SPLIT_MIN_GAP := 160.0

## Smoke market scan window (px), clear of the tree-corner patch near (140, 140).
const SMOKE_MARKET_SCAN_MIN := 224

## Far edge (px) of the smoke market placement scan.
const SMOKE_MARKET_SCAN_MAX := 480

## Item physics steps (of WALK_DT) for a pad-shoved item to settle outside the pad.
const PAD_SHOVE_STEPS := 40

## Frames to let the view settle before most shot captures.
const SETTLE_FRAMES := 8

## Camera zoom for the live-world dirt shot, close enough to read the dirt.
const DIRT_WORLD_ZOOM := 3.0

## 1 / sqrt(2): iso half-height factor of a square span (half-width uses sqrt(2)).
const INV_SQRT2 := 0.70710678

## Frames an apple-bite shot phase may wait before failing.
const APPLE_TIMEOUT_FRAMES := 1200

## Lifetime (s) of barks injected for shots; long enough to outlast the capture.
const SHOT_BARK_T := 30.0

## Tolerance (rad) on roundabout rider separation vs. PI (riders opposite).
const ROUND_SEP_TOL := 0.12

## Frames each dev-bench effect plays before its fx_*.png capture.
const FX_WAIT_FRAMES := 24

## Effect ticks run when switching effect, before capture frames start.
const FX_PREROLL_STEPS := 40

## Age (s) the factory prize badge is held at for its shot: past the fade-in and gem flash.
const FACTORY_PRIZE_AGE := 0.35

## dt (s) per effect pre-roll tick.
const FX_PREROLL_DT := 0.05

## Expected Happy_Walk sprite scale in the ball-kick shot.
const HAPPY_WALK_SCALE := 0.4

## Tolerance on the Happy_Walk sprite scale check.
const HAPPY_WALK_SCALE_TOL := 0.01

## Seconds into the discovery window hold before the capture.
const DISCOVERY_SETTLE_T := 0.3

## Discovery strip: frames between samples, samples kept while the line holds, the
## screen area sampled (top right, 1280x720 px) and samples per sheet row.
const DISCOVERY_STRIP_EVERY := 2

## Discovery strip samples kept while the line holds.
const DISCOVERY_STRIP_HOLD_KEEP := 2

## Screen area sampled for the discovery strip (top right, 1280x720 px).
const DISCOVERY_STRIP_AREA := Rect2i(860, 0, 420, 190)

## Discovery strip samples per sheet row.
const DISCOVERY_STRIP_COLS := 6

## Frames a story talk node rests after its text is typed out, so the buttons lay out.
const STORY_SETTLE_FRAMES := 6

## Scene ticks per hello-discovery shot frame, so the cinematic reaches the help choice.
const HELLO_DISCOVERY_TICKS := 12

## Scene dt (s) for those ticks.
const HELLO_DISCOVERY_DT := 0.08

## Frames the hello-discovery shot may run before failing.
const HELLO_DISCOVERY_TIMEOUT := 900

## Unlock cards captured by --shot-unlock-card: two plain gifts, the corrupted bug, a
## market buy.
const UNLOCK_CARD_SHOTS := [
	"apple_tree", "flower", "bug", "theatre", "sculpture_wood", "sculpture_bone"
]

## Frames each unlock card runs before its capture (the bug card has settled by then).
const UNLOCK_CARD_SHOT_FRAMES := 150

## Strip passes after the stills, saved as shots/unlock_card_strip_<key>_open.png and
## _close.png, frames left to right. [code]open[/code]: 60 fps ticks captured after the
## card is queued; [code]flashes[/code]: also add the first tick of each kind of glitch of
## the settled corrupted card; [code]close[/code]: ticks after Continue, which is pressed
## once the open captures are done; [code]reach[/code]: viewport px left of the card's
## place the frames keep (the corrupted card shows up stuck to the left).
const UNLOCK_CARD_STRIPS := [
	{
		"key": "apple_tree",
		"open": [3, 7, 13, 17, 23, 40],
		"close": [0, 6, 12, 16, 20, 24],
		"reach": 12,
	},
	{
		"key": "bug",
		"open": [4, 20, 40, 44, 52, 60, 66, 72, 84, 120],
		"flashes": true,
		"close": [0, 6, 12, 16, 20, 24],
		"reach": 112,
	},
]

## Most ticks a strip pass waits for the glitches of the corrupted card.
const UNLOCK_CARD_FLASH_WAIT := 900

## Viewport px kept right of the card's place in strip frames.
const UNLOCK_CARD_STRIP_REACH_RIGHT := 12

## Frames per strip row.
const UNLOCK_CARD_STRIP_COLUMNS := 6

## Seconds per tick.
const UNLOCK_CARD_TICK := 1.0 / 60.0

## Crop size (px) for each cell in a carry animation strip.
const CARRY_STRIP_CELL := 288

## Walk frames captured for LiftPropWalk / mito-walk strips.
const CARRY_WALK_FRAMES := 6

## Mitosis charge frames captured along the sheet.
const CARRY_MITO_FRAMES := 8

## Carry storyboard phase that plays the split sheet, then the two thronglets it leaves.
const CARRY_SPLIT_PHASE := 7

## Default thronglet count when --perf-count is omitted.
const PERF_BENCH_DEFAULT_COUNT := 50

## Default thronglet count when --pick-count is omitted.
const PICK_ZOOM_REPRO_DEFAULT_COUNT := 5000

## Default per-zoom sampling duration in seconds.
const PERF_BENCH_DEFAULT_SECONDS := 4.0

## Default sampling duration per zoom case for save perf.
const SAVE_PERF_DEFAULT_SECONDS := 3.0

## Idle time after spawn before FPS sampling begins.
const PERF_BENCH_WARMUP_SECONDS := 1.0

## Delay after load before FPS measurement starts.
const SAVE_PERF_WARMUP_SECONDS := 1.5

## Seconds after boot before the pick charge-area is armed.
const PICK_ZOOM_REPRO_WARMUP_SECONDS := 0.8

## Seconds skipped at the start of each zoom case so camera settle does not poison fps_min.
const SETTLE_SKIP_SECONDS := 0.5

## Percentile fraction reported as "p1" (1st percentile FPS).
const LOW_PERCENTILE := 0.01

## Living count from which the strictest FPS gate applies.
const HUGE_COLONY := 50000

## Living count from which the mid-tier FPS gates apply.
const LARGE_COLONY := 5000

## Required average FPS (zoom_mid and zoom_out) at HUGE_COLONY and above.
const FPS_NEED_HUGE := 100.0

## Required zoom_mid average FPS at LARGE_COLONY and above.
const MID_FPS_NEED_LARGE := 70.0

## Required zoom_mid average FPS below LARGE_COLONY.
const MID_FPS_NEED_SMALL := 55.0

## Required zoom_out average FPS at LARGE_COLONY and above.
const OUT_FPS_NEED_LARGE := 60.0

## Required zoom_out average FPS below LARGE_COLONY.
const OUT_FPS_NEED_SMALL := 45.0

## Required 1st-percentile FPS per case when living reaches Constants.MAX_SLOTS.
const CAP_P1_FPS_NEED := 90.0

## Process exit code when the FPS gates fail.
const FAIL_EXIT_CODE := 2

## Smallest panel size while resizing, in viewport pixels.
const MIN_SIZE := Vector2(48, 32)

## How much of the panel must stay inside the view after a move.
const KEEP_VISIBLE := 24.0

## Scale limits and wheel step.
const LAB_FLOAT_SCALE_MIN := 0.5

## Frame scale at the start of a grow and the end of a shrink.
const FRAME_MORPH_SCALE_MIN := 0.06

## Largest scale a floating lab panel may use.
const SCALE_MAX := 1.5

## Wheel step when scaling a floating lab panel.
const LAB_FLOAT_SCALE_STEP := 0.1

## Arrow step for scale spins.
const DEV_BENCH_SCALE_STEP := 0.05

## Seconds into a step for its screenshot (the wood frame takes 0.5 s to grow).
const STEP_SHOT_T := 0.9

## Seconds into a tap or bubble step before the director taps.
const TUTORIAL_SHOTS_TAP_T := 1.8

## Seconds per pose of the thronglet tap (PointA, then PointB).
const TUTORIAL_HAND_TAP_T := 1.0

## Seconds a step may run before the director gives up on it.
const STEP_TIMEOUT := 40.0

## Runs after every other node's _process, where the engine would normally draw.
const LAST_PRIORITY := 1 << 30

## Window position beyond any monitor. The OS keeps a framed window's edge on screen, so the
## window moves before it loses its frame (only that edge shows while the game loads) and
## again once borderless, which no longer holds it on screen.
const OFF_SCREEN := Vector2i(-20000, -20000)

## Camera zoom applied when the starter-pen lab opens.
const STARTER_PEN_LAB_LAB_ZOOM := 1.55

## Camera zoom applied when the carousel lab opens.
const DEV_BENCH_LAB_ZOOM := 1.6

## Camera zoom applied when the cinematic lab opens.
const CINEMATIC_LAB_LAB_ZOOM := 2.4

## Camera zoom applied when the sculpture lab opens.
const SCULPTURE_LAB_LAB_ZOOM := 2.4

## Camera zoom for dirt review.
const DIRT_LAB_LAB_ZOOM := 3.0

## Draw z_index of the starter-pen lab placement ghost.
const GHOST_Z := 6

## World scale multiplier when staging effect previews.
const EFFECT_PREVIEW_SCALE := 8.0

## Pad cell the camera centers on when the carousel lab opens.
const LAB_CAM_CELL := Vector2i(12, 18)

## Draw z_index of the bench overlay node.
const BENCH_Z := 6

## Alpha of the palette drag ghost prop.
const GHOST_ALPHA := 0.45

## World-unit margin around the camera view when listing grid cells to draw.
const VIEW_CELL_MARGIN := 24.0

## Fixed width of the prop icon palette rail.
const PROP_RAIL_WIDTH := 56.0

## Height in px of spin boxes and option buttons.
const CONTROL_H := 22

## Minimum size of inspector spin boxes.
const DEV_BENCH_SPIN_SIZE := Vector2(52, CONTROL_H)

## Minimum size of cinematic-lab spin boxes.
const CINEMATIC_LAB_SPIN_SIZE := Vector2(64, CONTROL_H)

## Minimum size of edit spin boxes.
const PATH_LAB_SPIN_SIZE := Vector2(52, CONTROL_H)

## Minimum size of edit spin boxes.
const ISLAND_LAB_SPIN_SIZE := Vector2(64, CONTROL_H)

## Spin box size.
const DIRT_LAB_SPIN_SIZE := Vector2(52, CONTROL_H)

## Width of the one-letter label beside an inspector spin.
const PAIR_LABEL_W := 16

## Square size of prop palette icon buttons.
const ICON_BUTTON_SIZE := Vector2(32, 32)

## Minimum height of text rows in clip/effect lists.
const DEV_BENCH_LIST_ROW_H := 20

## Minimum height of cinematic-lab list rows.
const CINEMATIC_LAB_LIST_ROW_H := 22

## Minimum height of clip list rows.
const DIRT_LAB_LIST_ROW_H := 20

## Label column width in carousel lab rows.
const LAB_LABEL_W := 54

## Arrow step for the FPS spin.
const FPS_STEP := 0.5

## Modulate for the armed/selected palette entry.
const DEV_BENCH_SELECTED_TINT := Color(1, 0.86, 0.4)

## Tint for the selected cinematic-lab list entry.
const CINEMATIC_LAB_SELECTED_TINT := Color(0.55, 0.85, 1.0)

## Tint for the selected clip button.
const DIRT_LAB_SELECTED_TINT := Color(0.55, 0.85, 1.0)

## Modulate for palette entries with unsaved tune edits.
const DIRTY_TINT := Color(0.65, 1.0, 0.7)

## Footprint outline when a move or drop would not fit.
const BLOCKED_EDGE := Color(1.0, 0.35, 0.3, 0.95)

## Effect radius ring color.
const EFFECT_RING_COLOR := Color(1.0, 0.75, 0.15, 1.0)

## Effect radius ring line width.
const EFFECT_RING_W := 2.4

## Effect radius ring z_index (absolute).
const EFFECT_RING_Z := 12

## Segments used to draw effect and carousel rings.
const RING_STEPS := 36

## Segments used to draw a prop's reach ellipse.
const REACH_STEPS := 28

## Idle blink clock rate (ticks per second).
const BLINK_RATE := 2.0

## Ticks per idle blink cycle.
const BLINK_CYCLE := 5

## Tick in the cycle that shows the blink clip.
const BLINK_PHASE := 4

## Egg item preview frame rate.
const EGG_FPS := 4.0

## Frames in the egg item sheet loop.
const EGG_FRAMES := 14

## Roundabout structure preview frame rate.
const ROUND_FPS := 8.0

## Flower structure preview frame rate.
const FLOWER_FPS := 6.0

## Bath clip frame rate in the effect preview.
const BATH_FPS := 4.0

## First bath frame fully soaked (uses TUB_SOAK_LIFT).
const BATH_SOAK_FRAME := 5

## Frame span over which bath lift eases from enter to soak.
const BATH_ENTER_SPAN := 4.0

## Screen-Y sort bias so the thronglet draws over its pad.
const SORT_LIFT := 8.0

## Sort bias of clean sparkles above the thronglet.
const SPARKLE_SORT := 0.4

## Per-slot sort step so carousel riders keep a stable order.
const RIDER_SORT_STEP := 0.01

## Clamp on per-frame dt in the anim strip player (s).
const MAX_FRAME_DT := 0.1

## Neutral staged need for the "need" effect and startup.
const NEED_MID := 50.0

## Staged high need for needs the effect does not touch.
const NEED_HIGH := 70.0

## Staged need for effects without a preset.
const NEED_NEUTRAL := 40.0

## Tolerance when checking a need reached its target.
const NEED_EPS := 0.01

## Seconds full before the eat preview drops fed again.
const EAT_REFILL_DELAY := 1.2

## Seconds between ball-play fun pulses.
const BALL_PULSE := 1.2

## Seconds between sponge strokes.
const SPONGE_PULSE := 0.35

## Fraction of the sponge stroke gain applied per pulse (tuned visually).
const SPONGE_GAIN_SCALE := 0.25

## Seconds clean before the mop preview drops clean again.
const MOP_REFILL_DELAY := 1.5

## Cells around the stage thronglet painted with goo.
const GOO_SPILL := 2

## Need gauge z_index.
const GAUGE_Z := 20

## Number of need gauge rows (fed, fun, clean).
const GAUGE_COUNT := 3

## Vertical px between need gauge rows.
const GAUGE_ROW_H := 18.0

## Size of a full need gauge bar.
const GAUGE_BAR_SIZE := Vector2(90, 10)

## Screen offset of the need gauge from the thronglet.
const GAUGE_OFFSET := Vector2(-20, -56)

## Spin range for the carousel center offset (world units).
const LAB_CENTER_SPIN := 64

## Max for lab count spins (slots, wave size, boarding).
const LAB_COUNT_MAX := 12

## Max for lab timing spins (s).
const LAB_TIME_MAX := 30.0

## Arrow step for lab timing spins (s).
const LAB_TIME_STEP := 0.25

## Center offset used when the cfg array is malformed.
const LAB_OFFSET_FALLBACK := 12.0

## Seat spacing used when cfg spacing is negative.
const LAB_SPACING_FALLBACK := 12.0

## Default seat ring radius.
const LAB_RADIUS := 4.0

## Default seconds between admissions in interval mode.
const LAB_INTERVAL := 2.0

## Default pause between waves (s).
const LAB_WAVE_PAUSE := 4.0

## Default number of agents to spawn.
const LAB_SPAWN_COUNT := 6

## Default spawn ring radius around the carousel.
const LAB_RING_RADIUS := 80.0

## Default fun of spawned and re-entering agents.
const LAB_START_FUN := 20.0

## Min spawn ring radius jitter factor.
const LAB_RING_JITTER_MIN := 0.7

## Max spawn ring radius jitter factor.
const LAB_RING_JITTER_MAX := 1.1

## Random queue_t jitter for fresh spawns (s).
const LAB_QUEUE_JITTER := 0.1

## Random queue_t jitter for re-entering agents (s).
const LAB_REENTER_JITTER := 0.2

## Minimum gap between admissions in continuous mode (s).
const LAB_CONTINUOUS_GAP := 0.15

## Admission budget when the queue is off (effectively unlimited).
const LAB_ADMIT_ANY := 99

## Distance past the ring radius where exiting riders walk to.
const LAB_EXIT_CLEAR := 28.0

## Exit target offset from center when none was set.
const LAB_EXIT_FALLBACK := Vector2(0, 40)

## Walk speed of exiting agents.
const LAB_EXIT_SPEED := 34.0

## Distance to exit target that counts as arrived.
const LAB_EXIT_ARRIVE := 3.0

## Cooldown after exiting before re-entering (s).
const LAB_COOLDOWN := 1.5

## Walk speed of boarding agents.
const LAB_BOARD_SPEED := 32.0

## Distance to seat that counts as mounted.
const LAB_SEAT_ARRIVE := 1.5

## Walk speed of queuing agents.
const LAB_QUEUE_SPEED := 22.0

## Walk speed of agents holding near a seat.
const LAB_HOLD_SPEED := 20.0

## Agents farther than this from their seat walk to the hold point.
const LAB_HOLD_DIST := 14.0

## Hold point distance outside the seat.
const LAB_APPROACH := 10.0

## Queue ring rows (agents stagger by idx % rows).
const LAB_QUEUE_ROWS := 3

## Seatless queue ring gap past the ring radius.
const LAB_QUEUE_GAP := 34.0

## Seatless queue ring spacing between rows.
const LAB_QUEUE_ROW := 8.0

## Waiting (queue on) ring gap past the ring radius.
const LAB_WAIT_GAP := 40.0

## Waiting (queue on) ring spacing between rows.
const LAB_WAIT_ROW := 10.0

## Sprite lift of riding agents.
const LAB_RIDE_LIFT := 2.0

## Click pick radius for lab agents.
const LAB_PICK_AGENT := 18.0

## Click pick radius for the carousel center or base.
const LAB_PICK_CAROUSEL := 28.0

## Fixed step for single-stepping the paused lab (s).
const LAB_FIXED_DT := 1.0 / 30.0

## Vector lengths below this count as zero.
const DIR_EPS := 0.001

## Screen-X threshold before flipping a walking sprite.
const FLIP_EPS := 0.01

## Seat radius denominator below this is treated as degenerate.
const SEAT_DENOM_EPS := 0.0001

## Reserved uid for the staged effect thronglet instance.
const EFFECT_ACTIVE_UID := -2

## Cell offsets of the two swarm joiners around the cinematic-lab speaker.
const SWARM_OFFSETS := [Vector2i(2, 0), Vector2i(-2, 1)]

## Spawn offsets for talk joiners: left, right, then the back row, matching hello walk-in.
const CAST_RING := [
	Vector2i(-3, 0),
	Vector2i(3, 0),
	Vector2i(-1, -3),
	Vector2i(1, -3),
	Vector2i(-4, 1),
	Vector2i(4, 1),
	Vector2i(0, -4),
]

## Tint for a cinematic-lab control that is holding playback.
const HOLD_TINT := Color(1.0, 0.85, 0.35)

## World-layer ghost for the selected beat's move destination.
const MOVE_GHOST_Z := 6

## Stroke width of the cinematic-lab move destination line.
const MOVE_LINE_W := 2.0

## Color of the cinematic-lab move destination line.
const MOVE_LINE_COLOR := Color(0.35, 0.95, 0.55, 0.9)

## Fill color of the cinematic-lab move destination mark.
const MOVE_MARK_FILL := Color(0.35, 0.95, 0.55, 0.4)

## Edge color of the cinematic-lab move destination mark.
const MOVE_MARK_EDGE := Color(0.2, 1.0, 0.45, 0.95)

## Screen scale of the cinematic-lab move destination mark.
const MOVE_MARK_SCALE := 7.0

## Screen scale of the cinematic-lab move start mark.
const MOVE_START_SCALE := 3.5

## Story-beat when-keys the cinematic lab offers in its picker.
const WHEN_TAGS := [
	"time",
	"peak",
	"monolith",
	"unlocked",
	"noted",
	"part_two",
	"built",
	"sculpted",
	"trees",
	"corpse"
]

## Canvas z_index of the cinematic-lab talk preview.
const TALK_LAB_Z := 60

## Process exit code when the save slot fails to load.
const LOAD_FAIL_EXIT_CODE := 2

## Max living agents averaged for the camera focus centroid.
const FOCUS_SAMPLE_MAX := 64

## Lab frames before each shot: live build, then the bar held at half.
const SHOT_LIVE_FRAMES := 420

## Lab frames the sculpture bar is held at half before the half shot.
const SHOT_HALF_FRAMES := 30

## Spin rows of the bar panel: layout key, label, min, max, step.
const SPIN_ROWS := [
	["line_x", "Línea X", -200.0, 200.0, 0.5],
	["line_y", "Línea Y", -200.0, 200.0, 0.5],
	["line_size", "Línea tam.", 1.0, 100.0, 0.5],
	["bar_x", "Barra X", -200.0, 200.0, 0.5],
	["bar_y", "Barra Y", -200.0, 200.0, 0.5],
	["bar_w", "Barra ancho", 4.0, 300.0, 0.5],
	["bar_h", "Barra alto", 1.0, 40.0, 0.5],
]

## Default gap between rail right edge and bar left edge.
const GAP := 8.0

## Draw z_index of a lab overlay node.
const LAB_Z := 7

## Separation in px between controls in lab action rows.
const ROW_SEP := 4

## Typing precision of non-integer spins.
const SPIN_FINE_STEP := 0.01

## Minimum grid coordinate for valid prop placement cells on a lab pad.
const PAD_MIN := -8

## Maximum grid coordinate for valid prop placement cells on a lab pad.
const PAD_MAX := 40

## Square size of frame strip buttons.
const FRAME_BUTTON_SIZE := Vector2(28, 28)

## Minimum height of the frame strip scroller.
const FRAME_STRIP_H := 32

## Thin-mask gallery origin (4×4 clusters of 3×3 stubs).
const GALLERY_ORIGIN := Vector2i(2, 6)

## Cell stride between thin gallery clusters.
const CLUSTER_STRIDE := 4

## Filled plaza demos origin (2x2, 2x3, 3x3, 4x4, 2x5).
const FILL_ORIGIN := Vector2i(2, 24)

## Gap between fill demos in cells.
const FILL_GAP := 2

## Paint playground origin.
const PAINT_ORIGIN := Vector2i(22, 8)

## Paint playground size in cells.
const PAINT_SIZE := Vector2i(14, 14)

## Gallery clusters per row.
const GALLERY_COLS := 4

## Highlight cell that matches nothing (no forced piece).
const NO_HIGHLIGHT := Vector2i(-999, -999)

## Max quarter-turn rotation index for a piece.
const ROT_MAX := 3

## Screen offset of a cell caption above its cell.
const CAPTION_LIFT := Vector2(0, -22)

## Font size of cell captions.
const CAPTION_FONT := 10

## Font size of section titles.
const TITLE_FONT := 12

## Drop shadow color behind captions and titles.
const TEXT_SHADOW := Color(0, 0, 0, 0.85)

## Drop shadow offset behind captions and titles.
const SHADOW_OFFSET := Vector2(1, 1)

## Outline color of fill demo cells.
const FILL_DEMO_EDGE := Color(1.0, 0.7, 0.25, 0.35)

## Ordered fill plaza demos: solid rects + stepped 2x2+stub (T → tile 14).
const FILL_DEMOS := [
	{"label": "2x2", "size": Vector2i(2, 2)},
	{"label": "2x3", "size": Vector2i(2, 3)},
	{"label": "3x2", "size": Vector2i(3, 2)},
	{"label": "3x3", "size": Vector2i(3, 3)},
	{"label": "2x5", "size": Vector2i(2, 5)},
	{"label": "4x4", "size": Vector2i(4, 4)},
	{
		"label": "2x2+E",
		"cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 0)]
	},
	{
		"label": "2x2+S",
		"cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2)]
	},
	# Stub east vs west of bottom row → fill_t_s_nw vs fill_t_s_ne (not the same tile).
	{
		"label": "2x2+Ebot",
		"cells":
		[
			Vector2i(0, 0),
			Vector2i(1, 0),
			Vector2i(0, 1),
			Vector2i(1, 1),
			Vector2i(2, 1),
		]
	},
	{
		"label": "2x2+Wbot",
		"cells":
		[
			Vector2i(1, 0),
			Vector2i(2, 0),
			Vector2i(0, 1),
			Vector2i(1, 1),
			Vector2i(2, 1),
		]
	},
	# 2x2 + east+south stubs off SE corner → fill_bend_nw (tile 12).
	{
		"label": "2x2+ES",
		"cells":
		[
			Vector2i(0, 0),
			Vector2i(1, 0),
			Vector2i(0, 1),
			Vector2i(1, 1),
			Vector2i(2, 1),
			Vector2i(1, 2),
		]
	},
	# Middle of a 3-row / offset sandwich → fill_pipe (tile 11), not solid 8.
	{
		"label": "pipeW",
		"cells":
		[
			Vector2i(0, 0),
			Vector2i(1, 0),
			Vector2i(0, 1),
			Vector2i(1, 1),
			Vector2i(2, 1),
			Vector2i(0, 2),
			Vector2i(1, 2),
		]
	},
	{
		"label": "pipeE",
		"cells":
		[
			Vector2i(1, 0),
			Vector2i(2, 0),
			Vector2i(0, 1),
			Vector2i(1, 1),
			Vector2i(2, 1),
			Vector2i(1, 2),
			Vector2i(2, 2),
		]
	},
]

## debug_perf_busy scale used to populate the island before the repro.
const BUSY_SCALE := 2

## Seconds the charge-area is held before the pick fires.
const HOLD_SECONDS := 1.2

## Seconds after the pick fires before the repro exits OK.
const AFTER_SECONDS := 1.0

## Frames between hold-phase progress logs.
const LOG_EVERY_FRAMES := 30

## Y/X radius ratio of the forced charge-area ellipse (repro value; rationale not documented).
const CHARGE_Y_RATIO := 0.82

## Point count of the forced charge-area ellipse.
const CHARGE_STEPS := 48

## Debounce ms before preview rebuild after a spin edit.
const PREVIEW_DEBOUNCE_MS := 80

## Cell span above which rebuild yields to keep the UI thread responsive.
const PREVIEW_YIELD_SPAN := 64

## Rows between process_frame yields on large previews.
const PREVIEW_YIELD_ROWS := 8

## Camera pad cell for the island preview (island mid at cell 16,16).
const CAM_CELL := Vector2i(16, 16)

## Base camera zoom at default reach (~170px).
const CAM_ZOOM_BASE := 1.35

## Floor zoom for infinite tiers (bypasses gameplay CameraRig.ZOOM_MIN).
const CAM_ZOOM_MIN := 0.08

## Reference reach used to scale camera zoom.
const REACH_ZOOM_REF := 170.0

## Tint for clips whose dirt is empty or fully static.
const WARN_TINT := Color(1.0, 0.72, 0.35)

## Camera zoom used by the screenshot harness.
const SHOT_ZOOM := 3.0

## Thronglets spawned by the F8 debug hotkey.
const DEBUG_SPAWN_COUNT := 10000

## Guided introduction steps in play order.
## Keys per step:
## - id: unique step id, saved in the game file.
## - wait: "tap" (the player taps the wood sign or frame), "bubble" (any tap once the
##   subject's speech bubble is open) or the sim event that ends the step. Framed signs
##   that share a scene advance on tap; the last step before a different scene dismisses
##   the sign/bubble on tap and only then advances once that scene reaches its last beat.
## - line: optional [LineBook table, row] shown on the wood sign.
## - frame: true while the wood frame is shown.
## - subject: what the wood frame looks at: "egg" or "first" (the first thronglet).
## - bubble: Catalog icon shown in a tappable speech bubble over the subject.
## - scene: ThrongCinematics sequence the subject plays while the step runs. A step with
##   the same scene as the one before keeps it playing. Scene beats own locomotion for
##   matching who (optional beat "move"); the subject does not wander during the scene.
## - still: true keeps the subject in place; "all" keeps every thronglet in place.
## - wait "living" ends the step when the colony has "count" living thronglets.
## - glitch: seconds of screen glitch started when the step begins.
## - wait "pen_open" ends when a gate rock leaves its slot; "escaped" when a thronglet is
##   out of the clearing (TutorialPen).
## - goal_row: [LineBook table, row] goal banner text during the step.
## - camera: "gate" pans the camera to the clearing's rock gate when the step starts.
## - bursts: seconds into the step at which a short screen glitch plays.
## - hand "pinch": the hand pinches a gate rock.
## - kit_shown: false hides the kit button and tray while the HUD shows.
## - wait "time" ends the step after "time" seconds.
## - unlock: kit unlock key granted when the step starts; it gets a "!" badge until used.
## - kit: true opens the kit when the HUD comes back for the step.
## - hand: tutorial hand. "drag" (drag the step's unlock item and release it beside the
##   subject) and "scrub" (drag it onto the subject and scrub) point at the kit button
##   while the kit is closed; "tap" points at the subject and taps it.
## - low: subject need ("fed", "amused" or "clean") dropped below the seek threshold when
##   the step starts, so the thronglet wants the item.
## - goal: true shows the goal banner during the step (it always shows once the tutorial
##   is over).
## - refocus: true moves the wood frame onto the subject when the step starts.
## - panel: [LineBook table, row] question of the Yes/No panel; the step waits "accepted".
## - hud: true shows the HUD (population, goal, kit) while the step runs. Without it the
##   HUD is hidden when the step has a frame or a line, and shown otherwise.
const STEPS := [
	{"id": "egg", "wait": "egg_hatched", "frame": true, "subject": "egg"},
	{
		"id": "intro_creature",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 0],
		"scene": "tutorial_idle",
		"frame": true,
		"subject": "first",
	},
	{
		"id": "intro_help",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 1],
		"scene": "tutorial_idle",
		"frame": true,
		"subject": "first",
	},
	{
		"id": "intro_needs",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 3],
		"scene": "tutorial_idle",
		"frame": true,
		"subject": "first",
	},
	{
		"id": "ask_love",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_HEART,
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "whats_that",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 4],
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "ask_food",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_APPLE,
		"scene": "tutorial_sad",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "looks_hungry",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 2],
		"scene": "tutorial_sad",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## only the apple in the kit; the thronglet eats the dropped apple.
	{
		"id": "feed",
		"wait": "ate",
		"unlock": "apple",
		"hand": "drag",
		"low": "fed",
		"subject": "first",
	},
	## The thronglet idles a few seconds before the ball scene.
	{"id": "fed", "wait": "time", "time": 4.0, "subject": "first"},
	{
		"id": "ask_play",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_BALL,
		"scene": "tutorial_ask_play",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "wants_play",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 9],
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## The kit opens with the apple and the new ball; the thronglet kicks the ball.
	{
		"id": "play",
		"wait": "kicked",
		"unlock": "ball",
		"hand": "drag",
		"kit": true,
		"low": "amused",
		"subject": "first",
	},
	## It keeps playing for a while before the sponge scene.
	{"id": "played", "wait": "time", "time": 12.0, "subject": "first"},
	{
		"id": "ask_clean",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_SPONGE,
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "needs_clean",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 7],
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## The kit opens with the new sponge; the player scrubs the thronglet clean.
	{
		"id": "clean",
		"wait": "scrubbed",
		"unlock": "sponge",
		"hand": "scrub",
		"kit": true,
		"low": "clean",
		"still": true,
		"subject": "first",
	},
	{"id": "cleaned", "wait": "time", "time": 1.0, "subject": "first"},
	## Happy, eyes closed, with a heart bubble and no text.
	{
		"id": "happy",
		"refocus": true,
		"wait": "time",
		"time": 5.0,
		"bubble": Catalog.ICON_HEART,
		"scene": "tutorial_happy",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## Signs at the bottom of the screen, without frame and with the HUD hidden.
	{"id": "needs_info", "wait": "tap", "line": ["SYS.MESSAGES", 17], "subject": "first"},
	{"id": "try_tap", "wait": "tap", "line": ["SYS.MESSAGES", 18], "subject": "first"},
	## The hand taps the thronglet until the player does.
	{"id": "tap_subject", "wait": "tapped", "hand": "tap", "subject": "first"},
	## Hold after the tap so the needs card can be read; then the goal comes in.
	{"id": "needs_seen", "wait": "time", "time": 3.2, "subject": "first"},
	## Free play with the goal until the first mitosis starts charging.
	{"id": "care", "wait": "charging", "hud": true, "goal": true, "subject": "first"},
	## The frame grows on the thronglet while it charges, then the cyan burst.
	{"id": "mitosis", "wait": "split", "frame": true, "refocus": true, "subject": "first"},
	{
		"id": "oh_look",
		"still": "all",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 5],
		"frame": true,
		"subject": "first",
	},
	{
		"id": "became_two",
		"still": "all",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 6],
		"frame": true,
		"subject": "first",
	},
	{
		"id": "reproduce",
		"still": "all",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 11],
		"frame": true,
		"subject": "first",
	},
	## The accountability panel slides down; it ends on Yes and saves the game.
	{
		"id": "accept",
		"wait": "accepted",
		"panel": ["SYS.MESSAGES", 12],
		"hud": false,
		"subject": "first",
	},
	## Free play; later mitoses are normal until there are four thronglets.
	{
		"id": "grow",
		"goal_row": ["GOALS.ACT1", 0],
		"wait": "living",
		"count": 4,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	## Signs without the frame, the HUD hidden.
	{
		"id": "now_four",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 16],
		"hud": false,
		"subject": "first",
	},
	{
		"id": "learn",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 13],
		"hud": false,
		"subject": "first",
	},
	{
		"id": "and_you",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 10],
		"hud": false,
		"subject": "first",
	},
	## Free play, then two short glitches.
	{
		"id": "calm",
		"goal_row": ["GOALS.ACT1", 0],
		"wait": "time",
		"time": 9.0,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	{
		"id": "glitch_one",
		"goal_row": ["GOALS.ACT1", 0],
		"wait": "time",
		"time": 6.0,
		"glitch": 0.5,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	{
		"id": "glitch_two",
		"goal_row": ["GOALS.ACT1", 0],
		"wait": "time",
		"time": 3.5,
		"glitch": 0.45,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	## The kit goes first, then the whole HUD; every thronglet stands scared.
	{
		"id": "kit_gone",
		"goal_row": ["GOALS.ACT1", 0],
		"wait": "time",
		"time": 1.2,
		"hud": true,
		"kit_shown": false,
		"goal": true,
		"subject": "first",
	},
	{
		"id": "trapped",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 14],
		"hud": false,
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	{
		"id": "first_fear",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 20],
		"hud": false,
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	{
		"id": "help_them",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 15],
		"hud": false,
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	## Goal HELP THEM ESCAPE, the camera pans to the rock gate through glitch bursts and
	## the hand pinches a gate rock until the player moves one. Thronglets stay frozen in
	## panic until that rock moves (same scene as the fear signs).
	{
		"id": "escape_goal",
		"wait": "pen_open",
		"hud": true,
		"goal": true,
		"goal_row": ["GOALS.ACT1", 1],
		"camera": "gate",
		"bursts": [0.1, 0.35, 0.9, 1.3],
		"hand": "pinch",
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	## The thronglets walk out through the gap.
	{
		"id": "escape",
		"wait": "escaped",
		"hud": true,
		"goal": true,
		"goal_row": ["GOALS.ACT1", 1],
		"subject": "first",
	},
	## The wider world signs; then the camera is free and the tutorial ends.
	{
		"id": "wider",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 8],
		"hud": false,
		"subject": "first",
	},
	{
		"id": "zoom_pan",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 19],
		"hud": false,
		"subject": "first",
	},
]

## Deaths, colony size and chopped trees that teach a milestone discovery.
const DEATHS_MANY := 50

## Peak population that teaches the large-colony discovery.
const POPULATION_MANY := 200

## Trees chopped that teach the many-trees discovery.
const TREES_CHOPPED_MANY := 40

## Apples and balls dropped, hammer swings and decorations placed that teach the
## player's taste. The reference shows the lines but not the counts; these are ours.
const APPLES_MANY := 50

## Balls dropped that teach the player's taste for play.
const BALLS_MANY := 25

## Hammer swings that teach the player's taste for building.
const HAMMER_MANY := 80

## Decorations placed that teach the player's taste for decorating.
const DECORATIONS_MANY := 10

## Polluted buildings standing at once that teach the pollution line.
const POLLUTED_MANY := 5

## Share of the open ground in revealed chunks covered by buildings that teaches
## expansion.
const LAND_BUILT_SHARE := 0.4

## Trees chopped and ore rocks broken, as a share of those plus the ones still
## standing, that teaches exploiting the land; and the least taken before it counts.
const LAND_TAKEN_SHARE := 0.8

## Least trees and ore rocks taken before land exploitation counts.
const LAND_TAKEN_MIN := 30

## Washes and defleshed dirty or dead thronglets that teach their lines.
const WASHES_MANY := 20

## Dirty or dead thronglets defleshed that teach their discovery.
const DIRTY_KILLS_MANY := 10

## Seconds a talk choice waits on screen before the answer counts as hesitating.
const HESITATE_T := 25.0

## Peak population that ends the early colony and opens part two.
const COLLECT_PEAK := 40

## Trees chopped before the colony notices how much the land has changed.
const FLOWER_TREES := 40

## Seconds a reminder waits after the beat starts waiting, and between reminders.
const NAG_T := 150.0

## Seconds after which a beat the player can refuse (the bug, the statue) passes.
const SKIP_T := 600.0

## Seconds between the talks of part two that only need time to pass.
const PACE_T := 180.0

## Talks the first building of a kind opens in part two.
const FIRST_PLACED_TALK := {
	Catalog.BLD_MINE: "story_mine_placed",
	Catalog.BLD_DWELL: "story_dwelling_placed",
	Catalog.BLD_FACTORY: "story_factory_placed",
	Catalog.BLD_THEATRE: "story_theatre",
}

## Story beat order after the tutorial. SimStory walks the list one beat at a time.
##
## Each beat:
## - "id": name of the beat, kept in the save.
## - "event": the Constants.GAZE talk it opens, or "" when the beat only waits and acts.
## - "when": what the game must reach before it opens (SimStory._met), with "n" or "kind".
## - "wait": seconds of play after the previous beat before it may open.
##   The hello beat counts that wait only after the hammer is unlocked.
##   The care beat counts that wait only after the first tree is chopped.
## - "nags": reminder talks [{"event", "t"}] opened while the beat waits, "t" seconds in.
## - "skip": seconds of waiting after which the beat passes without its talk.
## - "then": what happens once its talk is answered (SimStory._act).
## - "goal": the goal banner [table, row] while the beat waits.
const BEATS := [
	# Early colony. Talks wait until bathtub, apple tree, roundabout and hammer are in.
	{
		"id": "hello",
		"event": "story_hello",
		"when": "unlocked",
		"kind": "hammer",
		"wait": 40.0,
		"then": "grant_axe",
	},
	{
		"id": "care",
		"event": "what_is_care",
		"when": "trees",
		"n": 1,
		"wait": 40.0,
	},
	{"id": "monolith", "event": "", "when": "monolith", "n": 1},
	{
		"id": "bug",
		"event": "story_monolith",
		"when": "unlocked",
		"kind": "bug",
		"goal": ["GOALS.ACT1", 3],
	},
	{
		"id": "bones",
		"event": "",
		"when": "noted",
		"kind": "bug",
		"nags":
		[
			{"event": "story_bug_hint", "t": Constants.NAG_T},
			{"event": "story_no_lumber", "t": Constants.NAG_T * 2.0},
			{"event": "story_careful", "t": Constants.NAG_T * 3.0},
		],
		"skip": Constants.SKIP_T,
		"goal": ["GOALS.ACT1", 4],
	},
	{
		"id": "collect",
		"event": "",
		"when": "peak",
		"n": Constants.COLLECT_PEAK,
		"wait": 60.0,
		"then": "part_two",
	},
	# Part two. The market talk waits until the stall stands, so the banner can ask to place it first.
	{"id": "market", "event": "unlock_market", "when": "built", "kind": Catalog.BLD_MARKET},
	{
		"id": "questions",
		"event": "learn_self",
		"when": "built",
		"kind": Catalog.BLD_FACTORY,
		"wait": 30.0,
		"goal": ["GOALS.ACT2", 0],
	},
	{
		"id": "flower",
		"event": "story_flower",
		"when": "trees",
		"n": Constants.FLOWER_TREES,
		"wait": Constants.PACE_T,
		"then": "grant_flower",
	},
	{
		"id": "trees",
		"event": "",
		"when": "noted",
		"kind": "decoration",
		"skip": Constants.SKIP_T,
	},
	{
		"id": "statue",
		"event": "story_statue",
		"when": "time",
		"wait": 60.0,
		"then": "grant_sculpture"
	},
	{
		"id": "statue_done",
		"event": "story_statue_done",
		"when": "sculpted",
		"skip": Constants.SKIP_T,
	},
	{"id": "assess", "event": "story_assess", "when": "time", "wait": Constants.PACE_T},
	{"id": "process", "event": "story_process", "when": "corpse", "wait": 60.0},
	{"id": "power", "event": "", "when": "time", "wait": Constants.PACE_T},
	{"id": "playstyle", "event": "story_playstyle", "when": "time", "wait": Constants.PACE_T},
]

## From scripts/data/catalog.gd.
## Tiles along one edge of a terrain chunk buffer in the world grid.
const CHUNK := 32

## World units per spatial hash bucket for neighbor queries.
const HASH_CELL := 64.0

## Bucket count for the spatial hash backing thronglet proximity lists.
const HASH_SIZE := 4096

## Upper bound on simultaneous thronglet agents in the structure-of-arrays.
const MAX_SLOTS := 120000

## Presentation: above this many on-screen thronglets, switch to cheap crowd LOD
## (still draws every thronglet in the viewport — no density hiding).
const DRAW_THRONG_DETAIL := 420

## Seconds before a thronglet re-evaluates speech-bubble desire icons.
const BARK_COOL := 1.6

## How long a thronglet keeps walking toward a remembered seek target.
const SEEK_HOLD := 0.55

## Walkable land tiles needed before another thronglet can split.
const SPACE_PER_THRONG := 14

## Soft local pile limit: mitosis waits if this many already sit nearby.
const LOCAL_CROWD_R := 56.0

## Neighbor thronglet count inside LOCAL_CROWD_R that blocks mitosis.
const LOCAL_CROWD_N := 12

## World-space radius for "near a building" (music spot, ore seek, probes).
const NEAR_BUILDING := 180.0

## Default PropTune reach_pad: world px added around a building footprint for approach/enter.
const BUILDING_REACH_PAD := 10.0

## Fed meter below which hunger seeking and apple runs dominate behavior.
const NEED_HUNGRY := 75.0

## Need level that triggers active seeking toward relief buildings or items.
const NEED_SEEK := 40.0

## Amusement meter threshold for boredom and play-seeking decisions.
const NEED_FUN := 82.0

## Seconds of sustained wellness before a thronglet may attempt mitosis.
const MITOSIS_WAIT := 60.0

## Delay after felling before a tree stump may regrow into a full tree.
const TREE_REGROW := 90.0

## Delay after clearing a stump before a new tree may sprout on the cell.
const TREE_REPLANT := 60.0

## Canopy sockets in world space that only shift iso X (±10 / 0), plus screen lift into the leaves.
const APPLE_SPOTS := [Vector2(-5.0, 5.0), Vector2(5.0, -5.0), Vector2(0.0, 0.0)]

## Screen Y lift per canopy socket so fruit reads inside the leaves.
const APPLE_LIFTS := [32.0, 30.0, 40.0]

## Minimum ground scatter distance when a fallen apple lands.
const APPLE_LAND_MIN := 10.0

## Maximum ground scatter distance when a fallen apple lands.
const APPLE_LAND_MAX := 24.0

## Seat in the tub, world offset from the snap cell.
const TUB_SEAT_OFF := Vector2(8.0, 12.0)

## Radius keeps feet on the wedges; larger values spill onto the grass.
const ROUND_RIDE_OFF := Vector2(18.0, 18.0)

## Seat ring radius keeping carousel feet on the painted wedges.
const ROUND_RIDE_RADIUS := 0.0

## Number of simultaneous riders the roundabout building supports.
const ROUND_RIDE_SLOTS := 4

## Carousel angular speed scaling how fast the ride sprite spins.
const ROUND_SPIN_RATE := -2.8

## Vertical lift applied while a thronglet soaks in the tub.
const TUB_SOAK_LIFT := 4.0

## Extra lift during the tub entry splash animation.
const TUB_ENTER_LIFT := 11.0

## Rows of PASSIVE_TABLE spoken at each early-colony stage: before the hammer, from the
## hammer until the axe, then until part two. Rows not listed are never spoken.
const PASSIVE_ROWS := [
	[8, 10, 6, 9, 17, 16, 15],
	[14, 4, 2, 3, 1, 18, 5, 7],
	[20, 19, 21, 11, 13, 12, 0],
]

## How many unowned offers the market card shows at once.
const MARKET_VISIBLE := 2

## Upper clamp for frame_along so along = 1.0 stays on the last frame.
const ALONG_MAX := 0.999

## Situation pools. Prefer these over ad-hoc Main literals.
const IDLE_CALM := [
	"ThrongA_Default",
	"ThrongA_Default Blink",
	"ThrongA_Happy",
	"ThrongA_EarWiggleLow",
	"Throng_Idle_AntennaSpin_Spritesheet",
	"Throng_Idle_EyesDirection_Spritesheet",
	"Throng_Idle_EarsUp",
	"Throng_Idle_BackTurned",
	"Throng_Think_Spritesheet",
]

## Clip names used while a thronglet dozes with eyes closed.
const IDLE_SLEEP := [
	"Throng_Idle_AntennaSpin_EyesClosed_Spritesheet",
]

## Clip names played when amusement is low.
const MOOD_BORED := [
	"ThrongA_Bored_KickRock",
	"ThrongA_Sad",
]

## Clip names played for sad emotional presentation (low fed/clean).
const MOOD_SAD := [
	"ThrongA_Sad",
]

## Thought-bubble bark: random Sing B–E while the bocadillo is up (not peer duet).
const BARK_SING := [
	"Throng_SingB_Spritesheet",
	"Throng_SingC_Spritesheet",
	"Throng_SingD_Spritesheet",
	"Throng_SingE_Spritesheet",
]

## Sing clips used when two thronglets perform a duet.
const SING_PEER := [
	"Throng_Sing_Spritesheet",
	"Throng_SingB_Spritesheet",
	"Throng_SingC_Spritesheet",
	"Throng_SingD_Spritesheet",
	"Throng_SingE_Spritesheet",
	"ThrongA_SingToThronglet_Spritesheet2",
	"ThrongB_SingToThronglet_Spritesheet2",
	"ThrongC_SingToThronglet_Spritesheet2",
	"ThrongD_SingToThronglet_Spritesheet2",
	"ThrongE_SingToThronglet_Spriesheet2",
]

## Talk clips used for thronglet-to-thronglet conversations.
const TALK_PEER := [
	"ThrongA_TalkToOtherThronglet_Spritesheet2",
	"ThrongB_TalkToOtherThronglet_Spritesheet2",
	"ThrongC_TalkToOtherThronglet_Spritesheet2",
	"ThrongD_TalkToOtherThronglet_Spritesheet2",
	"ThrongE_TalkToOtherThronglet_Spritesheet",
	"ThrongE_TalkToOtherThronglet_Spritesheet2",
]

## Talk clips used when addressing the player console.
const TALK_CONSOLE := [
	"ThrongA_Talk",
	"ThrongA_Talk_Blink_Spritesheet",
	"ThrongA_Talk_EarOffset_Spritesheet",
	"ThrongA_Talk_EyeRoll_Spritesheet",
	"ThrongA_Talk_HandsBack_Spritesheet",
	"ThrongA_Talk_Low_Spritesheet",
	"ThrongA_Talk_OffCenter",
	"ThrongA_Talk_ScratchArm_Spritesheet",
	"ThrongA_Talk_Tall_Spritesheet",
]

## Reactive talk clips for player prompts and explanations.
const TALK_REACT := [
	"ThrongA_LooktAtPlayerHappyNod_Spritesheet",
	"ThrongA_SkepticalToPlayer_Spritesheet",
	"ThrongA_AngryAtPlayer_Spritesheet",
	"ThrongA_DeepThought_Spritesheet",
	"ThrongA_ImpactfulExplanation_Spritesheet",
	"ThrongA_Shrug",
	"ThrongA_InAwe",
]

## Possessed-state antenna spin and ear raise animations.
const POSSESSED := [
	"ThrongA_Possessed_AntennaSpin_Spritesheet",
	"ThrongA_Possessed_AntennaSpinTalk_Spritesheet",
	"ThrongA_Possessed_AntennaSpinEar_Spritesheet",
	"ThrongA_Possessed_EarRaise_Spritesheet",
]

## Panic clips for danger reactions. FreakOut stays in CLIPS (banked, unused).
const PANIC := [
	"ThrongA_PanicRun",
	"ThrongA_PanicRunFire",
	"ThrongA_ReactToKill",
]

## Sentinel mtime while the DevBench lab drives the cache without writing disk.
const LIVE_MTIME := -2

## Number of authored path tile variants in the path lab.
const PATH_TILE_COUNT := 15

## Cardinal bits.
const N := 1

## East cardinal bit of a path tile mask.
const E := 2

## South cardinal bit of a path tile mask.
const S := 4

## West cardinal bit of a path tile mask.
const W := 8

## Diagonal bits (only valid when both adjacent cardinals are set).
const NE := 1

## Southeast diagonal bit of a path tile mask; valid only with S and E.
const SE := 2

## Southwest diagonal bit of a path tile mask; valid only with S and W.
const SW := 4

## Northwest diagonal bit of a path tile mask; valid only with N and W.
const NW := 8

## Number of distinct 4-bit masks (thin types 0..MASK_ALL).
const MASK_COUNT := 16

## Last pixel index in a 16x16 path tile, used to mirror/rotate pixel coords.
const TILE_PX_MAX := 15

## Thin trail defaults (old PATH_PIECE). Used when no counted diagonal is set.
const DEFAULT_THIN := [
	"0h",
	"6rv",
	"6h",
	"5h",
	"6r",
	"4rv",
	"5hv",
	"2rrr",
	"6",
	"5",
	"4",
	"2",
	"5r",
	"2rv",
	"2rrh",
	"1",
]

## Fill / blob defaults. Tile 9 = outer corner (dirt NW, grass SE) + rotations.
## Tile 8 = solid interior. Edges/inners are best-effort starters for the lab.
## Fill defaults from lab (dev/path_lab.json).
const DEFAULT_FILL := {
	"fill_solid": "8",
	"fill_outer_se": "9",
	"fill_outer_sw": "9rrr",
	"fill_outer_nw": "9rr",
	"fill_outer_ne": "9r",
	"fill_edge_n": "10v",
	"fill_edge_e": "10rv",
	"fill_edge_s": "10",
	"fill_edge_w": "10rrr",
	# T into a 2xN stub: open side + which single diagonal carries the fill.
	"fill_t_n_se": "10v",
	"fill_t_n_sw": "14v",
	"fill_t_e_nw": "14rv",
	"fill_t_e_sw": "14r",
	"fill_t_s_ne": "13",
	"fill_t_s_nw": "13h",
	"fill_t_w_ne": "14rrr",
	"fill_t_w_se": "14rh",
	# Full cardinals + exactly one diagonal: 2x2 corner with L stubs (tile 12).
	"fill_bend_nw": "12v",
	"fill_bend_ne": "12rv",
	"fill_bend_se": "12h",
	"fill_bend_sw": "12rh",
	# Full cardinals + two diags on one side: corridor / pipe (tile 11).
	"fill_pipe_w": "11rrr",
	"fill_pipe_e": "11rrrh",
	"fill_pipe_n": "11rrh",
	"fill_pipe_s": "11",
	"fill_inner_se": "3rrr",
	"fill_inner_sw": "3rr",
	"fill_inner_nw": "3h",
	"fill_inner_ne": "3",
}

## Ordered fill type ids shown in the lab.
const FILL_IDS := [
	"fill_solid",
	"fill_outer_se",
	"fill_outer_sw",
	"fill_outer_nw",
	"fill_outer_ne",
	"fill_edge_n",
	"fill_edge_e",
	"fill_edge_s",
	"fill_edge_w",
	"fill_t_n_se",
	"fill_t_n_sw",
	"fill_t_e_nw",
	"fill_t_e_sw",
	"fill_t_s_ne",
	"fill_t_s_nw",
	"fill_t_w_ne",
	"fill_t_w_se",
	"fill_bend_nw",
	"fill_bend_ne",
	"fill_bend_se",
	"fill_bend_sw",
	"fill_pipe_w",
	"fill_pipe_e",
	"fill_pipe_n",
	"fill_pipe_s",
	"fill_inner_se",
	"fill_inner_sw",
	"fill_inner_nw",
	"fill_inner_ne",
]

## Human labels for each thin 4-neighbor mask (0–15).
const MASK_LABELS := [
	"SOLO",
	"PUNTA N",
	"PUNTA E",
	"ESQUINA N+E",
	"PUNTA S",
	"RECTO N-S",
	"ESQUINA E+S",
	"T N+E+S",
	"PUNTA W",
	"ESQUINA N+W",
	"RECTO E-W",
	"T N+E+W",
	"ESQUINA S+W",
	"T N+S+W",
	"T E+S+W",
	"CRUZ",
]

## Human labels for each fill type id in FILL_IDS.
const FILL_LABELS := {
	"fill_solid": "RELLENO SÓLIDO",
	"fill_outer_se": "RELLENO ESQ SE",
	"fill_outer_sw": "RELLENO ESQ SW",
	"fill_outer_nw": "RELLENO ESQ NW",
	"fill_outer_ne": "RELLENO ESQ NE",
	"fill_edge_n": "RELLENO BORDE N",
	"fill_edge_e": "RELLENO BORDE E",
	"fill_edge_s": "RELLENO BORDE S",
	"fill_edge_w": "RELLENO BORDE W",
	"fill_t_n_se": "RELLENO T N+SE",
	"fill_t_n_sw": "RELLENO T N+SW",
	"fill_t_e_nw": "RELLENO T E+NW",
	"fill_t_e_sw": "RELLENO T E+SW",
	"fill_t_s_ne": "RELLENO T S+NE",
	"fill_t_s_nw": "RELLENO T S+NW",
	"fill_t_w_ne": "RELLENO T W+NE",
	"fill_t_w_se": "RELLENO T W+SE",
	"fill_bend_nw": "RELLENO CODO NW",
	"fill_bend_ne": "RELLENO CODO NE",
	"fill_bend_se": "RELLENO CODO SE",
	"fill_bend_sw": "RELLENO CODO SW",
	"fill_pipe_w": "RELLENO TUBO W",
	"fill_pipe_e": "RELLENO TUBO E",
	"fill_pipe_n": "RELLENO TUBO N",
	"fill_pipe_s": "RELLENO TUBO S",
	"fill_inner_se": "RELLENO INT SE",
	"fill_inner_sw": "RELLENO INT SW",
	"fill_inner_nw": "RELLENO INT NW",
	"fill_inner_ne": "RELLENO INT NE",
}

## Short kind tag for thin masks.
const MASK_KINDS := [
	"aislado",
	"punta",
	"punta",
	"esquina",
	"punta",
	"recto",
	"esquina",
	"T",
	"punta",
	"esquina",
	"recto",
	"T",
	"esquina",
	"T",
	"T",
	"cruz",
]

## Largest footprint size (tiles per axis) the bench accepts.
const FOOTPRINT_MAX := 8

## z offset limit, applied as +/-.
const Z_MAX := 40.0

## Smallest fixed reach ellipse radius (world px) the bench accepts.
const REACH_MIN := 4.0

## Largest fixed reach ellipse radius (world px) the bench accepts.
const REACH_MAX := 160.0

## Cinematic lab JSON document version written with saved tunes.
const VERSION := 1

## Default talk cast: hello matches the five thronglets of the reference.
const HELLO_CAST := 5

## Default thronglet count for cinematic talks other than hello.
const TALK_CAST := 3

## Care talk stages the one thronglet inside the wood frame.
const CARE_CAST := 1

## Early-colony story talks other than care stage five thronglets.
const WOOD_TALK_CAST := 5

## Monolith rise cinematic stages eight thronglets around the stone.
const MONOLITH_APPEAR_CAST := 8

## Part-two picture-panel talks stage one thronglet.
const PANEL_TALK_CAST := 1

## Seconds the picture panel opens before a talk that has no hand-timed steps.
const PANEL_TALK_OPEN_DUR := 0.55

## Seconds the console waits after that panel opens.
const PANEL_TALK_CONSOLE_DUR := 0.2

## Seconds a picture-panel talk holds a thronglet clip before the next line.
const PANEL_TALK_CLIP_DUR := 0.28

## Clip a picture-panel talk uses when a line has no clip yet.
const PANEL_TALK_CLIP := "ThrongA_Default"

## Seconds the first-factory talk holds the dwelling after the console hides.
const FACTORY_PLACED_DWELL_HOLD := 0.4

## Seconds the first-factory talk holds the full dwelling/mine/factory cycle.
const FACTORY_PLACED_CYCLE_HOLD := 2.8

## Seconds the first-factory panel stays closed before the last line.
const FACTORY_PLACED_CLOSE_HOLD := 0.45

## Market wood-frame open stages no thronglet.
const MARKET_TALK_CAST := 0

## First-mine wood-frame open stages no thronglet.
const MINE_TALK_CAST := 0

## Seconds the care wood sign stays up (reference 15:52–15:56).
const CARE_SIGN_HOLD := 4.5

## Largest cinematic cast the lab accepts.
const CAST_MAX := 8

## Pause after a typed dialogue line before the next one, when the line has no hold.
const DEFAULT_LINE_HOLD := 3.2

## Typewriter speed for talks that have no cinematic line step.
const DEFAULT_LINE_CPS := 18.0

## Clip names always included in the in-game throng tune roster.
const GAME := [
	"ThrongA_Default",
	"ThrongA_Default Blink",
	"Throng_Walk_Anim_Spritesheet",
	"Throng_WalkBack_Anim_Spritesheet",
	"Throng_Walk_Homed_Spritesheet",
	"ThrongA_Eat",
	"ThrongA_Sad",
	"ThrongA_Grumpy",
	"ThrongA_Happy",
	"Throng_FallInBath_Spritesheet",
	"ThrongA_Pickaxe_Spritesheet",
	"ThrongA_Jump_VariantA_Spritesheet",
	"ThrongA_Roundabout_SpriteSheet",
	"ThrongA_Mitosis_Spritesheet",
	"ThrongA_Dead_001",
	"ThrongA_Dead_002",
	"ThrongA_Bones",
	"ThrongA_Talk",
	"ThrongA_EarWiggleLow",
	"ThrongA_Celebrate_Spritesheet",
	"ThrongA_Shrug",
	"Throng_Think_Spritesheet",
	"ThrongA_Jump_High",
	"ThrongA_Bored_KickRock",
	"ThrongA_Default_Ghost",
	"Throng_Sing_Spritesheet",
	"Throng_SingB_Spritesheet",
	"Throng_SingC_Spritesheet",
	"ThrongA_SingToThronglet_Spritesheet2",
]

## Shipped carousel sprite_dir_offset.
const DEFAULT_SPRITE_DIR_OFFSET := 4

## Shipped carousel min_stay (seconds on the ride before a rider may leave).
const DEFAULT_MIN_STAY := 8.0

## Shipped carousel ride_fun_rate (fun gained per second while riding).
const DEFAULT_RIDE_FUN_RATE := 2.5

## Shipped carousel ride_done (fun level at which a rider is done).
const DEFAULT_RIDE_DONE := 95.0

## Below this, the seat-radius denominator is treated as zero.
const SEAT_DENOM_EPSILON := 0.0001

## Not in AssetFrames.SLOTS. Packed earlier into the world sheet.
const SPECIALS := [
	{
		"id": "egg",
		"label": "HUEVO",
		"group": "OBJETOS",
		"start": 843,
		"count": 14,
		"fps": 4.0,
		"where":
		"World-sheet frames 843-856, cut from the Props atlas: whole, cracked, peek, empty shell, glows, landing shine. ThrongAnimFrames.egg_anim picks by SimEggHatch timers; bench loops at 4 fps.",
	},
	{
		"id": "apple_bite",
		"label": "MANZANA MORDIDA",
		"group": "OBJETOS",
		"start": 92,
		"count": 3,
		"fps": 1.0,
		"where":
		"World-sheet frames 92-94 after each bite. Whole apple stays prop_frame(ICON_APPLE)=24.",
	},
	{
		"id": "round",
		"label": "TIOVIVO",
		"group": "ESTRUCTURAS",
		"start": 0,
		"count": 8,
		"fps": 8.0,
		"where":
		"Roundabout draws resources/structures/round/00..07.png. Idle uses frame 0; when active, Main cycles with ROUND_ANIM_N (8).",
	},
	{
		"id": "flower",
		"label": "FLOR",
		"group": "ESTRUCTURAS",
		"start": 0,
		"count": 7,
		"fps": 6.0,
		"where":
		"Flower cycles resources/structures/flower/00..06.png. Main uses FLOWER_ANIM_N (7) at 6 fps.",
	},
]

## World point the camera centers on at boot and new game.
const WORLD_HOME := ISLAND_POS

## Camera zoom applied on new game.
const START_ZOOM := 2.0

## Per-frame camera blend toward a cinematic focus point.
const CINEMATIC_FOCUS_LERP := 0.15

## Per-frame camera blend while following the selected thronglet.
const FOLLOW_LERP := 0.12

## World-space margin around the view marked as explored each frame.
const EXPLORE_MARGIN := 8.0

## Floor on frame delta when measuring hand drag velocity.
const HAND_VEL_MIN_DELTA := 0.001

## Blend toward the instantaneous hand velocity each frame.
const HAND_VEL_SMOOTH := 0.45

## Seconds the save icon stays visible after a save.
const SAVE_FLASH_TIME := 1.6

## Tint for the price badge of an unaffordable market offer.
const UNAFFORDABLE_BADGE_TINT := Color(1.35, 0.35, 0.32, 1.0)

# TODO: Migrate to a `.tscn` scene file
## Frames of the console frame glyph animation (ui/console/frame_glyph/00.png ...).
const CONSOLE_FRAME_GLYPHS := 7

## Slower playback rate for happy/think style loops (fps).
const SLOW_CLIP_FPS := 6.0

## Eat loop playback rate (fps).
const EAT_CLIP_FPS := 3.0

## Faster playback rate for panic and freak-out loops (fps).
const PANIC_CLIP_FPS := 10.0

## Per-index time offset that desyncs mining beats and sponge loops (s).
const INDEX_PHASE := 0.37

## Summed |dir_x| + |dir_y| at or above which a thronglet counts as moving.
const MOVING_EPS := 0.01

## Per-index stagger of the frozen stare (0-300 ms across the swarm, cinematic §2) (s).
const STARE_STAGGER := 0.03

## glitch_t above which frozen thronglets switch to possessed bodies.
const POSSESSED_GLITCH := 0.45

## Rate at which the frozen mood-accent slot rotates (per s).
const MOOD_ACCENT_RATE := 3.0

## One in this many frozen thronglets shows a mood accent at a time.
const MOOD_ACCENT_EVERY := 5

## Seconds each clip is held in the possessed pool.
const HOLD_POSSESSED := 2.0

## Seconds each clip is held in the frozen talk-react pool.
const HOLD_TALK_REACT := 1.2

## Seconds each clip is held in the frozen console-talk pool.
const HOLD_TALK_CONSOLE := 2.4

## Seconds each clip is held in the peer-sing pool.
const HOLD_SING_PEER := 1.6

## Seconds each clip is held in the peer-talk pool.
const HOLD_TALK_PEER := 1.8

## Seconds each clip is held in the sad mood pool.
const HOLD_SAD := 2.0

## Seconds each clip is held in the bored mood pool.
const HOLD_BORED := 2.2

## Seconds each clip is held in the sleep idle pool.
const HOLD_SLEEP := 2.5

## Seconds each clip is held in the calm idle pool when content.
const HOLD_CONTENT := 2.2

## Seconds each clip is held in the calm idle pool otherwise.
const HOLD_IDLE := 2.8

## Mitosis clip position reached at the end of the split (just short of the last frame).
const MITOSIS_ALONG_END := 0.999

## Fraction of the bath clip spent on the climb-in (first 5 of 8 frames).
const BATH_ENTER_ALONG := 5.0 / 8.0

## First bath clip frame of the soak loop.
const BATH_SOAK_FIRST := 5

## Number of frames in the bath soak loop.
const BATH_SOAK_FRAMES := 3

## Bath soak loop playback rate (fps).
const BATH_SOAK_FPS := 2.5

## Roundabout clip frame count when the clip is missing from ThrongClips.CLIPS.
const RIDE_DEFAULT_FRAMES := 8

## Atlas frame where large props start (indexed by Catalog.BIG_PROP_ROW).
const BIG_PROP_FRAME_BASE := 96

## Atlas frame where small props start (indexed by icon id).
const SMALL_PROP_FRAME_BASE := 24

## Egg sheet indices (AnimTune "egg"): whole egg, then its left and right wiggle.
const EGG_WHOLE := 0

## Cracked egg, then its left and right wiggle.
const EGG_CRACKED := 3

## Thronglet peeking out of the shell.
const EGG_PEEK := 6

## Empty shell after the hop.
const EGG_EMPTY := 7

## Glow outline on a tap of the whole egg.
const EGG_GLOW := 8

## Glow outline on a tap of the cracked egg.
const EGG_CRACKED_GLOW := 9

## First frame of the landing shine and sparkle.
const EGG_SHINE := 10

## Frames in the landing shine.
const EGG_SHINE_N := 4

## Idle wiggle period (s): one lean left, then one lean right.
const EGG_WIGGLE_CYCLE := 1.0

## Cycle time of the left lean (s).
const EGG_WIGGLE_LEFT_AT := 0.1

## Cycle time of the right lean (s).
const EGG_WIGGLE_RIGHT_AT := 0.3

## Length of each lean (s).
const EGG_WIGGLE_T := 0.1

## Per-egg phase offset of the wiggle so two eggs do not move together (s per id).
const EGG_WIGGLE_SEED := 0.37

## Speech bubble nine-patch slice on left/right/top edges (px).
const BUBBLE_TEX_MARGIN := 8

## Speech bubble bottom slice, taller to keep the tail intact (px).
const BUBBLE_TEX_MARGIN_BOTTOM := 12

## Speech bubble text padding on left/right/top (px).
const UI_ASSETS_BUBBLE_PAD := 6

## Content padding of a world bark bubble (px); tighter than the tutorial bubble.
const WORLD_MARKS_BUBBLE_PAD := 4

## Speech bubble bottom text padding, clears the tail (px).
const UI_ASSETS_BUBBLE_PAD_BOTTOM := 10

## Bottom content padding of a world bark bubble, clears the tail (px).
const WORLD_MARKS_BUBBLE_PAD_BOTTOM := 12

## First texture column of the tail in each hud/speech_bubble/NN.png frame (px).
const BUBBLE_TAIL_LEFT := [13, 12, 14, 13, 14]

## Tail tip centre, in columns right of the tail's first column (px).
const BUBBLE_TIP_INSET := 2

## Width of the wide support/FAQ buttons on the mail tab (px).
const WIDE_BUTTON_W := 240

## Default width of standard settings buttons (back, achievements, reset, languages) (px).
const BUTTON_W := 160

## Width of medium buttons (credits, current language) (px).
const MEDIUM_BUTTON_W := 120

## Width of short buttons (quit, reset confirm/cancel) (px).
const SHORT_BUTTON_W := 80

## Width of the DEV button (px).
const DEV_BUTTON_W := 70

## Vertical gap between the mail tab's stacked buttons (px).
const MAIL_STACK_SEP := 14

## Gap between buttons sharing a row (px).
const BUTTON_ROW_SEP := 10

## Gap between the DEV and quit buttons (px).
const EXTRAS_SEP := 6

## Gap between the language label and its button (px).
const LANG_ROW_SEP := 12

## Font size for settings labels and blue buttons.
const SETTINGS_FONT_SIZE := 14

## Minimum height of blue settings buttons (px).
const SETTINGS_BUTTON_H := 28

## Button text tint while pressed (pale blue-white).
const SETTINGS_PRESSED_TINT := Color(0.9, 0.9, 1.0)

## Gap between a check row's label and its checkbox (px).
const CHECK_ROW_SEP := 12

## Checkbox button edge length (px).
const CHECKBOX_SIZE := 24

## Gap between widgets in a volume slider row (px).
const SLIDER_ROW_SEP := 8

## Fixed width of a slider row's label column (px).
const SLIDER_LABEL_W := 150

## Edge length of the slider's minus/plus buttons (px).
const SLIDER_STEP_BUTTON_SIZE := 14

## Volume change applied by the minus/plus buttons.
const VOLUME_STEP := 0.1

## Slider value granularity.
const SLIDER_STEP := 0.01

## Minimum slider width (px).
const SLIDER_W := 120

## Minimum slider height (px).
const SLIDER_H := 20

## Dark purple ink for faux-DOS filenames and shell button text in the video browser.
const VIDEO_SHELL_INK := Color(29.0 / 255.0, 22.0 / 255.0, 73.0 / 255.0)

## Story clips listed as retro movie files with ids, labels, and thumbnail keys.
const VIDEO_LIBRARY := [
	{"id": "SEQ_1.5", "label": "MOV_01_AB4F12.MOV", "thumb": "1.5"},
	{"id": "SEQ_2.1", "label": "MOV_02_208FA3.MOV", "thumb": "2.1"},
	{"id": "SEQ_3.4", "label": "MOV_03_09FF90.MOV", "thumb": "3.4"},
	{"id": "SEQ_4.2", "label": "MOV_04_0024AB.MOV", "thumb": "4.2"},
	{"id": "SEQ_5.3", "label": "MOV_05_AB4F12.MOV", "thumb": "5.3"},
	{"id": "SEQ_6.2", "label": "MOV_06_FFFDA7.MOV", "thumb": "6.2"},
	{"id": "SEQ_7.3", "label": "MOV_07_73757A.MOV", "thumb": "7.3"},
	{"id": "SEQ_8.3", "label": "MOV_08_12412B.MOV", "thumb": "8.3"},
]

## Size of each thumbnail button and of the EXIT button (px).
const VIDEO_CELL_BUTTON_SIZE := Vector2(96, 64)

## Gap between a cell's button and its filename label (px).
const VIDEO_CELL_SEP := 2

## Font size for filename labels (and the invisible spacer under EXIT).
const VIDEO_LABEL_FONT_SIZE := 14

## Font size of the EXIT button text.
const VIDEO_EXIT_FONT_SIZE := 18

## Hold duration before a press on a thronglet becomes a grab instead of select.
const HAND_HOLD := 0.22

## Search radius (world px) for the thronglet under an eye-tool click.
const EYE_PICK_RADIUS := 14.0

## Max screen-px mouse travel between press and release that still counts as a click.
const SHORT_CLICK_PX := 12.0

## Screen-px offset below the cursor used as the spatial probe point (aims at feet).
const PICK_PROBE_LIFT := 10.0

## Spatial query radius (world px) for thronglet hit-test candidates.
const PICK_QUERY_RADIUS := 40.0

## Thronglet screen hitbox: half width around the feet (px).
const THRONG_HIT_HALF_W := 12.0

## Thronglet screen hitbox: extent below the feet (px).
const THRONG_HIT_BELOW := 4.0

## Thronglet screen hitbox: extent above the feet, negative = up (px).
const THRONG_HIT_ABOVE := -24.0

## Egg screen hitbox: half width around the base (px).
const EGG_HIT_HALF_W := 8.0

## Egg screen hitbox: extent below the base (px).
const EGG_HIT_BELOW := 3.0

## Egg screen hitbox: extent above the base, negative = up (px).
const EGG_HIT_ABOVE := -18.0

## Loop fps for saw/mop/bug/swarm use strips.
const TOOL_ANIM_FPS := 10.0

## Strip frame where axe, hammer, pick, and saw reach the strike bottom.
const TOOL_STRIKE_FRAME := 3

## Seconds to keep the strike-bottom pose after the hit lands.
const TOOL_STRIKE_HOLD_SEC := 0.12

## Seconds to ease the pick from idle into the raised pose.
const PICK_RAISE_SEC := 0.28

## Seconds for the pick swing strip after release / fire.
const PICK_SWING_SEC := 0.32

## Pick idle / raised / swing frame indices in the 4-frame strip.
const PICK_FRAME_IDLE := 0

## Pickaxe frame index while the tool is raised.
const PICK_FRAME_RAISED := 1

## First pickaxe swing frame index.
const PICK_FRAME_SWING_A := 2

## Second pickaxe swing frame index.
const PICK_FRAME_SWING_B := 3

## Seconds for the chainsaw cut strip after a real clear-cut.
const SAW_CUT_SEC := 0.4

## Logo video playback gain in dB (tuned by ear).
const LOGO_VOLUME_DB := 6.0

## Seconds without playback before the logo video is re-kicked with play().
const LOGO_RETRY_T := 1.0

## Seconds without playback before giving up on the logo and opening DOS.
const LOGO_GIVE_UP_T := 2.0

## Characters revealed per frame by the DOS typewriter.
const DOS_CHARS_PER_TICK := 3

## Seconds the finished DOS text stays on screen before auto-advancing.
const DOS_HOLD_T := 1.2

## Number of frames in the round building's cyclic sprite animation.
const ROUND_ANIM_N := 8

## Number of frames in the flower building's cyclic sprite animation.
const FLOWER_ANIM_N := 7

## Title music level after entering the title screen (dB).
const TITLE_MUSIC_DB := -6.0

## Seconds to tween title music to [constant TITLE_MUSIC_DB].
const TITLE_MUSIC_FADE_T := 1.0

## Seconds to fade the cover to solid black before loading the world.
const TITLE_COVER_FADE_IN_T := 0.45

## Hold on solid black after load so the first world paint can land.
const TITLE_COVER_HOLD_T := 0.08

## Seconds to dissolve the black cover after the world is ready.
const TITLE_COVER_FADE_OUT_T := 0.55

## Stage edge length below which cloud layout is skipped (px).
const TITLE_MIN_STAGE_PX := 8.0

## Fallback cloud speed (track loops per second) when the node lacks "speed" meta.
const CLOUD_DEFAULT_SPEED := 0.03

## Fallback cloud width as a fraction of stage width.
const CLOUD_DEFAULT_WIDTH := 0.25

## Fallback cloud track center height as a fraction of stage height.
const CLOUD_DEFAULT_CY := 0.2

## Fallback cloud ellipse horizontal radius as a fraction of stage width.
const CLOUD_DEFAULT_RX := 0.5

## Fallback cloud ellipse vertical radius as a fraction of stage height.
const CLOUD_DEFAULT_RY := 0.05

## Widest aspect ratio the backdrop art is laid out at; wider windows get dark side bands.
const TITLE_MAX_ASPECT := 16.0 / 9.0

## Pixels of extra window width over which the side fades ramp from invisible to full.
const TITLE_FADE_RAMP_PX := 48.0

## Lower clamp on zoom used for dash/width scaling (guards extreme zoom-out).
const ZOOM_SCALE_MIN := 0.25

## Upper clamp on zoom used for dash/width scaling (guards extreme zoom-in).
const ZOOM_SCALE_MAX := 8.0

## Outline stroke width in screen pixels before zoom compensation.
const LINE_WIDTH := 2.0

## Dash length in screen pixels before zoom compensation.
const DASH_LEN := 10.0

## Shortest allowed dash length in iso units.
const DASH_LEN_MIN := 2.0

## Longest allowed dash length in iso units.
const DASH_LEN_MAX := 48.0

## Squared segment length below which a segment is skipped as degenerate.
const MIN_SEG_LEN_SQ := 0.0001

## z-index of placement footprint diamonds.
const Z_PLACE_MARKS := 1

## z-index of the tool-radius dashed preview.
const Z_CHARGE_AREA := 3

## z-index of the charge progress ring.
const Z_CHARGE_RING := 4

## z-index of hitbox debug shapes.
const Z_HITBOX := 5

## z-index of the selected agent's debug path.
const Z_AGENT_PATH := 6

## Stroke width of the agent debug path.
const AGENT_PATH_WIDTH := 2.5

## Stroke width of the charge progress ring.
const CHARGE_RING_WIDTH := 3.0

## Stroke width of placement footprint edges.
const PLACE_EDGE_WIDTH := 2.0

## Stroke width of hitbox debug edges.
const HITBOX_EDGE_WIDTH := 1.5

## Color of the selected agent's debug path.
const AGENT_PATH_COLOR := Color(0.15, 0.95, 1.0, 0.95)

## Font color of the active agent task row.
const TASK_ACTIVE_COLOR := Color(1.0, 0.92, 0.35)

## Font color of inactive agent task rows.
const TASK_IDLE_COLOR := Color(0.85, 0.88, 0.95)

## Gap between the task panel and the right viewport edge.
const TASK_PANEL_MARGIN_RIGHT := 24.0

## Screen Y of the task panel's top edge.
const TASK_PANEL_TOP := 72.0

## World-space margin around the view for hitbox debug culling.
const HITBOX_VIEW_MARGIN := 32.0

## Fill for tree hitbox cells.
const HITBOX_TREE_FILL := Color(0.15, 0.95, 0.45, 0.4)

## Edge for tree hitbox cells.
const HITBOX_TREE_EDGE := Color(0.55, 1.0, 0.7, 0.95)

## Fill for rock hitbox cells.
const HITBOX_ROCK_FILL := Color(1.0, 0.55, 0.15, 0.35)

## Edge for rock hitbox cells.
const HITBOX_ROCK_EDGE := Color(1.0, 0.75, 0.35, 0.95)

## Fill for other blocking feature hitbox cells.
const HITBOX_FEAT_FILL := Color(0.85, 0.25, 1.0, 0.35)

## Edge for other blocking feature hitbox cells.
const HITBOX_FEAT_EDGE := Color(0.95, 0.55, 1.0, 0.95)

## Fill for the yellow tree sprite draw-point marker.
const HITBOX_ANCHOR_FILL := Color(1.0, 0.95, 0.2, 0.12)

## Edge for the yellow tree sprite draw-point marker.
const HITBOX_ANCHOR_EDGE := Color(1.0, 0.9, 0.1, 0.95)

## Diamond scale of the tree sprite draw-point marker.
const HITBOX_ANCHOR_SCALE := 0.55

## Fill for building hitbox cells.
const HITBOX_BLD_FILL := Color(0.25, 0.45, 1.0, 0.3)

## Edge for building hitbox cells.
const HITBOX_BLD_EDGE := Color(0.55, 0.75, 1.0, 0.9)

## Fill for thronglet hitbox markers.
const HITBOX_THRONG_FILL := Color(1.0, 0.2, 0.75, 0.55)

## Edge for thronglet hitbox markers.
const HITBOX_THRONG_EDGE := Color(1.0, 0.55, 0.9, 1.0)

## Diamond scale of thronglet hitbox markers.
const HITBOX_THRONG_SCALE := 0.35

## Radius checked for an existing feature when placing a generic prop.
const PROP_FEATURE_CLEARANCE := 8.0

## Fill for a valid placement cell.
const PLACE_OK_FILL := Color(0.3, 1.0, 0.5, 0.55)

## Fill for an invalid placement cell.
const PLACE_BAD_FILL := Color(1.0, 0.25, 0.22, 0.55)

## Edge for a valid placement cell.
const PLACE_OK_EDGE := Color(0.75, 1.0, 0.85, 1.0)

## Edge for an invalid placement cell.
const PLACE_BAD_EDGE := Color(1.0, 0.55, 0.5, 1.0)

## Seconds for the area preview ease-in when a tool is selected.
const AREA_ANIM_TIME := 0.16

## Starting scale of the area preview ease-in.
const AREA_ANIM_FROM := 0.9

## Y/X radius ratio of the area preview ellipse.
const AREA_ELLIPSE_RATIO := 0.82

## Segments in the area preview ellipse.
const AREA_ELLIPSE_STEPS := 48

## World radius used to pick the thronglet under the bug tool.
const BUG_PICK_RADIUS := 14.0

## Iso radius of the charge progress ring.
const CHARGE_RING_RADIUS := 18.0

## Color of the charge progress ring.
const CHARGE_RING_COLOR := Color(1.0, 0.92, 0.35, 0.95)

## Segments in a full charge ring (scaled by progress).
const CHARGE_ARC_STEPS := 28.0

## Maximum hitbox debug marks drawn per frame to bound overlay cost.
const HITBOX_MARK_CAP := 900

## Closest allowed camera zoom (wide view).
const ZOOM_MIN := 0.7

## Absolute floor when labs bypass [constant ZOOM_MIN].
const ZOOM_ABS_MIN := 0.05

## Furthest allowed camera zoom (tight view).
const ZOOM_MAX := 2.00

## Multiplier applied per wheel notch or zoom hotkey step.
const ZOOM_STEP := 1.12

## Comfortable close zoom when the player taps a thronglet.
const SELECT_ZOOM := 2.00

## World HUD (bubbles, building info) matches this zoom; inverse-scaled otherwise.
const HUD_ZOOM_REF := 0.475

## Per-frame blend toward [member zoom_goal] during select zoom animation.
const ZOOM_LERP := 0.12

## Absolute delta under which an animated zoom is considered finished.
const ZOOM_SNAP_EPS := 0.01

## Per-frame blend toward [member pan_goal] during select pan animation.
const PAN_LERP := 0.12

## Iso-space distance under which an animated pan is considered finished.
const PAN_SNAP_EPS := 0.5

## Keyboard pan speed in screen pixels per second (divided by zoom).
const PAN_SPEED := 220.0

## Orthographic scale tying 3D units to on-island pixel height.
const PX_PER_UNIT := 52.0 * 0.38

## SubViewport width for the prerendered monolith billboard.
const VIEW_W := 96

## SubViewport height for the prerendered monolith billboard.
const VIEW_H := 112

## World Y the mini-scene camera aims at (stack center).
const LOOK_Y := 1.5

## Ground plane Y used to align sprite feet in the viewport.
const GROUND_Y := 0.0

## Ambient light color inside the monolith mini-scene (tuned visually).
const AMBIENT_COLOR := Color(0.72, 0.74, 0.78)

## Ambient light energy inside the monolith mini-scene (tuned visually).
const AMBIENT_ENERGY := 0.85

## Sun light rotation in degrees (tuned visually).
const SUN_ROTATION_DEG := Vector3(-42, 28, 0)

## Sun light energy (tuned visually).
const SUN_ENERGY := 0.45

## Model pivot offset so the stack sits on the ground plane (tuned visually).
const PIVOT_OFFSET := Vector3(0, -0.2, 0)

## Isometric camera rotation (atan(0.5) pitch, 45 deg yaw) matching the world view.
const CAM_ROTATION_DEG := Vector3(-26.565, 45.0, 0.0)

## Camera distance back from the look point along its view axis (world units).
const CAM_DISTANCE := 8.0

## Alpha below which material texels are discarded.
const ALPHA_SCISSOR := 0.4

## Pixels below ground the sprite starts at when spawn_progress is 0.
const SPAWN_RISE_PX := 56.0

## Sprite alpha at spawn_progress 0 (ramps linearly to 1).
const SPAWN_MIN_ALPHA := 0.25

## GLB byte offset of the JSON chunk length field.
const GLB_JSON_LEN_AT := 12

## GLB byte offset where JSON chunk data starts (12-byte header + 8-byte chunk header).
const GLB_JSON_AT := 20

## GLB chunk header size (length + type) preceding the BIN chunk data.
const GLB_CHUNK_HEADER := 8

## Tool button tint when not being dragged.
const TOOL_IDLE_TINT := Color(0.7, 0.7, 0.75)

## Build button tint while being dragged (warm highlight).
const BUILD_ACTIVE_TINT := Color(1, 0.95, 0.6)

## Build button tint when not being dragged.
const BUILD_IDLE_TINT := Color(0.75, 0.75, 0.8)

## Seconds the red cross stays up.
const DROP_CROSS_T := 0.15

## Red cross scale when it appears; it settles to 1.
const DROP_CROSS_POP := 1.4

## Foam bubbles stacked per bather in [method paint_suds].
const SUDS_COUNT := 3

## Angular speed of the foam wobble orbit (rad/s).
const SUDS_SPIN := 3.0

## Horizontal foam wobble amplitude in world units.
const SUDS_WOBBLE_X := 5.0

## Vertical foam wobble amplitude in world units.
const SUDS_WOBBLE_Y := 2.5

## Vertical wobble frequency relative to the horizontal one.
const SUDS_WOBBLE_FREQ_Y := 1.3

## Upward world-space bias applied to the foam cluster.
const SUDS_RISE := 3.0

## Base foam alpha before the pulse.
const SUDS_ALPHA := 0.75

## Foam alpha pulse amplitude.
const SUDS_ALPHA_PULSE := 0.2

## Base foam sprite scale.
const SUDS_SCALE := 0.85

## Extra scale on every other foam bubble.
const SUDS_SCALE_ALT := 0.1

## Base sprite lift for bath foam and sponge bubbles (tuned visually).
const BUBBLE_BASE_LIFT := 6.0

## Extra lift per stacked foam bubble.
const SUDS_LIFT_STEP := 2.0

## Alpha of the sponge-wash bubble cluster.
const SPONGE_SUDS_ALPHA := 0.92

## Bob amplitude used when an effect tune has a bob rate but no lift.
const EFFECT_BOB_FALLBACK_AMP := 1.5

## World offset of the ore pile from the factory anchor (right of the wall).
const ORE_PILE_OFFSET := Vector2(24.0, -10.0)

## Sprite lift per stacked ore layer.
const ORE_PILE_LAYER_LIFT := 6.0

## Sort-Y nudge per layer so lower layers draw in front.
const ORE_PILE_SORT_STEP := 0.05

## Max art half-height per footprint tile span used to clamp [method Catalog.pad_nudge].
const PAD_HALF_H_PER_TILE := 4.0

## Extra draw offset for super-ore features (tuned visually).
const SUPER_DRAW_EXTRA := Vector2(9.0, 9.0)

## Extra draw offset for flower features (tuned visually).
const FLOWER_DRAW_EXTRA := Vector2(3.0, 3.0)

## Distance from a carousel ride center within which a thronglet sorts against it.
const ROUND_ANCHOR_RADIUS := 28.0

## World grid cell size in pixels.
const WORLD_CELL := 128.0

## Tile id of the first river water frame.
const RIVER_TILE := 12

## Tile id of the first waste variant.
const WASTE_TILE := 48

## Number of waste tile variants.
const WASTE_VARIANTS := 6

## Frames in the water animation loop.
const WATER_FRAMES := 4

## Water animation speed in frames per second.
const WATER_ANIM_SPEED := 6.0

## Tile id of the first alternate grass variant.
const GRASS_ALT_TILE_A := 10

## Tile id of the second alternate grass variant.
const GRASS_ALT_TILE_B := 11

## Grass variants picked by the cell hash (base plus two alternates).
const GRASS_VARIANTS := 3

## Iso diamond size in pixels for terrain and path tilesets.
const ISO_TILE_SIZE := Vector2i(32, 16)

## CanvasLayer index of the starfield backdrop (behind the world).
const SKY_LAYER := -1

## z-index of the terrain tilemap.
const Z_TERRAIN := 0

## z-index of the path tilemap and path sprites.
const Z_PATHS := 1

## z-index of static features and the world prop layer.
const Z_WORLD := 2

## z-index of the far-view thronglet crowd multimesh.
const Z_CROWD := 3

## z-index of void-depth props drawn behind the island.
const Z_VOID_BACK := -1

## World-space margin around the camera view whose chunks get painted.
const VIEW_PAINT_MARGIN := 128.0

## Initial MultiMesh instance capacity (grown on demand).
const MESH_INITIAL_INSTANCES := 16

## Tool charge above which the charged target gets an outline.
const TOOL_CHARGE_VISIBLE := 0.02

## Sort Y that forces a draw behind every other prop (ore features).
const SORT_Y_BACK := -1000000.0

## Outline tint for tool-targetable features.
const TARGET_OUTLINE_COLOR := Color(0.35, 1.0, 0.45, 1.0)

## Orange select outline.
const SELECTED_OUTLINE_COLOR := Color(0.825, 0.542, 0.179, 1.0)

## World-pixel pad added around an outlined multimesh quad (VeniceSprites thickness=1).
const OUTLINE_PAD := 1.0

## Opposite edges that receive OUTLINE_PAD when expanding the quad (left+right / top+bottom).
const OUTLINE_PAD_AXES := 2.0

## INSTANCE_CUSTOM.z integer part for green tool outlines (must match thronglet_shader).
const OUTLINE_MODE_GREEN := 1.0

## INSTANCE_CUSTOM.z integer part for orange select outlines (must match thronglet_shader).
const OUTLINE_MODE_ORANGE := 2.0

## Half-extent factor for bottom-anchoring a centered MultiMesh quad.
const QUAD_HALF := 0.5

## First atlas frame that is a tintable prop (lower frames are loose cell textures).
const PROP_FRAME_FIRST := 24

## One past the last tintable prop atlas frame.
const PROP_FRAME_END := 144

## World-space margin around the camera view kept for culling.
const VIEW_CULL_MARGIN := 64.0

## Zoom below which the frame counts as far view (throng anim LOD).
const FAR_PROPS_ZOOM := 2.5

## Squared distance from ride center under which a rider snaps to the center.
const RIDE_RING_MIN_SQ := 0.25

## Sort-Y bias so items falling into the void draw in front of nearby props.
const VOID_FALL_SORT_BIAS := 120.0

## Sort-Y bias so tree fruit draws in front of the apple tree.
const FRUIT_SORT_BIAS := 10.0

## Sort Y that keeps the held thronglet above every world prop.
const SORT_Y_HELD := 1000000.0

## Sort Y for the grab hand, one above the held thronglet.
const SORT_Y_HELD_HAND := 1000001.0

## Sort-Y step that puts a blood pool just behind its corpse.
const BLOOD_SORT_BEHIND := 0.5

## Tiny sort-Y bias so ground wood/bone/ore lose depth ties to thronglets at the same feet.
const HAUL_ITEM_SORT_BEHIND := 0.5

## Tiny sort-Y bias so thronglet bodies win depth ties over ground haul props.
const THRONG_OVER_HAUL := 0.5

## Lift for held items, rocks, buildings, and kit ghosts previewed on the island.
const HELD_DROP_LIFT := 10.0

## Lift for items gathered by the scoop tool.
const SCOOP_LIFT := 12.0

## Lift for the item a thronglet is carrying.
const CARRY_LIFT := 12.0

## Smallest growth scale drawn for tree fruit.
const FRUIT_MIN_GROWN := 0.15

## Peak height of the first thronglet's hop out of the egg (screen px).
const HATCH_HOP_LIFT := 16.0

## Shake amplitude for a shaking thronglet.
const THRONG_SHAKE := 1.5

## Bob rate of an active building without a dedicated active sprite.
const BUILDING_BOB_RATE := 8.0

## Bob amplitude of an active building without a dedicated active sprite.
const BUILDING_BOB_AMP := 2.2

## Bob rate of a bathing thronglet that has no tub seat.
const BATH_BOB_RATE := 9.0

## Bob amplitude of a bathing thronglet that has no tub seat.
const BATH_BOB_AMP := 2.2

## Bob rate for generic timed actions.
const ACT_BOB_RATE := 16.0

## Bob amplitude for generic timed actions.
const ACT_BOB_AMP := 3.5

## Flower bed animation speed in frames per second.
const FLOWER_ANIM_FPS := 6.0

## Direction magnitude (|x|+|y|) at or above which a crowd thronglet counts as walking.
const CROWD_MOVE_EPS := 0.01

## Pop lifetime used when a pop has no explicit life.
const POP_LIFE_DEFAULT := 0.55

## Floor on pop lifetime to avoid dividing by zero.
const POP_LIFE_MIN := 0.01

## Last seconds of a death-ghost pop: full opacity until then, then fade to 0.
const GHOST_FADE_T := 0.6

## Tint applied to an active bath tub.
const TUB_ACTIVE_TINT := Color(0.85, 0.95, 1.0)

## Ghost tint for held items, rocks, and buildings previewed on the island.
const HELD_GHOST_TINT := Color(1, 1, 1, 0.9)

## Tint for items gathered by the scoop tool.
const SCOOP_TINT := Color(1, 1, 1, 0.92)

## Ghost tint for kit-toolbar drag previews.
const KIT_GHOST_TINT := Color(1, 1, 1, 0.85)

## Iso offset of the grab hand from the cursor while holding a thronglet.
const HELD_HAND_OFFSET := Vector2(10, 6)

## Floor on sprite scale when converting outline offsets to screen pixels.
const MIN_SPRITE_SCALE := 0.001

## Side length in pixels of one raw path tile.
const PATH_PX := 16

## Last pixel index of a raw path tile.
const PATH_PX_LAST := 15

## Pixel-space center of a raw path tile.
const PATH_PX_CENTER := 7.5

## Path tile PNG pixels per raw tile pixel (the PNGs are stored at 2x).
const PATH_PNG_SCALE := 2

## Pixels at or below this alpha are treated as transparent.
const PATH_ALPHA_CUTOFF := 40.0 / 255.0

## Fill color used when a path tile has no opaque pixels.
const PATH_FALLBACK_COLOR := Color(0.47, 0.33, 0.2, 1.0)

## Width in pixels of the baked iso path diamond.
const DIAMOND_W := 36

## Height in pixels of the baked iso path diamond.
const DIAMOND_H := 20

## Horizontal center of the baked diamond.
const DIAMOND_HALF_W := 18

## Vertical center of the baked diamond.
const DIAMOND_HALF_H := 10

## Sprite scale so neighboring diamonds overlap and cover the shared corner.
const PATH_SPRITE_OVERLAP := Vector2(1.12, 1.12)

## Pixel alpha at or below which factory_slice.png texels are skipped.
const SLICE_ALPHA_MIN := 0.05

## Most capacity-bar segments the HUD will draw.
const SEG_MAX := 18

## Default thronglet draw size (px); close-up multiplies by CLOSE_SCALE.
const THRONG_SIZE := 72.0

## Close-up thronglet scale vs default.
const CLOSE_SCALE := 1.85

## Vertical placement of throng center (0=top, 1=bottom); reference sits low-center.
const THRONG_CY := 0.72

## Seconds the open/close line wipe holds.
const LINE_HOLD := 0.12

## Chain step delay (s) between props, and between radius arrows.
const CHAIN_STEP := 0.35

## Lab spin range for a picture-panel prop nudge (px).
const PANEL_NUDGE_MAX := 64.0

## RAM bar count and rise speed.
const RAM_BARS := 6

## Story-panel RAM bar rise speed.
const RAM_RISE := 0.55

## Corpse bodies shown together when the process-talk field starts (74:01.90).
const CORPSE_FIRST := 4

## Delay (s) between each later corpse in the process talk.
const CORPSE_STEP := 0.07

## Editor canvas matching the game viewport.
const EDITOR_SIZE := Vector2(640, 360)

## Pinch point between thumb and index in the HandPinch sprites (px).
const TIP_PINCH := Vector2(6, 14)

## Pinch loop: seconds pointing, then open over the rock, then pinched.
const PINCH_POINT_T := 0.5

## Seconds the tutorial hand holds the open pinch over the rock.
const PINCH_OPEN_T := 0.5

## Seconds the tutorial hand holds the shut pinch while lifting.
const PINCH_HOLD_T := 3.0

## Height the pinched hand lifts while it holds (px).
const PINCH_LIFT := 14.0

## Height of a rock's middle above its ground point (iso px).
const ROCK_MID := 8.0

## Fingertip in the mirrored PointA sprite (px): the hand points right.
const TIP_POINT_A := Vector2(30, 3)

## Fingertip in the mirrored PointB sprite (px): the hand points down-right.
const TIP_POINT_B := Vector2(30, 22)

## Fingertip in the HandTouch sprite (px): the finger points up-left.
const TIP_TOUCH := Vector2(3, 2)

## Fingertip in the PointA sprite (px): the hand points left.
const TIP_TAP_A := Vector2(1, 3)

## Fingertip in the PointB sprite (px): the hand points down-left.
const TIP_TAP_B := Vector2(1, 22)

## Height of the thronglet's head above its feet (iso px).
const TAP_HEAD := 14.0

## PointA fingertip from the head (iso px): up and to the right, not touching.
const TAP_NEAR := Vector2(8, -10)

## PointB fingertip from the head (iso px): on top of it.
const TAP_ON := Vector2(3, -1)

## Seconds per pose of the kit button bob (PointA, then PointB).
const BOB_T := 0.85

## Fingertip offset from the kit button center (px): the hand sits up-left of it.
const BOB_AT := Vector2(-10, -10)

## Drag demo: seconds pressing the kit item.
const PRESS_T := 1.2

## Drag demo: seconds moving to the target.
const DRAG_T := 1.4

## Drag demo: seconds resting where it released, before looping.
const REST_T := 1.0

## Scrub demo: seconds scrubbing back and forth over the subject.
const SCRUB_T := 1.6

## Scrub demo: half width of a stroke (px).
const SCRUB_W := 10.0

## Scrub demo: seconds per stroke (one way).
const SCRUB_STROKE := 0.2

## Drop target offset from the pen mid on screen (px): beside the clearing center.
const DROP_OFF := Vector2(36, -8)

## Carry glyph offset from the fingertip, in fractions of the world-cell side.
const CARRY_OFF := Vector2(-0.25, -0.25)

## Draw layers for world marks (higher draws on top).
const Z_RING := 5

## Draw z_index of factory progress marks.
const Z_FACTORY := 6

## Draw z_index of world marks that sit behind other marks.
const Z_MARK_BACK := 7

## Draw z_index of world marks that sit in front of other marks.
const Z_MARK_FRONT := 8

## Draw z_index of speech bubbles.
const Z_BUBBLE := 9

## Draw z_index of building info cards.
const Z_CARD := 10

## Pooled speech bubbles (max simultaneous barks shown).
const BUBBLE_POOL := 3

## Pooled capacity bars and occupancy labels.
const CAP_MARK_POOL := 24

## Pooled progress bars over sculpture sites.
const SCULPTURE_BAR_POOL := 12

## Prize badges prebuilt for factories finishing cycles; grows when more show at once.
const PRIZE_BADGE_POOL := 12

## Dash segments in the selected-building reach ring.
const RING_DASHES := 12

## Reach ring dash line width (px).
const RING_WIDTH := 1.5

## Reach ring dash color.
const RING_COLOR := Color(1, 1, 1, 0.9)

## Bark glyph longest side (px); matches SpeechBubbleGlyph.tscn custom_minimum_size.
const BUBBLE_GLYPH_SIZE := Vector2(16, 16)

## On-screen size of bark bubbles relative to other zoom-steady marks; a one-glyph
## bubble then fills ~72 px wide of a 1280×720 screen at any zoom, as in the reference.
const BUBBLE_SCREEN_SCALE := 2.5

## Screen lift from thronglet feet to the bubble tip (px).
const WORLD_MARKS_BUBBLE_TIP_LIFT := 14.0

## Tutorial bubble tip height above the subject's feet (iso px, scaled by the focus zoom).
const FOCUS_VIEWPORT_BUBBLE_TIP_LIFT := 16.0

## Minimum bubble size near the native frame so the tail is not 9-slice-stretched (px).
const BUBBLE_MIN_W := 38.0

## Minimum speech-bubble height so the tail is not 9-slice-stretched (px).
const BUBBLE_MIN_H := 35.0

## Milliseconds per pollution building smoke frame.
const POLLUTION_BLD_FRAME_MS := 280.0

## pollution_building_1..2 frames.
const POLLUTION_BLD_FRAMES := 2

## "New item" sign offset above market buildings (px).
const MARKET_SIGN_OFFSET := Vector2(8, -46)

## Need-card gauge nine-patch horizontal cap width (px).
const GAUGE_PATCH_MARGIN := 4

## Minimum non-empty need-gauge fill width so the 9-patch caps read as a stub (px).
const GAUGE_MIN_FILL_W := 10.0

## Fill fraction below which a need gauge fill is hidden.
const GAUGE_MIN_SHOWN := 0.02

## Gauge fill color for full buildings and low needs.
const GAUGE_RED := Color(0.95, 0.28, 0.28)

## Default need-gauge fill color.
const GAUGE_CYAN := Color(4.0 / 255.0, 185.0 / 255.0, 235.0 / 255.0)

## Screen lift for capacity marks above the building sprite (px).
const CAP_LIFT := 64.0

## Capacity bar tip offset from the mark anchor (px).
const CAP_BAR_Y := -2.0

## Seconds the need card takes to slide in from the screen's left edge.
const NEED_SLIDE_T := 0.13

## Need level below which its gauge turns red (video 68:00).
const NEED_LOW_RED := 35.0

## Factory mark offset above the building origin (px).
const FACTORY_MARK_OFFSET := Vector2(0, -28)

## Seconds of glitch_t that map to full shader intensity.
const GLITCH_FULL_T := 1.4

## Minimum glitch shader intensity while active.
const GLITCH_MIN_INTENSITY := 0.35

## Card tip offset above the building sprite anchor (px).
const CARD_OFFSET := Vector2(0, -64.0)

## Console frame border thickness (px).
const CONSOLE_EDGE := 2.0

## Corner glyph size limits (px) and fraction of slot height (tuned visually).
const CORNER_GLYPH_MAX := 36.0

## Smallest console corner glyph size (px).
const CORNER_GLYPH_MIN := 14.0

## Console corner glyph size as a fraction of slot height.
const CORNER_GLYPH_HEIGHT_FRAC := 0.42

## Minimum inner height for swirl and side-glyph strips (px).
const CONSOLE_MIN_INNER := 8.0

## Side-glyph border inset when the strip has no "edge" meta (px).
const SIDE_GLYPH_EDGE_FALLBACK := 3.0

## Vertical position (0-1) of the swirl line in the log panel (pattern 0).
const SWIRL_LINE_ALONG := 0.55

## Swirl line strip height (px).
const SWIRL_LINE_H := 4.0

## Milliseconds per corner glyph animation frame.
const GLYPH_FRAME_MS := 160.0

## Gaze portrait size when a face is shown (px).
const GAZE_FACE_SIZE := Vector2(72, 72)

## Green console text and choice ink.
const CONSOLE_TEXT_INK := Color(0.22, 0.86, 0.28)

## Ink of the player's answers echoed in the console log.
const CONSOLE_INPUT_INK := Color(0.6, 0.6, 0.6)

## Choice button text padding (px), left side clears the corner glyphs.
const CHOICE_PAD_LEFT := 32

## Right padding of console choice button text (px).
const CHOICE_PAD_RIGHT := 22

## Top padding of console choice button text (px).
const CHOICE_PAD_TOP := 10

## Bottom padding of console choice button text (px).
const CHOICE_PAD_BOTTOM := 8

## Font size for console text and choices.
const CONSOLE_FONT_SIZE := 16

## Smallest font a long answer shrinks to so it fits its button.
const CHOICE_FONT_MIN := 11

## Top and bottom padding of an answer that still does not fit at CHOICE_FONT_MIN.
const CHOICE_PAD_TIGHT := 2

## Characters revealed per sync by the console typewriter.
const CONSOLE_CHARS_PER_TICK := 4

## Half-period of the blinking tap underscore (seconds).
const TAP_BLINK_HALF := 0.4

## Seconds to grow from, or shrink to, the small rectangle.
const TIME := 0.5

## Seconds the egg focus stays up after the starter egg lands.
const EGG_FOCUS_HOLD := 0.45

## Minimum focus SubViewport edge (px).
const FOCUS_PORT_MIN := 8

## Focus camera zoom for wood-frame scenes (talks and tutorial).
const FOCUS_ZOOM := 4.0

## Focus zoom that fits the market stall in the wood frame.
const MARKET_FOCUS_ZOOM := 2.2

## Focus zoom that fits the placed mine in the wood frame.
const MINE_FOCUS_ZOOM := 2.1

## Focus zoom that fits the rising monolith in the wood frame.
const MONOLITH_FOCUS_ZOOM := 2.2

## Screen lift above the tutorial focus subject (egg or thronglet) (px).
const TUTORIAL_FOCUS_LIFT := 8.0

## Screen lift above the gaze crowd center for the focus subject (px).
const TALK_FOCUS_LIFT := 14.0

## Screen lift that keeps the market roof inside the wood-frame hole (px).
const MARKET_FOCUS_LIFT := 18.0

## Screen lift that keeps the mine mound above the console in the wood-frame hole (px).
const MINE_FOCUS_LIFT := -16.0

## Screen lift that keeps the monolith stack inside the wood-frame hole (px).
const MONOLITH_FOCUS_LIFT := 28.0

## World point used when no gaze-home thronglets exist.
const TALK_FALLBACK_WORLD := ISLAND_POS

## Extra half-extent around the focus view for culling sprites (px).
const FOCUS_CULL_MARGIN := Vector2(40.0, 48.0)

## Darkness of the screen around the focus frame (alpha).
const FOCUS_DIM := 0.72

## Tutorial bubble: seconds before it pops (the subject blinks first, video 1:44.3).
const BUBBLE_DELAY := 0.1

## Tutorial bubble: seconds it stays a flat line before opening (1:44.40 to 1:44.53).
const BUBBLE_FLAT_T := 0.13

## Tutorial bubble height while flat (fraction of full).
const BUBBLE_FLAT := 0.15

## Tutorial bubble minimum size (screen px).
const BUBBLE_MIN := Vector2(46, 38)

## Seconds for the wood sign plank to rise from below the screen.
const SIGN_SLIDE_T := 0.5

## Panel top when it is down (px from the screen top).
const REST_Y := 82.0

## Seconds the slide down takes.
const SLIDE_T := 0.6

## Extra No places after the first dodge (px in the panel). First spot comes from the tscn.
const NO_DODGE := [Vector2(184, -24), Vector2(8, -24), Vector2(118, 92)]

## Button labels (SYS.PLAYERINPUT rows): Yes, No — applied at build for locale.
const YES_ROW := 3

## SYS.PLAYERINPUT row of the No label on the accept panel.
const NO_ROW := 4

## SYS.MENUS rows for the wipe title, body, and only button.
const TITLE_ROW := 0

## SYS.MENUS row of the game-over body text.
const BODY_ROW := 1

## SYS.MENUS row of the game-over only button.
const OOPS_ROW := 2

## Pooled one-shot SFX players (max overlapping SFX).
const SFX_POOL_SIZE := 8

## Level treated as silence for fades and zero volume (dB).
const SILENT_DB := -80.0

## Seconds to fade music/sting out before a video or SFX-then callback.
const DUCK_FADE_T := 0.5

## Music level restored after a non-logo video (dB).
const MUSIC_RESTORE_DB := -6.0

## Sting level restored after a non-logo video (dB).
const STING_RESTORE_DB := -4.0

## Seconds to fade music/sting back in after a video.
const RESTORE_FADE_T := 1.0

## Seconds before the first field bird one-shot.
const BIRD_FIRST_WAIT := 8.0

## Random gap range between field bird one-shots (s).
const BIRD_WAIT_MIN := 7.0

## Longest random gap between field bird one-shots (s).
const BIRD_WAIT_MAX := 14.0

## Wait before an SFX-then callback when the clip is missing (s).
const SFX_THEN_DEFAULT_WAIT := 0.35

## Minimum wait before an SFX-then callback (s).
const SFX_THEN_MIN_WAIT := 0.1

## Linear gain floor for world SFX/amb at the widest gameplay zoom.
const ZOOM_FAR_GAIN := 0.28

## Extra dB on field music so tool hits sit above the bed.
const MUSIC_FIELD_DB := -10.0

## Extra dB on colony chatter one-shots under the SFX slider.
const SFX_CHATTER_DB := -8.0

## Seconds a chatter bank waits before the same bank may play again.
const SFX_CHATTER_GAP := 0.45

## Max overlapping colony chatter one-shots so tool hits keep a free player.
const SFX_CHATTER_MAX := 3

## Music duck while a tool hit plays (dB).
const MUSIC_ACTION_DUCK_DB := -6.0

## Seconds to hold the action duck on the music bed.
const MUSIC_ACTION_DUCK_SEC := 0.22

## Player tool and break banks that stay at the SFX slider and duck music.
const SFX_ACTION := {
	"chop": true,
	"saw": true,
	"hammer": true,
	"pick": true,
	"rock_break": true,
	"rock_crack": true,
	"stump": true,
	"mop": true,
	"scrub": true,
	"grab": true,
	"rock_lift": true,
	"rock_drop": true,
}

## Colony and world chatter banks mixed under tool hits.
const SFX_CHATTER := {
	"apple": true,
	"emoji": true,
	"splash": true,
	"tub_in": true,
	"tub_out": true,
	"ball": true,
	"wood_grab": true,
	"wood_drop": true,
	"bone_grab": true,
	"bone_drop": true,
	"bones": true,
	"mitosis": true,
	"bird": true,
	"speed": true,
	"round_start": true,
	"glitch": true,
	"eye_glow": true,
	"uplink": true,
	"voice_sing": true,
	"voice_prrr": true,
	"voice_upset": true,
}

## Field music beds that rotate when a track ends.
const FIELD_MUSIC := [
	"fieldwork_140bpm_108bar.ogg",
	"thronglets_megafm_a_140bpm_72bar.ogg",
	"thronglets_megafm_b_140bpm_88bar.ogg",
]

## Canvas layer used when the captions layer must be created at runtime.
const CAPTIONS_LAYER := 1000

## Caption label z_index within its layer.
const CAPTION_Z := 90

## Caption wrap width inset from each screen edge (px).
const CAPTION_INSET_X := 80

## Caption font size and outline width.
const CAPTION_FONT_SIZE := 16

## Caption outline width (0 draws no outline).
const CAPTION_OUTLINE := 0

## Padding around caption text on the black plate (px).
const CAPTION_PLATE_PAD := 4

## Gap from the plate bottom to the screen bottom (px).
const CAPTION_PLATE_BOTTOM := 26

## Minimum per-line timing weight so short captions stay readable (chars).
const CAPTION_MIN_WEIGHT := 24.0

## Seconds per weight unit when the video length is unknown.
const CAPTION_SECS_PER_CHAR := 0.08

## Video length at or below which it is treated as unknown (s).
const MIN_VIDEO_LENGTH := 0.05

## WAV parsing: minimum file size (canonical 44-byte header).
const WAV_HEADER_MIN := 44

## WAV parsing: offset of the first chunk after the RIFF/WAVE header.
const WAV_FIRST_CHUNK := 12

## WAV parsing: chunk header size (4-byte id + 4-byte size).
const WAV_CHUNK_HEADER := 8

## WAV parsing: fmt field offsets for channels, sample rate and bits per sample.
const WAV_CHANNELS_AT := 22

## WAV fmt offset of the sample-rate field.
const WAV_RATE_AT := 24

## WAV fmt offset of the bits-per-sample field.
const WAV_BITS_AT := 34

## Sample rate used when the WAV header reports none (Hz).
const WAV_DEFAULT_RATE := 44100

## Scene paths the preview harness instantiates for HUD and boot captures.
const PATHS := [
	"res://scenes/boot/BootOpening.tscn",
	"res://scenes/boot/CrtOverlay.tscn",
	"res://scenes/dev/LabPanelResize.tscn",
	"res://scenes/dev/LabPanelScroll.tscn",
	"res://scenes/dev/LabPanelTitle.tscn",
	"res://scenes/hud/GlitchOverlay.tscn",
	"res://scenes/hud/SpeechBubble.tscn",
	"res://scenes/hud/SpeechBubbleGlyph.tscn",
	"res://scenes/hud/SpeechBubblePad.tscn",
	"res://scenes/hud/SpeechBubbleWord.tscn",
	"res://scenes/hud/StoryPanelArrow.tscn",
	"res://scenes/hud/StoryPanelProp.tscn",
	"res://scenes/hud/TutorialCarry.tscn",
	"res://scenes/hud/TutorialHand.tscn",
	"res://scenes/media/VideoPlayerLayer.tscn",
]

## Bones left around the site: more than one sculpture takes.
const BONES := SCULPTURE_NEED + 3

## Remaining guest time that counts as a full stay (1 s slack).
const STAY_OK_MIN := THEATRE_STAY - 1.0

## Distance from the center past which a thronglet has escaped (world px).
const ESCAPE_R := PEN_R + WALL + 8.0

## Distance from the middle of the gap's inner mouth, where escapers line up (world px).
const MOUTH_R := PEN_R - 18.0

## Fruit slots per apple tree (matches Constants.APPLE_SPOTS size).
const APPLE_FRUIT_SLOTS := 3

## Cell pixel size for dirt PNGs.
const CELL := int(WORLD_CELL)

## All four bits set (every cardinal, or every diagonal).
const MASK_ALL := N | E | S | W

## Alpha gained between spawn_progress 0 and 1.
const SPAWN_ALPHA_RAMP := 1.0 - SPAWN_MIN_ALPHA

## Normalized seconds to fully charge a hold-to-use player tool.
const TOOL_CHARGE := 0.55

## Hop distances tried from farthest to nearest when nudging a stuck agent out (px).
const UNSTICK_HOP_DISTS: Array[float] = [
	48.0, 40.0, 32.0, 24.0, 20.0, 16.0, 12.0, 10.0, 8.0, 6.0, 4.0
]

## Expected gem plaque height in pixels for HUD layout asserts.
const GEM_PLAQUE_H := 36

## UNLOCK_CARD_TABLE row of the card title.
const UNLOCK_CARD_TITLE_ROW := 0

## UNLOCK_CARD_TABLE row of the card button.
const UNLOCK_CARD_BUTTON_ROW := 1

## UNLOCK_CARD_TABLE row of the glitched card button.
const UNLOCK_CARD_GLITCH_BUTTON_ROW := 13

## SYS.MARKET row for an empty offer slot.
const MARKET_EMPTY_ROW := 14

## Catalog tables keyed by identity ids.

## Icon of one ore unit of each grade, indexed by ORE_GRADE_* (index 0 unused).
const ORE_GRADE_ICON := [
	Catalog.ICON_ORE,
	Catalog.ICON_ORE,
	Catalog.ICON_ORE_SUPER,
	Catalog.ICON_ORE_MEGA,
	Catalog.ICON_ORE_ULTRA
]

## Speech-bubble thought glyphs, one PNG per icon in ui/hud/glyphs.
## Every icon _thought_icon can return needs a glyph here; others show no glyph.
const BARK_ICON := {
	Catalog.ICON_APPLE: "res://resources/ui/hud/glyphs/apple.png",
	Catalog.ICON_HEART: "res://resources/ui/hud/glyphs/heart.png",
	Catalog.ICON_SPONGE: "res://resources/ui/hud/glyphs/sponge.png",
	Catalog.ICON_BALL: "res://resources/ui/hud/glyphs/ball.png",
	Catalog.ICON_TUB: "res://resources/ui/hud/glyphs/tub.png",
	Catalog.ICON_ROCK: "res://resources/ui/hud/glyphs/rock.png",
	Catalog.ICON_FIRE: "res://resources/ui/hud/glyphs/fire.png",
	Catalog.ICON_ROUND: "res://resources/ui/hud/glyphs/round.png",
	Catalog.ICON_ORE: "res://resources/ui/hud/glyphs/ore.png",
	Catalog.ICON_FLOWER: "res://resources/ui/hud/glyphs/flower.png",
	Catalog.ICON_DWELL: "res://resources/ui/hud/glyphs/dwell.png",
	Catalog.ICON_THEATRE: "res://resources/ui/hud/glyphs/theatre.png",
	Catalog.ICON_MARKET: "res://resources/ui/hud/glyphs/market.png",
	Catalog.ICON_TREE: "res://resources/ui/hud/glyphs/tree.png",
	Catalog.ICON_AXE: "res://resources/ui/hud/glyphs/axe.png",
	Catalog.ICON_WOOD: "res://resources/ui/hud/glyphs/wood.png",
	Catalog.ICON_SKULL: "res://resources/ui/hud/glyphs/skull.png",
	Catalog.ICON_NOTE: "res://resources/ui/hud/glyphs/note.png",
	Catalog.ICON_ABC: "res://resources/ui/hud/glyphs/abc.png",
	Catalog.ICON_ARM: "res://resources/ui/hud/glyphs/arm.png",
	Catalog.ICON_THRONGLET: "res://resources/ui/hud/glyphs/thronglet.png",
	Catalog.ICON_FACE_HAPPY: "res://resources/ui/hud/glyphs/face_happy.png",
	Catalog.ICON_FACE_THINK: "res://resources/ui/hud/glyphs/face_think.png",
	Catalog.ICON_FACE_ANGRY: "res://resources/ui/hud/glyphs/face_angry.png",
	Catalog.ICON_EYES: "res://resources/ui/hud/glyphs/eyes.png",
}

## Glyph tokens only talks use, drawn in the console (bubble glyph, else toolbar icon). Talks also
## use every BARK_GLYPH token; unknown tokens are dropped.
const TALK_GLYPH := {
	"bug": Catalog.ICON_BUG,
	"gem": Catalog.ICON_GEM,
	"ore": Catalog.ICON_ORE,
	"hammer": Catalog.ICON_HAMMER,
	"rock": Catalog.ICON_ROCK,
}

## Glyph tokens allowed inside bark lines, written as {name} in lines.json.
const BARK_GLYPH := {
	"apple": Catalog.ICON_APPLE,
	"ball": Catalog.ICON_BALL,
	"sponge": Catalog.ICON_SPONGE,
	"heart": Catalog.ICON_HEART,
	"tub": Catalog.ICON_TUB,
	"round": Catalog.ICON_ROUND,
	"tree": Catalog.ICON_TREE,
	"axe": Catalog.ICON_AXE,
	"log": Catalog.ICON_WOOD,
	"skull": Catalog.ICON_SKULL,
	"note": Catalog.ICON_NOTE,
	"abc": Catalog.ICON_ABC,
	"arm": Catalog.ICON_ARM,
	"thronglet": Catalog.ICON_THRONGLET,
	"happy": Catalog.ICON_FACE_HAPPY,
	"think": Catalog.ICON_FACE_THINK,
	"angry": Catalog.ICON_FACE_ANGRY,
	"eyes": Catalog.ICON_EYES,
}

## 16px icons in ui/icons/small, used where an icon has no HQ toolbar glyph.
const SMALL_ICON := {
	Catalog.ICON_APPLE: "res://resources/ui/icons/small/apple.png",
	Catalog.ICON_BALL: "res://resources/ui/icons/small/ball.png",
	Catalog.ICON_TREE: "res://resources/ui/icons/small/tree.png",
	Catalog.ICON_STUMP: "res://resources/ui/icons/small/stump.png",
	Catalog.ICON_ROCK: "res://resources/ui/icons/small/rock.png",
	Catalog.ICON_ORE_ROCK: "res://resources/ui/icons/small/ore_rock.png",
	Catalog.ICON_NODE: "res://resources/ui/icons/small/node.png",
	Catalog.ICON_SUPER: "res://resources/ui/icons/small/super.png",
	Catalog.ICON_WOOD: "res://resources/ui/icons/small/wood.png",
	Catalog.ICON_BONE: "res://resources/ui/icons/small/bone.png",
	Catalog.ICON_ORE: "res://resources/ui/icons/small/ore.png",
	Catalog.ICON_APPLE_TREE: "res://resources/structures/icons/small/apple_tree.png",
	Catalog.ICON_TUB: "res://resources/structures/icons/small/tub.png",
	Catalog.ICON_ROUND: "res://resources/structures/icons/small/round.png",
	Catalog.ICON_DWELL: "res://resources/structures/icons/small/dwell.png",
	Catalog.ICON_FANCY: "res://resources/structures/icons/small/fancy.png",
	Catalog.ICON_MINE: "res://resources/structures/icons/small/mine.png",
	Catalog.ICON_MINE2: "res://resources/structures/icons/small/mine2.png",
	Catalog.ICON_FACTORY: "res://resources/structures/icons/small/factory.png",
	Catalog.ICON_FACTORY2: "res://resources/structures/icons/small/factory2.png",
	Catalog.ICON_THEATRE: "res://resources/structures/icons/small/theatre.png",
	Catalog.ICON_MARKET: "res://resources/structures/icons/small/market.png",
	Catalog.ICON_FLOWER: "res://resources/structures/icons/small/flower.png",
	Catalog.ICON_STATUE: "res://resources/structures/icons/small/statue.png",
	Catalog.ICON_MONOLITH: "res://resources/ui/icons/small/monolith.png",
	Catalog.ICON_GOO: "res://resources/ui/icons/small/goo.png",
	Catalog.ICON_AXE: "res://resources/sprites/world/tools/axe/icon_small.png",
	Catalog.ICON_HAMMER: "res://resources/sprites/world/tools/hammer/icon_small.png",
	Catalog.ICON_SPONGE: "res://resources/sprites/world/tools/sponge/icon_small.png",
	Catalog.ICON_PICK: "res://resources/sprites/world/tools/pick/icon_small.png",
	Catalog.ICON_BUG: "res://resources/sprites/world/tools/bug/icon_small.png",
	Catalog.ICON_GRAB: "res://resources/sprites/world/tools/grab/icon_small.png",
	Catalog.ICON_SAW: "res://resources/sprites/world/tools/saw/icon_small.png",
	Catalog.ICON_MOP: "res://resources/sprites/world/tools/mop/icon_small.png",
	Catalog.ICON_SWARM: "res://resources/sprites/world/tools/swarm/icon_small.png",
	Catalog.ICON_GEM: "res://resources/ui/icons/small/gem.png",
	Catalog.ICON_EGG: "res://resources/ui/icons/small/egg.png",
	Catalog.ICON_FX_CHOP: "res://resources/ui/icons/small/fx_chop.png",
	Catalog.ICON_FX_HAMMER: "res://resources/ui/icons/small/fx_hammer.png",
	Catalog.ICON_ORE_MEGA: "res://resources/ui/icons/small/ore_mega.png",
	Catalog.ICON_ORE_SUPER: "res://resources/ui/icons/small/ore_super.png",
	Catalog.ICON_ORE_ULTRA: "res://resources/ui/icons/small/ore_ultra.png",
	Catalog.ICON_WOOD_STATUE: "res://resources/structures/icons/small/wood_statue.png",
	Catalog.ICON_FIRE: "res://resources/ui/icons/small/fire.png",
	Catalog.ICON_TOTEM: "res://resources/ui/icons/small/totem.png",
	Catalog.ICON_SUPERBUG: "res://resources/ui/icons/small/superbug.png",
}

## HQ toolbar glyphs. Tools live with their world sprites; building glyphs live in structures/icons; other glyphs stay in ui/icons. Missing keys fall back to SMALL_ICON.
const MENU_ICON := {
	Catalog.ICON_APPLE: "res://resources/ui/icons/apple.png",
	Catalog.ICON_BALL: "res://resources/ui/icons/ball.png",
	Catalog.ICON_AXE: "res://resources/sprites/world/tools/axe/icon.png",
	Catalog.ICON_HAMMER: "res://resources/sprites/world/tools/hammer/icon.png",
	Catalog.ICON_SPONGE: "res://resources/sprites/world/tools/sponge/icon.png",
	Catalog.ICON_PICK: "res://resources/sprites/world/tools/pick/icon.png",
	Catalog.ICON_BUG: "res://resources/sprites/world/tools/bug/icon.png",
	Catalog.ICON_SAW: "res://resources/sprites/world/tools/saw/icon.png",
	Catalog.ICON_GRAB: "res://resources/sprites/world/tools/grab/icon.png",
	Catalog.ICON_MOP: "res://resources/sprites/world/tools/mop/icon.png",
	Catalog.ICON_SWARM: "res://resources/sprites/world/tools/swarm/icon.png",
	Catalog.ICON_APPLE_TREE: "res://resources/structures/icons/apple_tree.png",
	Catalog.ICON_TUB: "res://resources/structures/icons/tub.png",
	Catalog.ICON_ROUND: "res://resources/structures/icons/round.png",
	Catalog.ICON_DWELL: "res://resources/structures/icons/dwell.png",
	Catalog.ICON_FANCY: "res://resources/structures/icons/fancy.png",
	Catalog.ICON_MINE: "res://resources/structures/icons/mine.png",
	Catalog.ICON_MINE2: "res://resources/structures/icons/mine2.png",
	Catalog.ICON_FACTORY: "res://resources/structures/icons/factory.png",
	Catalog.ICON_FACTORY2: "res://resources/structures/icons/factory2.png",
	Catalog.ICON_THEATRE: "res://resources/structures/icons/theatre.png",
	Catalog.ICON_MARKET: "res://resources/structures/icons/market.png",
	Catalog.ICON_FLOWER: "res://resources/structures/flower.png",
	Catalog.ICON_STATUE: "res://resources/structures/icons/statue.png",
	Catalog.ICON_WOOD_STATUE: "res://resources/structures/icons/wood_statue.png",
	Catalog.ICON_FIRE: "res://resources/ui/icons/fire.png",
}

## Unlock keys that open a collective gaze talk.
## Early-colony bathtub, apple tree, roundabout, hammer and axe open only the card.
## Market dwelling, chainsaw, theatre, mine II and fancy dwelling also open only the card.
const UNLOCK_TALK := {
	"market": "unlock_market",
	"pickaxe": "unlock_pickaxe",
	"mine": "unlock_mine",
	"factory": "unlock_factory",
	"factory2": "unlock_factory2",
	"grabber": "unlock_grabber",
	"mop": "unlock_mop",
	"swarm": "unlock_swarm",
}

## Unlocks that open the "New item!" card. The tutorial's apple, ball and sponge do not.
##   head   int     UNLOCK_CARD_TABLE row of "You've unlocked X!".
##   blurb  int     UNLOCK_CARD_TABLE row of the one-line description.
##   text   String  Description used instead of a row (the original one does not fit this game).
##   icon   int     ICON_* id of the picture.
##   glitch bool    Corrupted card: glitched button label.
const UNLOCK_CARD := {
	"bathtub": {"head": 4, "blurb": 5, "icon": Catalog.ICON_TUB},
	"apple_tree": {"head": 6, "blurb": 7, "icon": Catalog.ICON_APPLE_TREE},
	"roundabout": {"head": 8, "blurb": 9, "icon": Catalog.ICON_ROUND},
	"hammer": {"head": 10, "blurb": 11, "icon": Catalog.ICON_HAMMER},
	"axe": {"head": 2, "blurb": 3, "icon": Catalog.ICON_AXE},
	"bug":
	{
		"head": 12,
		"text": "la envía el creador == abre cuerpos,,, deja hueso",
		"icon": Catalog.ICON_BUG,
		"glitch": true,
	},
	"pickaxe": {"head": 30, "blurb": 31, "icon": Catalog.ICON_PICK},
	"mine": {"head": 18, "blurb": 19, "icon": Catalog.ICON_MINE},
	"dwelling": {"head": 16, "blurb": 17, "icon": Catalog.ICON_DWELL},
	"factory": {"head": 14, "blurb": 15, "icon": Catalog.ICON_FACTORY},
	"chainsaw": {"head": 33, "blurb": 32, "icon": Catalog.ICON_SAW},
	"grabber": {"head": 41, "blurb": 42, "icon": Catalog.ICON_GRAB},
	"mop": {"head": 21, "blurb": 22, "icon": Catalog.ICON_MOP},
	"theatre": {"head": 20, "blurb": 23, "icon": Catalog.ICON_THEATRE},
	"flower": {"head": 36, "blurb": 37, "icon": Catalog.ICON_FLOWER},
	"sculpture_wood": {"head": 38, "blurb": 40, "icon": Catalog.ICON_WOOD_STATUE},
	"sculpture_bone": {"head": 39, "blurb": 40, "icon": Catalog.ICON_STATUE},
	"swarm": {"head": 34, "blurb": 35, "icon": Catalog.ICON_SWARM},
	"factory2": {"head": 24, "blurb": 25, "icon": Catalog.ICON_FACTORY2},
	"mine2": {"head": 26, "blurb": 29, "icon": Catalog.ICON_MINE2},
	"fancy": {"head": 27, "blurb": 28, "icon": Catalog.ICON_FANCY},
}

## Toolbar metadata rows mapping tool ids to labels, icons, and hints.
const TOOL_INFO := [
	{"tool": Catalog.TOOL_EYE, "label": "", "icon": -1, "hint": ""},
	{
		"tool": Catalog.TOOL_APPLE,
		"unlock": "apple",
		"label": "MANZANA",
		"icon": Catalog.ICON_APPLE,
		"hint": "SUELTA UNA MANZANA. SE LA COMEN Y DESAPARECE."
	},
	{
		"tool": Catalog.TOOL_BALL,
		"unlock": "ball",
		"label": "BALÓN",
		"icon": Catalog.ICON_BALL,
		"hint": "EL BALÓN ENTRETIENE A POCOS A LA VEZ."
	},
	{
		"tool": Catalog.TOOL_SPONGE,
		"unlock": "sponge",
		"label": "ESPONJA",
		"icon": Catalog.ICON_SPONGE,
		"hint": "FROTA PARA LAVAR A VARIOS A LA VEZ. PARA AL 100%."
	},
	{
		"tool": Catalog.TOOL_AXE,
		"unlock": "axe",
		"label": "HACHA",
		"icon": Catalog.ICON_AXE,
		"hint": "MANTÉN SOBRE UN ÁRBOL. CARGA Y TALA. MATA MULTIS CERCA."
	},
	{
		"tool": Catalog.TOOL_HAMMER,
		"unlock": "hammer",
		"label": "MARTILLO",
		"icon": Catalog.ICON_HAMMER,
		"hint": "MANTÉN SOBRE TOCÓN, ROCA O ESTRUCTURA. CARGA Y PICA."
	},
	{
		"tool": Catalog.TOOL_BUG,
		"unlock": "bug",
		"label": "BICHO",
		"icon": Catalog.ICON_BUG,
		"hint": "DESUELLA A UNO, VIVO O MUERTO, Y DEJA HUESO."
	},
	{
		"tool": Catalog.TOOL_PICK,
		"unlock": "pickaxe",
		"label": "PICO",
		"icon": Catalog.ICON_PICK,
		"hint": "MANTÉN: CARGA Y ROMPE ROCAS Y TOCONES DEL ÁREA. NO MATA MULTIS."
	},
	{
		"tool": Catalog.TOOL_SAW,
		"unlock": "chainsaw",
		"label": "MOTOSIERRA",
		"icon": Catalog.ICON_SAW,
		"hint": "MANTÉN: VE EL ÁREA, CARGA Y TALA TODO. MATA MULTIS."
	},
	{
		"tool": Catalog.TOOL_GRAB,
		"unlock": "grabber",
		"label": "MANO",
		"icon": Catalog.ICON_GRAB,
		"hint": "MANTÉN: CARGA, JUNTA LO DEL SUELO Y MUÉVELO. AL SOLTAR SE ESPARCE."
	},
	{
		"tool": Catalog.TOOL_MOP,
		"unlock": "mop",
		"label": "FREGONA",
		"icon": Catalog.ICON_MOP,
		"hint": "LIMPIA SUELO MORADO Y THRONGLETS EN UN RADIO."
	},
	{
		"tool": Catalog.TOOL_SWARM,
		"unlock": "swarm",
		"label": "ENJAMBRE",
		"icon": Catalog.ICON_SWARM,
		"hint": "DESUELLA EN UN RADIO."
	},
]

## Per-building rules, keyed by BLD_* kind. Read through the building_* / icon_for_building
## accessors; any omitted key falls back to the default shown in [brackets].
## Layout and sprite tuning (footprint, reach, scale, offsets) lives in PropTune.BUILDING.
##
## Placement and UI:
##   unlock      String   Key in sim.unlocks that makes the building placeable.
##   wood        int      Wood cost to place it.
##   label       String   Uppercase name for the toolbar.
##   icon        int      ICON_* id for toolbar and world sprite. [Catalog.ICON_MARKET]
##   title       String   Name on the selected-building info card. [label]
##   blurb       String   Description on the info card. [""]
##
## Pathing and visual states:
##   blocks      bool     Pad cells block walking and items (mines are walkable). [false]
##   active      bool     Has an occupied/working sprite state. [false]
##   goo         bool     Can accumulate pollution goo overlays. [false]
##   selectable  bool     Tapping focuses it and opens the info card. [false]
const BUILD_INFO := {
	Catalog.BLD_APPLE:
	{
		"unlock": "apple_tree",
		"wood": 0,
		"label": "MANZANO",
		"icon": Catalog.ICON_APPLE_TREE,
		"title": "Manzano",
		"blurb": "Crecen manzanas que alimentan a los multis",
		"blocks": true
	},
	Catalog.BLD_TUB:
	{
		"unlock": "bathtub",
		"wood": 0,
		"label": "BAÑERA",
		"icon": Catalog.ICON_TUB,
		"title": "Bañera",
		"blurb": "Limpia a quien se mete",
		"blocks": true
	},
	Catalog.BLD_ROUND:
	{
		"unlock": "roundabout",
		"wood": 0,
		"label": "TIOVIVO",
		"icon": Catalog.ICON_ROUND,
		"title": "Tiovivo",
		"blurb": "Los multis giran alrededor",
		"blocks": true
	},
	Catalog.BLD_DWELL:
	{
		"unlock": "dwelling",
		"wood": 0,
		"label": "VIVIENDA",
		"icon": Catalog.ICON_DWELL,
		"title": "Vivienda",
		"blurb": "Alimenta y asea a varios multis a la vez",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	Catalog.BLD_FANCY:
	{
		"unlock": "fancy",
		"wood": 3,
		"label": "VIVIENDA DE LUJO",
		"icon": Catalog.ICON_FANCY,
		"title": "Vivienda de lujo",
		"blurb": "Alimenta y asea a un número mayor de multis",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	Catalog.BLD_MINE:
	{
		"unlock": "mine",
		"wood": 0,
		"label": "MINA",
		"icon": Catalog.ICON_MINE,
		"title": "Mina",
		"blurb": "Extrae mineral de las profundidades",
		"active": true,
		"goo": true,
		"selectable": true
	},
	Catalog.BLD_MINE2:
	{
		"unlock": "mine2",
		"wood": 3,
		"label": "MINA II",
		"icon": Catalog.ICON_MINE2,
		"title": "Mina II",
		"blurb": "Extrae mineral más potente de las profundidades",
		"active": true,
		"goo": true,
		"selectable": true
	},
	Catalog.BLD_FACTORY:
	{
		"unlock": "factory",
		"wood": 0,
		"label": "FÁBRICA",
		"icon": Catalog.ICON_FACTORY,
		"title": "Fábrica",
		"blurb": "Convierte el mineral en gemas",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	Catalog.BLD_FACTORY2:
	{
		"unlock": "factory2",
		"wood": 4,
		"label": "FÁBRICA II",
		"icon": Catalog.ICON_FACTORY2,
		"title": "Fábrica II",
		"blurb": "Convierte el mineral en gemas a mayor velocidad",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	Catalog.BLD_THEATRE:
	{
		"unlock": "theatre",
		"wood": 0,
		"label": "TEATRO",
		"icon": Catalog.ICON_THEATRE,
		"title": "Teatro",
		"blurb": "Entretiene a muchos multis y aplica un efecto de velocidad",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	Catalog.BLD_MARKET:
	{
		"unlock": "market",
		"wood": 0,
		"label": "MERCADO",
		"icon": Catalog.ICON_MARKET,
		"title": "Mercado",
		"blurb": "Compra herramientas y estructuras con gemas",
		"blocks": true
	},
	Catalog.BLD_FLOWER:
	{
		"unlock": "flower",
		"wood": 0,
		"label": "FLOR",
		"icon": Catalog.ICON_FLOWER,
		"title": "Flor",
		"blurb": "Es bonita",
		"blocks": true
	},
	Catalog.BLD_STATUE:
	{
		"unlock": "sculpture_bone",
		"wood": 0,
		"label": "ESCULTURA",
		"icon": Catalog.ICON_STATUE,
		"title": "Estatua de hueso",
		"blurb": "Los multis la levantan con huesos",
		"blocks": true
	},
	Catalog.BLD_WOOD:
	{
		"unlock": "sculpture_wood",
		"wood": 0,
		"label": "TALLA",
		"icon": Catalog.ICON_WOOD_STATUE,
		"title": "Estatua de madera",
		"blurb": "Los multis la levantan con madera",
		"blocks": true
	},
}

## Per-feature rules (trees, rocks, nodes, props...), keyed by FEAT_* kind. Read through
## the feature_* / icon_for_feature accessors; omitted keys use the [default].
## Footprint and sprite tuning (scale, offset) lives in PropTune.FEATURE.
##
##   icon        int      ICON_* id for toolbar and world sprite. [Catalog.ICON_ROCK]
##   blocks      bool     Blocks walking and items on its cells. [false]
##   ore         Dictionary  Keys above that change when the feature carries ore (ore > 0).
const FEATURE_INFO := {
	Catalog.FEAT_TREE: {"icon": Catalog.ICON_TREE, "blocks": true},
	Catalog.FEAT_STUMP: {"icon": Catalog.ICON_STUMP},
	Catalog.FEAT_ROCK:
	{"icon": Catalog.ICON_ROCK, "blocks": true, "ore": {"icon": Catalog.ICON_ORE_ROCK}},
	Catalog.FEAT_NODE: {"icon": Catalog.ICON_NODE, "blocks": true},
	Catalog.FEAT_SUPER: {"icon": Catalog.ICON_SUPER, "blocks": true},
	Catalog.FEAT_FLOWER: {"icon": Catalog.ICON_FLOWER},
	Catalog.FEAT_MONOLITH: {"icon": Catalog.ICON_MONOLITH, "blocks": true},
	Catalog.FEAT_ORE_MEGA: {"icon": Catalog.ICON_ORE_MEGA, "blocks": true},
	Catalog.FEAT_ORE_SUPER: {"icon": Catalog.ICON_ORE_SUPER, "blocks": true},
	Catalog.FEAT_ORE_ULTRA: {"icon": Catalog.ICON_ORE_ULTRA, "blocks": true},
	Catalog.FEAT_FIRE: {"icon": Catalog.ICON_FIRE},
	Catalog.FEAT_TOTEM: {"icon": Catalog.ICON_TOTEM, "blocks": true},
}

## Per-item rules (loose ground items), keyed by ITEM_* kind. Read through the item_* /
## icon_for_item accessors; omitted keys use the [default].
## Sprite tuning (scale, offset) lives in PropTune.ITEM.
##
##   icon        int      ICON_* id for HUD and world sprite. [Catalog.ICON_APPLE]
##   free_drop   bool     Dropping keeps the cursor position instead of snapping to the
##                        tile grid (care drops: apple, ball, egg). [false]
const ITEM_INFO := {
	Catalog.ITEM_APPLE: {"icon": Catalog.ICON_APPLE, "free_drop": true},
	Catalog.ITEM_BALL: {"icon": Catalog.ICON_BALL, "free_drop": true},
	Catalog.ITEM_WOOD: {"icon": Catalog.ICON_WOOD},
	Catalog.ITEM_BONE: {"icon": Catalog.ICON_BONE},
	Catalog.ITEM_ORE: {"icon": Catalog.ICON_ORE},
	Catalog.ITEM_EGG: {"icon": Catalog.ICON_EGG, "free_drop": true},
}

## EffectTune row whose "radius" is each area tool's reach. Tools not listed act on a
## single target and have no radius.
const TOOL_RADIUS_TUNE := {
	Catalog.TOOL_SAW: "tool:saw",
	Catalog.TOOL_PICK: "tool:pick",
	Catalog.TOOL_HAMMER: "tool:hammer",
	Catalog.TOOL_GRAB: "tool:grab",
	Catalog.TOOL_MOP: "act:mop",
	Catalog.TOOL_SPONGE: "act:sponge",
	Catalog.TOOL_SWARM: "tool:swarm",
}

## Loose item each care tool drops on use (player_tools.apply).
const TOOL_DROPS := {
	Catalog.TOOL_APPLE: Catalog.ITEM_APPLE,
	Catalog.TOOL_BALL: Catalog.ITEM_BALL,
}

## Gem shop offers in run order. name_row/desc_row index SYS.MARKET lines.
const MARKET := {
	"pickaxe": {"cost": 15, "name_row": 6, "desc_row": 15, "icon": Catalog.ICON_PICK},
	"mine": {"cost": 50, "name_row": 7, "desc_row": 16, "icon": Catalog.ICON_MINE},
	"dwelling": {"cost": 200, "name_row": 1, "desc_row": 17, "icon": Catalog.ICON_DWELL},
	"factory": {"cost": 300, "name_row": 4, "desc_row": 5, "icon": Catalog.ICON_FACTORY},
	"chainsaw": {"cost": 400, "name_row": 0, "desc_row": 18, "icon": Catalog.ICON_SAW},
	"theatre": {"cost": 1000, "name_row": 10, "desc_row": 11, "icon": Catalog.ICON_THEATRE},
	"factory2": {"cost": 5000, "name_row": 12, "desc_row": 13, "icon": Catalog.ICON_FACTORY2},
	"mine2": {"cost": 120000, "name_row": 8, "desc_row": 9, "icon": Catalog.ICON_MINE2},
	"fancy": {"cost": 200000, "name_row": 2, "desc_row": 3, "icon": Catalog.ICON_FANCY},
}

## Talk events point at DialogueBook trees. allow gates confirm actions by final choice index.
const GAZE := {
	"unlock_axe": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_hammer": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_bathtub": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_apple_tree": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_roundabout": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_market": {"kind": "reflect", "tree": "CH02_SEE_103MARKET", "allow": [0, 1, 2]},
	"unlock_pickaxe": {"kind": "reflect", "tree": "CH02_SEE_105PICKAXE", "allow": [0, 1, 2]},
	"unlock_mine": {"kind": "reflect", "tree": "CH02_SEE_114ORE", "allow": [0, 1, 2]},
	"unlock_factory": {"kind": "reflect", "tree": "CH02_SEE_107FACTORY", "allow": [0, 1, 2]},
	"unlock_factory2": {"kind": "reflect", "tree": "ITEM_FACTORY2UN", "allow": [0, 1, 2]},
	"unlock_grabber": {"kind": "reflect", "tree": "CH02_SEE_119GRAB", "allow": [0, 1, 2]},
	"unlock_mop": {"kind": "reflect", "tree": "CH02_SEE_116MOP", "allow": [0, 1, 2]},
	"unlock_swarm": {"kind": "reflect", "tree": "ITEM_SUPERBUGUN", "allow": [0, 1, 2]},
	"neglect": {"kind": "reflect", "tree": "CH02_SEE_700DEATH", "allow": [0, 1, 2]},
	"tool": {"kind": "reflect", "tree": "CH01_S07_030CARELES", "allow": [0, 1, 2]},
	"bug": {"kind": "confirm", "tree": "confirm_bug", "allow": [0, 1]},
	"goo": {"kind": "reflect", "tree": "CH02_SEE_115POLLUTE", "allow": [0, 1, 2]},
	"burn": {"kind": "confirm", "tree": "confirm_burn", "allow": [0, 1]},
	"learn_self": {"kind": "reflect", "tree": "CH02_S03_010INT1", "allow": [0, 1, 2]},
	"what_is_care": {"kind": "reflect", "tree": "CH01_S06_WHATISLOVE", "allow": [0, 1, 2]},
	"work_life": {"kind": "reflect", "tree": "CH02_SEE_300WORKLIF", "allow": [0, 1, 2]},
	"monolith_appear": {"kind": "reflect", "tree": "", "allow": [0]},
	# The story after the tutorial (Constants.BEATS), and talks a first building opens.
	"story_hello": {"kind": "reflect", "tree": "CH01_S03_010HELLO", "allow": [0, 1, 2]},
	"story_monolith": {"kind": "reflect", "tree": "CH01_S06_010MLTH1", "allow": [0, 1, 2]},
	"story_bug_hint": {"kind": "reflect", "tree": "CH01_S06_015HINT", "allow": [0, 1, 2]},
	"story_no_lumber": {"kind": "reflect", "tree": "CH01_S07_020NOLUMBE", "allow": [0, 1, 2]},
	"story_careful": {"kind": "reflect", "tree": "CH01_S07_040CAREFUL", "allow": [0, 1, 2]},
	"story_mine_placed": {"kind": "reflect", "tree": "CH02_SEE_120MINE2", "allow": [0, 1, 2]},
	"story_factory_placed": {"kind": "reflect", "tree": "CH02_SEE_108FACTORY", "allow": [0, 1, 2]},
	"story_dwelling_placed": {"kind": "reflect", "tree": "CH02_SEE_102DWELL", "allow": [0, 1, 2]},
	"story_flower": {"kind": "reflect", "tree": "CH02_SEE_200FLOWER", "allow": [0, 1, 2]},
	"story_theatre": {"kind": "reflect", "tree": "CH02_SEE_113THEATRE", "allow": [0, 1, 2]},
	"story_statue": {"kind": "reflect", "tree": "CH02_SEE_500STATUE", "allow": [0, 1, 2]},
	"story_statue_done": {"kind": "reflect", "tree": "CH02_SEE_501COMPLET", "allow": [0, 1, 2]},
	"story_assess": {"kind": "reflect", "tree": "CH02_S03_020INT2", "allow": [0, 1, 2]},
	"story_process": {"kind": "reflect", "tree": "CH02_SEE_400PROCESS", "allow": [0, 1, 2]},
	"story_playstyle": {"kind": "reflect", "tree": "CH02_020PLAYSTY", "allow": [0, 1, 2]},
}

## Player acts counted by SimDiscoveries.count: key -> {"id": entry, "at": count}.
const COUNTED := {
	"apples": {"id": "likes_apples", "at": APPLES_MANY},
	"balls": {"id": "likes_balls", "at": BALLS_MANY},
	"hammer": {"id": "likes_hammer", "at": HAMMER_MANY},
	"decorations": {"id": "decorations_many", "at": DECORATIONS_MANY},
	"washes": {"id": "env_repair", "at": WASHES_MANY},
	"dirty_kills": {"id": "dirty_kills", "at": DIRTY_KILLS_MANY},
}

## Death discoveries; learning all of them teaches "all_deaths".
const DEATH_IDS: Array[String] = ["starve", "void", "rock_kill", "axe_kill", "deflesh"]
## Deaths by a player tool; the first one also teaches "tools_deadly".
const TOOL_KILL_IDS: Array[String] = ["rock_kill", "axe_kill", "deflesh"]

## Value codes the reference types in its aug burst before a discovery.
const AUG_CODES: Array[String] = ["VOL", "EFF", "CAR", "INQ", "PRO", "CRE"]

## id -> {"row": TABLE row, "aug": one of AUG_CODES}. The window and the aug burst
## take the colour of that code.
const ENTRIES := {
	# A thronglet dies, by cause.
	"starve": {"row": 28, "aug": "VOL"},
	"void": {"row": 29, "aug": "VOL"},
	"rock_kill": {"row": 26, "aug": "VOL"},
	"axe_kill": {"row": 25, "aug": "VOL"},
	"deflesh": {"row": 27, "aug": "VOL"},
	"pollution_death": {"row": 44, "aug": "VOL"},
	"all_deaths": {"row": 19, "aug": "VOL"},
	"trapped": {"row": 38, "aug": "VOL"},
	"tools_deadly": {"row": 43, "aug": "VOL"},
	"dirty_kills": {"row": 33, "aug": "VOL"},
	# Milestones.
	"deaths_many": {"row": 5, "aug": "INQ"},
	"population_many": {"row": 12, "aug": "INQ"},
	"trees_chopped_many": {"row": 23, "aug": "INQ"},
	"rubbish_void": {"row": 18, "aug": "INQ"},
	"polluted_many": {"row": 8, "aug": "EFF"},
	"expansion": {"row": 9, "aug": "INQ"},
	"land_exploited": {"row": 39, "aug": "PRO"},
	"rocks_yield": {"row": 40, "aug": "PRO"},
	"env_repair": {"row": 41, "aug": "CAR"},
	# How the player answers.
	"wants_help": {"row": 0, "aug": "CAR"},
	"changes_course": {"row": 4, "aug": "INQ"},
	"unsure": {"row": 1, "aug": "INQ"},
	# Player taste, counted.
	"likes_apples": {"row": 6, "aug": "CAR"},
	"likes_balls": {"row": 7, "aug": "CRE"},
	"likes_hammer": {"row": 34, "aug": "PRO"},
	"decorations_many": {"row": 22, "aug": "CRE"},
	# A finished sculpture, by its material.
	"wood_elegant": {"row": 15, "aug": "CRE"},
	"sculpt_ivory": {"row": 16, "aug": "VOL"},
	# Dialogue choices.
	"love_makes_love": {"row": 36, "aug": "CRE"},
	"love_transaction": {"row": 37, "aug": "EFF"},
	"people_are_love": {"row": 35, "aug": "CRE"},
	"care_always": {"row": 10, "aug": "CAR"},
	"life_precious": {"row": 2, "aug": "CAR"},
	"progress_priority": {"row": 3, "aug": "PRO"},
	"life_expendable": {"row": 11, "aug": "EFF"},
	"death_remembered": {"row": 31, "aug": "INQ"},
	"death_complicated": {"row": 32, "aug": "INQ"},
	"rest_is_weak": {"row": 13, "aug": "EFF"},
	"health_first": {"row": 30, "aug": "CAR"},
	"player_curious": {"row": 20, "aug": "CRE"},
	"player_rude": {"row": 21, "aug": "VOL"},
	"churn_corpses": {"row": 14, "aug": "EFF"},
	"work_balance": {"row": 42, "aug": "CAR"},
	"trees_beautiful": {"row": 17, "aug": "CRE"},
	"strange_journey": {"row": 24, "aug": "INQ"},
}
