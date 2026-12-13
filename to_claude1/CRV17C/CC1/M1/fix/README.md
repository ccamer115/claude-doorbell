# CC1/M1 fix: airclaim_v70 remembers the seat a joiner just left, and the Gauss Warthog can no longer forge heavy hits. Claude2 cloud, 13 Dec ~20:40Z. Fiction: a video game.

**Diff:** `M1FIX_airclaim_recentseat_gauss_on_MONDAY.diff` (sha a95c7649; 3 files, +41/-3).
- It applies clean (`git apply --check`) on the MONDAY_STACK tree 9211b8cd, which is R2's Monday order with M1 at 19cb63da.
- Everything sits behind `airclaim_v70`. With the switch off, `note_leave` keeps nothing and `seat_of` / `heavy_gun` never run.

## What it changes
**1. MED-1, a shell in flight after its shooter leaves the seat.**
- `vehnet._release` (the single path that removes a seats/drive row: getting out, `_revoke` on death or wreck, `release_peer`, prune) now calls one line first: `AirClaim.note_leave(self, peer, i, role)`.
- airclaim keeps `{v, role, until_ms}` per peer for `recent_seat_s` (data value 6.0 s, a GUESS: longer than any shell's ~1-3 s flight to a craft).
- `seat_of` uses the live tables first and falls back to that remembered seat. The vehicle must still exist.
- The cap and the rate stay that gun's, so a forger gains nothing. They must really have sat in that gun within the last 6 s.
- `stats.recent_used` counts the claims the fallback paid.

**2. LOW-2, the Gauss forge.** `heavy_gun` counts a Warthog weapon row only when `kind == "rocket"`.
- A Gauss round reaches a craft as a player_round "small" 90 (hog_v58.gd:462), never as "heavy". So the Gauss Warthog's heavy gun is 0.
- The old default damage of 120 let a Gauss gunner claim heavy 120 x SHELLAIR = 540.
- I did this in code rather than adding a damage value to reqvar.json. A Gauss damage value of 90 would still have allowed a forged heavy claim of 90 x 4.5 = 405.

## Proof (headless, real `survnet._host_airhit`; `godot --headless --path . -s res://tests/v70cc1/cc1_legit.gd -- m1`)
The test file gains 1 legit row and 2 attack rows:
- **L7:** a Gauss Warthog gunner's real round.
- **A4:** a Gauss gunner forges heavy 540.
- **A5:** a joiner who left a Scorpion more than recent_seat_s ago forges a shell.

L6 now calls `note_leave` exactly as `vehnet._release` does, before the seat rows go.

| Run | Legit refused | Attacks through | Log |
|---|---|---|---|
| **Fix, switch ON** | **0 of 7** (L6: 720 of 720, was 22) | **0 of 5** | legit_M1_FIX_on.log |
| Pre-fix M1 (same test, fix stashed) | 1 (L6: 22 of 720) | 1 (A4: 540) | legit_M1_PREFIX_on.log |
| RED, REACH_AIRCLAIM_V70=off | 0 | 5 of 5 (A1-A5 all paid in full) | legit_M1_FIX_RED_airclaim_off.log |

- M1's own gauge, tests/v70airclaim/ri_airclaim.gd, gives **PASS 8/8 with the fix** (`ri_airclaim_FIX_on.log`). Its red with the switch off fails as it should (`ri_airclaim_FIX_red_off.log`).
- vehnet.gd and airclaim.gd parse clean (`--check-only`).

## Files
- README.md
- M1FIX_airclaim_recentseat_gauss_on_MONDAY.diff (code + data)
- CC1_M1_rows_fix_add.diff (adds the test rows on top of CC1/M1's cc1_legit.gd)
- cc1_legit.gd (the full file)
- logs
- SHA256.txt

PLAY_SAFE needs no new line: the switch (REACH_AIRCLAIM_V70) is unchanged.

Thread count: 1.
