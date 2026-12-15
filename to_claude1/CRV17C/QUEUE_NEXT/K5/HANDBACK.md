---
id: REFILL21-K5 (replaced item: ALWAYS_ON_FOLD_PLAN batch 1 = B01)
from: Claude2
status: DONE (prepared, NOT applied: rule 14, Costa OK owed)
finished_utc: 2026-12-15 05:55Z
machine: cloud
weekly_usage: na (not readable from the cloud)
laptop_health: na
---
# Fold batch B01 ready: 17 already-folded flight switches lose their dead data keys; behaviour proven unchanged

## What it is
B01 = tier F0-already-folded (J5 ALWAYS_ON_FOLD_PLAN.tsv): 17 switches that a lane loader's `const FOLDED` table has held ON since
Step 6d (12 Dec). The loader answers ON before it ever reads data or env, so the data key and the REACH_ env are dead text.
bfheli_v66, bfhelihold_v66, bfheliproxy_v66, bfjet_v66, bfspeed_v66, jetstall_v66, jetstall_nodouble_v68, jetstall_onegee_v68,
jetstall_craftstall_v68 (fps/v66/bfflight/loader.gd); flightctl_v67; zkeep2_v67 (s4fix); freefall_v68; banshee_nohandover_v68;
boost_v69; rolltakeoff_v69, rollland_v69; stallflight_v69.

Per-switch reason (same for all 17): ON in data, ON from the FOLDED table, no code path reads the key (every literal checked by hand:
reads go through the owning loader's flag(); the rest are put-back writes and the node meta key "jetstall_v66").

## The diff (K5_B01_on_v7b_J5_783543c8.diff, sha f0ec9ef3; base = 11273cdc + v6 + v7a + v7b + J5 2b43ff9c)
1. Data: the 17 keys removed from 8 files (text edit keeping each file's format; each edit verified by parse = old minus that key).
2. data/v70/removed_flags.json: the 17 names (was true) with 19 written allows (the 8 loaders, flight.gd/jetstall.gd reading through
   the bfflight loader, zkeepsink.gd's meta key).
3. data/v70/swreg.json: 17 entries dropped; tools/v70/swreg/expired_baseline.tsv: their 8 rows dropped; docs/v70_switches.md rewritten.
4. tests/v69stallflight/stallflight.gd UNIT-OWNSTALL re-pointed: it read the raw data key (would go OFF after the drop); it now asks the
   loader, which is what the game does.
5. New gauge tests/v70k5fold/g_k5fold.gd.
Code: no game script changed.

## Test that proves behaviour unchanged
- tests/v70k5fold: per switch, the data key is gone AND the loader answers ON with REACH_<NAME>=off set: 17/17 PASS. Red
  (K5FOLD_RED=1, the raw data read a loader without the fold would do): 17/17 FAIL, exit 1. logs/g_k5fold_*.log
- FPS goldens, base vs batch, dumps compared byte for byte (the cloud runner flags the missing .so as CRASH, so the dumps are compared):
  boot_world, flight_tape, soldier_trace, wave_schedule SAME. hit_table/damage_table dump empty in the cloud (PC row).
- stallflight --arm=unit: PASS on base and on the batch (UNIT-OWNSTALL "jetstall_craftstall_v68 on true" both).

## Gates on the batch tree: all GREEN
swreg check (750 expired, 429 grandfathered) + selftest PASS; rmflag PASS and both reds (--control=reader / data) FAIL; dupkeys;
flagdoc; exledger; v70hdr; swdoc; covmap; deadcode; warnscan 0 new; playsafe_gate GREEN with the bat below.

## FINDING for Costa / Claude1: PLAY_SAFE's flight fallback is dead
PLAY_SAFE_11273cdc_v7c.bat sets 17 env lines for these switches. 9 of them are "=off" (STALLFLIGHT, FREEFALL, ROLLTAKEOFF, ROLLLAND,
BOOST, BANSHEE_NOHANDOVER, JETSTALL_NODOUBLE/ONEGEE/CRAFTSTALL): since the 12 Dec fold they do nothing. PLAY_SAFE flies today's flight
model, not the old one. That is not new with this batch; the batch only makes it honest.
PLAY_SAFE_11273cdc_v7c_minus_B01.bat = the PC bat with those 17 dead lines removed (proposed; the PC owns the bat). The flight put-back
that does work is the OLDMODEL force path (tests/operational/test_old_model.gd).

## To land (after Costa's OK)
git apply the diff on the stack; replace PLAY_SAFE with the minus_B01 bat; run tests/v70k5fold + goldens on the PC.
tools/buildloop/bats_lan/SURVIVAL_JOIN.bat still sets the same 17 names "=on" (dead, harmless): left as is, listed for the next batch.
