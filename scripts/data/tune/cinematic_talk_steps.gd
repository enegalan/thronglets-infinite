class_name CinematicTalkSteps
extends Object

## Authored story-talk steps. Play reads these lists; the lab JSON is only a draft.


## Hello cinematic as typed steps. Play reads this list; the lab JSON is only a draft.
static func hello_steps() -> Array:
	return [
		{"type": "glitch", "dur": 0.6, "force": 0.9},
		{"type": "frame", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.9,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk"},
				{"who": 1, "clip": "ThrongA_Talk"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [25.0, -5.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-16.0, -27.0], "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "dest": [20.0, -36.0], "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.5,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.8,
			"who": 0,
			"tracks":
			[
				{
					"who": 0,
					"clip": "ThrongA_Talk",
					"once": true,
					"dest": [0.0, 0.0],
					"face": "down"
				},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.5,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-22.0, 0.0], "face": "right"},
				{"who": 2, "clip": "ThrongA_Default", "dest": [19.0, -22.0], "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.9,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{
					"who": 1,
					"clip": "ThrongA_Talk",
					"once": true,
					"dest": [-22.0, 0.0],
					"face": "down"
				},
				{
					"who": 2,
					"clip": "Throng_SingE_Spritesheet",
					"once": true,
					"dest": [20.0, -10.0],
					"face": "down"
				},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-16.0, -27.0], "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "dest": [-22.0, 0.0], "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [19.0, -21.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.9,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [28.0, -32.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [4.0, -35.0], "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "dest": [0.0, 0.0], "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [11.0, -25.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{
					"who": 4,
					"clip": "ThrongA_Talk",
					"once": true,
					"dest": [-7.0, -41.0],
					"face": "down"
				}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 3.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "Throng_Idle_EarsUp", "dest": [4.0, -25.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "dest": [-31.0, -18.0], "face": "down"}
			]
		},
		{"type": "glitch", "dur": 0.7, "force": 0.9},
		{"type": "console", "dur": 0.0},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "glitch", "dur": 0.7, "force": 0.9},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_SingD_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingD_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-20.0, 0.0]},
				{"who": 2, "clip": "ThrongA_Default", "dest": [20.0, 0.0], "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-24.0, -21.0], "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [11.0, -15.0], "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_SingC_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingC_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_EarWiggleLow"},
				{"who": 2, "clip": "ThrongA_EarWiggleLow", "face": "left"},
				{"who": 3, "clip": "ThrongA_EarWiggleLow", "face": "left"},
				{"who": 4, "clip": "ThrongA_EarWiggleLow", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n1"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_SingB_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingB_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.1,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "Throng_Sing_Spritesheet", "once": true},
				{"who": 2, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"},
				{"who": 3, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"},
				{"who": 4, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{
			"type": "clip",
			"clip": "ThrongA_PuppyDogEyes",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 1, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 2, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 3, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 4, "clip": "ThrongA_PuppyDogEyes"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n1"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk_Low_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk_Low_Spritesheet", "once": true},
				{"who": 1, "clip": "Throng_SingE_Spritesheet", "once": true},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_PuppyDogEyes"},
				{"who": 4, "clip": "ThrongA_PuppyDogEyes", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "Throng_SingB_Spritesheet", "once": true, "face": "left"},
				{"who": 3, "clip": "Throng_Sing_Spritesheet", "once": true, "face": "left"},
				{"who": 4, "clip": "Throng_SingD_Spritesheet", "once": true}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-16.0, 5.0]},
				{"who": 2, "clip": "ThrongA_Default", "dest": [17.0, -7.0], "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [-24.0, -18.0], "face": "left"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [4.0, -26.0], "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Celebrate_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Celebrate_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Default"},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_Default", "face": "left"},
				{
					"who": 4,
					"clip": "ThrongA_Jump_VariantA_Spritesheet",
					"once": true,
					"face": "left"
				}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_AntennaSpin_Spritesheet"},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "Throng_Idle_AntennaSpin_Spritesheet", "face": "left"},
				{"who": 3, "clip": "ThrongA_Celebrate_Spritesheet", "once": true, "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_AntennaSpin_Spritesheet"},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{
			"type": "clip",
			"clip": "Throng_SingC_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingC_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Sing_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Sing_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{
			"type": "clip",
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_AntennaSpin_Spritesheet"},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{
			"type": "clip",
			"clip": "Throng_SingC_Spritesheet",
			"dur": 1.0,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_SingC_Spritesheet", "once": true},
				{"who": 1, "clip": "ThrongA_Happy"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "left"},
				{"who": 4, "clip": "ThrongA_Happy", "face": "left"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_help"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "loop": true, "node": "n_more"}
	]


## Steps for one story talk event, or empty when the event has no authored list.
static func steps_for(id: String) -> Array:
	match id:
		"story_hello":
			return hello_steps()
		"what_is_care":
			return care_steps()
		"monolith_appear":
			return monolith_appear_steps()
		"story_monolith":
			return monolith_steps()
		"story_bug_hint":
			return bug_hint_steps()
		"story_no_lumber":
			return no_lumber_steps()
		"story_careful":
			return careful_steps()
		"unlock_market":
			return market_steps()
		"learn_self":
			return learn_self_steps()
		"story_flower":
			return flower_steps()
		"story_trees":
			return trees_steps()
		"story_statue":
			return statue_steps()
		"story_statue_done":
			return statue_done_steps()
		"story_assess":
			return assess_steps()
		"story_process":
			return process_steps()
		"story_playstyle":
			return playstyle_steps()
		"story_dwelling_placed":
			return dwelling_placed_steps()
		"unlock_pickaxe":
			return unlock_pickaxe_steps()
		"unlock_mine":
			return unlock_mine_steps()
		"unlock_factory":
			return unlock_factory_steps()
		"unlock_factory2":
			return unlock_factory2_steps()
		"unlock_grabber":
			return unlock_grabber_steps()
		"unlock_mop":
			return unlock_mop_steps()
		"unlock_swarm":
			return unlock_swarm_steps()
		"neglect":
			return neglect_steps()
		"goo":
			return goo_steps()
		"work_life":
			return work_life_steps()
		"story_mine_placed":
			return story_mine_placed_steps()
		"story_factory_placed":
			return story_factory_placed_steps()
		"story_theatre":
			return story_theatre_steps()
		_:
			return []


## Cast size for a story talk.
static func cast_for(id: String) -> int:
	if talk_uses_panel_id(id):
		return Constants.PANEL_TALK_CAST
	match id:
		"what_is_care":
			return Constants.CARE_CAST
		"unlock_market":
			return Constants.MARKET_TALK_CAST
		"story_mine_placed":
			return Constants.MINE_TALK_CAST
		"monolith_appear":
			return Constants.MONOLITH_APPEAR_CAST
		"story_hello", "story_monolith", "story_bug_hint", "story_no_lumber", "story_careful":
			return Constants.WOOD_TALK_CAST
		_:
			return Constants.TALK_CAST


## True when a part-two talk boxes a building in the wood frame, with no staged thronglet.
static func talk_boxes_building_id(id: String) -> bool:
	return id == "unlock_market" or id == "story_mine_placed"


## True when [param id] opens on the part-two picture panel.
## Early-colony talks, the market, and the first mine stay on the wood frame.
static func talk_uses_panel_id(id: String) -> bool:
	if id == "" or id == "monolith_appear" or talk_boxes_building_id(id):
		return false
	if not Constants.GAZE.has(id):
		return false
	if str(Constants.GAZE[id].get("kind", "")) == "confirm":
		return false
	return (
		id
		not in [
			"story_hello",
			"what_is_care",
			"story_monolith",
			"story_bug_hint",
			"story_no_lumber",
			"story_careful",
			"tool",
			"unlock_axe",
			"unlock_hammer",
			"unlock_bathtub",
			"unlock_apple_tree",
			"unlock_roundabout",
		]
	)


## Function name write_code() rewrites for [param id].
static func func_name(id: String) -> String:
	match id:
		"story_hello":
			return "hello_steps"
		"what_is_care":
			return "care_steps"
		"monolith_appear":
			return "monolith_appear_steps"
		"story_monolith":
			return "monolith_steps"
		"story_bug_hint":
			return "bug_hint_steps"
		"story_no_lumber":
			return "no_lumber_steps"
		"story_careful":
			return "careful_steps"
		"unlock_market":
			return "market_steps"
		"learn_self":
			return "learn_self_steps"
		"story_flower":
			return "flower_steps"
		"story_trees":
			return "trees_steps"
		"story_statue":
			return "statue_steps"
		"story_statue_done":
			return "statue_done_steps"
		"story_assess":
			return "assess_steps"
		"story_process":
			return "process_steps"
		"story_playstyle":
			return "playstyle_steps"
		"story_dwelling_placed":
			return "dwelling_placed_steps"
		"unlock_pickaxe":
			return "unlock_pickaxe_steps"
		"unlock_mine":
			return "unlock_mine_steps"
		"unlock_factory":
			return "unlock_factory_steps"
		"unlock_factory2":
			return "unlock_factory2_steps"
		"unlock_grabber":
			return "unlock_grabber_steps"
		"unlock_mop":
			return "unlock_mop_steps"
		"unlock_swarm":
			return "unlock_swarm_steps"
		"neglect":
			return "neglect_steps"
		"goo":
			return "goo_steps"
		"work_life":
			return "work_life_steps"
		"story_mine_placed":
			return "story_mine_placed_steps"
		"story_factory_placed":
			return "story_factory_placed_steps"
		"story_theatre":
			return "story_theatre_steps"
		_:
			return ""


## Care talk: one thronglet walks in from the back, types the player name, then the wood sign.
static func care_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.75,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default", "dest": [0.0, 10.0], "face": "up"}]
		},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default", "face": "down"}]
		},
		{"type": "console", "dur": 0.15},
		{"type": "line", "cps": 16.0, "dur": 2.4, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "face": "down"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n0"},
		{
			"type": "sign",
			"dur": Constants.CARE_SIGN_HOLD,
			"text": "Los Thronglets son criaturas pequeñas que necesitan tu ayuda para sobrevivir"
		},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "face": "down"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_care"},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_care"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_care"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "face": "down"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_love"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "face": "down"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_love"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad", "face": "down"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_love"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 2, "indexes": [2], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad", "face": "down"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_surv"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_surv"},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_surv"},
		{"type": "choices"},
	]


