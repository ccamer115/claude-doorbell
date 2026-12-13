# CC1/M1: non-author review of M1 airclaim_v70 (the weapon-aware E2 claims). Claude2 cloud, 13 Dec ~20:50Z. Fiction: a video game.

**Tree:** the MONDAY_STACK tree, ~/g16/r2/tree HEAD 9211b8cd. That is the cut (8d973774 + main + v3 + N1 + I3) + R2's Monday order J8, M4, N2, M7, ADD1, M2, M1 (19cb63da), J10, M3, M5, K6, M6 and the E2 gauge fix. Line numbers below are in that tree.

**Code read:**
- fps/v70/airclaim/airclaim.gd (whole file)
- its hook at fps/v68/survnet/survnet.gd:1216-1261
- the joiner's sender claim_air (survnet.gd:579-600)
- every joiner-side path that can send a "heavy" craft claim: VehDmg.shell_hit vehdmg_v58.gd:207-210; callers vehicle_v58.gd:1217, hog_v58.gd:505, vulguns.gd:505, salvo.gd:269
- the host seat tables in vehnet.gd:525-620

## Result in one line
- **No crash, null path, joiner desync or switch leak.**
- **1 MEDIUM:** a legit tank shell that lands after its shooter leaves the seat is paid as a rifle round (720 → 22 on a Trebuchet, measured).
- **5 LOW.**
- The attack rows are all held while the switch is ON and all paid in full with it OFF.

## Proof: tests/v70cc1/cc1_legit.gd, + 6 legit and 3 attack M1 rows (the REAL survnet._host_airhit, E2 + M2 + M1 in force)
**Setup:**
- The rows drive the real `_host_airhit` with claim buffers built byte for byte like `claim_air()`. Only `_vn` (the vehicle table) and `_world` (joiner bodies) are stood in, as in ri_airclaim.
- Craft: "vulture" with airbal + SHELLAIR on (x4.5).
- Each row measures the hp the craft really lost. It compares that with the same claims under REACH_AIRCLAIM_V70=off (E2 + M2 alone), so the craft's own class armour applies to both sides.

**Run:**
- `godot --headless --path . -s res://tests/v70cc1/cc1_legit.gd -- m1` runs the M1 rows only. This is new, for a tree without the V2 switches.
- Without `-- m1`, all CC1 rows run, and M1 runs last (deferred, since it needs nodes in the tree).

| Row | Play | ON (legit_M1_on.log) | RED env off (legit_M1_RED_airclaim_off.log) |
|---|---|---|---|
| L1 legit | joiner DRIVES a Scorpion, one shell (raw 720 = 160 x 4.5) | 720 of 720, ok | 720 |
| L2 legit | joiner is the GUNNER of a host-driven Scorpion | 720 of 720, ok | 720 |
| L3 legit | joiner guns a rocket Warthog, 2 rockets in 1 s (pod 1.4/s, raw 540 each) | 1080 of 1080, ok | 1080 |
| L4 legit | 3 Scorpion shells bunched by a 7 s freeze, arriving at once | 2160 of 2160, ok | 2160 |
| L5 legit | on foot, 3 rifle rounds (small 12) | 9.0 of 9.0, ok | 9.0 |
| **L6 legit** | **Scorpion driver fires, then gets out before the shell lands** | **22 of 720: FINDING (MEDIUM 1)** | 720 |
| A1 attack | on foot, claims heavy 1170 | held: 22 | GUARD-OFF: 1170 |
| A2 attack | Scorpion door gunner (troop_gunner_l) claims a shell | held: 22 | GUARD-OFF: 720 |
| A3 attack | 20 shells at once from the Scorpion | held: 2160 (3 shells) | GUARD-OFF: 8640 |

With the switch ON, 1 legit row is refused and 0 attack rows get through. The red (OFF) refuses 0 legit rows and lets all 3 attacks through.

