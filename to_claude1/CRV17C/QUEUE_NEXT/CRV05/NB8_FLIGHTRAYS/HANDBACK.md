---
id: CRV-05 NEXT10B #8 flightrays (fps/vehicles/flight_plane.gd:210 contact order)
from: Claude2
status: DONE (PC flight_tape golden row owed)
finished_utc: 2026-12-15T02:23Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na
---
# flightrays_v70 (ON): a craft's after-move contacts are applied in one fixed order, so the flight no longer depends on the order the physics engine lists them

## Diagnosis
After the move (move_and_slide, or the CRAFTPROXY stand-in), flight_plane looped over the contacts in the engine's order and took each one's inward part off the velocity in turn. With 2 or more non-perpendicular contacts that is order-dependent: the second contact is judged on a velocity the first one already changed.
Measured with the real loop: in 207 of 300 seeded 2-4 contact sets, the result depends on the listing order. Worst velocity spread is 47.6 m/s.
The closing speed (a max), the contact count, ScrapeV70 (a max) and crash_tick do not depend on order.
The NEXT10B plan ("record the results per tick for replay") was narrowed to the actual order dependency. A replay feed is not needed for determinism once the order is fixed.

## What was done
- flightrays_v70 (default ON; data/v70/flightrays.json; fps/v70/flightrays/flightrays.gd; env REACH_FLIGHTRAYS_V70=off).
- The loop moved into FlightRaysV70.apply(c, cols, n, old_velocity, sorted). The per-contact lines are kept verbatim, including HAWKFIX closing.
- ON: the contacts are read once and sorted by normal x/y/z, then by point x/y/z.
- OFF: the engine's order, which is the old behaviour exactly.
- flight_plane.gd calls apply with the switch.

## Checks (cloud, 11273cdc + v6)
| check | ON | red env off |
|---|---|---|
| tests/v70flightrays FR-ORDER (300 sets, every permutation, real apply) | 0 order-dependent | **207 of 300, FAIL rc 1** |
| FR-ONE (single contact on == off) | identical | identical |
| FR-WIRE (flight_plane calls apply) | ok | ok |
| tests/v70scrapecrash run_scrape.sh (real desert, Sabre ground skid / crash / pull-up) | PASS 3/3 | PASS 3/3, **identical numbers** |
| swreg / dupkeys / warnscan / v70hdr | GREEN | |
| playsafe_gate (v6 bat + NB8 line) | flightrays OK; only the known hitfill gap | |
Not a frame-cost item: one small array and a sort of 2-4 entries on ticks with contacts.

## PC rows owed
The flight_tape golden cannot seat in the cloud (rig has no rover/Longsword glb: "not seated"). Expected flight_tape result: SAME. The tape is mostly open-air flight, and single contacts are unchanged (FR-ONE). If it moves, it moves only on multi-contact ticks; re-record with that as the stated reason.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05/NB8_FLIGHTRAYS/
- NB8_flightrays_v70_on_11273cdc_v6.diff (df05f92f).
- NB8_flightrays_v70_code_only_no_swreg.diff (c76aa5d5) + swreg_entry_flightrays_v70.json (f16b9963). The code applies clean after NEXT10 + G8 + G9 + NB5; merge the swreg entry by key.
- PLAY_SAFE_add_NB8.txt; logs/.
