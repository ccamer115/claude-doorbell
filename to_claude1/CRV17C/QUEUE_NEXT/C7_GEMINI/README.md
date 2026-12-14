# C7 (refill 13, standing): Gemini CRV-03 area 16 "launcher switches the code ignores" (14 Dec ~22:15Z, cloud, on e7219965)

## Gemini list status
B10 headclaim_v70 (area 18) is in QUEUE_NEXT/B10_HEADCLAIM. Also checked on e7219965 and found closed already: area 11 OP_STATE seq (opseq_v70),
area 18 input speed (cmdbudget_v70 + _cmd_of clamps the move to length 1), area 12 heldtoken write (heldatomic_v70; a cut navbake file reads
back as [] and rebakes), #5 T_SNAP/T_VSNAP chunking (snapchunk_v70, vsnapchunk_v70), NaN yaw (respawnauth), u16 id wrap (netcap).
What's left on the list is perf/architecture work (ReachPose/Capsules callers, CPU skinning, ray budget) for PC rows, not a quick cloud fix.

## The red: area 16 "crowd.gd:30-31 and SOLDIERTIER ignore their .bat switches"
The launcher list (tools/v70/batenv/play_env.json, which writes SURVIVAL_JOIN/HOST.bat) set 11 REACH_* names that no game code reads.
They are switches folded to plain code (Step 6d, FOLD1/2) or removed. Three of them said "off" while the game runs the code ON:
CROWDANIM_V66=off, SOLDIERTIER_V68=off, S4GTURRETS_V67=off. The other 8 said on: ABOARDCRUSH, DBSLIDE, ELEPHANTDECK, GROUNDSTAMP,
HOVERTRIM, PARKHOLD, TILEFAST, TILTSAFE.

## Fix (no game behaviour change: nothing read these lines)
- batenv.py `readers <tree> [bat ...]`: RED when a list or bat REACH_* name has no reader in the game code. Readers are the literal env,
  the quoted flag name (loaders build "REACH_" + name.to_upper()), a quoted "REACH_<PREFIX>_" prefix (deslight), or a data row "flag": "<name>".
  tests/ and tools/ are not readers. REACH_BATDRIFT_V70=off turns enforcement off, like check and pair.
- The 11 names are gone from play_env.json, and SURVIVAL_JOIN.bat was rewritten from the list (exactly those 11 lines gone). batenv check join is GREEN.
- docs/v70_architecture.md gate row.
- Red: the e7219965 list gives RED with 11 names (batdead_before_red.txt). The selftest plants a name nobody reads, and it goes red (batdead_selftest.txt).
- Diff: C7_batdead_on_e7219965.diff (4 files). Applies clean on e7219965, also with B10 headclaim.
- PC: SURVIVAL_HOST.bat is in the PC cut. Rewrite it with `batenv.py write host`, then `pair`.

## For the stack thread: PLAY_SAFE v3 has 16 dead lines too
`readers <e7219965+v3 tree> PLAY_SAFE_e7219965_full.bat` -> 16 names nothing reads (PLAY_SAFE_dead_lines_removed.txt). Three of them claim to turn
code off and cannot: DBSLIDE_V68=off, HOVERTRIM_V68=off, TILTSAFE_V68=off. Those flight fixes were folded 12 Dec (on() returns true), so
PLAY_SAFE still runs them. The other 13 are "=on" no-ops. PLAY_SAFE_e7219965_full_batdead.bat = the v3 bat without those 16 lines.
readers is GREEN on it, and playsafe_gate gives the same result as the v3 bat (only the known hitfill_v70).
If PLAY_SAFE must really run without the 3 flight fixes, that's an un-fold (code back behind a switch), a call for Claude1/Costa. Not done here.
