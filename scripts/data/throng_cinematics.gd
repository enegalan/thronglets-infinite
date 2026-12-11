class_name ThrongCinematics
extends Object

## Ordered thronglet body clips for one cinematic id.
## Beat: clip (ThrongClips name), dur (s; <=0 = hold until advance), who (all|speaker|swarm|int),
## once (optional, default false: play the clip once and hold its last frame instead of looping).
const SEQUENCES := {
	"unlock_celebrate":
	[
		{"clip": "ThrongA_LooktAtPlayerHappyNod_Spritesheet", "dur": 0.8, "who": "all"},
		{"clip": "ThrongA_Celebrate_Spritesheet", "dur": 1.4, "who": "all"},
	],
	## The first thronglet hops out of the egg (issue #4, 1:24).
	"hatch_hop":
	[
		{"clip": "ThrongA_Jump_High", "dur": 0.5, "who": "speaker"},
	],
	## Tutorial: blink, then puppy eyes held while the thronglet asks for something (1:44).
	"tutorial_ask":
	[
		{"clip": "ThrongA_Default Blink", "dur": 0.1, "who": "speaker"},
		{"clip": "ThrongA_PuppyDogEyes", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: back to default for a moment, then sad held (1:51).
	"tutorial_sad":
	[
		{"clip": "ThrongA_Default", "dur": 0.3, "who": "speaker"},
		{"clip": "ThrongA_Sad", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: happy with eyes closed after the first cares (3:11).
	"tutorial_happy":
	[
		{"clip": "ThrongA_Happy", "dur": 0.0, "who": "speaker"},
	],
	## Tutorial: every thronglet stares wide-eyed once they see they are trapped (5:28).
	"tutorial_fear":
	[
		{"clip": "ThrongA_InAwe", "dur": 0.0, "who": "all"},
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
}


## Beat list for [param id], or empty if unknown.
static func beats_for(id: String) -> Array:
	if not SEQUENCES.has(id):
		return []
	return SEQUENCES[id]
