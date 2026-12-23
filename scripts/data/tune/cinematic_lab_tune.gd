class_name CinematicLabTune

## Cinematic and story steps. Play reads code; res://dev/cinematic_lab.json is the lab draft.

const PATH := "res://dev/cinematic_lab.json"
## Preview id injected into ThrongCinematics.lab_override while the lab plays.
const PREVIEW_ID := "_lab_preview"
## Lab scene id for the hello wood-frame / console cinematic.
const HELLO_ID := "story_hello"
const VERSION := 1
## Default talk cast: hello matches the five thronglets of the reference.
const HELLO_CAST := 5
const TALK_CAST := 3
const CAST_MAX := 8
## Step kinds a scene can hold.
const STEP_TYPES := ["clip", "glitch", "frame", "console", "line", "choices", "choice", "wait"]
## Pause after a typed dialogue line before the next one, when the line has no hold.
const DEFAULT_LINE_HOLD := 3.2
## Typewriter speed for talks that have no cinematic line step.
const DEFAULT_LINE_CPS := 18.0
## Code defaults, or the lab draft while LAB ESCENA is open. Empty until reload_live().
static var live: Dictionary = {}
## True while LAB ESCENA is open: preview reads the JSON draft, play still reads code.
static var lab_draft := false
## Lab preview: run the talk step player even when the scene has no staging.
static var force_scene := false
## Lab preview: last step index to play, or -1 to run the rest of the scene.
static var preview_last := -1
## Source file that holds hello_steps() and is rewritten by the lab → .gd action.
const CODE_PATH := "res://scripts/data/tune/cinematic_lab_tune.gd"

## Doc lines for sequences seeded from the current SEQUENCES const.
const SEED_DOCS := {
	"hatch_hop": "The first thronglet hops out of the egg.",
	"tutorial_idle":
	"Tutorial: idle cycle, short walks, sing, then hold for wood-frame intro signs.",
	"tutorial_ask": "Tutorial: blink, then puppy eyes held while the thronglet asks for something.",
	"tutorial_ask_play":
	"Tutorial: idle, kick rock, then puppy eyes held while the thronglet asks for something.",
	"tutorial_sad": "Tutorial: back to default for a moment, then sad held.",
	"tutorial_happy": "Tutorial: happy with eyes closed after the first cares.",
	"tutorial_fear": "Tutorial: penned thronglets PanicRun toward an offset (run speed).",
	"_probe_hold": "Probe-only: hold then timed celebrate.",
	"_probe_once": "Probe-only: play once and hold the last frame.",
	"_probe_who": "Probe-only: speaker who vs swarm idle.",
	"_probe_who_index": "Probe-only: int who index (assumes first spawn slot 0 after reset).",
	"_probe_move": "Probe-only: speaker walks a short beat move then holds.",
	"story_hello":
	"Hello: glitch, wood frame, subject still, joiners walk in on clip dests, talk clips, console.",
}


## Empty lab config shell.
static func defaults() -> Dictionary:
	return {"version": VERSION, "sequences": {}, "beats": []}


## Builds a lab config from ThrongCinematics.SEQUENCES, StoryBeats and the story talk scenes.
static func from_code() -> Dictionary:
	var sequences := {}
	for id in ThrongCinematics.SEQUENCES.keys():
		var beats: Array = []
		for raw in ThrongCinematics.SEQUENCES[id]:
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			beats.append(_normalize_beat(raw))
		sequences[str(id)] = {
			"doc": str(SEED_DOCS.get(str(id), "")),
			"beats": beats,
		}
	for event in talk_events():
		var talk_id := str(event)
		sequences[talk_id] = {
			"doc":
			str(
				(
					SEED_DOCS
					. get(
						talk_id,
						"Story talk. Empty until the lab adds cinematic steps; play paces the console lines."
					)
				)
			),
			"beats": hello_steps() if talk_id == HELLO_ID else [],
			"cast": HELLO_CAST if talk_id == HELLO_ID else TALK_CAST,
			"subject": 0,
		}
	var story: Array = []
	for beat in StoryBeats.BEATS:
		story.append(_normalize_story(beat))
	return {"version": VERSION, "sequences": sequences, "beats": story}


