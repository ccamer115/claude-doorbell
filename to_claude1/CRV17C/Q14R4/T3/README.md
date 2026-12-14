# T3 memory soaks by mode (refill 4), cloud thread "Clear red items", 18:13Z 14 Dec
Tree: main fec5a422 + red-thread chain 1-16 + FF3's sharecap_v70 and caps_v70 diffs (applied, not mine). Cloud: Godot 4.7.2 headless, fixed 60 fps, stand-in art.
Counter: Performance MEMORY_STATIC. Growth scan: tests/v70hostmem/sscan.gd, covering the static vars of every loaded script and every node's script containers (nested).
LAN survival is FF3's soak and is not repeated here.

## Results
| mode | run | static MB start -> end | slope | objects / nodes | top growers (scan) |
|---|---|---|---|---|---|
| Desert skirmish (survival off), host + 1 steady joiner | 30 min (logs/skirmish_pair_*.txt) | 517.1 -> 554.9 | +21 MB in the first 6 min (load-in, waves), then 538 -> 555 over 24 min = **~0.012 MB/s** | flat (43.8-43.9k / 20.0-20.1k) | net histories (world.view_by_shift 57k floats, view_err/_best 6.4k, vehnet.view_err 1.9k; netcap_v70 OFF in this tree, ON in the warnings thread's diff); names cache bounded (~60k). All small. |
| Kerel ship fight, host only (the net code has no Kerel path) | 30 min (logs/kerel_30min.txt) | 195.2 -> 272.3 | **~0.043 MB/s**, a sawtooth when the gun log trims itself | flat (4.2k / 1.0k) | fps/weapons/weapon_sm.gd log (the guns' state-machine debug log, ~0.9 KB a line, kept to 20,000 lines = up to ~18 MB); squad_v58 tracks (FF3's caps_v70 bounds it); names cache bounded |
| Kerel, smlogcap ON vs OFF | 12 min each, side by side | ON 195.2 -> 231.2; OFF 195.2 -> 235.3 | ON ~0.05 MB/s | flat | ON keeps the log at 2,000-2,500 lines |

## Fix shipped: smlogcap_v70 (ON)
smlogcap_v70_on_fec5a422.diff (sha 0cfe6f56; applies on plain fec5a422; chain entry 17).
- What it does: weapon_sm.gd's debug log keeps its newest 2,000 lines (cut back at 2,500), down from up to 20,000 lines (~18 MB). No game code reads it. The gauges that do read it clear it first.
- Files: fps/v70/smlogcap/smlogcap.gd, data/v70/smlogcap.json, fps/weapons/weapon_sm.gd (one hook line + preload), data/v70/swreg.json, tests/v70smlogcap/.
- PLAY_SAFE line: set REACH_SMLOGCAP_V70=off
- Gauge tests/v70smlogcap/run.sh (5,000 moves through the real go()). ON: PASS, 2,495 lines, the newest line is the last move, 2.2 MB. RED (off): FAIL, 5,000 lines, 4.4 MB.
- tests/v58/test_sm_weapon.gd passes ON: table arm 8/8, fight arm 3/3.
- Goldens A/B (data flag): 6/6 byte-identical.

## Open (reported, not fixed): Kerel residual ~0.05 MB/s with no script owner
With the log capped, the Kerel fight still grows ~36 MB in 12 min. Objects, nodes and orphans are flat, and no script container grows that fast. So it is engine-side: physics, servers, or allocator churn. Caveat: in the cloud the Kerel hall has no art (no derived/draw.bin, and the floor stamp needs CRLF rooms.json), so the soldiers fight in an empty board. On the PC the shape may differ.
PC row that settles it: godot --headless --fixed-fps 60 --path . -s tests/v70memsoak/ri_kerelsoak.gd -- --mins=30 --every=60 (harness diff below), once as is and once with REACH_SMLOGCAP_V70=off. If the PC also grows ~3 MB/min with flat objects, the next step is bisecting the Kerel arms (soldiers on/off, kerel_r2_v62 on/off).
Desert skirmish (~0.012 MB/s after load) needs nothing.

## Harness (tests only)
t3_soak_harness_tests_only.diff (sha 508e7fe2):
- tests/v70memsoak/ri_kerelsoak.gd (Kerel soak, KSOAK lines)
- sscan.gd scan_tree (every node's script containers)
- pair_mem.sh HM_MODE=skirmish, PS_MAX_S. Run line: HM_MODE=skirmish PS_FIGHT_S=1800 PS_MAX_S=2300 tests/v70hostmem/pair_mem.sh pair <port>.
