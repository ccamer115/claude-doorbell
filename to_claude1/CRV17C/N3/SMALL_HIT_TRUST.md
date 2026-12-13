# N3: host-side checks for a joiner's small craft hits, without a protocol change (MONDAY, design only)
Claude2 cloud, 13 Dec 2026 ~19:00Z, read from main 895bbfae + I5 v3 (+ M1 as described in CRV17C/M1). Fiction: a video game. No code.

## In plain words
A joiner who shoots a craft sends the host "I hit craft #i for N damage, class small". With E2 and M1, a heavy claim is checked against the joiner's seat.
A small claim is still taken on trust, up to 90 a hit and 30 hits a second. So a cheating joiner can do **2,700 damage a second**. The best legal small gun does about **150** (numbers below).
All three options use only what the host already receives, so old joiners keep working. **My pick: Option 1 now (a damage budget), Option 2 later (did they fire?). Option 3 (aim and line of sight) only in log-only mode first.**

## What the host has today (measured in code)
- **The OP_AIRHIT packet** (survnet.gd `claim_air`) carries: craft index, raw, class, zone, piece point (craft-local), label.
  It has **no origin, no time, no weapon**. Host checks in `_host_airhit`: the craft exists, the numbers are finite, the class is known, the joiner's body is within 600 m (+ speed x 0.5 s), at most 30 claims/s, and the cap by class (E2: small 90).
- **T_INPUT** (world.gd, every input tick, 6+ copies for loss) already carries each tick's buttons, **including B_FIRE and B_AIM**, plus yaw and pitch.
- **The host's own record:**
  - snapshot history of every body: `_host_pos_at(net_id, ms)`, already used by the soldier-hit check `_hit_check`;
  - vehnet's craft track history;
  - vehnet's seat tables (M1 uses them to know which gun seat a joiner sits in).
- **Legal small damage (data):**

| Gun | Rate (/s) | Damage per hit | Damage per second |
|---|---|---|---|
| Gauss | 0.9-1.1 | 80-90 | about 99 |
| LRV chaingun | 8-11 | 14 | about 154 (feelb2 rate 11) |
| Gungoose | 3 | 11 | 33 |
| Rifles | ? | 8-16 | rate not read here: GUESS 10/s, so 160 or less |

## Option 1: damage budget per joiner (a fire-rate clock). Recommended first.
- Each joiner has a bucket of small damage:
  - It refills at `small_dps_max` (data; start at 200 raw/s, about 1.3 x the best legal gun).
  - It holds at most `small_burst_s` x that (start 1.5 s = 300). That leaves room for a Gauss round on top of chaingun fire, and for lag bunching.
- A small claim pays `min(raw, 90, bucket)` and empties the bucket by that much. A claim that finds the bucket empty is clamped to 0 and counted (`stats.small_over`), like M1's forged count. It is not refused.
- Seat refinement (optional): when vehnet's seat table puts the joiner in a gun seat, that gun's own `rate x damage x 1.5` replaces 200. On foot, use the rifle row.
- **Cost:** 0 bytes. About 1 µs per claim (two floats per joiner). Host memory 8 bytes per joiner.
- **Effect:** a liar goes from 2,700 to 200 raw/s, 13.5x less, and that is per joiner, whatever class label it uses for small.
- **What it could break in legal play:**
  - Two joiners' fire is never pooled, so nothing there.
  - A joiner on a chaingun at its full 11/s plus a teammate's Gauss: separate buckets, fine.
  - The risk is only the guess for rifle rate: if a rifle really does over 200/s, its excess hits pay 0. Gauge needed: the fastest legal fire at a craft for 10 s, every small gun. It must pay 100 %.
- **Gauge:**
  - rows legal_chaingun_10s, legal_gauss_10s, legal_rifle_10s (100 % paid);
  - liar_90x30 (paid <= 200 x 10 s + 300);
  - red (budget off): the liar is paid 27,000.

## Option 2: "did they fire?" from T_INPUT
- The host keeps the last host-time that each joiner's input said B_FIRE was held. It already reads every input; this is one int per joiner.
- A small claim is paid only if the joiner was firing within `fire_window_ms` before the claim arrived. Start at 400 ms + that joiner's smoothed round trip. The window covers bullet flight time: 600 m at ~900 m/s is 0.67 s, so take 400 + RTT + 700 ms.
- For a seated gunner, also count a recent OP_SHOT / vehnet fire from that peer, because a seated gun may not set B_FIRE.
- **Cost:** 0 bytes, under 1 µs per claim. One int per joiner.
- **Effect:** stops claims while not firing (a cheat that sends hits with no shots). It does **not** stop inflating hits during real fire, so it sits on top of Option 1.
- **What it could break:**
  - T_INPUT is unreliable. Under heavy loss the 6+ copies usually still get a fire tick through, but a 1 s outage would drop legal hits.
  - Mitigation: if no input arrived from that joiner in the window, give the benefit of the doubt (pay) and count `fire_unknown`.
  - A joiner whose input path differs (a door gunner on a troop row?) needs a check that its fire reaches B_FIRE. Gauge row per seat kind.
- **Gauge:**
  - legal rows from Option 1 still 100 %;
  - "claims with fire never pressed" paid 0;
  - a 30 % input-loss row still at 95 % or more;
  - red (window check off) pays the no-fire liar.

## Option 3: aim cone + line of sight (strongest, riskiest)
- At claim time, take:
  - the joiner's aim (yaw/pitch from its latest inputs);
  - its body from `_host_pos_at`;
  - the claimed point on the craft: the piece point through vehnet's craft track, at the time the round was likely fired.
- Pay only if both hold:
  - (a) the point is within `cone_deg` of the aim (start 25 deg: lead on a 150 m/s craft at 600 m is about 6 deg, plus the third-person camera offset);
  - (b) one ray from the body's eye to that point (mask: world + parked hulls, as `_hit_check` does) is clear.
- **Cost:**
  - 0 bytes;
  - one ray per claim, about 5-20 µs (soldier hits already pay this). At 30 claims/s from 3 joiners that is 90 rays/s, under 2 ms/s;
  - plus a history lookup.
- **Effect:** stops hits on craft the joiner is not facing, or that are behind a hill or a building. It is the only option that checks geometry.
- **What it could break:**
  - Leading a fast craft at long range.
  - The third-person camera vs the eye ray: a shot over cover that the camera sees but the eye does not.
  - Claims from a vehicle gun, whose barrel is not the body's aim; use the seat gun's aim from OP_AIM for seated gunners.
  - Timing: there is no shot time in the packet, so the "when" is a guess (arrival - RTT/2 - flight time).
  - False refusals in fair play are likely at first. **Run it log-only (count, don't clamp) for a full LAN evening, then set cone_deg from the real numbers.**
- **Gauge:**
  - legal rows at 100 %, including one row leading a 150 m/s craft at 500 m;
  - "claim on a craft behind the dune" and "claim at 90 deg off aim" counted as refused;
  - red (geometry off) pays them.

## Not here (needs a protocol change, out of scope)
Sending the weapon id in the snapshot (the host's `spawned[].gun` stays "assault_rifle" for players), or a shot time and origin in OP_AIRHIT (as T_HIT has), would let the host check each hit exactly like soldier hits. That is a version bump; old joiners would break.

## Suggested Monday order
1. Option 1, switch `smallbudget_v70`, ON in data, env off = red, with the gauge rows above.
2. Option 2 on top, same switch family.
3. Option 3, log-only, through the LAN test; decide on Wednesday.

Numbers marked GUESS: the rifle rate and the 200/300 budget. The gauge's legal rows decide them.
