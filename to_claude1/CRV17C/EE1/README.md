# EE1: close P5's partly-open hostile-joiner items + CC1 LOWs (Claude2 cloud, 13 Dec ~21:10Z). Fiction: a video game.
Nine small switches, each **default ON** in data/v70/<name>.json, env `REACH_<NAME>_V70=off` = red (PLAY_SAFE line), reader fps/v70/<name>/<name>.gd.
**Base:** MONDAY stack = 84bd005e (8d973774 + main 895bbfae + I5 v3) + N1 + I3 + R2/MONDAY_STACK.diff + V2_c + V2_d (AFTER_M2) + V2_e + V2_a+b combined
+ P5 tests + V2 gauges + CC1 gauge + **CC1/M1/fix M1FIX** (needed: salvobank sits on M2's per-craft row). Every per-item diff and EE1_ALL.diff applies clean on it (`git apply --check`).
Do-not-touch list kept: no gunner seat, buy menu, lowfly, ground scan, 6f or Highborn change.

## Per item: what it was, the fix, the remaining exposure (a number)
| # | switch | P5/CC1 item (open number) | fix | measured ON vs red | remaining exposure |
|---|---|---|---|---|---|
| 1 | smallbudget_v70 | forged small craft hits, 578 raw/s | per-joiner damage bucket for small/medium claims: rate 200 raw/s, bank 300 | **pair: 52 vs 577 raw/s** (7 s); gauge 2,293 vs 27,000 in 10 s | **200 raw/s** sustained (+300 once); best legal gun ~154 |
| 2 | blastbudget_v70 | forged blast 913 / missile 1,140 raw/s | buckets: blast 120/s bank 2,400; missile+plasma 120/s bank 1,000 | **pair: blast 330 vs 911, missile 214 vs 1,139 raw/s** (7 s, bank included); gauge 60 s blast 9,598 vs 720,000 | **120 raw/s** each sustained (+one bank) |
| 3 | drivepace_v70 | vehicle speed hack x1.37 | host keeps accepted [time,pos]; a drive state is refused if average speed over >= 3 s beats top x1.15 + 2 m/s (+ descent); refused states are not kept | gauge: steady 41 m/s on a 30 m/s car holds **36.8 m/s** (10 s) / 36.7 (60 s) vs 41. Pair row vdrive_speed: 43.3 vs 42.0 top, unchanged: the row is 1 s per step, under the 3 s window | **x1.23 sustained**; bursts under 3 s still up to the old x1.37 (by design: lag spikes) |
| 4 | chatrate_v70 | chat flood 2,050 lines / 4 s | per-joiner 1 line/s, bank 6; drops counted; one "(too many lines too fast)" line per 5 s | **pair: 6 lines vs 186+ (log cap 200) in 4 s**; gauge 6 vs 2,000 | **1 line/s** (+6 at once) |
| 5 | inputflood_v70 | input flood hitch 344-498 ms | per-joiner packet bucket 120/s bank 40 before decode; queue trimmed to 12 | **pair: host frame max 25.3 vs 348.9 ms**; gauge 42 vs 7,200 packets in 3 s, queue 12 vs 200 | **120 packets/s** decoded (legit sends 60) |
| 6 | renamelock_v70 | HELLO rename to "Host 2" | a link already in the roster keeps its name; new links (rejoin) pick freely | **pair: stays "Friend" vs "Host 2"** | **0** |
| 7 | hitbudget_v70 | forged soldier T_HIT 3,600 dmg/s (code read) | per-joiner bucket on T_HIT base damage: 300/s bank 450 | gauge 3,437 vs 36,000 in 10 s. **No pair row: the cloud has no soldier art (0 soldiers), PC row owed** | **300 dmg/s** (AR 104, chaingun ~154) |
| 8 | seatgun_v70 | CC1 LOW: heavy gun counted per vehicle, not per seat | heavy claim needs the seat that owns the gun: shell = driver or gunner, rocket = gunner, pilot bays = driver | gauge: 3 attacks held (Warthog driver claims rocket pod, passenger claims cannon, Vulture gun row claims bays); 4 legit seats pass | **0** for the wrong seat; the right seat is legit |
| 9 | salvobank_v70 | CC1 LOW: M2 refuses after a 3.6 s freeze | M2's per-craft window becomes a bucket: per_craft/s, bank 2 x per_craft | gauge: two salvos bunched by a 3.6 s freeze pass (red refuses 1 = the CC1 bug); forged 60/s gives 29 vs 60 in 5 s | **per_craft heavy claims/s** (12 = most tubes) +24 once |
| - | (Gauss forge 540, CC1 LOW-2) | | covered by **CC1/M1 M1FIX** (in the base), no new switch | | as M1FIX |

## Legit rows (gauge, all ON pass, 52 rows)
Lag spike (300 ms - 3 s), rejoin (fresh budget), seat swap (chaingun -> AR -> Gauss; new driver row), drop-in AR, slow host (25 fps), downhill 36 m/s,
1 s lag spike while driving, two salvos bunched by a freeze, AA pod salvos, strike salvo on 2 craft, 5 quick chat lines, 6 lines after a 12 s spike.
**Gauge:** `godot --headless --path . -s res://tests/v70ee1/ee1_gauge.gd` = `EE1GAUGE PASS legit_refused=0 attacks_through=0 rows=52`;
`-- red` (all 9 off) = `attacks_through=14` (and legit_refused=1, the salvo freeze row = CC1 L4 bug), seen failing.
**Pair:** P5 hostile pair (tests/v70redteam/p5_pair.sh) ON vs red. Run A rows hit_forged, air_*, vdrive_speed, chat_flood, hello_rename, flood_input. Run B (REACH_PARKSIDE_V70=off) air_small/blast/missile, seat_take, vdrive_speed:
on this stack V2_d parkside already refuses every forged hit on the parked UNSC target (run A: 0 paid in both ON and red), so run B turns parkside off to measure the budgets alone.

## Files
EE1_<item>.diff (9, each alone on the base), EE1_ALL.diff (all 9 + gauge), PLAY_SAFE_EE1_lines.txt (9 lines), hooks.py (how the hook lines were made),
logs/gauge_{on,red}_rows.txt (+ full .gz), logs/pair_ee1{a,b}_{on,red}_host_p5lines.txt. Values marked GUESS in each json _doc.
Cloud: pair needs stub .r16 heights (G16_REGPACK tools/stub_heights.py) or the host never loads.
## PC rows owed
hitbudget soldier T_HIT pair (needs soldiers); one legit LAN session with all 9 ON (chaingun, Scorpion driver + gunner, AA pod, strike).
