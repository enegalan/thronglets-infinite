class_name ThrongSfx
extends Object

## Thronglet voice / body-clip start cues.

const SING := "voice_sing"
const PRRR := "voice_prrr"
const UPSET := "voice_upset"


## Appends [param bank] to [param sim].sfx_queue when non-empty.
static func queue(sim, bank: String) -> void:
	if bank == "":
		return
	sim.sfx_queue.append(bank)


static func sing(sim) -> void:
	queue(sim, SING)


static func prrr(sim) -> void:
	queue(sim, PRRR)


static func upset(sim) -> void:
	queue(sim, UPSET)


## Queues the start cue for a body clip, if any (sing pools → SING).
static func for_clip(sim, clip: String) -> void:
	if ThrongClips.BARK_SING.has(clip) or ThrongClips.SING_PEER.has(clip):
		sing(sim)
