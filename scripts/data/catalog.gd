class_name Catalog

const TILE := 16
## Tiles along one edge of a terrain chunk buffer in the world grid.
const CHUNK := 32
## World units per spatial hash bucket for neighbor queries.
const HASH_CELL := 64.0
## Bucket count for the spatial hash backing thronglet proximity lists.
const HASH_SIZE := 4096
## Upper bound on simultaneous thronglet agents in the structure-of-arrays.
const MAX_SLOTS := 120000
## Presentation: above this many on-screen thronglets, switch to cheap crowd LOD
## (still draws every thronglet in the viewport — no density hiding).
const DRAW_THRONG_DETAIL := 420
## Seconds before a thronglet re-evaluates speech-bubble desire icons.
const BARK_COOL := 1.6
## How long a thronglet keeps walking toward a remembered seek target.
const SEEK_HOLD := 0.55
## Walkable land tiles needed before another thronglet can split.
const SPACE_PER_THRONG := 14
## Soft local pile limit: mitosis waits if this many already sit nearby.
const LOCAL_CROWD_R := 56.0
## Neighbor thronglet count inside LOCAL_CROWD_R that blocks mitosis.
const LOCAL_CROWD_N := 12
## World-space radius for "near a building" (music spot, ore seek, probes).
const NEAR_BUILDING := 180.0
## Default PropTune reach_pad: world px added around a building footprint for approach/enter.
const BUILDING_REACH_PAD := 10.0
## Wellness threshold treated as comfortably satisfied for routine AI.
const NEED_OK := 85.0
## Fed meter below which hunger seeking and apple runs dominate behavior.
const NEED_HUNGRY := 75.0
## Need level that triggers active seeking toward relief buildings or items.
const NEED_SEEK := 40.0
## Amusement meter threshold for boredom and play-seeking decisions.
const NEED_FUN := 82.0
## Seconds of sustained wellness before a thronglet may attempt mitosis.
const MITOSIS_WAIT := 60.0
## Delay after felling before a tree stump may regrow into a full tree.
const TREE_REGROW := 90.0
## Delay after clearing a stump before a new tree may sprout on the cell.
const TREE_REPLANT := 60.0
## Canopy sockets in world space that only shift iso X (±10 / 0), plus screen lift into the leaves.
const APPLE_SPOTS := [Vector2(-5.0, 5.0), Vector2(5.0, -5.0), Vector2(0.0, 0.0)]
## Screen Y lift per canopy socket so fruit reads inside the leaves.
const APPLE_LIFTS := [32.0, 30.0, 40.0]
## Minimum ground scatter distance when a fallen apple lands.
const APPLE_LAND_MIN := 10.0
## Maximum ground scatter distance when a fallen apple lands.
const APPLE_LAND_MAX := 24.0
## Seat in the tub, world offset from the snap cell.
const TUB_SEAT_OFF := Vector2(8.0, 12.0)
## Radius keeps feet on the wedges; larger values spill onto the grass.
const ROUND_RIDE_OFF := Vector2(18.0, 18.0)
## Seat ring radius keeping carousel feet on the painted wedges.
const ROUND_RIDE_RADIUS := 0.0
## Number of simultaneous riders the roundabout building supports.
const ROUND_RIDE_SLOTS := 4
## Carousel angular speed scaling how fast the ride sprite spins.
const ROUND_SPIN_RATE := -2.8
## Vertical lift applied while a thronglet soaks in the tub.
const TUB_SOAK_LIFT := 4.0
## Extra lift during the tub entry splash animation.
const TUB_ENTER_LIFT := 11.0
## Normalized seconds to fully charge a hold-to-use player tool.
const TOOL_CHARGE := 0.55

## Terrain tile id for default walkable grass.
const TILE_GRASS := 0
## Terrain tile id for worn or bare dirt ground.
const TILE_DIRT := 1
## Terrain tile id for blocked water cells.
const TILE_WATER := 2
## Terrain tile id for impassable mountain rock.
const TILE_MOUNTAIN := 3
## Terrain tile id for collapse rubble.
const TILE_RUBBLE := 4
## Terrain tile id for pollution goo that needs cleaning.
const TILE_GOO := 5
## Terrain tile id for unrevealed fog-of-war cells.
const TILE_FOG := 8
## Sentinel tile id for out-of-map void padding.
const TILE_VOID := 255
## Terrain tile id for special blooming grass variants.
const TILE_BLOOM := 9
## Number of defined terrain tile ids in this catalog.
const TILE_COUNT := 10

## Thronglet life-state id for active living agents.
const ST_LIVING := 0
## Thronglet life-state id for corpses awaiting cleanup.
const ST_DEAD := 1
## Thronglet slot state id for unused agent rows.
const ST_VACANT := 2

## Carry-kind id when a thronglet hauls nothing.
const CARRY_NONE := 0
## Carry-kind id while hauling a wood log.
const CARRY_WOOD := 1
## Carry-kind id while hauling a bone.
const CARRY_BONE := 2
## Carry-kind id while hauling ore nuggets.
const CARRY_ORE := 3

## World feature kind id for harvestable trees.
const FEAT_TREE := 1
## World feature kind id for tree stumps after chopping.
const FEAT_STUMP := 2
## World feature kind id for surface boulders.
const FEAT_ROCK := 3
## World feature kind id for standard underground ore nodes.
const FEAT_NODE := 4
## World feature kind id for rare oversized resource nodes.
const FEAT_SUPER := 5
## World feature kind id for ambient flower decorations.
const FEAT_FLOWER := 6
## World feature kind id for story monolith landmarks.
const FEAT_MONOLITH := 7
## World feature kind id for oversized blocking boulders.
const FEAT_BIGROCK := 8
## World feature kind id for mega ore clusters.
const FEAT_ORE_MEGA := 11
## World feature kind id for super ore clusters.
const FEAT_ORE_SUPER := 12
## World feature kind id for ultra ore clusters.
const FEAT_ORE_ULTRA := 13
## World feature kind id for burning hazard props.
const FEAT_FIRE := 14
## World feature kind id for totem landmarks.
const FEAT_TOTEM := 15
## World feature kind id for the curer healing shrine.
const FEAT_CURER := 16
## World feature kind id for monolith-tier mutant stumps.
const FEAT_MSTUMP := 18
## World feature kind id for monolith-tier mutant nodes.
const FEAT_MNODE := 19

## Ore grade of the mixed eruption nodes and ore rocks: the red basic ore.
const ORE_GRADE_BASIC := 1
## Ore grade of the green super ore clusters.
const ORE_GRADE_SUPER := 2
## Ore grade of the gold mega ore clusters.
const ORE_GRADE_MEGA := 3
## Ore grade of the purple ultra ore clusters.
const ORE_GRADE_ULTRA := 4

## Loose item kind id for edible apples on the ground.
const ITEM_APPLE := 1
## Loose item kind id for kickable amusement balls.
const ITEM_BALL := 2
## Loose item kind id for haulable wood logs.
const ITEM_WOOD := 3
## Loose item kind id for bone remains.
const ITEM_BONE := 4
## Loose item kind id for mineable ore nuggets.
const ITEM_ORE := 5
## Loose item kind id for the tutorial egg prop.
const ITEM_EGG := 7

