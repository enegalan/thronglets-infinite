class_name DevMode
extends RefCounted

## Sim-side development seam: CLI test-mode flags, screenshot staging state, and the harness.
## Only built in debug builds; core reads the neutral knobs it sets (testing, smoke_hold,
## save_perf_mode, save_path, world_seed) and never the flags below.

const SimHarnessScript := preload("res://scripts/dev/sim_harness.gd")
const HiddenShotDrawScript := preload("res://scripts/dev/hidden_shot_draw.gd")

## Fixed RNG seed for smoke, shot, and save-perf runs so captures are reproducible.
const TEST_WORLD_SEED := 12345
## Smoke/shot/perf save file kept inside the project so headless CI sandboxes can write.
const SMOKE_SAVE := "res://shots/thronglets_smoke.save"

## Run the automated smoke assertion suite.
var smoke := false
## FPS bench mode: sim keeps stepping without smoke hold.
var perf_mode := false
## Zoom/pick stress repro mode.
var pick_zoom_repro := false
## Save-slot step timing mode against the player's real save.
var save_perf_mode := false

## CLI flag to render marketing stills instead of playing.
var shot_mode := false
## Capture pass includes particle and pop effects.
var shot_fx := false
## Capture pass stages thronglets carrying haulables.
var shot_carry := false
## Capture pass stages the carousel scene.
var shot_round := false
## Capture pass stages apple-tree food loop.
var shot_apple := false
## Capture pass exaggerates need meters for readability.
var shot_needs := false
## Capture pass cycles showcase animation states.
var shot_anims := false
## Capture pass highlights dirt and cleaning.
var shot_dirt := false
## Capture pass highlights ball play.
var shot_ball := false
## Capture pass highlights sponge scrubbing.
var shot_wash := false
## Capture pass highlights goo on buildings.
var shot_bld_goo := false
## Capture pass highlights selected-building i-tooltip and HUD zoom scale.
var shot_bld_info := false
## Capture pass shows the discovery window: a harm line, then a line with a glyph.
var shot_discovery := false
## Capture pass opens every node of every story talk in the console.
var shot_story := false
## Capture pass builds picture-panel strips for part-two parity checks.
var shot_story_panel := false
## Capture pass highlights the market card, orange select, and afford badges.
var shot_market := false
## Capture pass opens the "New item!" card: a plain one, the corrupted one, a market buy.
var shot_unlock_card := false
## Capture pass highlights VeniceSprites green tool outlines and orange building select.
var shot_outline := false
## Capture pass highlights violent death residue.
var shot_blood := false
## Capture pass highlights starve/crush `ThrongA_Default_Ghost` pops.
var shot_ghost := false
## Capture pass lines up both sculptures at each building stage, with their bars.
var shot_sculpture := false
## Capture pass highlights building CapacityMeter bars (partial/full/LLENO).
var shot_capacity := false
## Capture pass exercises cinematic sequence director (unlock + hold + who).
var shot_cinematic := false
## --shot-tutorial: plays the intro tutorial with the live HUD (TutorialShots).
var shot_tutorial := false
## --shot-window: shot runs show their window; by default it stays hidden.
var shot_window := false

## World point the marketing camera orbits.
var shot_focus := Vector2(256, 256)
## Radius around the focus point included in still framing.
var shot_span := 210.0
## Agent slot staged as hero for stills, or -1 for auto.
var shot_throng := -1
## Extra agent slots staged to speak passive lines in bubble stills.
var shot_talkers: Array = []
## Building id staged for factory stills, or -1.
var shot_factory := -1
## Waypoint used to pose walkers in still shots.
var shot_path := Vector2(256, 256)

## Smoke shots, factory checks, assertion suite, and debug spawns.
var harness: SimHarness


## Builds the harness against the simulation server.
func _init(sim) -> void:
	harness = SimHarnessScript.new(sim)