## Monolith rise: wood frame, gather, the stone comes up, no console.
static func monolith_appear_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 1.6,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Sad", "dest": [-40.0, 8.0], "face": "right"},
				{"who": 1, "clip": "ThrongA_Sad", "dest": [40.0, 8.0], "face": "left"},
				{"who": 2, "clip": "ThrongA_Sad", "dest": [-24.0, 28.0], "face": "up"},
				{"who": 3, "clip": "ThrongA_Sad", "dest": [24.0, 28.0], "face": "up"},
				{"who": 4, "clip": "ThrongA_Sad", "dest": [-48.0, -8.0], "face": "right"},
				{"who": 5, "clip": "ThrongA_Sad", "dest": [48.0, -8.0], "face": "left"},
				{"who": 6, "clip": "ThrongA_Sad", "dest": [-16.0, -28.0], "face": "down"},
				{"who": 7, "clip": "ThrongA_Sad", "dest": [16.0, -28.0], "face": "down"}
			]
		},
		{
			"type": "clip",
			"clip": "ThrongA_PuppyDogEyes",
			"dur": 0.35,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_PuppyDogEyes", "face": "right"},
				{"who": 1, "clip": "ThrongA_PuppyDogEyes", "face": "left"},
				{"who": 2, "clip": "ThrongA_PuppyDogEyes", "face": "up"},
				{"who": 3, "clip": "ThrongA_PuppyDogEyes", "face": "up"},
				{"who": 4, "clip": "ThrongA_PuppyDogEyes", "face": "right"},
				{"who": 5, "clip": "ThrongA_PuppyDogEyes", "face": "left"},
				{"who": 6, "clip": "ThrongA_PuppyDogEyes", "face": "down"},
				{"who": 7, "clip": "ThrongA_PuppyDogEyes", "face": "down"}
			]
		},
		{"type": "rise", "dur": 2.2},
		{"type": "frame", "dur": 0.45, "on": false}
	]


