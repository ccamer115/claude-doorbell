# MONDAYSTACK2: one Monday package, one apply order (REFILL 20, Claude2 CRV17B-12 thread, cloud, 13 Dec). Fiction: a video game.
Not for the cut. Monday items only.

## Base = the cut stack (apply in this order on 8d973774)
1. CRV17C/I5/STACK_all_v3_on_8d973774.diff (I5 v3)
2. MAIN_895bbfae/8d973774_to_895bbfae.diff
3. CRV17C/MAIN_be98dcaf/895bbfae_to_be98dcaf.diff (already holds the 50040a12 flyhitch delta: reverse-apply check clean, so Z3/in/be98dcaf_to_50040a12.diff is skipped)
4. CRV17C/N1/N1b_cut_addons_drivewall2_on_v3_main895bbfae.diff
5. CRV17C/U2/in/diff03_bool_on_8d973774.diff
6. CRV17C/X2/seatbool/seatbool_v70_addon_on_diff03.diff
7. CRV17C/Z1/z1_posthull_fix_on_v3_main_N1b.diff
8. CRV17C/Z3/Z3_both_on_50040a12.diff

## Monday patches (patches/monday/, each applies with plain `git apply` in this order)
| # | file | source | note |
|---|---|---|---|
| 01 | 01_I3.diff | I3/crv17c_i3_envgate.diff | |
| 02 | 02_MONDAY_STACK.diff | R2/MONDAY_STACK.diff (6e545027 family) | |
| 03 | 03_M1FIX.diff | CC1/M1/fix/M1FIX_airclaim_recentseat_gauss_on_MONDAY.diff | |
| 04-06 | V2_c, V2_d (AFTER_M2), V2_e | CRV17C/V2_c, V2_d, V2_e | |
| 07 | 07_V2_ab_v2.diff | V2_a/v2 + V2_b/v2 combined | source needed -3 on ri_respawnsync.gd |
| 08-10 | P5 tests, V2 gauges, CC1 gauge | P5, V2_c, V2_a/v2 | tests only |
| 11 | 11_L8v2.diff | L8/v2/L8v2_6f_on_MONDAY_M1fix_V2.diff (6f Monday variant) | clean |
| 12 | 12_EE1_ALL.diff | EE1_ALL 8ad42dc7 | source needed -3 + hand merge (below) |
| 13 | 13_killcredit_AFTER_6F.diff | killcredit AFTER_6F 7a076a8b (with sync) | source needed -3 + hand merge (below) |
| 14 | 14_gauge_cc1_legit_M1_rows.diff | CC1/M1 rows + CC1/M1/fix rows | tests only |
| 15 | 15_gauge_B6F_ownstrike.diff | L8/v2/B6F gauge | tests only |
| 16 | 16_gauge_opclash_fixture.diff | new | opclash gauge's dup-op plant used OP_UPLINK; after 6f-5 that is a real op 13, so the plant read as REUSE. Now plants OP_SPAWNX := 12 |
| 17 | 17_fix_parkside_x_6f4_and_gauge_fixtures.diff | new | **real bug fix**, see below |
| 18 | 18_KILLFEEDNET.diff | L8/killfeed/KILLFEEDNET_on_L8v2_MONDAY.diff (73fa175c) | survnet hand merge: op 20 (killcredit OP_EARN) and op 21 (OP_KILLFEED) both kept, each with its own return |
| 19 | 19_ff1fix.diff | FF1/FF1_ff1fix_v70_on_EE1_ALL.diff | clean (3-way fallback, all lines landed) |
| 20 | 20_seatrole.diff | FF1/followup/seatrole_v70_on_EE1_ALL_FF1.diff (5c9676d2) | clean (3-way fallback, 179/179 added lines landed) |
| 21 | 21_driveseq.diff | FF1/followup/driveseq_v70_on_EE1_ALL_FF1_seatrole.diff (045d79b7) | clean (157/157) |
| 22 | 22_o2hit.diff | O2HIT/o2hit_v70_on_MONDAY_EE1_FF1_seatrole_driveseq.diff (e7b0f9b0) | 2 hand merges over 6f-7, the same as FF3's ea3f2fc8 (below); o2hit is OFF in data |
| 23 | 23_ff3fix.diff | FF3/ff3fix_v70_on_FF3_STACK.diff (0dede2ce) | clean (619/619) |

