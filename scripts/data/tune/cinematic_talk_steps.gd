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
		_:
			return []


## Cast size for a story talk.
static func cast_for(id: String) -> int:
	match id:
		"what_is_care":
			return Constants.CARE_CAST
		"unlock_market":
			return Constants.MARKET_TALK_CAST
		"learn_self", "story_flower", "story_trees", "story_statue", "story_statue_done", "story_assess", "story_process", "story_playstyle":
			return Constants.PANEL_TALK_CAST
		"story_hello", "story_monolith", "story_bug_hint", "story_no_lumber", "story_careful":
			return Constants.WOOD_TALK_CAST
		_:
			return Constants.TALK_CAST


## True when [param id] opens on the part-two picture panel.
static func talk_uses_panel_id(id: String) -> bool:
	return (
		id
		in [
			"learn_self",
			"story_flower",
			"story_trees",
			"story_statue",
			"story_statue_done",
			"story_assess",
			"story_process",
			"story_playstyle",
		]
	)


## Function name write_code() rewrites for [param id].
static func func_name(id: String) -> String:
	match id:
		"story_hello":
			return "hello_steps"
		"what_is_care":
			return "care_steps"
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
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"}]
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
			"clip": "ThrongA_Default",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default", "face": "down"}]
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
			"clip": "ThrongA_Happy",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy", "face": "down"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_love"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default", "face": "down"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n_love"},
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


## Monolith talk: frame grows on five thronglets already facing the camera in one row.
static func monolith_steps() -> Array:
	return [
		{"type": "frame", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.2,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "dest": [0.0, -8.0], "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "dest": [-10.0, 2.0], "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "dest": [-20.0, 12.0], "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "dest": [10.0, -18.0], "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "dest": [20.0, -28.0], "face": "down"}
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
				{"who": 1, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Default", "face": "down"}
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
			"clip": "Throng_Idle_EarsUp",
			"dur": 0.28,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "Throng_Idle_EarsUp", "face": "down"},
				{"who": 1, "clip": "ThrongA_Default", "face": "down"},
				{"who": 2, "clip": "ThrongA_Talk", "once": true, "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "Throng_Idle_EarsUp", "face": "down"}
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
			"clip": "Throng_Idle_AntennaSpin_Spritesheet",
			"dur": 0.35,
			"who": 0,
			"tracks":
			[
				{"who": 0, "clip": "ThrongA_Default", "face": "down"},
				{"who": 1, "clip": "Throng_Idle_AntennaSpin_Spritesheet", "face": "down"},
				{"who": 2, "clip": "ThrongA_Default", "face": "down"},
				{"who": 3, "clip": "ThrongA_Default", "face": "down"},
				{"who": 4, "clip": "ThrongA_Talk", "once": true, "face": "down"}
			]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "loop": true, "node": "n_bug"},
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
			"clip": "ThrongA_Default",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.2,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_InAwe",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_InAwe"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_learn"},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_learn"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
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
			"clip": "ThrongA_Default",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_creator"},
		{"type": "choices"},
	]


## Flower talk: panel opens dark, then the sad thronglet on the stumps.
static func flower_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Sad",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Sad"}]
		},
		{"type": "console", "dur": 0.25},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_apt"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.32,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_apt"},
		{"type": "line", "cps": 17.0, "dur": 3.2, "node": "n_apt"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n_apt"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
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


## Trees talk: happy thronglet with the apple, then two opening lines.
static func trees_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "console", "dur": 0.18},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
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


## Statue talk: happy thronglet, then the log-and-bone picture on later lines.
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
			"clip": "ThrongA_Default",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.26,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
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
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_demand"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.35,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_demand"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n_must"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_mat"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_mat"},
		{"type": "choices"},
	]


## Finished-statue talk: happy thronglet over the Y sculpture.
static func statue_done_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.7, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.45,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
		},
		{"type": "console", "dur": 0.22},
		{"type": "line", "cps": 15.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Happy",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Happy"}]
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
	]


## Assess talk: panel opens dark, then the talking thronglet.
static func assess_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.5, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.45,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.3,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_prior"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
		},
		{"type": "line", "cps": 18.0, "dur": 3.2, "node": "n_prior"},
		{"type": "choices"},
	]


## Process talk: close-up epiphany, then the flying swarm on the code lines.
static func process_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_InAwe",
			"dur": 0.55,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_InAwe"}]
		},
		{"type": "console", "dur": 0.2},
		{"type": "line", "cps": 14.0, "dur": 3.2, "node": "n0"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Talk",
			"dur": 0.32,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk"}]
		},
		{"type": "line", "cps": 15.0, "dur": 3.2, "loop": true, "node": "n_idea"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 1, "indexes": [1], "node": "n0"},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.28,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "loop": true, "node": "n_unknown"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_unknown"},
		{
			"type": "clip",
			"clip": "ThrongA_FreakOut",
			"dur": 0.4,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_FreakOut"}]
		},
		{"type": "line", "cps": 14.0, "dur": 3.2, "node": "n_code"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_code"},
		{"type": "choices"},
		{"type": "choice", "dur": 0.0, "index": 0, "indexes": [0, 1], "node": "n_idea"},
		{
			"type": "clip",
			"clip": "ThrongA_FreakOut",
			"dur": 0.45,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_FreakOut"}]
		},
		{"type": "line", "cps": 14.0, "dur": 3.2, "node": "n_code"},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_code"},
		{"type": "choices"},
	]


## Playstyle talk: panel thronglet, three opening lines, then form or function.
static func playstyle_steps() -> Array:
	return [
		{"type": "panel", "dur": 0.67, "on": true},
		{
			"type": "clip",
			"clip": "ThrongA_Default",
			"dur": 0.33,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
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
			"clip": "ThrongA_Talk",
			"dur": 0.24,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Talk", "once": true}]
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
			"clip": "ThrongA_Default",
			"dur": 0.25,
			"who": 0,
			"tracks": [{"who": 0, "clip": "ThrongA_Default"}]
		},
		{"type": "line", "cps": 16.0, "dur": 3.2, "node": "n_func"},
	]
