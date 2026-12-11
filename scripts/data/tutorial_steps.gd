class_name TutorialSteps
extends Object

## Guided introduction steps in play order (issue #4).
## Keys per step:
## - id: unique step id, saved in the game file.
## - wait: "tap" (the player taps the wood sign or frame) or the sim event that ends the step.
## - line: optional [LineBook table, row] shown on the wood sign.
## - frame: true while the wood frame is shown.
## - subject: what the wood frame looks at: "egg" or "first" (the first thronglet).
## - hud: true shows the HUD (population, goal, kit) while the step runs. Without it the
##   HUD is hidden when the step has a frame or a line, and shown otherwise.
const STEPS := [
	{"id": "egg", "wait": "egg_hatched", "frame": true, "subject": "egg"},
	{
		"id": "intro_creature",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 0],
		"frame": true,
		"subject": "first",
	},
	{
		"id": "intro_help",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 1],
		"frame": true,
		"subject": "first",
	},
	{
		"id": "intro_needs",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 3],
		"frame": true,
		"subject": "first",
	},
]


## Index of step [param id], or -1 when unknown.
static func index_of(id: String) -> int:
	for i in STEPS.size():
		if str(STEPS[i].id) == id:
			return i
	return -1
