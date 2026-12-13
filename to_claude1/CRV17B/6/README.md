# CRV17B item 6: desfarall_v70 (half-rate motion on hosts: what is really live, made safe for joiners). Fiction: a video game.
Base: main 8d973774 + CRV17 stack (no overlap). Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Switch **desfarall_v70**: default ON in `data/v70/desfarall.json`; env `REACH_DESFARALL_V70=off` wins (PLAY_SAFE.bat). Reader `fps/v70/desfarall/desfarall.gd`.

## Diagnosis (read in code): the item points at a lever that is already superseded
- `fps/v61/perf/soldier_cost.gd:45` (V61 half-rate legs) is off three ways: `perf_v61` is false in data/v61/perf.json and not set in the PLAY bats; its `net_wrap` guard is for the old merge021 two-seat MergeNet host, not the V67 LAN host; and `soldier.gd:426-428` zeroes every V61 mode when the FLOORWALK 30 Hz clock is on.
- **The 30 Hz clock (`soldierclock30_v66`, on in data and `REACH_SOLDIERCLOCK30_V66=on` in the PLAY bats) already steps every soldier's legs at half rate on every machine, host included.** Turning V61's rule on would add nothing; stacking it is excluded by design.
- What is live and **not** safe on a LAN host is **desfar_v66** (`REACH_DESFAR_V66=on`, `REACH_DESFARHIT_V66=on` in the PLAY bats): a soldier more than 300 m from **the host's player** steps once every 6 ticks (10 Hz), his hit boxes move only on those steps, and if he dies beyond 80 m he drops no weapon. It looks only at the host's player, so a soldier fighting right next to a joiner 300+ m away from the host is choppy, his boxes lag, and his gun never drops.

## Fix
With the switch on and this machine a LAN host (`boot.world.role == "host"`), "far" means far from **every** player: the host's player, each joiner's body (`world.remotes`) and held bodies. This covers the step rule (cached and live paths) and the weapon-drop rule. Single player, joiners and switch off behave exactly as before. Cost: soldiers near joiners now run at the normal 30 Hz on the host (the correct cost of 7 players). It is not measured; the PC's LAN pair would show it.

## Gauge `tests/v70desfarall/desfarall.gd` (measured)
desfar on; host player at origin, a joiner 1,000 m east; soldier J 10 m from the joiner, soldier F far from both; 60 ticks through `DesFar.steps()` on both paths.
| Row | ON | red env =off |
|---|---|---|
| NEARJOIN: J steps 30/60 on both paths and drops his gun | 30 / 30, drop kept, PASS | **10 / 10, drop skipped, FAIL** |
| FAR: F still 10/60 and no drop | PASS | PASS |
| SOLO: no joiner, J 10/60 (single player unchanged) | PASS | PASS |
