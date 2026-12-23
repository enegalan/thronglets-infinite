extends SceneTree

## Headless check of discoveries: catalog rows, tree learn keys, learning once, the
## death, milestone and counted-act hooks, dialogue choices, and save round trip.

## Preloaded ThrongletSimServer script used for headless simulation steps.
const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

## Fixed world / RNG seed so the probe is reproducible.
const SEED := 4242
## Save file used by the round trip, removed afterwards.
const SAVE_PATH := "user://probe_discoveries.sav"

## Failure messages collected over the run.
var errors: Array = []


## Defers probe execution until the SceneTree root is ready.
func _init() -> void:
	call_deferred("_run")


## Boots the sim, runs every check, and quits with pass/fail status.
func _run() -> void:
	_check_rows()
	_check_tree_keys()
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
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	_check_learn_once(sim)
	_check_starve(sim)
	_check_milestones(sim)
	_check_counted(sim)
	_check_pollution_death(sim)
	_check_all_deaths(sim)
	_check_answers(sim)
	_check_resources(sim)
	_check_choice(sim)
	_check_hello_help(sim)
	_check_save(sim)
	if errors.is_empty():
		print("PROBE OK discoveries")
		quit(0)
		return
	for e in errors:
		print("PROBE FAIL %s" % e)
	quit(1)


## Every entry has a cleaned line whose tokens are a glyph or {name}.
func _check_rows() -> void:
	for id in DiscoveryCatalog.ENTRIES:
		if not DiscoveryCatalog.AUG_CODES.has(DiscoveryCatalog.aug(str(id))):
			errors.append("%s has no aug code" % id)
		var text := DiscoveryCatalog.line(str(id))
		if text == "" or text.begins_with("'"):
			errors.append("%s has no cleaned line: %s" % [id, text])
			continue
		var at := text.find("{")
		while at >= 0:
			var close := text.find("}", at)
			var token := text.substr(at + 1, close - at - 1) if close > at else ""
			if token != "name" and not Catalog.BARK_GLYPH.has(token):
				errors.append("%s unknown token {%s}" % [id, token])
			at = text.find("{", maxi(close, at + 1))


## Every "learn" key in a dialogue tree names a catalog entry.
func _check_tree_keys() -> void:
	var dir := DirAccess.open("res://data/dialogue/trees")
	var used := 0
	for file in dir.get_files():
		if not file.ends_with(".json"):
			continue
		var tree = JSON.parse_string(
			FileAccess.get_file_as_string("res://data/dialogue/trees/" + file)
		)
		if typeof(tree) != TYPE_DICTIONARY:
			continue
		for node in tree.get("nodes", {}).values():
			for choice in node.get("choices", []):
				if not choice.has("learn"):
					continue
				used += 1
				if not DiscoveryCatalog.ENTRIES.has(str(choice.learn)):
					errors.append("%s learn key %s not in catalog" % [file, choice.learn])
	if used == 0:
		errors.append("no tree choice teaches a discovery")


## A discovery is learned once, queued once, and names the player.
func _check_learn_once(sim) -> void:
	sim.discoveries.reset()
	sim.player_name = "Ana"
	if not sim.discoveries.learn("player_curious"):
		errors.append("first learn refused")
	if sim.discoveries.learn("player_curious"):
		errors.append("second learn accepted")
	if sim.discoveries.learn("no_such_discovery"):
		errors.append("unknown id learned")
	var shown: Array = sim.discoveries.take()
	if shown.size() != 1:
		errors.append("queue holds %d entries, wanted 1" % shown.size())
	elif str(shown[0].text).find("Ana") < 0:
		errors.append("name not filled in: %s" % shown[0].text)
	elif str(shown[0].get("aug", "")) != DiscoveryCatalog.aug("player_curious"):
		errors.append("queued discovery missing its aug code")
	if not sim.discoveries.take().is_empty():
		errors.append("take did not empty the queue")
	sim.sandbox_mode = true
	if sim.discoveries.learn("life_precious"):
		errors.append("learned in sandbox")
	sim.sandbox_mode = false