## Monolith talk: frame grows on five thronglets already facing the camera in one row.
static func monolith_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.2,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Happy", "dest": [0.0, -8.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Happy", "dest": [-10.0, 2.0], "face": "down"},
				{"who": 2, "clip": "ThrongA_Happy", "dest": [-20.0, 12.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Talk", "dest": [10.0, -18.0], "face": "down"},
				{"who": 4, "clip": "ThrongA_Happy", "dest": [20.0, -28.0], "face": "down"}
			]
		},
		{"type": "console", "dur": 0.1},
		{"type": "line", "cps": 18.0, "dur": 2.6, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.35,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 2, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 3, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "face": "down"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_creator"},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_creator"},
		{
			"type": "clip",
			"clip": "ThrongA_Celebrate_Spritesheet",
			"dur": 0.45,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "face": "down"},
				{"who": 1, "clip": "ThrongA_Celebrate_Spritesheet", "once": true, "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_creator"},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_creator"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 2, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 3, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "face": "down"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_what"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_what"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_what"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.22,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "face": "down"},
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "loop": true, "node": "n_how"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_what"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.35,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 1, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "once": true, "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{
			"type": "clip",
			"clip": "ThrongA_FreakOut",
			"dur": 0.3,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_FreakOut", "face": "down"},
				{"who": 1, "clip": "ThrongA_FreakOut", "face": "down"},
				{"who": 2, "clip": "ThrongA_FreakOut", "face": "down"},
				{"who": 3, "clip": "ThrongA_FreakOut", "face": "down"},
				{"who": 4, "clip": "ThrongA_FreakOut", "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 2, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 3, "clip": "ThrongA_Talk", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.28,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 1, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 2, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 3, "clip": "ThrongA_Happy", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "once": true, "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_bug"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_creator"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "loop": true, "node": "n_how"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_creator"},
		{
			"type": "clip",
			"clip": "ThrongA_Celebrate_Spritesheet",
			"dur": 0.4,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "face": "down"},
				{"who": 1, "clip": "ThrongA_Celebrate_Spritesheet", "once": true, "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "loop": true, "node": "n_bug"},
	]


## Bug reminder: five thronglets, own line pacing. This playthrough never opened it.
static func bug_hint_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.42, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.38,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "dest": [0.0, -9.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "dest": [-9.0, 0.0], "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "dest": [9.0, -18.0], "face": "down"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "dest": [-18.0, 9.0], "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [18.0, -27.0], "face": "down"}
			]
		},
		{"type": "console", "dur": 0.05},
		{"type": "line", "cps": 20.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 20.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.24,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
			]
		},
		{"type": "line", "cps": 20.0, "dur": 3.2, "node": "n0"},
		{"type": "line", "cps": 20.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.3,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 19.0, "dur": 3.2, "node": "n1"},
	]


