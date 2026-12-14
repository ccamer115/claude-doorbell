# g19fix_02 RESULT (13 Dec 2026, evening): diagnosis of Costa's G19 notes A-F. No fixes, nothing committed.

Fiction: a video game. Test code only. Runner measurements, **not independently checked**. Every run CONTENDED: Costa was playing
(ProjectReach.exe) during A-C and the first D runs. He stopped at about 20:35; after that I ran windowed (F, and the D stills), with a
watcher that closes my window if his game starts (it never fired). Other agents' Godot runs were active the whole time (3 during F).
Nothing here is a timed gate.

## Flags first

1. **D, Air Pad: every stuck spot I walked into is one cause, the 8 deck strips removed on 5 Dec.** `hatch_fix_119` (note in
   `data/v66/desert/anvil_collision_art.json`) took out 8 `WALK_HATCH_*` collision strips, because they had no visual within 0.5 m. That
   leaves 1.1 m wide trenches in the deck collision, while the deck **looks** continuous (stills `D_*.png`). You drop 15-28 cm to the
   sand under the deck, and the far edge of the trench is a step you can't walk up (the player has no step-up). **This is the confirmed lip:**
   I got the coordinator's exact normal, (0, 0.51, 0.86): a 17.2 cm step at (79.25, -69.94), the trench of `WALK_HATCH_01_2_02`. Same cause
   at x 59.33 (`04_1_01`, every west row, normal 0.98/0.20, 28 cm), x 98.09 (`02_1_02`, 28 cm) and x 68.67 (`04_3_02`, 15 cm). The capsule
   radius (0.345 m) puts each stop exactly at a strip edge.
2. **D, the south apron edge is also a 28 cm step.** Walking in from the sand at (79.25, -54) stops at z -54.6 against a face whose top is 45.925
   (sand 45.645), normal (0, 0.20, 0.98). The west side at x 52 is already deck, so the west rim was not a wall; that earlier reading was the
   04_1_01 trench. The east leg hit a vertical face at x 101.95 (contact y 46.7): a real wall or another piece, not looked at.
3. **A, the C12 aft stair has no collision at all.** You walk straight through the drawn stair and stop at the aft deck's face, which is
   41 cm up and closed by `COLLISION_RampLeaf_Aft` (a stowed ramp leaf, 2.7 m tall). Jumping fails 6 times out of 6. The C12 walk-in builds
   only the forward bay (known gap G-DRBC12-AFTBAY).
4. **B, the C12 rear turret has no seat.** Its `SEAT_GUNNER_REAR` / `ENTRY_GUNNER_REAR` / `MUZZLE_REAR` markers exist, but no code reads
   them (grep of `GUNNER_REAR` in fps/ is empty). D77 has the same unbound markers, so this is not a C12 regression. Its ball and barrel
   (z 17.05-18.52) sit outside every collision piece, so shots and bodies pass through it.
5. **B side finding: C12 Marines board at D77 coordinates.** `fps/v66/vehsweep/pelican.gd:39-44` `_markers()` reads `P77.row()` (the D77
   package). On the C12, the vehsweep passenger rows are D77 seat spots (troop_1 seat [-2.03, 1.93, -2.35], board toe z 3.922).
6. **C, engines-off was NOT reproduced.** Hold-Ctrl shutdown worked on the C12 every time (sand and pad, parked and after a real landing),
   the same as D77. The cause in Costa's hands is still open (best guess: he was in FLIGHT mode, Z; see C).
