# K4_WAVEMIX HANDOFF (hard stop at 98 %, 15 Dec ~11:25Z). Claude2 cloud. DEMO-CRITICAL: Costa wants these waves. Fiction: a video game.

## State
- **Step 1 (OFF for G22): done, not stacked.** `wavemix_off_g22_on_v7e.diff` (sha b165e26c, on v7e) makes three changes:
  - flips data/v70/wavemix.json `wavemix_v70` to false;
  - sets swreg default to false;
  - adds the wavemix_v70 entry to data/v70/off_reasons.json (reason = the PC K4 numbers, date 2026-12-17, row = PC_ROW_WAVEMIX with the fix).
  - Gates were NOT run on it.
  - The golden boot_world moves by -21 meshes (the wavemix pools are no longer built). That is expected.
- **Step 2 (frame cost): measured in the cloud, partly.**
- **Step 3 (fix): NOT started.**
- **Trees** (cloud, lost on recycle):
  - /root/w/v7e = 40c89b29 + v7d + v7e diff (commit 4dca60d8), rig + .godot imported, holding the probe files below;
  - /root/w/k4 = the same commit plus the OFF diff, uncommitted.

## What was measured
Cloud, v7e, stand-in box art (the real wraith/shadow glbs and their compound colliders are NOT in the cloud). Endless wave 6 (start 24:55, the PC row's start), 180 s of game clock, headless `--fixed-fps 60`. Wall ms per frame = the CPU work of one frame, with no GPU part.

| arm | wall mean | p95 | alive mean (max) | tanks / Millipedes out |
|:--|--:|--:|--:|:--|
| off | 35.2 | 62.8 | 15.1 (48) | 0 / 0 |
| on | 43.0 (+7.8) | 71.3 | 21.3 (**58**) | 4 / 1.55 |
| tanks only (transports pool 0) | 37.7 (+2.5) | 63.6 | 15.1 (48) | 4 / 0 |
| transports only (tanks pool 0) | 36.6 (+1.4) | 63.7 | 21.3 (**58**) | 0 / 1.1 |

- Cloud frames are 2-3x the PC's. Only the differences matter.
- **Vehicles alone:** in the 25:15-25:45 stretch with no soldiers out, 4 Bombardiers + 1 Millipede cost about +6-8 ms over off (about 23 -> 31 ms), with box stand-ins. That is script/physics cost, about 1.5 ms a vehicle in the cloud.
- **Soldiers:** frame cost tracks Amalgam alive very strongly (off: 0 alive ~23 ms, 48 alive ~53 ms).
- **Suspect 1 (biggest, also on the PC): the Millipede troops push alive soldiers past the OFF peak (58 vs 48)**, in both "on" and "transports only".
  - Their 12 troops land (2 loads of 6) on top of what the Cicadas/Spirits bring, so alive goes over the cap. inf_cap() = cap - 4 x heavies would be lower still with 4 tanks.
  - Not yet found where the cap is bypassed. The Millipede admission is survadmit.holds(sv, n) every 2 s (wavemix.tick), and aboard() counts the roster while walking.
  - Look at: the order of Millipede launch vs Cicada/hold-ladder launches; whether the ship/hold path checks alive + aboard after the Millipede troops land; wavebudget_v70 skipping the governor-hold path. Get the full SURVIVAL log of one "on" run (wm_cost.sh filters to WAVEMIX lines: widen the grep).
- **Suspect 2: per-vehicle script cost.**
  - beetle_drive.drive_cmd runs every physics tick per vehicle and calls OS.get_environment("REACH_BEETLEWALK_V67") twice (_target and old_rule; uncached env reads, ~1-2 µs each).
  - _separation() builds `drives(surv) + surv.beetles` (new arrays) every tick.
  - load() is called per tick for shellfeel/beetlefix.
  - vehicle_v58._process runs the render-side tick (treads, wfx warm, wraithfx, blast tick, engine audio) for each vehicle.
  - Not yet split. tests/v70wmcost/wm_toggle.gd (written, NOT run) toggles _process / _physics_process / freeze on the wave vehicles in 4 s phases and prints mean ms per phase.
- **Suspect 3 (PC only, can't see in the cloud):** real art. wraith_LOD0.glb is used at every distance ("LOD1/LOD2 not taken" per PROVENANCE), and the sealed compound COLLISION glbs (88 KB for the wraith) hit terrain/rocks.
  - PC pass 1 ON p95 32.0 vs pass 2 19.1 suggests first-draw pipeline hitches on top (pass 1 was the first arm of the ABAB).

## What to try (in order)
1. **Fix suspect 1 behind a new switch (e.g. wavemixcap_v70).**
   - Make every Millipede load and every ship/Cicada launch share one ceiling, so alive + aboard never passes the OFF peak (inf_cap()).
   - Gauge: wm_cost.sh on vs off, alive max must be <= the off arm's.
   - Red: the switch off shows 58 > 48.
   - Cheap and also cuts PC cost (soldiers dominate AIBUDGET).
2. **Cache the two env reads in beetle_drive** (an envonce pattern, read once), and build the _separation list once a tick. These are small and safe.
3. **On the PC:** run PC_ROW_WAVEMIX.bat with arms. wm_cost.gd already supports WMC_ARM=off|on|tanks|transports|parked (the data override is in memory).
   - Add a windowed variant (no --fixed-fps) that reads draws; arms nodraw (wave vehicle meshes hidden) and nocol (one box shape) are worth adding to name render vs collider cost.
   - If render: give the wraith/shadow rows a visibility range (hide or LOD past ~300 m) or merge their meshes.
4. **Ship ON** once the PC row passes ON p95 <= 16.67 ms and draws <= 1,000, with the switch plus its PLAY_SAFE line.

## Files
- **probe/:** wm_cost.gd, wm_cost.sh, wm_toggle.gd. They go in tests/v70wmcost/.
  - Run: `GODOT=... bash tests/v70wmcost/wm_cost.sh <arm> 180`, about 6 min per arm in the cloud.
  - REACH_SURVEND_CONTROL=nolose is set, because the headless base falls and the clock stops otherwise.
- **logs/:** wmc_off/on/tanks/transports.txt (WMC rows every 10 s, plus SUMMARY and STATS).
- **wavemix_off_g22_on_v7e.diff:** step 1.
