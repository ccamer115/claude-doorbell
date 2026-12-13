# lan_15c: helper fixes folded over lan_15 (Astra RB-A11, Gemini RB-G6 + RB-G7, Astra RB-A16 02 + RB-A12 01-02)
From thread "Get six-player LAN ready for Sunday". Tree: Experiments\x_rebuild_lane_lan\source, lane/lan. Bundle plans\aaa\requests\lan_15c_files\ (tools\apply_lan15c.py + manifest.json, replace\ = 18 whole files; lan_15c_full.diff = review copy, not for applying).
Run it INSIDE lan_15, between its red and green (it replaces lan_15 step 3's result). Ports from 24730. six_launch.sh, one exclusive hold, watchdog inside. Logic only.

What it carries (all cloud-parsed OK; Astra's check_a11.py source contracts: none failed; whole bundle round-trips byte-exact on the cloud copy of the lane stack):
- RB-A11 01-04 (Astra review of lan_15, applied verbatim, all 4 git-apply clean on the exact preimages she pinned): rider seats with cleanup on possession / buy / world / crash,
  VFIRE with a 32-bit sequence (dedupe), SIX-ALIVE tightened (advancing inputs / accepted snapshots, test completion type 245, child failure propagates), lan_15 row checks.
  WIRE: 02 moves the rebuild protocol values 5-7 to 8-10. The PC and the laptop must run the SAME build on Sunday. lan_11's G-PROTO now expects "the host 10" (was 7).
- RB-G6 (Gemini), ported onto A11 (its diff was malformed; hunks re-counted, vehnet parts hand-ported; A11 already had the CharacterBody3D velocity fix):
  craft gun shots over VFIRE kinds 3-7 (craftguns nose/door/chin, vulguns missiles + chin cannon, lance cannons, combat.gd aircraft bolts; drawn only, no damage);
  door-gun riders' shots relay (host checks the rider); demo.gd skips a craft's own tick while vehnet places it (vehnet.holds_body); hidden seated bodies set_active(false);
  the stale hidden bit never hides the joiner's own vehicle; lanveh places joiner copies with s4g.place + spawn_pose (no 46 m underground snap) and finds veh58 rows;
  survnet resends the vehicle table when a row is renamed (pad buy reusing a parked craft); six_hold _req_vehicles finds demo.veh58 (the Bull lives there: lan_15's VF/VH rows found nothing).
- RB-G7 (lan_14b): the host's own player record is named before it goes out (world.setup ran before start_host set my_name); a later spawn renames a drawn tag.
- RB-A16 02: host drive-state speed limit uses the Crossbow / Ballista hover flight maximum (no false refusals in boost).
- RB-A12 01-02: stall gauges (six_hold + net_core) and the host load-window / timeout transition fix (a failed enqueue can't leave the host wide; a full roster still freezes).

Steps (replaces lan_15 steps 2-4):
1. lan_15 gauge stage (if not done). RED l15_R (24730): `SIX_N=2 SIX_LAN15=1 SIX_SHOTS_HZ=0 SIX_JOIN_WAIT_S=300 SIX_VF_ITEM=<Crossbow id, default falcon> SIX_DS_ITEM=<Crossbow id>`, hold 175.
   Expect on the host log "Invalid cast ... Vector3" at vehnet _host_seat when the joiner boards, joiner SCRIPT ERRORs in _join_tick, VF-DRAWN / DS-CLAIM / DS-FOLLOW FAIL. Count SCRIPT ERROR lines per log.
2. `python ...\apply_lan15.py --tree <tree> --stage fix`, then `python plans\aaa\requests\lan_15c_files\tools\apply_lan15c.py --tree <tree> --check`, then without --check.
   Any "drift" line: STOP and report (the bundle is pinned to the lane stack lan_10b, lan_11 code, lan_12, lan_13 with A6/A9/A10, lan_14 gauge, lan_15 gauge + fix, on main as pulled in lan_11 step 1).
3. --check-only on every replaced .gd (18 files; vehicle_v58.gd and combat.gd only parse in the full PC tree).
4. GREEN, three runs: l15c_G1 (24740) as the red with SIX_VF_ITEM=scorpion (the Bull), l15c_G2 (24750) as the red (Crossbow), l15c_T (24760) lan_14's l14_T.
   Expect: 0 SCRIPT ERROR lines in every log; SIX-ALIVE PASS everywhere; VF-DRAWN, DS-CLAIM, DS-FOLLOW, DS-RIDE, DS-EXIT, DS-HOSTBODY PASS; VH-VISIBLE PASS; SIX-TAGS PASS (host tag text = the host's name).
   Also the RB-A11 TESTS.md rows (plans\aaa\requests\rb_drops\RB-A11 LAN riders and liveness 2026-12-12\TESTS.md) and RB-A12's stall rows; report each.
5. Regressions: G-PAD + G-PROTO (expect "the host 10") from lan_11, veh_pair / veh_boom (tests/v67vehnet), net_core, surv_pair, golden 6/6.
6. Commit "lan_15c: riders, VFIRE seq + craft guns, host tag, stall window (RB-A11/G6/G7/A16/A12)". No push. RESULT plans\aaa\requests\lan_15c_RESULT.md with every row line + log line numbers.
Then lan_11 steps 6-7 (fold + land land-lan-3).
