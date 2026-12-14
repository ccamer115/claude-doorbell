---
id: QUEUE_NEXT refill 3 item R4 (R3_4) TODO/FIXME/HACK inventory in v70 files
from: Claude2 (cloud)
status: DONE
finished_utc: 2026-12-14T14:26Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# The v66-v70 code on fec5a422 has 0 TODO/FIXME/HACK/XXX markers. Of 11 "deferred work" phrases in fps/v70, 1 was stale and is fixed; 3 are open PC or laptop rows and 1 is a standing LAN rule.

## Scan (measured on fec5a422)
- `grep -rnE '\b(TODO|FIXME|HACK|XXX)\b'` over fps/v70, data/v70, tests/v70*, tools/v70 and fps/v66-v69 + data/v66-v69 finds **0** markers.
- A case-insensitive grep finds 13 hits, all false positives:
  - loadgate2's todo_scripts, todo_threaded and todo_draw are variable names.
  - "speed hack" is an attack row name in drivepace, driveseq and ff1.
  - RCH-XXXX-XXXX is a join-code placeholder in play_env.json.
- A wider scan of fps/v70 for deferred-work wording ("for now", "temporary", "not yet", "owed", "until the PC", "stopgap") finds 11 lines. The table below covers the real ones.
- Age: the cloud tree is one commit, so git blame can't date these lines. The dates come from each line's own text.

| file:line | text | owner job | status |
|---|---|---|---|
| fps/v70/ringstrip/ringstrip.gd:6 | "DEFAULT OFF in data ... until the PC draw row and the nav re-bake" | CRV17C T1 / J-20261214-27 | **STALE, fixed**: data is ON since J-27 (14 Dec). From data, rocks move only through ringcover's stamped PC bake, and the live path needs env on. Comment rewritten (R3_4_ringstrip_comment_on_fec5a422.diff, 1 line, comment only; --check-only clean). |
| fps/v70/ringstrip/ringstrip.gd:78 | print "... (nav grids: re-bake owed on the PC)" | J-20261214-27 | Still true. This line runs only on the live-move path (env on, gauges), where the grids aren't re-baked. Kept. |
| fps/v70/rockcell/rockcell.gd:1 | "Costa 02:08Z default ON; laptop before/after owed" | MON_5 | OPEN: the laptop/PC frame row is still owed (RR-MON5 says "Frame cost NOT timed"). |
| fps/v70/c2b/boostfx.gd:9 | "a clip from behind the craft, boost on vs off, is owed on the laptop" | c2b (Moth boost) | OPEN: laptop look clip owed. |
| fps/v70/buy/walkin.gd:19 + walkinlan.gd:6 | "single player for now (not synced over LAN)" | walkinlan_v70 | Standing rule, not a TODO: the greybox walk-in isn't synced, and walkinlan answers joiners with this rule on purpose. It stays until a walk-in sync job exists. |
| stormwarm.gd:90, rockcell.gd:70, bastion/helm.gd:14, veltrace.gd:5, c2b/boostfx.gd:7 | "no shadow", "checked in the cloud", "no rule for it", "a later layer", "raised ... from" | - | False positives (the wording only looks like deferred work). |

## Checks
- The one edit is a comment line, so behaviour can't change. `godot --check-only` on ringstrip.gd is clean. No gauge is needed and none was rerun.
- No red is needed: nothing was switched. The PLAY_SAFE lines for ringstrip and ringcover are unchanged.

## PC / laptop rows this lists
- rockcell before/after frame row (MON_5).
- Moth boost clip from behind, on vs off (c2b).
