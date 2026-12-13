class_name TutorialSteps
extends Object

## Guided introduction steps in play order.
## Keys per step:
## - id: unique step id, saved in the game file.
## - wait: "tap" (the player taps the wood sign or frame), "bubble" (any tap once the
##   subject's speech bubble is open) or the sim event that ends the step. Framed signs
##   that share a scene advance on tap; the last step before a different scene dismisses
##   the sign/bubble on tap and only then advances once that scene reaches its last beat.
## - line: optional [LineBook table, row] shown on the wood sign.
## - frame: true while the wood frame is shown.
## - subject: what the wood frame looks at: "egg" or "first" (the first thronglet).
## - bubble: Catalog icon shown in a tappable speech bubble over the subject.
## - scene: ThrongCinematics sequence the subject plays while the step runs. A step with
##   the same scene as the one before keeps it playing. Scene beats own locomotion for
##   matching who (optional beat "move"); the subject does not wander during the scene.
## - still: true keeps the subject in place; "all" keeps every thronglet in place.
## - wait "living" ends the step when the colony has "count" living thronglets.
## - glitch: seconds of screen glitch started when the step begins.
## - wait "pen_open" ends when a gate rock leaves its slot; "escaped" when a thronglet is
##   out of the clearing (TutorialPen).
## - goal_row: [LineBook table, row] goal banner text during the step.
## - camera: "gate" pans the camera to the clearing's rock gate when the step starts.
## - bursts: seconds into the step at which a short screen glitch plays.
## - hand "pinch": the hand pinches a gate rock.
## - kit_shown: false hides the kit button and tray while the HUD shows.
## - wait "time" ends the step after "time" seconds.
## - unlock: kit unlock key granted when the step starts; it gets a "!" badge until used.
## - kit: true opens the kit when the HUD comes back for the step.
## - hand: tutorial hand. "drag" (drag the step's unlock item and release it beside the
##   subject) and "scrub" (drag it onto the subject and scrub) point at the kit button
##   while the kit is closed; "tap" points at the subject and taps it.
## - low: subject need ("fed", "amused" or "clean") dropped below the seek threshold when
##   the step starts, so the thronglet wants the item.
## - goal: true shows the goal banner during the step (it always shows once the tutorial
##   is over).
## - refocus: true moves the wood frame onto the subject when the step starts.
## - panel: [LineBook table, row] question of the Yes/No panel; the step waits "accepted".
## - hud: true shows the HUD (population, goal, kit) while the step runs. Without it the
##   HUD is hidden when the step has a frame or a line, and shown otherwise.
const STEPS := [
	{"id": "egg", "wait": "egg_hatched", "frame": true, "subject": "egg"},
	{
		"id": "intro_creature",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 0],
		"scene": "tutorial_idle",
		"frame": true,
		"subject": "first",
	},
	{
		"id": "intro_help",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 1],
		"scene": "tutorial_idle",
		"frame": true,
		"subject": "first",
	},
	{
		"id": "intro_needs",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 3],
		"scene": "tutorial_idle",
		"frame": true,
		"subject": "first",
	},
	{
		"id": "ask_love",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_HEART,
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "whats_that",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 4],
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "ask_food",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_APPLE,
		"scene": "tutorial_sad",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "looks_hungry",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 2],
		"scene": "tutorial_sad",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## only the apple in the kit; the thronglet eats the dropped apple.
	{
		"id": "feed",
		"wait": "ate",
		"unlock": "apple",
		"hand": "drag",
		"low": "fed",
		"subject": "first",
	},
	## The thronglet idles a few seconds before the ball scene.
	{"id": "fed", "wait": "time", "time": 4.0, "subject": "first"},
	{
		"id": "ask_play",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_BALL,
		"scene": "tutorial_ask_play",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "wants_play",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 22],
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## The kit opens with the apple and the new ball; the thronglet kicks the ball.
	{
		"id": "play",
		"wait": "kicked",
		"unlock": "ball",
		"hand": "drag",
		"kit": true,
		"low": "amused",
		"subject": "first",
	},
	## It keeps playing for a while before the sponge scene.
	{"id": "played", "wait": "time", "time": 12.0, "subject": "first"},
	{
		"id": "ask_clean",
		"refocus": true,
		"wait": "bubble",
		"bubble": Catalog.ICON_SPONGE,
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	{
		"id": "needs_clean",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 15],
		"scene": "tutorial_ask",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## The kit opens with the new sponge; the player scrubs the thronglet clean.
	{
		"id": "clean",
		"wait": "scrubbed",
		"unlock": "sponge",
		"hand": "scrub",
		"kit": true,
		"low": "clean",
		"still": true,
		"subject": "first",
	},
	{"id": "cleaned", "wait": "time", "time": 1.0, "subject": "first"},
	## Happy, eyes closed, with a heart bubble and no text.
	{
		"id": "happy",
		"refocus": true,
		"wait": "time",
		"time": 5.0,
		"bubble": Catalog.ICON_HEART,
		"scene": "tutorial_happy",
		"still": true,
		"frame": true,
		"subject": "first",
	},
	## Signs at the bottom of the screen, without frame and with the HUD hidden.
	{"id": "needs_info", "wait": "tap", "line": ["SYS.MESSAGES", 63], "subject": "first"},
	{"id": "try_tap", "wait": "tap", "line": ["SYS.MESSAGES", 64], "subject": "first"},
	## The hand taps the thronglet until the player does.
	{"id": "tap_subject", "wait": "tapped", "hand": "tap", "subject": "first"},
	## The needs card shows for about 3 s; then the goal comes in.
	{"id": "needs_seen", "wait": "time", "time": 3.2, "subject": "first"},
	## Free play with the goal until the first mitosis starts charging.
	{"id": "care", "wait": "charging", "hud": true, "goal": true, "subject": "first"},
	## The frame grows on the thronglet while it charges, then the cyan burst.
	{"id": "mitosis", "wait": "split", "frame": true, "refocus": true, "subject": "first"},
	{
		"id": "oh_look",
		"still": "all",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 7],
		"frame": true,
		"subject": "first",
	},
	{
		"id": "became_two",
		"still": "all",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 8],
		"frame": true,
		"subject": "first",
	},
	{
		"id": "reproduce",
		"still": "all",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 42],
		"frame": true,
		"subject": "first",
	},
	## The accountability panel slides down; it ends on Yes and saves the game.
	{
		"id": "accept",
		"wait": "accepted",
		"panel": ["SYS.MESSAGES", 45],
		"hud": false,
		"subject": "first",
	},
	## Free play; later mitoses are normal until there are four thronglets.
	{
		"id": "grow",
		"goal_row": ["GOALS.ACT1", 3],
		"wait": "living",
		"count": 4,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	## Signs without the frame, the HUD hidden.
	{
		"id": "now_four",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 50],
		"hud": false,
		"subject": "first",
	},
	{
		"id": "learn",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 46],
		"hud": false,
		"subject": "first",
	},
	{
		"id": "and_you",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 37],
		"hud": false,
		"subject": "first",
	},
	## Free play, then two short glitches.
	{
		"id": "calm",
		"goal_row": ["GOALS.ACT1", 3],
		"wait": "time",
		"time": 9.0,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	{
		"id": "glitch_one",
		"goal_row": ["GOALS.ACT1", 3],
		"wait": "time",
		"time": 6.0,
		"glitch": 0.5,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	{
		"id": "glitch_two",
		"goal_row": ["GOALS.ACT1", 3],
		"wait": "time",
		"time": 3.5,
		"glitch": 0.45,
		"hud": true,
		"goal": true,
		"subject": "first",
	},
	## The kit goes first, then the whole HUD; every thronglet stands scared.
	{
		"id": "kit_gone",
		"goal_row": ["GOALS.ACT1", 3],
		"wait": "time",
		"time": 1.2,
		"hud": true,
		"kit_shown": false,
		"goal": true,
		"subject": "first",
	},
	{
		"id": "trapped",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 47],
		"hud": false,
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	{
		"id": "first_fear",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 72],
		"hud": false,
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	{
		"id": "help_them",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 48],
		"hud": false,
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	## Goal HELP THEM ESCAPE, the camera pans to the rock gate through glitch bursts and
	## the hand pinches a gate rock until the player moves one. Thronglets stay frozen in
	## panic until that rock moves (same scene as the fear signs).
	{
		"id": "escape_goal",
		"wait": "pen_open",
		"hud": true,
		"goal": true,
		"goal_row": ["GOALS.ACT1", 4],
		"camera": "gate",
		"bursts": [0.1, 0.35, 0.9, 1.3],
		"hand": "pinch",
		"subject": "first",
		"scene": "tutorial_fear",
		"still": "all",
	},
	## The thronglets walk out through the gap.
	{
		"id": "escape",
		"wait": "escaped",
		"hud": true,
		"goal": true,
		"goal_row": ["GOALS.ACT1", 4],
		"subject": "first",
	},
	## The wider world signs; then the camera is free and the tutorial ends.
	{
		"id": "wider",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 21],
		"hud": false,
		"subject": "first",
	},
	{
		"id": "zoom_pan",
		"wait": "tap",
		"line": ["SYS.MESSAGES", 71],
		"hud": false,
		"subject": "first",
	},
]


## Index of step [param id], or -1 when unknown.
static func index_of(id: String) -> int:
	for i in STEPS.size():
		if str(STEPS[i].id) == id:
			return i
	return -1
