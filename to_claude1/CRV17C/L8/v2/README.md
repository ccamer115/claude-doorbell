# CRV17C L8 v2: Step 6f on v3 + main 895bbfae, with the joiner kill-pay fix and the L8 review fixes built in (REFILL 19). Held; not landed.

## The diffs (pick by base)
| diff | base | sha256 |
|---|---|---|
| **`L8v2_6f_on_v3_main895bbfae.diff`** (THE combined diff) | 8d973774 + MAIN_895bbfae (cca4188e) + I5 v3 (61f92b37) | **5801b865032f8f1c9ff6c71cf0891a91b4f0c4df4730f56e5b5d0bd12b1f0307** |
| `L8v2_6f_on_MONDAY_M1fix_V2.diff` (same 6f, for the Monday branch) | the base above + N1 + I3 + R2 MONDAY_STACK + M1FIX (a95c7649) + V2_c + V2_d AFTER_M2 + V2_e + V2_a+b v2 | eba9eaf04bf057e40e29799df468bf18d2505ed4e749ed58abfbc8ed94d0c5f0 |
- The combined diff = patches/0001-0013: 0001-0011 L8 v1, 0012 6f-3b (below), 0013 review MEDIUM 2. Checked in a fresh worktree: applies clean, gives the
  gated tree; N1b and killcredit_with_sync_AFTER_6F apply clean on top. REPLACES ../6f_on_v3_main895bbfae.diff (L8 v1) and the 20:42Z v2 (8fdf1419).
- The Monday diff = the reviewer's hand-merged world.gd `_own_hp` (M3 lifecount x 6f-2) + 0012 + 0013 + review MEDIUM 1 (M3's death call through
  DamageF6.apply {player any}; only exists where M3 is) + the review's rg5_07b gauge. All applied with `git am -3`/`apply -3`, no conflicts.

## Review fixes (CRV17C/L8/review, L8_REVIEW_FIX.diff dc2ff33c)
- MEDIUM 2 (both diffs): survnet `_host_airhit`: a Cobra seat lifts only `heavy` claims to 450; small/blast/... keep E2's class cap.
  Reviewer's gauge (cc1_legit -- l8, 6/6, red A1/A2 paid 450) on their stack; here RG5-49 (Cobra seat caps) PASS on both trees.
- MEDIUM 1 (Monday diff only; the cut base has no M3): RG5-7b PASS on the Monday tree (seated joiner killed host-side -> health 0).
- Gauges on the Monday tree: parse 0 bad (all changed .gd), R_ONE_DAMAGE PASS + selftest, opclash PASS (surv ops 14), RG5-3b PASS / red FAIL,
  RG5-7 PASS, RG5-7b PASS, RG5-49 PASS, RG5-123 PASS (logs/m_*_MONDAY.txt).

## 6f-3b: joiner kills pay the host again (killcredit OFF = today)
- Cause (CC1 thread): 6f-3 credits a joiner's claim to -2000 - net id; points.gd on_soldier_death and score.gd pay -1000 only, so with 6f a
  joiner's kill paid NOBODY (today: the host's seat, because the claim carried -1000).
- Fix: `Damage.pay_id(id, always=false)` in fps/combat/damage.gd. An id <= -2000 is handed to the books as -1000 unless killcredit_v70 has set a
  "net:" seat for this claim (then the id passes through and killcredit's own after-6f rule pays that seat). Called at: director.on_death
  (points + score), soldier.take_damage score.on_damage (always=true: on_damage books seat_now(), which is the net: seat when killcredit is on),
  score.poll_vehicles (vehicle damage row + vehicle kill). No switch: it restores today's behaviour inside 6f.
- Not changed: the kill feed / hit markers (FeelBus, HitFeed) still see -2000 - net id, so with 6f the HOST no longer gets a "you killed"
  feed line or hit marker for a joiner's kill (today it did, wrongly). Say if that should be restored too.
- Gauge `tests/v69dmg/rg5_03b_joiner_pay.gd` (real points path): HOST, JOIN (3 joiner kills -2002/-2003 pay the host 300 = today), PASSNET
  (net: seat set -> id passes through), DMGNET, SOLDIER, WIRE. ON: PASS 0 bad. **Red `REACH_DAMAGE6F_CONTROL=nopayhost` (= unfixed 6f): FAIL**,
  JOIN earned 0 ("pays nobody") and DMGNET. logs/rg5_03b_*.txt.
- 6f gauges rerun after the fix: RG5-10a, RG5-123, RG5-49, RG5-6 PASS; R_ONE_DAMAGE PASS (0 new).

## Reconcile with killcredit_with_sync_AFTER_6F.diff (7a076a8b): NO re-cut needed
- It applies UNCHANGED on this diff (+ N1b). With it: its gauge ON PASS 0 bad (K6F arm included), red off FAIL 4 bad; rg5_03b PASS with
  killcredit on and off; opclash PASS (surv ops 15 = 13 UPLINK, 14 STRIKE, 20 OP_EARN; no clash).
- No double handling: killcredit OFF -> no net: seat -> pay_id gives -1000 -> its "<= -2000 and net:" branch never sees the id. ON -> pay_id
  passes the raw id -> only its branch pays the net seat. The only overlap is score.on_damage, which it doesn't touch (pay_id always=true there).
- Note for the killcredit thread: its K6F arm calls points directly with -2002 and no seat and expects "pays nobody". That is still true of
  points.gd alone; in the game the id goes through pay_id first, so with the switch off it pays the host, as today.

## Strikes on LAN (20:35Z add-on): 6f DOES network them
- 6f-7b: the joiner's StrikeNode sends SURV OP_STRIKE 14; the host runs the same strike (StrikeV69.net_strike, credited -2000 - nid); the
  joiner's own `_hurt` returns at once (draws only). 6f-6: the host's strike `_hurt` calls Damage.splash, which hits the joiners' proxies
  -> world.on_proxy_hit -> respawnproof.note_hit. So **a joiner's own strike hurts it on the host, by the host's word**.
- Re-test on cut + 6f + V2_b v2 (V2_a_plus_b_v2_combined + its gauge): new gauge `B6F` (B6F_ownstrike_gauge_on_6f_V2b.diff; real Damage.splash
  with the strike's falloff, real world.on_proxy_hit, real respawnproof):
  HIT (own missile at 10 m: host hp 56.7, marked, respawn taken) PASS; KILL (1 m, lethal: host death path, deaths 1, taken) PASS;
  CTRL (no strike, full hp: refused) PASS; WIRE PASS. **Red REACH_NET_V67=off (no host splash = the pre-6f gap): HIT/KILL FAIL.**
- V2_b's own cc1_legit B6 row stays "refused": it is a placeholder row with no strike in it (the pre-6f local-only death), which 6f removes.
  Suggest V2_b mark B6 "closed by 6f-6/7b" once 6f lands, rather than "known gap". The joiner is never immune to its own strike.
- Owed: a real LAN pair (joiner calls a strike on itself, dies, respawns at the base) on the PC/laptop.

Other rows still owed: as L8 v1 README (soldier_trace re-record for farhitnow, hit_table golden, flight_tape, NET-SURV-BOMB pair, net_core pair).