## A thronglet starving teaches "starve".
func _check_starve(sim) -> void:
	sim.discoveries.reset()
	sim.world_entities._push_slot(250.0, 250.0, 50.0, 50.0, 50.0, 0.0, 0)
	var id: int = sim.world_entities._push_slot(256.0, 256.0, 0.0, 50.0, 50.0, 0.0, 0)
	if id < 0:
		errors.append("could not add a thronglet to starve")
		return
	sim.world_entities._die_neglect(id)
	if not bool(sim.learned.get("starve", false)):
		errors.append("starving did not teach starve")
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false


## Milestones teach once their thresholds are reached.
func _check_milestones(sim) -> void:
	sim.discoveries.reset()
	sim.deaths_total = DiscoveryCatalog.DEATHS_MANY
	sim.trees_chopped = DiscoveryCatalog.TREES_CHOPPED_MANY - 1
	sim.dialogue._check_milestones(false)
	if not bool(sim.learned.get("deaths_many", false)):
		errors.append("deaths milestone not learned")
	if bool(sim.learned.get("trees_chopped_many", false)):
		errors.append("trees milestone learned below threshold")
	# The slower scans run every few checks; an almost empty island teaches neither.
	for n in SimDiscoveries.SLOW_CHECK_EVERY:
		sim.dialogue._check_milestones(false)
	if bool(sim.learned.get("expansion", false)):
		errors.append("expansion learned on an almost empty island")
	if bool(sim.learned.get("polluted_many", false)):
		errors.append("polluted_many learned without polluted buildings")


## Each counted act teaches at its threshold, not one before.
func _check_counted(sim) -> void:
	sim.discoveries.reset()
	for key in DiscoveryCatalog.COUNTED:
		var spec: Dictionary = DiscoveryCatalog.COUNTED[key]
		for n in int(spec.at) - 1:
			sim.discoveries.count(str(key))
		if bool(sim.learned.get(str(spec.id), false)):
			errors.append("%s learned below its count" % spec.id)
		sim.discoveries.count(str(key))
		if not bool(sim.learned.get(str(spec.id), false)):
			errors.append("%s not learned at its count" % spec.id)


## A neglect death next to goo also teaches the pollution line; one away from goo
## does not.
func _check_pollution_death(sim) -> void:
	sim.discoveries.reset()
	sim.discoveries.neglect_death(256.0, 256.0)
	if bool(sim.learned.get("pollution_death", false)):
		errors.append("pollution death learned without goo")
	var cell: Vector2i = sim.spatial._cell_vec(256.0, 256.0)
	sim.collision._set_world_cell(cell.x, cell.y, Catalog.TILE_GOO, false)
	sim.discoveries.neglect_death(256.0, 256.0)
	if not bool(sim.learned.get("pollution_death", false)):
		errors.append("neglect death on goo did not teach pollution_death")
	sim.collision._set_world_cell(cell.x, cell.y, Catalog.TILE_GRASS, false)


## Learning every death discovery teaches all_deaths, and only then.
func _check_all_deaths(sim) -> void:
	sim.discoveries.reset()
	var ids := DiscoveryCatalog.DEATH_IDS
	for n in ids.size() - 1:
		sim.discoveries.learn(ids[n])
	if bool(sim.learned.get("all_deaths", false)):
		errors.append("all_deaths learned before every death")
	sim.discoveries.learn(ids[ids.size() - 1])
	if not bool(sim.learned.get("all_deaths", false)):
		errors.append("all_deaths not learned after every death")


## The first tool kill teaches tools_deadly; answers against the last weighted one
## teach changes_course; a long wait teaches unsure.
func _check_answers(sim) -> void:
	sim.discoveries.reset()
	sim.discoveries.learn("axe_kill")
	if not bool(sim.learned.get("tools_deadly", false)):
		errors.append("a tool kill did not teach tools_deadly")
	sim.discoveries.answered(1, 1.0)
	sim.discoveries.answered(0, 1.0)
	sim.discoveries.answered(1, 1.0)
	if bool(sim.learned.get("changes_course", false)):
		errors.append("changes_course learned without a contrary answer")
	if bool(sim.learned.get("unsure", false)):
		errors.append("unsure learned on quick answers")
	sim.discoveries.answered(-1, DiscoveryCatalog.HESITATE_T)
	if not bool(sim.learned.get("changes_course", false)):
		errors.append("a contrary answer did not teach changes_course")
	if not bool(sim.learned.get("unsure", false)):
		errors.append("a long wait did not teach unsure")


