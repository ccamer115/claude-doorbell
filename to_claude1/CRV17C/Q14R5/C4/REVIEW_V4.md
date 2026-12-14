# Stack v4 hostile review (C4 / D2), cloud, 14 Dec ~22:40Z
Tree: e7219965 + REVIEW_STACK_v3v4_on_e7219965.diff (sha 20627932 matches SHA256.txt; applies clean; import 0 parse errors).

## Findings
| # | finding | kind | fix (C4_fixes_on_v4.diff, 3 files) |
|---|---|---|---|
| 1 | WITHDRAWN 22:45Z (my tree was built from an earlier copy of the v3 diff; on a fresh e7219965 + d00250ba the v4_on_v3 diff applies clean). Was: REVIEW_STACK_v4_on_v3.diff does NOT apply on e7219965 + the published v3 diff (d00250ba): swreg.json and v70_switches.md hunks fail, and tools/v70/comdrift/comdrift.py is missing. The stack tree had more on top of the published v3. | wrong apply claim | none in code: use the combined v3v4 diff; fix the STACK_ORDER line |
| 2 | riderlos: the reds "fail" at SET-UP. In a rig with no body box, all 3 red arms end "FAIL (0 fail, no body box)" with exit 1, so run.sh red counted them as good reds with 0 rows judged | wrong-reason red | g_riderlos: a set-up stop exits 3 and a watchdog 2; 0/1 only after the rows run |
| 3 | riderlos run.sh red mode: `exit 0` always (copied from the pre-X6 millishield run.sh) | dishonest exit | each red must exit 1; else BLIND and the run fails |
| 4 | docs/v70_switches.md still says "PLAY_SAFE input: PLAY_SAFE_fec5a422_full.bat" (A3 #6 not carried) | comment drift | rewritten with the v4 bat; swdoc check GREEN |
| 5 | Y10 open item CLOSED: the 433/506 RV-MATCH "drawn <null>" bodies were ghost collision bodies with no drawn rock (stand-in kit). v4's drawnbody_v70 skips them: RV-GHOST PASS (433 skipped), RV-MATCH PASS 73/73, ROCKVAR PASS (rc 0). PC row: confirm the real kit skips 0. | was hidden red, now fixed by B1 | none |

## Checked GREEN here
swreg, dupkeys, flagdoc (214), rmflag, exledger (509), covmap (220/0), deadcode, u5scan, hdr (0/186), growscan, testskip (2307 files), sound (66/3/0), gaugecov (200/200), comdrift, warnscan (0 new). An independent check of the 200 swreg gauge/red fields: every gauge path exists and every red env is read somewhere (0 bad).
Gauges run: headclaim GREEN (red bad=2); survadmit red --control=off FAIL on AIRHOLD and RUN (the owner's red confirmed); rockvar/drawnbody PASS. riderlos ON timed out in my rig (watchdog, load), PC/owner row stands.
x6 scan of the 39 tests new in v4: churn/memx3/netfuzz runners are soak/measurement (no PASS claim), riderlos fixed, seatrace = 3 on SKIP (in).