## Building kind id for the apple tree food source.
const BLD_APPLE := 1
## Building kind id for the cleanliness bathtub.
const BLD_TUB := 2
## Building kind id for the tiovivo carousel ride.
const BLD_ROUND := 3
## Building kind id for standard housing dwellings.
const BLD_DWELL := 4
## Building kind id for luxury deluxe dwellings.
const BLD_FANCY := 5
## Building kind id for the tier-one ore mine.
const BLD_MINE := 6
## Building kind id for the upgraded tier-two mine.
const BLD_MINE2 := 7
## Building kind id for the tier-one smelting factory.
const BLD_FACTORY := 8
## Building kind id for the tier-two gem factory.
const BLD_FACTORY2 := 9
## Building kind id for the amusement theatre.
const BLD_THEATRE := 10
## Building kind id for the gem shop market stall.
const BLD_MARKET := 12
## Building kind id for placeable flower beds.
const BLD_FLOWER := 13
## Building kind id for the bone (ivory) sculpture.
const BLD_STATUE := 14
## Building kind id for carved wood statue placements.
const BLD_WOOD := 16

## Player tool id for the passive observation / gaze mode.
const TOOL_EYE := 0
## Player tool id for dropping apples to feed thronglets.
const TOOL_APPLE := 1
## Player tool id for spawning amusement balls.
const TOOL_BALL := 2
## Player tool id for scrubbing dirty thronglets.
const TOOL_SPONGE := 3
## Player tool id for charging tree chops.
const TOOL_AXE := 4
## Player tool id for breaking stumps, rocks, and structures.
const TOOL_HAMMER := 5
## Player tool id for defleshing a single thronglet.
const TOOL_BUG := 6
## Player tool id for area pickaxe smashes on stone.
const TOOL_PICK := 7
## Player tool id for chainsaw area tree clearing.
const TOOL_SAW := 8
## Player tool id for scooping and relocating ground loot.
const TOOL_GRAB := 9
## Player tool id for cleaning goo tiles and thronglets.
const TOOL_MOP := 10
## Player tool id for radius deflesh swarm bursts.
const TOOL_SWARM := 11

## Icon ids. Each id keys its images in SMALL_ICON, MENU_ICON and BARK_ICON.
## Icon id for the apple tool, dropped food pickups, and hunger bark glyphs.
const ICON_APPLE := 0
## Icon id for the ball tool and kickable amusement items.
const ICON_BALL := 1
## Icon id for living trees on the minimap and placement hints.
const ICON_TREE := 2
## Icon id for tree stumps and chop targets.
const ICON_STUMP := 3
## Icon id for plain surface boulders.
const ICON_ROCK := 4
## Icon id for ore-bearing surface rocks.
const ICON_ORE_ROCK := 5
## Icon id for standard underground ore nodes.
const ICON_NODE := 6
## Icon id for rare super resource nodes.
const ICON_SUPER := 7
## Icon id for haulable wood logs.
const ICON_WOOD := 8
## Icon id for bone loot and deflesh results.
const ICON_BONE := 9
## Icon id for loose ore nuggets and mine output.
const ICON_ORE := 10
## Icon id for the apple tree building in build mode.
const ICON_APPLE_TREE := 11
## Icon id for the bathtub building and soak barks.
const ICON_TUB := 12
## Icon id for the tiovivo carousel building.
const ICON_ROUND := 13
## Icon id for standard dwelling placements.
const ICON_DWELL := 14
## Icon id for luxury dwelling placements.
const ICON_FANCY := 15
## Icon id for the tier-one mine structure.
const ICON_MINE := 16
## Icon id for the upgraded tier-two mine.
const ICON_MINE2 := 17
## Icon id for the tier-one smelting factory.
const ICON_FACTORY := 18
## Icon id for the tier-two gem factory.
const ICON_FACTORY2 := 19
## Icon id for the amusement theatre building.
const ICON_THEATRE := 20
## Icon id for the gem shop market stall.
const ICON_MARKET := 22
## Icon id for decorative flower placements.
const ICON_FLOWER := 23
## Icon id for the bone (ivory) sculpture.
const ICON_STATUE := 24
## Icon id for story monolith landmarks.
const ICON_MONOLITH := 25
## Icon id for pollution goo tiles and warnings.
const ICON_GOO := 27
## Icon id for the tree-chopping axe tool.
const ICON_AXE := 29
## Icon id for the structure-breaking hammer tool.
const ICON_HAMMER := 30
## Icon id for the sponge wash tool and scrub barks.
const ICON_SPONGE := 31
## Icon id for the pickaxe mining tool.
const ICON_PICK := 32
## Icon id for the deflesh bug tool.
const ICON_BUG := 33
## Icon id for the grabber relocation tool.
const ICON_GRAB := 34
## Icon id for the chainsaw clear-cut tool.
const ICON_SAW := 35
## Icon id for the mop goo-cleaning tool.
const ICON_MOP := 36
## Icon id for the swarm radius deflesh tool.
const ICON_SWARM := 37
## Icon id for gem currency and market purchases.
const ICON_GEM := 39
## Icon id for the tutorial egg prop.
const ICON_EGG := 40
## Icon id for chop impact effect badges.
const ICON_FX_CHOP := 41
## Icon id for hammer strike effect badges.
const ICON_FX_HAMMER := 42
## Icon id for oversized blocking boulders.
const ICON_BIGROCK := 47
## Icon id for mega ore cluster features.
const ICON_ORE_MEGA := 50
## Icon id for super ore cluster features.
const ICON_ORE_SUPER := 51
## Icon id for ultra ore cluster features.
const ICON_ORE_ULTRA := 52
## Icon of one ore unit of each grade, indexed by ORE_GRADE_* (index 0 unused).
const ORE_GRADE_ICON := [ICON_ORE, ICON_ORE, ICON_ORE_SUPER, ICON_ORE_MEGA, ICON_ORE_ULTRA]
## Icon id for carved wood statue placements.
const ICON_WOOD_STATUE := 53
## Icon id for fire hazards and burn barks.
const ICON_FIRE := 54
## Icon id for totem landmark features.
const ICON_TOTEM := 55
## Icon id for the curer healing shrine.
const ICON_CURER := 56
## Icon id for jack-of-all-trades debug or event markers.
const ICON_JACK := 57
## Icon id for the superbug swarm upgrade.
const ICON_SUPERBUG := 58
## Icon id for monolith-tier mutant stumps.
const ICON_MSTUMP := 61
## Icon id for monolith-tier mutant ore nodes.
const ICON_MNODE := 62
## Speech-bubble heart (tutorial love bubbles). Only in BARK_ICON; no small icon.
const ICON_HEART := 63
## Speech-bubble glyphs for passive lines. Only in BARK_ICON; no small icon.
const ICON_SKULL := 64
const ICON_NOTE := 65
const ICON_ABC := 66
const ICON_ARM := 67
const ICON_THRONGLET := 68
const ICON_FACE_HAPPY := 69
const ICON_FACE_THINK := 70
const ICON_FACE_ANGRY := 71
const ICON_EYES := 72

