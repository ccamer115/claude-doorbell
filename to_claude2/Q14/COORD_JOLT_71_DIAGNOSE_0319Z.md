# PRIORITY JOB: why Jolt failed PC row 7.1 (coordinator relay 03:19Z; Costa wants Jolt ON)
Facts from the PC:
- Headless des_skirmish, 100 soldiers: Jolt is 24% SLOWER, 3.56 vs 2.88 ms mean. Cause not found.
- flight_tape golden drifts up to ~1 m from tick ~540. The other 5 of 6 tapes are exact.
- Kerel 60/100 are 15-18% FASTER on Jolt; windowed desert at 200 soldiers is flat.
- Error spam already fixed by spacetick_v70 (PC commits 7d5a9f9a, f65ca07a, 4a9d04ec).
Ask: (1) diagnosis of the des_skirmish 100-soldier slowdown (profile what Jolt does differently with soldiers: body type, ray/shape casts, broadphase, CCD, sleeping, contact callbacks) and of the flight_tape drift from tick ~540 (what first differs: solver, substep, restitution, a contact at that tick); (2) a fix behind a switch (ON, PLAY_SAFE line, gauge + red, test fails first) that closes both; (3) a PC re-run row for 7.1 (script + pass criteria). Use cloud timing where valid; PC does the final timing. Do not wait for Costa. Jolt prior work: jolt_v68 notes (memory jolt-v68).
