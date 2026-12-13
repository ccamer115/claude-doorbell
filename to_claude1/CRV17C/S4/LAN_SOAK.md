# CRV17C S4: cloud LAN soak, host + 2 loopback joiners, 10 min (Claude2, 13 Dec 2026 19:07-19:29Z)

Trees (Linux headless, Godot 4.7.2, 127.0.0.1, shipped SURVIVAL_JOIN.bat env, all new switches at their data defaults = ON):
- **cut** = 8d973774 + main 895bbfae + I5 v3 + N1 (tokenkick, ctlrole, poolwarm OFF) + M8 drivewall2 (pkg/M8_drivewall2_v70_on_v3.diff). N1b was not in CRV17C/N1 yet, so M8/pkg stands in for it.
- **base** = plain 8d973774.
- Cloud stand-ins in both: flat ground, walk grids baked on it, Linux native libs (L3), placeholder rifle/soldier/FX glbs.
Script: tests/v70soak/s4_soak.sh + s4_soak.gd (test code only, s4_soak_test.diff). Host fires in 4 s bursts every 10 s. Joiner A stays the whole time. Joiner B: join, clean leave after 120 s, rejoin, SIGKILL 90 s after its first snapshot, then rejoin and stay (the J9 crash-rejoin path).

## Counts (runs: cut "on2" and base ran side by side; cut "on" was the first run)
| | cut on | cut on2 | base |
|---|---|---|---|
| joins / drops seen by host | 4 / 2 | 4 / 2 | 4 / 2 |
| snapshot stalls (2 s reads with no new snapshot) | 0 | 0 | 0 |
| roster short (roster < 1 + remotes) | 0 | 0 | 0 |
| crash-rejoin got its own body (same net id) | yes (4->4) | yes (3->3) | yes (3->3) |
| rejoin after clean leave (42-48 s later) | new body (nid 3->4) | same body (3) | same body (3) |
| leaks at the end (remotes 2, held [], roster 3) | none | none | none |
| vehnet drive states refused | 0 | 0 | 0 |
| joiner seat claims refused by host ("too far") | 4+ | 4 | 4 |
| desync counters (TUR/turret MISMATCH lines) | 0 | 0 | 0 |
| SCRIPT ERRORs host / A / B1 / B2 / B3 | 196/291/179/179/290 | 191/251/179/179/232 | 191/255/179/179/235 |
| role-check hits (ctlrole) | not instrumented; no joiner sent a host-only message in this soak (roster never wiped) | same | n/a (no ctlrole) |

## What differs from plain 8d973774
- **Nothing in kind.** Every SCRIPT ERROR site in the cut is also in base; the only differences are the same errors at shifted line numbers (fortturret.gd 350->351, desert_game_node.gd 505->507, vehnet.gd 266->273, possession.gd 78->82, dropship controller.gd 675->683) and +-1-3 in counts.
- Errors in both trees that are not cloud art: **vehnet.gd _blocked_craft "Nonexistent 'bool' constructor" x4 on the host** (= the S5 `bool(null)` error; it reproduces here in base too, so it is not from v3), possession.gd enter global_transform on Nil (A, x4, from the test's boarding tries), dropship controller.gd safe_reset rotation on Nil (~48 per joiner), seat_v58.gd:82 figure_tick (A).
- The clean-leave rejoin got a new body once (cut run 1, 43 s after the drop, grace 30 s) and the old body in the other two runs (42-48 s). GUESS: the grace counts from when the host notices the drop, which varies by a few seconds. It's the same rule in both trees.

## Not covered
- **The bridge/wall drive (M8 path)**: the nearest free driver seat is 3.4 km from the joiner's spawn, and the host refuses a teleported joiner's seat claim ("too far", from its own copy of the body). So the joiner never drove and no drive state was refused. M8's own gauge (real _host_drive, CROSS/UNDERX rows) remains the evidence. A soak drive needs a vehicle placed near the joiner spawn (a PC row).
- The EARLY crash (inside the first minute, the J9 bug) was not in this soak; the kill was 90 s in. J9's pair covers it.
- Weapon hits on joiners: host fire ran (TUR/fire lines), but no hit counts are taken.
Full logs (3.4-3.7 GB each, render noise) were not kept; filtered lines are in logs/<run>/.