7. **F: the first death's extra time is CPU in the physics step. It's that craft's own ground tick and its wreck build landing in one
   frame, plus soot copies that are never shared.** Same seed, 5 windowed runs, first vs second Cicada death frame: 107.8/73.0, 113.0/63.9,
   83.5/58.5, 131.8/(PNG-polluted), 132.1/69.4 ms. The extra 24-63 ms is in **physics** every time; draw stays 4-6 ms. "Spirit N" and
   "Cicada N" are **the same craft** (`ship_pilot.gd:618` and `survdrop.gd:285`, same idx). Cicada 0 is disabled at 3:51 and crash-lands,
   then is shot on the ground at 3:56: its own `mgr.gd:1210 _tick_roll` / `mgr.gd:189 _crush` (14-24 ms) runs in the same step as its wreck
   build (`mgr.gd:291 on_destroyed` → `:580 _to_wreck`, 35.6-37.3 ms by the game's own CRASHPROF). Cicada 1 dies in the air at 4:05, and its
   wreck hits the ground 2 s later in another frame (`to_wreck` 22.2-23.4 ms). So it's **positional** (died rolling on the ground), and
   probably not "first" as such. `sootshare_v70` (ON in G19) **doesn't share**: `soot_made` goes 0 → 244 → 488 → 732, 244 copies on every
   wreck, 11.7-18.4 ms each. **Not tested: whether the blast was on screen.** My camera aim didn't take (stills show the player indoors at
   the base), so a first-sight draw cost is not ruled out.
8. **F side finding: a 10.3-11.9 s single frame at survival start (runs 1 and 2)** in `fps/v66/vehsweep/exit.gd:132 fall_tick` (move_and_slide counted as
   self time, 2 calls). It happened in my probe's start at clock 170 s, before the measured window. It is not shown to happen in a normal play
   start. Worth one look (see F).

Lane tree: `Experiments\x_rebuild_lane_fps_s1` (worktree of x_rebuild_lane_fps), detached at main `7747611d`. Logs:
`Experiments\x_rebuild_lane_fps_s1\source\logs\g19f2_*.txt`. Probes: `source\tests\g19fix02\probe_g19f2.gd` (A-D) and `surv_death.gd` (F).
Runners: `g19f2_run.sh` (headless) and `g19f2_win.sh` (windowed, closes its own window if ProjectReach.exe starts). Env = G19 `PLAY.bat`'s
REACH_ lines, scratch APPDATA/settings/saves, REACH_NOGRAB=1, shared lock, rowdog 900 s. Files I added to that lane (not via git): the 12 C12
package files and 16 imported outputs copied from the integration / switch trees, plus load_A2's class cache and uid cache (the lane's
were stale). The lane was clean at `1249d385` before I moved it. Backups of
the originals: `C:\Users\costa\AppData\Local\Temp\claude\s\187554748429\scratchpad\gscc_before.cfg` and `...\scratchpad\uid_cache_before.bin`. The lane is not in REGISTER.md.

---

## A. C12 rear stairs / aft bay (measured, headless, `g19f2_walk_c12`)

- **What I saw.** Forward bay: walk-in floor y 1.5-1.7, local z -12.28..-6.21; ramp z -6.21..-4.05, rising from -0.18 to 1.7. Walking (real W)
  stopped at the ramp toe, local z -3.77, against `Walk_ramp` (normal y 0.66). One jump got me onto the floor (a side finding: the forward ramp toe snags).
  Aft bay: from z 5.2 I walked straight through the drawn stair. Ray columns at x 0, z 6.0-8.5 hit only the desert tile (local -0.10), so
  that stair has no collision. I stopped at z 8.34 against the face of `COLLISION_BayDeck_Aft` (deck y 1.28-1.69, z 8.69-12.74). Jumps reached
  local y 2.21 (deck top 1.69) but hit `COLLISION_RampLeaf_Aft` (x ±1.08, y 1.68-4.39, z 8.67-9.00, a vertical face) and fell back. 6/6
  failed. `DoorPost_L/R_Aft` (x ±1.07..2.34, y 1.68-4.42) close the rest of the doorway. `Aft_Step_01..07` collision sits stowed under the
  deck (y 1.36-1.47, z 8.81-11.08: the "stairs stowed" pose).
