# T1 self-review: 25 riskiest hunks of REVIEW_STACK (136 commits on fec5a422)
Tree: cloud /root/w/t1 (fec5a422 rebuilt from the mailbox diffs + REVIEW_STACK diff, applies clean, --import 0 script errors).
Verdicts: FIXED (diff here) / TEST (gate or row added) / SAFE (why) / NOTE (not a bug today; owner should know).

| # | Hunk (area) | Risk class | Verdict |
|---|---|---|---|
| 1 | ff3mfix carry_by_name (LAN rejoin points) | net authority | FIXED 01: entry was erased before the token check, so an impostor's refused claim used up the real player's carry. Now erased only on expiry or success. Row R3b added (red: pre-fix fix arm FAIL got 0 want 400). |
| 2 | 67 removed switches (V58 loader reads a missing flag as ON) | removals | TEST 02: data/v70/removed_flags.json + tools/v70/rmflag/rmflag_gate.py. PASS on stack; --control=reader/data FAIL; fec5a422 base FAIL (134 data, 49 code). Only 2 live literals, both allowed with reason (net_v67 pointer tag, strip_refusal_v53 force-list const). |
| 3 | airclaim salvo rule (Warthog/Wolverine heavy claims) | net authority, seat | FIXED 03: salvo branch now needs a vehicle_v58 body (_ray) and the shell seat; was "pilot", which made the seatrole gauge FAIL on the stack as delivered (A1 heavy want small). Row L5 added; REACH_AIRCLAIM_CONTROL=salvoseat red FAILs; swreg entry added. |
| 4 | J-97 warthog_rocket salvo_6_heavy bind (RS 109) | removed code still referenced | NOTE, owner call: warthog_rocket is a rover (reqvar/warthog_var_v58.gd); GunLookJ97.fire_tick/step only run from vehicle_v58.gd:610/622 and salvo.gd needs v._ray. The Costa-approved bind is INERT in game; g_binds.gd uses a rig so it cannot catch this. Drop the bind or port the hook to the hog path (PC look check). Coyote rotary and Wolverine salvo do run. |
| 5 | seatrole op 3 + vehnet _host_seat/_join_tick | seat race | SAFE: claim and op 3 ride the same reliable ordered channel 0; my_seat checked the same tick. NOTE: host trusts any role value (LAN trust model). |
| 6 | vsnapchunk | net | SAFE: one vehicle row never spans chunks; joiner orders per vehicle; gauge PASS. |
| 7 | netseat + tokenbucket fold | net | SAFE: host clock now_ms; buckets keyed per peer (small growth); gauge PASS. |
| 8 | blast/hit/small budgets | net, memory | SAFE: per-peer buckets bounded by peers. |
| 9 | airclaim recent seat | net | SAFE: recent_of validates instance. |
| 10 | marinelan carry | net | SAFE. |
| 11 | sharecap | memory | SAFE: gauge PASS. |
| 12 | combat.gd craftgunsnd/basegunsnd | hot path | SAFE: _cgs_own flag; voice pools capped by WfxVoices. |
| 13 | aipulse | AI | SAFE: new surv node per run; lull 30 s / every 60 s, no starvation. Joiner HP not counted (design). |
| 14 | aidiff | AI hot path | SAFE: aim_error_deg reassigned before multiply (no compounding); brain new per spawn; hash() non-negative. |
| 15 | nearmiss / friendreact / moralebreak / hurtswing | AI shared state | SAFE: all 3 on_near_miss callers set shooter; team filtered; gauges PASS. |
| 16 | widefront / ridgeline / aitells | AI | SAFE: squad ids unique (surv_w%d_s%d_%d); _goals small growth; gauges PASS. |
| 17 | perfload + new per-frame load() calls | hot path | SAFE (cached by ResourceLoader) but NOTE for T4: vehsweep/clips.gd:196-197 gearlow, aipulse/aitells/seatrole/airclaim load() per tick. |
| 18 | hawkfloat _visual | visuals | NOTE: pulses model children by delta; a child added mid-pulse would drift up to 0.12 m. No runtime adds to the Hawkmoth model found, so safe today, fragile. |
| 19 | scrapecrash | net traffic | NOTE: on the joiner, own-craft scrape AirDmg sends OP_AIRHIT reliable every tick while scraping. Correct, but chatty. |
| 20 | rolltakeoff / gearlow vs gearfast | flight | SAFE: FF.override keep/restore correct; #104 still holds stowed; _agl ray twice per tick (minor). |
| 21 | heatmap / fogdark / tacflyer / tackey | UI | SAFE (heatmap COW handled). fogdark gauge = CLOUD-ONLY (needs desert art) -> PC row. |
| 22 | hourtwo retire / onebuilder_v59 / hangar_doors / squadmind proof | removals | SAFE: equivalent paths (nightfix.json values, r7 always, perf.gd proof only). |
| 23 | splashup / simlod / zkeep / jets_nohandover / beamlock / survnet.on_fire / netcap.trim_dict | removals | SAFE: off at fec or dead code; covered by gate 02. |
| 24 | helischeme_v2 retire | removals | SAFE: was false at fec; heli2.gd reads _flag only from tests; flight_hover is the ruled scheme. |
| 25 | tests that cannot fail (l4b test_onebuilder / test_samescenes quit(0) after FAIL) | tests | SAFE by harness: ci/verify.sh judges output lines; off control string exists in ship_builder.gd:22. |

Also seen (pre-existing, not from the stack): AI-fired rotary/salvo rounds credit id -1000 / player_round, same as vehicle_v58 shells line 1217.