## Hello cinematic as typed steps. Play reads this list; the lab JSON is only a draft.
static func hello_steps() -> Array:
	return [
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.9,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk"},
				{"who": 1, "clip": "ThrongA_Talk"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [25.0, -5.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-16.0, -27.0], "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "dest": [20.0, -36.0], "face": "down"}
			]
		},
		{"type": "frame", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.5,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.8,
			"who": 0,
			"tracks":
			[
				{
					"who": 0,
					"clip": "ThrongA_Talk",
					"once": true,
					"dest": [0.0, 0.0],
					"face": "down"
				},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.5,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-22.0, 0.0], "face": "right"},
				{"who": 2, "clip": "ThrongA_Default", "dest": [19.0, -22.0], "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.9,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{
					"who": 1,
					"clip": "ThrongA_Talk",
					"once": true,
					"dest": [-22.0, 0.0],
					"face": "down"
				},
				{
					"who": 2,
					"clip": "Throng_SingE_Spritesheet",
					"once": true,
					"dest": [20.0, -10.0],
					"face": "down"
				},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-16.0, -27.0], "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "dest": [-22.0, 0.0], "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [19.0, -21.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.9,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [28.0, -32.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [4.0, -35.0], "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [11.0, -25.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{
					"who": 4,
					"clip": "ThrongA_Talk",
					"once": true,
					"dest": [-7.0, -41.0],
					"face": "down"
				}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 3.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [4.0, -25.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "dest": [-31.0, -18.0], "face": "down"}
			]
		},
		{"type": "glitch", "dur": 0.7, "force": 0.9},
		{"type": "console", "dur": 0.0},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "glitch", "dur": 0.7, "force": 0.9},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_SingD_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingD_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-20.0, 0.0]},
				{"who": 2, "clip": "ThrongA_Default", "dest": [20.0, 0.0], "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-24.0, -21.0], "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [11.0, -15.0], "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_SingC_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingC_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_EarWiggleLow"},
				{"who": 2, "clip": "ThrongA_EarWiggleLow", "face": "left"},
				{"who": 3, "clip": "ThrongA_EarWiggleLow", "face": "left"},
				{"who": 4, "clip": "ThrongA_EarWiggleLow", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n1"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_SingB_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingB_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.1,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "Throng_Sing_Spritesheet", "once": true},
				{"who": 2, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"},
				{"who": 3, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"},
				{"who": 4, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{
			"type": "clip",
			"clip": "ThrongA_PuppyDogEyes",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 1, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 2, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 3, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 4, "clip": "ThrongA_PuppyDogEyes"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk_Low_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk_Low_Spritesheet", "once": true},
				{"who": 1, "clip": "Throng_SingE_Spritesheet", "once": true},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 4, "clip": "ThrongA_PuppyDogEyes", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "Throng_SingB_Spritesheet", "once": true, "face": "left"},
				{"who": 3, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"},
				{"who": 4, "clip": "Throng_SingD_Spritesheet", "once": true}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-16.0, 5.0]},
				{"who": 2, "clip": "ThrongA_Default", "dest": [17.0, -7.0], "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-24.0, -18.0], "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [4.0, -26.0], "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Celebrate_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Celebrate_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{
					"who": 4,
					"clip": "ThrongA_Jump_VariantA_Spritesheet",
					"once": true,
					"face": "left"
				}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_AntennaSpin_Spritesheet"},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "Throng_Idle_AntennaSpin_Spritesheet", "face": "left"},
				{"who": 3, "clip": "ThrongA_Celebrate_Spritesheet", "once": true, "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_AntennaSpin_Spritesheet"},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{
			"type": "clip",
			"clip": "Throng_SingC_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingC_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Sing_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Sing_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_AntennaSpin_Spritesheet"},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{
			"type": "clip",
			"clip": "Throng_SingC_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingC_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "loop": true, "node": "n_more"}
	]


## Gaze events that open a story talk (beat events and reminder nags).
static func talk_events() -> Array:
	var seen := {}
	var out: Array = []
	for beat in StoryBeats.BEATS:
		_add_event(out, seen, str(beat.get("event", "")))
		for nag in beat.get("nags", []):
			if nag is Dictionary:
				_add_event(out, seen, str(nag.get("event", "")))
	return out


static func _add_event(out: Array, seen: Dictionary, event: String) -> void:
	if event == "" or seen.has(event):
		return
	seen[event] = true
	out.append(event)


## Loads cinematic_lab.json (or [param path]), or seeds from code when missing/invalid.
## Code scenes missing from the file are added so a new cinematic still shows in the lab.
static func load_saved(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return from_code()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return from_code()
	return _merge_code(_normalize(parsed))


## Reloads play defaults from code, or the lab JSON draft while the lab is open.
## Named reload_live: Script.reload() shadows a static func called reload().
static func reload_live() -> void:
	live = load_saved() if lab_draft else from_code()


## Live config, loading it on first use.
static func live_cfg() -> Dictionary:
	if live.is_empty():
		reload_live()
	return live


## True when the lab draft should override code. Play always reads code.
static func use_saved() -> bool:
	return lab_draft


## Saved beat list for [param id], or empty when play should use code.
static func saved_beats(id: String) -> Array:
	if not use_saved():
		return []
	var cfg := live_cfg()
	if not cfg.get("sequences", {}).has(id):
		return []
	return beats_of(cfg, id)


## True when the live JSON owns [param id], including an empty beat list.
static func has_saved_seq(id: String) -> bool:
	if not use_saved():
		return false
	return live_cfg().get("sequences", {}).has(id)


## Story beats play walks: lab JSON when saved, otherwise StoryBeats.BEATS.
static func story_beats() -> Array:
	if not use_saved():
		return StoryBeats.BEATS
	var beats: Variant = live_cfg().get("beats", [])
	if typeof(beats) != TYPE_ARRAY or (beats as Array).is_empty():
		return StoryBeats.BEATS
	return beats


## Step list for a talk or clip scene [param id].
static func steps_for(id: String) -> Array:
	if use_saved() and live_cfg().get("sequences", {}).has(id):
		return beats_of(live_cfg(), id)
	var seeded := from_code()
	if seeded.sequences.has(id):
		return beats_of(seeded, id)
	return []


## Console pacing for a talk with no authored cinematic steps.
static func dialogue_steps() -> Array:
	return [
		{"type": "console", "dur": 0.0},
		{"type": "line", "cps": DEFAULT_LINE_CPS, "dur": DEFAULT_LINE_HOLD, "loop": true},
		{"type": "choices"},
	]


## Steps play walks: authored scene steps, or dialogue pacing when the talk has none.
static func play_steps(id: String) -> Array:
	var steps := steps_for(id)
	if steps.is_empty() and (id == HELLO_ID or talk_events().has(id)):
		return dialogue_steps()
	return steps


## True when [param id] is a story-talk scene (typed steps, not a clip-only sequence).
static func is_talk_scene(id: String, cfg: Dictionary = {}) -> bool:
	var steps: Array = beats_of(cfg, id) if not cfg.is_empty() else steps_for(id)
	for step in steps:
		if str(step.get("type", "clip")) != "clip":
			return true
	return id == HELLO_ID or talk_events().has(id)


## True when the talk uses the part-two picture panel (CH02 trees), not the wood frame.
static func talk_uses_panel(event: String) -> bool:
	DialogueBook.ensure()
	return DialogueBook.tree_id_for(event).begins_with("CH02")


## True when play should run the talk cinematic: the scene has a staging step.
static func has_staging(id: String, cfg: Dictionary = {}) -> bool:
	var steps: Array = beats_of(cfg, id) if not cfg.is_empty() else steps_for(id)
	for step in steps:
		var kind := str(step.get("type", "clip"))
		if kind == "clip" or kind == "glitch" or kind == "frame":
			return true
	return false


## Story wait for [param id], or [param fallback] from StoryBeats.
static func wait_of(id: String, fallback: float) -> float:
	if not use_saved():
		return fallback
	for beat in story_beats():
		if str(beat.get("id", "")) == id:
			return float(beat.get("wait", fallback))
	return fallback


## Frame grow time of the talk scene [param id], or FrameMorph.TIME.
static func frame_dur(id: String) -> float:
	for step in steps_for(id):
		if str(step.get("type", "")) == "frame":
			return float(step.get("dur", 0.5))
	return 0.5


## Typewriter speed of the talk scene [param id].
static func line_cps(id: String) -> float:
	for step in steps_for(id):
		if str(step.get("type", "")) == "line":
			return float(step.get("cps", 18.0))
	return 18.0


## Adds code scenes and story beats the saved file does not have yet.
static func _merge_code(cfg: Dictionary) -> Dictionary:
	var seeded := from_code()
	var sequences: Dictionary = cfg.get("sequences", {})
	for id in seeded.sequences.keys():
		if not sequences.has(id):
			sequences[id] = seeded.sequences[id]
		elif talk_events().has(str(id)) and beats_of({"sequences": sequences}, str(id)).is_empty():
			sequences[id] = seeded.sequences[id]
	cfg["sequences"] = sequences
	var beats: Array = cfg.get("beats", []) if cfg.get("beats", []) is Array else []
	if beats.is_empty():
		cfg["beats"] = seeded.beats
	return cfg


## Writes a lab config dictionary to [param path]. Returns the absolute path, or "".
static func save_file(cfg: Dictionary, path: String = PATH) -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("cinematic lab: " + error_string(FileAccess.get_open_error()))
		return ""
	var ok := file.store_string(JSON.stringify(_normalize(cfg), "  "))
	file.close()
	if not ok:
		push_error("cinematic lab: write failed " + path)
		return ""
	return ProjectSettings.globalize_path(path)


## Writes the draft hello steps into hello_steps() so play persists them in code.
static func write_code(cfg: Dictionary) -> String:
	var steps := beats_of(cfg, HELLO_ID)
	if steps.is_empty():
		push_error("cinematic lab: story_hello has no steps to write")
		return ""
	var text := FileAccess.get_file_as_string(CODE_PATH)
	var start := text.find("## Hello cinematic as typed steps.")
	var end := text.find("## Gaze events that open a story talk")
	if start < 0 or end < 0 or end <= start:
		push_error("cinematic lab: hello_steps() markers missing in " + CODE_PATH)
		return ""
	text = text.substr(0, start) + _hello_steps_source(steps) + "\n\n" + text.substr(end)
	var file := FileAccess.open(CODE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("cinematic lab: " + error_string(FileAccess.get_open_error()))
		return ""
	var ok := file.store_string(text)
	file.close()
	if not ok:
		push_error("cinematic lab: write failed " + CODE_PATH)
		return ""
	return ProjectSettings.globalize_path(CODE_PATH)


## GDScript source for hello_steps() from a normalized step list.
static func _hello_steps_source(steps: Array) -> String:
	var lines: PackedStringArray = [
		"## Hello cinematic as typed steps. Play reads this list; the lab JSON is only a draft.",
		"static func hello_steps() -> Array:",
		"\treturn [",
	]
	for i in steps.size():
		var step: Variant = steps[i]
		if typeof(step) != TYPE_DICTIONARY:
			continue
		var chunk := _gd_literal(_normalize_beat(step), 2)
		var parts := chunk.split("\n")
		for p in parts.size():
			var line := parts[p]
			if p == 0:
				line = "\t\t" + line
			if p == parts.size() - 1 and i < steps.size() - 1:
				line += ","
			lines.append(line)
	lines.append("\t]")
	return "\n".join(lines)


## GDScript literal for a lab value, indented with tabs.
static func _gd_literal(value: Variant, indent: int) -> String:
	var pad := "\t".repeat(indent)
	match typeof(value):
		TYPE_BOOL:
			return "true" if bool(value) else "false"
		TYPE_INT:
			return str(int(value))
		TYPE_FLOAT:
			var number := float(value)
			if is_equal_approx(number, roundf(number)):
				return "%.1f" % number
			return str(number)
		TYPE_STRING:
			return JSON.stringify(str(value))
		TYPE_ARRAY:
			var items: Array = value
			if items.is_empty():
				return "[]"
			var flat := true
			for item in items:
				if typeof(item) != TYPE_INT and typeof(item) != TYPE_FLOAT:
					flat = false
					break
			if flat and items.size() <= 4:
				var bits: PackedStringArray = []
				for item in items:
					bits.append(_gd_literal(item, indent))
				return "[" + ", ".join(bits) + "]"
			var lines: PackedStringArray = ["["]
			for i in items.size():
				var chunk := _gd_literal(items[i], indent + 1)
				var parts := chunk.split("\n")
				for p in parts.size():
					var line := parts[p]
					if p == 0:
						line = pad + "\t" + line
					if p == parts.size() - 1 and i < items.size() - 1:
						line += ","
					lines.append(line)
			lines.append(pad + "]")
			return "\n".join(lines)
		TYPE_DICTIONARY:
			var row: Dictionary = value
			if row.is_empty():
				return "{}"
			var keys: Array = row.keys()
			var lines: PackedStringArray = ["{"]
			for i in keys.size():
				var key := str(keys[i])
				var chunk := _gd_literal(row[keys[i]], indent + 1)
				var parts := chunk.split("\n")
				var first := pad + "\t" + JSON.stringify(key) + ": " + parts[0]
				if parts.size() == 1:
					if i < keys.size() - 1:
						first += ","
					lines.append(first)
					continue
				lines.append(first)
				for p in range(1, parts.size()):
					var line := parts[p]
					if p == parts.size() - 1 and i < keys.size() - 1:
						line += ","
					lines.append(line)
			lines.append(pad + "}")
			return "\n".join(lines)
		_:
			return JSON.stringify(value)


## Flat beat list for a sequence id in [param cfg], or empty.
static func beats_of(cfg: Dictionary, id: String) -> Array:
	var sequences: Variant = cfg.get("sequences", {})
	if typeof(sequences) != TYPE_DICTIONARY or not sequences.has(id):
		return []
	var row: Variant = sequences[id]
	if typeof(row) != TYPE_DICTIONARY:
		return []
	var beats: Variant = row.get("beats", [])
	if typeof(beats) != TYPE_ARRAY:
		return []
	var out: Array = []
	for raw in beats:
		if typeof(raw) == TYPE_DICTIONARY:
			out.append(_normalize_beat(raw))
	return out


## Clip-only steps of [param steps], for the cinematic sequence player.
static func clip_beats(steps: Array) -> Array:
	var out: Array = []
	for step in steps:
		if typeof(step) == TYPE_DICTIONARY and str(step.get("type", "clip")) == "clip":
			out.append(step)
	return out


## Ordered sequence ids (stable Dictionary order).
static func ids_of(cfg: Dictionary) -> Array:
	var sequences: Variant = cfg.get("sequences", {})
	if typeof(sequences) != TYPE_DICTIONARY:
		return []
	var out: Array = []
	for id in sequences.keys():
		out.append(str(id))
	return out


## Story beat list in [param cfg].
static func story_of(cfg: Dictionary) -> Array:
	var beats: Variant = cfg.get("beats", [])
	if typeof(beats) != TYPE_ARRAY:
		return []
	var out: Array = []
	for raw in beats:
		if typeof(raw) == TYPE_DICTIONARY:
			out.append(_normalize_story(raw))
	return out


## Normalizes a saved/edited config into the shipped schema.
static func _normalize(cfg: Dictionary) -> Dictionary:
	var sequences := {}
	var src: Variant = cfg.get("sequences", {})
	if typeof(src) == TYPE_DICTIONARY:
		for id in src.keys():
			var key := str(id)
			if key == "" or key == PREVIEW_ID:
				continue
			var row: Variant = src[id]
			var doc := ""
			var beats_src: Array = []
			if typeof(row) == TYPE_DICTIONARY:
				doc = str(row.get("doc", ""))
				var b: Variant = row.get("beats", [])
				if typeof(b) == TYPE_ARRAY:
					beats_src = b
			elif typeof(row) == TYPE_ARRAY:
				beats_src = row
			var beats: Array = []
			for raw in beats_src:
				if typeof(raw) == TYPE_DICTIONARY:
					beats.append(_normalize_beat(raw))
			var saved := {"doc": doc, "beats": beats}
			if typeof(row) == TYPE_DICTIONARY and (row.has("cast") or talk_events().has(key)):
				var fallback := HELLO_CAST if key == HELLO_ID else TALK_CAST
				var cast_n := clampi(int(row.get("cast", fallback)), 1, CAST_MAX)
				saved["cast"] = cast_n
				saved["subject"] = clampi(int(row.get("subject", 0)), 0, cast_n - 1)
			sequences[key] = saved
	return {"version": VERSION, "sequences": sequences, "beats": story_of(cfg)}


## One typed step. Missing type is a clip, so SEQUENCES rows stay valid.
static func _normalize_beat(raw: Dictionary) -> Dictionary:
	var kind := str(raw.get("type", "")).strip_edges().to_lower()
	if kind == "" or kind == "clip":
		return _normalize_clip(raw)
	if not STEP_TYPES.has(kind):
		kind = "wait"
	match kind:
		"glitch":
			return {
				"type": "glitch",
				"dur": float(raw.get("dur", 0.25)),
				"force": float(raw.get("force", 0.9)),
			}
		"frame":
			return {
				"type": "frame",
				"dur": float(raw.get("dur", 0.5)),
				"on": bool(raw.get("on", true)),
			}
		"console":
			return {"type": "console", "dur": float(raw.get("dur", 0.0))}
		"line":
			var line := {
				"type": "line",
				"cps": float(raw.get("cps", 18.0)),
				"dur": float(raw.get("dur", 3.2)),
			}
			var text := str(raw.get("text", "")).strip_edges()
			if text != "":
				line["text"] = text
			if bool(raw.get("loop", false)):
				line["loop"] = true
			var line_node := str(raw.get("node", "")).strip_edges()
			if line_node != "":
				line["node"] = line_node
			return line
		"choices":
			return {"type": "choices"}
		"choice":
			var indexes: Array = []
			var raw_indexes: Variant = raw.get("indexes", [])
			if typeof(raw_indexes) == TYPE_ARRAY:
				for item in raw_indexes:
					indexes.append(int(item))
			if indexes.is_empty():
				indexes.append(int(raw.get("index", 0)))
			var choice := {
				"type": "choice",
				"dur": float(raw.get("dur", 0.0)),
				"index": int(indexes[0]),
				"indexes": indexes,
			}
			var choice_node := str(raw.get("node", "")).strip_edges()
			if choice_node != "":
				choice["node"] = choice_node
			return choice
		_:
			return {"type": "wait", "dur": float(raw.get("dur", 1.0))}


## One clip beat with required keys and optional once/run/move/face.
static func _normalize_clip(raw: Dictionary) -> Dictionary:
	var beat := {
		"type": "clip",
		"clip": str(raw.get("clip", "ThrongA_Default")),
		"dur": float(raw.get("dur", 0.0)),
		"who": _normalize_who(raw.get("who", "all")),
	}
	if bool(raw.get("once", false)):
		beat["once"] = true
	if bool(raw.get("run", false)):
		beat["run"] = true
	if raw.has("move"):
		var move: Variant = raw.get("move")
		if typeof(move) == TYPE_ARRAY and move.size() >= 2:
			beat["move"] = [float(move[0]), float(move[1])]
		elif typeof(move) == TYPE_VECTOR2:
			var v: Vector2 = move
			beat["move"] = [v.x, v.y]
	var face := _normalize_face(raw.get("face", ""))
	if face != "":
		beat["face"] = face
	var tracks_raw: Variant = raw.get("tracks", [])
	if typeof(tracks_raw) == TYPE_ARRAY and not (tracks_raw as Array).is_empty():
		var tracks: Array = []
		for item in tracks_raw:
			if typeof(item) == TYPE_DICTIONARY:
				tracks.append(_normalize_track(item))
		if not tracks.is_empty():
			beat["tracks"] = tracks
			beat["clip"] = str(tracks[0].get("clip", beat["clip"]))
			beat["who"] = tracks[0].get("who", 0)
	return beat


## One per-thronglet clip track. who is the cast index.
static func _normalize_track(raw: Dictionary) -> Dictionary:
	var track := {
		"who": int(raw.get("who", 0)),
		"clip": str(raw.get("clip", "ThrongA_Default")),
	}
	if bool(raw.get("once", false)):
		track["once"] = true
	if bool(raw.get("run", false)):
		track["run"] = true
	if raw.has("move"):
		var move: Variant = raw.get("move")
		if typeof(move) == TYPE_ARRAY and move.size() >= 2:
			track["move"] = [float(move[0]), float(move[1])]
	if raw.has("dest"):
		var dest: Variant = raw.get("dest")
		if typeof(dest) == TYPE_ARRAY and dest.size() >= 2:
			track["dest"] = [float(dest[0]), float(dest[1])]
	var face := _normalize_face(raw.get("face", ""))
	if face != "":
		track["face"] = face
	return track


## Scene row for [param id] from the lab draft or code defaults.
static func scene_row(id: String) -> Dictionary:
	if use_saved() and live_cfg().get("sequences", {}).has(id):
		var live_row: Variant = live_cfg().sequences[id]
		return live_row if typeof(live_row) == TYPE_DICTIONARY else {}
	var seeded := from_code()
	if seeded.sequences.has(id):
		return seeded.sequences[id]
	return {}


## How many thronglets a talk scene stages.
static func scene_cast(id: String) -> int:
	var row := scene_row(id)
	var fallback := HELLO_CAST if id == HELLO_ID else TALK_CAST
	return clampi(int(row.get("cast", fallback)), 1, CAST_MAX)


## Cast index of the still subject the wood frame opens on.
static func scene_subject(id: String) -> int:
	var cast_n := scene_cast(id)
	return clampi(int(scene_row(id).get("subject", 0)), 0, cast_n - 1)


## One story beat with the StoryBeats keys the walker reads.
static func _normalize_story(raw: Dictionary) -> Dictionary:
	var beat := {
		"id": str(raw.get("id", "")),
		"event": str(raw.get("event", "")),
		"when": str(raw.get("when", "time")),
		"wait": float(raw.get("wait", 0.0)),
		"then": str(raw.get("then", "")),
	}
	if raw.has("n"):
		beat["n"] = int(raw.get("n", 0))
	if raw.has("kind"):
		var kind: Variant = raw.get("kind")
		if typeof(kind) == TYPE_INT or typeof(kind) == TYPE_FLOAT:
			beat["kind"] = int(kind)
		elif str(kind).is_valid_int():
			beat["kind"] = int(kind)
		else:
			beat["kind"] = str(kind)
	if raw.has("skip"):
		beat["skip"] = float(raw.get("skip", 0.0))
	var nags: Array = []
	for nag in raw.get("nags", []):
		if nag is Dictionary:
			nags.append({"event": str(nag.get("event", "")), "t": float(nag.get("t", 0.0))})
	if not nags.is_empty():
		beat["nags"] = nags
	var goal: Variant = raw.get("goal", [])
	if typeof(goal) == TYPE_ARRAY and (goal as Array).size() >= 2:
		beat["goal"] = [str(goal[0]), int(goal[1])]
	return beat


## face as left|right|up|down, or empty when unset.
static func _normalize_face(face: Variant) -> String:
	match str(face).strip_edges().to_lower():
		"left", "l", "west", "w":
			return "left"
		"right", "r", "east", "e":
			return "right"
		"up", "u", "north", "n":
			return "up"
		"down", "d", "south", "s":
			return "down"
		_:
			return ""


## who as String tag or int slot index.
static func _normalize_who(who: Variant) -> Variant:
	if typeof(who) == TYPE_INT or typeof(who) == TYPE_FLOAT:
		return int(who)
	var tag := str(who)
	if tag.is_valid_int():
		return int(tag)
	match tag:
		"speaker", "swarm", "all":
			return tag
		_:
			return "all"
