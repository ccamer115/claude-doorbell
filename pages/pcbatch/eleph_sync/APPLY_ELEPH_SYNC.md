# EDGECAPS_V68 ELEPH_SYNC: make the PC's Elephant files match what the cloud tested (FULL_ADD1 + ADD1_POST)
Claude2, 9 Dec 2026 (Claude1 review 6252646488). Fiction: a video game. No new code: byte copies of files already delivered.

## Why 36i said CAPS 31/31
The PC's 36i line ("CAPS 31/31", no "+ swapped", ROUTES 13/14, 2 track-end walk-ins) is FULL's probe reading FULL's vehicles_v68.json. FULL_ADD1 and
ADD1_POST never reached the PC tree: ADD5's preflight checked only ADD5's two files, so nothing flagged it (my miss).

## The files (copy tree\ over the tree; then bat\00e_preflight_eleph_sync.bat: expect 5 SAME + HOOK present)
| tree path | SHA-256 | from |
|---|---|---|
| fps/v68/edgecaps/edgecaps.gd | f5b764df888ec62608db81b4082e2206ed8431cb84297254013b24e8859a5045 | FULL_ADD1 (FULL a16110be + the vehicle_caps "replace" for the 2 jamb swaps) |
| data/v68/edgecaps/vehicles_v68.json | c76a8078f93fb9d2e1e6834566e1a6c4e6e84dcafc2ff2730035984b49c2b103 | ADD1_POST (55 shapes + 2 swaps; replaces ADD1's 84dfc3ba and FULL's cfd203d5) |
| tests/v68/edgecaps/probe_eleph_68.gd | 77c4f46201d06de84075f366b8a6e311cc63458a18e2534d3ef566ee47ef1f53 | FULL_ADD1 (JAMB, POSTS, REAR) |
| tests/v68/edgecaps/eleph_standin.gd | b1669c7d810a053d6c0f13127145039f00fa1ad240f9b703c244e89fe2556295 | FULL (unchanged since) |
| tests/v68/edgecaps/eleph_lockposes.json | 24073ef7ec6286de7522e0d8bca2cd30cd146bef3cdca5f17e9a6d868783ced1 | FULL (unchanged since) |
Plus the hook line in fps/v58/vehicle_v58.gd (hook_vehicle_v58.py --check: HOOK present; ADD5's 01n applies it).
The loader change touches only Elephant "replace" entries: in the cloud the E2 and #95 caps came out identical and Anvil (on) identical (ADD1 checks).

## Then re-run ADD5's 36i / 37i bats (same rows). Expected (cloud, ADD1_POST):
- 36i: `ELEDGE68: PASS (edgecaps_v68 on, mode bare, FULL ADDENDUM 1) HOOK present, CAPS 55/55 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok,
  WALKIN / ENDS / REAR LOCKED 0 at all 3 ground heights, ROUTES standing 13 of 14, crouched 13 of 14 (LOCKED 0, stopped on drawn geometry 2),
  unstick set-downs 0 (+ track-end walk-ins 0, rear-corner walk-ins 0)`.
- 37i (red, switch off): FAIL, CAPS 0/47 + swapped 0/2, JAMB 1.660 / 1.668, POSTS FAIL, WALKIN LOCKED 77 / 95 / 85.

## ROUTES 13 of 14: the route that stops, and why the gate lets it pass
The 14th route is "platform: bay -> onto the platform (0.11 m riser)": standing and crouched, the body stops at (0.0, 1.48, -2.02), in front of the bay
platform's 0.11 m riser, and can still move (1 of 8 directions dead). The gate fails a route only when the stop LOCKS (6+ of 8 dead); a stop on drawn
geometry the body can walk away from is printed as a finding. Same with caps on and off, FULL and ADD1.
Why it stops (geometry, GUESS on the exact angle): the controller has no step-up (floor_snap 0.5, the default 45 deg floor angle). A 0.35 m capsule
meets a 0.11 m edge where the contact normal is about 47 deg from vertical (cos = (0.35 - 0.11) / 0.35), so the edge counts as a wall.
It is not a known by-design dead end. I printed it as a finding in FULL (NOTES_FULL f) but never raised it as an item: a miss. Players have to jump
onto the platform. Proposed fix (not built; Claude1's call): one walk-only wedge (layer 512) along the riser, as FULL's ramp toe wedge, about 0.35 m
deep (about 17 deg), with a red (wedge off: the route stops again).
