# CRV17C L8 review: 6f rebased on main 895bbfae + v3, stacked with MONDAY_STACK

Thread: "Build the G16 regression pack" (cloud). 13 Dec 2026, ~20:45Z. Thread count 1.
This is a fresh-eyes review of CRV17C/L8 (11 patches, 6f_on_v3_main895bbfae.diff), with small fixes. Each fix has a gauge and a red. This is a video game; all of it is fiction.

## Result in one line
I found 2 MEDIUM bugs, both fixed, each with a gauge that passes and a red that fails. I also found 1 integration conflict (hand-merged) and 4 LOW items (not fixed). Patch 0011's baseline change is correct. I found no double damage, host crash or false refusal on the paths I read.

## What was stacked (cloud tree, Linux, Godot 4.7.2 headless)
The tree is the R2 MONDAY tree (main 895bbfae + v3 + MONDAY_STACK 6e545027), plus these, in order:
- the CC1/M1 recent-seat fix (a95c7649)
- V2_c, V2_d (AFTER_M2), V2_e and V2_a+b
- L8's 6f diff, applied with `git apply -3`

Every piece applied clean except one file: `fps/v67/net/world.gd` `_own_hp`. See I1.
- Hand-merged result: `6f_on_MONDAY_M1fix_V2_handmerged.diff` (the 6f commit on this stack).
- Review fixes: `L8_REVIEW_FIX.diff`. It is on top of that commit. sha256 dc2ff33c..., 204 lines.

## Findings by severity

### MEDIUM 1 (FIXED): a joiner killed while seated stays alive (6f-2 x MONDAY M3 lifecount)
- **Where:** `fps/v67/net/world.gd:1515` (in the stacked tree), `_own_hp`, the M3 branch "the host's life count went up = I died".
- **Cause:** M3 kills the joiner with `game.vitals.damage(100000.0, "Enemy fire")`. `vitals.damage` refuses unless `possession.mode == "ON_FOOT"`. So a joiner who dies in a Warthog, Scorpion or craft seat on the host keeps 100 health on its own machine. 6f-2 moved every other player-damage site to `Damage.apply(... {"player": "any"})`, but M3 was written after 6f and still used the old call.
- **R_ONE_DAMAGE** catches this as 1 new VITALS write at world.gd:1515 (it FAILs on the plain stack).
- **Fix:** route the call through `DamageF6.apply(game, game.vitals, 100000.0, "bullet", {"label": "Enemy fire"}, {"player": "any", "from_host_net": true})`, the same form as the 6f-2 damage branch just above it.
- **Gauge:** `tests/v69dmg/rg5_07b_seated_lifecount.gd` (copy here). Each arm runs in its own child process, because a death starts the deathcam, which blocks later damage.
  - A: seated, lives 0 -> 1, want health 0.
  - B: on foot, lives 0 -> 1, want health 0.
  - C: seated legit hit 100 -> 55, want 55.
  - Result: **PASS** (`logs/l8_rg5_07b_seated_lifecount.txt`).
- **Red** (world.gd before the fix): **FAIL**, "seated ... health 100.0 (want 0)" (`logs/l8_rg5_07b_RED.txt`).
- **R_ONE_DAMAGE:** before the fix FAIL, 28 writes with 1 new (`logs/one_damage_RED_prefix.txt`). After the fix PASS, 27 writes with 0 new.
- **Who owns it:** this is a stacking fix. It is needed wherever 6f and MONDAY_STACK M3 meet. It does not apply to L8 alone, because L8's base has no M3.

### MEDIUM 2 (FIXED): a Cobra seat lifts every craft-hit class to 450 (6f-7b seat_caps x E2 class caps)
- **Where:** `fps/v68/survnet/survnet.gd:1306` (stacked tree), `_host_airhit`, the last `AirDmg.damage(... minf(raw, seat_caps(from, 0.0, cap).raw_max) ...)`.
- **Cause:** `seat_caps` returns max(cap, 450) for any joiner in a Cobra seat, whatever the class. E2 caps `small` at 90 and `blast` at 200. So a joiner in a Cobra could claim `small 450` or `blast 450` on a craft and be paid 450.
  - The railgun reaches a craft as a shell (`heavy`). Only that class should lift.
  - AIRCLAIM does not catch it, because it checks only heavy and medium.
- **Fix:** lift the cap only when `cls == "heavy"`. Every other class keeps E2's cap.
- **Gauge:** new L8 rows in `tests/v70cc1/cc1_legit.gd`, run with `-- l8`. Cobralock ON, AIRCLAIM ON, E2 caps small 90, heavy 1170, blast 200. Result **6/6 ok** (`logs/l8_cc1_l8.txt`):

  | Row | Type | What the joiner does | Paid |
  |---|---|---|---|
  | L1 | legit | Cobra driver, railgun on a craft, heavy 450 | 450 |
  | L2 | legit | Cobra driver, rifle round, small 12 | 12 |
  | L3 | legit | pilots a UNSC craft and crashes it, collision 300 | 300 (not clipped, 6f-4) |
  | A1 | attack | Cobra driver forges small 450 | 90 |
  | A2 | attack | Cobra driver forges blast 450 | 200 |
  | A3 | attack | on-foot joiner forges the piloted craft's collision 300 | 0 (refused "not his craft") |

