# FF1: independent red-team of EE1_ALL (8ad42dc7) against LEGIT play (Claude2 cloud, 13 Dec ~21:25-22:10Z). Fiction: a video game.

**Result: EE1 cuts legit play in 4 places (7 of 65 legit rows). One is real today: a Rocket Warthog gunner who is a joiner loses his rockets' heavy damage on craft.
One switched fix, `ff1fix_v70` (default ON, `REACH_FF1FIX_V70=off` = EE1 as delivered), brings the cut rows to 0 of 65 and keeps every attack held.**
drivepace, inputflood, chatrate, renamelock, salvobank and seatgun's shell rule are clean for legit play.

Base: MONDAY stack as EE1's README (n1 HEAD a4d56758 + R2/MONDAY_STACK + V2_c + V2_d AFTER_M2 + V2_e + V2_a+b (its ri_respawnsync.gd hunk is already in MONDAY, excluded) + P5 tests + V2 gauges + CC1 gauge + CC1/M1 rows + M1FIX) + EE1_ALL.diff: all clean.

## Table (FF1 gauge = the REAL EE1 readers + airclaim, fake clock, emulated wire; numbers = paid / taken vs the old game on the same input)
| scenario | EE1 ON | switches OFF (old game) | ON + ff1fix | verdict |
|---|---|---|---|---|
| **Rocket Warthog GUNNER (joiner) rocket on a craft** | heavy raw **0** (paid as small, cap 90) | 120 | 120 | **FALSE REFUSAL (real today)**, fixed |
| Scorpion / Cobra driver or gunner shell | 160 | 160 | 160 | clean |
| **Longsword nose gun 240 raw/s on a craft** 5 / 20 / 60 s | 100 / **89.2 / 85.3 %** | 100 % | 100 % | **cut**, fixed |
| **Lance cannons 210 raw/s**, 60 s | **97.6 %** | 100 % | 100 % | cut, fixed |
| **Longsword 10 s with a 1.5 s lag spike** | **89.2 %** | 100 % | 100 % | cut, fixed |
| Hawk 168, Falcon 160, Pelican 150, LRV chaingun 154, Vulture chin 154, Gauss 99, door gun 120 raw/s (5/20/60 s); seat swap chaingun -> Gauss | 100 % | 100 % | 100 % | clean |
| strike missile salvo on 1 / 2 craft | 100 % | 100 % | 100 % | clean |
| **strike missile salvo on 3 close craft** (18 claims x 200) | **72.5 %** | 100 % | 100 % | cut, fixed |
| salvo x2 + frag + orbital lance x3; Elephant AA pod 7 bursts | 100 % | 100 % | 100 % | clean |
| soldiers: AR, BR, shotgun (8 pellets), needle, plasma, carbine, sidearm 10 s; Gauss 10 claims a shot; frag into 3 or 4 | 100 % | 100 % | 100 % | clean |
| **frag into 6 soldiers then AR** | **78.4 %** | 100 % | 100 % | cut (LATENT, see O2), fixed |
| Longsword strafing pass on soldiers 350 dmg/s, 6 s | 100 % (bank) | 100 % | 100 % | LATENT (O2); fix rate 360 covers longer passes |
| drive: Warthog top speed 30 s, 100-250 ms jitter + 5 % loss; 40-400 ms (3-joiner worst); 1.5 s and 2+1 s network stalls; 1.5 s host hitch; latency 600 -> 100 ms; 45 deg downhill then flat; +12 m/s knock; Elephant | 100 % (drivepace refused 0 in all 9) | 100 % | 100 % | clean (see O1 for the OLD check) |
| inputs: 3 joiners 60 Hz, jitter + 5 % loss 60 s; 1.5 s / 2 s stall then burst; 40-400 ms | 100 % of inputs run (138 / 229 packets dropped in the stall rows, 0 inputs lost: every packet carries the unacked inputs) | 100 % | 100 % | clean |
| chat: 4 players 5 min + a burst of 8 lines in 3 s each; a line every 0.9 s for 11 s | 247/247, 12/12 | same | same | clean |
| rejoin mid-fight / rename | HELLO is sent only at link-up (session.gd:328); a rejoin is a new link and picks freely | | | clean (code read) |
| salvo freeze, AA pod salvos, strike on 2 craft | EE1 gauge rows PASS | | | clean |
| **Attacks (ff1fix arm still holds them)**: forged small 60/s x 90, 10 s | 2,297 | 54,000 | 3,595 | held |
| forged blast 60/s x 200, 10 s | 3,598 | 120,000 | 4,798 | held |
| forged soldier T_HIT 24/s x 150, 10 s | 3,437 | 36,000 | 4,485 | held |
| Rocket Warthog DRIVER claims the pod | 0 | 120 | **120** | reopened for rovers only (the host cannot tell driver from gunner) |
| speed hack 41 m/s on a 28 m/s Warthog | 76 of 253 states taken | 253 | 76 | held (fix does not touch drivepace) |

Gun numbers are read at run time from the game's data: data/v66/l2feel.json craftguns, data/v66/lance.json guns, data/v58/arms.json, data/v58/reqvar.json, data/v69/strike.json, data/v66/elephantaa.json.
Drive tracks are a MODEL of the rover rules (controller.gd:203 engine off above maximum, :236 6 m/s^2 drag above maximum + 0.5): the cloud has no Warthog art to drive. Wire timing is emulated (seeded).

