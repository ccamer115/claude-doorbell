# REVIEW STACK v2 on PC main cdd5b0f4 (Claude2) - order, owner, switches

Tree: clean cdd5b0f4 (cloud commit 10302446 = fec5a422 + MAIN_fec5a422_to_cdd5b0f4.diff 801163e7) + the commits below in order. cdd5b0f4 already holds v1 (REVIEW_STACK 136), FOLD1-3, growcap, fallguard, CRV04 A netauth. Each post-v1 commit was ported file by file: a file whose change is already in cdd5b0f4 is skipped, the rest applied or hand-merged (named in the "how" column). Combined diff: REVIEW_STACK_v2_on_cdd5b0f4.diff. Gates: GATES_v2.md.

| # | commit | item | how | switches ON | switches OFF | flags removed | size |
|---|---|---|---|---|---|---|---|
| 1 | 08900530 | RS 135 T1 01 ff3mfix carry keep (dedbeeb0) | port: 0 files new, 2 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 2 | ee3fb0ac | RS 136 T1 02 rmflag gate (a57979a8) | port: 0 files new, 1 already in cdd5b0f4, 1 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 3 | 466d8726 | RS 137 T1 03 airclaim salvo seat (1d7351f8) | port: 0 files new, 2 already in cdd5b0f4, 1 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 4 | 75e007ae | RS 138 R3_17 tilecap (01559157) | port: 1 files new, 3 already in cdd5b0f4, 2 hand-merged |  |  |  | 1 file changed, 11 insertions(+) |
| 5 | aed47960 | RS 139 R3_17 skyskip (58da3f47) | port: 0 files new, 2 already in cdd5b0f4, 4 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 6 | fbd07d6b | RS 140 T1 04 skyskip keep ring (e7a31521) | port: 0 files new, 6 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 7 | 591e6867 | RS 141 hogsalvo 04 Rocket Warthog (5041c756) | port: 4 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 4 files changed, 149 insertions(+), 3 deletions(-) |
| 8 | 7f12d4a2 | RS 142 hogsalvo 05 Gauss/Rhino recoil (f788599f) | port: 3 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 3 files changed, 68 insertions(+), 3 deletions(-) |
| 9 | 9ee4fe63 | RS 143 T5 leaks gauge (7a735cf5) | port: 0 files new, 2 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 10 | 8f521d0b | RS 144 FALLGUARD v2 (ace47999) | port: 0 files new, 7 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 11 | 62951a4b | RS 145 R2M answers survpool6+survlegend (Costa 18:08Z) (d6dbe4e1) | port: 5 files new, 0 already in cdd5b0f4, 0 hand-merged | survlegend_v70, survpool6_v70 |  |  | 5 files changed, 301 insertions(+), 9 deletions(-) |
| 12 | 32195f92 | RS 146 R2M survpick (82b67341) | port: 5 files new, 0 already in cdd5b0f4, 0 hand-merged | survpick_v70 |  |  | 5 files changed, 272 insertions(+) |
| 13 | a781e907 | RS 147 T2 growcap MERGED (e4735b91) | port: 0 files new, 22 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 14 | 609a8b38 | RS 150 T10 flightdmg_overlay to dev env (148064c1) | port: 0 files new, 3 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 15 | 3689356d | RS 157 U2 01 rmflag ledger (bb021491) | port: 0 files new, 0 already in cdd5b0f4, 1 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 16 | 4f2e731f | RS 158 U2 02 airclaim hog salvo (ff0b3b66) | port: 3 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 3 files changed, 38 insertions(+), 7 deletions(-) |
| 17 | 21b5c048 | RS 159 U7 architecture doc (c9bc9327) | port: 1 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 1 file changed, 62 insertions(+) |
| 18 | 03d77c17 | RS 160 U6 coverage map gate (64b75cce) | port: 3 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 3 files changed, 491 insertions(+) |
| 19 | 1ab23cdb | RS 148 T4 perfload json + 3 sites (3-way; terrain_collide.gd keeps TileCap+SkySkip+PerfLoad preloads) | port: 0 files new, 16 already in cdd5b0f4, 3 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 20 | 9cce821a | RS 149 T10 bfmantle ON (3-way; bfflight.json keeps bfland_terrain + bframpfit ON, bfmantle ON) | port: 0 files new, 3 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 21 | 956d0ca6 | RS gate fix: dupkeys groups cap (netcap/tilecap), look_s (escort/skyskip) | port: 0 files new, 0 already in cdd5b0f4, 1 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 22 | 2111c997 | RS gate fix: growscan baseline row for perfload _json (keyed by data path) | port: 1 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 1 file changed, 1 insertion(+) |
| 23 | a1795734 | RS 161 U4 01 race gauges (7c29fd2a) | port: 5 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 5 files changed, 718 insertions(+) |
| 24 | 8b050476 | RS 162 U4 02 c12safe ON (69c4a008) | port: 5 files new, 0 already in cdd5b0f4, 1 hand-merged | c12safe_v70 |  |  | 5 files changed, 62 insertions(+), 1 deletion(-) |
| 25 | 03299347 | RS 163 U9 brainfixlag ON (replay determinism) (74ad9b44) | port: 6 files new, 0 already in cdd5b0f4, 0 hand-merged | brainfixlag_v70 |  |  | 6 files changed, 438 insertions(+), 39 deletions(-) |
| 26 | 38783417 | RS 164 U5 long functions + named constants (27caa629) | port: 8 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 8 files changed, 354 insertions(+), 140 deletions(-) |
| 27 | 5cc010a5 | RS 165 PC2 AAR close_v2 + aarexit ON (39790a01) | port: 5 files new, 0 already in cdd5b0f4, 1 hand-merged | aarexit_v70 |  |  | 5 files changed, 244 insertions(+) |
| 28 | 247d5285 | RS 166 U5 deadcode savesafe readers (3fde22fc) | port: 4 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 4 files changed, 7 insertions(+), 7 deletions(-) |
| 29 | bb607015 | RS gate fix: warnscan unused host_ok in U4 seatrace rig | port: 1 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 1 file changed, 2 insertions(+), 2 deletions(-) |
| 30 | f1068c66 | RS 167-169 U3 netauth2 (10 ON) + U8 sessfresh ON + U6 fix1 covmap (merge: swreg entries re-seeded, owner Claude2) | port: 17 files new, 0 already in cdd5b0f4, 1 hand-merged | geardead_v70, hellorate_v70, inputclamp_v70, orderrate_v70, rosteronly_v70, sessfresh_v70, strikepay_v70, vboombudget_v70, vfirecheck_v70, vhitbudget_v70, viewcap_v70 |  |  | 17 files changed, 733 insertions(+), 6 deletions(-) |
| 31 | 61617e0b | RS 170 PC red 4 sightgate (reach_sight 1.2 gate) (da7aedd7) | port: 5 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 5 files changed, 218 insertions(+), 12 deletions(-) |
| 32 | 04770423 | RS 171 covmap green: R3REVIEW 01 (minus gauge_moth, already fixed by U6 fix1) + netauth2 gauge switch map header; docs/v70_coverage.md rewritten | port: 7 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 7 files changed, 64 insertions(+), 37 deletions(-) |
| 33 | 6fea0270 | RS 172 U1 spawnslide ON (979520bc) | port: 4 files new, 0 already in cdd5b0f4, 0 hand-merged | spawnslide_v70 |  |  | 4 files changed, 131 insertions(+) |
| 34 | 176bfdaa | RS 173 soak30 fixes perf68_node + aigren guard (594f89ec) | port: 0 files new, 2 already in cdd5b0f4, 0 hand-merged |  |  |  | empty (all already in cdd5b0f4) |
| 35 | 1ea434e0 | RS 174 survpick joiner sync (d5b52db8) | port: 5 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 5 files changed, 195 insertions(+), 1 deletion(-) |
| 36 | 0d3150d3 | RS 177-178 T8 perf68 typed probe (node fix already in via soak30) + T9 test honesty gate and test fixes (merge: g_seatrole already exits by verdict) | port: 92 files new, 0 already in cdd5b0f4, 0 hand-merged |  |  |  | 92 files changed, 502 insertions(+), 125 deletions(-) |
| 37 | 7dce21a5 | space remove 01 on cdd5b0f4 (0abd86a3) | cdd5b0f4 item / fix |  |  | flak_v43 | 12 files changed, 2 insertions(+), 623 deletions(-) |
| 38 | 5b21db4c | space remove 02 on cdd5b0f4 (6267be5e) | cdd5b0f4 item / fix |  |  | attack_land_v54 | 7 files changed, 12 insertions(+), 41 deletions(-) |
| 39 | 5c9dbb6f | space remove 03 on cdd5b0f4 (898d1d98) | cdd5b0f4 item / fix |  |  | fire_lanes_v55 | 26 files changed, 12 insertions(+), 1119 deletions(-) |
| 40 | 8af8873e | space remove 04 on cdd5b0f4 (be99fab0) | cdd5b0f4 item / fix |  |  |  | 10 files changed, 31 insertions(+), 67 deletions(-) |
| 41 | 643a447d | space remove 05 on cdd5b0f4 (cd5a9e4a) | cdd5b0f4 item / fix |  |  |  | 6 files changed, 6 insertions(+), 31 deletions(-) |
| 42 | 63f18216 | space remove 06 on cdd5b0f4 (4219a654) | cdd5b0f4 item / fix |  |  |  | 8 files changed, 58 insertions(+), 584 deletions(-) |
| 43 | 989cf211 | port fix: probe_aaridge v3 (aarexit), removed_flags union, swreg entries for ported switches + spawnslide, dupkeys | cdd5b0f4 item / fix |  |  |  | 3 files changed, 196 insertions(+), 14 deletions(-) |
| 44 | 25069cc6 | cdd item sndapproved_redo_on_cdd5b0f4.diff (260718a1) | cdd5b0f4 item / fix | basegunsnd_v70, craftgunsnd_v70 |  |  | 11 files changed, 862 insertions(+), 24 deletions(-) |
| 45 | 168b4fb6 | cdd item PC3_respawnauth_rig_basefloor_after_rigfix_307e3b99.diff (d519e581) | cdd5b0f4 item / fix |  |  |  | 1 file changed, 12 insertions(+), 1 deletion(-) |
| 46 | fb471540 | widefront_v70 ON on cdd5b0f4 (V3 refill 6, 5ad7871a) | cdd5b0f4 item / fix | widefront_v70 |  |  | 1 file changed, 1 insertion(+), 1 deletion(-) |
| 47 | f140ea8f | sightnative_v68 ON on cdd5b0f4 (coordinator 19:33Z: PCRED4 reach_sight 1.2 gate falls back to GDScript on the old DLL) | cdd5b0f4 item / fix | sightnative_v68 |  |  | 1 file changed, 1 insertion(+), 1 deletion(-) |
| 48 | 5c11a983 | cdd gate fixes: PLAY_SAFE (bat) n/a here; deadcode KEEP ftkkit_switch anchor; growscan rows basegunsnd/craftgunsnd _slot_snd; ic2 netauth2 NA2 lanbind + T9 runners (integration thread a0ff8f91, minus its growscan rows) | cdd5b0f4 item / fix |  |  |  | 6 files changed, 8 insertions(+), 2 deletions(-) |
| 49 | b5455645 | U8 02 pointsfresh_v70 ON on cdd5b0f4 (6b00b55d; Costa V5 19:25Z points book resets each game; swreg entry re-seeded) | cdd5b0f4 item / fix | pointsfresh_v70 |  |  | 5 files changed, 143 insertions(+) |
| 50 | e5ab06f3 | V8 warnsweep3 on cdd5b0f4 (6f86bef3; stormwarm line hand-applied after U5's split) | cdd5b0f4 item / fix |  |  |  | 24 files changed, 39 insertions(+), 194 deletions(-) |
| 51 | 51e9e857 | V8 warnsweep3: stormwarm int division (after U5 named constants) | cdd5b0f4 item / fix |  |  |  | 1 file changed, 1 insertion(+), 1 deletion(-) |
| 52 | b6d7eb8e | sightnative ON: take PCRED4 sightgate_ON_on_cdd5b0f4 data comment + bin/DLL_SHA256.txt lines | cdd5b0f4 item / fix |  |  |  | 2 files changed, 4 insertions(+), 1 deletion(-) |
| 53 | a5712f9c | warnscan: wrap->wrp in T8 perf68_typed probe | cdd5b0f4 item / fix |  |  |  | 1 file changed, 3 insertions(+), 3 deletions(-) |
| 54 | 14549d90 | U3 v2 netauth2 + squadowner_v70 ON on cdd5b0f4 (3bdb4873, replaces U3 v1; V4 ruling); covmap switch map header; swreg owners | cdd5b0f4 item / fix | squadowner_v70 |  |  | 6 files changed, 89 insertions(+), 7 deletions(-) |
| 55 | 60d1bfbe | covmap write on v2 tree | cdd5b0f4 item / fix |  |  |  | 1 file changed, 32 insertions(+), 13 deletions(-) |
| 56 | 0b26bca4 | PC red 5 Bastion on Rim: gauge rows fixed, bastiondrive/nav/aa ON (a1bac48f; coordinator 19:33Z: ON once PC5 Rim rows pass) | cdd5b0f4 item / fix | bastionaa_v70, bastiondrive_v70, bastionnav_v70 |  |  | 2 files changed, 43 insertions(+), 7 deletions(-) |
| 57 | aa4c68bb | U6 fix3 perid gauge pins stallpair off (a2dd078f, tests only) | cdd5b0f4 item / fix |  |  |  | 1 file changed, 1 insertion(+) |
| 58 | 7389e773 | strikerange_v70 ON on cdd5b0f4 + U3 v2 (425b940d, FF3 red-team; NA12); covmap header re-added | cdd5b0f4 item / fix | strikerange_v70 |  |  | 6 files changed, 57 insertions(+), 4 deletions(-) |

## Source diffs and sha256 (W1 list)

| item | source diff (CRV17C/...) | sha256 prefix | how |
|---|---|---|---|
| RS 135 T1 01 ff3mfix carry keep | Q14R4/T1/01_ff3mfix_carry_keep_on_refused_token_after_RS136.diff | dedbeeb0 | ported (APPLIED) |
| RS 136 T1 02 rmflag gate | Q14R4/T1/02_rmflag_gate_removed_switches_after_01.diff | a57979a8 | ported (APPLIED) |
| RS 137 T1 03 airclaim salvo seat | Q14R4/T1/03_airclaim_salvo_seat_after_02.diff | 1d7351f8 | ported (APPLIED) |
| RS 138 R3_17 tilecap | QUEUE_NEXT/R3_17_HOSTMEM/caps/terrain/tilecap_v70_on_fec5a422.diff | 01559157 | ported (APPLIED) |
| RS 139 R3_17 skyskip | QUEUE_NEXT/R3_17_HOSTMEM/caps/terrain/skyskip/skyskip_v70_after_tilecap.diff | 58da3f47 | ported (APPLIED) |
| RS 140 T1 04 skyskip keep ring | Q14R4/T1/04_skyskip_keep_ring_after_skyskip_v70_after_tilecap.diff | e7a31521 | ported (APPLIED) |
| RS 141 hogsalvo 04 Rocket Warthog | Q14R4/T1/hogsalvo/04_hogsalvo_rocket_warthog_after_T1_03.diff | 5041c756 | ported (APPLIED) |
| RS 142 hogsalvo 05 Gauss/Rhino recoil | Q14R4/T1/hogsalvo/05_gauss_rhino_recoil_after_04.diff | f788599f | ported (APPLIED) |
| RS 143 T5 leaks gauge | Q14R4/T5/T5_leaks_gauge_tests_only_on_fec5a422.diff | 7a735cf5 | ported (APPLIED) |
| RS 144 FALLGUARD v2 | QUEUE_NEXT/FALLGUARD/FALLGUARD_on_fec5a422_after_REVIEW_STACK.diff | ace47999 | ported (APPLIED) |
| RS 145 R2M answers survpool6+survlegend (Costa 18:08Z) | QUEUE_NEXT/R2M/ANSWERS/R2M_ANSWERS_on_fec5a422_after_REVIEW_STACK_FALLGUARD.diff | d6dbe4e1 | ported (APPLIED) |
| RS 146 R2M survpick | QUEUE_NEXT/R2M/SURVPICK/SURVPICK_on_fec5a422_after_R2M_ANSWERS.diff | 82b67341 | ported (APPLIED) |
| RS 147 T2 growcap MERGED | Q14R4/T2/growcap_v70_MERGED_on_3eef2676.diff | e4735b91 | ported (APPLIED) |
| RS 148 T4 perfload json + 3 sites | Q14R4/T4/perfload_T4_on_REVIEW_STACK_fec5a422.diff | d5db2573 | ported (APPLIED_3WAY) |
| RS 149 T10 bfmantle ON | Q14R4/T10/bfmantle_v66/bfmantle_v66_ON_on_r2k_stack.diff | 40cbe80e | ported (APPLIED_3WAY) |
| RS 150 T10 flightdmg_overlay to dev env | Q14R4/T10/flightdmg_overlay_v67/flightdmg_overlay_v67_DEVENV_on_r2k_stack.diff | 148064c1 | ported (APPLIED) |
| RS 151 space remove 01 flak (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/01_flak_v43_REMOVE_LAND.diff | a29a86ec | ported (APPLIED) |
| RS 152 space remove 02 attack_land | CRV04/D/OFF/REMOVALS_SPACE_STACK/02_attack_land_v54_REMOVE_LAND.diff | 8dcd50fb | ported (APPLIED) |
| RS 153 space remove 03 fire_lanes | CRV04/D/OFF/REMOVALS_SPACE_STACK/03_fire_lanes_v55_REMOVE_LAND.diff | a6de197e | ported (APPLIED) |
| RS 154 space remove 04 flux_charge | CRV04/D/OFF/REMOVALS_SPACE_STACK/04_flux_charge_REMOVE_LAND.diff | 3eb7432f | ported (APPLIED) |
| RS 155 space remove 05 orbital_slots | CRV04/D/OFF/REMOVALS_SPACE_STACK/05_orbital_slots_REMOVE_LAND.diff | e7f6e674 | ported (APPLIED) |
| RS 156 space remove 06 in_system_jumps | CRV04/D/OFF/REMOVALS_SPACE_STACK/06_in_system_jumps_REMOVE_LAND.diff | 69c45bc3 | ported (APPLIED) |
| RS 157 U2 01 rmflag ledger | Q14R5/U2/01_rmflag_ledger_space_removals_after_REMOVALS_SPACE_06.diff | bb021491 | ported (APPLIED) |
| RS 158 U2 02 airclaim hog salvo | Q14R5/U2/02_airclaim_hog_salvo_after_hogsalvo_04.diff | ff0b3b66 | ported (APPLIED) |
| RS 159 U7 architecture doc | Q14R5/U7/U7_v70_architecture_doc.diff | c9bc9327 | ported (APPLIED) |
| RS 160 U6 coverage map gate | Q14R5/U6/U6_on_fec5a422.diff | 64b75cce | ported (APPLIED) |
| RS 161 U4 01 race gauges | Q14R5/U4/01_U4_race_gauges_tests_only_on_REVIEW_STACK.diff | 7c29fd2a | ported (APPLIED) |
| RS 162 U4 02 c12safe ON | Q14R5/U4/02_c12safe_v70_on_REVIEW_STACK.diff | 69c4a008 | ported (APPLIED) |
| RS 163 U9 brainfixlag ON (replay determinism) | Q14R5/U9/U9_brainfixlag_v70_on_stack.diff | 74ad9b44 | ported (APPLIED) |
| RS 164 U5 long functions + named constants | Q14R5/U5/u5_longfn_magic_on_REVIEW_STACK_fec5a422.diff | 27caa629 | ported (APPLIED) |
| RS 165 PC2 AAR close_v2 + aarexit ON | Q14R5/PC2/aarexit_v70_on_cdd5b0f4_without_close_v2.diff | 39790a01 | ported (APPLIED) |
| RS 166 U5 deadcode savesafe readers | Q14R5/U5_DEADCODE/deadcode_savesafe_on_REVIEW_STACK_fec5a422.diff | 3fde22fc | ported (APPLIED) |
| RS 167 U3 netauth2 (10 switches ON) | Q14R5/U3/U3_netauth2_on_REVIEW_STACK.diff | faf135fc | ported (MERGED) |
| RS 168 U8 sessfresh ON | Q14R5/U8/U8_sessfresh_v70_on_REVIEW_STACK_fec5a422.diff | db707e62 | ported (MERGED) |
| RS 169 U6 fix1 covmap 6 misses | Q14R5/U6/U6_fix1_covmap_6_misses_after_U6.diff | c83028dd | ported (MERGED) |
| RS 170 PC red 4 sightgate (reach_sight 1.2 gate) | Q14/PCRED4/sightgate_on_stack.diff | da7aedd7 | ported (APPLIED) |
| RS 171 R3REVIEW 01 covmap green + netauth2 header | Q14R5/R3REVIEW/01_covmap_green.diff | aecbc1ba | ported (MERGED) |
| RS 172 U1 spawnslide ON | Q14R5/U1/spawnslide_v70_on_REVIEW_STACK.diff | 979520bc | ported (APPLIED) |
| RS 173 soak30 fixes perf68_node + aigren guard | REVIEW_STACK/soak30/soak_fixes_on_REVIEW_STACK.diff | 594f89ec | ported (APPLIED) |
| RS 174 survpick joiner sync | QUEUE_NEXT/R2M/SURVPICK/joinersync/SURVPICK_JOINERSYNC_after_SURVPICK.diff | d5b52db8 | ported (APPLIED) |
| RS 175 integration rsg1 perfload sites | REVIEW_STACK/integration_fix/rsg1_on_stack.diff | 5bf7d990 | ported (DUP_ALREADY_IN(T4 fixed the same 3 sites)) |
| RS 176 integration rsg2 seatrole after binds FULL | REVIEW_STACK/integration_fix/rsg2_on_stack.diff | a88dee84 | ported (SUPERSEDED(T1 03 + U2 02 airclaim hog salvo rule)) |
| RS 177 T8 perf68 typed array | Q14R4/T8/t8_perf68typed_on_stack.diff | 850c2996 | ported (MERGED) |
| RS 178 T9 test honesty gate + 73 fixes | Q14R4/T9/t9_testhonesty_on_stack.diff | 31fac2eb | ported (MERGED) |
| U3 v2 netauth2 + squadowner_v70 | Q14R5/U3/v2/U3v2_netauth2_squadowner_on_cdd5b0f4.diff | 3bdb4873 | cdd5b0f4 item |
| strikerange_v70 (NA12) | Q14R5/U3/redteam_FF3/on_cdd5b0f4_U3v2/strikerange_v70_on_cdd5b0f4_U3v2.diff | 425b940d | cdd5b0f4 item |
| U8 01 sessfresh_v70 (cdd rebase; same code as ported RS 168) | Q14R5/U8/rebase_cdd5b0f4/01_sessfresh_v70_on_main_cdd5b0f4.diff | 54a72495 | cdd5b0f4 item |
| U8 02 pointsfresh_v70 (Costa V5 19:25Z) | Q14R5/U8/rebase_cdd5b0f4/02_pointsfresh_v70_on_main_cdd5b0f4_after_01.diff | 6b00b55d | cdd5b0f4 item |
| U4 03 c12safe_v70 (cdd rebase; same code as ported RS 162) | Q14R5/U4/03_c12safe_v70_on_main_cdd5b0f4.diff | 73dc6a13 | cdd5b0f4 item |
| PC2 aarexit_v70 (cdd rebase; same code as ported RS 165) | Q14R5/PC2/aarexit_v70_on_cdd5b0f4_REBASED.diff | fe3b8158 | cdd5b0f4 item |
| PC3 REALFALL rig fix (test only) | Q14R5/PC3/PC3_respawnauth_rig_basefloor_after_rigfix_307e3b99.diff | d519e581 | cdd5b0f4 item |
| PC4 sightgate_ON (sightnative ON, 1.2 gate) | Q14/PCRED4/sightgate_ON_on_cdd5b0f4.diff | 4f2f1b34 | cdd5b0f4 item |
| PC5 Bastion on Rim (bastion trio ON) | Q14R5/PC5/PC5_BASTION_RIM_on_main_cdd5b0f4.diff | a1bac48f | cdd5b0f4 item |
| PC7 approved sounds (basegunsnd/craftgunsnd ON) | QUEUE_NEXT/Q28/n60/redo/on_cdd5b0f4/sndapproved_redo_on_cdd5b0f4.diff | 260718a1 | cdd5b0f4 item |
| widefront_v70 ON (V3 refill 6) | CRV04/D/OFF/widefront_v70/widefront_v70_ON_on_cdd5b0f4.diff | 5ad7871a | cdd5b0f4 item |
| V8 warnsweep3 | Q14R6/V8/warnsweep3_on_cdd5b0f4.diff | 6f86bef3 | cdd5b0f4 item |
| ic2 integration fixes (netauth2 NA2, T9 runners) | REVIEW_STACK/integration_fix/ic2_gates_on_refresh.diff | a0ff8f91 | cdd5b0f4 item |
| U6 fix3 perid gauge | Q14R5/U6/U6_fix3_perid_gauge_vs_stallpair.diff | a2dd078f | cdd5b0f4 item |
| space removal 01 (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/01_flak_v43_REMOVE_LAND_on_cdd5b0f4.diff | 0abd86a3 | cdd5b0f4 item |
| space removal 02 (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/02_attack_land_v54_REMOVE_LAND_on_cdd5b0f4.diff | 6267be5e | cdd5b0f4 item |
| space removal 03 (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/03_fire_lanes_v55_REMOVE_LAND_on_cdd5b0f4.diff | 898d1d98 | cdd5b0f4 item |
| space removal 04 (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/04_flux_charge_REMOVE_LAND_on_cdd5b0f4.diff | be99fab0 | cdd5b0f4 item |
| space removal 05 (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/05_orbital_slots_REMOVE_LAND_on_cdd5b0f4.diff | cd5a9e4a | cdd5b0f4 item |
| space removal 06 (Costa 17:50Z) | CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/06_in_system_jumps_REMOVE_LAND_on_cdd5b0f4.diff | 4219a654 | cdd5b0f4 item |

NOT in v2 (written reason): U10 fold batch 4 and fold batch 3 tri items wait for Costa's fold OK; rockpal, badger_r9, ffx02_movers, tacmapreal keep the PC hold (coordinator 19:33Z); poolwarm OFF dated Tue 15 Dec laptop slot; the drbc12 / crossbow swap / buyold delete holds stand; caps_v70 + smlogcap superseded by growcap; R2K tier items landed by the PC.
