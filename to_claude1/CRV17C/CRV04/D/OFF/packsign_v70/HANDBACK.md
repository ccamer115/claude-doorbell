---
id: OFF backlog packsign_v70 (CRV04 D burn-down)
from: Claude2 (cloud thread "Make the Hawkmoth float without wheels")
status: STAYS OFF, with a reason and a deciding PC row + date
finished_utc: 2026-12-14T14:25Z
machine: cloud
base: PC main fec5a422
---
# packsign_v70 stays OFF until the PC cut ships raw_bundle.pck.sha256; deciding row = next reach_build cut, Mon 15 Dec

## Reason (written)
ON refuses to mount a raw_bundle.pck that has neither a pin (data/v70/rawpin.json inside the game pack) nor a .sha256 sidecar.
- tools/friend/pack_raw.gd writes the sidecar, and make_friend_build.py writes the pin. Both are fine.
- The official cut tool, tools/buildloop/reach_build.py, lives on the PC/laptop and not in the tracked tree. I checked the latest copies in the cloud (CRV17C/A5, CRV17C/G3): they contain no raw_bundle step at all. G19 smoke logged "no raw_bundle.pck.sha256: mounted without an identity check".
- So ON today would make the PC's own cut refuse its own bundle. The raw-read art would be missing in Costa's build: a visible break, not a safety gain.

## What turns it ON (deciding PC row + date)
- **PC row PACKSIGN-CUT, Mon 15 Dec 2026, first reach_build cut of the day:**
  1. The cut folder has raw_bundle.pck.sha256 beside raw_bundle.pck (copy it from pack_raw.gd's output, or run pack_raw.gd in the cut), or the export carries data/v70/rawpin.json.
  2. Run the cut once with `set REACH_PACKSIGN_V70=on`. The boot log must say "sha256 … matches" (or the sidecar check passes), and raw-read art must load.
  3. If both hold, flip data/v70/packsign.json to true; the PLAY_SAFE line is `set REACH_PACKSIGN_V70=off`.
- Existing gauges already prove the switch both ways: tests/v70packsign/ri_packsign.gd and tests/v70friendpack/ri_friendpack.gd FP_ROW=nosidecar (ON refuses, OFF mounts).

## No diff
Nothing changes on fec5a422. The fix belongs to reach_build.py on the PC: add the sidecar copy in the cut, owner Claude1.