- **Cause.** `fps/v69/drbc12/drbc12.gd:135-148`: `walk_markers()` skips markers with n > 10 (the aft bay), comment G-DRBC12-AFTBAY.
  `fps/v66/bfflight/walkin.gd:58-59, 86-87, 143, 164`: the C12 branch builds the forward bay only. The C12 collision JSON carries the aft
  ramp leaf and doorposts in their **closed / stowed** pose, so the aft bay is sealed even though the art shows an open stair.
- **Suggested fix (switch `drbc12aftbay_v70`).** Build the aft walk-in like the forward one: a walk-only ramp (layer 512) from the aft stair
  foot to the deck top 1.69, and drop or move the stowed `RampLeaf_Aft` / `Aft_Step_*` pieces while the bay is open. Small extra: give the
  forward ramp toe a 5 cm lead-in so walking onto it doesn't need a jump.

## B. C12 rear turret: clip-through and can't operate (measured, headless, `g19f2_seats_c12`, `_seats_d77`, `_seats_c12full`)

- **Seats (SeatDoor), C12 and D77 identical:** 11 = driver, troop_gunner_chin, troop_1-4, troop_6-10 (troop_5 is relabelled as the chin
  gunner, `chingun.gd`). **No rear gunner seat on either craft.** `use_list` at six points (aft bay inside, gunner seat entry, behind the
  tail, tail side, aft stair foot, chin side) offers only "lift".
- **Markers.** C12: SEAT_GUNNER_REAR (0, 2.689, 13.166), ENTRY_GUNNER_REAR (0, 1.71, 12.309), MUZZLE_REAR (0, 2.784, 18.006). D77:
  SEAT_GUNNER_REAR (-2.01, 2.48, -1.66), ENTRY (-1.1, 1.71, -1.61), MUZZLE_REAR (-1.99, 3.49, -0.91). **No file binds them** (grep
  `GUNNER_REAR` in fps/: none). On D77 the only bound turret is the chin (`fps/v70/chingun/chingun.gd:10` relabels the front-most troop seat; bound for the player at
  `fps/systems/combat.gd:342` `player_tick`, for Marines at `fps/v58/crew_v58.gd:220` `ai_tick`, seat rows via `fps/v66/bfflight/doorseat.gd:34-39`); the Drawbridge
  pilot's LMB fires the roof missiles (`flightctl.gd:203 db_tick`). So "D77 binds the rear turret" is not true either. Neither craft has
  an operable rear turret today.
- **Clip-through.** Full model (MERGE off): `Aft_Ball` AABB x ±1.37, y 1.81-4.45, z 14.37-18.52; `Aft_Cradle` z 15.13-16.37. Collision:
  `COLLISION_TailStation` (x ±1.30, y 1.82-4.43, z 14.44-17.05) and `COLLISION_Tail` (z 12.65-16.82). Rays from behind hit TailStation at
  z 16.65-16.94. No piece within reach of MUZZLE_REAR (z 18.0), so the **last ~1.0-1.5 m of the ball / barrel (z 17.05-18.52) has no
  collision**: that's the part you walk or shoot through.
