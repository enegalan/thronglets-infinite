extends SceneTree

## Round-trip smoke for CinematicLabTune JSON + beats_for override.
## Run: godot --headless --path . -s res://tools/probes/probe_cinematic_lab.gd

const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")
const CinematicTalkSteps := preload("res://scripts/data/tune/cinematic_talk_steps.gd")

## Disposable draft so the probe never touches res://dev/cinematic_lab.json.
const PROBE_PATH := "user://probe_cinematic_lab.json"
## Scene only the saved file has, so a from_code() fallback cannot pass the round-trip.
const PROBE_SCENE := "_probe_round_trip"

var fails := 0


func _init() -> void:
	call_deferred("_run")


func _has_clip_step(steps: Array) -> bool:
	for step in steps:
		if typeof(step) == TYPE_DICTIONARY and str(step.get("type", "")) == "clip":
			return true
	return false


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS  %s" % label)
	else:
		fails += 1
		print("FAIL  %s" % label)


func _run() -> void:
	print("==== Cinematic lab tune ====")
	var cfg: Dictionary = CinematicLabTune.from_code()
	_check(cfg.has("sequences"), "from_code has sequences")
	_check(cfg.has("beats"), "from_code has story beats")
	_check(cfg.sequences.has("tutorial_ask"), "from_code has tutorial_ask")
	_check(cfg.sequences.has(CinematicLabTune.HELLO_ID), "from_code has story_hello")
	_check(cfg.sequences.has("monolith_appear"), "from_code has monolith_appear")
	_check(
		(
			CinematicLabTune.play_steps("monolith_appear").size()
			== CinematicTalkSteps.monolith_appear_steps().size()
		),
		"play reads monolith_appear from code"
	)
	var play_appear_rise := false
	for step in CinematicLabTune.play_steps("monolith_appear"):
		if typeof(step) == TYPE_DICTIONARY and str(step.get("type", "")) == "rise":
			play_appear_rise = true
			break
	_check(play_appear_rise, "play keeps the monolith appear rise step")
	var hello: Array = CinematicLabTune.beats_of(cfg, CinematicLabTune.HELLO_ID)
	var hello_n := CinematicTalkSteps.hello_steps().size()
	_check(hello.size() == hello_n, "story_hello has the authored step list")
	CinematicLabTune.lab_draft = false
	CinematicLabTune.reload_live()
	_check(
		CinematicLabTune.play_steps(CinematicLabTune.HELLO_ID).size() == hello_n,
		"play reads story_hello from code, not the lab JSON"
	)
	_check(
		is_equal_approx(
			float(CinematicLabTune.play_steps(CinematicLabTune.HELLO_ID)[0].get("dur", 0.0)),
			float(CinematicTalkSteps.hello_steps()[0].get("dur", 0.0))
		),
		"play hello duration comes from hello_steps()"
	)
	CinematicLabTune.lab_draft = true
	CinematicLabTune.reload_live()
	var draft_hello: Array = CinematicLabTune.beats_of(
		CinematicLabTune.load_saved(), CinematicLabTune.HELLO_ID
	)
	_check(CinematicLabTune.lab_draft, "reload_live keeps the lab draft flag")
	_check(
		(
			not draft_hello.is_empty()
			and is_equal_approx(
				float(CinematicLabTune.play_steps(CinematicLabTune.HELLO_ID)[0].get("dur", 0.0)),
				float(draft_hello[0].get("dur", 0.0))
			)
		),
		"lab preview reads story_hello from the JSON draft"
	)
	CinematicLabTune.lab_draft = false
	CinematicLabTune.reload_live()
	_check(str(hello[0].get("type", "")) == "glitch", "hello starts on a glitch")
	_check(str(hello[1].get("type", "")) == "frame", "hello grows the frame after the glitch")
	_check(CinematicLabTune.has_staging(CinematicLabTune.HELLO_ID), "hello has staging steps")
	_check(CinematicLabTune.has_staging("story_monolith"), "monolith talk has default cinematic")
	_check(CinematicLabTune.has_staging("what_is_care"), "care talk has default cinematic")
	_check(int(cfg.sequences["what_is_care"].get("cast", 0)) == 1, "care cast is 1")
	_check(int(cfg.sequences["story_monolith"].get("cast", 0)) == 5, "monolith cast is 5")
	_check(int(cfg.sequences["unlock_market"].get("cast", 0)) == 0, "market wood cast is 0")
	_check(int(cfg.sequences["story_mine_placed"].get("cast", 0)) == 0, "mine wood cast is 0")
	_check(
		not CinematicTalkSteps.talk_uses_panel_id("what_is_care"), "care talk uses the wood frame"
	)
	_check(
		not CinematicTalkSteps.talk_uses_panel_id("unlock_market"),
		"market talk uses the wood frame"
	)
	_check(CinematicTalkSteps.talk_uses_panel_id("learn_self"), "learn_self uses the picture panel")
	_check(
		not CinematicTalkSteps.talk_uses_panel_id("story_mine_placed"),
		"first mine talk uses the wood frame"
	)
	_check(
		CinematicTalkSteps.talk_boxes_building_id("story_mine_placed"),
		"first mine talk boxes the mine"
	)
	_check(
		CinematicTalkSteps.talk_uses_panel_id("unlock_mine"),
		"mine unlock talk uses the picture panel"
	)
	_check(
		CinematicTalkSteps.talk_uses_panel_id("unlock_pickaxe"),
		"pickaxe unlock talk uses the picture panel"
	)
	_check(
		CinematicTalkSteps.talk_uses_panel_id("unlock_grabber"),
		"grabber unlock talk uses the picture panel"
	)
	_check(
		not CinematicTalkSteps.talk_uses_panel_id("unlock_dwelling"),
		"dwelling buy opens no picture-panel talk"
	)
	_check(cfg.sequences.has("story_dwelling_placed"), "from_code has story_dwelling_placed")
	_check(cfg.sequences.has("unlock_pickaxe"), "from_code has unlock_pickaxe")
	_check(cfg.sequences.has("unlock_mine"), "from_code has unlock_mine")
	_check(cfg.sequences.has("unlock_factory"), "from_code has unlock_factory")
	_check(cfg.sequences.has("unlock_factory2"), "from_code has unlock_factory2")
	_check(cfg.sequences.has("unlock_swarm"), "from_code has unlock_swarm")
	_check(
		str(Constants.GAZE["unlock_swarm"].get("tree", "")) == "ITEM_SUPERBUGUN",
		"swarm unlock opens ITEM_SUPERBUGUN"
	)
	_check(CinematicLabTune.talk_events().has("unlock_pickaxe"), "talk_events has unlock_pickaxe")
	_check(CinematicLabTune.talk_events().has("neglect"), "talk_events has neglect")
	_check(CinematicLabTune.talk_events().has("monolith_appear"), "talk_events has monolith_appear")
	_check(
		not CinematicLabTune.talk_events().has("unlock_axe"),
		"talk_events skips treeless unlock cards"
	)
	_check(cfg.sequences.has("neglect"), "from_code has neglect")
	_check(CinematicLabTune.is_talk_scene("unlock_pickaxe"), "pickaxe buy is a talk scene")
	_check(
		CinematicLabTune.is_talk_scene("unlock_pickaxe", cfg),
		"lab draft treats the pickaxe buy as a talk scene"
	)
	_check(
		str(CinematicLabTune.beats_of(cfg, "unlock_pickaxe")[0].get("type", "")) == "panel",
		"pickaxe lab steps open on the picture panel"
	)
	_check(
		_has_clip_step(CinematicTalkSteps.steps_for("unlock_pickaxe")),
		"pickaxe steps include a clip"
	)
	_check(_has_clip_step(CinematicTalkSteps.steps_for("neglect")), "neglect steps include a clip")
	_check(
		_has_clip_step(CinematicTalkSteps.steps_for("work_life")), "work_life steps include a clip"
	)
	_check(
		not _has_clip_step(CinematicTalkSteps.steps_for("story_mine_placed")),
		"mine placed original console talk has no thronglet clip"
	)
	_check(
		str(CinematicTalkSteps.steps_for("story_mine_placed")[0].get("type", "")) == "frame",
		"first mine talk opens on the wood frame"
	)
	_check(
		CinematicTalkSteps.func_name("neglect") == "neglect_steps",
		"neglect can be written back from the lab"
	)
	_check(
		CinematicTalkSteps.steps_for("neglect") != CinematicTalkSteps.steps_for("work_life"),
		"neglect and work_life do not share a step list"
	)
	_check(int(cfg.sequences["unlock_pickaxe"].get("cast", 0)) == 1, "pickaxe unlock cast is 1")
	var pick_tree: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/dialogue/trees/CH02_SEE_105PICKAXE.json")
	)
	var pick_ok := false
	if typeof(pick_tree) == TYPE_DICTIONARY:
		var pick_nodes: Dictionary = pick_tree.get("nodes", {})
		var pick_node: Dictionary = pick_nodes.get("n0", {})
		var pick_lines: Array = pick_node.get("lines", [])
		if pick_lines.size() >= 3 and pick_lines[2] is Dictionary:
			var pick_panel: Dictionary = pick_lines[2].get("panel", {})
			pick_ok = (
				str(pick_panel.get("layout", "")) == "radius"
				and bool(pick_panel.get("one_by_one", false))
			)
	_check(pick_ok, "pickaxe radius line reveals the arrows one by one")
	_check(
		CinematicLabTune.has_staging("story_dwelling_placed"),
		"first dwelling talk has staging steps"
	)
	_check(
		CinematicTalkSteps.talk_uses_panel_id("story_dwelling_placed"),
		"first dwelling talk uses the picture panel"
	)
	_check(
		(
			CinematicTalkSteps.steps_for("story_dwelling_placed").size()
			== CinematicTalkSteps.dwelling_placed_steps().size()
		),
		"story_dwelling_placed has the authored step list"
	)
	_check(
		int(cfg.sequences["story_dwelling_placed"].get("cast", 0)) == 1, "first dwelling cast is 1"
	)
	_check(
		(
			CinematicTalkSteps.steps_for("story_factory_placed").size()
			== CinematicTalkSteps.story_factory_placed_steps().size()
		),
		"story_factory_placed has the authored step list"
	)
	_check(
		(
			CinematicTalkSteps.story_factory_placed_steps()
			!= CinematicTalkSteps.panel_talk_steps("story_factory_placed")
		),
		"story_factory_placed does not reuse the generated panel-talk list"
	)
	var factory_play: Array = CinematicLabTune.play_steps("story_factory_placed")
	var factory_cycle_cue := false
	var factory_console_off := false
	var factory_fresh := false
	for raw_step in factory_play:
		if typeof(raw_step) != TYPE_DICTIONARY:
			continue
		var factory_step: Dictionary = raw_step
		if (
			str(factory_step.get("type", "")) == "panel"
			and str(factory_step.get("scene", "")) == "factory_cycle"
		):
			factory_cycle_cue = true
		if (
			str(factory_step.get("type", "")) == "console"
			and factory_step.has("on")
			and not bool(factory_step.get("on", true))
		):
			factory_console_off = true
		if str(factory_step.get("type", "")) == "line" and bool(factory_step.get("fresh", false)):
			factory_fresh = true
	_check(factory_cycle_cue, "play keeps the factory_cycle panel cue")
	_check(factory_console_off, "play keeps the silent factory console step")
	_check(factory_fresh, "play keeps the last factory line on a fresh console page")
	_check(
		not CinematicTalkSteps.talk_uses_panel_id("unlock_mine2"),
		"mine II buy opens no picture-panel talk"
	)
	_check(
		CinematicTalkSteps.talk_uses_panel_id("unlock_factory2"),
		"factory II unlock talk uses the picture panel"
	)
	_check(
		not CinematicLabTune.talk_is_part_two("unlock_dwelling"),
		"dwelling buy stays off the part-two panel"
	)
	_check(
		not CinematicLabTune.talk_is_part_two("unlock_mine2"),
		"mine II buy stays off the part-two panel"
	)
	_check(
		CinematicLabTune.talk_is_part_two("unlock_factory2"),
		"factory II unlock talk stages as part two"
	)
	_check(CinematicLabTune.talk_is_part_two("unlock_market"), "market talk stages as part two")
	_check(
		CinematicLabTune.talk_is_part_two("story_mine_placed"),
		"mine placed talk stages as part two"
	)
	_check(
		not CinematicLabTune.talk_is_part_two("unlock_hammer"),
		"hammer unlock talk stays early colony"
	)
	_check(
		not CinematicTalkSteps.talk_uses_panel_id("story_hello"),
		"hello talk stays off the picture panel"
	)
	var talk_ids: Array = CinematicLabTune.talk_events()
	var unique_steps := true
	for i in talk_ids.size():
		var left: Array = CinematicTalkSteps.steps_for(str(talk_ids[i]))
		if left.is_empty():
			continue
		for j in range(i + 1, talk_ids.size()):
			var right: Array = CinematicTalkSteps.steps_for(str(talk_ids[j]))
			if right.is_empty():
				continue
			if left == right:
				unique_steps = false
	_check(unique_steps, "every authored story talk has its own step list")
	_check(
		(
			CinematicTalkSteps.steps_for("what_is_care")
			!= CinematicTalkSteps.steps_for("story_monolith")
		),
		"care and monolith do not share a step list"
	)
	var appear: Array = CinematicTalkSteps.steps_for("monolith_appear")
	var appear_has_line := false
	var appear_has_frame := false
	var appear_has_rise := false
	var appear_has_wait := false
	for step in appear:
		if typeof(step) != TYPE_DICTIONARY:
			continue
		var kind := str(step.get("type", ""))
		if kind == "line" or kind == "console":
			appear_has_line = true
		if kind == "frame":
			appear_has_frame = true
		if kind == "rise":
			appear_has_rise = true
		if kind == "wait":
			appear_has_wait = true
	_check(
		not appear.is_empty() and appear_has_frame, "monolith appear has its own wood-frame steps"
	)
	_check(not appear_has_line, "monolith appear has no console lines")
	_check(appear_has_rise, "monolith appear starts the stone on a rise step")
	_check(not appear_has_wait, "monolith appear does not hide the rise on a wait")
	_check(
		appear != CinematicTalkSteps.steps_for("story_monolith"),
		"monolith appear and the monolith talk do not share a step list"
	)
	_check(
		CinematicTalkSteps.steps_for("learn_self") != CinematicTalkSteps.steps_for("story_flower"),
		"panel talks do not share a step list"
	)
	_check(
		(
			CinematicLabTune.beats_of(cfg, "tutorial_ask").size()
			!= CinematicLabTune.beats_of(cfg, "story_hello").size()
		),
		"clip scenes and hello are not the same step list"
	)
	var clip_n := 0
	var has_lineup := false
	var dest_n := 0
	for step in hello:
		var kind := str(step.get("type", ""))
		if kind == "lineup":
			has_lineup = true
		if kind != "clip":
			continue
		clip_n += 1
		var tracks: Array = step.get("tracks", []) if step.get("tracks", []) is Array else []
		for track in tracks:
			if typeof(track) == TYPE_DICTIONARY and track.has("dest"):
				dest_n += 1
	_check(clip_n >= 1, "hello poses are clip steps")
	_check(not has_lineup, "hello has no lineup step")
	_check(dest_n >= 4, "hello joiners walk in on clip dests")
	_check(int(cfg.sequences[CinematicLabTune.HELLO_ID].get("cast", 0)) == 5, "hello cast is 5")
	var hello_clip: Dictionary = {}
	for step in hello:
		if str(step.get("type", "")) == "clip":
			hello_clip = step
			break
	_check(
		(
			hello_clip.get("tracks", []) is Array
			and (hello_clip.get("tracks", []) as Array).size() == 5
		),
		"hello clip step has one track per thronglet"
	)
	var first_tracks: Array = hello_clip.get("tracks", [])
	var subject_still := false
	if first_tracks.size() == 5:
		var subject_track: Dictionary = first_tracks[0]
		var joiner_dest := false
		for track in first_tracks:
			if typeof(track) == TYPE_DICTIONARY and int(track.get("who", -1)) >= 2:
				joiner_dest = joiner_dest or track.has("dest")
		subject_still = not subject_track.has("dest") and joiner_dest
	_check(subject_still, "hello opens with the subject still and joiners walking in")
	var pair_walk := false
	for step in hello:
		if str(step.get("type", "")) != "clip":
			continue
		var tracks: Array = step.get("tracks", []) if step.get("tracks", []) is Array else []
		if tracks.size() < 3:
			continue
		var left: Dictionary = tracks[1] if typeof(tracks[1]) == TYPE_DICTIONARY else {}
		var right: Dictionary = tracks[2] if typeof(tracks[2]) == TYPE_DICTIONARY else {}
		if left.has("dest") and right.has("dest"):
			pair_walk = true
			break
	_check(pair_walk, "one hello clip step dests two joiners together")
	_check(
		CinematicLabTune.story_of(cfg).size() == Constants.BEATS.size(),
		"story beat count matches code"
	)
	var beats: Array = CinematicLabTune.beats_of(cfg, "tutorial_ask")
	_check(beats.size() == 2, "tutorial_ask has 2 beats")
	_check(str(beats[1].get("clip", "")) == "ThrongA_PuppyDogEyes", "second beat is puppy eyes")
	cfg.sequences[PROBE_SCENE] = {
		"doc": "probe", "beats": [{"clip": "ThrongA_Happy", "dur": 1.25, "who": "speaker"}]
	}
	var hello_row: Dictionary = cfg.sequences[CinematicLabTune.HELLO_ID]
	var hello_beats: Array = hello_row.get("beats", [])
	hello_beats.append({"type": "wait", "dur": 1.25})
	hello_row["beats"] = hello_beats
	cfg.sequences[CinematicLabTune.HELLO_ID] = hello_row
	var story: Array = cfg.get("beats", [])
	if not story.is_empty():
		var first: Dictionary = story[0]
		first["wait"] = 12.5
		story[0] = first
		cfg["beats"] = story
	var path := CinematicLabTune.save_file(cfg, PROBE_PATH)
	_check(path != "", "save_file writes JSON")
	var loaded: Dictionary = CinematicLabTune.load_saved(PROBE_PATH)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROBE_PATH))
	var probe_beats: Array = CinematicLabTune.beats_of(loaded, PROBE_SCENE)
	_check(
		probe_beats.size() == 1 and is_equal_approx(float(probe_beats[0].get("dur", 0.0)), 1.25),
		"load_saved reads the saved file, not the code fallback"
	)
	_check(loaded.sequences.has("tutorial_ask"), "load_saved keeps tutorial_ask")
	_check(loaded.sequences.has(CinematicLabTune.HELLO_ID), "load_saved keeps story_hello")
	var loaded_hello: Array = CinematicLabTune.beats_of(loaded, CinematicLabTune.HELLO_ID)
	_check(
		(
			loaded_hello.size() == hello.size() + 1
			and str(loaded_hello[loaded_hello.size() - 1].get("type", "")) == "wait"
			and is_equal_approx(float(loaded_hello[loaded_hello.size() - 1].get("dur", 0.0)), 1.25)
		),
		"a new hello step survives JSON round-trip"
	)
	var loaded_story: Array = CinematicLabTune.story_of(loaded)
	_check(
		(
			not loaded_story.is_empty()
			and is_equal_approx(float(loaded_story[0].get("wait", 0.0)), 12.5)
		),
		"an edited story beat survives JSON round-trip"
	)
	_check(
		CinematicLabTune.beats_of(loaded, "_probe_move").size() == 2,
		"_probe_move survives JSON round-trip"
	)
	var move_beats: Array = CinematicLabTune.beats_of(loaded, "_probe_move")
	_check(move_beats[0].has("move"), "_probe_move beat keeps move")

	ThrongCinematics.lab_override[CinematicLabTune.PREVIEW_ID] = move_beats
	_check(
		ThrongCinematics.beats_for(CinematicLabTune.PREVIEW_ID).size() == 2,
		"lab_override serves preview beats"
	)
	ThrongCinematics.lab_override.erase(CinematicLabTune.PREVIEW_ID)
	_check(
		ThrongCinematics.beats_for(CinematicLabTune.PREVIEW_ID).is_empty(),
		"cleared override falls through"
	)

	print("==== SUMMARY fails=%d ====" % fails)
	quit(1 if fails > 0 else 0)
