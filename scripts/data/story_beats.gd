class_name StoryBeats

## The story after the tutorial: the talks of the early colony and of part two, in the
## order the reference plays them. SimStory walks the list one beat at a time.
##
## Each beat:
## - "id": name of the beat, kept in the save.
## - "event": the Catalog.GAZE talk it opens, or "" when the beat only waits and acts.
## - "when": what the game must reach before it opens (SimStory._met), with "n" or "kind".
## - "wait": seconds of play after the previous beat before it may open.
## - "nags": reminder talks [{"event", "t"}] opened while the beat waits, "t" seconds in.
## - "skip": seconds of waiting after which the beat passes without its talk.
## - "then": what happens once its talk is answered (SimStory._act).
## - "goal": the goal banner [table, row] while the beat waits.

## Peak population that opens the first talk after the tutorial.
const HELLO_PEAK := 8
## Peak population (and living thronglets) for the talk about care and love.
const CARE_PEAK := 12
const CARE_LIVING := 3
## Peak population for the talk that ends the early colony and opens part two.
const COLLECT_PEAK := 40
## Trees chopped before the colony notices how much the land has changed.
const FLOWER_TREES := 40

## Seconds a reminder waits after the beat starts waiting, and between reminders.
const NAG_T := 150.0
## Seconds after which a beat the player can refuse (the bug, the statue) passes.
const SKIP_T := 600.0
## Seconds between the talks of part two that only need time to pass.
const PACE_T := 180.0

const BEATS := [
	# Early colony.
	{"id": "hello", "event": "story_hello", "when": "peak", "n": HELLO_PEAK, "wait": 20.0},
	{"id": "care", "event": "what_is_care", "when": "care"},
	{"id": "monolith", "event": "story_monolith", "when": "monolith", "n": 1},
	{
		"id": "bug",
		"event": "",
		"when": "unlocked",
		"kind": "bug",
		"nags": [{"event": "story_bug_hint", "t": NAG_T}],
		"goal": ["GOALS.ACT1", 7],
	},
	{
		"id": "bones",
		"event": "story_bones",
		"when": "noted",
		"kind": "bug",
		"nags":
		[
			{"event": "story_no_lumber", "t": NAG_T},
			{"event": "story_careful", "t": NAG_T * 2.0},
		],
		"skip": NAG_T * 3.0,
		"goal": ["GOALS.ACT1", 8],
	},
	{
		"id": "collect",
		"event": "story_collect",
		"when": "peak",
		"n": COLLECT_PEAK,
		"wait": 60.0,
		"then": "part_two",
	},
	# Part two.
	{"id": "econ", "event": "story_econ", "when": "part_two"},
	{"id": "market", "event": "unlock_market", "when": "part_two"},
	{
		"id": "questions",
		"event": "learn_self",
		"when": "built",
		"kind": Catalog.BLD_FACTORY,
		"wait": 30.0,
		"goal": ["GOALS.ACT2", 0],
	},
	{
		"id": "flower",
		"event": "story_flower",
		"when": "trees",
		"n": FLOWER_TREES,
		"wait": PACE_T,
		"then": "grant_flower",
	},
	{
		"id": "trees",
		"event": "story_trees",
		"when": "noted",
		"kind": "decoration",
		"skip": SKIP_T,
	},
	{
		"id": "statue",
		"event": "story_statue",
		"when": "time",
		"wait": 60.0,
		"then": "grant_sculpture"
	},
	{
		"id": "statue_done",
		"event": "story_statue_done",
		"when": "built",
		"kind": Catalog.BLD_STATUE,
		"skip": SKIP_T,
	},
	{"id": "assess", "event": "story_assess", "when": "time", "wait": PACE_T},
	{"id": "process", "event": "story_process", "when": "corpse", "wait": 60.0},
	{"id": "power", "event": "story_power", "when": "time", "wait": PACE_T},
	{"id": "playstyle", "event": "story_playstyle", "when": "time", "wait": PACE_T},
]


## Index of the beat named [param id], or -1.
static func index_of(id: String) -> int:
	for i in BEATS.size():
		if str(BEATS[i].id) == id:
			return i
	return -1
