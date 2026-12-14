# Assets inventory

Full list: `references/` quarry vs `resources/` + code usage.
Marks: `[x]` used · `[ ]` open (packed or not; intend to wire / still missing — each line must say why) · `[~]` partial (something works, not finished — each line must say why) · `[c]` cancelled / evidence-only.

Generated 2026-12-13 from disk + `ThrongClips` / `ThrongAnimFrames` / `throng_cinematics` / `media_controller` (`_fill_loose_clips` banks every file in `resources/audio/` by basename).

Feature checklist: [`INVENTORY.md`](INVENTORY.md).

## Animations (throng body clips)

Source strips: `references/thronglet-anims/`. Runtime pack: `ThrongClips.CLIPS` → `world_iso` cells. Selection: pools in `throng_clips.gd` + `ThrongAnimFrames` + `throng_cinematics.gd`.

- Packed in `CLIPS`: **99**
- Selected in pools / anim / cinematics / gameplay FX pop: **76**
- Packed in `CLIPS`, not wired in play: **23** → open `[ ]` or cancelled `[c]` below
- Doc strip PNG only (eggs etc., not in `CLIPS`): **11**

### Selected (used)

- [x] `ThrongA_AngryAtPlayer_Spritesheet`
- [x] `ThrongA_Bored_KickRock`
- [x] `ThrongA_Celebrate_Spritesheet`
- [x] `ThrongA_Dead_001`
- [x] `ThrongA_Dead_002`
- [x] `ThrongA_DeepThought_Spritesheet`
- [x] `ThrongA_Default`
- [x] `ThrongA_Default Blink`
- [x] `ThrongA_DropProp`
- [x] `ThrongA_EarWiggleLow`
- [x] `ThrongA_Eat`
- [x] `ThrongA_FreakOut`
- [x] `ThrongA_Happy`
- [x] `ThrongA_Happy_Walk`
- [x] `ThrongA_ImpactfulExplanation_Spritesheet`
- [x] `ThrongA_InAwe`
- [x] `ThrongA_Jump_High`
- [x] `ThrongA_Jump_VariantA_Spritesheet`
- [x] `ThrongA_LiftProp`
- [x] `ThrongA_LiftPropWalk`
- [x] `ThrongA_LooktAtPlayerHappyNod_Spritesheet`
- [x] `ThrongA_Mitosis_Spritesheet`
- [x] `ThrongA_PanicRun`
- [x] `ThrongA_PanicRunFire`
- [x] `ThrongA_Pickaxe_Spritesheet`
- [x] `ThrongA_Possessed_AntennaSpinEar_Spritesheet`
- [x] `ThrongA_Possessed_AntennaSpinTalk_Spritesheet`
- [x] `ThrongA_Possessed_AntennaSpin_Spritesheet`
- [x] `ThrongA_Possessed_EarRaise_Spritesheet`
- [x] `ThrongA_PuppyDogEyes`
- [x] `ThrongA_ReactToKill`
- [x] `ThrongA_Roundabout_SpriteSheet`
- [x] `ThrongA_Sad`
- [x] `ThrongA_Sad_Walk`
- [x] `ThrongA_Shrug`
- [x] `ThrongA_SingToThronglet_Spritesheet2`
- [x] `ThrongA_SkepticalToPlayer_Spritesheet`
- [x] `ThrongA_Talk`
- [x] `ThrongA_TalkToOtherThronglet_Spritesheet2`
- [x] `ThrongA_Talk_Blink_Spritesheet`
- [x] `ThrongA_Talk_EarOffset_Spritesheet`
- [x] `ThrongA_Talk_EyeRoll_Spritesheet`
- [x] `ThrongA_Talk_HandsBack_Spritesheet`
- [x] `ThrongA_Talk_Low_Spritesheet`
- [x] `ThrongA_Talk_OffCenter`
- [x] `ThrongA_Talk_ScratchArm_Spritesheet`
- [x] `ThrongA_Talk_Tall_Spritesheet`
- [x] `ThrongB_SingToThronglet_Spritesheet2`
- [x] `ThrongB_TalkToOtherThronglet_Spritesheet2`
- [x] `ThrongC_SingToThronglet_Spritesheet2`
- [x] `ThrongC_TalkToOtherThronglet_Spritesheet2`
- [x] `ThrongD_SingToThronglet_Spritesheet2`
- [x] `ThrongD_TalkToOtherThronglet_Spritesheet2`
- [x] `ThrongE_SingToThronglet_Spriesheet2`
- [x] `ThrongE_TalkToOtherThronglet_Spritesheet`
- [x] `ThrongE_TalkToOtherThronglet_Spritesheet2`
- [x] `Throng_FallInBath_Spritesheet`
- [x] `Throng_Idle_AntennaSpin_EyesClosed_Spritesheet`
- [x] `Throng_Idle_AntennaSpin_Spritesheet`
- [x] `Throng_Idle_BackTurned`
- [x] `Throng_Idle_EarsUp`
- [x] `Throng_Idle_EyesDirection_Spritesheet`
- [x] `Throng_SingB_Spritesheet`
- [x] `Throng_SingC_Spritesheet`
- [x] `Throng_SingD_Spritesheet`
- [x] `Throng_SingE_Spritesheet`
- [x] `Throng_Sing_Spritesheet`
- [x] `Throng_Think_Spritesheet`
- [x] `Throng_Think_TwiddleThumbs_Spritesheet`
- [x] `Throng_WalkBack_Anim_Spritesheet`
- [x] `Throng_Walk_Anim_Spritesheet`
- [x] `Throng_Walk_Homed_Spritesheet`
- [x] `ThrongA_Bones` — pop after bug/swarm `Deflesh` strip
- [x] `ThrongA_Default_Ghost` — starve / rock crush / void soul pop
- [x] `ThrongA_Deflesh` — bug / swarm kill strip (`_deflesh`)
- [x] `Throng_Prop_Blood_A` — violent corpse decal (`world_actor_sync.push_corpse_blood`)