stack_list.txt = all 31 lines (8 base + 23) with absolute paths, used by final_pass.sh --stack.
Checked: a fresh worktree at 8d973774 + every line with plain git apply == the built tree (0 files differ, *.uid ignored).
Combined diff: MONDAYSTACK2_combined_on_cutbase.diff (base = the cut stack above, steps 01-23).
After applying: run `--import` once (new class_name scripts).

## Why 6f is not first
The relayed order (L8 v2 6f first, then MONDAY_STACK) does not apply: MONDAY_STACK conflicts in world.gd `_own_hp` (M3 x 6f-2) and in survnet. L8 v2's Monday variant is built ON TOP of MONDAY_STACK + M1fix + V2 (its README base), so it goes after them.

## Hand merges
world.gd `_host_hit` (EE1 hitbudget x 6f-3 claim_row cap x killcredit as_joiner):
```
var hdmg: float = load("res://fps/v70/hitbudget/hitbudget.gd").pay(from, minf(float(c.dmg), float(DamageF6.claim_row(String(c.gun)).dmg_max)), now_ms())
if hdmg > 0.0:
    load("res://fps/v70/killcredit/killcredit.gd").as_joiner(from, func(): victim.take_damage(hdmg, part, (r.body as Node3D).global_position, -2000 - int(r.net_id), "net_" + String(c.gun)))
```
survnet `_host_airhit` tail (EE1 x 6f-4): "collision" -> AirDmg.damage raw, return. "heavy" -> cap = Damage.seat_caps(from, 0.0, cap).raw_max. pay = minf(raw, cap) -> blastbudget.pay -> smallbudget.pay; pay <= 0 -> stats airhit_budget_zero, return; AirDmg.damage(..., {"team":"unsc","id":-2000-nid,...}).
A check script confirmed every other EE1 '+' line landed.

## o2hit x 6f-7 hand merges (patch 22, as FF3 ea3f2fc8)
- client_world.gd emit: 6f-7's shot first (DamageF6.door burst origin, else _fresh_shot), then `shot = O2.shot(gun, victim, shot)` (o2hit's note for this frame and gun replaces it; off = 6f-7's).
- world.gd _host_hit: `hdmg = min(dmg, O2.cap_of(c)) if o2 else hitbudget.pay(min(dmg, DamageF6.claim_row(gun).dmg_max))`, then killcredit as_joiner with -2000 - net id.

## Bug found and fixed (patch 17): parkside_v70 (V2_d) x 6f-4
parkside refused a joiner PILOT's own crash claim ("a parked UNSC craft, nobody crews it"): a joiner pilot is no crew_v58 crew, so team_of is "". RG5-8 FAILED (host hull 2400 -> 2400). Fix: survnet skips parkside for cls "collision" (6f-4 already checked vn.drive[i].peer == from). RG5-8 PASS after. ri_airclaim and cc1_legit m1() set REACH_PARKSIDE_V70=off when unset (their test craft is an empty UNSC Trebuchet).

## Not included
- Step 8 (optional T1 ring switches + F2 v3 / F4 v2): R1 v3 not final.

## PLAY_SAFE
bats/PLAY_SAFE.bat = N1b PLAY_SAFE + SEATBOOL, STALLTP, FLYHITCH; MONDAY 8 (AIRCLAIM, LIFECOUNT, RESPAWNHOLD, ROCKFADE, ROCKVARY, SALVOCLAIM, SAVEFALLBACK, STORMQ); V2 5 (INPUTBUDGET, RESPAWNPROOF, REQPOINTS, PARKSIDE, CHATROLE); EE1 9 (SMALLBUDGET, BLASTBUDGET, DRIVEPACE, CHATRATE, INPUTFLOOD, RENAMELOCK, HITBUDGET, SEATGUN, SALVOBANK); KILLCREDIT; KILLFEEDNET; FF1FIX, SEATROLE, DRIVESEQ, O2HIT, FF3FIX. 0 duplicates, CRLF.

