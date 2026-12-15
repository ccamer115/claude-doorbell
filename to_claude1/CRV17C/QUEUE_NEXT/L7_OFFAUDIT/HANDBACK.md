---
id: REFILL22 L7 (OFF-switch audit)
from: Claude2
status: DONE
finished_utc: 2026-12-15 05:20Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud)
---
# L7: 43 switches are still OFF in v7b. My v7c tree (v7b + lanonecard + I6 + I7) has the same 43, because everything new ships ON. All 43 now have a written reason; 37 have a date. A gate keeps it that way.

## Result
- **Gate:** `tools/v70/offaudit/offaudit.py` with the reasons in `data/v70/off_reasons.json`.
  - `check` goes RED when any switch that is false in a data flags table has no reason or no date.
  - `table` prints the table below.
  - `selftest` PASS: a complete entry is GREEN, a dropped entry is RED, and an undated entry is RED.
  - Red control: `--drop rockfar_v70` gives RED (exit 1). On v7b + this diff: GREEN (43 OFF, 0 missing).
- **Flags (Costa's rule):**
  1. **No reason anywhere in the OFF table before this audit: squadreturn_v70.** Its reason lived only in QUEUE_NEXT/I7_SQUADRETURN_DELETE (Costa said no at 23:20Z; REMOVE by Mon 28 Dec, waiting for his OK). It is now written in.
  2. **No date, waiting on Costa (OPEN):** drbc12_v69 (host-check look), ffx02_crossbow_merge_v66 (look + boarding row), and ffx02_crossbow_fx_v66 (follows crossbow_merge).
  3. **No date by design:**
     - brainlockstep_v66 and feelrange_v64: test levers, already marked `test_lever` in swreg. The gate accepts "none (test lever)" only when swreg carries that mark.
     - cis_deck_explosions_cis03: already ON in play; only the archive file holds false.
  4. **Due today (Tue 15 Dec PC/laptop rows), 23 switches:** bound, buyold, citylod, destick30, elephantdrop, the ffx02 set (ballista_fx, drawbridge_merge, drawbridge_r4b, hullparts, movers, trebuchet_fx), geardmg, hitlod, n18, packsign, poolwarm, rockfar, spawnstagger, tacmapreal, units_skin, vehcard, vehlot, vehparts. From tomorrow, the gate lists any that are still OFF as OVERDUE. bound_v64 and hitlod_v66 had already slipped once: they were due "tonight 14 Dec" on the PC AIBUDGET row.
  5. **Mon 28 Dec (after the demo; removals need Costa's OK under rule 14), 11 switches:** beam_contact, beetlefit, covenant_bays, cruise_lag, face_first, faction_balance, gravlift, noseout, pathfix, squadreturn, trip_pace. Wed 16 Dec, 3 switches: objectives, rungpreset, ffx02_trebuchet_t1.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/L7_OFFAUDIT/
- `L7_offaudit_on_v7b.diff` (sha 867f9682): tools/v70/offaudit/offaudit.py + data/v70/off_reasons.json, no game code. It also applies to my v7c tree.
- `OFF_TABLE_v7b.md` (the table).
- Sources: CRV04/D/OFF_BACKLOG.md, CRV04/D/OFF/<switch>/ (OFF_REASON, STATUS, DATE_V3/V3B, X5, W6), swreg test_lever marks, QUEUE_NEXT/I7_SQUADRETURN_DELETE.

## Checks run
selftest PASS. check GREEN on v7b + diff. `--drop` red goes RED. `--today 2026-12-16` lists 26 OVERDUE/OPEN as flags (not RED). swreg GREEN, dupkeys GREEN.

## Suggestion
Add `offaudit.py check` to ci/verify.sh --v70 next to swreg. Whoever flips or removes an OFF switch then also updates or drops its entry; the gate prints STALE for an entry whose switch is ON everywhere.