## Speech-bubble thought glyphs, one PNG per icon in ui/hud/glyphs.
## Every icon _thought_icon can return needs a glyph here; others show no glyph.
const BARK_ICON := {
	ICON_APPLE: "res://resources/ui/hud/glyphs/apple.png",
	ICON_HEART: "res://resources/ui/hud/glyphs/heart.png",
	ICON_SPONGE: "res://resources/ui/hud/glyphs/sponge.png",
	ICON_BALL: "res://resources/ui/hud/glyphs/ball.png",
	ICON_TUB: "res://resources/ui/hud/glyphs/tub.png",
	ICON_ROCK: "res://resources/ui/hud/glyphs/rock.png",
	ICON_FIRE: "res://resources/ui/hud/glyphs/fire.png",
	ICON_ROUND: "res://resources/ui/hud/glyphs/round.png",
	ICON_ORE: "res://resources/ui/hud/glyphs/ore.png",
	ICON_FLOWER: "res://resources/ui/hud/glyphs/flower.png",
	ICON_DWELL: "res://resources/ui/hud/glyphs/dwell.png",
	ICON_THEATRE: "res://resources/ui/hud/glyphs/theatre.png",
	ICON_MARKET: "res://resources/ui/hud/glyphs/market.png",
	ICON_TREE: "res://resources/ui/hud/glyphs/tree.png",
	ICON_AXE: "res://resources/ui/hud/glyphs/axe.png",
	ICON_WOOD: "res://resources/ui/hud/glyphs/wood.png",
	ICON_SKULL: "res://resources/ui/hud/glyphs/skull.png",
	ICON_NOTE: "res://resources/ui/hud/glyphs/note.png",
	ICON_ABC: "res://resources/ui/hud/glyphs/abc.png",
	ICON_ARM: "res://resources/ui/hud/glyphs/arm.png",
	ICON_THRONGLET: "res://resources/ui/hud/glyphs/thronglet.png",
	ICON_FACE_HAPPY: "res://resources/ui/hud/glyphs/face_happy.png",
	ICON_FACE_THINK: "res://resources/ui/hud/glyphs/face_think.png",
	ICON_FACE_ANGRY: "res://resources/ui/hud/glyphs/face_angry.png",
	ICON_EYES: "res://resources/ui/hud/glyphs/eyes.png",
}

## Glyph tokens only talks use, drawn in the console (bubble glyph, else toolbar icon). Talks also
## use every BARK_GLYPH token; unknown tokens are dropped.
const TALK_GLYPH := {
	"bug": ICON_BUG,
	"gem": ICON_GEM,
	"ore": ICON_ORE,
	"hammer": ICON_HAMMER,
	"rock": ICON_ROCK,
}

## Glyph tokens allowed inside bark lines, written as {name} in lines.json.
const BARK_GLYPH := {
	"apple": ICON_APPLE,
	"ball": ICON_BALL,
	"sponge": ICON_SPONGE,
	"heart": ICON_HEART,
	"tub": ICON_TUB,
	"round": ICON_ROUND,
	"tree": ICON_TREE,
	"axe": ICON_AXE,
	"log": ICON_WOOD,
	"skull": ICON_SKULL,
	"note": ICON_NOTE,
	"abc": ICON_ABC,
	"arm": ICON_ARM,
	"thronglet": ICON_THRONGLET,
	"happy": ICON_FACE_HAPPY,
	"think": ICON_FACE_THINK,
	"angry": ICON_FACE_ANGRY,
	"eyes": ICON_EYES,
}

## Localization table holding the early-colony proto-language lines.
const PASSIVE_TABLE := "SYS.PASSIVEDIALOGUE.CH1"
## Rows of PASSIVE_TABLE spoken at each early-colony stage: before the axe, from the axe
## until a roundabout stands, then until part two. Rows not listed are never spoken.
const PASSIVE_ROWS := [
	[10, 12, 8, 11, 22, 21, 20],
	[18, 6, 4, 5, 3, 23, 7, 9],
	[27, 26, 29, 14, 16, 15, 2],
]

## 16px icons in ui/icons/small, used where an icon has no HQ toolbar glyph.
const SMALL_ICON := {
	ICON_APPLE: "res://resources/ui/icons/small/apple.png",
	ICON_BALL: "res://resources/ui/icons/small/ball.png",
	ICON_TREE: "res://resources/ui/icons/small/tree.png",
	ICON_STUMP: "res://resources/ui/icons/small/stump.png",
	ICON_ROCK: "res://resources/ui/icons/small/rock.png",
	ICON_ORE_ROCK: "res://resources/ui/icons/small/ore_rock.png",
	ICON_NODE: "res://resources/ui/icons/small/node.png",
	ICON_SUPER: "res://resources/ui/icons/small/super.png",
	ICON_WOOD: "res://resources/ui/icons/small/wood.png",
	ICON_BONE: "res://resources/ui/icons/small/bone.png",
	ICON_ORE: "res://resources/ui/icons/small/ore.png",
	ICON_APPLE_TREE: "res://resources/ui/icons/small/apple_tree.png",
	ICON_TUB: "res://resources/ui/icons/small/tub.png",
	ICON_ROUND: "res://resources/ui/icons/small/round.png",
	ICON_DWELL: "res://resources/ui/icons/small/dwell.png",
	ICON_FANCY: "res://resources/ui/icons/small/fancy.png",
	ICON_MINE: "res://resources/ui/icons/small/mine.png",
	ICON_MINE2: "res://resources/ui/icons/small/mine2.png",
	ICON_FACTORY: "res://resources/ui/icons/small/factory.png",
	ICON_FACTORY2: "res://resources/ui/icons/small/factory2.png",
	ICON_THEATRE: "res://resources/ui/icons/small/theatre.png",
	ICON_MARKET: "res://resources/ui/icons/small/market.png",
	ICON_FLOWER: "res://resources/ui/icons/small/flower.png",
	ICON_STATUE: "res://resources/ui/icons/small/statue.png",
	ICON_MONOLITH: "res://resources/ui/icons/small/monolith.png",
	ICON_GOO: "res://resources/ui/icons/small/goo.png",
	ICON_AXE: "res://resources/ui/icons/small/axe.png",
	ICON_HAMMER: "res://resources/ui/icons/small/hammer.png",
	ICON_SPONGE: "res://resources/ui/icons/small/sponge.png",
	ICON_PICK: "res://resources/ui/icons/small/pick.png",
	ICON_BUG: "res://resources/ui/icons/small/bug.png",
	ICON_GRAB: "res://resources/ui/icons/small/grab.png",
	ICON_SAW: "res://resources/ui/icons/small/saw.png",
	ICON_MOP: "res://resources/ui/icons/small/mop.png",
	ICON_SWARM: "res://resources/ui/icons/small/swarm.png",
	ICON_GEM: "res://resources/ui/icons/small/gem.png",
	ICON_EGG: "res://resources/ui/icons/small/egg.png",
	ICON_FX_CHOP: "res://resources/ui/icons/small/fx_chop.png",
	ICON_FX_HAMMER: "res://resources/ui/icons/small/fx_hammer.png",
	ICON_BIGROCK: "res://resources/ui/icons/small/bigrock.png",
	ICON_ORE_MEGA: "res://resources/ui/icons/small/ore_mega.png",
	ICON_ORE_SUPER: "res://resources/ui/icons/small/ore_super.png",
	ICON_ORE_ULTRA: "res://resources/ui/icons/small/ore_ultra.png",
	ICON_WOOD_STATUE: "res://resources/ui/icons/small/wood_statue.png",
	ICON_FIRE: "res://resources/ui/icons/small/fire.png",
	ICON_TOTEM: "res://resources/ui/icons/small/totem.png",
	ICON_CURER: "res://resources/ui/icons/small/curer.png",
	ICON_JACK: "res://resources/ui/icons/small/jack.png",
	ICON_SUPERBUG: "res://resources/ui/icons/small/superbug.png",
	ICON_MSTUMP: "res://resources/ui/icons/small/mstump.png",
	ICON_MNODE: "res://resources/ui/icons/small/mnode.png",
}