Files:
- `cc1_legit.gd`: the full file (CC1's 44 rows + M1).
- `CC1_M1_rows_on_cc1_legit.diff`: the change to CC1's copy.
- The two logs.

## MEDIUM
**MED-1. A shell in flight when its shooter leaves the seat is downgraded to "small"** (airclaim.gd:105-111, seat_of :41-62). Measured in L6: 720 → 22 on the Trebuchet.
- **Why the order is fixed:**
  - The joiner's hit is sent at impact (claim_air, survnet.gd:590-598, channel 0 reliable via `_send` :211-212).
  - The seat release (vehnet.gd:536-537) goes out earlier on the same reliable channel 0.
  - So the host always reads the release first. By then the host's drive/seats rows are gone, seat_of returns {}, and check() pays it as small at the 90 cap.
- **Not a race but every time:** whenever a seat is gone before the round lands. That covers:
  - getting out
  - the driver dying (`_revoke`, vehnet.gd:331-353)
  - the vehicle wrecking
  - a rocket Warthog gunner bailing
- Shells to a craft fly for about 1-3 s at 300-600 m. Jumping out right after a shot is normal play.
- **Fix idea (not written):**
  - In vehnet `_release` / `_revoke` / `_unride`, keep the last seat per peer for `recent_seat_s`. A GUESS of 6 s covers the longest shell flight: {v, role, until_ms}.
  - seat_of falls back to it when the live tables have no row.
  - The cap and the rate stay the gun's, so a forger gains nothing: they had to really sit in that gun in the last 6 s.

## LOW
- **LOW-1. The heavy gun is per vehicle, not per seat** (airclaim.gd:67-96; only `troop_*` is excluded, :70).
  - Any other seat role inherits the vehicle's shell or rocket: the driver of a rocket Warthog (only its gunner fires the pod), or a non-troop passenger row.
  - This weakens the guard, but it is not a false refusal. The cap is still that gun's damage.
- **LOW-2. Gauss Warthog: the weapon row has no "damage"**, so heavy_gun takes the default 120 (airclaim.gd:82).
  - The Gauss never makes a heavy craft claim. Its craft hits go through player_round as small (hog_v58.gd:462; vehdmg_v58.gd:241).
  - A Gauss Warthog joiner can therefore forge heavy up to 120 x the SHELLAIR x (540 on a Trebuchet).
  - Fix: count only `kind == "rocket"` rows (or rows with a damage key) at :80-83.
- **LOW-3. A rate refusal drops the whole claim, and only after M2's buckets were spent** (survnet.gd:1244 then :1249; airclaim.gd:119-122).
  - The per-craft limit is max(3, ceil(rate x 2)): 3/s for a Scorpion at 0.4 rounds/s.
  - A freeze longer than ~7.5 s that bunches 4+ legit shells on one craft refuses the 4th (L4 shows 3 pass).
  - The refused claim also used M2 slots it never got paid for.
  - Suggestion: cap the overflow at the small cap instead of refusing, or raise rate_floor to 4. A rare edge.
- **LOW-4. With E2 off and M1 on** (crv17c_e2_airhit off, airclaim_v70 on), M1 still runs (survnet.gd:1248 does not check E2).
  - The base cap is then the old 200, a downgrade pays min(200, 90), and a tank shell pays min(200, gun x X).
  - That is neither "old" nor "E2", while the M1 header says off = E2. Only matters if someone turns E2 off alone.
  - Suggestion: gate M1 on E2 too, or say so in the header.
- **LOW-5. The cap uses the HOST's SHELLAIR x** (airclaim.gd:114-116), while the joiner's raw uses the joiner's x (vehdmg_v58.gd:210).
  - Same build and bats, so equal today.
  - A bat that sets REACH_SHELLAIR_V70 on one machine only would clamp every legit shell to x1 (160 of 720).
  - PLAY_SAFE should keep SHELLAIR and AIRCLAIM matched on host and joiners. Info for the bat lane.

## Clean
- **Null paths:**
  - seat_of checks the list type, the index range and is_instance_valid for drive/seats/riders (:44-61).
  - heavy_gun checks v and the hog (:70, :80).
  - `_tid` is only called when the method exists (:74).
  - salvo.profile returns {} for null or with salvo off.
  - The craft is validated before check() (survnet.gd:1233), so `get_instance_id()` at :120 is safe.
  - No host crash path found.
- **Joiner desync:**
  - Host-only, no packet or format change.
  - The joiner never applied the hit locally (claim_air returns 0, airdmg.gd:138-139), so it sees the host's paid hp through the normal craft sync.
  - A downgrade is less damage, not a split view.
- **Switch:**
  - on() reads the env on every call (:27-33). The data flag is ON.
  - Off skips the whole block (survnet.gd:1248), and the RED run matches E2 + M2 exactly (every ref column equals OFF).
  - Base-gun hits (chairs and fortress guns) use OP_CLAIM / hit_end (survnet.gd:541-561), not OP_AIRHIT, so M1 never touches them.
  - Riders are always `troop_*` (vehnet.gd:539-540), so door guns correctly get no heavy gun.
- **Shell damage source:** the shooter's shell damage (vehicle_v58.gd:1214-1217: shell_spec or vd_damage) is the same value M1 caps against (:75-76), so a legit shell is never clamped.

Thread count: 1.