## Lumber reminder: five thronglets, slower type than the bug hint.
static func no_lumber_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.48, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.52,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Sad", "dest": [0.0, -7.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [11.0, -18.0], "face": "down"},
				{"who": 2, "clip": "ThrongA_Sad", "dest": [-11.0, 4.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [22.0, -29.0], "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "dest": [-22.0, 15.0], "face": "down"}
			]
		},
		{"type": "console", "dur": 0.08},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.34,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 1, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 2, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 3, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n0"},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.28,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 1, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "once": true, "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n1"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n1"},
	]


## Careful reminder: three tapped lines, no choices.
static func careful_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.36, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.42,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "dest": [0.0, -10.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-22.0, 12.0], "face": "right"},
				{"who": 2, "clip": "ThrongA_Default", "dest": [22.0, -32.0], "face": "left"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "dest": [-11.0, 1.0], "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "dest": [11.0, -21.0], "face": "down"}
			]
		},
		{"type": "console", "dur": 0.04},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.32,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "right"},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.22,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Sad", "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "right"},
				{"who": 2, "clip": "ThrongA_Default", "face": "left"},
				{"who": 3, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
			]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n0"},
	]


## Market talk: wood frame on the stall, no thronglet, four tapped lines.
static func market_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.5, "on": true},
		{"type": "console", "dur": 0.35},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n0"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
	]