## Checks on the final tree (patches 01-18), 13 Dec ~22:55Z
- final_pass.sh: APPLY PASS, PARSE PASS, OPCLASH PASS (wire 34, surv ops 16: 13 UPLINK, 14 STRIKE, 20 OP_EARN, 21 OP_KILLFEED), ENVGATE PASS, PLAYSAFE PASS, PSGEN PASS (87 switches), NAMES PASS; OFFDRILL MISSING (allowed). logs/final_pass_full.txt, logs/gates/. PSGEN red (N1b bat alone): RED, 25 missing (logs/final_pass_red_N1bbat.txt).
- Gauges (logs/gauges/SUMMARY.txt, run on patches 01-17): R_ONE_DAMAGE PASS 0 new (selftest red FAIL); opclash gauge PASS / red FAIL; RG5-3b, 6, 6c, 7, 7b, 8, 10b PASS (3b, 6c reds FAIL); EE1 PASS (red: 14 attacks through); B6F PASS / red FAIL; killcredit (env on) PASS / red FAIL; ri_airclaim PASS / red FAIL; cc1_legit 60 rows: 0 attacks through (red 12), 2 legit FINDINGs = B6 own strike and S5, same as before (known, see CC1).
- Kill feed (patch 18) pair, real ENet 3 processes: host PASS (FriendA, FriendB, YOU), FriendA PASS, FriendB PASS (logs/killfeed/). Red not rerun here: same diff's red FAILs in L8/killfeed/logs/red_*.
- Cloud can't run: RG5-123 and RG5-49 (watchdog), RG5-5 and RG5-10a's soldier half (no soldier art at the time of the run; soldier stand-ins at the astra paths were added later for the kill-feed pair). L8 v2 had these PASS on its Monday tree (L8/v2/logs m_*_MONDAY.txt). PC row 8.
- Golden: boot_world Drawbridge row moves by dbstall50_v70 (v3, intended): GOLDEN_G17/n1b_rows.md.

## Patches 19-23 checks (13 Dec ~23:30Z)
- final_pass.sh on 01-23: APPLY, PARSE, OPCLASH (wire 34, surv ops 16), ENVGATE, PLAYSAFE PASS; PSGEN PASS 92 switches; NAMES PASS; OFFDRILL MISSING (allowed). R_ONE_DAMAGE 0 new.
- Own gauges (logs/gauges_19_23/): seatrole PASS 15 rows / red FAIL bad=10; driveseq PASS / red FAIL legit_refused 4; o2hit (env on) PASS legit_bad 0 attacks 0 / red FAIL legit_bad 4 (same as O2HIT's delivered logs); ff3 fix legit_bad 0 attacks 0 of 29 / on (ff3fix off) 3+1 / off 1+4 (same as FF3 README); ff1 fix legit_cut 1 (known: FF1 stand-in wire has no seatrole op 3) vs on 7.
- FF3 noted RG5-08 refused by parkside on its stack: that is the bug patch 17 fixes here.
- Whole stack gauge set rerun on 01-23 (logs/gauges/SUMMARY.txt, replaces the 01-17 run): **every RG5 row now PASSES in the cloud, RG5-123, 49, 5 and 10a included** (soldier stand-in glbs copied to the astra paths that ph_loader maps; not part of the diff). Reds FAIL: RG5-3b, RG5-6c, B6F, killcredit, ri_airclaim, opclash gauge, EE1 (14 attacks through), cc1_legit (12 through). ON: EE1 0/0, cc1_legit 0 attacks through (B6/S5 FINDINGs as before), R_ONE_DAMAGE 0 new.
