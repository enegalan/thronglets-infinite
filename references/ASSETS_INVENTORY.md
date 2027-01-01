# Assets inventory

Full list: `references/` quarry vs `resources/` + code usage.
Marks: `[x]` used · `[ ]` open (packed or not; intend to wire / still missing — each line must say why) · `[~]` partial (something works, not finished — each line must say why) · `[c]` cancelled / evidence-only.

Generated 2026-12-13 from disk + `ThrongClips` / `ThrongAnimFrames` / `throng_cinematics` / `media_controller`. Audio heard-vs-banked audit 2026-12-14 (`sfx_queue` / `media.play` / `_loop_bed`).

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
- [x] `Throng_Prop_Shadow_A` — ground shadow under every standing thronglet (`world_actor_sync.push_throng_shadow`)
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

Ref dump: `372` · Copied to `resources/audio/`: `339` · In `sfx_bank` / beds: `339` · In resources but not banked: `0` · Ref-only (not copied): `33`

**Marks for audio:** `[x]` heard in play (has `play()` / `sfx_queue` / `_loop_bed` caller) · `[~]` banked only (in `sfx_bank` or loose basename, never triggered) · `[c]` ref-only / out of scope.

Playback paths: sim `sfx_queue` → `Main` → `media.play(key)` · UI `media.play` · beds `_loop_bed` in `sync_music` / `_sync_spot_amb` · named loops `sync_world_loops` / `start_code_layer` (bypass bank keys).

Heard files: **291** · Banked-only files: **0**.

Audited 2026-12-31 against `media_controller` + `sfx_queue` / `media.play` call sites.

### Ref-only (not in `resources/audio/`) — full-game / endgame, out of Infinite scope `[c]`

- [c] `actIII_millions_oneshot_A`
- [c] `actIII_millions_oneshot_B`
- [c] `actIII_millions_oneshot_C`
- [c] `amb_spot_mountainVoidOpening_lp`
- [c] `ambBed_act1n2_barrenWind` — waste amb; Infinite has no waste bed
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
- [c] `thronglets_megafm_b_140bpm_88bar_0` – same as `thronglets_megafm_b_140bpm_88bar`
- [c] `toward_the_artifact_140bpm_208bar`
- [c] `wasteland_intro_oneshot` — waste enter sting; Infinite has no waste bed
- [c] `wasteland_one_160bpm_134bar` — waste music; Infinite has no waste bed
- [c] `wasteland_part_two_160bpm_156bar`

### Heard — play keys / beds (what runtime actually triggers)

#### Beds (`_loop_bed`)

- [x] `thronglets_title_theme_180bpm_24bar` — title music (`_play_biome_bed`)
- [x] `fieldwork_140bpm_108bar` — field music (`_play_field_music`)
- [x] `thronglets_megafm_a_140bpm_72bar` — field music (`_play_field_music`)
- [x] `thronglets_megafm_b_140bpm_88bar` — field music (`_play_field_music`)
- [x] `ambBed_act1n2_softWindBirds_lp` — field amb (`_play_biome_bed`)
- [x] `amb_spot_mine_lp` — spot mine (`_sync_spot_amb`)
- [x] `amb_spot_market_lp` — spot market (`_sync_spot_amb`)
- [x] `amb_spot_pollution` — spot pollution (`_sync_spot_amb`)

#### Gameplay (`sfx_queue` → `media.play`)

- [x] `apple` — core/sim/agent_tick.gd
- [x] `ball` — core/sim/item_physics.gd
- [x] `bird` — media_controller.tick_birds
- [x] `bone_drop` — core/sim/player_tools.gd
- [x] `bone_grab` — core/sim/player_tools.gd
- [x] `bones` — core/sim/world_entities.gd
- [x] `chop` — core/sim/player_tools.gd
- [x] `crush` — core/sim/world_entities.gd
- [x] `deflesh` — core/sim/world_entities.gd
- [x] `egg_crack` — core/sim/egg_hatch.gd
- [x] `egg_fall` — core/sim/world_entities.gd
- [x] `egg_hatch` — core/sim/egg_hatch.gd
- [x] `egg_land` — core/sim/egg_hatch.gd
- [x] `explode` — core/sim/player_tools.gd
- [x] `fire_out` — core/sim/player_tools.gd
- [x] `fire_start` — core/sim/world_entities.gd
- [x] `grab` — core/sim/player_tools.gd
- [x] `hammer` — core/sim/player_tools.gd
- [x] `hatch` — core/sim/egg_hatch.gd
- [x] `heal` — core/sim/world_tick.gd
- [x] `mitosis` — core/sim/agent_tick.gd
- [x] `monolith` — core/sim/dialogue.gd
- [x] `monolith_in` — core/sim/dialogue.gd
- [x] `mop` — core/sim/player_tools.gd
- [x] `nuke` — core/sim/player_tools.gd
- [x] `pick` — core/sim/player_tools.gd
- [x] `release` — core/sim/player_tools.gd
- [x] `rock_break` — core/sim/player_tools.gd
- [x] `rock_crack` — core/sim/player_tools.gd
- [x] `rock_drop` — core/sim/world_tick.gd
- [x] `rock_lift` — core/sim/player_tools.gd
- [x] `round_start` — core/sim/agent_tick.gd
- [x] `saw` — core/sim/player_tools.gd
- [x] `scrub` — core/sim/player_tools.gd
- [x] `speed` — core/sim/dialogue.gd
- [x] `splash` — core/sim/item_physics.gd
- [x] `stump` — core/sim/player_tools.gd
- [x] `superore` — core/sim/player_tools.gd
- [x] `talk` — core/sim/dialogue.gd
- [x] `tnt_arm` — core/sim/player_tools.gd
- [x] `tnt_place` — core/sim/player_tools.gd
- [x] `tub_in` — core/sim/agent_tick.gd
- [x] `tub_out` — core/sim/building_sim.gd
- [x] `uplink` — core/sim/agent_tick.gd
- [x] `wood_drop` — core/sim/player_tools.gd
- [x] `wood_grab` — core/sim/player_tools.gd

