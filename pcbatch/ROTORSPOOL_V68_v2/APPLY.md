# ROTORSPOOL_V68 v2: a hit rotor winds down (rotorspool_v68, OFF). Claude 1, 9 Dec 2026
**v2 replaces v1. PC run of v1 on x_j125: R2 and R5 PASS, all reds FAIL correctly, but R1, R3 and R4 froze mid-fade. Two fixes:**
- **Gauge fix:**
  - **The cause:** in v1 the WING L hit banked the rig craft to 70 deg. The crash manager disabled it, and ENGDMG pre() then stopped updating e.a. That is correct game behaviour: a disabled craft belongs to the crash rules.
  - **The fix:** the curve and the F1 comparison are now read on REAR R. That engine carries about 4 % of the lift, so the craft stays up and undisabled the whole window. F1's own f_fade ramp makes the same choice.
  - ROT-PHYS is now a 2 s WING L window, which ends before any disable.
  - Expected values scale by the engine's a_blow, and each line prints the craft state.
- **Data file fix:** the PC found data/v68/rotorspool.json missing after the patcher ran.
  - Every arm now opens with ROT-DATA: the file is present and holds flag OFF, 5 s and 0.2, read from disk.
  - The patcher now verifies every copied file by sha256 and prints `COPY-VERIFY: PASS 4 files`.
  - It accepts an explicit `--apply` and refuses unknown options.
  - `--check` lists the 4 files it will copy.
Ruling: Costa 6 Dec 01:05Z, "a hit rotor loses power slowly (momentum), with a slider for how long". Crash Lab rev 18 added the slider, and Costa signed off rev 19 at 01:21Z with hit_spool_s 5 and hit_rotor_share 0.2.
Status: the module was unit-run in Godot 4.7.2 headless (cloud stub, numbers below). It has NOT been run in the real game yet, so the PC rows are owed.

## Cause, read in the V68 fold (x_v68fold2_2026-12-07)
- A. ENGDMG `fps/v66/enginedmg/engines.gd` `_blowout()` marks an engine out. Under F1 (flightdmg_v67) it stores `a_blow` and sets `fade = 1`.
- B. `pre()` line 308: `e.a = F.fade_a(e, dt) if F.on() else 0.0`. This is the only place an out engine's thrust is decided.
- C. `F.fade_a` is a smoothstep from a_blow to **zero** over `fade_s` (4 s). Two things differ from the lab: nothing is left at the end, and the curve is front-loaded flat.
- D. The lab (lab.js 889) uses `rs = lerp(1, hit_rotor_share, t / hit_spool_s)`. That is linear, and it ends at 20 %.
- E. **The live builds don't run engine damage at all.** The fold's data has `enginedmg_v66: false`, and V67S4h PLAY.bat doesn't set REACH_ENGINEDMG_V66. `flightdmg_v67: true` does nothing without it, because engines.gd `on()` is the enginedmg flag. So this package, like F1, only matters once enginedmg_v66 (and airdmg_v66) is ON.

## What it does (switch `rotorspool_v68`, data/v68/rotorspool.json default false; env REACH_ROTORSPOOL_V68=on|off wins)
- **Which craft:** hover aircraft, meaning the bfflight `hover_aircraft` list (pelican, falcon, hawk, ...). Jets keep F1's fade.
- **The curve:** an out engine's thrust goes linearly from what it had down to `hit_rotor_share` (0.2) over `hit_spool_s` (5 s), then holds there until K repairs it or the craft dies.
- **Modes:** applies in HOVER and FLIGHT. This is a GUESS; drop "flight" from `modes` to keep F1's fade in forward flight.
- **No added roll or attitude term.** F1's own torque (sum of r x F about the centre of mass) rolls the craft toward the weak rotor. The lab's `hit_roll_dps` is deliberately not ported: in the game it would double-count, and it would be a script.
- **No AI change, so AIBUDGET is not owed.**
- **Cost:** one cached flag check per OUT engine per tick, and nothing while every engine is healthy.

