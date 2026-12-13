extends SceneTree

## Round-trip smoke for CinematicLabTune JSON + beats_for override.
## Run: godot --headless --path . -s res://tools/probes/probe_cinematic_lab.gd

const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")

var fails := 0


func _init() -> void:
	call_deferred("_run")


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
	_check(cfg.sequences.has("tutorial_ask"), "from_code has tutorial_ask")
	var beats: Array = CinematicLabTune.beats_of(cfg, "tutorial_ask")
	_check(beats.size() == 2, "tutorial_ask has 2 beats")
	_check(str(beats[1].get("clip", "")) == "ThrongA_PuppyDogEyes", "second beat is puppy eyes")
	var path := CinematicLabTune.save_file(cfg)
	_check(path != "", "save_file writes JSON")
	var loaded: Dictionary = CinematicLabTune.load_saved()
	_check(loaded.sequences.has("tutorial_ask"), "load_saved keeps tutorial_ask")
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
