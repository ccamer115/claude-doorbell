# E2 re-verify every v3/v4 switch on PC main 9eafa8af (cloud, 14 Dec ~23:55Z)
Tree: e7219965 + MAIN_e7219965_to_9eafa8af.diff.gz (7f25668f, 356 files, applies clean) + cloud rig (L3 .so, flat r16 + far_16m, stand-in glbs ph_glb.py, imported).
Scope, 57 switches: 15 flipped ON in data by v3/v4 (+ drbfan PC), 14 new swreg entries, 43 swreg default false->true (Y8/B6 syncs). static_57.tsv.

## Drift found (4)
1. drbfan_v70 (PC-landed, ON) has NO PLAY_SAFE line in REVIEW_STACK/v4/PLAY_SAFE_e7219965_full.bat: playsafe runtime gate RED "MISSING; the PLAY_SAFE line leaves it ON".
   Fix: add  set "REACH_DRBFAN_V70=off"  (reader live: the gate's runtime check reads the env). If the PC bat already has it, refresh our copy.
2. rockvar_v70 is OFF on 9eafa8af (v3/v4 shipped it ON). Reason is written in data/v70/rockvar.json (RV-MATCH on the real FTK kit, PC row owed) but there is NO date. NO-OFF rule wants a date: suggest the Tue 15 Dec PC row.
3. drawnbody_v70 is ON but its swreg gauge is tests/v70rockvar/rockvar_gauge.gd (its RV-GHOST row). With rockvar OFF that gauge always FAILs (RV-VARY/RV-TWIN: 0 varied), so drawnbody has no gauge that can pass on 9eafa8af.
   Fix options: rockvar_gauge prints RV-GHOST verdict on its own line / exit, or point drawnbody's swreg gauge at the B1 RV-GHOST owner run with REACH_ROCKVAR_V70=on.
4. Not landed on 9eafa8af yet: D6 riderlos red exit (Q14R7/D6, efcb4869) and X6 03 (millishield, held). riderlos/run.sh red still exits 0 on main.

## Checked and fine
- Every in-scope switch is ON in data, swreg default true, swreg gauge + red present, gauge file exists.
- swreg GREEN, comdrift PASS (991), gaugecov PASS 201/201.
- PLAY_SAFE runtime gate (playsafe_gate.py --godot, v4 bat): 213 of 215 OK (each line read by a live reader); drbfan missing (above), hitfill_v70 known (--dataonly).
- Reds, run as each swreg "red" says (documented_reds.tsv): hitcache, perf61, seatshadow, survadmit, desfarall, g_binds (tracers/rotary/salvo/recoilfeel) --control=off all FAIL; g_pel95 both env off FAIL (ON PASS); store_hangar env off FAIL (ON PASS); netred2 red=all FAIL.
- Generic "PLAY_SAFE env off" arm on the swreg gauge (generic_arms.tsv): FAILs for most; where it PASSED, the gauge sets the switch itself and has its own red arm (netred2 sets every REACH_*_V70 itself; headclaim run.sh runs on + red internally; bfinvert tests env off inside as its OFFLINE row; strike/bfland force in code; desnav no red by design). Not drift.
- squadwatch / squadreturn (run.sh): ON PASS, env-off red FAIL. riderlos ON PASS. recutc, tokenname, seatcap, mothfx, hawkfix, pel95, g_perf68 (shadowcut/visrange), desfarcache: ON PASS, red FAIL.

## Cloud-blind (no verdict here, PC owns)
probe_cobra (badger_r9), probe_aaridge, probe_g5look, ftk_gamestills, probe_board_all (desert_v66): textures missing in the cloud (get_width on null) or timeout.
rockall (SOLO/NEARHOST/NEARJOIN) and rockvar RV-GHOST/RV-MATCH fail the same on v4 and 9eafa8af in the cloud (stand-in rocks; GATES v4 says rig-blind).
Gauges that need an arm the swreg "gauge" field does not name: test_crash.gd (--arm=), ri_drbfan.gd (row + --want=on), run_bfflight_tests (JETSTALL row FAIL in cloud, other rows PASS), engglow/gauge.gd.
