# V2 provenance audit (list only, no changes)

Status: DONE. Base: v7d on PC main 40c89b29 (cloud tree /home/user/w/v7d). 08:51Z 15 Dec.
Scope: every res:// asset path named in fps/v70 and data/v70 (71 refs: 59 wav, 4 glb, 8 tscn). Method: regex over the text; the binaries themselves are not in the cloud, so sha and file presence were not checked.

## Summary
- 61 OK: 41 sounds swapped at run time to Costa's approved Sonniss GDC 2024 picks (approvedsnd_v70), s4g picks, silenced sounds, in-repo scenes, the Astra SKA-02 Marine (has SHA256SUMS.txt).
- 6 FLAG, private build only: the footstep mix (3 files in assets/audio/sfx_steps_v1, plus the 3 fps sounds that approvedsnd maps onto them). Its PROVENANCE.md says every mix contains ripped Halo 3 / Reach audio, approved by Costa for private use. These must be replaced before anything public.
- 4 FLAG, no provenance file: assets/v70/bastion_r6, assets/v70/ftk01 (2 glbs), assets/v69/drbc12. They are Astra art (approved per project notes, not per a file in the folder). Fix: add a short PROVENANCE.md to each folder on the PC (maker, date, approval line, sha).
- Fonts / textures: none named in v70 code.
- Not in scope but seen: assets/audio/LICENSES.md says the ten shot_v45_*.wav are also game rips (not referenced by v70 code).

Guessed vs measured: classifications come from approvedsnd.json, LICENSES.md, PROVENANCE.md and project notes; Astra maker for the 4 folders is from notes, not a file.

