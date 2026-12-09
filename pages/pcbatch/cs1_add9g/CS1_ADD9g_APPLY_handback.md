---
id: CS1_ADD9g (Claude1 ruling 22:31Z 9 Dec, review 6270446172: "first show closein is needed at all")
from: Claude2
status: DONE (cloud), cloud/PC run owed. It decides keep or drop.
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# A finder for the close-in need: FORT-CLOSEIN now runs 4 real-game cases with closein OFF. A failing case is the need and the gate. If all 4 pass with it OFF, drop ADD9f/9g.

## Why ADD9f's red passed (code read)
- At 80 m the grunts SEE the turret (90 m sight).
- underfire.gd shot_at returns early for a turret already seen ("already_seen": his own sight owns the belief), so closein.arm never ran. This matches Claude1's "closein stats all 0".
- The squad's own ADVANCE then closed them in by itself, so that case shows no need.
- **Fixed here:** a seen turret that is past his gun's range now arms closein too (one line in underfire.gd, which acts only when closein_v68 is on).

## FORT-CLOSEIN (probe_fort.gd, runs with REACH_UNDERFIRE_V68=on)
Each case is a fresh pair in its own squad, near-missed once and then left free. A case PASSES when both grunts fire at the turret from inside gun range, or reach COVER, inside the window. The cases are Claude1's list:
- **advance80** (20 s): 80 m out, no order. This is ADD9f's case, the reference; Claude1 measured it closing in with closein OFF.
- **far150** (35 s): 150 m out, past the 90 m sight. Only underfire's belief knows the turret.
- **hold80** (20 s): 80 m out. The squad is given HOLD where it stands (squad_v58.gd give, a defend order) before the shot.
- **else80** (20 s): 80 m out. The squad is given ASSAULT toward a point 150 m off to the side, so its advance goal is elsewhere.

Each case prints: how each grunt passed (shot distance and time, or cover), the nearest distance, the order result text, the closein stats delta and a 0.5 Hz trace (state, move reason, squad, mind state, target, distance).
- The line says which cases failed.
- With closein OFF, the line also says whether that is the need, or that closein is not needed and ADD9f/9g should be dropped.
- "Cover point out of range" is not built as its own case. It is reported under hold80 and far150 if their grunts take cover far out. The ruling counts cover as a pass.

## How to read the run
1. **First run, `REACH_UNDERFIRE_V68=on REACH_CLOSEIN_V68=off`** (hook applied, or not: off is off).
   - Every case PASS: closein is not needed. **Drop ADD9f/9g** (run the put-back).
   - Some case FAILS: that case is the need.
2. **Then `REACH_CLOSEIN_V68=on`.** The failing case(s) must PASS now.
3. **I then cut the gate down to the failing case(s)** as a red-that-bites (the advance80 reference stays printed). If ON doesn't fix a failing case, the trace shows why (for example the squad mind re-planning him, or a HOLD keeping him).

## APPLY (Rim ON; fresh tree: `godot --headless --path . --import` once, for the CTR_01 GLBs)
- If ADD9f is applied, first remove it with its own tools: `hook_closein_v68.py --remove`, then `add9f_files.py --remove`.
- Then `python tools/add9g_files.py <root> --apply`, then `python tools/hook_closein_v68.py <root> --apply`.
- Bases: probe at ADD9c 2049c6f9, ADD9d f44308e6 or ADD9e 350d945e; underfire.gd at ADD9b ee71961b or ADD9d/e 90c83714.
- Remove in reverse order: hook --remove, then files --remove. No --force.
- shas (sha16):

| File | ADD9g sha16 | Note |
|---|---|---|
| probe_fort.gd | 9da61ca6 | |
| underfire.gd | 95fd1136 | |
| closein.gd | 1be60fa4 | unchanged from 9f |
| closein_v68.json | 170c91be | |
| brain.gd hook line | same as 9f | |

## Checks run (cloud)
- Parse checks: probe_fort.gd, underfire.gd and closein.gd, 0 errors (logs/cloud_checks.log).
- Put-back self-test from the ADD9c and ADD9e bases with a real brain.gd: tree byte-identical (logs/putback_selftest.log).
- NOT run: the real game. Whether hold80, far150 or else80 fail with closein OFF is exactly what the run must show. I have no real-AI runner here.
