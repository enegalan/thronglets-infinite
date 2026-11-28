class_name AssetFrames
extends Object

## World-sheet start frame for standard speech-bubble pops.
const BUBBLE := 723
## Frame count in the world atlas for the bubble clip.
const BUBBLE_N := 3
## World-sheet start frame for subtle light speech bubbles.
const BUBBLE_LIGHT := 726
## Frame count in the world atlas for the bubble light clip.
const BUBBLE_LIGHT_N := 3
## World-sheet start frame for scrub and wash sparkle strips.
const CLEAN := 729
## Frame count in the world atlas for the clean clip.
const CLEAN_N := 2
## World-sheet start frame for water and tub splash loops.
const SPLASH := 731
## Frame count in the world atlas for the splash clip.
const SPLASH_N := 3
## World-sheet start frame for chimney and factory smoke puffs.
const SMOKE := 734
## Frame count in the world atlas for the smoke clip.
const SMOKE_N := 13
## World-sheet start frame for need-meter and buff auras.
const AURA := 747
## Frame count in the world atlas for the aura clip.
const AURA_N := 1
## World-sheet start frame for mining and tool spark hits.
const SPARK := 748
## Frame count in the world atlas for the spark clip.
const SPARK_N := 1
## World-sheet start frame for story glitch flicker strips.
const GLITCH := 749
## Frame count in the world atlas for the glitch clip.
const GLITCH_N := 3
## World-sheet start frame for corrupted ground tile glitches.
const TILE_GLITCH := 752
## Frame count in the world atlas for the tile glitch clip.
const TILE_GLITCH_N := 4
## World-sheet start frame for the player grabber hand cursor.
const HAND := 756
## Frame count in the world atlas for the hand clip.
const HAND_N := 4
## World-sheet start frame for burning hazard animations.
const FIRE := 760
## Frame count in the world atlas for the fire clip.
const FIRE_N := 15
## World-sheet start frame for bathtub soap suds accents.
const SUDS := 786
## Frame count in the world atlas for the suds clip.
const SUDS_N := 1
## World-sheet start frame for factory fume puff loops.
const FUMES := 795
## Frame count in the world atlas for the fumes clip.
const FUMES_N := 8
## World-sheet start frame for large fire blob hazard loops.
const FIRE_BLOB := 803
## Frame count in the world atlas for the fire blob clip.
const FIRE_BLOB_N := 8

## Generated with asset_frames.gd by tools/make_art.py. Bench and AnimTune read this.
const SLOTS := [
	["BUBBLE", BUBBLE, BUBBLE_N],
	["BUBBLE_LIGHT", BUBBLE_LIGHT, BUBBLE_LIGHT_N],
	["CLEAN", CLEAN, CLEAN_N],
	["SPLASH", SPLASH, SPLASH_N],
	["SMOKE", SMOKE, SMOKE_N],
	["AURA", AURA, AURA_N],
	["SPARK", SPARK, SPARK_N],
	["GLITCH", GLITCH, GLITCH_N],
	["TILE_GLITCH", TILE_GLITCH, TILE_GLITCH_N],
	["HAND", HAND, HAND_N],
	["FIRE", FIRE, FIRE_N],
	["SUDS", SUDS, SUDS_N],
	["FUMES", FUMES, FUMES_N],
	["FIRE_BLOB", FIRE_BLOB, FIRE_BLOB_N],
]

## Cycles a world atlas clip by tick using start index and frame count.
static func frame(start: int, count: int, tick: int) -> int:
	if count <= 0:
		return -1
	return start + posmod(tick, count)