### Packed in `CLIPS`

- [~] `ThrongA_EarWiggleStand` — idle uses `EarWiggleLow` / antenna pools; wire into calm idle if wanted
- [ ] `ThrongA_Grumpy` — reserved for future mood / situation pools (not in `MOOD_*` / `IDLE_*`)
- [ ] `ThrongA_Jump-EarWiggle` — jump accent not mixed into unlock celebrate or idle
- [ ] `ThrongA_JumpBlink` — jump accent unused; same as Jump-EarWiggle
- [ ] `ThrongA_Rotund_Spritesheet` — eat returns Happy (`agent_tick.gd`); open if post-feed Rotund is wanted
- [ ] `ThrongA_Sophisticated` — talk/idle pools do not pick this face yet
- [ ] `ThrongA_Squint` — not in `TALK_REACT` / mood pools yet
- [ ] `Throng_Grumpy3` — extra grumpy strip; pair with `ThrongA_Grumpy` when mood ships
- [ ] `Throng_Grumpy_Sheet` — extra grumpy strip; shot_capture / bench only until mood ships
- [ ] `Throng_Prop_Shadow_A` — intro rock-lift shadow not implemented (see rock dust in `INVENTORY.md`)
- [ ] `Throng_SarcasticSquint2` — unused face variant; not in talk/mood pools yet
- [ ] `Throng_SarcasticSquint3` — unused face variant; not in talk/mood pools yet
- [ ] `Throng_Sophisticated2` — unused face variant; not in talk pools yet
- [ ] `Throng_Sophisticated3` — unused face variant; not in talk pools yet

### Packed in `CLIPS`, not wired — will not use (`[c]`)

- [c] `ThrongA_Jump` — duplicate of `Jump_High`; removed from `ThrongClips` / tune / shots
- [c] `ThrongA_MitosisCutscene_NoBlood_Spritesheet` — runtime mitosis uses `Mitosis_Spritesheet`
- [c] `ThrongA_Step01` — leftover step art; locomotion is `Throng_Walk_*`
- [c] `ThrongA_Step01_noface` — faceless test frame for Step01
- [c] `ThrongA_Step02` — leftover step art; same as Step01
- [c] `ThrongA_Step02_noface` — faceless test frame for Step02
- [c] `Throng_Anim_Flying_Spritesheet` — Infinite has no flying locomotion
- [c] `Throng_Outline` — runtime outlines are shader, not this sprite (dirt_lab / shots only)
- [c] `Thronglet_Outline` — same as `Throng_Outline`: shader outline, sprite unused in play

### Egg / hatch strips (not in `CLIPS`; via egg frames)

