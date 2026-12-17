extends SceneTree

## Headless check of the sculpture: the statue talk's answer picks the material and only
## that sculpture unlocks; a placed sculpture is a sign that thronglets build up with
## bones, stage by stage (a penned thronglet picks nothing up), until it stands finished and the colony learns from it; extra
## bones stay on the ground; a finished sculpture opens the "do you enjoy it" beat.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

const SEED := 5151
## Fixed sim step (s): 30 fps.
const DT := 1.0 / 30.0
## Sim seconds the thronglets get to finish the sculpture.
const BUILD_SECONDS := 180.0
## Maxed need value that keeps the seeded workers work-ready.
const NEED_FULL := 100.0
## Bones left around the site: more than one sculpture takes.
const BONES := SimSculpture.NEED + 3
## Workers moved next to the site.
const WORKERS := 6

var errors: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = SEED
	seed(SEED)
	root.add_child(sim)
	await process_frame
	await process_frame
	sim.testing = true
	sim.smoke_hold = true
	sim.frozen = false
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	_clear(sim)
	sim.player_name = "Ana"
	_check_choice(sim)
	if errors.is_empty():
		_check_build(sim)
	if errors.is_empty():
		print("PROBE OK sculpture")
		quit(0)
		return
	for e in errors:
		print("PROBE FAIL %s" % e)
	quit(1)


## Answering "bones" in the statue talk unlocks the bone sculpture and not the wood one.
func _check_choice(sim) -> void:
	sim.sculpture_material = ""
	sim.dialogue._open_talk_modal("story_statue", {})
	# "I love sculptures!" -> "Here I am!" -> "Bones, bones, bones!" -> first answers on.
	for index in [0, 1, 1]:
		sim.dialogue.choose(index)
	var n := 0
	while not sim.modal.is_empty() and n < 20:
		sim.dialogue.choose(0)
		n += 1
	if not sim.modal.is_empty():
		errors.append("statue talk never closed")
	_clear(sim)
	if sim.sculpture_material != "bone":
		errors.append("bones answer left material '%s'" % sim.sculpture_material)
	sim.story._act("grant_sculpture")
	_clear(sim)
	if not bool(sim.unlocks.get("sculpture_bone", false)):
		errors.append("bone sculpture not unlocked")
	if bool(sim.unlocks.get("sculpture_wood", false)):
		errors.append("wood sculpture unlocked by the bones answer")


## A placed bone sculpture is built by thronglets carrying bones to it.
func _check_build(sim) -> void:
	sim.gems = 500
	var workers: Array[int] = []
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			workers.append(i)
	if workers.is_empty():
		sim.dev.harness.debug_spawn(WORKERS, Vector2.ZERO)
		for i in sim.slot_count:
			if sim.state[i] == Catalog.ST_LIVING:
				workers.append(i)
	if workers.is_empty():
		errors.append("no thronglets to build with")
		return
	var near := Vector2(sim.pos_x[workers[0]], sim.pos_y[workers[0]])
	var site := _place(sim, Catalog.BLD_STATUE, near)
	if site.is_empty():
		errors.append("bone sculpture could not be placed near %s" % str(near))
		return
	if sim.sculpture.is_open_site(site) == false or SimSculpture.stage(site) != 0:
		errors.append("a placed sculpture is not a sign waiting for bones")
	if not _place(sim, Catalog.BLD_WOOD, near).is_empty():
		errors.append("wood sculpture placed without its unlock")
	var at := Vector2(float(site.x), float(site.y))
	for k in BONES:
		var ang := TAU * float(k) / float(BONES)
		sim.world_entities._add_item(
			Catalog.ITEM_BONE, at.x + cos(ang) * 90.0, at.y + sin(ang) * 90.0, 1
		)
	var bones0: int = sim.world_entities.count_item(Catalog.ITEM_BONE)
	_check_penned(sim, workers[0], at)
	for k in mini(WORKERS, workers.size()):
		var i := workers[k]
		sim.pos_x[i] = at.x + 40.0 + float(k % 3) * 12.0
		sim.pos_y[i] = at.y + 40.0 + float(int(k / 3)) * 12.0
		sim.spatial._hash_relocate(i)
	var stages := {}
	var t := 0.0
	var done_t := -1.0
	while t < BUILD_SECONDS:
		_clear(sim)
		for i in sim.slot_count:
			if sim.state[i] == Catalog.ST_LIVING:
				sim.fed[i] = NEED_FULL
				sim.clean[i] = NEED_FULL
				sim.amused[i] = NEED_FULL
				# No mitosis: a splitting thronglet drops its load first.
				sim.cool[i] = 5.0
		sim._step(DT)
		t += DT
		stages[SimSculpture.stage(site)] = true
		if SimSculpture.built(site) > SimSculpture.NEED:
			errors.append("site took more than it needs")
			return
		if SimSculpture.is_done(site):
			done_t = t
			break
	print("  built %d/%d at t=%.1fs" % [SimSculpture.built(site), SimSculpture.NEED, t])
	if done_t < 0.0:
		errors.append(
			(
				"sculpture not finished in %.0fs (%d/%d)"
				% [BUILD_SECONDS, SimSculpture.built(site), SimSculpture.NEED]
			)
		)
		return
	for s in [1, 2, SimSculpture.STAGE_DONE]:
		if not stages.has(s):
			errors.append("stage %d never shown" % s)
	if not bool(sim.learned.get("sculpt_ivory", false)):
		errors.append("finished bone sculpture taught nothing")
	if sim.sculpture.any_done() == false:
		errors.append("any_done false after finishing")
	# Settle the last carried loads, then count what is left on the ground.
	for _k in int(10.0 / DT):
		_clear(sim)
		sim._step(DT)
	var held := 0
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING and sim.carry[i] == Catalog.CARRY_BONE:
			held += 1
	var left: int = sim.world_entities.count_item(Catalog.ITEM_BONE) + held
	if left < bones0 - SimSculpture.NEED:
		errors.append(
			"bones lost: %d left of %d after using %d" % [left, bones0, SimSculpture.NEED]
		)
	var b: Dictionary = StoryBeats.BEATS[StoryBeats.index_of("statue_done")]
	if not sim.story._met(b):
		errors.append("statue_done beat does not see the finished sculpture")


