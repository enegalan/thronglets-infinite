class_name ThrongCinematics
extends Object

## Ordered thronglet body clips for one cinematic id.
## Beat: clip (ThrongClips name), dur (s; <=0 = hold until advance), who (all|speaker|swarm|int),
## once (optional, default false: play the clip once and hold its last frame instead of looping),
## move (optional [dx, dy] world offset from beat-start position). Thronglets walk toward it
## at MOVE_SPEED, or BUFF_SPEED when run is true. dur is a max time for the beat, not travel
## time: a timed beat ends on arrival or when dur elapses. Hold beats (dur 0) keep the pose after
## arrival until cinematic_seq.advance(). face (optional left|right|up|down) sets standing facing
## (and after a move arrives). Matching who thronglets do not wander during the scene.
## Lab preview override (filled only by the cinematic lab; empty in play).
static var lab_override: Dictionary = {}

const SEQUENCES := {
	"unlock_celebrate":
	[
		{"clip": "ThrongA_LooktAtPlayerHappyNod_Spritesheet", "dur": 0.8, "who": "all"},
		{"clip": "ThrongA_Celebrate_Spritesheet", "dur": 1.4, "who": "all"},
	],
	## The first thronglet hops out of the egg.
	"hatch_hop":
	[
		{"clip": "ThrongA_Jump_High", "dur": 0.5, "who": "speaker"},
	],
	## Tutorial: idle cycle, short walks, sing, then hold for wood-frame intro signs.
	## Timed beats run in order; dur 0 holds until cinematic_seq.advance() (tutorial does not
	## call it), so a leading HOLD would skip later motion forever.
	"tutorial_idle":
	[
		{"clip": "ThrongA_Default", "dur": 1.0, "who": "speaker"},
		{"clip": "ThrongA_Default Blink", "dur": 0.5, "who": "speaker"},
		{"clip": "ThrongA_Default", "dur": 1.0, "who": "speaker"},
		{"clip": "ThrongA_Default Blink", "dur": 0.5, "who": "speaker"},
		{"clip": "ThrongA_Default", "dur": 1.0, "who": "speaker"},
		{"clip": "ThrongA_Default", "dur": 2.0, "who": "speaker", "move": [5.0, 15.0]},
		{"clip": "ThrongA_Default", "dur": 2.0, "who": "speaker"},
		{"clip": "ThrongA_Default", "dur": 2.0, "who": "speaker", "move": [-8.0, 8.0]},
		{"clip": "ThrongA_Default", "dur": 1.0, "who": "speaker"},
		{
			"clip": "Throng_Sing_Spritesheet",
			"dur": 2.0,
			"who": "speaker",
			"once": true,
			"face": "left",
		},
		{"clip": "ThrongA_Default", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: blink, then puppy eyes held while the thronglet asks for something.
	"tutorial_ask":
	[
		{"clip": "ThrongA_Default Blink", "dur": 0.1, "who": "speaker"},
		{"clip": "ThrongA_PuppyDogEyes", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: idle, kick rock, then puppy eyes held while the thronglet asks for something.
	"tutorial_ask_play":
	[
		{"clip": "ThrongA_Default", "dur": 0.3, "who": "speaker"},
		{"clip": "ThrongA_Bored_KickRock", "dur": 0.5, "who": "speaker"},
		{"clip": "ThrongA_PuppyDogEyes", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: back to default for a moment, then sad held.
	"tutorial_sad":
	[
		{"clip": "ThrongA_Default", "dur": 0.3, "who": "speaker", "face": "left"},
		{"clip": "ThrongA_Sad", "dur": 0.0, "who": "speaker", "face": "left"},
	],
	## Tutorial: happy with eyes closed after the first cares.
	"tutorial_happy":
	[
		{"clip": "ThrongA_Happy", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: penned thronglets PanicRun toward an offset at BUFF_SPEED.
	"tutorial_fear":
	[
		{"clip": "ThrongA_PanicRun", "dur": 0.0, "who": "all", "move": [14.0, 4.0], "run": true},
	],
	## Probe-only: hold then timed celebrate.
	"_probe_hold":
	[
		{"clip": "ThrongA_PuppyDogEyes", "dur": 0.0, "who": "all"},
		{"clip": "ThrongA_Celebrate_Spritesheet", "dur": 0.5, "who": "all"},
	],
	## Probe-only: play once and hold the last frame.
	"_probe_once":
	[
		{"clip": "ThrongA_Jump_VariantA_Spritesheet", "dur": 0.0, "who": "all", "once": true},
	],
	## Probe-only: speaker who vs swarm idle.
	"_probe_who":
	[
		{"clip": "ThrongA_Sad", "dur": 1.0, "who": "speaker"},
	],
	## Probe-only: int who index (assumes first spawn slot 0 after reset).
	"_probe_who_index":
	[
		{"clip": "ThrongA_Sad", "dur": 1.0, "who": 0},
	],
	## Probe-only: speaker walks a short beat move then holds.
	"_probe_move":
	[
		{"clip": "ThrongA_Default", "dur": 2.0, "who": "speaker", "move": [12.0, 0.0]},
		{"clip": "ThrongA_Default", "dur": 0.0, "who": "speaker"},
	],
}


## Beat list for [param id], or empty if unknown.
static func beats_for(id: String) -> Array:
	if lab_override.has(id):
		return CinematicLabTune.clip_beats(lab_override[id])
	if CinematicLabTune.has_saved_seq(id):
		return CinematicLabTune.clip_beats(CinematicLabTune.saved_beats(id))
	if not SEQUENCES.has(id):
		return []
	return SEQUENCES[id]
