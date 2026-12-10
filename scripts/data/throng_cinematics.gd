class_name ThrongCinematics
extends Object

## Ordered thronglet body clips for one cinematic id.
## Beat: clip (ThrongClips name), dur (s; <=0 = hold until advance), who (all|speaker|swarm|int).
const SEQUENCES := {
	"unlock_celebrate":
	[
		{"clip": "ThrongA_LooktAtPlayerHappyNod_Spritesheet", "dur": 0.8, "who": "all"},
		{"clip": "ThrongA_Celebrate_Spritesheet", "dur": 1.4, "who": "all"},
	],
	## Probe-only: hold then timed celebrate.
	"_probe_hold":
	[
		{"clip": "ThrongA_PuppyDogEyes", "dur": 0.0, "who": "all"},
		{"clip": "ThrongA_Celebrate_Spritesheet", "dur": 0.5, "who": "all"},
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
}


## Beat list for [param id], or empty if unknown.
static func beats_for(id: String) -> Array:
	if not SEQUENCES.has(id):
		return []
	return SEQUENCES[id]