- [x] `Throng_Egg_A` (egg anim path)
- [x] `Throng_Egg_A_Glow` (egg anim path)
- [x] `Throng_Egg_A_WiggleLeft` (egg anim path)
- [x] `Throng_Egg_A_WiggleRight` (egg anim path)
- [x] `Throng_Egg_B` (egg anim path)
- [x] `Throng_Egg_B_Glow` (egg anim path)
- [x] `Throng_Egg_B_WiggleLeft` (egg anim path)
- [x] `Throng_Egg_B_WiggleRight` (egg anim path)
- [x] `Throng_Egg_C` (egg anim path)
- [x] `Throng_Egg_C_Empty` (egg anim path)
- [x] `Throng_Egg_Sparkle_SpriteSheet2` (egg anim path)
- [x] `ThrongA_Default Blink` ↔ strip `ThrongA_Default_Blink.png` (space in clip key)

## Audio

Ref dump: `372` · Copied to `resources/audio/`: `340` · In `sfx_bank` / beds: `340` · In resources but not banked: `0` · Ref-only (not copied): `32`

### Ref-only (not in `resources/audio/`) — full-game / endgame, out of Infinite scope `[c]`

- [c] `actIII_millions_oneshot_A`
- [c] `actIII_millions_oneshot_B`
- [c] `actIII_millions_oneshot_C`
- [c] `amb_spot_mountainVoidOpening_lp`
- [c] `artifact_finale_140bpm_44bar`
- [c] `artifact_hum_loop`
- [c] `artifact_reveal_140bpm_10bar`
- [c] `finale_outro`
- [c] `sfx_bridge_bones_segment_complete_01` — bank stub in `media_controller`; no bridge sim
- [c] `sfx_bridge_bones_segment_complete_02`
- [c] `sfx_bridge_bones_segment_complete_03`
- [c] `sfx_bridge_bones_segment_complete_04`
- [c] `sfx_bridge_wood_segment_complete_01`
- [c] `sfx_bridge_wood_segment_complete_02`
- [c] `sfx_bridge_wood_segment_complete_03`
- [c] `sfx_bridge_wood_segment_complete_04`
- [c] `sfx_cannon_place`
- [c] `sfx_cannon_shot_01`
- [c] `sfx_cannon_shot_02`
- [c] `sfx_cannon_shot_03`
- [c] `sfx_cannon_shot_04`
- [c] `sfx_cannon_shot_05`
- [c] `sfx_cannon_shot_06`
- [c] `sfx_cannon_unlock`
- [c] `sfx_device_notification_popUp`
- [c] `sfx_mountain_explode_st`
- [c] `thronglets_finale_76bpm_74bar`
- [c] `thronglets_megafm_a_140bpm_72bar` — jump sting uses `thronglet_jump_megafm.wav` only
- [c] `thronglets_megafm_b_140bpm_88bar`
- [c] `thronglets_megafm_b_140bpm_88bar_0`
- [c] `toward_the_artifact_140bpm_208bar`
- [c] `wasteland_part_two_160bpm_156bar`

### In resources, not referenced by `media_controller` bank


### In resources and banked (used / loadable)

#### sfx (224)