## Learn-self talk: picture panel, idle thronglet, three opening lines.
static func learn_self_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.55, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.2,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_learn"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_learn"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "loop": true, "node": "n_cmd"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 2, "indexes": [2], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "loop": true, "node": "n_skip"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 3, "indexes": [3], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_creator"},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_creator"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_creator"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_creator"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_learn"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_learn"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_learn"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_taught"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_taught"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_taught"},
		{"type": "choices"},
	]


## Flower talk: panel opens, then the talking thronglet as the stumps appear around it.
static func flower_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "console", "dur": 0.25},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_apt"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.32,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_apt"},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_apt"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_apt"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_add"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_apt"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_sure"},
		{"type": "choices"},
	]


## Trees talk: talking thronglet, then happy on the pointless line.
static func trees_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "console", "dur": 0.18},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_get"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_get"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_get"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_art"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_art"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_art"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_art"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_tree"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "loop": true, "node": "n_dislike"},
		{"type": "choices"},
	]


## Statue talk: happy thronglet, then a shrug on the material question.
static func statue_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.4, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.33,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "console", "dur": 0.12},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_must"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_must"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_must"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_demand"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_demand"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_demand"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_demand"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_wood"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_must"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_mat"},
		{
			"type": "clip",
			"clip": "ThrongA_Shrug",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Shrug"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_mat"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_mat"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_wood"},
	]


## Finished-statue talk: talking thronglet over the Y sculpture.
static func statue_done_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.7, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.45,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "console", "dur": 0.22},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_agree"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_q"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_q"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_why"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_why"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_shape"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_shape"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_true"},
	]


## Assess talk: happy thronglet, then the assessment lines.
static func assess_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.45,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_prior"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_prior"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_prior"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_irrev"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_irrev"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_irrev"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_irrev"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_prior"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_sol"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_sol"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_sol"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_irrev"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_data"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_data"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_sol"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_data"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_data"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_data"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_read"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_read"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_read"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_ask"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_ask"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_yes"},
		{
			"type": "clip",
			"clip": "Throng_Think_Spritesheet",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "Throng_Think_Spritesheet"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_yes"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_yes"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_yes"},
	]


## Process talk: close-up epiphany, then the corpse field on the remains line.
static func process_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.55,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 14.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "Throng_Think_Spritesheet",
			"dur": 0.32,
			"who": 0,
			"tracks": [{"who": 0, "clip": "Throng_Think_Spritesheet"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_idea"},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_idea"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_idea"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_unknown"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_unknown"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_unknown"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_unknown"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_unknown"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 14.0, "dur": 3.2, "node": "n_code"},
		{
			"type": "clip",
			"clip": "ThrongA_InAwe",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_InAwe"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_code"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_idea"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.45,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 14.0, "dur": 3.2, "node": "n_code"},
		{
			"type": "clip",
			"clip": "ThrongA_InAwe",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_InAwe"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_code"},
		{"type": "choices"},
	]


## Playstyle talk: panel thronglet, three opening lines, then form or function.
static func playstyle_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.33,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "console", "dur": 0.18},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "loop": true, "node": "n1"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n1"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "loop": true, "node": "n_form"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n1"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_func"},
	]


## First dwelling placed: happy thronglet through the dwelling line, then talk.
static func dwelling_placed_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.55, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
	]


## Pickaxe buy: picture-panel steps built from that talk's tree.
static func unlock_pickaxe_steps() -> Array:
	return panel_talk_steps("unlock_pickaxe")


## Mine buy: picture-panel steps built from that talk's tree.
static func unlock_mine_steps() -> Array:
	return panel_talk_steps("unlock_mine")


## Factory buy: picture-panel steps built from that talk's tree.
static func unlock_factory_steps() -> Array:
	return panel_talk_steps("unlock_factory")