## Table
| # | asset | referenced by (v70) | source | licence | maker | provenance file | flag |
|---|---|---|---|---|---|---|---|
| 1 | `assets/approvedsnd/SNS24-nnnn.wav` | data/v70/approvedsnd.json, data/v70/basegunsnd.json | pattern only (approvedsnd copy target) | Sonniss GDC 2024 | SNS24 | none | OK |
| 2 | `assets/audio/arrived.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0061 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 3 | `assets/audio/burst_flak.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0494 (Tank Mine - EXPLOSION - Mounted on Metal) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 4 | `assets/audio/burst_nuke.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0145 (EXPLDsgn_Nuclear Explosion 07_DDUMAIS_NO) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 5 | `assets/audio/captured.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0038 (COMTelm4_SOS_InMotionAudio_MorseCodeSamp) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 6 | `assets/audio/hit_hull.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0468 (Iron - Thick - HIT - Hammer.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 7 | `assets/audio/hit_hull_heavy.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0469 (Oil Barrel - HIT - Hammer - Take 2.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 8 | `assets/audio/hit_shield.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0245 (WEAPArmr_Metal Shield Block Hits_JSE_MW.) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 9 | `assets/audio/hull_destroyed.wav` | data/v70/approvedsnd.json, fps/v70/trebmissile/trebmissile.gd | swapped at run time to lib:SNS24-0146 (EXPLReal_Medium Realistic Explosion 15_D) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 10 | `assets/audio/loop_ambient_battle.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0026 (DSGNDron_Geofon17_InMotionAudio_GEODRONE) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 11 | `assets/audio/loop_ambient_galaxy.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0027 (DSGNDron_Geofon24_InMotionAudio_GEODRONE) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 12 | `assets/audio/loop_engine_line.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0068 (Bluezone_BC0299_electricity_transformer_) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 13 | `assets/audio/loop_engine_strike.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0039 (ELECEmf_Hum03_InMotionAudio_MorseCodeSam) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 14 | `assets/audio/section_back.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0063 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 15 | `assets/audio/section_lost.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0061 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 16 | `assets/audio/sfx_steps_v1/step_concrete_landing_01.wav` | data/v70/approvedsnd.json | footstep mix v1: Halo 3 / Reach rips + CC0 Freesound layers | proprietary game audio (Costa OK, private only) + CC0 | Bungie/Microsoft + felix.blume, Nox_Sound | assets/audio/sfx_steps_v1/PROVENANCE.md | FLAG: private build only, replace before any public release |
| 17 | `assets/audio/sfx_steps_v1/step_concrete_walk_01.wav` | data/v70/approvedsnd.json | footstep mix v1: Halo 3 / Reach rips + CC0 Freesound layers | proprietary game audio (Costa OK, private only) + CC0 | Bungie/Microsoft + felix.blume, Nox_Sound | assets/audio/sfx_steps_v1/PROVENANCE.md | FLAG: private build only, replace before any public release |
| 18 | `assets/audio/sfx_steps_v1/step_concrete_walk_02.wav` | data/v70/approvedsnd.json | footstep mix v1: Halo 3 / Reach rips + CC0 Freesound layers | proprietary game audio (Costa OK, private only) + CC0 | Bungie/Microsoft + felix.blume, Nox_Sound | assets/audio/sfx_steps_v1/PROVENANCE.md | FLAG: private build only, replace before any public release |
| 19 | `assets/audio/shot_blaster_heavy.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0079 (Bluezone_BC0295_sci_fi_weapon_cannon_sho) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 20 | `assets/audio/shot_blaster_light.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0427 (SCIWeap_Shot Pulse YR 05_RSCPC_SFEW.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 21 | `assets/audio/shot_blaster_medium.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0080 (Bluezone_BC0295_sci_fi_weapon_gun_shot_0) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 22 | `assets/audio/shot_bomb.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0073 (Bluezone_BC0294_modern_cinematic_impact_) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 23 | `assets/audio/shot_flak.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0404 (SPAS-12 - FIRING - Semi Automatic - Take) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 24 | `assets/audio/shot_missile.wav` | data/v70/approvedsnd.json, fps/v70/trebmissile/trebmissile.gd | swapped at run time to lib:SNS24-0088 (Bluezone_BC0296_steampunk_weapon_gun_sho) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 25 | `assets/audio/shot_nuke.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0145 (EXPLDsgn_Nuclear Explosion 07_DDUMAIS_NO) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 26 | `assets/audio/shot_pd.wav` | data/v70/approvedsnd.json | swapped to Costa mapping pick s4g:br_c | per s4g pick | see s4g | assets/audio/LICENSES.md | OK (Costa pick) |
| 27 | `assets/audio/shot_pulse.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0423 (SCIMisc_Zap Short 14_RSCPC_PX.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 28 | `assets/audio/shot_railgun.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0087 (Bluezone_BC0296_steampunk_weapon_flare_s) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 29 | `assets/audio/ui_arm.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0069 (Bluezone_BC0302_industrial_lever_switch_) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 30 | `assets/audio/ui_buy.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0052 (Bluezone_BC0300_alien_interface_sci_fi_t) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 31 | `assets/audio/ui_click.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0065 (Bluezone_BC0299_electricity_electronic_l) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 32 | `assets/audio/ui_hover.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | assets/audio/LICENSES.md | OK (not played) |
| 33 | `assets/audio/ui_refuse.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0062 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 34 | `assets/audio/ui_select.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0063 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 35 | `assets/audio/ui_sell.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0064 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 36 | `assets/audio/ui_start.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0051 (Bluezone_BC0300_alien_interface_sci_fi_t) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 37 | `assets/audio/ui_view.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0064 (Bluezone_BC0303_futuristic_user_interfac) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 38 | `assets/audio/withdrew.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0036 (COMTelm1_Left Parenthesis_InMotionAudio_) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 39 | `assets/audio/yard_commission.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0052 (Bluezone_BC0300_alien_interface_sci_fi_t) | Sonniss GDC 2024 royalty-free | SNS24 contributors | assets/audio/LICENSES.md | OK (Costa approved) |
| 40 | `assets/official/UNSC/soldiers/ska02-far-marine/v1/MAD_Marine_I5_Far.glb` | data/v70/farmarine.json | Astra SKA-02 far Marine | Astra (own studio art) | Astra | none | OK (Costa approved) |
| 41 | `assets/v69/drbc12/drbc12_merged_onepane_fps.tscn` | fps/v70/drbfan/binding.gd | Astra DRB-01 (approved 14 Dec) | Astra | Astra | none | FLAG: add a PROVENANCE.md (no binary in cloud; maker/licence from memory, not file) |
| 42 | `assets/v70/bastion_r6/Bastion_LOD0.glb` | data/v70/bastionr6.json, fps/v70/bastionr6/bastionr6.gd | Astra Bastion R6 | Astra | Astra | none | FLAG: add a PROVENANCE.md (no binary in cloud; maker/licence from memory, not file) |
| 43 | `assets/v70/ftk01/FTK_Stage2_compounds.glb` | fps/v70/ftkkit/ftkkit.gd | Astra FTK Stage2 kit | Astra | Astra | none | FLAG: add a PROVENANCE.md (no binary in cloud; maker/licence from memory, not file) |
| 44 | `assets/v70/ftk01/FTK_Stage2_visual_kit.glb` | fps/v70/ftkkit/ftkkit.gd | Astra FTK Stage2 kit | Astra | Astra | none | FLAG: add a PROVENANCE.md (no binary in cloud; maker/licence from memory, not file) |
| 45 | `client/environment/review_catalogue.tscn` | data/v70/packsign.json | in-repo scene (code-made) | own | project | none | OK |
| 46 | `fps/assets/audio/ambience.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0026 (DSGNDron_Geofon17_InMotionAudio_GEODRONE) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 47 | `fps/assets/audio/hit.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0468 (Iron - Thick - HIT - Hammer.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 48 | `fps/assets/audio/impact.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 49 | `fps/assets/audio/impact_crate.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0090 (Bluezone_BC0297_stone_impact_015.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 50 | `fps/assets/audio/impact_metal.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0469 (Oil Barrel - HIT - Hammer - Take 2.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 51 | `fps/assets/audio/jump.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 52 | `fps/assets/audio/land.wav` | data/v70/approvedsnd.json | game rip placeholder (res://assets/audio/sfx_steps_v1/step_concrete_landing_01.wav) | original publisher rights | third party | assets/audio/sfx_steps_v1/PROVENANCE.md | FLAG: private build only, replace before any public release (ruling B placeholder) |
| 53 | `fps/assets/audio/reload.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 54 | `fps/assets/audio/rifle.wav` | data/v70/approvedsnd.json | swapped to Costa mapping pick s4g:br_c | per s4g pick | see s4g | none | OK (Costa pick) |
| 55 | `fps/assets/audio/rover.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 56 | `fps/assets/audio/rover_idle.wav` | data/v70/approvedsnd.json | swapped to Costa mapping pick s4g:scorpion_b | per s4g pick | see s4g | none | OK (Costa pick) |
| 57 | `fps/assets/audio/rover_load.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0003 (VEHFarm_Tractor Magnum 7250 ONBOARD Driv) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 58 | `fps/assets/audio/step.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 59 | `fps/assets/audio/step_crate.wav` | data/v70/approvedsnd.json | game rip placeholder (res://assets/audio/sfx_steps_v1/step_concrete_walk_02.wav) | original publisher rights | third party | assets/audio/sfx_steps_v1/PROVENANCE.md | FLAG: private build only, replace before any public release (ruling B placeholder) |
| 60 | `fps/assets/audio/step_metal.wav` | data/v70/approvedsnd.json | game rip placeholder (res://assets/audio/sfx_steps_v1/step_concrete_walk_01.wav) | original publisher rights | third party | assets/audio/sfx_steps_v1/PROVENANCE.md | FLAG: private build only, replace before any public release (ruling B placeholder) |
| 61 | `fps/assets/audio/suspension.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0091 (Bluezone_BC0297_stone_impact_041.wav) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 62 | `fps/assets/audio/thruster.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 63 | `fps/assets/audio/thruster_idle.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0015 (OBJMisc_HairDryerOnOff04_InMotionAudio_B) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 64 | `fps/assets/audio/thruster_load.wav` | data/v70/approvedsnd.json | swapped at run time to lib:SNS24-0015 (OBJMisc_HairDryerOnOff04_InMotionAudio_B) | Sonniss GDC 2024 royalty-free | SNS24 contributors | none | OK (Costa approved) |
| 65 | `fps/assets/audio/tire_scrub.wav` | data/v70/approvedsnd.json | silenced at run time | n/a | n/a | none | OK (not played) |
| 66 | `fps/board/board.tscn` | data/v70/packsign.json | in-repo scene (code-made) | own | project | none | OK |
| 67 | `fps/builder/builder.tscn` | data/v70/packsign.json | in-repo scene (code-made) | own | project | none | OK |
| 68 | `fps/scenes/main.tscn` | data/v70/packsign.json, data/v70/play_env.json, fps/v70/lanmenu/lanmenu.gd | in-repo scene (code-made) | own | project | none | OK |
| 69 | `fps/v58/ground_v58.tscn` | data/v70/packsign.json | in-repo scene (code-made) | own | project | none | OK |
| 70 | `fps/v58/split.tscn` | data/v70/packsign.json | in-repo scene (code-made) | own | project | none | OK |
| 71 | `fps/v66/desert/desert_map.tscn` | data/v70/packsign.json | in-repo scene (code-made) | own | project | none | OK |