## A penned thronglet (PanicRun) next to bones and an open site picks nothing up.
func _check_penned(sim, i: int, at: Vector2) -> void:
	sim.pos_x[i] = at.x + 90.0
	sim.pos_y[i] = at.y + 4.0
	sim.spatial._hash_relocate(i)
	# Real enclosure: haul re-validates a positive penned_flag against pathing.
	# Pen helpers skip spawn-clear / scatter spacing that block campaign trees.
	var cell: Vector2i = sim.spatial._cell_vec(sim.pos_x[i], sim.pos_y[i])
	var trees: Array = []
	for ox in range(-1, 2):
		for oy in range(-1, 2):
			if ox == 0 and oy == 0:
				continue
			var spot: Vector2 = Catalog.cell_world(cell + Vector2i(ox, oy))
			var feat: Dictionary = sim.world_entities._add_pen_feature(
				Catalog.FEAT_TREE, spot.x, spot.y
			)
			if not feat.is_empty():
				trees.append(feat)
	sim.penned_flag[i] = 1
	if not sim.dialogue._is_penned(i):
		errors.append("penned setup failed to enclose thronglet")
	var hauled: bool = sim.agent_tick._try_haul(i, sim.MOVE_SPEED, DT)
	if hauled or sim.carry[i] != Catalog.CARRY_NONE or sim.link_claim[i] >= 0:
		errors.append("a penned thronglet went for material")
	if sim.sculpture_haul.has(i):
		errors.append("a penned thronglet holds a sculpture haul")
	for feat in trees:
		sim.world_entities._kill_feature(feat)
	sim.penned_flag[i] = 0


## Places a sculpture of [param kind] on the first free spot around [param near].
func _place(sim, kind: int, near: Vector2) -> Dictionary:
	for r in range(2, 10):
		for dx in range(-r, r + 1):
			for dy in [-r, r]:
				var at: Vector2 = Catalog.snap_world(
					near.x + float(dx) * float(Catalog.TILE),
					near.y + float(dy) * float(Catalog.TILE)
				)
				if not sim.player_tools.can_place_building(kind, at.x, at.y):
					continue
				_clear(sim)
				if not sim.player_tools.place_building(kind, at.x, at.y):
					continue
				for b in sim.buildings:
					if not b.dead and int(b.kind) == kind:
						return b
	return {}


func _clear(sim) -> void:
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.unlock_cards.clear()
	sim.frozen = false