#### Place (`_place_sfx`)

- [x] `place` — core/sim/player_tools.gd
- [x] `place_apple` — core/sim/player_tools.gd
- [x] `place_factory` — core/sim/player_tools.gd
- [x] `place_house` — core/sim/player_tools.gd
- [x] `place_mine` — core/sim/player_tools.gd
- [x] `place_round` — core/sim/player_tools.gd
- [x] `place_statue` — core/sim/player_tools.gd
- [x] `place_theatre` — core/sim/player_tools.gd
- [x] `place_tub` — core/sim/player_tools.gd

#### Unlock

- [x] `unlock` — unlock fallback
- [x] `unlock_apple_tree` — unlock grant
- [x] `unlock_axe` — unlock grant
- [x] `unlock_bathtub` — unlock grant
- [x] `unlock_bug` — unlock grant
- [x] `unlock_chainsaw` — unlock grant
- [x] `unlock_fire` — unlock grant
- [x] `unlock_grabber` — unlock grant
- [x] `unlock_hammer` — unlock grant
- [x] `unlock_mop` — unlock grant
- [x] `unlock_nuke` — unlock grant
- [x] `unlock_pickaxe` — unlock grant
- [x] `unlock_roundabout` — unlock grant
- [x] `unlock_tnt` — unlock grant

#### Voice (`ThrongSfx`)

- [x] `voice_prrr` — core/sim/dialogue.gd
- [x] `voice_sing` — core/sim/dialogue.gd
- [x] `voice_upset` — core/sim/dialogue.gd

#### UI / console

- [x] `console` — presentation/Main.gd
- [x] `console_select` — presentation/hud/console_ui.gd
- [x] `dialogue_in` — presentation/hud/console_ui.gd
- [x] `dialogue_out` — presentation/hud/console_ui.gd
- [x] `error` — core/sim/player_tools.gd
- [x] `gameover` — presentation/flow/game_flow_ui.gd
- [x] `locked` — core/sim/player_tools.gd
- [x] `ui` — core/sim/dialogue.gd
- [x] `ui_game_continue` — presentation/title/title_screen.gd

#### Stingers

- [x] `monolith_reveal` — core/sim/dialogue.gd
- [x] `nuked` — core/sim/player_tools.gd

### Banked-only decision plan

For every `[~]` file below: pick one action. Proposed defaults:

| Verdict | Meaning |
| ------- | ------- |
| **WIRE** | Hook now — gameplay/UI already exists; add short bank key + one call site |
| **CANCEL** | Move to `[c]` — Infinite out of scope / superseded; keep file on disk or delete later |

Counts: **WIRE 0 remaining** · **CANCEL 35** · still banked-only **0** · newly heard **27**.

#### WIRE (hook into existing play)

##### Tools / place / select

- [x] `sfx_general_tool_grab` — kit drag start (`tool_grab`)
- [x] `sfx_mop_grab_01` — select mop (`mop_grab`)
- [x] `sfx_ladybug_grab` — select bug (`bug_grab`)
- [c] `sfx_dynamite_select` — We are not implementing nuke
- [c] `sfx_nuke_select` — We are not implementing nuke
- [c] `sfx_nuke_place` — We are not implementing nuke
- [c] `sfx_nuke_countdown_lp` — We are not implementing nuke
- [x] `sfx_sculpture_select` — select sculpture (`statue_select`)
- [c] `sfx_healerHeart_grab` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_place` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_unlock` — Curer is out of scope for Infinite
- [x] `sfx_item_buy` — market buy success (`buy`)

##### Uplink (beyond current `uplink` negatives)

- [c] `sfx_uplink_grab` — Don't know what it is this uplink
- [c] `sfx_uplink_place` — Don't know what it is this uplink
- [c] `sfx_uplink_unlock` — Don't know what it is this uplink
- [c] `sfx_uplink_add_bomb` — Don't know what it is this uplink
- [c] `sfx_uplink_googlyEyes_appear` — Don't know what it is this uplink
- [c] `sfx_uplink_add_thronglet_multiple_lp_noHearts` — Don't know what it is this uplink

##### Fire / glitch / throng accents

