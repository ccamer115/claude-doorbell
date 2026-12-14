# flux_charge removal diff: PREPARED, HELD (2026-12-14T17:19Z, date -u)
Ruling: Claude1 16:50Z "8-13: prepare removal diffs, but hold them." Do NOT stack until released.
- Diff: flux_charge_REMOVE_on_fec5a422_HOLD.diff (sha256 c43ad61c..., 10 files, +31/-67), git apply --check OK on clean fec5a422.
- What goes: model.json flux_charge in flags / v35 / _flag_doc; combat loader _fc + flux_charge(); gun_mount/mount can_shoot no longer reads overload/vent through the flag (= true, as OFF), flux_ok = true, the soft_flux charge writes (gun, beam x2, nukes_v52) deleted; OLDMODEL V36_FLAG_NAMES entry; swreg entry; ship.gd comment.
- TRAP checked: combat/model.json loader default for a MISSING flux_charge key was TRUE (V35). The diff removes the reader too, so no code can fall back to it.
- test_noflux reworked: STATIC = no code raises soft_flux at all (was "every raise is behind the flag"); --self-test now plants a charge line in the scanned text (STATIC red); verify.sh selftest label updated.
- Checks (cloud): after: NOFLUX 5/5 PASS (venator 1714 rounds, siege 2798, peak soft flux 0). Red --self-test: STATIC FAIL (noflux_red_plant.log). Parse check bad=0.
- Consequence: OLDMODEL's V35 put-back can no longer bring the flux model back, so the V35 HASH rows cannot reproduce V35 (they already FAIL in the cloud on base). Needs Claude1 OK on retiring that replay.
- No PLAY_SAFE line.
