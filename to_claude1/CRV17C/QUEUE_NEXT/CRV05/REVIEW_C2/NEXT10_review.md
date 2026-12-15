# G6 hostile review: CRV-05 NEXT10_BUILD (combined 82b11aa9 on v6 fce9b2ab), Claude2 cloud, 15 Dec 01:26Z
Tree /home/user/w/rv (v6 + NEXT10 committed as "NEXT10 82b11aa9 (review)"). Diff applies clean, --import clean.

## Reds by ENV (the PLAY_SAFE way), measured
All 7 gauges: ON rc 0 PASS; REACH_<X>_V70=off rc 1 FAIL. No inert env reds (unlike R123 / loadfinish).
vmapforget 3 fails, logkeep 2, cmdtick 1, preloadfail 2, survctl 2, vrowsonce 1, riderhitphys 1.
PLAY_SAFE_lines.bat: all 7 lines present (VMAPFORGET LOGKEEP CMDTICK PRELOADFAIL SURVCTL VROWSONCE RIDERHITPHYS).
Deletes 1 + 2 have no switch (Costa OK 01:02Z); no PLAY_SAFE line needed.

## Findings
1. MED vrowsonce (FIX SENT): the shared build runs on every snapshot tick even with 0 or 1 joiner, where it only adds work.
   Measured in the cloud with the gauge's 40-vehicle rig, us per snapshot tick, ON vs OFF:
   - 0 joiners (LAN host waiting, or everyone left): 172 vs 0.5.
   - 1 joiner, steady (dedupe on): 234 vs 180.
   - 2 joiners: 281 vs 364. 7 joiners: 509 vs 1290.
   Fix: vrowsonce_fewjoiners_on_NEXT10_82b11aa9.diff (cead81cf) builds only with 2+ joiners. After it: 0 = 0.3 vs 0.3; 1 = 181 vs 185; 2+ unchanged gains.
   New row VR-WIRE: the gauge never touched the vehnet wire line, so removing it went unseen. Now PASS; it FAILs with the guard removed (seen).
   ON PASS, env off still FAIL.
2. LOW preloadfail: at preload.gd:189 (threaded request refused), a resource recovered by retry is kept but _after_load is not called.
   The worker-failure site (:256) does call it, so recovered effects at :189 miss their warm draw. Suggest calling _after_load(String(p4), rr) there.
   INFO: retry() is a synchronous main-thread load outside script_budget_us. It is harmless only while the load screen is up; see the loadfinish item (loads finishing after the lift).
3. LOW logkeep: keep() removes the old .prev before the rename. If the rename fails, both generations are gone.
   That can happen on Windows when a second local instance has the log open (PC host plus local joiner). Suggest renaming to a temp name first, or removing .prev only after a successful rename. Otherwise sound: died_last_run is read before keep().
4. INFO survctl: in an exported build (OS.has_feature("template")), REACH_SURVIVAL_CONTROL / NOSHIPS are ignored unless REACH_DEV_CONTROLS=on.
   If any PC Test Build bisect relies on those levers, its bat needs REACH_DEV_CONTROLS=on. No v6 bat line uses them (grep 0).
5. OK, checked:
   - vmapforget: release_peer why "" only; rejoin gets a new peer id.
   - cmdtick: per-tick credit; old wall path is intact when off.
   - riderhitphys: skips only in the riding branch; tick() is keyed on the same crew_ride_v58 meta as CrewV58.riding.
   - vrowsonce row equality (VR-SAME); vel_of and flag_bits are pure.
   - delete 1: the removed lines were the same condition negated, so dead.
   - delete 2: no remaining caller of brains.on / session.early_on / stall_on in fps, client, tests or tools (grep).
   - Goldens: SAME per the author's handback (PC hit_table / soldier_trace rows owed for riderhitphys).
