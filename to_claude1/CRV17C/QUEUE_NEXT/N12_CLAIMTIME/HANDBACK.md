# N12 claimtime_v70: a future-time hit claim is refused instead of judged on live positions

Fiction: a video game. Built in the cloud before refill 25 split the N2 list. The O1 owner can take this as done.

## What
- **Cause:** a joiner's T_HIT names the host ms it saw the target at (c.ms). The host rewinds both bodies to that ms from its own snapshot record (`world._host_pos_at`).
  - A ms past the newest record has no record after it, so `_host_pos_at` returned null.
  - The checks then fell back to where both stand NOW, and refused only past |now - ms| > 1,500 ms.
  - So a forged claim with ms = now + 1,000 was judged on live positions.
- **On:**
  - A claim later than the host's now + future_ms (50) is refused "future" and counted in hits_in.
  - A claim between the newest record and now + 50 is judged at the newest record (at most one snapshot old).
  - Older claims are unchanged.
- **Hook:** one line in `world._host_hit`, after the ff3mfix replay check and before `_o2_check` / `_hit_check`, so headclaim uses the clamped ms too.
- **Switch:** `claimtime_v70`, ON (data/v70/claimtime.json). PLAY_SAFE: `set "REACH_CLAIMTIME_V70=off"`.

## Measured (cloud)
- **Gauge:** `tests/v70claimtime/run.sh` drives the REAL `_host_hit` with wire bytes. The record has the target at A; it now stands 30 m away at B.
  - CT1: ms = now + 1,000 at live B is refused "future".
  - CT2: an honest ms = now - 200 at A is paid.
  - CT3: 20 ms past the newest record, at A, is paid.
  - CT4: now + 40 at live B is "target not there".
  - CT5: a 2 s old claim is "too old" (unchanged).
  - Result: ON 6/6. The red (env off) FAILS CT1, CT3 and CT4: the forged claim is paid; a claim just past the record is judged live.
- **Other gauges:** headclaim gauge GREEN.
- **Quick gates:** GREEN (hdr, swreg, swdoc, readers, gaugecov, u5scan, growscan, deadcode).
- **Net regression:** tests/v70netpair/run_all.sh GREEN (logs/netpair.log).
- **Not run:** covmap and the Godot playsafe gate (left for the O1 owner's batch run).

## Guessed
- A legit claim never lands past now + 50. Netclock's "hm" claim time is the drawn sample's own host ms, which is at or before the newest record. The 50 ms slack covers the older clock-estimate path.

## Apply
- `git apply N12_claimtime_on_M7.diff` on the M7 tree. It touches world.gd (+2), the new module, data, swreg, docs/v70_switches.md and the gauge.
- Add `set "REACH_CLAIMTIME_V70=off"` to PLAY_SAFE.