## Breaking every ore rock teaches rocks_yield; taking most trees and rocks teaches
## land_exploited.
func _check_resources(sim) -> void:
	sim.discoveries.reset()
	var ore_rocks: Array = []
	var trees := 0
	for feat in sim.features:
		if feat.dead:
			continue
		if int(feat.kind) == Catalog.FEAT_TREE:
			trees += 1
		elif sim.building_sim._is_rock(int(feat.kind)) and int(feat.get("ore", 0)) > 0:
			ore_rocks.append(feat)
	sim.discoveries._check_resources()
	if bool(sim.learned.get("rocks_yield", false)):
		errors.append("rocks_yield learned with nothing broken")
	for feat in ore_rocks:
		feat.dead = true
		sim.discoveries.count("ore_rocks")
	sim.trees_chopped = maxi(DiscoveryCatalog.LAND_TAKEN_MIN, trees * 5)
	sim.discoveries._check_resources()
	if not bool(sim.learned.get("rocks_yield", false)):
		errors.append("breaking every ore rock did not teach rocks_yield")
	if not bool(sim.learned.get("land_exploited", false)):
		errors.append("taking most resources did not teach land_exploited")
	for feat in ore_rocks:
		feat.dead = false
	sim.trees_chopped = 0


## Agreeing to help in the hello talk teaches "wants_help"; refusing first does not.
func _check_hello_help(sim) -> void:
	sim.discoveries.reset()
	sim.dialogue._open_talk_modal("story_hello", {})
	sim.dialogue.choose(0)
	sim.dialogue.choose(0)
	if not bool(sim.learned.get("wants_help", false)):
		errors.append("hello of-course did not teach wants_help")
	sim.modal = {}
	sim.frozen = false
	sim.discoveries.reset()
	sim.dialogue._open_talk_modal("story_hello", {})
	sim.dialogue.choose(0)
	sim.dialogue.choose(1)
	sim.dialogue.choose(0)
	if not bool(sim.learned.get("wants_help", false)):
		errors.append("hello alright after tell-me-more did not teach wants_help")
	sim.modal = {}
	sim.frozen = false
	sim.discoveries.reset()
	sim.dialogue._open_talk_modal("story_hello", {})
	sim.dialogue.choose(0)
	sim.dialogue.choose(1)
	sim.dialogue.choose(1)
	sim.dialogue.choose(1)
	sim.dialogue.choose(0)
	if bool(sim.learned.get("wants_help", false)):
		errors.append("hello re-ask after a refusal taught wants_help")
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false


## Answering the care talk teaches the line its choice names.
func _check_choice(sim) -> void:
	sim.discoveries.reset()
	sim.modal = {"event": "what_is_care", "action": {}}
	sim.dialogue.choose(0)
	sim.dialogue.choose(2)
	if not bool(sim.learned.get("love_makes_love", false)):
		errors.append("care talk choice did not teach love_makes_love")
	sim.modal = {}
	sim.frozen = false


## Learned discoveries survive a save and load.
func _check_save(sim) -> void:
	sim.discoveries.reset()
	sim.discoveries.learn("void")
	sim.discoveries.count("apples")
	sim.save_path = SAVE_PATH
	if not sim.save_system.save_game():
		errors.append("save failed")
		return
	sim.learned = {}
	sim.discovery_counts = {}
	sim.discoveries.queue.clear()
	if not sim.save_system.load_game():
		errors.append("load failed")
	elif not bool(sim.learned.get("void", false)):
		errors.append("learned discoveries lost on load")
	elif int(sim.discovery_counts.get("apples", 0)) != 1:
		errors.append("discovery counts lost on load")
	elif not sim.discoveries.queued_ids().has("void"):
		errors.append("a discovery not shown yet was lost on load")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
