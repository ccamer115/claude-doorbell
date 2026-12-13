# CRV17C M1: weapon-aware E2 claims (airclaim_v70), MONDAY item, cloud 13 Dec ~18:30Z

Result: the host now checks a joiner's "heavy" craft-hit claim against the gun seat that the HOST has that joiner in. A forged class is clamped, and legal fire is paid exactly as before. Worst case for a lying joiner on foot: a heavy claim pays like a small hit (90 raw, x0.25 on the Trebuchet), where it used to pay 1170.

## Apply
- Base: 8d973774 + main 895bbfae + I5 v3 (61f92b37). `git apply M1_airclaim_v70_on_v3_main895bbfae.diff` is checked clean.
- Files:
  - New fps/v70/airclaim/airclaim.gd and data/v70/airclaim.json (flag airclaim_v70 ON).
  - Hook of 5 lines in fps/v68/survnet/survnet.gd `_host_airhit`, right after E2's cap/rate block.
  - New gauge tests/v70airclaim/ri_airclaim.gd.
  - One-line change to the E2 gauge (it sets REACH_AIRCLAIM_V70=off when the env is unset, because its joiner is on foot and it measures E2's caps alone).
- PLAY_SAFE line: `set REACH_AIRCLAIM_V70=off`. Red: the same env.
- Host only. There is no packet or protocol change, so an old joiner works with a new host.

## Rule (ON)
- **"heavy"** pays only from a gun seat (driver or gunner, not a troop_ door row) of a vehicle with a heavy gun. The host finds the seat in vehnet's own drive / seats / riders tables, so the joiner can't name it.
  - Cap = that gun's own damage x the SHELLAIR multiplier for the craft that was hit (the same x the shooter's machine used).
  - The gun's damage is the largest of:
    - VehDmg.shell_spec(tid) and rounds_cfg.vd_damage (vehicle_v58 shell guns)
    - the rover variant's weapon row
    - a bound salvo profile
    - the Vulture's bay missile
  - Rate: one shell meets a craft at most once, so heavy claims on ONE craft must not come faster than ceil(gun rounds/s x rate_slack 2), with a floor of 3/s.
- **"heavy" from anywhere else** (on foot, a door row, a vehicle without a heavy gun) and **"medium"** (no joiner path sends it) are paid as "small" at the small cap. They are clamped, not refused, so a real rifle hit that was mislabelled still counts. Each one is counted (stats.forged) and printed as `AIRCLAIM host: ...`.
- **small / blast / missile / plasma**: unchanged (E2's caps and rates).

## Gauge (tests/v70airclaim/ri_airclaim.gd, real _host_airhit, claim buffers byte for byte like claim_air)
Setup: Trebuchet target, SHELLAIR x4.5, Scorpion stand-in (real shell_spec 160, rate 3.2).

| row | ON | red (REACH_AIRCLAIM_V70=off) |
|---|---|---|
| rifle (legal, foot, small 12) | 3.0 | 3.0 |
| tank_shell (legal, driver, 160 x 4.5) | 720 | 720 |
| legal_rate (6 shells at 3.2/s) | 6/6 paid | 6/6 |
| foot_forged heavy 5000 | 22.5 (small cap) | **1170 FAIL** |
| door_forged heavy 5000 | 22.5 | **1170 FAIL** |
| medium_forged 200 | 22.5 | **200 FAIL** |
| tank_forged heavy 5000 | 720.7 (own shell; 0.1 % tol) | **1170 FAIL** |
| burst (20 at once on one craft) | 7 | **8 FAIL** |

Other runs:
- ON PASS (logs/on.log), red FAIL on 5 rows (logs/red_airclaim_off.log).
- With SHELLAIR off: PASS, and the legal shell is 160 (logs/shellair_off.log).
- E2's own gauge: PASS ON, FAIL with its red.
- M1 ON with E2 off: forged claims are still clamped. The legal 720 shell is then cut to E2's old 200, as before E2 (logs/e2_off_m1_on.log). M1 is meant to sit on E2.

## Limits (guessed / not done)
- Small hits are still the joiner's word up to 90 raw at 30/s (E2). A per-weapon small check would need the host to know the on-foot weapon. The host's spawned[].gun stays "assault_rifle" for players, so that needs a protocol change.
- blast / missile / plasma keep E2's three separate 8/s buckets (K7 point 2), untouched here. A joiner-run strike (V69 strike: "joiners are not wired yet") would claim blast on foot. It is not clamped, to keep that path unchanged.
- The rate floor and slack are guesses meant to absorb twin barrels and lag bunching. A 12-rocket salvo on one craft is M2's job; E2's 8/s heavy bucket still applies.
- Not run on a 2-process LAN pair. The Scorpion is a stand-in node (the real vehicle needs the art). The seat lookup is the real vehnet table shape.