- [x] `sfx_fire_lp_01` — loop while any fire is active
- [c] `sfx_glitch_special_dialUp` — **CANCEL**
- [x] `thronglet_glitch_a` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_b` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_c` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_d` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_e` — pool on `sim.glitch_t` start (`glitch`)
- [x] `sfx_thronglet_emoji_01` — icon bark appear (`emoji`)
- [x] `sfx_thronglet_eyeGlow` — possessed glitch threshold (`eye_glow`)
- [x] `thronglet_jump_megafm` — unlock celebrate (`jump`)
- [x] `sfx_item_unlock_glitch_layer` — corrupted unlock card (`unlock_glitch`)
- [x] `sfx_quietPopUp_musicGlitch` — discovery window burst

##### Bubbles / camera / nuke aftermath

- [x] `sfx_text_bubble_close` — talk/console dismiss (`bubble_close`)
- [x] `sfx_text_bubble_next` — console line advance and tutorial bubble tap (`bubble_next`)
- [x] `sfx_camera_move_lp` — loop while WASD or drag pan moves the camera
- [c] `sfx_cutscene_nuke_result_lp_st` — We are not implementing nuke

##### Music stingers / beds (empty `_play_biome_stinger` today)

- [c] `act_ii_intro_welcome_progress_nobpm_nobar`
- [c] `tnt_multmel_108bbpm_88bar` — We are not implementing TNT
- [x] `code_layer_in_a` — console open
- [x] `code_layer_loop_120bpm_23bar` — loop while the console is open
- [x] `code_layer_out_a` — console close

##### UI / boot / Act II tutorial window

- [x] `ui_slide_a` — kit/settings slide and wood sign in/out (`ui_slide`)
- [x] `ui_fm_bump` — volume slider / +/- (`ui_fm_bump`)
- [x] `ui_droplet_up` — need card open (`ui_droplet`)
- [x] `ui_click_messy_0` — via `ui` pool with `ui_click_messy`
- [c] `ui_game_continue_broken` — no broken-save continue UI
- [c] `ui_act2_tutorial_window_open` — no Act II tutorial modal
- [c] `ui_act2_tutorial_window_close` — no Act II tutorial modal
- [c] `ui_act2_tutorial_window_lp` — no Act II tutorial modal
- [c] `sfx_intro_linear01_console_st` — no intro console sting
- [c] `sfx_computer_skipButton_click` — boot skip is click-anywhere, no skip button
- [c] `sfx_computer_loading_windows_appear_lp` — no boot loading windows

#### CANCEL (mark `[c]` — out of Infinite / superseded)

##### Eden / artifact

- [c] `sfx_eden_artifact_presence_lp` — **CANCEL**: eden / artifact endgame — INVENTORY [c]
- [c] `sfx_eden_artifact_reach_st` — **CANCEL**: eden / artifact endgame
- [c] `sfx_eden_artifact_thronglets_eyesGlow_st` — **CANCEL**: eden / artifact endgame
- [c] `sfx_eden_artifact_thronglets_glow_st` — **CANCEL**: eden / artifact endgame
- [c] `sfx_levelStart_eden_st` — **CANCEL**: eden level start — out of Infinite

##### Teleport / portal

- [c] `sfx_teleport_appear` — **CANCEL**: teleport / portal arc — INVENTORY [c]
- [c] `sfx_teleport_doorAppear` — **CANCEL**: teleport / portal arc
- [c] `sfx_teleport_doorClose` — **CANCEL**: teleport / portal arc
- [c] `sfx_teleport_galaxy_presence_lp` — **CANCEL**: teleport / galaxy — out of Infinite
- [c] `sfx_teleport_lp` — **CANCEL**: teleport loop
- [c] `sfx_teleport_thronglet_disappear` — **CANCEL**: teleport disappear

##### THRONG.PACKAGE / Act3 / Venice leftovers

- [c] `sfx_thonglePackage_close` — **CANCEL**: THRONG.PACKAGE panel — INVENTORY [c]
- [c] `sfx_thonglePackage_loading_lp` — **CANCEL**: THRONG.PACKAGE panel
- [c] `sfx_thonglePackage_open` — **CANCEL**: THRONG.PACKAGE panel
- [c] `ambBed_act3_lp` — **CANCEL**: Act 3 amb bed — CAPTCHA/Maw/Act3 [c]
- [c] `throngletville_amb_st` — **CANCEL**: Throngletville splash / endgame town sting
- [c] `venice_three_84dot5bpm_58bar` — **CANCEL**: Venice full track; boot already covered
- [c] `WaterSplashBeep` — **CANCEL**: debug/beep leftover; splash uses `sfx_water_splash_*`
- [c] `sfx_healerHeart_grab` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_place` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_unlock` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_01` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_02` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_03` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_04` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_05` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_06` — Curer is out of scope for Infinite
- [c] `sfx_glitch_special_dialUp` — **CANCEL**
- [c] `ui_game_continue_broken` — no broken-save continue UI
- [c] `ui_act2_tutorial_window_open` — no Act II tutorial modal
- [c] `ui_act2_tutorial_window_close` — no Act II tutorial modal
- [c] `ui_act2_tutorial_window_lp` — no Act II tutorial modal
- [c] `sfx_computer_skipButton_click` — boot skip is click-anywhere, no skip button
- [c] `sfx_computer_loading_windows_appear_lp` — no boot loading windows
- [c] `sfx_intro_linear01_console_st` — no intro console sting