- **Suggested fix (switch `drbc12reargun_v70`).** Bind a rear gunner seat from SEAT/ENTRY_GUNNER_REAR through the one seat door (Rule 10:
  same seat code as the chin gunner, a body-type/seat switch) and aim from MUZZLE_REAR. Add a collision piece for the ball and barrel out to
  z 18.5 (Rule 15 / Astra package fix if the art's collision should carry it). Separately fix `vehsweep/pelican.gd:39-44` to read the C12's
  own markers when `drbc12_v69` is on (switch `drbc12seats_v70`).

## C. Hold-Ctrl engine shutdown on the C12 (measured, headless, `g19f2_engoff_*`)

- **What I saw (real Ctrl through ri.gd).** C12 parked on sand: engines off at 3.03 s. Parked on the pad deck: 3.03 s (gear rays hit
  AnvilBody, gap 0.020). Flying arm (Space 4 s, climbed 15.2 m, then Ctrl held through the descent): first contact 5.08 s, off at 8.10 s
  (3.02 s after touchdown), on sand and on the pad. D77 control: identical (3.03 s / 8.10 s). All 4 gear rays hit, normal y 1.00, speed
  0.000. **Not reproduced.**
- **Candidate causes (guesses, unmeasured):** (1) Costa was in FLIGHT mode (Z) when he landed: `fps/vehicles/flight_model.gd:74` only calls
  engoff when `FlightHover.flies(c)` (HOVER), so in plane mode the hold never runs. (2) He landed while still sliding (> 1.5 m/s) or on < 3
  gear rays (`fps/v70/engoff/engoff.gd:95-96`). (3) He let go of Ctrl less than 3 s after touchdown. (4) A LAN-client path.
- **Suggested next step (switch `engoffwhy_v70`, log only).** Print one line when Ctrl is held for 1 s but nothing fills (mode,
  contact_count, speed). The next play then names the cause. If (1): either run engoff in plane mode too, or have the HUD say "switch to
  HOVER (Z)".

## D. Air Pad: inner-ring drop / stuck spots and "weird squares" (measured, headless `g19f2_pad`, `_pad2b`, `_pad3`; stills windowed `_padstill2`)

- **What the deck collision is.** The deck is not one plate. It's ~60 `WALK_HATCH_0x_y_zz` boxes (43 or 75 mm thick, 1.08-1.09 m wide)
  laid in stepped tiers, plus the four `COL_WELL` side walls and a 0.75 m-strip apron (top 45.925). Tier tops (world): 45.669 / 45.709
  (centre), 45.733, 45.797, 45.817, 45.861, 45.925 (outer). Sand under the deck: 45.645 (the pad is sunk 18.96 m by `s4gairsink_v67`). The
  flat `WALK_PLATEN_000` is ~17 m below (glb y 1.38-2.0), so it doesn't carry a walker. Tier steps of 2-6 cm are walkable (the
  centre → west leg climbed 45.669 → 45.733 → 45.797 without stopping).