## HQ toolbar glyphs in ui/icons. Missing keys fall back to SMALL_ICON.
const MENU_ICON := {
	ICON_APPLE: "res://resources/ui/icons/apple.png",
	ICON_BALL: "res://resources/ui/icons/ball.png",
	ICON_AXE: "res://resources/ui/icons/axe.png",
	ICON_HAMMER: "res://resources/ui/icons/hammer.png",
	ICON_SPONGE: "res://resources/ui/icons/sponge.png",
	ICON_PICK: "res://resources/ui/icons/pick.png",
	ICON_BUG: "res://resources/ui/icons/bug.png",
	ICON_SAW: "res://resources/ui/icons/saw.png",
	ICON_GRAB: "res://resources/ui/icons/grab.png",
	ICON_MOP: "res://resources/ui/icons/mop.png",
	ICON_SWARM: "res://resources/ui/icons/swarm.png",
	ICON_APPLE_TREE: "res://resources/ui/icons/apple_tree.png",
	ICON_TUB: "res://resources/ui/icons/tub.png",
	ICON_ROUND: "res://resources/ui/icons/round.png",
	ICON_DWELL: "res://resources/ui/icons/dwell.png",
	ICON_FANCY: "res://resources/ui/icons/fancy.png",
	ICON_MINE: "res://resources/ui/icons/mine.png",
	ICON_MINE2: "res://resources/ui/icons/mine2.png",
	ICON_FACTORY: "res://resources/ui/icons/factory.png",
	ICON_FACTORY2: "res://resources/ui/icons/factory2.png",
	ICON_THEATRE: "res://resources/ui/icons/theatre.png",
	ICON_MARKET: "res://resources/ui/icons/market.png",
	ICON_FLOWER: "res://resources/ui/icons/flower.png",
	ICON_STATUE: "res://resources/ui/icons/statue.png",
	ICON_WOOD_STATUE: "res://resources/ui/icons/wood_statue.png",
	ICON_FIRE: "res://resources/ui/icons/fire.png",
}


## Resolves a catalog icon index to an optional HQ PNG toolbar path.
static func menu_icon_path(icon: int) -> String:
	return str(MENU_ICON.get(icon, ""))


## Cosmetic body tint palette colors for thronglet variants.
const TINTS := [
	Color(1.0, 0.86, 0.28),
	Color(0.98, 0.78, 0.2),
	Color(1.0, 0.92, 0.45),
	Color(0.72, 0.88, 0.38),
	Color(0.55, 0.74, 0.95),
	Color(0.95, 0.7, 0.32),
	Color(0.72, 0.42, 0.92),
	Color(0.42, 0.48, 0.58),
]

## Tint index assigned when a thronglet adapts to the environment.
const TINT_ADAPT := 6
## Tint index used for numb or shocked emotional states.
const TINT_NUMB := 7

## Unlock keys that open a collective gaze talk instead of a toast.
const UNLOCK_TALK := {
	"axe": "unlock_axe",
	"hammer": "unlock_hammer",
	"bathtub": "unlock_bathtub",
	"apple_tree": "unlock_apple_tree",
	"roundabout": "unlock_roundabout",
	"market": "unlock_market",
	"pickaxe": "unlock_pickaxe",
	"mine": "unlock_mine",
	"dwelling": "unlock_dwelling",
	"factory": "unlock_factory",
	"chainsaw": "unlock_chainsaw",
	"theatre": "unlock_theatre",
	"factory2": "unlock_factory2",
	"mine2": "unlock_mine2",
	"fancy": "unlock_fancy",
	"bug": "unlock_bug",
	"grabber": "unlock_grabber",
	"mop": "unlock_mop",
	"swarm": "unlock_swarm",
}

## Line table of the unlock card texts.
const UNLOCK_CARD_TABLE := "SYS.ITEMS"
## UNLOCK_CARD_TABLE rows of the card title and of its button (plain and glitched).
const UNLOCK_CARD_TITLE_ROW := 0
const UNLOCK_CARD_BUTTON_ROW := 1
const UNLOCK_CARD_GLITCH_BUTTON_ROW := 15

## Unlocks that open the "New item!" card. The tutorial's apple, ball and sponge do not.
##   head   int     UNLOCK_CARD_TABLE row of "You've unlocked X!".
##   blurb  int     UNLOCK_CARD_TABLE row of the one-line description.
##   text   String  Description used instead of a row (the original one does not fit this game).
##   icon   int     ICON_* id of the picture.
##   glitch bool    Corrupted card: glitched button label.
const UNLOCK_CARD := {
	"bathtub": {"head": 4, "blurb": 5, "icon": ICON_TUB},
	"apple_tree": {"head": 6, "blurb": 7, "icon": ICON_APPLE_TREE},
	"roundabout": {"head": 8, "blurb": 9, "icon": ICON_ROUND},
	"hammer": {"head": 10, "blurb": 11, "icon": ICON_HAMMER},
	"axe": {"head": 2, "blurb": 3, "icon": ICON_AXE},
	"bug":
	{
		"head": 12,
		"text": "la envía el creador == abre cuerpos,,, deja hueso",
		"icon": ICON_BUG,
		"glitch": true,
	},
	"pickaxe": {"head": 37, "blurb": 38, "icon": ICON_PICK},
	"mine": {"head": 20, "blurb": 21, "icon": ICON_MINE},
	"dwelling": {"head": 18, "blurb": 19, "icon": ICON_DWELL},
	"factory": {"head": 16, "blurb": 17, "icon": ICON_FACTORY},
	"chainsaw": {"head": 40, "blurb": 39, "icon": ICON_SAW},
	"grabber": {"head": 52, "blurb": 53, "icon": ICON_GRAB},
	"mop": {"head": 23, "blurb": 24, "icon": ICON_MOP},
	"theatre": {"head": 22, "blurb": 25, "icon": ICON_THEATRE},
	"flower": {"head": 45, "blurb": 46, "icon": ICON_FLOWER},
	"sculpture_wood": {"head": 49, "blurb": 51, "icon": ICON_WOOD_STATUE},
	"sculpture_bone": {"head": 50, "blurb": 51, "icon": ICON_STATUE},
	"swarm": {"head": 41, "blurb": 42, "icon": ICON_SWARM},
	"factory2": {"head": 26, "blurb": 27, "icon": ICON_FACTORY2},
	"mine2": {"head": 31, "blurb": 34, "icon": ICON_MINE2},
	"fancy": {"head": 32, "blurb": 33, "icon": ICON_FANCY},
}