## Factory Mark II buy: picture-panel steps built from that talk's tree.
static func unlock_factory2_steps() -> Array:
	return panel_talk_steps("unlock_factory2")


## Grabber unlock: picture-panel steps built from that talk's tree.
static func unlock_grabber_steps() -> Array:
	return panel_talk_steps("unlock_grabber")


## Mop unlock: picture-panel steps built from that talk's tree.
static func unlock_mop_steps() -> Array:
	return panel_talk_steps("unlock_mop")


## Swarm unlock: picture-panel steps built from that talk's tree. Talk, then Happy.
static func unlock_swarm_steps() -> Array:
	return panel_talk_steps("unlock_swarm")


## Neglect death: picture-panel steps built from that talk's tree.
static func neglect_steps() -> Array:
	return panel_talk_steps("neglect")


## Pollution talk: picture-panel steps built from that talk's tree.
static func goo_steps() -> Array:
	return panel_talk_steps("goo")


## Work-life talk: picture-panel steps built from that talk's tree.
static func work_life_steps() -> Array:
	return panel_talk_steps("work_life")


## First mine placed: wood frame on the mine, no thronglet, console line.
static func story_mine_placed_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.5, "on": true},
		{"type": "console", "dur": 0.35},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
	]


## First factory placed: thronglet lines, then the silent building cycle, then the last line.
static func story_factory_placed_steps() -> Array:
	return [
		{"type": "panel", "dur": Constants.PANEL_TALK_OPEN_DUR, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": Constants.PANEL_TALK_CLIP_DUR,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "console", "dur": Constants.PANEL_TALK_CONSOLE_DUR},
		{
			"type": "line",
			"cps": Constants.DEFAULT_LINE_CPS,
			"dur": Constants.DEFAULT_LINE_HOLD,
			"node": "n0"
		},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": Constants.PANEL_TALK_CLIP_DUR,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{
			"type": "line",
			"cps": Constants.DEFAULT_LINE_CPS,
			"dur": Constants.DEFAULT_LINE_HOLD,
			"node": "n0"
		},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": Constants.PANEL_TALK_CLIP_DUR,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{
			"type": "line",
			"cps": Constants.DEFAULT_LINE_CPS,
			"dur": Constants.DEFAULT_LINE_HOLD,
			"node": "n0"
		},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": Constants.PANEL_TALK_CLIP_DUR,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{
			"type": "line",
			"cps": Constants.DEFAULT_LINE_CPS,
			"dur": Constants.DEFAULT_LINE_HOLD,
			"node": "n0"
		},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": Constants.PANEL_TALK_CLIP_DUR,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{
			"type": "panel",
			"dur": Constants.FACTORY_PLACED_DWELL_HOLD,
			"on": true,
			"clip": "ThrongA_Happy",
			"scene": "factory_cycle",
			"layout": "cycle",
			"shown": 1
		},
		{"type": "console", "dur": 0.2, "on": false},
		{
			"type": "panel",
			"dur": 0.05,
			"on": true,
			"clip": "ThrongA_Happy",
			"scene": "factory_cycle",
			"layout": "cycle",
			"one_by_one": true
		},
		{"type": "wait", "dur": Constants.CHAIN_STEP * 5.0 + Constants.FACTORY_PLACED_CYCLE_HOLD},
		{"type": "panel", "dur": Constants.FACTORY_PLACED_CLOSE_HOLD, "on": false},
		{"type": "panel", "dur": Constants.PANEL_TALK_OPEN_DUR, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": Constants.PANEL_TALK_CLIP_DUR,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "console", "dur": 0.0},
		{
			"type": "line",
			"cps": Constants.DEFAULT_LINE_CPS,
			"dur": Constants.DEFAULT_LINE_HOLD,
			"node": "n0",
			"fresh": true
		},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
	]


## First theatre placed: picture-panel steps built from that talk's tree.
static func story_theatre_steps() -> Array:
	return panel_talk_steps("story_theatre")


