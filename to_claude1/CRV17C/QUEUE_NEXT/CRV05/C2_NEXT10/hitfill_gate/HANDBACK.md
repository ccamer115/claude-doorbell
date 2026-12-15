# hitfill_v70 PLAY_SAFE gap (CRV05 follow-up, 15 Dec ~01:00Z, cloud, 11273cdc+v6)
Finding: hitfill_v70 is data-only by review ruling R-T30-28 (no new REACH_ launch names; Costa OK 13 Dec 13:07Z, header and data _doc say so).
playsafe_gate.py already has the written exemption (--dataonly hitfill_v70: no env reader, rollback = data/v70/hitfill.json, PLAY_SAFE must NOT set a
dead line), but v6's gate run did not pass the flag, so it read RED "no reader". Adding an env reader would break the ruling, so the honest fix is in the gate.
Fix: playsafe_gate_dataonly_default_on_11273cdc_v6.diff (sha 43e3fa21, 1 file, tooling only): with no --dataonly given, the default is hitfill_v70 (same
pattern as --exempt's brainsafe_v70 default). Any --dataonly replaces the default.
Checks (with the PLAY_SAFE v6 bat + vehstale/brainmiss lines): GREEN 220 switches, 0 failing, hitfill = DATAONLY (logs/gate_green_default.txt).
Red: --dataonly none_v70 -> RED (hitfill FAIL no reader + none_v70 FAIL not found) (logs/gate_red_no_exemption.txt).
No PLAY_SAFE line for hitfill (by design: rollback is the data flag).