- [x] `sfx_axe_unlock`
- [x] `sfx_bathtub_enter_01`
- [x] `sfx_bathtub_enter_02`
- [x] `sfx_bathtub_enter_03`
- [x] `sfx_bathtub_enter_04`
- [x] `sfx_bathtub_enter_05`
- [x] `sfx_bathtub_enter_06`
- [x] `sfx_bathtub_exit_01`
- [x] `sfx_bathtub_exit_02`
- [x] `sfx_bathtub_exit_03`
- [x] `sfx_bathtub_exit_04`
- [x] `sfx_bathtub_exit_05`
- [x] `sfx_bathtub_exit_06`
- [x] `sfx_bathtub_place_01`
- [x] `sfx_bathtub_place_02`
- [x] `sfx_bathtub_place_03`
- [x] `sfx_bathtub_place_04`
- [x] `sfx_bathtub_place_05`
- [x] `sfx_bathtub_unlock`
- [x] `sfx_camera_move_lp`
- [x] `sfx_chainsaw_cut_01`
- [x] `sfx_chainsaw_cut_02`
- [x] `sfx_chainsaw_cut_03`
- [x] `sfx_chainsaw_cut_04`
- [x] `sfx_chainsaw_unlock`
- [x] `sfx_computer_loading_windows_appear_lp`
- [x] `sfx_computer_skipButton_click`
- [x] `sfx_cutscene_nuke_result_lp_st`
- [x] `sfx_data_overload_gameOver_1stPopUp_head`
- [x] `sfx_data_overload_gameOver_1stPopUp_lp`
- [x] `sfx_data_overload_gameOver_popUp_other_01`
- [x] `sfx_data_overload_gameOver_popUp_other_02`
- [x] `sfx_data_overload_gameOver_popUp_other_03`
- [x] `sfx_data_overload_gameOver_popUp_other_04`
- [x] `sfx_data_overload_gameOver_popUp_other_05`
- [x] `sfx_data_overload_gameOver_popUp_other_06`
- [x] `sfx_dynamite_activate`
- [x] `sfx_dynamite_explode_st`
- [x] `sfx_dynamite_place`
- [x] `sfx_dynamite_select`
- [x] `sfx_dynamite_unlock`
- [x] `sfx_eden_artifact_presence_lp`
- [x] `sfx_eden_artifact_reach_st`
- [x] `sfx_eden_artifact_thronglets_eyesGlow_st`
- [x] `sfx_eden_artifact_thronglets_glow_st`
- [x] `sfx_egg_fall_01`
- [x] `sfx_egg_impact_grass_01`
- [x] `sfx_factory_place_01`
- [x] `sfx_factory_place_02`
- [x] `sfx_factory_place_03`
- [x] `sfx_fire_extinguish_01`
- [x] `sfx_fire_extinguish_02`
- [x] `sfx_fire_extinguish_03`
- [x] `sfx_fire_extinguish_04`
- [x] `sfx_fire_extinguish_05`
- [x] `sfx_fire_lp_01`
- [x] `sfx_fire_start_01`
- [x] `sfx_fire_start_02`
- [x] `sfx_fire_start_03`
- [x] `sfx_fire_start_04`
- [x] `sfx_fire_start_05`
- [x] `sfx_fire_unlock`
- [x] `sfx_general_tool_grab`
- [x] `sfx_general_tool_use`
- [x] `sfx_general_unlock`
- [x] `sfx_glitch_special_dialUp`
- [x] `sfx_grabber_pickUp`
- [x] `sfx_grabber_release`
- [x] `sfx_grabber_unlock`
- [x] `sfx_hammer_hit_01`
- [x] `sfx_hammer_hit_02`
- [x] `sfx_hammer_hit_03`
- [x] `sfx_hammer_hit_04`
- [x] `sfx_hammer_unlock`
- [x] `sfx_healerHeart_activate_01`
- [x] `sfx_healerHeart_activate_02`
- [x] `sfx_healerHeart_activate_03`
- [x] `sfx_healerHeart_activate_04`
- [x] `sfx_healerHeart_activate_05`
- [x] `sfx_healerHeart_activate_06`
- [x] `sfx_healerHeart_grab`
- [x] `sfx_healerHeart_place`
- [x] `sfx_healerHeart_unlock`
- [x] `sfx_house_place_01`
- [x] `sfx_house_place_02`
- [x] `sfx_house_place_03`
- [x] `sfx_intro_linear01_console_st`
- [x] `sfx_item_buy`
- [x] `sfx_item_unlock_glitch_layer`
- [x] `sfx_ladybug_grab`
- [x] `sfx_ladybug_unlock`
- [x] `sfx_levelStart_eden_st`
- [x] `sfx_mine_place_01`
- [x] `sfx_mine_place_02`
- [x] `sfx_mine_place_03`
- [x] `sfx_monolith_appear`
- [x] `sfx_monolith_interact`
- [x] `sfx_mop_grab_01`
- [x] `sfx_mop_unlock`
- [x] `sfx_mop_use_01`
- [x] `sfx_mop_use_02`
- [x] `sfx_mop_use_03`
- [x] `sfx_mop_use_04`
- [x] `sfx_mop_use_05`
- [x] `sfx_mop_use_06`
- [x] `sfx_nuke_countdown_lp`
- [x] `sfx_nuke_explode`
- [x] `sfx_nuke_place`
- [x] `sfx_nuke_select`
- [x] `sfx_nuke_unlock`
- [x] `sfx_pickaxe_hit_01`
- [x] `sfx_pickaxe_hit_02`
- [x] `sfx_pickaxe_hit_03`
- [x] `sfx_pickaxe_hit_04`
- [x] `sfx_pickaxe_hit_05`
- [x] `sfx_pickaxe_hit_06`
- [x] `sfx_pickaxe_unlock`
- [x] `sfx_quietPopUp_musicGlitch`
- [x] `sfx_rock_break_01`
- [x] `sfx_rock_break_02`
- [x] `sfx_rock_break_04`
- [x] `sfx_rock_break_05`
- [x] `sfx_rock_break_06`
- [x] `sfx_rock_crack_01`
- [x] `sfx_rock_crack_02`
- [x] `sfx_rock_crack_03`
- [x] `sfx_rock_crack_04`
- [x] `sfx_rock_crack_05`
- [x] `sfx_rock_crack_06`
- [x] `sfx_roundabout_place_01`
- [x] `sfx_roundabout_place_02`
- [x] `sfx_roundabout_place_03`
- [x] `sfx_roundabout_start_01`
- [x] `sfx_roundabout_start_02`
- [x] `sfx_roundabout_start_03`
- [x] `sfx_roundabout_start_04`
- [x] `sfx_roundabout_unlock`
- [x] `sfx_sculpture_place`
- [x] `sfx_sculpture_select`
- [x] `sfx_superOre_drop_01`
- [x] `sfx_superOre_drop_02`
- [x] `sfx_superOre_drop_03`
- [x] `sfx_superOre_drop_04`
- [x] `sfx_superOre_lift_01`
- [x] `sfx_superOre_lift_02`
- [x] `sfx_superOre_lift_03`
- [x] `sfx_superOre_lift_04`
- [x] `sfx_superOre_lift_05`
- [x] `sfx_superOre_lift_06`
- [x] `sfx_teleport_appear`
- [x] `sfx_teleport_doorAppear`
- [x] `sfx_teleport_doorClose`
- [x] `sfx_teleport_galaxy_presence_lp`
- [x] `sfx_teleport_lp`
- [x] `sfx_teleport_thronglet_disappear`
- [x] `sfx_text_bubble_close`
- [x] `sfx_text_bubble_next`
- [x] `sfx_text_bubble_open`
- [x] `sfx_theatre_place_01`
- [x] `sfx_theatre_place_02`
- [x] `sfx_theatre_place_03`
- [x] `sfx_thonglePackage_close`
- [x] `sfx_thonglePackage_loading_lp`
- [x] `sfx_thonglePackage_open`
- [x] `sfx_thronglet_bones_drop_01`
- [x] `sfx_thronglet_bones_drop_02`
- [x] `sfx_thronglet_bones_drop_03`
- [x] `sfx_thronglet_bones_drop_04`
- [x] `sfx_thronglet_bones_drop_05`
- [x] `sfx_thronglet_bones_drop_06`
- [x] `sfx_thronglet_bones_grab_01`
- [x] `sfx_thronglet_bones_grab_02`
- [x] `sfx_thronglet_bones_grab_03`
- [x] `sfx_thronglet_bones_grab_04`
- [x] `sfx_thronglet_bones_grab_05`
- [x] `sfx_thronglet_bones_grab_06`
- [x] `sfx_thronglet_emoji_01`
- [x] `sfx_thronglet_eyeGlow`
- [x] `sfx_thronglet_lumber_drop_01`
- [x] `sfx_thronglet_lumber_drop_02`
- [x] `sfx_thronglet_lumber_drop_03`
- [x] `sfx_thronglet_lumber_drop_04`
- [x] `sfx_thronglet_lumber_drop_05`
- [x] `sfx_thronglet_lumber_drop_06`
- [x] `sfx_thronglet_lumber_grab_01`
- [x] `sfx_thronglet_lumber_grab_02`
- [x] `sfx_thronglet_lumber_grab_03`
- [x] `sfx_thronglet_lumber_grab_04`
- [x] `sfx_thronglet_lumber_grab_05`
- [x] `sfx_thronglet_lumber_grab_06`
- [x] `sfx_thronglet_speed_run_01`
- [x] `sfx_thronglet_speed_run_02`
- [x] `sfx_thronglet_speed_run_03`
- [x] `sfx_thronglet_speed_run_04`
- [x] `sfx_thronglet_speed_run_05`
- [x] `sfx_thronglet_speed_run_06`
- [x] `sfx_tree_apple_plant_01`
- [x] `sfx_tree_apple_plant_02`
- [x] `sfx_tree_apple_plant_03`
- [x] `sfx_tree_apple_plant_04`
- [x] `sfx_tree_apple_unlock`
- [x] `sfx_tree_stump_destroy_01`
- [x] `sfx_tree_stump_destroy_02`
- [x] `sfx_tree_stump_destroy_03`
- [x] `sfx_tree_stump_destroy_04`
- [x] `sfx_uplink_add_bomb`
- [x] `sfx_uplink_add_negative_01`
- [x] `sfx_uplink_add_negative_02`
- [x] `sfx_uplink_add_negative_03`
- [x] `sfx_uplink_add_positive_01`
- [x] `sfx_uplink_add_positive_02`
- [x] `sfx_uplink_add_positive_03`
- [x] `sfx_uplink_add_thronglet_multiple_lp_noHearts`
- [x] `sfx_uplink_add_thronglet_single_01`
- [x] `sfx_uplink_add_thronglet_single_02`
- [x] `sfx_uplink_add_thronglet_single_03`
- [x] `sfx_uplink_googlyEyes_appear`
- [x] `sfx_uplink_grab`
- [x] `sfx_uplink_place`
- [x] `sfx_uplink_unlock`
- [x] `sfx_water_splash_01`
- [x] `sfx_water_splash_02`
- [x] `sfx_water_splash_03`
- [x] `sfx_water_splash_04`

