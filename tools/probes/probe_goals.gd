extends SceneTree

## Headless check of HUD campaign goals: JSON files, LineBook rows, and banner text.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")
const GoalBook = preload("res://scripts/data/dialogue/goal_book.gd")

var errors: Array = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_files()
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_GOALS_SEED
	seed(Constants.PROBE_GOALS_SEED)
	root.add_child(sim)
	await process_frame
	await process_frame
	sim.testing = true
	sim.smoke_hold = true
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	sim.story.asked = true
	_check_ladder(sim)
	if errors.is_empty():
		print("PROBE OK goals")
		quit(0)
		return
	for e in errors:
		print("PROBE FAIL %s" % e)
	quit(1)


## Every goal file has a unique order, GoalBook walks that order, and each line row is in lines.json.
func _check_files() -> void:
	GoalBook.reload_goals()
	if GoalBook.order.is_empty():
		errors.append("goal order is empty")
		return
	var seen := {}
	var prev := -1
	for id in GoalBook.order:
		if not GoalBook.goals.has(id):
			errors.append("goal %s missing" % id)
			continue
		var goal: Dictionary = GoalBook.goals[id]
		if not goal.has("order"):
			errors.append("goal %s has no order" % id)
			continue
		var rank := int(goal.order)
		if seen.has(rank):
			errors.append("goal %s order %s already used by %s" % [id, rank, seen[rank]])
		seen[rank] = id
		if rank < prev:
			errors.append("goal %s order %s is out of sequence" % [id, rank])
		prev = rank
		var line_ref = goal.get("line", [])
		if typeof(line_ref) != TYPE_ARRAY or line_ref.size() < 2:
			errors.append("goal %s has no line" % id)
			continue
		if LineBook.row(str(line_ref[0]), int(line_ref[1])) == "":
			errors.append("goal %s line %s[%s] empty" % [id, line_ref[0], line_ref[1]])
	for id in GoalBook.goals:
		if not GoalBook.order.has(str(id)):
			errors.append("goal %s missing from sorted order" % id)
	if str(GoalBook.order.back()) != "free":
		errors.append("last goal is '%s'" % GoalBook.order.back())


## Campaign banners follow the unlock and building ladder.
func _check_ladder(sim) -> void:
	sim.unlocks["bathtub"] = false
	sim.peak = maxi(sim.peak, 2)
	sim.living = maxi(sim.living, 2)
	var grow: String = sim.dialogue.goal_line()
	if grow != "MULTIPLICA A LOS TROPELES":
		errors.append("grow bathtub is '%s'" % grow)
	sim.unlocks["bathtub"] = true
	if sim.building_sim.has_building(Catalog.BLD_TUB):
		errors.append("starter world already has a bathtub")
	var tub: String = sim.dialogue.goal_line()
	if tub != "CONSTRUYE UNA BAÑERA":
		errors.append("build tub is '%s'" % tub)
	sim.world_entities._add_building(Catalog.BLD_TUB, 256.0, 256.0)
	sim.unlocks["apple_tree"] = true
	sim.world_entities._add_building(Catalog.BLD_APPLE, 280.0, 256.0)
	sim.unlocks["roundabout"] = true
	sim.world_entities._add_building(Catalog.BLD_ROUND, 304.0, 256.0)
	sim.unlocks["hammer"] = true
	sim.unlocks["axe"] = true
	sim.trees_chopped = 0
	var chop: String = sim.dialogue.goal_line()
	if chop != "TALA UN ÁRBOL CON EL HACHA":
		errors.append("chop tree is '%s'" % chop)
	sim.trees_chopped = 1
	sim.stumps_cleared = 0
	var stump: String = sim.dialogue.goal_line()
	if stump != "QUITA EL TOCÓN CON EL MARTILLO":
		errors.append("clear stump is '%s'" % stump)
	sim.stumps_cleared = 1
	sim.sandbox_mode = true
	var sand: String = sim.dialogue.goal_line()
	if sand != "SANDBOX  ISLA %d" % sim.land_tier:
		errors.append("sandbox is '%s'" % sand)
	sim.sandbox_mode = false
	sim.part_two = true
	sim.unlocks["market"] = true
	var market: String = GoalBook.line(sim)
	if market != "COLOCA EL MERCADO":
		errors.append("place market is '%s'" % market)
	sim.buildings.append(
		{"id": 900012, "kind": Catalog.BLD_MARKET, "dead": false, "x": 0.0, "y": 0.0}
	)
	var after_market: String = GoalBook.line(sim)
	if after_market == "COLOCA EL MERCADO":
		errors.append("place market stayed after the stall was built")