## Files
- New: `fps/v68/rotorspool/loader.gd`, `fps/v68/rotorspool/rotorspool.gd`, `data/v68/rotorspool.json`, `tests/v68/rotorspool/rotorspool.gd`. The gauge extends tests/v66/enginedmg/test_enginedmg.gd for its rig.
- 1 anchored edit, tagged "V68 ROTORSPOOL": `fps/v66/enginedmg/engines.gd` line 308 (the e.a line in pre()). It is a no-op while OFF.
- The anchor was checked against x_v68fold2 engines.gd. It is byte-identical to the 2 Dec F1 stage copy apart from CRLF line endings, which the patcher keeps.

## Apply
```
python -I tools\patch_rotorspool_v68.py <V68 source dir> --check
python -I tools\patch_rotorspool_v68.py <V68 source dir> --apply     (must end "COPY-VERIFY: PASS 4 files")
python -I tools\patch_rotorspool_v68.py <V68 source dir> --revert      (put-back: restores the .bak, removes the 4 files)
```

## PC rows (one Godot at a time, watchdog on; each row about 1 min)
```
godot --headless --fixed-fps 60 --path . --script res://tests/v68/rotorspool/rotorspool.gd -- --arm=<arm> [--control=<red>]
```
| row | arm | want | red (must FAIL its gate) |
|---|---|---|---|
| R1 | f_spool | ROT-DATA; ROT-SPOOL on REAR R (0.84 @1 s, 0.60 @2.5 s, 0.20 @5 s x a_blow, linear, craft ok); ROT-HOLD (0.20 at 7 s); ROT-PHYS (WING L 2 s: banks toward the dead side, rotor 0.68) PASS | R1a `--control=instant` -> ROT-SPOOL FAIL; R1b `--control=zero` -> ROT-HOLD FAIL |
| R2 | f_tune | slider: hit_spool_s 2 -> 0.60 @1 s, 0.20 @2 s | R2a `--control=instant` -> ROT-SPOOL FAIL |
| R3 | f_jet | REAR R, not a hover craft: F1 fade to 0 untouched, applied 0, craft ok | R3a `--control=allcraft` -> ROT-JET FAIL |
| R4 | f_rsoff | REAR R, switch OFF: out engine = F1 smoothstep to the bit, ends 0 | R4a `--control=on` -> ROT-OFF FAIL |
| R5 | F1 regression | `tests/v66/enginedmg/test_enginedmg.gd --arm=f_fade` and `--arm=f_repair` with the hook in and rotorspool OFF: PASS as before | none |
| R6 | real input | PLAY.bat with `REACH_ENGINEDMG_V66=on REACH_ROTORSPOOL_V68=on`: fly the Drawbridge, take an engine hit, confirm a slow wind-down. Clip for Costa. | none |
Each row prints one final line: `ROTORSPOOL-<ARM>: PASS|FAIL ...` (R5: `ENGDMG-...`).

## Cloud unit run (Godot 4.7.2, stub: the module + a stub bfflight loader)
- Data default: OFF.
- wants(pelican) true; wants(sabre) false.
- Default: 1 s 0.840, 2.5 s 0.600, 5 s 0.200, 7 s 0.200.
- instant red: 0.200 from the first tick.
- zero red: 5 s 0.000.
- hit_spool_s 2: 1 s 0.600, 2 s 0.200.
- v2 gauge: parse-checked in Godot 4.7.2 against a stub base. The real-game run is on the PC (R1, R3, R4 again; R2 and R5 passed on v1, and its 5 reds already bit).

## Gaps
- GUESS: applying in FLIGHT mode.
- Open question for Costa: should a rotor that has wound down to 20 % still be counted as "out" for the K repair? Today it is, so K brings it back to full.
- Costa needs to decide whether to turn enginedmg_v66 ON in the V68 bats (cause E). Without it, neither F1 nor this does anything in play.