#### voice (37)

- [x] `vo_throng_sing_group_small_01`
- [x] `vo_throng_sing_group_small_02`
- [x] `vo_throng_sing_group_small_03`
- [x] `vo_throng_sing_group_small_04`
- [x] `vo_throng_sing_group_small_05`
- [x] `vo_throng_sing_group_small_06`
- [x] `vo_throng_sing_group_small_07`
- [x] `vo_throng_sing_group_small_08`
- [x] `vo_throng_sing_group_small_09`
- [x] `vo_throng_sing_group_small_10`
- [x] `vo_throng_sing_group_small_11`
- [x] `vo_throng_sing_group_small_12`
- [x] `vo_throng_sing_group_small_13`
- [x] `vo_thronglet_prrr_01`
- [x] `vo_thronglet_prrr_02`
- [x] `vo_thronglet_prrr_03`
- [x] `vo_thronglet_prrr_04`
- [x] `vo_thronglet_prrr_05`
- [x] `vo_thronglet_prrr_06`
- [x] `vo_thronglet_prrr_07`
- [x] `vo_thronglet_prrr_08`
- [x] `vo_thronglet_prrr_09`
- [x] `vo_thronglet_prrr_10`
- [x] `vo_thronglet_prrr_11`
- [x] `vo_thronglet_prrr_12`
- [x] `vo_thronglet_prrr_13`
- [x] `vo_thronglet_sing_01`
- [x] `vo_thronglet_sing_02`
- [x] `vo_thronglet_sing_03`
- [x] `vo_thronglet_sing_04`
- [x] `vo_thronglet_sing_05`
- [x] `vo_thronglet_sing_06`
- [x] `vo_thronglet_upset_04`
- [x] `vo_thronglet_upset_06`
- [x] `vo_thronglet_upset_09`
- [x] `vo_thronglet_upset_11`
- [x] `vo_thronglet_upset_12`