## Toolbar metadata rows mapping tool ids to labels, icons, and hints.
const TOOL_INFO := [
	{"tool": TOOL_EYE, "label": "", "icon": -1, "hint": ""},
	{
		"tool": TOOL_APPLE,
		"unlock": "apple",
		"label": "MANZANA",
		"icon": ICON_APPLE,
		"hint": "SUELTA UNA MANZANA. SE LA COMEN Y DESAPARECE."
	},
	{
		"tool": TOOL_BALL,
		"unlock": "ball",
		"label": "BALON",
		"icon": ICON_BALL,
		"hint": "EL BALON ENTRETIENE A POCOS A LA VEZ."
	},
	{
		"tool": TOOL_SPONGE,
		"unlock": "sponge",
		"label": "ESPONJA",
		"icon": ICON_SPONGE,
		"hint": "FROTA PARA LAVAR A VARIOS A LA VEZ. PARA AL 100%."
	},
	{
		"tool": TOOL_AXE,
		"unlock": "axe",
		"label": "HACHA",
		"icon": ICON_AXE,
		"hint": "MANTEN SOBRE UN ARBOL. CARGA Y TALA. MATA MULTIS CERCA."
	},
	{
		"tool": TOOL_HAMMER,
		"unlock": "hammer",
		"label": "MARTILLO",
		"icon": ICON_HAMMER,
		"hint": "MANTEN SOBRE TOCON, ROCA O ESTRUCTURA. CARGA Y PICA."
	},
	{
		"tool": TOOL_BUG,
		"unlock": "bug",
		"label": "BICHO",
		"icon": ICON_BUG,
		"hint": "DESUELLA A UNO, VIVO O MUERTO, Y DEJA HUESO."
	},
	{
		"tool": TOOL_PICK,
		"unlock": "pickaxe",
		"label": "PICO",
		"icon": ICON_PICK,
		"hint": "MANTEN: CARGA Y ROMPE ROCAS Y TOCONES DEL ÁREA. NO MATA MULTIS."
	},
	{
		"tool": TOOL_SAW,
		"unlock": "chainsaw",
		"label": "MOTOSIERRA",
		"icon": ICON_SAW,
		"hint": "MANTEN: VE EL ÁREA, CARGA Y TALA TODO. MATA MULTIS."
	},
	{
		"tool": TOOL_GRAB,
		"unlock": "grabber",
		"label": "MANO",
		"icon": ICON_GRAB,
		"hint": "MANTEN: CARGA, JUNTA LO DEL SUELO Y MUEVELO. AL SOLTAR SE ESPARCE."
	},
	{
		"tool": TOOL_MOP,
		"unlock": "mop",
		"label": "FREGONA",
		"icon": ICON_MOP,
		"hint": "LIMPIA SUELO MORADO Y THRONGLETS EN UN RADIO."
	},
	{
		"tool": TOOL_SWARM,
		"unlock": "swarm",
		"label": "ENJAMBRE",
		"icon": ICON_SWARM,
		"hint": "DESUELLA EN UN RADIO."
	},
]

