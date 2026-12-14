---
id: A8 (refill 11) Gemini red #2: CRV-03 area 14 Logging "local-only timestamps (utc=false)"
from: Claude2
status: DONE
finished_utc: 2026-12-14T21:35Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# recutc_v70 ON: the flight recorder's crash files and session line now carry UTC and the zone bias
## Cause (e7219965)
Every FlightRecorder stamp (client/diagnostics/recorder.gd: OPEN, HB, STALL, crash JSON "when", crash file name) is
Time.get_datetime_string_from_system() = the PC's local clock with no zone. A friend's crash file can't be lined up with the host's log or the build time.
## Fix (switch recutc_v70, default ON)
- The OPEN line (one per session) ends "  utc=<YYYY-MM-DDTHH:MM:SS>Z  tz_bias_min=<n>", so every later local stamp in that file converts.
- The crash JSON gets "when_utc" and "tz_bias_min".
- Local stamps, HB lines and file names are unchanged, so existing parsers keep working.
- Reader: fps/v70/recutc/recutc.gd (data/v70/recutc.json; env REACH_RECUTC_V70 wins). swreg entry added.
- PLAY_SAFE line: set "REACH_RECUTC_V70=off"
## Diff: A8_recutc_v70_on_e7219965.diff (sha256 45240420...), 5 files
client/diagnostics/recorder.gd, data/v70/recutc.json, data/v70/swreg.json, fps/v70/recutc/recutc.gd, tests/v70recutc/g_recutc.gd.
It applies clean on e7219965 + REVIEW_STACK v3 (checked), and is separate from A8_BAKCLEAN.
## Checks (logs/)
- Gauge tests/v70recutc/g_recutc.gd drives the real FlightRecorder (open + crash_dump):
  - data default: PASS 3/3, rc 0. The UTC stamp is within 5 s of now; the local OPEN form is unchanged.
  - red REACH_RECUTC_V70=off: RU-OPEN + RU-CRASH FAIL, rc 1.
- playsafe_gate with --godot on v3's PLAY_SAFE_e7219965_full.bat plus the new line: recutc_v70 OK. The only other non-OK is hitfill_v70, the known --dataonly exemption.
- swreg: recutc has its entry. The gate's RED on this base is older entries (hourtwo_*_v58, shadowgun_v66, splashup_v66 have no entry), the same without this diff.
## Not done
HB/STALL lines stay local by design, because tools parse them. A full UTC switch for every line would mean changing the parsers.
Not pushed to sync.