#### ui (33)

- [x] `ui_act2_tutorial_window_close`
- [x] `ui_act2_tutorial_window_lp`
- [x] `ui_act2_tutorial_window_open`
- [x] `ui_click_messy`
- [x] `ui_click_messy_0`
- [x] `ui_console_new_line_01`
- [x] `ui_console_new_line_02`
- [x] `ui_console_new_line_03`
- [x] `ui_console_new_line_04`
- [x] `ui_console_prompt`
- [x] `ui_console_select`
- [x] `ui_dialogue_frame_in_01`
- [x] `ui_dialogue_frame_in_02`
- [x] `ui_dialogue_frame_in_03`
- [x] `ui_dialogue_frame_in_04`
- [x] `ui_dialogue_frame_in_05`
- [x] `ui_dialogue_frame_in_06`
- [x] `ui_dialogue_frame_in_07`
- [x] `ui_dialogue_frame_out_01`
- [x] `ui_dialogue_frame_out_02`
- [x] `ui_dialogue_frame_out_03`
- [x] `ui_dialogue_frame_out_04`
- [x] `ui_dialogue_frame_out_05`
- [x] `ui_dialogue_frame_out_06`
- [x] `ui_dialogue_frame_out_07`
- [x] `ui_dialogue_frame_out_08`
- [x] `ui_droplet_up`
- [x] `ui_error`
- [x] `ui_fm_bump`
- [x] `ui_game_continue`
- [x] `ui_game_continue_broken`
- [x] `ui_slide_a`
- [x] `ui_tool_unavailable`

#### ambience (14)

