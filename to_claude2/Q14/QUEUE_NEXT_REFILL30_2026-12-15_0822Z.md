# REFILL 30 (15 Dec 08:22Z): queue nearly drained, threads going idle. Same rules (ON, PLAY_SAFE, gauge+red, failing test first; deletions = lists only). Base v7d (rebase new work on it; O1 rebase and beacon HIGH are already taken).
U1. T_CHAT accepted with no role check (session.gd:604-622): role check + rate, switch, gauge+red on a real ENet pair.
U2. netred2 drops reliable packets after ENet has delivered them: reproduce with a failing test, fix, switch.
U3. T_VIEW diagnostic always on (~180k iterations/s): gate it behind a debug switch default OFF-for-play (written reason: diagnostic only; date to remove) and measure ms saved.
U4. Release crash-guard DLL has no symbols: produce the symbol/PDB recipe (PC row for the rebuild) + a minidump read-back test with symbols from the crashtrail run.
U5. Tier honesty (P1 finding): v70_tier.py:174 counts a crashing red as biting; NOTRUN rows report GREEN: both must be non-green (NOTRUN = its own colour, crashing red = FAIL), with reds proving both.
U6. 9 new gates not in verify.sh: add them; plus the env-read-every-call in simdrift, ghoststep, ghostshake, growcap2, survcapdata: cache once (lint gate), measure ms.
U7. Export description still says V58: set V70 metadata from the single version stamp (L4) so it cannot drift; gate.
U8. Costa-facing demo quality: pick the 3 most visible rough edges from the first-time-player + joiner passes (M4/L6/I5 lists) not yet fixed, fix behind switches, with before/after stills.
U9. The v7e stack: confirm every item in the S6/Q3/P2/P5B/tunebake list has a handback file; list anything claimed but not delivered so nothing is lost at the G22 cut.
