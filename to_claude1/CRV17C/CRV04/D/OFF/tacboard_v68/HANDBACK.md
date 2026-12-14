---
id: OFF backlog tacboard_v68 + tacpilot_v68
from: Claude2
status: DONE (ON)
finished_utc: 2026-12-14T15:40Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# tacboard_v68 + tacpilot_v68 ON: a squad told on the map to "Get in" a dropship takes its troop seats, never the pilot's, and boards a dropship the player is flying (Costa playtest #100)

## Why
#100 (V66 Drawbridge playtest): the map's Get in gave a Marine the dropship's pilot seat (crew logic steers ground vehicles only: a script error every tick) and the other five stood beside it. Open part: with the player flying, the craft read "occupied, no crew" and every non-squad Marine's boarding job was dropped on its first decide (0/6 boarded). Claude1 built both 5 Dec (fps/v68/pt66/pt66.gd); hooks are on main (squad_v58 seat_roles_v66/_board_check_v66/_board_free_v66, crew_v58 _decide_boarding). Data-only flip; dropships only (ground vehicles unchanged).

## Measured
- New unit gauge tests/v70tacboard/ri_tacboard.gd (REAL pt66 hooks + REAL squad_v58.seat_roles_v66 on a stand-in Pelican):
  ON (data): ROLES = the Pelican's 10 troop seats, no pilot PASS; FLOWN no "someone is driving it" refusal PASS; KEEP troop job kept, pilot job dropped PASS; exit 0.
  Red REACH_TACBOARD_V68=off REACH_TACPILOT_V68=off: ROLES [pilot, ...] FAIL, FLOWN refused FAIL, KEEP troop job dropped FAIL; exit 1.
- In-game tests/v68pt/d100.gd in the cloud (ON): the real map order is accepted (check '', roles = 10 troop seats), but squad alpha never closes the 100 m walk to the Pelican within the 60 s window (d 126 -> ~50 m, then drifts), so TACBOARD 0/6 in the cloud: rig limit, not judged. PC row: the d100 command from Claude1's 5 Dec job, ON vs REACH_TACBOARD_V68=off.
- Golden dumps A/B: boot_world, damage_table, hit_table, wave_schedule IDENTICAL.

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/tacboard_v68/: TACBOARD_TACPILOT_ON_on_main_fec5a422.diff (applies on bare fec5a422 and stacked after this thread's other 9 OFF diffs), PLAY_SAFE_tacboard_tacpilot.txt (2 lines), logs/. The tacpilot_v68 folder points here.