### Files in `resources/audio/`

Each stem: `[x]` heard · `[~]` banked only (see decision plan: **WIRE** / **CANCEL**) · `[c]` cancelled.

#### sfx (224; heard 186, banked-only 0)

- [x] `sfx_axe_unlock` — via `unlock_axe`
- [x] `sfx_bathtub_enter_01` — via `tub_in`
- [x] `sfx_bathtub_enter_02` — via `tub_in`
- [x] `sfx_bathtub_enter_03` — via `tub_in`
- [x] `sfx_bathtub_enter_04` — via `tub_in`
- [x] `sfx_bathtub_enter_05` — via `tub_in`
- [x] `sfx_bathtub_enter_06` — via `tub_in`
- [x] `sfx_bathtub_exit_01` — via `tub_out`
- [x] `sfx_bathtub_exit_02` — via `tub_out`
- [x] `sfx_bathtub_exit_03` — via `tub_out`
- [x] `sfx_bathtub_exit_04` — via `tub_out`
- [x] `sfx_bathtub_exit_05` — via `tub_out`
- [x] `sfx_bathtub_exit_06` — via `tub_out`
- [x] `sfx_bathtub_place_01` — via `place_tub`
- [x] `sfx_bathtub_place_02` — via `place_tub`
- [x] `sfx_bathtub_place_03` — via `place_tub`
- [x] `sfx_bathtub_place_04` — via `place_tub`
- [x] `sfx_bathtub_place_05` — via `place_tub`
- [x] `sfx_bathtub_unlock` — via `unlock_bathtub`
- [x] `sfx_camera_move_lp` — loop while WASD or drag pan moves the camera
- [x] `sfx_chainsaw_cut_01` — via `saw`
- [x] `sfx_chainsaw_cut_02` — via `saw`
- [x] `sfx_chainsaw_cut_03` — via `saw`
- [x] `sfx_chainsaw_cut_04` — via `saw`
- [x] `sfx_chainsaw_unlock` — via `unlock_chainsaw`
- [c] `sfx_computer_loading_windows_appear_lp` — no boot loading windows
- [c] `sfx_computer_skipButton_click` — boot skip is click-anywhere, no skip button
- [c] `sfx_cutscene_nuke_result_lp_st` — We are not implementing nuke
- [x] `sfx_data_overload_gameOver_1stPopUp_head` — via `gameover`
- [x] `sfx_data_overload_gameOver_1stPopUp_lp` — via `gameover`
- [x] `sfx_data_overload_gameOver_popUp_other_01` — via `gameover`
- [x] `sfx_data_overload_gameOver_popUp_other_02` — via `gameover`
- [x] `sfx_data_overload_gameOver_popUp_other_03` — via `gameover`
- [x] `sfx_data_overload_gameOver_popUp_other_04` — via `gameover`
- [x] `sfx_data_overload_gameOver_popUp_other_05` — via `gameover`
- [x] `sfx_data_overload_gameOver_popUp_other_06` — via `gameover`
- [x] `sfx_dynamite_activate` — via `tnt_arm`
- [x] `sfx_dynamite_explode_st` — via `explode`
- [x] `sfx_dynamite_place` — via `tnt_place`
- [c] `sfx_dynamite_select` — We are not implementing nuke
- [x] `sfx_dynamite_unlock` — via `unlock_tnt`
- [c] `sfx_eden_artifact_presence_lp` — **CANCEL**: eden / artifact endgame — INVENTORY [c]
- [c] `sfx_eden_artifact_reach_st` — **CANCEL**: eden / artifact endgame
- [c] `sfx_eden_artifact_thronglets_eyesGlow_st` — **CANCEL**: eden / artifact endgame
- [c] `sfx_eden_artifact_thronglets_glow_st` — **CANCEL**: eden / artifact endgame
- [x] `sfx_egg_fall_01` — via `egg_fall`
- [x] `sfx_egg_impact_grass_01` — via `egg_land`
- [x] `sfx_factory_place_01` — via `place_factory`
- [x] `sfx_factory_place_02` — via `place_factory`
- [x] `sfx_factory_place_03` — via `place_factory`
- [x] `sfx_fire_extinguish_01` — via `fire_out`
- [x] `sfx_fire_extinguish_02` — via `fire_out`
- [x] `sfx_fire_extinguish_03` — via `fire_out`
- [x] `sfx_fire_extinguish_04` — via `fire_out`
- [x] `sfx_fire_extinguish_05` — via `fire_out`
- [x] `sfx_fire_lp_01` — loop while any fire is active
- [x] `sfx_fire_start_01` — via `fire_start`
- [x] `sfx_fire_start_02` — via `fire_start`
- [x] `sfx_fire_start_03` — via `fire_start`
- [x] `sfx_fire_start_04` — via `fire_start`
- [x] `sfx_fire_start_05` — via `fire_start`
- [x] `sfx_fire_unlock` — via `unlock_fire`
- [x] `sfx_general_tool_grab` — kit drag start (`tool_grab`)
- [x] `sfx_general_tool_use` — via `place`
- [x] `sfx_general_unlock` — via `unlock`
- [c] `sfx_glitch_special_dialUp` — **CANCEL**
- [x] `sfx_grabber_pickUp` — via `grab`
- [x] `sfx_grabber_release` — via `release`
- [x] `sfx_grabber_unlock` — via `unlock_grabber`
- [x] `sfx_hammer_hit_01` — via `hammer`
- [x] `sfx_hammer_hit_02` — via `hammer`
- [x] `sfx_hammer_hit_03` — via `hammer`
- [x] `sfx_hammer_hit_04` — via `hammer`
- [x] `sfx_hammer_unlock` — via `unlock_hammer`
- [c] `sfx_healerHeart_activate_01` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_02` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_03` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_04` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_05` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_activate_06` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_grab` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_place` — Curer is out of scope for Infinite
- [c] `sfx_healerHeart_unlock` — Curer is out of scope for Infinite
- [x] `sfx_house_place_01` — via `place_house`
- [x] `sfx_house_place_02` — via `place_house`
- [x] `sfx_house_place_03` — via `place_house`
- [c] `sfx_intro_linear01_console_st` — no intro console sting
- [x] `sfx_item_buy` — market buy success (`buy`)
- [x] `sfx_item_unlock_glitch_layer` — corrupted unlock card (`unlock_glitch`)
- [x] `sfx_ladybug_grab` — select bug (`bug_grab`)
- [x] `sfx_ladybug_unlock` — via `unlock_bug`
- [c] `sfx_levelStart_eden_st` — **CANCEL**: eden level start — out of Infinite
- [x] `sfx_mine_place_01` — via `place_mine`
- [x] `sfx_mine_place_02` — via `place_mine`
- [x] `sfx_mine_place_03` — via `place_mine`
- [x] `sfx_monolith_appear` — via `monolith_in`
- [x] `sfx_monolith_interact` — via `monolith`
- [x] `sfx_mop_grab_01` — select mop (`mop_grab`)
- [x] `sfx_mop_unlock` — via `unlock_mop`
- [x] `sfx_mop_use_01` — via `mop`
- [x] `sfx_mop_use_02` — via `mop`
- [x] `sfx_mop_use_03` — via `mop`
- [x] `sfx_mop_use_04` — via `mop`
- [x] `sfx_mop_use_05` — via `mop`
- [x] `sfx_mop_use_06` — via `mop`
- [c] `sfx_nuke_countdown_lp` — We are not implementing nuke
- [x] `sfx_nuke_explode` — via `nuke`
- [c] `sfx_nuke_place` — We are not implementing nuke
- [c] `sfx_nuke_select` — We are not implementing nuke
- [x] `sfx_nuke_unlock` — via `unlock_nuke`
- [x] `sfx_pickaxe_hit_01` — via `pick`
- [x] `sfx_pickaxe_hit_02` — via `pick`
- [x] `sfx_pickaxe_hit_03` — via `pick`
- [x] `sfx_pickaxe_hit_04` — via `pick`
- [x] `sfx_pickaxe_hit_05` — via `pick`
- [x] `sfx_pickaxe_hit_06` — via `pick`
- [x] `sfx_pickaxe_unlock` — via `unlock_pickaxe`
- [x] `sfx_quietPopUp_musicGlitch` — discovery window burst
- [x] `sfx_rock_break_01` — via `rock_break`
- [x] `sfx_rock_break_02` — via `rock_break`
- [x] `sfx_rock_break_04` — via `rock_break`
- [x] `sfx_rock_break_05` — via `rock_break`
- [x] `sfx_rock_break_06` — via `rock_break`
- [x] `sfx_rock_crack_01` — via `rock_crack`
- [x] `sfx_rock_crack_02` — via `rock_crack`
- [x] `sfx_rock_crack_03` — via `rock_crack`
- [x] `sfx_rock_crack_04` — via `rock_crack`
- [x] `sfx_rock_crack_05` — via `rock_crack`
- [x] `sfx_rock_crack_06` — via `rock_crack`
- [x] `sfx_roundabout_place_01` — via `place_round`
- [x] `sfx_roundabout_place_02` — via `place_round`
- [x] `sfx_roundabout_place_03` — via `place_round`
- [x] `sfx_roundabout_start_01` — via `round_start`
- [x] `sfx_roundabout_start_02` — via `round_start`
- [x] `sfx_roundabout_start_03` — via `round_start`
- [x] `sfx_roundabout_start_04` — via `round_start`
- [x] `sfx_roundabout_unlock` — via `unlock_roundabout`
- [x] `sfx_sculpture_place` — via `place_statue`
- [x] `sfx_sculpture_select` — select sculpture (`statue_select`)
- [x] `sfx_superOre_drop_01` — via `rock_drop`, `superore`
- [x] `sfx_superOre_drop_02` — via `rock_drop`, `superore`
- [x] `sfx_superOre_drop_03` — via `rock_drop`, `superore`
- [x] `sfx_superOre_drop_04` — via `rock_drop`, `superore`
- [x] `sfx_superOre_lift_01` — via `rock_lift`, `superore`
- [x] `sfx_superOre_lift_02` — via `rock_lift`, `superore`
- [x] `sfx_superOre_lift_03` — via `rock_lift`, `superore`
- [x] `sfx_superOre_lift_04` — via `rock_lift`, `superore`
- [x] `sfx_superOre_lift_05` — via `rock_lift`, `superore`
- [x] `sfx_superOre_lift_06` — via `rock_lift`, `superore`
- [c] `sfx_teleport_appear` — **CANCEL**: teleport / portal arc — INVENTORY [c]
- [c] `sfx_teleport_doorAppear` — **CANCEL**: teleport / portal arc
- [c] `sfx_teleport_doorClose` — **CANCEL**: teleport / portal arc
- [c] `sfx_teleport_galaxy_presence_lp` — **CANCEL**: teleport / galaxy — out of Infinite
- [c] `sfx_teleport_lp` — **CANCEL**: teleport loop
- [c] `sfx_teleport_thronglet_disappear` — **CANCEL**: teleport disappear
- [x] `sfx_text_bubble_close` — talk/console dismiss (`bubble_close`)
- [x] `sfx_text_bubble_next` — console line advance and tutorial bubble tap (`bubble_next`)
- [x] `sfx_text_bubble_open` — talk open and tutorial bubble pop (`talk`)
- [x] `sfx_theatre_place_01` — via `place_theatre`
- [x] `sfx_theatre_place_02` — via `place_theatre`
- [x] `sfx_theatre_place_03` — via `place_theatre`
- [c] `sfx_thonglePackage_close` — **CANCEL**: THRONG.PACKAGE panel — INVENTORY [c]
- [c] `sfx_thonglePackage_loading_lp` — **CANCEL**: THRONG.PACKAGE panel
- [c] `sfx_thonglePackage_open` — **CANCEL**: THRONG.PACKAGE panel
- [x] `sfx_thronglet_bones_drop_01` — via `bone_drop`, `bones`
- [x] `sfx_thronglet_bones_drop_02` — via `bone_drop`, `bones`
- [x] `sfx_thronglet_bones_drop_03` — via `bone_drop`, `bones`
- [x] `sfx_thronglet_bones_drop_04` — via `bone_drop`, `bones`
- [x] `sfx_thronglet_bones_drop_05` — via `bone_drop`, `bones`
- [x] `sfx_thronglet_bones_drop_06` — via `bone_drop`, `bones`
- [x] `sfx_thronglet_bones_grab_01` — via `bone_grab`
- [x] `sfx_thronglet_bones_grab_02` — via `bone_grab`
- [x] `sfx_thronglet_bones_grab_03` — via `bone_grab`
- [x] `sfx_thronglet_bones_grab_04` — via `bone_grab`
- [x] `sfx_thronglet_bones_grab_05` — via `bone_grab`
- [x] `sfx_thronglet_bones_grab_06` — via `bone_grab`
- [x] `sfx_thronglet_emoji_01` — icon bark appear (`emoji`)
- [x] `sfx_thronglet_eyeGlow` — possessed glitch threshold (`eye_glow`)
- [x] `sfx_thronglet_lumber_drop_01` — via `wood_drop`
- [x] `sfx_thronglet_lumber_drop_02` — via `wood_drop`
- [x] `sfx_thronglet_lumber_drop_03` — via `wood_drop`
- [x] `sfx_thronglet_lumber_drop_04` — via `wood_drop`
- [x] `sfx_thronglet_lumber_drop_05` — via `wood_drop`
- [x] `sfx_thronglet_lumber_drop_06` — via `wood_drop`
- [x] `sfx_thronglet_lumber_grab_01` — via `wood_grab`
- [x] `sfx_thronglet_lumber_grab_02` — via `wood_grab`
- [x] `sfx_thronglet_lumber_grab_03` — via `wood_grab`
- [x] `sfx_thronglet_lumber_grab_04` — via `wood_grab`
- [x] `sfx_thronglet_lumber_grab_05` — via `wood_grab`
- [x] `sfx_thronglet_lumber_grab_06` — via `wood_grab`
- [x] `sfx_thronglet_speed_run_01` — via `speed`
- [x] `sfx_thronglet_speed_run_02` — via `speed`
- [x] `sfx_thronglet_speed_run_03` — via `speed`
- [x] `sfx_thronglet_speed_run_04` — via `speed`
- [x] `sfx_thronglet_speed_run_05` — via `speed`
- [x] `sfx_thronglet_speed_run_06` — via `speed`
- [x] `sfx_tree_apple_plant_01` — via `place_apple`
- [x] `sfx_tree_apple_plant_02` — via `place_apple`
- [x] `sfx_tree_apple_plant_03` — via `place_apple`
- [x] `sfx_tree_apple_plant_04` — via `place_apple`
- [x] `sfx_tree_apple_unlock` — via `unlock_apple_tree`
- [x] `sfx_tree_stump_destroy_01` — via `stump`
- [x] `sfx_tree_stump_destroy_02` — via `stump`
- [x] `sfx_tree_stump_destroy_03` — via `stump`
- [x] `sfx_tree_stump_destroy_04` — via `stump`
- [c] `sfx_uplink_add_bomb` — Don't know what it is this uplink
- [x] `sfx_uplink_add_negative_01` — via `uplink`
- [x] `sfx_uplink_add_negative_02` — via `uplink`
- [x] `sfx_uplink_add_negative_03` — via `uplink`
- [x] `sfx_uplink_add_positive_01` — via `uplink`
- [x] `sfx_uplink_add_positive_02` — via `uplink`
- [x] `sfx_uplink_add_positive_03` — via `uplink`
- [c] `sfx_uplink_add_thronglet_multiple_lp_noHearts` — Don't know what it is this uplink
- [x] `sfx_uplink_add_thronglet_single_01` — via `uplink`
- [x] `sfx_uplink_add_thronglet_single_02` — via `uplink`
- [x] `sfx_uplink_add_thronglet_single_03` — via `uplink`
- [c] `sfx_uplink_googlyEyes_appear` — Don't know what it is this uplink
- [c] `sfx_uplink_grab` — Don't know what it is this uplink
- [c] `sfx_uplink_place` — Don't know what it is this uplink
- [c] `sfx_uplink_unlock` — Don't know what it is this uplink
- [x] `sfx_water_splash_01` — via `splash`
- [x] `sfx_water_splash_02` — via `splash`
- [x] `sfx_water_splash_03` — via `splash`
- [x] `sfx_water_splash_04` — via `splash`

#### voice (37; heard 37, banked-only 0)

- [x] `vo_throng_sing_group_small_01` — via `voice_sing`
- [x] `vo_throng_sing_group_small_02` — via `voice_sing`
- [x] `vo_throng_sing_group_small_03` — via `voice_sing`
- [x] `vo_throng_sing_group_small_04` — via `voice_sing`
- [x] `vo_throng_sing_group_small_05` — via `voice_sing`
- [x] `vo_throng_sing_group_small_06` — via `voice_sing`
- [x] `vo_throng_sing_group_small_07` — via `voice_sing`
- [x] `vo_throng_sing_group_small_08` — via `voice_sing`
- [x] `vo_throng_sing_group_small_09` — via `voice_sing`
- [x] `vo_throng_sing_group_small_10` — via `voice_sing`
- [x] `vo_throng_sing_group_small_11` — via `voice_sing`
- [x] `vo_throng_sing_group_small_12` — via `voice_sing`
- [x] `vo_throng_sing_group_small_13` — via `voice_sing`
- [x] `vo_thronglet_prrr_01` — via `voice_prrr`
- [x] `vo_thronglet_prrr_02` — via `voice_prrr`
- [x] `vo_thronglet_prrr_03` — via `voice_prrr`
- [x] `vo_thronglet_prrr_04` — via `voice_prrr`
- [x] `vo_thronglet_prrr_05` — via `voice_prrr`
- [x] `vo_thronglet_prrr_06` — via `voice_prrr`
- [x] `vo_thronglet_prrr_07` — via `voice_prrr`
- [x] `vo_thronglet_prrr_08` — via `voice_prrr`
- [x] `vo_thronglet_prrr_09` — via `voice_prrr`
- [x] `vo_thronglet_prrr_10` — via `voice_prrr`
- [x] `vo_thronglet_prrr_11` — via `voice_prrr`
- [x] `vo_thronglet_prrr_12` — via `voice_prrr`
- [x] `vo_thronglet_prrr_13` — via `voice_prrr`
- [x] `vo_thronglet_sing_01` — via `voice_sing`
- [x] `vo_thronglet_sing_02` — via `voice_sing`
- [x] `vo_thronglet_sing_03` — via `voice_sing`
- [x] `vo_thronglet_sing_04` — via `voice_sing`
- [x] `vo_thronglet_sing_05` — via `voice_sing`
- [x] `vo_thronglet_sing_06` — via `voice_sing`
- [x] `vo_thronglet_upset_04` — via `voice_upset`
- [x] `vo_thronglet_upset_06` — via `voice_upset`
- [x] `vo_thronglet_upset_09` — via `voice_upset`
- [x] `vo_thronglet_upset_11` — via `voice_upset`
- [x] `vo_thronglet_upset_12` — via `voice_upset`

#### ui (33; heard 29, banked-only 0)

- [c] `ui_act2_tutorial_window_close` — no Act II tutorial modal
- [c] `ui_act2_tutorial_window_lp` — no Act II tutorial modal
- [c] `ui_act2_tutorial_window_open` — no Act II tutorial modal
- [x] `ui_click_messy` — via `ui`
- [x] `ui_click_messy_0` — via `ui` pool with `ui_click_messy`
- [x] `ui_console_new_line_01` — via `console`
- [x] `ui_console_new_line_02` — via `console`
- [x] `ui_console_new_line_03` — via `console`
- [x] `ui_console_new_line_04` — via `console`
- [x] `ui_console_prompt` — via `console_select`
- [x] `ui_console_select` — via `console_select`
- [x] `ui_dialogue_frame_in_01` — via `dialogue_in`
- [x] `ui_dialogue_frame_in_02` — via `dialogue_in`
- [x] `ui_dialogue_frame_in_03` — via `dialogue_in`
- [x] `ui_dialogue_frame_in_04` — via `dialogue_in`
- [x] `ui_dialogue_frame_in_05` — via `dialogue_in`
- [x] `ui_dialogue_frame_in_06` — via `dialogue_in`
- [x] `ui_dialogue_frame_in_07` — via `dialogue_in`
- [x] `ui_dialogue_frame_out_01` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_02` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_03` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_04` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_05` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_06` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_07` — via `dialogue_out`
- [x] `ui_dialogue_frame_out_08` — via `dialogue_out`
- [x] `ui_droplet_up` — need card open (`ui_droplet`)
- [x] `ui_error` — via `error`
- [x] `ui_fm_bump` — volume slider / +/- (`ui_fm_bump`)
- [x] `ui_game_continue` — via `ui_game_continue`
- [c] `ui_game_continue_broken` — no broken-save continue UI
- [x] `ui_slide_a` — kit/settings slide and wood sign in/out (`ui_slide`)
- [x] `ui_tool_unavailable` — via `locked`

#### ambience (13; heard 12, banked-only 0)

- [x] `ambBed_act1n2_softWindBirds_lp` — field amb (`_play_biome_bed`)
- [c] `ambBed_act3_lp` — **CANCEL**: Act 3 amb bed — CAPTCHA/Maw/Act3 [c]
- [x] `ambScatter_act1n2_bird_01` — via `bird`
- [x] `ambScatter_act1n2_bird_02` — via `bird`
- [x] `ambScatter_act1n2_bird_03` — via `bird`
- [x] `ambScatter_act1n2_bird_04` — via `bird`
- [x] `ambScatter_act1n2_bird_05` — via `bird`
- [x] `ambScatter_act1n2_bird_06` — via `bird`
- [x] `ambScatter_act1n2_bird_07` — via `bird`
- [x] `ambScatter_act1n2_bird_08` — via `bird`
- [x] `amb_spot_market_lp` — spot market (`_sync_spot_amb`)
- [x] `amb_spot_mine_lp` — spot mine (`_sync_spot_amb`)
- [x] `amb_spot_pollution` — spot pollution (`_sync_spot_amb`)

#### music (13; heard 9, banked-only 0)

- [c] `act_ii_intro_welcome_progress_nobpm_nobar`
- [x] `code_layer_in_a` — console open
- [x] `code_layer_loop_120bpm_23bar` — loop while the console is open
- [x] `code_layer_out_a` — console close
- [x] `fieldwork_140bpm_108bar` — field music (`_play_field_music`)
- [x] `monolith_reveal_nobeat_nobar` — via `monolith_reveal`
- [x] `thronglets_megafm_a_140bpm_72bar` — field music (`_play_field_music`)
- [x] `thronglets_megafm_b_140bpm_88bar` — field music (`_play_field_music`)
- [x] `thronglets_nuked_nobpm_nobar` — via `nuked`
- [x] `thronglets_title_theme_180bpm_24bar` — title music (`_play_biome_bed`)
- [c] `throngletville_amb_st` — **CANCEL**: Throngletville splash / endgame town sting
- [c] `tnt_multmel_108bbpm_88bar` — We are not implementing TNT
- [c] `venice_three_84dot5bpm_58bar` — **CANCEL**: Venice full track; boot already covered

#### other (19; heard 18, banked-only 0)

- [c] `WaterSplashBeep` — **CANCEL**: debug/beep leftover; splash uses `sfx_water_splash_*`
- [x] `apple_chomps` — via `apple`
- [x] `ball_kick_a` — via `ball`
- [x] `deflesh_a` — via `deflesh`
- [x] `egg_crack` — via `egg_crack`
- [x] `egg_hatch` — via `egg_hatch`
- [x] `hatch_success_stinger` — via `hatch`
- [x] `mitosis_small_pop` — via `mitosis`
- [x] `thronglet_crush` — via `crush`
- [x] `thronglet_glitch_a` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_b` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_c` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_d` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_glitch_e` — pool on `sim.glitch_t` start (`glitch`)
- [x] `thronglet_jump_megafm` — unlock celebrate (`jump`)
- [x] `thronglet_scrub_a` — via `scrub`
- [x] `tree_chop` — via `chop`
- [x] `tree_chop__01` — via `chop`
- [x] `tree_chop__02` — via `chop`

### In resources, not referenced by `media_controller` bank

(none)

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
- [x] `UI_Toolbar_GlowB_Spritesheet.png` — `resources/ui/unlock/item_glow.png`: the two-frame glow behind the picture of the unlock card (`UnlockCard.tscn`, `Glow`)
- [c] `UnitySplash-HolographicTrackingLoss.png`

### Runtime FX cells (now `resources/sprites/world/fx/`)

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

Ground shadows (`AssetFrames.SHADOW`, frames 857–860, from the Props atlas): `Throng_Prop_Shadow_A 1` (items), `Prop_Rock_A_Shadow`, `Prop_Bathtub_Shadow`, `Prop_Rundabout_Shadow`.

Missing vs intro rock drop ref: dust cloud.

## Structures / buildings (runtime)

43 PNGs in `resources/structures/`:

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
