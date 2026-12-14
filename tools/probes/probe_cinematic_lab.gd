extends SceneTree

## Round-trip smoke for CinematicLabTune JSON + beats_for override.
## Run: godot --headless --path . -s res://tools/probes/probe_cinematic_lab.gd

const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")

## Disposable draft so the probe never touches res://dev/cinematic_lab.json.
const PROBE_PATH := "user://probe_cinematic_lab.json"
## Scene only the saved file has, so a from_code() fallback cannot pass the round-trip.
const PROBE_SCENE := "_probe_round_trip"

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
	cfg.sequences[PROBE_SCENE] = {
		"doc": "probe", "beats": [{"clip": "ThrongA_Happy", "dur": 1.25, "who": "speaker"}]
	}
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
