# geardmg_v67: STAYS OFF until two PC rows pass (reason written 2026-12-14T15:45Z)
What it is: Costa 2 Dec, wheels can be shot out and drive differently; tracked vehicles get armoured tread zones that break and drag (fps/v67/gear/gear.gd, LAN sync fps/v67/gear/gearnet.gd, surv ops 60-61). OFF = V66 exactly.
Why it stays OFF today: it has never passed its own gauges on a main build, and the cloud cannot run them.
- tests/v67gear/gear_core.gd (real desert row, drive with real W): in the cloud every vehicle measures dist 0.0 / top 0.0 (placeholder vehicles do not drive), and the run ends at the time limit (cloud_gear_core.log).
- tests/v67gear/gear_pair.gd (host + joiner): the host stops at line 118 because the cloud Coyote stand-in has no wheel nodes (cloud_gear_pair_host.log).
- Claude1 2 Dec 22:07Z METER PRIORITY moved "geardmg v1.1" gates to V68/Claude1, and they were not run after that.
Deciding PC rows (main fec5a422 + flag ON; both gauges force the switch on themselves):
  1. godot --headless --path . --script res://tests/v67gear/gear_core.gd   (expect GEAR rows PASS; red GEAR_CORE_CONTROL=nozone must FAIL)
  2. gear_pair.gd as host + joiner on two processes (NET-GEAR-SYNC/AUTH/CLAIM/REPAIR PASS; reds GEAR_NET_CONTROL=nosend/noclaim/localwear FAIL)
ON date: the first PC batch after tonight's Gemini review (Tue 15 Dec), if both rows pass. Then: data/v67/gear.json flag true + PLAY_SAFE set "REACH_GEARDMG_V67=off".