## Steps for a picture-panel talk that has no hand-timed list: one clip before each living line.
static func panel_talk_steps(id: String) -> Array:
	if not talk_uses_panel_id(id):
		return []
	DialogueBook.ensure()
	var tid := DialogueBook.tree_id_for(id)
	var tree: Dictionary = DialogueBook.trees.get(tid, {})
	if tree.is_empty():
		return []
	var steps: Array = [
		{"type": "panel", "dur": Constants.PANEL_TALK_OPEN_DUR, "on": true},
	]
	var start := str(tree.get("start", "n0"))
	_panel_talk_emit_node(steps, tree, start, [], Constants.PANEL_TALK_CLIP, true)
	return steps


## Appends one node's clip, line and choice steps. Shared destinations are emitted per branch.
static func _panel_talk_emit_node(
	steps: Array, tree: Dictionary, node_id: String, path: Array, last_clip: String, opening: bool
) -> void:
	if node_id == "" or path.has(node_id):
		return
	var nodes: Dictionary = tree.get("nodes", {}) if tree.get("nodes", {}) is Dictionary else {}
	var node: Dictionary = nodes.get(node_id, {}) if nodes.get(node_id, {}) is Dictionary else {}
	if node.is_empty():
		return
	var next_path: Array = path.duplicate()
	next_path.append(node_id)
	var clip := last_clip
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	var first_line := true
	for row in lines:
		if typeof(row) != TYPE_DICTIONARY or str(row.get("who", "them")) == "player":
			continue
		if str(row.get("text", "")).strip_edges() == "":
			continue
		var panel: Dictionary = {}
		var panel_raw: Variant = row.get("panel", {})
		if panel_raw is Dictionary:
			panel = panel_raw
		var scene := str(panel.get("scene", ""))
		var live := bool(panel.get("live", true))
		var shows_throng := live and scene not in ["portrait", "tuckersoft"]
		if shows_throng:
			var line_clip := str(panel.get("clip", "")).strip_edges()
			if line_clip != "":
				clip = line_clip
			steps.append(_panel_clip_step(clip))
		if opening and first_line:
			steps.append({"type": "console", "dur": Constants.PANEL_TALK_CONSOLE_DUR})
		first_line = false
		(
			steps
			. append(
				{
					"type": "line",
					"cps": Constants.DEFAULT_LINE_CPS,
					"dur": float(row.get("hold", Constants.DEFAULT_LINE_HOLD)),
					"node": node_id,
				}
			)
		)
	if opening and first_line:
		steps.append({"type": "console", "dur": Constants.PANEL_TALK_CONSOLE_DUR})
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	if choices.is_empty():
		return
	steps.append({"type": "choices"})
	var groups: Array = []
	for i in choices.size():
		if typeof(choices[i]) != TYPE_DICTIONARY:
			continue
		var edge: Dictionary = choices[i]
		var next_id := str(edge.get("next", "")).strip_edges()
		if next_id == "null" or next_id == "end":
			next_id = ""
		var grouped := false
		for group in groups:
			if typeof(group) != TYPE_DICTIONARY:
				continue
			if str(group.get("next", "")) != next_id:
				continue
			var indexes: Array = group.get("indexes", [])
			indexes.append(i)
			group["indexes"] = indexes
			grouped = true
			break
		if not grouped:
			groups.append({"next": next_id, "indexes": [i]})
	for group in groups:
		if typeof(group) != TYPE_DICTIONARY:
			continue
		var indexes: Array = group.get("indexes", [])
		if indexes.is_empty():
			continue
		(
			steps
			. append(
				{
					"type": "choice",
					"dur": 0.0,
					"index": int(indexes[0]),
					"indexes": indexes.duplicate(),
					"node": node_id,
				}
			)
		)
		var next_id := str(group.get("next", ""))
		if next_id != "":
			_panel_talk_emit_node(steps, tree, next_id, next_path, clip, false)


## One cast clip the picture panel can show.
static func _panel_clip_step(clip: String) -> Dictionary:
	return {
		"type": "clip",
		"clip": clip,
		"dur": Constants.PANEL_TALK_CLIP_DUR,
		"who": 0,
		"tracks": [{"who": 0, "clip": clip}],
	}
