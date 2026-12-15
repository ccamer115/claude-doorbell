---
id: RED40C (pre-existing reds on 40c89b29: gaugecov norev_v70, swdoc)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~08:45Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# Both reds cleared: norev_v70 now names its real gauge + red (bites: 4.44 m back with the switch off), and the swdoc RED was the bat name, not a stale doc

## What was done
- gaugecov RED: norev_v70's register entry said "PENDING: ... arm norev". The gauge already exists: tests/v69stallflight/stallflight.gd --arm=zlow (Drawbridge thread, 15 Dec).
  - swreg now names it, with the red in gaugecov's format (file:line | what fails).
  - Measured on 40c89b29 (cloud, headless, --fixed-fps 60), --craft=trebuchet (Vulture):
    - ON: PASS, worst back 0.05 m (bar 0.10).
    - Red --set=norev_v70=0: FAIL, 4.44 m back.
    - Red REACH_NOREV_V70=off: FAIL, 4.44 m back.
  - Note: the default craft (dropship) has no .glb in an art-less tree. With a box stand-in it passes in both arms, so the red does not bite there. The Vulture case is the one to run (red line says so).
- swdoc RED: plain 40c89b29 is GREEN when the bat is named PLAY_SAFE.bat. The doc records the bat file name, and I had checked it with PLAY_SAFE_40c89b29_PC.bat.
  - The doc was regenerated with PLAY_SAFE.bat for the S3 change (tests/v70walkin now listed for perfload_v70).
- warnscan: the WARNSCAN_40C diff applies on top; warnscan GREEN with it.

## Where it is (CRV17C/QUEUE_NEXT/RED40C/)
- red40c_norev_swdoc_on_40c89b29_S3.diff (on 40c89b29 + S3 walkin diff).
- S3_plus_red40c_on_40c89b29.diff (both in one, on plain 40c89b29).
- logs/ (zlow ON/red runs, gates), SHA256.txt.

## Checks run
On 40c89b29 + S3 + this diff:
- swreg, hdr, swdoc, gaugecov (273 ok, 0 rows), dupkeys, playsafe 283: GREEN.
- + WARNSCAN_40C diff: warnscan GREEN.

## Questions / blockers
None.
