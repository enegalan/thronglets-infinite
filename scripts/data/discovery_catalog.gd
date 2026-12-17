class_name DiscoveryCatalog

## What the colony can learn from the player. Each entry is one row of [constant TABLE]
## and is learned at most once per run. Dialogue choices name an entry with a "learn"
## key; world events and milestones call SimDiscoveries.learn with the entry id.

## Localization table holding every discovery line.
const TABLE := "SYS.EMAUGS"

## Window tints, as the reference shows them: red when a thronglet dies, cyan for a
## counted milestone, yellow for what the player said or did.
const TINT_HARM := "harm"
const TINT_COUNT := "count"
const TINT_PLAIN := "plain"

## Deaths, colony size and chopped trees that teach a milestone discovery.
const DEATHS_MANY := 50
const POPULATION_MANY := 200
const TREES_CHOPPED_MANY := 40
## Apples and balls dropped, hammer swings and decorations placed that teach the
## player's taste. The reference shows the lines but not the counts; these are ours.
const APPLES_MANY := 50
const BALLS_MANY := 25
const HAMMER_MANY := 80
const DECORATIONS_MANY := 10
## Polluted buildings standing at once that teach the pollution line.
const POLLUTED_MANY := 5
## Share of the open ground in revealed chunks covered by buildings that teaches
## expansion.
const LAND_BUILT_SHARE := 0.4
## Trees chopped and ore rocks broken, as a share of those plus the ones still
## standing, that teaches exploiting the land; and the least taken before it counts.
const LAND_TAKEN_SHARE := 0.8
const LAND_TAKEN_MIN := 30
## Washes and defleshed dirty or dead thronglets that teach their lines.
const WASHES_MANY := 20
const DIRTY_KILLS_MANY := 10
## Seconds a talk choice waits on screen before the answer counts as hesitating.
const HESITATE_T := 25.0

## Player acts counted by SimDiscoveries.count: key -> {"id": entry, "at": count}.
const COUNTED := {
	"apples": {"id": "likes_apples", "at": APPLES_MANY},
	"balls": {"id": "likes_balls", "at": BALLS_MANY},
	"hammer": {"id": "likes_hammer", "at": HAMMER_MANY},
	"decorations": {"id": "decorations_many", "at": DECORATIONS_MANY},
	"washes": {"id": "env_repair", "at": WASHES_MANY},
	"dirty_kills": {"id": "dirty_kills", "at": DIRTY_KILLS_MANY},
}

## Death discoveries; learning all of them teaches "all_deaths".
const DEATH_IDS: Array[String] = ["starve", "void", "rock_kill", "axe_kill", "deflesh"]
## Deaths by a player tool; the first one also teaches "tools_deadly".
const TOOL_KILL_IDS: Array[String] = ["rock_kill", "axe_kill", "deflesh"]

## Value codes the reference types in its aug burst before a discovery.
const AUG_CODES: Array[String] = ["VOL", "EFF", "CAR", "INQ", "PRO", "CRE"]