## Parses user CLI args into dev flags. Never called in release builds.
static func from_cmdline(sim) -> DevMode:
	var dev := DevMode.new(sim)
	var args := OS.get_cmdline_user_args()
	dev.smoke = args.has("--smoke")
	dev.perf_mode = args.has("--perf")
	dev.save_perf_mode = args.has("--save-perf")
	dev.pick_zoom_repro = args.has("--pick-zoom-repro")
	dev.shot_fx = args.has("--shot-fx")
	dev.shot_carry = args.has("--shot-carry")
	dev.shot_round = args.has("--shot-round")
	dev.shot_apple = args.has("--shot-apple")
	dev.shot_needs = args.has("--shot-needs")
	dev.shot_anims = args.has("--shot-anims")
	dev.shot_dirt = args.has("--shot-dirt")
	dev.shot_ball = args.has("--shot-ball")
	dev.shot_wash = args.has("--shot-wash")
	dev.shot_bld_goo = args.has("--shot-bld-goo")
	dev.shot_bld_info = args.has("--shot-bld-info")
	dev.shot_discovery = args.has("--shot-discovery")
	dev.shot_story = args.has("--shot-story")
	dev.shot_story_panel = args.has("--shot-story-panel")
	dev.shot_market = args.has("--shot-market")
	dev.shot_unlock_card = args.has("--shot-unlock-card")
	dev.shot_outline = args.has("--shot-outline")
	dev.shot_blood = args.has("--shot-blood")
	dev.shot_ghost = args.has("--shot-ghost")
	dev.shot_sculpture = args.has("--shot-sculpture")
	dev.shot_capacity = args.has("--shot-capacity")
	dev.shot_cinematic = args.has("--shot-cinematic")
	dev.shot_tutorial = args.has("--shot-tutorial")
	dev.shot_window = args.has("--shot-window")
	dev.shot_mode = (
		args.has("--shot")
		or dev.shot_fx
		or dev.shot_carry
		or dev.shot_round
		or dev.shot_apple
		or dev.shot_needs
		or dev.shot_anims
		or dev.shot_dirt
		or dev.shot_ball
		or dev.shot_wash
		or dev.shot_bld_goo
		or dev.shot_bld_info
		or dev.shot_discovery
		or dev.shot_story
		or dev.shot_story_panel
		or dev.shot_market
		or dev.shot_unlock_card
		or dev.shot_outline
		or dev.shot_blood
		or dev.shot_ghost
		or dev.shot_sculpture
		or dev.shot_capacity
		or dev.shot_cinematic
		or dev.shot_tutorial
	)
	return dev


## Any automated run (smoke, shot, perf, repro, save-perf) instead of a player session.
func is_automated() -> bool:
	return smoke or shot_mode or perf_mode or pick_zoom_repro or save_perf_mode


## Applies the core knobs for the active mode before the world loads.
func configure(sim) -> void:
	sim.testing = is_automated()
	sim.save_perf_mode = save_perf_mode
	if not sim.testing:
		return
	if shot_mode and not shot_window:
		sim.add_child(HiddenShotDrawScript.new())
	sim.world_seed = TEST_WORLD_SEED
	seed(sim.world_seed)
	if save_perf_mode:
		# Keep the real user:// slot path; save-perf loads the player's save.
		sim.smoke_hold = false
		return
	sim.save_path = ProjectSettings.globalize_path(SMOKE_SAVE)
	# Perf / pick-zoom repro must keep the sim stepping; smoke/shot freeze until harness moves.
	sim.smoke_hold = not perf_mode and not pick_zoom_repro


## Whether the sim should bootstrap a fresh test world instead of waiting for the title.
func bootstraps_world() -> bool:
	return is_automated() and not save_perf_mode


## Starts smoke checks or shot staging; perf, repro, and save-perf are driven by the client.
func start(sim) -> void:
	if not (smoke or shot_mode):
		return
	await sim.get_tree().process_frame
	if not shot_mode:
		harness._run_checks()
	elif shot_carry:
		harness._prep_shot_carry()
	elif shot_round:
		harness._prep_shot_round()
	elif shot_apple:
		harness._prep_shot_apple()
	elif shot_needs:
		harness._prep_shot_needs()
	elif shot_dirt:
		harness._prep_shot_dirt()
	elif shot_ball:
		harness._prep_shot_ball()
	elif shot_wash:
		harness._prep_shot_wash()
	elif shot_bld_goo:
		harness._prep_shot_bld_goo()
	elif shot_bld_info or shot_discovery:
		harness._prep_shot_bld_info()
	elif shot_market or shot_unlock_card:
		harness._prep_shot_market()
	elif shot_outline:
		harness._prep_shot_outline()
	elif shot_blood:
		harness._prep_shot_blood()
	elif shot_ghost:
		harness._prep_shot_ghost()
	elif shot_sculpture:
		harness._prep_shot_sculpture()
	elif shot_capacity:
		harness._prep_shot_capacity()
	elif shot_cinematic:
		harness._prep_shot_cinematic()
	elif shot_tutorial:
		harness._prep_shot_tutorial()
	else:
		harness._prep_shot_world()