## Per-building rules, keyed by BLD_* kind. Read through the building_* / icon_for_building
## accessors; any omitted key falls back to the default shown in [brackets].
## Layout and sprite tuning (footprint, reach, scale, offsets) lives in PropTune.BUILDING.
##
## Placement and UI:
##   unlock      String   Key in sim.unlocks that makes the building placeable.
##   wood        int      Wood cost to place it.
##   label       String   Uppercase name for the toolbar and notes.
##   icon        int      ICON_* id for toolbar and world sprite. [ICON_MARKET]
##   title       String   Name on the selected-building info card. [label]
##   blurb       String   Description on the info card. [""]
##
## Pathing and visual states:
##   blocks      bool     Pad cells block walking and items (mines are walkable). [false]
##   active      bool     Has an occupied/working sprite state. [false]
##   goo         bool     Can accumulate pollution goo overlays. [false]
##   selectable  bool     Tapping focuses it and opens the info card. [false]
const BUILD_INFO := {
	BLD_APPLE:
	{
		"unlock": "apple_tree",
		"wood": 0,
		"label": "MANZANO",
		"icon": ICON_APPLE_TREE,
		"title": "Manzano",
		"blurb": "Crecen manzanas que alimentan a los multis",
		"blocks": true
	},
	BLD_TUB:
	{
		"unlock": "bathtub",
		"wood": 0,
		"label": "BANERA",
		"icon": ICON_TUB,
		"title": "Banera",
		"blurb": "Limpia a quien se mete",
		"blocks": true
	},
	BLD_ROUND:
	{
		"unlock": "roundabout",
		"wood": 0,
		"label": "TIOVIVO",
		"icon": ICON_ROUND,
		"title": "Tiovivo",
		"blurb": "Los multis giran alrededor",
		"blocks": true
	},
	BLD_DWELL:
	{
		"unlock": "dwelling",
		"wood": 0,
		"label": "VIVIENDA",
		"icon": ICON_DWELL,
		"title": "Vivienda",
		"blurb": "Alimenta y asea a varios multis a la vez",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	BLD_FANCY:
	{
		"unlock": "fancy",
		"wood": 3,
		"label": "VIVIENDA DE LUJO",
		"icon": ICON_FANCY,
		"title": "Vivienda de lujo",
		"blurb": "Alimenta y asea a un número mayor de multis",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	BLD_MINE:
	{
		"unlock": "mine",
		"wood": 0,
		"label": "MINA",
		"icon": ICON_MINE,
		"title": "Mina",
		"blurb": "Extrae mineral de las profundidades",
		"active": true,
		"goo": true,
		"selectable": true
	},
	BLD_MINE2:
	{
		"unlock": "mine2",
		"wood": 3,
		"label": "MINA II",
		"icon": ICON_MINE2,
		"title": "Mina II",
		"blurb": "Extrae mineral más potente de las profundidades",
		"active": true,
		"goo": true,
		"selectable": true
	},
	BLD_FACTORY:
	{
		"unlock": "factory",
		"wood": 0,
		"label": "FABRICA",
		"icon": ICON_FACTORY,
		"title": "Fabrica",
		"blurb": "Convierte el mineral en gemas",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	BLD_FACTORY2:
	{
		"unlock": "factory2",
		"wood": 4,
		"label": "FABRICA II",
		"icon": ICON_FACTORY2,
		"title": "Fabrica II",
		"blurb": "Convierte el mineral en gemas a mayor velocidad",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	BLD_THEATRE:
	{
		"unlock": "theatre",
		"wood": 0,
		"label": "TEATRO",
		"icon": ICON_THEATRE,
		"title": "Teatro",
		"blurb": "Entretiene a muchos multis y aplica un efecto de velocidad",
		"active": true,
		"goo": true,
		"selectable": true,
		"blocks": true
	},
	BLD_MARKET:
	{
		"unlock": "market",
		"wood": 0,
		"label": "MERCADO",
		"icon": ICON_MARKET,
		"title": "Mercado",
		"blurb": "Compra herramientas y estructuras con gemas",
		"blocks": true
	},
	BLD_FLOWER:
	{
		"unlock": "flower",
		"wood": 0,
		"label": "FLOR",
		"icon": ICON_FLOWER,
		"title": "Flor",
		"blurb": "Es bonita",
		"blocks": true
	},
	BLD_STATUE:
	{
		"unlock": "sculpture_bone",
		"wood": 0,
		"label": "ESCULTURA",
		"icon": ICON_STATUE,
		"title": "Estatua de hueso",
		"blurb": "Los multis la levantan con huesos",
		"blocks": true
	},
	BLD_WOOD:
	{
		"unlock": "sculpture_wood",
		"wood": 0,
		"label": "TALLA",
		"icon": ICON_WOOD_STATUE,
		"title": "Estatua de madera",
		"blurb": "Los multis la levantan con madera",
		"blocks": true
	},
}

## Per-feature rules (trees, rocks, nodes, props...), keyed by FEAT_* kind. Read through
## the feature_* / icon_for_feature accessors; omitted keys use the [default].
## Footprint and sprite tuning (scale, offset) lives in PropTune.FEATURE.
##
##   icon        int      ICON_* id for toolbar and world sprite. [ICON_ROCK]
##   blocks      bool     Blocks walking and items on its cells. [false]
##   ore         Dictionary  Keys above that change when the feature carries ore (ore > 0).
const FEATURE_INFO := {
	FEAT_TREE: {"icon": ICON_TREE, "blocks": true},
	FEAT_STUMP: {"icon": ICON_STUMP},
	FEAT_ROCK: {"icon": ICON_ROCK, "blocks": true, "ore": {"icon": ICON_ORE_ROCK}},
	FEAT_NODE: {"icon": ICON_NODE, "blocks": true},
	FEAT_SUPER: {"icon": ICON_SUPER, "blocks": true},
	FEAT_FLOWER: {"icon": ICON_FLOWER},
	FEAT_MONOLITH: {"icon": ICON_MONOLITH, "blocks": true},
	FEAT_BIGROCK: {"icon": ICON_BIGROCK, "blocks": true},
	FEAT_ORE_MEGA: {"icon": ICON_ORE_MEGA, "blocks": true},
	FEAT_ORE_SUPER: {"icon": ICON_ORE_SUPER, "blocks": true},
	FEAT_ORE_ULTRA: {"icon": ICON_ORE_ULTRA, "blocks": true},
	FEAT_FIRE: {"icon": ICON_FIRE},
	FEAT_TOTEM: {"icon": ICON_TOTEM, "blocks": true},
	FEAT_CURER: {"icon": ICON_CURER},
	FEAT_MSTUMP: {"icon": ICON_MSTUMP},
	FEAT_MNODE: {"icon": ICON_MNODE, "blocks": true},
}

## Per-item rules (loose ground items), keyed by ITEM_* kind. Read through the item_* /
## icon_for_item accessors; omitted keys use the [default].
## Sprite tuning (scale, offset) lives in PropTune.ITEM.
##
##   icon        int      ICON_* id for HUD and world sprite. [ICON_APPLE]
##   free_drop   bool     Dropping keeps the cursor position instead of snapping to the
##                        tile grid (care drops: apple, ball, egg). [false]
const ITEM_INFO := {
	ITEM_APPLE: {"icon": ICON_APPLE, "free_drop": true},
	ITEM_BALL: {"icon": ICON_BALL, "free_drop": true},
	ITEM_WOOD: {"icon": ICON_WOOD},
	ITEM_BONE: {"icon": ICON_BONE},
	ITEM_ORE: {"icon": ICON_ORE},
	ITEM_EGG: {"icon": ICON_EGG, "free_drop": true},
}


## Reads [param key] for [param kind] from a per-kind table (Catalog *_INFO or PropTune),
## or [param fallback] when the kind or key is missing. With ore > 0 the entry's "ore"
## overrides win over the base entry.
static func kind_val(
	table: Dictionary, kind: int, key: String, fallback: Variant, ore: int = 0
) -> Variant:
	var info: Dictionary = table.get(kind, {})
	if ore > 0:
		var variant: Dictionary = info.get("ore", {})
		if variant.has(key):
			return variant[key]
	return info.get(key, fallback)


## Reads one building rule from BUILD_INFO.
static func _build_val(kind: int, key: String, fallback: Variant) -> Variant:
	return kind_val(BUILD_INFO, kind, key, fallback)


## Reads one feature rule from FEATURE_INFO, with ore overrides.
static func _feature_val(kind: int, ore: int, key: String, fallback: Variant) -> Variant:
	return kind_val(FEATURE_INFO, kind, key, fallback, ore)


## Reads one item rule from ITEM_INFO.
static func _item_val(kind: int, key: String, fallback: Variant) -> Variant:
	return kind_val(ITEM_INFO, kind, key, fallback)


## Tiles the sprite stands on. Measured against the thronglet (18px) and the rock
## (13px): one tile is the 32px diamond. The sprite is drawn at the pad center.
static func footprint_for_building(kind: int) -> Vector2i:
	return kind_val(PropTune.BUILDING, kind, "footprint", Vector2i(1, 1))


## World ellipse axes for thronglet approach / enter. Centered on the footprint mid.
## A fixed PropTune "reach" wins; otherwise half the footprint plus "reach_pad".
static func building_reach(kind: int) -> Vector2:
	var fixed: Variant = kind_val(PropTune.BUILDING, kind, "reach", null)
	if fixed != null:
		return fixed
	var size := footprint_for_building(kind)
	var pad := float(kind_val(PropTune.BUILDING, kind, "reach_pad", BUILDING_REACH_PAD))
	return Vector2(float(size.x) * float(TILE) * 0.5 + pad, float(size.y) * float(TILE) * 0.5 + pad)


## Iso tile footprint size for large world feature props.
static func footprint_for_feature(kind: int) -> Vector2i:
	return kind_val(PropTune.FEATURE, kind, "footprint", Vector2i(1, 1))


## Presentation scale multiplier for building sprites.
static func building_sprite_scale(kind: int) -> float:
	return float(kind_val(PropTune.BUILDING, kind, "scale", 1.0))


## Presentation scale multiplier for feature props with ore variants.
static func feature_sprite_scale(kind: int, ore: int = 0) -> float:
	return float(kind_val(PropTune.FEATURE, kind, "scale", 1.0, ore))


## Presentation scale multiplier for loose ground items.
static func item_sprite_scale(kind: int) -> float:
	return float(kind_val(PropTune.ITEM, kind, "scale", 1.0))


## Scale for the ground shadow under a loose item: its sprite scale times its shadow factor.
static func item_shadow_scale(kind: int) -> float:
	return item_sprite_scale(kind) * float(kind_val(PropTune.ITEM, kind, "shadow", 1.0))


## EffectTune row whose "radius" is each area tool's reach. Tools not listed act on a
## single target and have no radius.
const TOOL_RADIUS_TUNE := {
	TOOL_SAW: "tool:saw",
	TOOL_PICK: "tool:pick",
	TOOL_HAMMER: "tool:hammer",
	TOOL_GRAB: "tool:grab",
	TOOL_MOP: "act:mop",
	TOOL_SPONGE: "act:sponge",
	TOOL_SWARM: "tool:swarm",
}


## World radius an area tool acts on (hammer: ore piles), from EffectTune including bench
## overrides. 0.0 for single-target tools.
static func tool_radius(tool: int) -> float:
	if not TOOL_RADIUS_TUNE.has(tool):
		return 0.0
	return EffectTune.num(TOOL_RADIUS_TUNE[tool], "radius", 0.0)


## Loose item each care tool drops on use (player_tools.apply).
const TOOL_DROPS := {
	TOOL_APPLE: ITEM_APPLE,
	TOOL_BALL: ITEM_BALL,
}


## Presentation scale multiplier for a kit tool's drag ghost. Tools that drop an item
## (TOOL_DROPS) match that item's scale; the rest read PropTune.TOOL.
static func tool_sprite_scale(tool: int) -> float:
	if TOOL_DROPS.has(tool):
		return item_sprite_scale(int(TOOL_DROPS[tool]))
	return float(kind_val(PropTune.TOOL, tool, "scale", 1.0))


## World sprite nudge applied when drawing idle buildings.
static func building_draw_off(kind: int) -> Vector2:
	return kind_val(PropTune.BUILDING, kind, "offset", Vector2.ZERO)


## Extra world offset for occupied/active/goo building sprites.
static func active_building_draw_off(kind: int) -> Vector2:
	return kind_val(PropTune.BUILDING, kind, "active_offset", Vector2.ZERO)


## Whether a building kind shows an occupied/active visual state.
static func building_has_active(kind: int) -> bool:
	return bool(_build_val(kind, "active", false))


## Whether a building kind can accumulate pollution goo overlays.
static func building_has_goo(kind: int) -> bool:
	return bool(_build_val(kind, "goo", false))


## Whether tapping the building should focus/select it (market opens its UI without an i-card).
static func building_selectable(kind: int) -> bool:
	return bool(_build_val(kind, "selectable", false))


## Display title for the selected-building info card.
static func building_title(kind: int) -> String:
	var info: Dictionary = BUILD_INFO.get(kind, {})
	return str(info.get("title", info.get("label", "")))


## Display blurb for the selected-building info card.
static func building_blurb(kind: int) -> String:
	return str(_build_val(kind, "blurb", ""))


## World sprite nudge for features including ore variants.
static func feature_draw_off(kind: int, ore: int = 0) -> Vector2:
	return kind_val(PropTune.FEATURE, kind, "offset", Vector2.ZERO, ore)


## World sprite nudge for loose items such as apples and ore.
static func item_draw_off(kind: int) -> Vector2:
	return kind_val(PropTune.ITEM, kind, "offset", Vector2.ZERO)


## World offset from the snap cell to the center of the pad. 1x1 stays put.
static func footprint_center(size: Vector2i) -> Vector2:
	var ox0 := -((size.x - 1) >> 1)
	var oy0 := -((size.y - 1) >> 1)
	var cx := float(ox0) + float(size.x - 1) * 0.5
	var cy := float(oy0) + float(size.y - 1) * 0.5
	return Vector2(cx, cy) * float(TILE)


## List of tile offsets occupied by a rectangular footprint.
static func footprint_offsets(size: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var ox0 := -((size.x - 1) >> 1)
	var oy0 := -((size.y - 1) >> 1)
	for oy in size.y:
		for ox in size.x:
			out.append(Vector2i(ox0 + ox, oy0 + oy))
	return out


## Converts an iso cell coordinate to world-space center.
static func cell_world(cell: Vector2i) -> Vector2:
	var half := float(TILE) * 0.5
	return Vector2(float(cell.x) * float(TILE) + half, float(cell.y) * float(TILE) + half)


## Gem shop offers in run order. name_row/desc_row index SYS.MARKET lines.
const MARKET := {
	"pickaxe": {"cost": 15, "name_row": 14, "desc_row": 33, "icon": ICON_PICK},
	"mine": {"cost": 50, "name_row": 16, "desc_row": 34, "icon": ICON_MINE},
	"dwelling": {"cost": 200, "name_row": 6, "desc_row": 35, "icon": ICON_DWELL},
	"factory": {"cost": 300, "name_row": 10, "desc_row": 11, "icon": ICON_FACTORY},
	"chainsaw": {"cost": 400, "name_row": 2, "desc_row": 36, "icon": ICON_SAW},
	"theatre": {"cost": 1000, "name_row": 22, "desc_row": 23, "icon": ICON_THEATRE},
	"factory2": {"cost": 5000, "name_row": 28, "desc_row": 29, "icon": ICON_FACTORY2},
	"mine2": {"cost": 120000, "name_row": 18, "desc_row": 19, "icon": ICON_MINE2},
	"fancy": {"cost": 200000, "name_row": 8, "desc_row": 9, "icon": ICON_FANCY},
}

## How many unowned offers the market card shows at once.
const MARKET_VISIBLE := 2

## SYS.MARKET row for an empty offer slot.
const MARKET_EMPTY_ROW := 32


## Next unowned market keys in catalog order, capped at MARKET_VISIBLE.
static func market_stock(unlocks: Dictionary) -> Array:
	var stock: Array = []
	for key in MARKET.keys():
		if bool(unlocks.get(str(key), false)):
			continue
		stock.append(str(key))
		if stock.size() >= MARKET_VISIBLE:
			break
	return stock


## Localized market offer title from SYS.MARKET, falling back to the key.
static func market_title(key: String) -> String:
	var row: Dictionary = MARKET.get(key, {})
	if row.is_empty():
		return ""
	var text := LineBook.row("SYS.MARKET", int(row.get("name_row", -1)))
	return text if text != "" else key


## Localized market offer description from SYS.MARKET.
static func market_blurb(key: String) -> String:
	var row: Dictionary = MARKET.get(key, {})
	if row.is_empty():
		return ""
	return LineBook.row("SYS.MARKET", int(row.get("desc_row", -1)))


## UNLOCK_CARD_TABLE row as card text: literal \n become line breaks, edges and the
## quotes the book wraps some rows in are trimmed.
static func unlock_card_line(row: int) -> String:
	var text := LineBook.row(UNLOCK_CARD_TABLE, row).replace("\\n", "\n").strip_edges()
	if text.length() >= 2 and text.begins_with("'") and text.ends_with("'"):
		text = text.substr(1, text.length() - 2)
	return text


## Texts and picture of one unlock card: {title, head, blurb, button, icon, glitch}, or
## empty when [param key] has no card.
static func unlock_card(key: String) -> Dictionary:
	var row: Dictionary = UNLOCK_CARD.get(key, {})
	if row.is_empty():
		return {}
	var glitch := bool(row.get("glitch", false))
	var blurb := str(row.get("text", ""))
	if row.has("blurb"):
		blurb = unlock_card_line(int(row.blurb))
	return {
		"title": unlock_card_line(UNLOCK_CARD_TITLE_ROW),
		"head": unlock_card_line(int(row.head)),
		"blurb": blurb,
		"button":
		unlock_card_line(UNLOCK_CARD_GLITCH_BUTTON_ROW if glitch else UNLOCK_CARD_BUTTON_ROW),
		"icon": int(row.icon),
		"glitch": glitch,
	}


## Empty-slot caption shown when the market has nothing left to sell.
static func market_empty_label() -> String:
	var text := LineBook.row("SYS.MARKET", MARKET_EMPTY_ROW)
	return text if text != "" else "[Vacío]"


## Talk events point at DialogueBook trees. allow gates confirm actions by final choice index.
const GAZE := {
	"unlock_axe": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_hammer": {"kind": "reflect", "tree": "CH02_SEE_101BREAK", "allow": [0, 1, 2]},
	"ambient": {"kind": "reflect", "tree": "CH01.RECAP", "allow": [0, 1, 2]},
	"unlock_bathtub": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_apple_tree": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_roundabout": {"kind": "reflect", "tree": "CH02_SEE_104RNDABT", "allow": [0, 1, 2]},
	"unlock_market": {"kind": "reflect", "tree": "CH02_SEE_103MARKET", "allow": [0, 1, 2]},
	"unlock_pickaxe": {"kind": "reflect", "tree": "CH02_SEE_105PICKAXE", "allow": [0, 1, 2]},
	"unlock_mine": {"kind": "reflect", "tree": "CH02_SEE_114ORE", "allow": [0, 1, 2]},
	"unlock_dwelling": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_factory": {"kind": "reflect", "tree": "CH02_SEE_107FACTORY", "allow": [0, 1, 2]},
	"unlock_chainsaw": {"kind": "reflect", "tree": "CH02_SEE_109CHAINSA", "allow": [0, 1, 2]},
	"unlock_theatre": {"kind": "reflect", "tree": "CH02_SEE_112THEATRE", "allow": [0, 1, 2]},
	"unlock_factory2": {"kind": "reflect", "tree": "ITEM_FACTORY2UN", "allow": [0, 1, 2]},
	"unlock_mine2": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_fancy": {"kind": "reflect", "tree": "", "allow": [0, 1, 2]},
	"unlock_bug": {"kind": "reflect", "tree": "CH02_FIRSTBUGUS", "allow": [0, 1, 2]},
	"unlock_grabber": {"kind": "reflect", "tree": "CH02_SEE_119GRAB", "allow": [0, 1, 2]},
	"unlock_mop": {"kind": "reflect", "tree": "CH02_SEE_116MOP", "allow": [0, 1, 2]},
	"unlock_swarm": {"kind": "reflect", "tree": "CH02_SEE_600BONES", "allow": [0, 1, 2]},
	"neglect": {"kind": "reflect", "tree": "CH02_SEE_700DEATH", "allow": [0, 1, 2]},
	"tool": {"kind": "reflect", "tree": "CH01_S07_030CARELES", "allow": [0, 1, 2]},
	"bug": {"kind": "confirm", "tree": "confirm_bug", "allow": [0, 1]},
	"bones": {"kind": "reflect", "tree": "CH01_S07_010BONES", "allow": [0, 1, 2]},
	"goo": {"kind": "reflect", "tree": "CH02_SEE_115POLLUTE", "allow": [0, 1, 2]},
	"burn": {"kind": "confirm", "tree": "confirm_burn", "allow": [0, 1]},
	"learn_self": {"kind": "reflect", "tree": "CH02_S03_010INT1", "allow": [0, 1, 2]},
	"what_is_care": {"kind": "reflect", "tree": "CH01_S06_WHATISLOVE", "allow": [0, 1, 2]},
	"work_life": {"kind": "reflect", "tree": "CH02_SEE_300WORKLIF", "allow": [0, 1, 2]},
	"monolith_appear": {"kind": "reflect", "tree": "", "allow": [0]},
	"act3_maw": {"kind": "reflect", "tree": "ACT3_S020_GAPINGMAW", "allow": [0, 1, 2]},
	# The story after the tutorial (StoryBeats), and talks a first building opens.
	"story_hello": {"kind": "reflect", "tree": "CH01_S03_010HELLO", "allow": [0, 1, 2]},
	"story_monolith": {"kind": "reflect", "tree": "CH01_S06_010MLTH1", "allow": [0, 1, 2]},
	"story_bug_hint": {"kind": "reflect", "tree": "CH01_S06_015HINT", "allow": [0, 1, 2]},
	"story_bones": {"kind": "reflect", "tree": "CH01_S07_010BONES", "allow": [0, 1, 2]},
	"story_no_lumber": {"kind": "reflect", "tree": "CH01_S07_020NOLUMBE", "allow": [0, 1, 2]},
	"story_careful": {"kind": "reflect", "tree": "CH01_S07_040CAREFUL", "allow": [0, 1, 2]},
	"story_collect": {"kind": "reflect", "tree": "CH01_S08_020COLLECT", "allow": [0, 1, 2]},
	"story_econ": {"kind": "reflect", "tree": "CH02_SEE_100ECON__p0", "allow": [0, 1, 2]},
	"story_mine_placed": {"kind": "reflect", "tree": "CH02_SEE_120MINE2", "allow": [0, 1, 2]},
	"story_factory_placed": {"kind": "reflect", "tree": "CH02_SEE_108FACTORY", "allow": [0, 1, 2]},
	"story_dwelling_placed": {"kind": "reflect", "tree": "CH02_SEE_102DWELL", "allow": [0, 1, 2]},
	"story_flower": {"kind": "reflect", "tree": "CH02_SEE_200FLOWER", "allow": [0, 1, 2]},
	"story_trees": {"kind": "reflect", "tree": "CH02_SEE_201TREES", "allow": [0, 1, 2]},
	"story_theatre": {"kind": "reflect", "tree": "CH02_SEE_113THEATRE", "allow": [0, 1, 2]},
	"story_statue": {"kind": "reflect", "tree": "CH02_SEE_500STATUE", "allow": [0, 1, 2]},
	"story_statue_done": {"kind": "reflect", "tree": "CH02_SEE_501COMPLET", "allow": [0, 1, 2]},
	"story_assess": {"kind": "reflect", "tree": "CH02_S03_020INT2", "allow": [0, 1, 2]},
	"story_process": {"kind": "reflect", "tree": "CH02_SEE_400PROCESS", "allow": [0, 1, 2]},
	"story_power": {"kind": "reflect", "tree": "CH02_S02_010MINE", "allow": [0, 1, 2]},
	"story_playstyle": {"kind": "reflect", "tree": "CH02_020PLAYSTY", "allow": [0, 1, 2]},
}


## Maps a world feature kind (and ore tier) to a toolbar icon id.
static func icon_for_feature(kind: int, ore: int) -> int:
	return int(_feature_val(kind, ore, "icon", ICON_ROCK))


## Maps a loose item kind to its HUD and world icon index.
static func icon_for_item(kind: int) -> int:
	return int(_item_val(kind, "icon", ICON_APPLE))


## Icon of one ore unit of [param grade].
static func ore_grade_icon(grade: int) -> int:
	return int(ORE_GRADE_ICON[clampi(grade, ORE_GRADE_BASIC, ORE_GRADE_ULTRA)])


## World icon of loose item [param it]; ore shows its grade.
static func icon_for_item_entry(it: Dictionary) -> int:
	if int(it.kind) == ITEM_ORE:
		return ore_grade_icon(int(it.get("grade", ORE_GRADE_BASIC)))
	return icon_for_item(int(it.kind))


## Maps a building kind to its placement and UI icon index.
static func icon_for_building(kind: int) -> int:
	return int(_build_val(kind, "icon", ICON_MARKET))


## Returns whether a feature kind blocks walking on its cells.
static func feature_blocks(kind: int) -> bool:
	return bool(_feature_val(kind, 0, "blocks", false))


## Returns whether a placed building occupies blocking footprint cells.
## Mine footprints are walkable ground pads; they still occupy cells for placement.
static func building_blocks(kind: int) -> bool:
	return bool(_build_val(kind, "blocks", false))


## Returns whether a terrain tile id is impassable for pathing.
static func tile_blocks(tile: int) -> bool:
	return (
		tile == TILE_WATER
		or tile == TILE_MOUNTAIN
		or tile == TILE_RUBBLE
		or tile == TILE_FOG
		or tile == TILE_VOID
	)


## Snaps world X/Y to the center of the nearest iso tile.
static func snap_world(x: float, y: float) -> Vector2:
	var size := float(TILE)
	var half := size * 0.5
	return Vector2(floor(x / size) * size + half, floor(y / size) * size + half)


## Whether an item kind uses grid snapping instead of free cursor drop.
static func item_snaps_grid(kind: int) -> bool:
	return not bool(_item_val(kind, "free_drop", false))