## id -> {"row": TABLE row, "tint": TINT_*, "aug": one of AUG_CODES}.
const ENTRIES := {
	# A thronglet dies, by cause.
	"starve": {"row": 247, "tint": TINT_HARM, "aug": "VOL"},
	"void": {"row": 250, "tint": TINT_HARM, "aug": "VOL"},
	"rock_kill": {"row": 232, "tint": TINT_HARM, "aug": "VOL"},
	"axe_kill": {"row": 226, "tint": TINT_HARM, "aug": "VOL"},
	"deflesh": {"row": 235, "tint": TINT_HARM, "aug": "VOL"},
	"pollution_death": {"row": 520, "tint": TINT_HARM, "aug": "VOL"},
	"all_deaths": {"row": 198, "tint": TINT_HARM, "aug": "VOL"},
	"trapped": {"row": 432, "tint": TINT_PLAIN, "aug": "VOL"},
	"tools_deadly": {"row": 496, "tint": TINT_HARM, "aug": "VOL"},
	"dirty_kills": {"row": 307, "tint": TINT_HARM, "aug": "VOL"},
	# Milestones.
	"deaths_many": {"row": 6, "tint": TINT_COUNT, "aug": "INQ"},
	"population_many": {"row": 32, "tint": TINT_COUNT, "aug": "INQ"},
	"trees_chopped_many": {"row": 220, "tint": TINT_COUNT, "aug": "INQ"},
	"rubbish_void": {"row": 51, "tint": TINT_PLAIN, "aug": "INQ"},
	"polluted_many": {"row": 11, "tint": TINT_COUNT, "aug": "EFF"},
	"expansion": {"row": 14, "tint": TINT_COUNT, "aug": "PRO"},
	"land_exploited": {"row": 436, "tint": TINT_COUNT, "aug": "PRO"},
	"rocks_yield": {"row": 440, "tint": TINT_COUNT, "aug": "PRO"},
	"env_repair": {"row": 468, "tint": TINT_PLAIN, "aug": "CAR"},
	# How the player answers.
	"changes_course": {"row": 5, "tint": TINT_PLAIN, "aug": "INQ"},
	"unsure": {"row": 1, "tint": TINT_PLAIN, "aug": "INQ"},
	# Player taste, counted.
	"likes_apples": {"row": 7, "tint": TINT_PLAIN, "aug": "CAR"},
	"likes_balls": {"row": 9, "tint": TINT_PLAIN, "aug": "CRE"},
	"likes_hammer": {"row": 319, "tint": TINT_PLAIN, "aug": "PRO"},
	"decorations_many": {"row": 202, "tint": TINT_PLAIN, "aug": "CRE"},
	# A finished sculpture, by its material.
	"wood_elegant": {"row": 38, "tint": TINT_PLAIN, "aug": "CRE"},
	"sculpt_ivory": {"row": 39, "tint": TINT_PLAIN, "aug": "VOL"},
	# Dialogue choices.
	"love_makes_love": {"row": 391, "tint": TINT_PLAIN, "aug": "CRE"},
	"love_transaction": {"row": 396, "tint": TINT_PLAIN, "aug": "EFF"},
	"people_are_love": {"row": 388, "tint": TINT_PLAIN, "aug": "CRE"},
	"care_always": {"row": 19, "tint": TINT_PLAIN, "aug": "CAR"},
	"life_precious": {"row": 2, "tint": TINT_PLAIN, "aug": "CAR"},
	"progress_priority": {"row": 3, "tint": TINT_PLAIN, "aug": "PRO"},
	"life_expendable": {"row": 31, "tint": TINT_PLAIN, "aug": "EFF"},
	"death_remembered": {"row": 283, "tint": TINT_PLAIN, "aug": "CAR"},
	"death_complicated": {"row": 289, "tint": TINT_PLAIN, "aug": "INQ"},
	"rest_is_weak": {"row": 36, "tint": TINT_PLAIN, "aug": "EFF"},
	"health_first": {"row": 280, "tint": TINT_PLAIN, "aug": "CAR"},
	"player_curious": {"row": 199, "tint": TINT_PLAIN, "aug": "CRE"},
	"player_rude": {"row": 200, "tint": TINT_PLAIN, "aug": "VOL"},
	"churn_corpses": {"row": 37, "tint": TINT_PLAIN, "aug": "EFF"},
	"work_balance": {"row": 488, "tint": TINT_PLAIN, "aug": "CAR"},
	"trees_beautiful": {"row": 50, "tint": TINT_PLAIN, "aug": "CRE"},
	"strange_journey": {"row": 222, "tint": TINT_PLAIN, "aug": "INQ"},
}


## The discovery line for [param id], with {name} and glyph tokens still in it.
static func line(id: String) -> String:
	var entry: Dictionary = ENTRIES.get(id, {})
	if entry.is_empty():
		return ""
	return LineBook.row(TABLE, int(entry.row))


## The aug burst code for [param id].
static func aug(id: String) -> String:
	return str(ENTRIES.get(id, {}).get("aug", AUG_CODES[0]))


## The window tint for [param id].
static func tint(id: String) -> String:
	return str(ENTRIES.get(id, {}).get("tint", TINT_PLAIN))
