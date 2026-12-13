# CRV17C K8: Costa's playtest notes n01-n31, status on v3 (cloud, 13 Dec ~18:30Z). Fiction: a video game.
Tree read: 8d973774 + I5 stack (= v3 content, checked in CRV17C/I7) ; main 895bbfae adds shellair_v70 only (MAIN_895bbfae diff).
Source of the note texts: every file I can read (CRV17B backlogs, CRV17C READMEs, N18/RB-G16_REPORT, FLYIN_HITCH, LIFTOFF_CHECK, sync branch to_claude1/to_claude2).
**The note tracker itself is not on sync or in project files**, so 13 notes (n04, n05, n07, n12, n13, n19, n22-n26, n28, n30) have no text I can see. They are listed as UNKNOWN, not guessed. One paste of the tracker fills them.
"In code" = checked in the tree, not taken from a README.

| Note | What Costa saw (short) | Covered by | Gauge result (cloud) | In v3 / main, ON? | PC / laptop rows owed |
|---|---|---|---|---|---|
| n01, n02 | fly-in first-play hitch / stall | FLYIN_HITCH (flyhitch) | no 5-7 s stall on ac57a0e2; ~1.0 s first-play hitch -> 0.3 s (kinematic teleport sweep 423,540 -> 152 pairs); red sweep FAIL | in I5 stack (FLYIN_HITCH diff first in apply order), ON | PC first-play timing in the windowed build |
| n03 | Drawbridge won't fly slower than 90 m/s | CRV17C B5 (no patch) | slow flight works on main: stallflight overwrites the old 0.4 x top floor; gauge B5 | already in main (stallflight_v69 + fl_01 folded) | dbstall50 pilot recovery stays OFF by design; PC hand check |
| n06 | Flight -> Hover handover on VTOL craft | RB-G16 diff 01 (ruling 2A: only Z toggles) | (PC lane) | the Z-hover hint is in data/v69/flyin.json on 8d973774 (in code); full diff 01 status: PC's | PC row of RB-G16 |
| n08 | survival clock runs during spawn / LAN unfreeze | N18 diff 02 | (PC lane) | in main 8d973774: dropin.holding_clock() in dropin.gd and crashobj.gd (in code) | - |
| n09, n10 | liftoff tilt / upset on hover takeoff | hovertrim_v68 + tiltsafe_v68 (LIFTOFF_CHECK) | lab: 4 craft PASS, red notrim FAIL; **desert (CRV17C C1): Moth, Crossbow, Ballista, Trebuchet PASS, upsets 0; red 550 upsets** | in main, ON | 30 Hz row; real-art nose clearance at -68 deg pitch (C1 note) |
| n11 | Crossbow / Ballista Shift boost too slow | RB-A25 patches (boost rows add_g 20, jerk 6 -> 15) | (PC lane) | falcon row present in data/v69/boost.json (in code) | boost FX: CRV17B 15 boostfx_v70, ON |
| n14, n15, n16 | LAN polish: name tags float 2.5 m, parked checks too strict (vehnet seat, door gun) | N18 diff 03 | (PC lane) | in main 8d973774: Label3D parented to the soldier model (client_world.gd ~262), parked-or-landed-or-resting checks in vehnet.gd:273 and doorseat.gd:68 (in code) | - |
| n17 | Firebase auto turrets must fire and show on the joiner | CRV17C B4 (parked), CRV17 2 aatgt_v70 | in-process gauge PASS (missile turns 23 deg on target); pair row SKIP (no turrets without art) | aatgt_v70 in v3, ON | laptop/PC pair with Anvil art (B4) |
| n18 | storm lightning stutter | N18 diff 04 / 04F (PC has it), CRV17B 12 stormwarm_v70 | stormwarm gauge (CRV17B 12) | 04F: PC lane, NOT in main 895bbfae (no strike_near in storm_view.gd, in code); stormwarm_v70 in v3, ON | n18 laptop ABAB (L7 runbook) |
| n20 | LAN joiner snaps back on respawn; rifle hits refused after death | CRV17C B2 respawnsync_v70 | HOSTKILL OK with switch off (lan_17 holds); LOCAL row: OFF FAIL, ON PASS | in v3, ON | real pair row on PC |
| n21 | LAN joiner fps 1 near the Warthog | CRV17C B3 (gauge only) | lan_15f fix holds; no remainder | fix in main (vehnet _kinematic never freezes a VehicleBody3D) | laptop joiner fps row near a Warthog |
| n27 | Bull vs aircraft too weak (Trebuchet 70 -> 57 after 5 shells) | SHELLAIR_V70 (main 895bbfae), CRV17C B6 gauge | ON: 70 -> 50 -> 30 -> 10 -> 0, down on shell 4; x1.0 reproduces Costa's 57 | in main 895bbfae, ON | PC hand check |
| n29 | enemy wrecks bounce instead of settling | wreckdig_v70 (STACK_CHECK), CRV17C B7, K9 follow-up | B7: every craft type in a class table; per-type gauge | wreckdig: in the 5 pm stack lane (STACK_CHECK step 6), NOT in the v3 diff (no fps/v70/wreckdig in the v3 tree, in code) | small-craft bounce numbers (B7 bounce sim / K9) |
| n31 | Low / High graphics setting (1600x900 soft) | PC runner (B1 removed 17:08Z) | - | PC lane, not in v3 | PC timing before the default |
| n04, n05, n07, n12, n13, n19, n22, n23, n24, n25, n26, n28, n30 | UNKNOWN: text not in any file this thread can read | - | - | - | send the tracker lines |

Also seen while building this (not tied to a note number): CRV-02 review fixes A1 remotewatch_v70 (a joiner far from the host keeps its ground; real LAN pair ON PASS / red FAIL) and A6 netlast_v70 (a remote no longer sticks one pose behind), both in v3, ON.