- [x] `ambBed_act1n2_barrenWind`
- [x] `ambBed_act1n2_softWindBirds_lp`
- [x] `ambBed_act3_lp`
- [x] `ambScatter_act1n2_bird_01`
- [x] `ambScatter_act1n2_bird_02`
- [x] `ambScatter_act1n2_bird_03`
- [x] `ambScatter_act1n2_bird_04`
- [x] `ambScatter_act1n2_bird_05`
- [x] `ambScatter_act1n2_bird_06`
- [x] `ambScatter_act1n2_bird_07`
- [x] `ambScatter_act1n2_bird_08`
- [x] `amb_spot_market_lp`
- [x] `amb_spot_mine_lp`
- [x] `amb_spot_pollution`

#### music (12)

- [x] `act_ii_intro_welcome_progress_nobpm_nobar`
- [x] `code_layer_in_a`
- [x] `code_layer_loop_120bpm_23bar`
- [x] `code_layer_out_a`
- [x] `fieldwork_140bpm_108bar`
- [x] `monolith_reveal_nobeat_nobar`
- [x] `thronglets_nuked_nobpm_nobar`
- [x] `thronglets_title_theme_180bpm_24bar`
- [x] `tnt_multmel_108bbpm_88bar`
- [x] `venice_three_84dot5bpm_58bar`
- [x] `wasteland_intro_oneshot`
- [x] `wasteland_one_160bpm_134bar`

#### other (20)

- [x] `WaterSplashBeep`
- [x] `apple_chomps`
- [x] `ball_kick_a`
- [x] `deflesh_a`
- [x] `egg_crack`
- [x] `egg_hatch`
- [x] `hatch_success_stinger`
- [x] `mitosis_small_pop`
- [x] `thronglet_crush`
- [x] `thronglet_glitch_a`
- [x] `thronglet_glitch_b`
- [x] `thronglet_glitch_c`
- [x] `thronglet_glitch_d`
- [x] `thronglet_glitch_e`
- [x] `thronglet_jump_megafm`
- [x] `thronglet_scrub_a`
- [x] `throngletville_amb_st`
- [x] `tree_chop`
- [x] `tree_chop__01`
- [x] `tree_chop__02`

## Videos

### `references/Assets/VideoClip/`

- [c] `ConsoleText.m4v`
- [x] `SEQ_1.5.mp4` → `resources/video/SEQ_1.5.ogv` (`MOV_01`)
- [x] `SEQ_2.1.mp4` → `resources/video/SEQ_2.1.ogv` (`MOV_02`)
- [x] `SEQ_3.4.mp4` → `resources/video/SEQ_3.4.ogv` (`MOV_03`)
- [x] `SEQ_4.2.mp4` → `resources/video/SEQ_4.2.ogv` (`MOV_04`)
- [x] `SEQ_5.3.mp4` → `resources/video/SEQ_5.3.ogv` (`MOV_05`)
- [x] `SEQ_6.2.mp4` → `resources/video/SEQ_6.2.ogv` (`MOV_06`)
- [x] `SEQ_7.3.mp4` → `resources/video/SEQ_7.3.ogv` (`MOV_07`)
- [x] `SEQ_8.3.mp4` → `resources/video/SEQ_8.3.ogv` (`MOV_08`)

### Extra in `resources/video/` (not in VideoClip dump)

- [x] `tuckersoft_logo_30fps_1MB.ogv` (boot / title)

## FX / VFX textures

### Ref `Texture2D` FX-like sheets

- [x] `FX_CleanSparkles_Spritesheet.png` → spark / clean FX
- [x] `FX_SoapBubblesLight_Spritesheet.png` → bubble_* / suds world_cells
- [x] `FX_SoapBubbles_Spritesheet.png` → bubble_* / suds world_cells
- [x] `FX_WaterSplash_Spritesheet.png` → splash_*
- [c] `Glitch_2.png` — superseded by `Glitch_Animation_Spritesheet` → `glitch_*` cells
- [c] `Glitch_3.png`
- [x] `Glitch_Animation_Spritesheet.png` → glitch_*
- [x] `Hand_PickUp_Spritesheet.png` → player grab hand
- [ ] `TEMP_FX_AxeChop.png` — chop uses `sfx_*` + tool anim, no this sprite yet
- [ ] `TEMP_FX_HammerBlow.png` - same situations as the axe
- [c] `T_Epilogue_BloodVessels.png`
- [x] `T_FireBlob_8x1.png` → fire_blob_*
- [x] `T_FireSprites_Color_16x1.png` → fire_fx_*
- [c] `T_Glitch_0.png` — screen glitch is `GlitchOverlay` shader, not these textures
- [c] `T_Glitch_Artifact.png`
- [c] `T_Glitch_Green.png`
- [c] `T_Glitch_Green_02.png`
- [c] `T_Glitch_RGBA_05.png`
- [c] `T_Glitch_White_01.png`
- [c] `T_Minisparkles.png` — clean FX uses `FX_CleanSparkles` / `spark.png` (`AssetFrames.SPARK`)
- [c] `T_Monolith_Ground_Glitch_Shape.png` — epilogue / ground artifact path not shipped
- [ ] `T_WaterSplash_10x1_01.png` — need to be replaced by `FX_WaterSplash_Spritesheet` → `splash_*`
- [x] `Tile_Glitch_Anim_Spritesheet.png` → tile_glitch_*
- [ ] `UI_Toolbar_GlowB_Spritesheet.png` — needed for market new items, they are saw for the first time this wouldn't be displayed
- [c] `UnitySplash-HolographicTrackingLoss.png`