## The four findings
1. **seatgun vs the real wire (real today).** vehnet.gd:1032 sends `v.get("role")` or "driver". The rover controller has no `role` property (the Warthog's seat is `hog.role`), so a joiner in ANY Warthog seat reaches the host as "driver" (gauge prints it from the real script). seatgun's rule "rocket = gunner only" therefore never matches: every joiner Rocket Warthog rocket on a craft is "paid as small, cap 90" (airclaim.gd:146). EE1's own gauge passed because it fed the reader the role "gunner" by hand.
   Fix: a vehicle that carries no seat role may claim its rocket row from the "driver" record (`ff1fix.rocket_driver`). Cost: CC1 LOW-1 reopens for the Rocket Warthog's lone driver only (bounded by airclaim's raw 120 x SHELLAIR cap and its per-seat rate, plus salvobank). Vehicles with a role (Scorpion, Cobra ...) keep EE1's rule. The real cure is a seat-role message from the joiner (LAN lane; see O3).
2. **smallbudget 200 raw/s, bank 300** is under two legal craft guns: Longsword 10 x 24 = 240 and Lance 2 x 15 x 7 = 210 raw/s (EE1 took the LRV chaingun 154 as the best). Fix: rate 312 (= EE1's 1.3 x best gun, Longsword), bank 480 (EE1's 1.5 s rule).
3. **blastbudget blast bank 2,400** = a strike salvo on 2 craft; on 3 close craft it is 3,600. Fix: bank 3,600 (rate unchanged 120).
4. **hitbudget bank 450** = 3 claims at the 150 cap; a frag in a squad of 6 is 6 claims; rate 300 is under the Longsword's 350 dmg/s on soldiers. LATENT today (O2). Fix: rate 360, bank 900.

## Outside EE1 (both arms; not fixed here, for the LAN lane)
- **O1 vehnet's OLD jump check uses host receive time**: on the same legit drives it refused 3 of 766 states at 100-250 ms jitter, 16 of 492 at 40-400 ms, 25 of 447 with a 2 s stall (each refusal = one correction snap for the driver). Model numbers; drivepace adds 0.
- **O2 joiner grenade / tank-shell / craft-gun hits on soldiers**: client_world.gd:105 sends the LAST RIFLE ROUND's origin/end (`_shot`) with every hit, so _hit_check (world.gd:1465-1468) refuses most of them ("not from the body" / "target not there"); a claim over 150 (tank shell splash 180, kill 400) is refused as "damage" (world.gd:1449). Code read. This is why finding 4 is latent.
- **O3 seat role on the wire**: sent once at boarding (before vehicle_v58 settles its role a tick later) and never on an in-vehicle seat swap. Anything seat-based on the host sees "driver".

## Pair through the real hooks (P5 hostile pair, ff1fix ON, stub .r16 heights as EE1)
Run A: same as EE1 run A (parked-target air rows 0 paid via V2_d, vdrive_speed 42.1 m/s, chat 6 lines, host frame max 17.8 ms). Run B (REACH_PARKSIDE_V70=off): air_small **81 raw/s** (EE1 52, old 577), air_blast **468/s** over 7 s with bank (EE1 330, old 911), air_missile 213 (EE1 214), vdrive_speed 41.0 (EE1 43.3; 1 s steps, under the 3 s window as EE1 says). Logs: logs/pair_ff1fix_{a,b}_host_p5lines.txt (+ full .gz).

## Gauges
- `godot --headless --path . -s res://tests/v70ff1/ff1_gauge.gd -- on|fix|off` -> `FF1GAUGE on legit_cut=7 rows=65` (EE1 as delivered: the red), `fix legit_cut=0`, `off legit_cut=0`. Seen failing (arm on).
- EE1's own gauge with ff1fix ON: `EE1GAUGE PASS legit_refused=0 attacks_through=0 rows=52` (its 4 attack limits now read ff1fix's numbers; the diff edits those 4 lines); with REACH_FF1FIX_V70=off: PASS; `-- red`: attacks_through=14 (still fails on purpose).
- Switch: env unset -> on, `=off` -> off, `=on` -> on (checked by hand in Godot; the full PLAYSAFE gate was not rerun).

## Files
- FF1_ff1fix_v70_on_EE1_ALL.diff (on MONDAY + EE1_ALL; `git apply --check` clean): data/v70/ff1fix.json, fps/v70/ff1fix/ff1fix.gd, one-line hooks in smallbudget/blastbudget/hitbudget/airclaim, tests/v70ff1/ff1_gauge.gd, 4 limit lines in tests/v70ee1/ee1_gauge.gd.
- PLAY_SAFE_FF1_line.txt: `set "REACH_FF1FIX_V70=off"`.
- logs/: ff1_gauge_{EE1on,fix,alloff}_rows.txt (+ full .gz), ee1_gauge_with_fix / fix_off (.gz), pair_ff1fix_{a,b}.

## PC rows owed
1. LAN: joiner in the Rocket Warthog GUNNER seat fires at an enemy craft: count "AIRCLAIM host: ... paid as small" with REACH_FF1FIX_V70=off (expect every rocket) vs on (expect 0).
2. LAN: joiner flies a Longsword on an enemy craft 20 s: smallbudget stats over_raw, ff1fix off vs on.
3. Strike missile salvo on 3 landed Cicadas: blastbudget clamped, off vs on.
4. LAN legit drive at top speed 60 s (O1): count "VEHNET host: refused a drive state" lines; expect a few in both arms, none naming "pace".
5. EE1's owed hitbudget soldier pair, plus a joiner frag into a squad (O2: expect most claims refused upstream in both arms).