- **The trenches (the confirmed lip).** `hatch_fix_119` removed WALK_HATCH_01_2_02, 02_1_02, 02_3_01, 02_4_02, 03_2_02, 04_1_01, 04_3_02
  and 04_5_02. Radial rays from the centre (79.25, -77.94) find sand at: +x r 5.5-6.6, 10.9-12.0, 18.5-19.6; -x r 9.8-10.9, 19.6-20.7
  (and an 8.7-8.8 seam); ±z r 7.8-8.8; and 0-1.2 m at the very centre in all four directions. Walking with real W, each stop sits one
  capsule radius (0.345 m) from a strip edge:
  - south to north at x 79.25: across the 45.925 and 45.817 tiers, dropped at z -69.4 to the sand, **stuck at z -69.94 against the 45.817
    edge, normal (0, 0.51, 0.86), 17.2 cm: the coordinator's lip**, the `WALK_HATCH_01_2_02` trench (body z +8.25).
  - all 15 rows from the west (z -91.9..-63.9) and both `_pad3` west legs: stuck at x 59.33, normal (-0.98, 0.20), 28 cm: the
    `04_1_01` trench (the next strip's west edge is at x 59.675).
  - east to west on the x arm: stuck at x 98.09 (normal 0.98, 0.20, 28 cm): the `02_1_02` trench (edge 97.747).
  - centre to west: stuck at x 68.67 (normal 0.82, 0.57, 15 cm): the `04_3_02` trench.
- **The edge from the sand.** South: a 28 cm step onto the apron at z -54.6 (normal 0, 0.20, 0.98); 117 stuck samples. West: x 52 is
  already deck. East: blocked at x 101.95 by a vertical face (contact y 46.7), not identified. So walking onto the pad from the south sand
  is blocked by the apron edge.
- **What it looks like** (stills `g19fix_02_out\D_deck_from_south_strip.png`, `D_deck_from_east_arm.png`, `D_deck_quadrant_diag.png`).
  The deck draws as continuous panels with seams, a landing circle and markings. There's no drawn gap where the trenches are, so you fall
  into what looks like solid deck. **"Weird squares", my guess:** the drawn panel grid squares, whose collision is missing or stepped
  under you. There is also a thin pale-blue band along the far deck edge in the south and diagonal stills; cause not looked at. Costa's
  squares are not confirmed. Ask him which ones he meant, or point at the still.
- **Suggested fix (switch `airpaddeck_v70`).** The `hatch_fix_119` check ("no visual within 0.5 m") was probably wrong for these 8 strips:
  the stills show deck drawn there. Put them back as walk-only plates (layer 512, mask 0, like `AnvilStairRamps` at
  `anvil_layout.gd:146-158`) at their neighbours' heights: 8 boxes, 1.09 m wide, rows as in the 5 Dec note. If they are solid in the art,
  restore them as normal collision instead. Add a walk-only ramp over the south apron edge (28 cm over at least 1 m) and wherever else the
  pad meets the sand. Red control: the same walking legs with the switch off must stick at the four spots above.

## E. Drawbridge missiles look poor (static read of the code, no stills)

- **Which script.** The Drawbridge pilot's roof missiles: `fps/v67/flightctl/flightctl.gd:203 db_tick` fires pairs from MUZZLE_MISSILE_L/R
  every 2 s through `fps/v66/vulghost/vulguns.gd:344 _round`. The model is `vulguns.gd:530 _missile_model`: **3 MeshInstance3D + 1 OmniLight3D, no particles**: a body cylinder r 0.14 x 1.8 m (10
  segments), a 0.45 m nose cone, one additive flame cone, and an OmniLight (energy 1.6, range 6 m). **No smoke trail, no particles.** It
  flies straight at 260 m/s (`data/v66/vulghost/vulghost.json`: speed 260, life 6 s, damage 160, radius 7). `flightctl.json` already lists
  it as a borrowed fill (gap G-V67-FLIGHT-DBMISSILE).
- **Super MAC / vehsweep missile, for comparison** (`fps/v66/vehsweep/missiles.gd:28-72`: 2 MeshInstance3D + 1 OmniLight3D + 1 CPUParticles3D): body r 0.16-0.2 x 2.6 m, a shader flame cone 2.2 m,
  OmniLight energy 2 range 12, CPUParticles3D smoke (60 puffs, 3 s life), homing, 900 m/s (`data/v66/vehsweep.json:350`).
- **Suggested fix (switch `dbmissilefx_v70`).** Build the Drawbridge rounds with the vehsweep missile's model and trail (one missile look
  in the game, Rule 10), keeping the Drawbridge's own speed and damage numbers. The real art is Astra's (gap row stays open).

## F. First enemy ship explosion hitch: first vs second death (measured, WINDOWED, CONTENDED)

Costa stopped playing at about 20:35, then I ran windowed. The watcher closes my window if ProjectReach.exe starts; it never fired. 3 other
agents' Godots were running, so the box was **CONTENDED** and the absolute ms are inflated; compare within a run. Renderer: GL
Compatibility (AMD), so there is no on-disk shader cache, and the pipeline-compile monitors (Vulkan only) say nothing; I don't cite them.
Tools: `surv_death.gd` = the fps_19 frame split (copied from `fps_19_files/surv_peak8.gd`: physics | nodes | tail | draw, plus nodes added),
printing every frame over 50 ms with the survival clock, and the soot / wreck sensors each second. `gdprof_spike.py` (fps_18) ran on ports
6117-6121 (≥ 100 ms in runs 1-2, ≥ 60 ms in 3-5). Runs 4-5 also had the game's own `REACH_CRASHPROF=on`. Survival started at clock 170 s (W1
at 180 s). I did not use `probe_ship_death.gd` (not in main). The deaths came naturally, at the same clock times as Costa's play log: 3:51
Spirit 0 DOWN, 3:56 Cicada 0 destroyed, 4:01 Spirit 1 DOWN, 4:05 Cicada 1 destroyed. **Spirit N and Cicada N are the same craft** (same idx:
`fps/v67/survival/ship_pilot.gd:618`, `fps/v67/survdrop/survdrop.gd:285`).