- **Red** (survnet.gd as in L8): **A1 and A2 are paid 450 (GUARD-OFF)**. L1-L3 and A3 are unchanged (`logs/l8_cc1_l8_RED.txt`).
- **v2:** the same line is in L8 v2 (`v2/L8v2_6f_on_v3_main895bbfae.diff:1048`), so this fix also applies on top of v2.

### Integration (hand-merged): world.gd `_own_hp`, M3 lifecount vs 6f-2
The 6f diff does not apply clean on MONDAY_STACK. My resolution keeps 6f-2's `DamageF6.apply` in the damage branch and keeps M3's `elif lives < 0 and my_hp >= 0.0 ...` branch. MEDIUM 1 then fixes the call inside M3's death branch. The merged file is in `6f_on_MONDAY_M1fix_V2_handmerged.diff`.

### LOW (not fixed)
1. **The M1 gauge rows were blind on this stack (test only, fixed in the gauge).** On this stack, V2_d parkside refuses hits on our own parked UNSC craft. The M1 rows' stand-in Vulture had no crew, so every claim paid 0: all 12 rows "taken ok", and 5 attack rows read GUARD-OFF.
   - The stand-in craft now has an Amalgam crew. M1 is back to 12/12 ok, with 0 GUARD-OFF (`logs/l8_cc1_m1.txt`).
   - The airclaim code is unchanged.
2. **The ram has the same release-order gap as M1.** `world.gd:1486 _ram_check` reads live `vn.seats` only. A ram claim that arrives just after the driver's seat release is refused "not driving". This is rare, because a ram needs the joiner moving in the seat. It could use airclaim's `recent_of` fallback.
3. **The 6f-4 collision claim has no cap of its own.** Only the craft's own drive pilot can send it (gauged: A3), and it is limited by the general 30/s rate. It can only hurt the joiner's own craft. I'm leaving it as designed.
4. **The `controller.gd v58_crash_tick` legacy writes (lines 364 and 373) stay on the AirDmg-off path.** With AirDmg ON, `hull_hp` only mirrors AirDmg, so there is no second blow-up. `flight_plane.gd` calls the crash tick only for a craft that is flown locally and occupied, so the host's copy of a joiner's craft is not ticked as well. I checked this by reading the code only.

### Checked, no finding
- **The 4 hand-fixed conflicts:**
  - 6f-4 dropship crash vs GROUNDHIT: no double damage (see LOW 4).
  - 6f-4 joiner collision claim vs E2 caps: collision is paid unclipped, by the drive pilot only (gauged: L3, A3).
  - 6f-6 crew shell `_splash`: blastwall for the host player, `Damage.splash` for joiner proxies (host only, skips seated joiners), and `VehDmg.splash` for vehicles. Each target is hit once. Joiners still get no shield on `on_proxy_hit` (an existing design call).
  - 6f-7b Cobra `seat_caps`: the reach lift is right. The raw lift is MEDIUM 2.
- **Patch 0011:** the HPW baseline going 1 -> 2 is correct. The second write is main 895bbfae GROUNDHIT's soft hit on the same legacy (AirDmg-off) pool as the one already counted. It is not a new damage path. R_ONE_DAMAGE PASSes on the full stack, and the planted-write selftest FAILs as it should.
- **The killer id (owned by the 6f thread, review only):** L8 v2 (in `CRV17C/L8/v2/`, still being written when I looked at ~20:42Z) adds 6f-3b `Damage.pay_id`.
  - An id <= -2000 pays as -1000 (as before 6f) unless killcredit has set a `net:` seat. In that case the id passes through and killcredit pays that seat.
  - `score.on_damage` always pays -1000 there.
  - It is wired into director `on_death`, soldier `on_damage` and `score.poll_vehicles`, with gauge `rg5_03b_joiner_pay.gd` and red `REACH_DAMAGE6F_CONTROL=nopayhost`.
  - By reading only: the logic matches `CC1/killcredit/README.md` AFTER_6F, and nothing is paid twice. I'll re-check its logs when they appear.

## Gauges re-run on the final tree
| Gauge | Result |
|---|---|
| RG5-7 seated own hp | PASS |
| RG5-7b | PASS (red FAIL) |
| R_ONE_DAMAGE | PASS (red FAIL) |
| cc1_legit, all 56 rows | 0 GUARD-OFF; 8 FINDING, all already reported in CC1 (V2_a A3-A5, V2_b B5-B8, M2 S5), none new |
| cc1 L8 rows | 6/6 |
| cc1 M1 rows | 12/12 |

- **Not re-run here:** RG5-123, -49, -5, -6, -6c, -8, -10a/b. They use the hangar demo and time out in this cloud tree, which has no vehicle art (glb). They were not touched by these two fixes. RG5-49 checks `seat_caps` reach/raw directly, and that function is unchanged.

## Files
- `L8_REVIEW_FIX.diff`: world.gd (1 line), survnet.gd (+2 lines), cc1_legit.gd (L8 rows, M1 craft crew), and the new rg5_07b gauge.
- `6f_on_MONDAY_M1fix_V2_handmerged.diff`: 6f on the full Monday stack, with world.gd hand-merged.
- `rg5_07b_seated_lifecount.gd`: a copy of the new gauge.
- `logs/`: the gauge and red logs.
- `SHA256.txt`.
