class_name AssetFrames
extends Object

## World-sheet start frame for standard speech-bubble pops.
const BUBBLE := 680
## Frame count in the world atlas for the bubble clip.
const BUBBLE_N := 3
## World-sheet start frame for subtle light speech bubbles.
const BUBBLE_LIGHT := 683
## Frame count in the world atlas for the bubble light clip.
const BUBBLE_LIGHT_N := 3
## World-sheet start frame for scrub and wash sparkle strips.
const CLEAN := 686
## Frame count in the world atlas for the clean clip.
const CLEAN_N := 2
## World-sheet start frame for water and tub splash loops.
const SPLASH := 688
## Frame count in the world atlas for the splash clip.
const SPLASH_N := 3
## World-sheet start frame for chimney and factory smoke puffs.
const SMOKE := 691
## Frame count in the world atlas for the smoke clip.
const SMOKE_N := 13
## World-sheet start frame for need-meter and buff auras.
const AURA := 704
## Frame count in the world atlas for the aura clip.
const AURA_N := 1
## World-sheet start frame for mining and tool spark hits.
const SPARK := 705
## Frame count in the world atlas for the spark clip.
const SPARK_N := 1
## World-sheet start frame for story glitch flicker strips.
const GLITCH := 706
## Frame count in the world atlas for the glitch clip.
const GLITCH_N := 3
## World-sheet start frame for corrupted ground tile glitches.
const TILE_GLITCH := 709
## Frame count in the world atlas for the tile glitch clip.
const TILE_GLITCH_N := 4
## World-sheet start frame for the player grabber hand cursor.
const HAND := 713
## Frame count in the world atlas for the hand clip.
const HAND_N := 4
## World-sheet start frame for burning hazard animations.
const FIRE := 717
## Frame count in the world atlas for the fire clip.
const FIRE_N := 15
## World-sheet start frame for bathtub soap suds accents.
const SUDS := 732
## Frame count in the world atlas for the suds clip.
const SUDS_N := 1
## World-sheet start frame for factory fume puff loops.
const FUMES := 733
## Frame count in the world atlas for the fumes clip.
const FUMES_N := 8
## World-sheet start frame for large fire blob hazard loops.
const FIRE_BLOB := 741
## Frame count in the world atlas for the fire blob clip.
const FIRE_BLOB_N := 8
## World-sheet start frames for tool-use loops (4 frames each).
const TOOL_AXE := 811
const TOOL_AXE_N := 4
const TOOL_HAMMER := 815
const TOOL_HAMMER_N := 4
const TOOL_PICK := 819
const TOOL_PICK_N := 4
const TOOL_SAW := 823
const TOOL_SAW_N := 4
## Running / smoke loop while the saw is held over valid targets.
const TOOL_SAW_RUN := 839
const TOOL_SAW_RUN_N := 4
const TOOL_MOP := 827
const TOOL_MOP_N := 4
const TOOL_BUG := 831
const TOOL_BUG_N := 4
const TOOL_SWARM := 835
const TOOL_SWARM_N := 4
## World-sheet start frame for ground shadows cut from the Props atlas.
const SHADOW := 857
## Frame count in the world atlas for the shadow strip.
const SHADOW_N := 4
## Shadow strip index under apples, balls, eggs and airborne haul items.
const SHADOW_ITEM := 0
## Shadow strip index under surface rocks.
const SHADOW_ROCK := 1
## Shadow strip index under the bathtub.
const SHADOW_TUB := 2
## Shadow strip index under the roundabout.
const SHADOW_ROUND := 3

## Ordered triplets of clip name, start frame, and length for bench and AnimTune.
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
	["TOOL_AXE", TOOL_AXE, TOOL_AXE_N],
	["TOOL_HAMMER", TOOL_HAMMER, TOOL_HAMMER_N],
	["TOOL_PICK", TOOL_PICK, TOOL_PICK_N],
	["TOOL_SAW", TOOL_SAW, TOOL_SAW_N],
	["TOOL_SAW_RUN", TOOL_SAW_RUN, TOOL_SAW_RUN_N],
	["TOOL_MOP", TOOL_MOP, TOOL_MOP_N],
	["TOOL_BUG", TOOL_BUG, TOOL_BUG_N],
	["TOOL_SWARM", TOOL_SWARM, TOOL_SWARM_N],
	["SHADOW", SHADOW, SHADOW_N],
]


## Cycles a world atlas clip by tick using start index and frame count.
static func frame(start: int, count: int, tick: int) -> int:
	if count <= 0:
		return -1
	return start + posmod(tick, count)