Frame split at the death frames (ms; the baseline frame in the window is ~35-45 ms). Runs 4-5 saved PNGs at 236.75 and 245.05/245.15; that
cost lands in the frame **after** the death frame ("before physics" 146-199 ms), so I list the death frame itself:

| event | run | frame | physics | nodes | tail | draw |
|---|---|---|---|---|---|---|
| Cicada 0 destroyed, first (236.68-236.70) | 1 | **107.8** | **82.3** | 13.2 | 3.0 | 5.1 |
| | 2 | **113.0** | **94.5** | 8.6 | 2.1 | 4.6 |
| | 3 | **83.5** | **66.1** | 8.6 | 1.8 | 3.7 |
| | 4 | **131.8** | **108.9** | 11.6 | 2.8 | 4.6 |
| | 5 | **132.1** | **111.8** | 11.8 | 2.2 | 5.3 |
| Cicada 1 destroyed, second (245.10-245.12) | 1 | **73.0** | **53.1** | 8.2 | 2.5 | 5.6 |
| | 2 | **63.9** | **46.5** | 7.5 | 1.9 | 5.1 |
| | 3 | **58.5** | **43.9** | 6.0 | 1.8 | 4.1 |
| | 4 | (PNG save in the same frame: 226.2, physics 67.0) | | | | |
| | 5 | **69.4** | **55.0** | 5.4 | 1.8 | 6.4 |
| Cicada 2 destroyed, third (325.07, fatal_touchdown) | 1-5 | 58-109 | 45-91 | 4-7 | ~2 | 4-6 |

Each death adds ~385-401 nodes (the wreck: AIRFRAME 210, TURRET_CHIN 35, 19 collision shapes).

