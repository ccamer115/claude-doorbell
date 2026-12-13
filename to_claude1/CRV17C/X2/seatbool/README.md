# seatbool_v70: diff-03's boarding changes behind a switch (X2 M-1 + L-2)

**Status:** gated, ready for tonight's cut (Claude1 go 19:37Z). Built on Sun 13 Dec, cloud. Fiction: a video game.

- **Applies on:** v3 + main 895bbfae + N1b + PC diff-03 (`CRV17C/U2/in/diff03_bool_on_8d973774.diff`). The add-on goes on top of diff-03.
- **Diff:** `seatbool_v70_addon_on_diff03.diff`. It touches 5 game files, with 3 new files and 2 tests.
- **Switch:** `data/v70/seatbool.json` sets `flags.seatbool_v70` to **true** (default ON). The reader is `fps/v70/seatbool/seatbool.gd`, templated on lancetick.gd: env first, then data, read once.
- **PLAY_SAFE.bat line:** `set "REACH_SEATBOOL_V70=off"`. The same line is in PLAY_SAFE_line.txt.

## What the switch covers
**ON** gives diff-03's behaviour exactly:
- `doorseat._boardable` uses the new rule. It refuses a craft whose state isn't "ok", a craft moving over 1.5 m/s, a craft rolltakeoff says is rolling, and a landed craft with fewer than 2 gear contacts.
- `vehnet._blocked_craft` uses that rule.
- A LAN dropship may be boarded through `board.may_board`.
- A LAN rider holds its seat against AI, in door.gd and in squad_pilot.taken_roles.
- The AI yield runs after the other checks and drops the AI's crew job.
- `settle_j97` is cleared when a joiner takes a seat.

**OFF** gives the boarding rules from before diff-03:
- A craft is boardable if it is parked, or landed, or settle says it is resting, or **bayexit says it is at rest**.
- `_blocked_craft` uses the old on_ground test.
- There is no LAN dropship may_board path and no LAN rider seat hold.
- The AI yields before the distance and wreck checks, and its crew job is not dropped.
- `settle_j97` is kept.

**Not switched, on purpose:** diff-03's null-safe reads stay in both paths. These are `x.get(...) == true` in place of `bool(x.get(...))`, which raises a SCRIPT ERROR on null.

**L-2 fix:** `board.gd:37` now uses `str(v.get("kind"))`. It also no longer has the dead `v != null` test.

**Not touched:**
- Gunner seat code and diff-03's client_world.gd label hunk. The label hunk is not a boarding rule, so it stays as diff-03 has it.
- M8, S2 and anything else.

## Gates
All of these ran on a fresh copy of v3 + 895 + N1b, with diff-03 and then the add-on applied.

| Gate | Result |
|---|---|
| APPLY | diff-03 applied with offsets on vehnet.gd only (it was made on 8d973774). The add-on applied exactly: 0 offsets, 0 fuzz, rc 0 (logs/g_apply.log). The 5 touched files are byte-identical to the X2 review tree's |
| PARSE | `--import` on the whole project: rc 0, 0 parse or script errors. `tests/v70seatbool/parse_touched.gd`: 7/7 touched scripts compile (PARSE RESULT PASS) |
| PLAYSAFE | The env name in the line, `REACH_SEATBOOL_V70`, is the reader's. With it set, the reader reports on=false (logs/g_red.log) |
| NAMES | 0 hits in the added lines for Covenant, Scarab, Horntail, Mangonel, mech_click or mech_switch, and no email addresses |
| GAUGE ON | `tests/v70seatbool/g_seatbool.gd`, data default: **PASS 8/8** (every row gives diff-03's answer) |
| **RED** | `REACH_SEATBOOL_V70=off`, want=on: **FAIL** 6/8 rows. The 2 control rows match on both, as designed |
| GAUGE OFF | `REACH_SEATBOOL_V70=off --want=off`: PASS 8/8 (every row gives the base answer) |
| BASE PARITY | The same gauge with `--want=off` on v3 + 895 + N1b **without** diff-03 (the true base): PASS 8/8, the same answers as OFF |
| diff-03 probe | probe_landednull: 0 script errors both ON and OFF. ON: blocked=true, boardable=false. OFF: boardable=true, which is base behaviour. A stopped stub with no gear is "at rest" under bayexit, as before diff-03 |

These are the gauge's rows. Each is answered by stub crafts (kind DROPSHIP, falcon) on the real functions.

| Row | ON | OFF / base |
|---|---|---|
| A disabled craft has landed: `_boardable` | false | true |
| A landed craft is moving 5 m/s: `_boardable` | false | true |
| The same craft: `_blocked_craft` | true | false |
| A landed craft with 1 gear contact: `_boardable` | false | true |
| A parked craft that is rolling: `_boardable` | false | true |
| Control, a parked craft: `_boardable` | true | true |
| Control, a parked craft: `_blocked_craft` | false | false |
| A LAN rider holds troop_gunner_l: `taken_roles` has it | true | false |

The gauge does **not** cover these:
- door.gd's AI-vs-rider seat hold (it needs a game with a crew manager).
- `_host_ride` ordering and the job drop (they need a LAN session).
- The `settle_j97` clear.

I read those by code only. Each is a one-condition gate on the same `on()`.

## Files
- seatbool_v70_addon_on_diff03.diff
- PLAY_SAFE_line.txt
- README.md
- logs/: g_apply, g_import, g_parse, g_on, g_red, g_off, g_base_off, g_probe, g_probe_off, sbrun.sh
- SHA256.txt