### Runtime FX cells (`resources/sprites/world/world_cells/`)

- [x] `bubble_0.png`
- [x] `bubble_1.png`
- [x] `bubble_2.png`
- [x] `bubble_light_0.png`
- [x] `bubble_light_1.png`
- [x] `bubble_light_2.png`
- [x] `fire_blob_0.png`
- [x] `fire_blob_1.png`
- [x] `fire_blob_2.png`
- [x] `fire_blob_3.png`
- [x] `fire_blob_4.png`
- [x] `fire_blob_5.png`
- [x] `fire_blob_6.png`
- [x] `fire_blob_7.png`
- [x] `fire_fx_0.png`
- [x] `fire_fx_1.png`
- [x] `fire_fx_10.png`
- [x] `fire_fx_11.png`
- [x] `fire_fx_12.png`
- [x] `fire_fx_13.png`
- [x] `fire_fx_14.png`
- [x] `fire_fx_2.png`
- [x] `fire_fx_3.png`
- [x] `fire_fx_4.png`
- [x] `fire_fx_5.png`
- [x] `fire_fx_6.png`
- [x] `fire_fx_7.png`
- [x] `fire_fx_8.png`
- [x] `fire_fx_9.png`
- [x] `fire_ground_0.png`
- [x] `fire_ground_1.png`
- [x] `fire_ground_2.png`
- [x] `fire_ground_3.png`
- [x] `fire_icon.png`
- [x] `glitch_0.png`
- [x] `glitch_1.png`
- [x] `glitch_2.png`
- [x] `spark.png`
- [x] `splash_0.png`
- [x] `splash_1.png`
- [x] `splash_2.png`
- [x] `suds.png`
- [x] `tile_glitch_0.png`
- [x] `tile_glitch_1.png`
- [x] `tile_glitch_2.png`
- [x] `tile_glitch_3.png`

Missing vs intro rock drop ref: dust cloud / lift shadow (`Throng_Prop_Shadow_A` packed, unused).

## Structures / buildings (runtime)

43 PNGs in `resources/structures/buildings/`:

- [x] `apple.png`
- [x] `dwell.png`
- [x] `dwell_active.png`
- [x] `dwell_goo.png`
- [x] `factory.png`
- [x] `factory2.png`
- [x] `factory2_active.png`
- [x] `factory2_goo.png`
- [x] `factory_active.png`
- [x] `factory_goo.png`
- [x] `fancy.png`
- [x] `fancy_active.png`
- [x] `fancy_goo.png`
- [x] `flower.png`
- [x] `flower_0.png`
- [x] `flower_1.png`
- [x] `flower_2.png`
- [x] `flower_3.png`
- [x] `flower_4.png`
- [x] `flower_5.png`
- [x] `flower_6.png`
- [x] `market.png`
- [x] `mine.png`
- [x] `mine2.png`
- [x] `mine2_active.png`
- [x] `mine2_goo.png`
- [x] `mine_active.png`
- [x] `mine_goo.png`
- [x] `round.png`
- [x] `round_0.png`
- [x] `round_1.png`
- [x] `round_2.png`
- [x] `round_3.png`
- [x] `round_4.png`
- [x] `round_5.png`
- [x] `round_6.png`
- [x] `round_7.png`
- [x] `statue.png`
- [x] `theatre.png`
- [x] `theatre_active.png`
- [x] `theatre_goo.png`
- [x] `tub.png`
- [x] `wood.png`
