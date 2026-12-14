# g19fix_03 RESULT: G19 batch 3 (G, H, I, J, K). Fiction: a video game.

Diagnosis only. No game code changed, nothing committed. Lane `Experiments\x_rebuild_lane_load_A` (claimed: `IN_USE_lane_g19diag.txt`; its old untracked files moved to `moved_untracked_g19diag\`, nothing deleted), detached at main `de8ecb64`. G19 = `da2ae5e8` (tag land-g19add-1); every file named below is the same in both for these items unless said. Runner `g19d_run.sh` (G19 PLAY.bat REACH_ lines, scratch settings and saves, REACH_NOGRAB=1, shared lock, rowdog 900 s, `--fixed-fps 60`). Probe `source\tests\g19diag03\probe_g19d03_trb.gd` (a copy of `tests/v70lowfly/probe_trblow.gd` that also logs the gear clip every tick). Logs `source\logs\g19d03_*.txt`. Costa's game was not running during the runs, but 4 other agents' Godot runs were, so **every timing here is CONTENDED**.

**Lane caveat:** this lane's class cache does not know `MammothGreybox` (2 SCRIPT ERRORs at boot; the g19fix_05 fork hit the same thing), and the lane is missing `assets/v69/drbc12/drbc12_skin_onepane.scn` plus two req icons. In the first runs the probe's seat-in reported `seated false`. The gear and timing rows below are from an **empty** Trebuchet that the probe moves along a fixed line (test autopilot, not the real input path). The gear rule doesn't check whether anyone is seated, so this changes nothing for G. For H it means no cockpit camera and no seated HUD.

## Flags first

**CORRECTION (21:21 ET, supersedes flags 1 and 2 as first written and the matching rows below).** The first G and H rows were from an empty, unseated craft whose flight tick never ran. Reruns were seated: `g19d03_trbseat2/3`, `REACH_FLYIN_V69=off`, SeatDoor retried until it seated (try 7). The flight tick then ran 240/240, and the result is different:
- **Seated HOVER at 5 m/s, 3 m and 10 m over the sand:** the gear clip stayed **stowed** on 240 of 240 ticks (b = 0.00, never unset).
- In those same ticks, `gear_fast` was false 240/240, the clips ray read 3.5 m (under `gear_agl_m` 30), `_parked()` was false, the clips node was physics-processing, not frozen, and ClipCheap skipped no ticks.
- Read against `clips.gd:192-197`, that should drive b to 1 within `gear_s` 2 s. **It doesn't, and I did not find why before the deadline.**
- So **G has a second cause besides gearfast, and it is unexplained. It is likely the real one:** Costa's legs go up even slow and low.
- `gearfast_v67` forcing the gear up at more than 25 m/s or in FLIGHT is still true **from code** (`s4fix.gd:150-156`, `clips.gd:194`). It is not proven by my first rows (they ran no tick).
- The only other writer of a gear channel I found is a reader (`fps/v68/trbscreens/trbscreens.gd:172-180`, read only). `pelmode.after_gear` re-poses the mode clip, not b.
- **Next step:** a print inside the `clips.gd` gear branch (down, gb, dt) on the seated E2, to see whether that branch is reached at all.
- **H:** strike "lowfly never had work" and "low flight costs no more CPU". The seated rows took the stand-in proxy path at 3 m (src proxy 160/240), and the frame is 17.2-17.8 ms median headless at 3, 10 and 150 m (CONTENDED). The 45 fps (22 ms) is still not reproduced: the seated, windowed run was not done.

1. **G (as first written; partly superseded, see the correction above):** below 30 m the gear is forced up whenever the Trebuchet is in FLIGHT mode, or moving over 25 m/s along the ground in HOVER. That is the rule `gearfast_v67` (ON in G19 PLAY.bat), `fps/v67/s4fix/s4fix.gd:150-156`, used at `fps/v66/vehsweep/clips.gd:194`. Height is never checked in that branch.
   - First rows (empty craft, flight tick not running, so they don't prove the rule): gear up on 120 of 120 ticks at every height, `gear_fast` true on 119-120.
   - The height read itself is fine: the clips ray read 3.5 / 6.5 / 10.5 / 15.5 m at 3 / 6 / 10 / 15 m real (0.5 m ray offset).
   - **The legs are only the drawing.** The crash verdict never looks at the gear (`deadstick.gd:394` outcome(sink, tilt, gfrac); hover `controller.gd:322` v69_hover_hit(closing)). A gear-up and a gear-down touchdown at the same sink get the same verdict (from code; not run as a pair).
   - So the crash comes from speed into the ground, not from the gear. In HOVER, sliding at 30 m/s into a dune face that slopes 25 degrees already gives 12.7 m/s into the surface, which is above the `hover_impact_from_mps` 12 where damage starts.
2. **H (CONTENDED, headless and windowed):**
   - `lowfly_v70` is in G19 (b89993ea is an ancestor of da2ae5e8) and ON (data true; PLAY.bat has no line for it).
   - But on this flown line it never ran (lowfly stats free 0 / slid 0). Every tick took the open-air path `cp66_clear` first (`controller.gd:780`). Low flight now costs no more CPU than high flight: median 10-11 ms per tick at 3 m and 9.8 ms at 100 m, headless.
   - So the ~45 fps Costa sees is not the low-flight collision cost lowfly fixed. See the H section for the windowed number.
3. **I (not located; partial):**
   - No "black wall" note or fix exists in the code or notes I could search.
   - The GSCAN fixes (13 Dec: `hulk_fit_shape` true, `bridge_model_collide` true, `city_open_shells` false; `data/v66/desert/desert.json:99-105`) are all in G19.
   - None of them is a ramp-end wall fix. The gscan scanner and the stills were not run; time went to G and H.
4. **J (from code; run pending, see the J section):**
   - Buildings are drawn on the 3D map only by `tacmapreal_v69`, which is **OFF** in G19 PLAY.bat (line 250, `REACH_TACMAPREAL_V69=off`; data default false too).
   - Squads drawn 2D is by design: TACORDERS draws a squad as a 2D counter, and single soldiers as dots only inside `dots_near_m` 700 m (`tacmap3d.gd:1028`, `:1208`).
   - Vehicles: every vehicle in `game.vehicles` gets a model or a fill (`tacmap3d.gd:650-656`, `684-720`). "No vehicles" is not explained by code yet.
5. **K:** answered from code, as the request says. No seat, nothing built.

## G. Trebuchet gear retracts near the ground, then crashes

**What I saw (measured, `logs/g19d03_trb30.txt`, `g19d03_trb15.txt`):** G19D03GEAR rows, 120 ticks each:

| mode | speed | heights | gear up ticks | gear_fast ticks | clips ray height |
|---|---|---|---|---|---|
| HOVER | 30 m/s | 3, 6, 10, 15, 30, 60, 100, 150 m | 120/120 at every height | 119/120 | real + 0.5 m |
| FLIGHT | 110 m/s | 3 ... 150 m | 120/120 | 120/120 | real + 0.5 m |
| HOVER | 15 m/s | 3, 6, 10, 15 m | 90/90 (see note) | 0/90 | real + 0.5 m |

Note on the 15 m/s row: gear_fast was false and the ray read under 30 m, so the rule wanted the gear down, yet the clip stayed up. The clip eases over `gear_s` 2 s and starts from up (the 150 m warm row first), so 90 ticks should have reached about 0.75 down. I did not chase why it didn't (a probe artifact is possible: an empty craft moved by the probe, `ClipCheapV66.vs_dt`). **Not explained.**

**The number:** `gear_fast()` = `plane_mode()` OR horizontal speed > **25 m/s**. When true, `down = 0` whatever the height (`clips.gd:193-195`). `gear_agl_m` 30 m (`data/v66/vehsweep.json:42`) is never reached in that branch.

**Cause (file:line):**
- `fps/v67/s4fix/s4fix.gd:150-156` (`gearfast_v67`, #104, "landing gear pops out in fast mode near the ground"; ON: `data/v67/s4fix.json:14` and `REACH_GEARFAST_V67=on` in PLAY.bat).
- Applied at `fps/v66/vehsweep/clips.gd:194` (the Trebuchet's gear row comes from `data/v66/ffx02/ffx02.json` "clips.vulture": GEAR_DEPLOY by height).
- The same rule is in `fps/v58/craft_anim_v58.gd:190`.
- So a landing approach in FLIGHT, or a fast low HOVER pass, shows the gear stowed until the craft slows under 25 m/s along the ground (HOVER) or changes mode (FLIGHT).

My guess at what Costa saw: he flew low and fast, the legs went up (gearfast), then he touched a dune. The suspected bad height read (ray from inside the hull, no ground tile yet) is **not** it. The ray excludes the craft's own body and read the true height ±0.5 m on every row.

**Does gear-up judge the touchdown worse? (from code, not run as a pair):** No.
- `deadstick.gd:394` `outcome(sink, tilt, gfrac)` has no gear input.
- HOVER contacts go through `controller.gd:322` `v69_hover_hit(closing)`. Closing is the fastest speed into any contact normal (`fps/vehicles/flight_hover.gd:104-110`). It costs 0 hull at 12 m/s, 50 % at 25 m/s and all of it at 40 m/s (`data/v58/craft.json` hover_impact_*; GROUNDHIT 02388b8a, 13 Dec 10:14, in G19).
- The gear clip only moves meshes. The collision pieces and the gear rays (`support_count`) are fixed geometry, so the contacts are the same with the legs up or down.
- So "legs up, then crash" is two effects of one cause (fast and low), not legs-up causing the crash.

**Suggested fix (for Costa to pick):**
- `gearlow_v70`: in `gear_fast()`, keep the gear down under a "landing height" (for example 10 m by the clips ray) when the sink rate or the closing speed is low, so a slow, low approach in FLIGHT shows legs. One test arm: FLIGHT at 8 m and 60 m/s means gear down; red control: switch off.
- If Costa wants legs to matter physically, that is a design call (a gear-down touchdown judged more leniently), not a fix.

## H. ~45 fps flying the Trebuchet

**lowfly_v70:** in G19 and ON. But on these rows the open-air path (`controller.gd:780` `cp66_clear`) caught every tick first ("src none" 120/120), so lowfly never had work (stats all 0).

**Headless (CPU only, no draw, CONTENDED), per-tick wall ms, 119 ticks each, `logs/g19d03_trb30.txt`:**

| mode | h 3 | h 6 | h 10 | h 15 | h 30 | h 60 | h 100 | h 150 |
|---|---|---|---|---|---|---|---|---|
| HOVER 30 m/s median / p95 | 11.0 / 15.8 | 10.5 / 16.3 | 10.4 / 14.7 | 9.9 / 15.3 | 11.1 / 16.5 | 10.6 / 16.1 | 9.8 / 14.0 | 12.3 / 19.8 |
| FLIGHT 110 m/s median / p95 | 10.1 / 15.6 | 9.8 / 14.5 | 10.0 / 15.5 | 9.6 / 14.6 | 9.4 / 14.0 | 10.1 / 16.0 | 10.3 / 15.4 | 9.8 / 13.7 |

Measured: low flight no longer costs more CPU than high flight. The headless frame is about 10 ms, so a 22 ms frame (45 fps) needs about 12 ms more from draw, the seated camera, or the HUD. None of those exist in a headless empty-craft run.

**Windowed (draw included):** see the addendum below if it finished. Not done: the D77/C12 control on the same path, the gdprof spike tool, and draw calls / primitives per bucket. Repeat all of it on a quiet PC with the seated pilot.

**Suggested next step (not a fix):** a seated windowed run with the fps_19 split markers and `RenderingServer` draw calls and primitives, Trebuchet E2 vs the C12 on the same line. Suspects to check (guesses): the E2 FX draw cap is 141 extra draws (`ffx02.json` fx_draw_cap.vulture), the E2 cockpit view draws the whole craft (`e2_cockpit_drawn` true), and the storm layer (see g19fix_05 R).

## I. Black wall after the ramp you can phase through

**Status: not located (partial).** What I checked:
- No "black wall" text anywhere in the lane's code, data or docs, or in `plans\` and `Handoff Documents\` notes.
- The memories named in the request (groundsweep-v68, gscan-v70, edges-lane) are not in this machine's memory folder.
- GSCAN (13 Dec) fixes, all in G19, all data values in `data/v66/desert/desert.json`:
  - `hulk_fit_shape` true: Covenant hulks collide with their drawn sphere, not a box (`desert_game_node.gd:284`).
  - `bridge_model_collide` true, plus `bridge_model_fit`: Gash bridges collide with their drawn LOD0, deck tilted and lifted so both ends meet the rim (`fps/v67/desertrim/rim_build.gd:72-74`, `:118`, `:133`).
  - `city_open_shells` **false** (shipped OFF): city shells keep their solid inner block (`cities.gd:989`, `:996`).
- Ramp-like things in the desert (candidates for "the ramp"): city doorway ramps (`cities.gd:1043`), Anvil stair ramps (`anvil_layout.gd:147`, s4gstairs_v67), pel-site lip ramps (`pelsite.gd:21`, `:28`), the Gash bridge decks.
- **Best guess (not measured):** a Gash bridge deck end. With `bridge_model_collide` on, the deck collides as drawn, but the bridge's end faces / abutment may be single-sided meshes. Seen from the far side they draw black (backface or no lighting), and they have no collision because only the deck LOD0 meshes were made into shapes (`rim_build.gd:133`).

**Next (not done):** gscan over the two Gash bridge ends and the Anvil stair ramp ends, plus a ground still at each end. Then check whether the black face is the bridge model's end cap (no collision) or the terrain under it.

## J. Tactical map: no buildings, no vehicles, squads still 2D

**Switches in G19 PLAY.bat (all tacmap-related REACH_ lines):**

| switch | G19 PLAY.bat | what it does |
|---|---|---|
| REACH_TACMAP3D_V66 | on | the 3D map (M) |
| REACH_TACORDERS_V66 | on | squad counters, orders |
| REACH_TACPOI_V67 | on | POI hover text fix |
| REACH_TACMODELS_V67 | on | crafts' own map models |
| REACH_TACMAPREAL_V69 | **off** | real ground + **buildings** on the map |
| tacbox_v67 (no PLAY line) | data false | fill-model box fix |
| tacsort_v70 (no PLAY line) | data true | (map sort) |

**Buildings (from code):** the map gets the world's buildings, bridges, crash site and big rocks only through `fps/v69/tacmapreal/tacmapreal.gd` (hooks `tacmap3d.gd:225`, `:369`, `:420`). With it OFF, the map shows no buildings at all, placed or bought. Data: `data/v69/tacmapreal.json` `tacmapreal_v69: false`.
- Fix: turn `REACH_TACMAPREAL_V69=on` in the PLAY.bat (Costa's call: it was OFF for a reason I did not find).
- Then check that **bought** structures (the grey Bastion is not a vehicle and is not in req.spawned, per `fps/v70/buy/walkin.gd:4`) are picked up by tacmapreal's one-time harvest (`tacmapreal.gd:182-223`). That harvest runs once after boot (`harvest_done`). A building placed after the harvest likely never appears (guess, from the code shape). Suggested switch `tacbuilt_v70`: re-harvest on a buy.

**Vehicles (from code):** `_update_units` draws every vehicle in `game.vehicles` with its own model, a listed fill, or the side fallback (`tacmap3d.gd:961-1000`, `684-720`). Only Covenant vehicles that no sensor sees are hidden. Before blaming the map I would check two things:
- (a) that bought vehicles are added to `game.vehicles` by their factory (`req.gd:483` `f.make(...)`; `req.gd` only appends to its own `spawned`);
- (b) that the vehicles layer (`host.layers.vehicles`) is on.
That check would be a run, pending.

**Squads in 2D (from code, by design):** TACORDERS draws squads as 2D counters on the overlay (`tacmap3d.gd:1208` `orders.draw(overlay, font)`). Single soldiers are 3D dots only when the camera is closer than `dots_near_m` 700 m (`tacmap3d.gd:1028`). If Costa wants 3D squad markers, that is a design change (switch `tacsquad3d_v70`), not a bug.

**Stills at 3 zooms:** see the addendum if it finished; otherwise not taken.

## K. Bastion driver's seat

Answered from code, as the request said: `fps/v70/buy/factory_mammoth.gd`. The grey Bastion (mammoth_greybox_v68 GB3c) is a walk-in structure with lifts, ramps and a turret pose. It has no driver's seat, by build (`fps/v70/buy/walkin.gd:4`: not a PhysicsBody3D, no driver's door, the seat path is skipped). Nothing to diagnose, nothing built. Scope call is with Costa.

## Measured vs guessed

- Measured (headless, G19 env, probe autopilot, empty craft): the G gear rows, the clips ray heights, the H CPU per-tick times, lowfly ON with no work.
- From code: the touchdown verdict ignores the gear; the hover hit thresholds; tacmapreal OFF means no buildings; squads 2D by design.
- Guessed: the I bridge-end candidate; the J buy-after-harvest gap; the H draw-side suspects.

## Addendum (21:13 ET): windowed runs

**H windowed** (`logs/g19d03_trbwin.txt`, 1600x900, `--fixed-fps 60`, CONTENDED, same empty Trebuchet on the probe's autopilot). The camera stays with the unseated player about 500 m away, so the Trebuchet is not in view and **this is not Costa's seated view.** Per-frame wall ms, median / p95 / max:
- HOVER 30 m/s: 3 m 8.1 / 15.0 / **761** (one stall in the first low row: ground tiles being built, a guess); 15 m 5.6 / 6.9 / 10.1; 40 m 5.0 / 6.1; 100 m 5.8 / 6.7.
- FLIGHT 110 m/s: 3 m 5.7 / 6.9; 15 m 5.5 / 6.6; 40 m 5.6 / 6.6; 100 m 5.6 / 6.6.
- Gear rows the same as headless: up 240/240 at every height and mode, gear_fast 239-240/240.

Measured: with the craft off-screen there are no 22 ms frames, so the 45 fps needs the seated view: the Trebuchet E2 model, its FFX-02 FX and the cockpit camera in frame. Not reproduced. **H stays open:** a seated run (the seat-in failed in this lane, see the caveat) with draw calls and primitives, plus the C12 control on the same line.

**J windowed** (`logs/g19d03_tacmap.txt`, `tests/v66desert/test_tacmap3d.gd` in the G19 env): **no data.** The G19 boot Esc menu stayed open after 4 taps ("still open true"), so M never opened: INPUT failed at "open", DRAWS / CLUMP / FIT all empty. This is a test-harness failure, not a game finding. No stills were taken (`g19fix_03_out\` is empty). J's vehicle count is still open; the next step is the same gauge with the menu-close fixed for G19's start menu (or `tests/v69tacmapreal/ri_tacmapreal.gd`), plus a bought vehicle.
