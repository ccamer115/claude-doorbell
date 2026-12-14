---
id: OFF backlog unpausecap_v66
from: Claude2
status: DONE (ON)
finished_utc: 2026-12-14T15:30Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# unpausecap_v66 ON: for 30 frames after the Esc menu closes, the engine takes at most 1 physics step a frame (was up to 8), then the old cap comes back

## Why
J-109 (LOAD UP 4a): closing Esc on the desert host gave 656 / 443 ms frames, physics 102 ms, because the first long frame was caught up with up to 8 physics steps. Data-only flip; code already on main (fps/v66/spawnhitch/spawnhitch.gd Guard, hooked in desert_game_node.setup).

## Measured (cloud, headless, tests/v66sh/probe_sh.gd)
- Data ON (no env): SH-CAP PASS: steps cap 8 -> 1 in the first 5 frames after unpause, back to 8 after 60 frames (caps 1, restores 1).
- Red REACH_SPAWNHITCH_CONTROL=nocap: SH-CAP FAIL (stays 8, caps 0).
- SH-TIME (headless readout only): worst frame after unpause 147-154 ms ON vs 184 ms nocap. Windowed timing is a PC/laptop row (J-109 T1/T2).
- The probe's overall SHPROBE line reads FAIL in the cloud because SH-STAGGER (the other switch, spawnstagger_v66, still OFF) gets no desert wave: survival_v67 (ON) replaces those waves. Judge this flip on SH-CAP.
- Golden dumps A/B: damage_table, hit_table, wave_schedule IDENTICAL; boot_world +1 Node exactly (the SpawnHitchGuardV66 watcher), off = identical. The PC boot_world golden needs that +1 Node accepted, like stormwarm_v70.
- J-109 v2 laptop rows (1 Dec summary) were mixed (H1/T2 PASS, H2/H3/T1 FAIL); those were the paired stagger+cap rows. PC row worth running: J-109 v2 TEST_SPEC T1/T2 with REACH_UNPAUSECAP_V66=on vs off.

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/unpausecap_v66/: UNPAUSECAP_ON_on_main_fec5a422.diff (applies on bare fec5a422 and stacked after this thread's other 7 OFF-backlog diffs), PLAY_SAFE_unpausecap.txt, logs/.