Where the physics ms go (CRASHPROF = the game's own timers, runs 4-5; gdprof = profiler, which lists 16 functions, so a parent's "self"
can hold children it didn't list):

| | first (Cicada 0, shot on the ground while rolling) | second (Cicada 1, shot in the air) |
|---|---|---|
| CRASHPROF `to_wreck` | 35.6 / 37.3 | 23.4 / 22.2 |
| of it `soot` | 17.1 / 17.7 | 11.7 / 16.3 |
| CRASHPROF `blast` | 8.1 / 7.9 (splash 4.8) | 4.0 / 1.9 |
| same-step crash tick of **the same craft** (gdprof) | `mgr.gd:1210 _tick_roll` 14.5 (run 3); `mgr.gd:189 _crush` 24.4 (run 2); `hulldmg.gd:280 apply_area` 11.3 (run 1) | none: its wreck hit the ground 2 s later (4:07), in another frame |
| soot copies made (`soot_made`) | 0 → 244 | 244 → 488 (third: → 732) |

- **Which bucket, and why the first.** All of the extra ms are in **physics**: the base guns' `_physics_process` → `baseguns.gd:184 _hit` →
  `fortweap.gd:182 hit` → `airdmg.gd:228 destroy` → `crash/mgr.gd:291 on_destroyed` → `mgr.gd:580 _to_wreck` → `mgr.gd:806 _soot`. Draw,
  tail and nodes stay flat. The first Cicada is heavier because of **how** it dies, not because it's first. It was disabled at 3:51 and
  crash-landed, and the base guns kill it while it rolls on the ground. So its own roll/crush tick (14-24 ms; inferred to be its own: it's the only downed craft then, and there are no wrecks before it), a bigger blast (8 vs 2-4 ms)
  and a dearer wreck build (36-37 vs 22-23 ms by CRASHPROF) all land in one physics step. Cicada 1 is shot in the air, so its build and its
  ground impact fall in different frames. Costa's log has the same times (the seed repeats), so his first death very likely carried the
  same pile-up. The extra ~14 ms of `to_wreck` on the ground kill that isn't soot was not split further (it's the `_to_wreck` steps
  CRASHPROF doesn't time).
- **sootshare_v70 doesn't share** (measured: `soot_made` +244 on every wreck, both `shot_down` deaths included, so it's not the `k`-by-cause
  key). The key is the source material's instance id (`mgr.gd:820`), and every wreck brings fresh materials. My guess (unmeasured) is the
  per-craft copies made by hull damage (`hulldmg.gd:339 _darken`, `HullDmg.apply_to_model` at `mgr.gd:617`). Soot costs 11.7-18.4 ms on
  every wreck.
- **Open suspects from the request, status.**
  - Pooled-craft first-ARRIVAL shader builds: the pooled-mesh half of fps patch 6 is `poolwarm_v70`. It landed in code
    (`fps/v70/c2b/poolwarm.gd`, called from `wfxwarm/warm.gd:184`) but is **OFF in G19** (data false, no PLAY.bat line, no POOLWARM line in
    Costa's play log). Not measurable here (GL Compatibility).
  - Wreck-build soot ~19 ms: **confirmed** at 17-18 ms on the first death, but it's paid on every wreck.
  - Impact tick ~75 ms: the same-step ground tick was 14-24 ms here, on top of the build.
  - C12 / new art first drawn: draw stayed 4-6 ms. **But the blast was not on screen in any run.** My eye aim didn't take: the PNGs at
    236.75 and 245.15 show the player indoors at the base. The one draw spike in the window was 80.0 ms at 241.02 (Spirit 1 DOWN, run 5
    only).
- **Not tested: a first-sight draw cost with the blast in view.** That needs a staged run with the camera on the wreck
  (`probe_ship_death.gd cicada fatal base` from rb_drops) on a quiet PC.
- **Suggested fix (no build here).** (1) `wreckspread_v70`: build the wreck over 2-3 physics steps (hide the craft and start the CFX blast
  now, move the meshes, soot and collision on the next steps), and skip a craft's own roll/crush tick in the step it's destroyed. (2)
  `sootkey_v70`: key the soot cache on the pooled template's base material, not the per-craft copy, so `sootshare_v70` really shares;
  `soot_made` must stop growing after the first wreck of a type. Gauge: this probe's first-death physics ms against the second's, and
  `soot_made` per wreck; red controls `REACH_SOOTSHARE_V70=off` and the spread switch off.
- **Side finding (flag 8).** Just before the window: one frame of 11,949 ms (run 1) and 10,342 ms (run 2), in
  `fps/v66/vehsweep/exit.gd:132 fall_tick` (11,652 / 10,135 ms self over 2 calls, under `dropship/controller.gd:465 tick` ←
  `flight_model.gd:25`). Then ~50-56 ms a frame of `fall_tick` for the next few frames (run 3). This is a pilotless craft falling with
  `move_and_slide` (`exit.gd:~160`), at my probe's start (clock jumped to 170 s). Not tested in a normal start; it may hide under the load
  screen (Costa's load lifted at 21.0 s) or be probe-only. Worth one headless check.

Files in `plans\aaa\requests\g19fix_02_out\`: `play_last_copy.log` (Costa's current session log); `g19f2_dth1..5_spikes.txt` (gdprof
dumps); `dth_clock_236.75.png`, `dth_clock_245.15.png` (run 5: the player's view at the two deaths; the blast is not in it); and
`D_deck_from_south_strip.png`, `D_deck_from_east_arm.png`, `D_deck_quadrant_diag.png` (Air Pad deck). Not taken: A, B and E stills. A-C ran
headless while Costa played; after he stopped I used the window time on F and D; E needs a flying Drawbridge firing.
