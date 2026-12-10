# FIRETIME_V68: is the tank barrel sound late? (10 Dec 2026, Costa playing V68_2)
Fiction: a video game. Costa: "the tank shot is a little delayed; the sound from when it exits the barrel should match when it actually exits."

## What the cloud shows (headless, V68 fold2 + firesnd + farshell, results-2026-12-10/)
- Game code: the barrel sounds (the vehicle report and the package's fire.tres) start on the SAME physics tick as the shell launch and the package's muzzle flash, for the Scorpion, Grizzly and Wraith. No timer, offset or delay anywhere in the path (vehicle_v58 _fire/_launch_shell, vfx2 glue/host tank_shot, package release/play_cue).
- Sound files: package fire.tres reaches full level 11 ms in (Scorpion/Grizzly), Wraith cues 0.5-19 ms. No silent lead-in.
- Grizzly: its second barrel fires 125 ms after the first by design (package pair_delay / twin salvo). Not a lag.
- Left: the audio path between play() and the speaker (Godot's mix buffer and the Windows driver). The cloud has no sound device (Dummy driver), so it cannot measure that.

## PC rows (windowed: headless Godot forces the Dummy audio driver). No patch needed: copy files/ into the V68_2 tree.
probe: res://tests/v68firetime/probe_firetime.gd, PLAY.bat REACH_* env (as V68_2), watchdog 7 min, final line "FTPROBE: DONE" (informational).
| Row | Command extra | Read |
|---|---|---|
| ft_pc_default | (none) | FTPROBE audio line (driver, output latency) + per shot: LAUNCH "time to next mix", HEARD "chunk read X ms after launch, sample N of M" |
| ft_pc_lat10 | `--audio-output-latency 10` | same; does a smaller buffer cut it |
Report per shot: time to next mix + (HEARD position) + driver output latency = ms from the shell leaving the barrel to the sound leaving the PC.
Rule of thumb: under ~30 ms total is inaudible; 60 ms+ is the lag Costa hears, and the fix is the audio buffer (project setting audio/driver/output_latency, or the PLAY bat flag), built behind a switch once these numbers are in.
Also ask Costa: speakers or a wireless (Bluetooth) headset? A Bluetooth headset adds 100-200 ms that no game setting can remove.

## Update 10 Dec 12:40Z: PC numbers in, fix built (switch firetime_v68, OFF)
PC (windowed WASAPI): shell exit to sound out 49-64 ms; --audio-output-latency 10 changes nothing (driver already at 10 ms). The game starts the sound on the shell's tick, so the rest is the Windows/Godot mix cycle, which game code can't shorten.
The one in-game lever: the tank packages' boom has a quiet lead-in (fire.tres punches 11.1 ms in, far.tres 18.5 ms in; the MAC report and the Wraith cues have none). FIRETIME ON: your own Scorpion/Grizzly package boom starts 10 ms (fire) / 17 ms (far) in, so the punch lands about 10-17 ms sooner.
Apply (after firesnd; farshell optional): `python tools\patch_firetime_v68.py "<root>" --check` then `--apply` (`--revert` undoes). tree/ = fold2 + firesnd + farshell + firetime.
Gate: probe_firetime with FT_GATE=1. Arm REACH_FIRETIME_V68=on -> FTPROBE: PASS (FT-<id>-LEAD: boom starts >= 9 ms in). Red =off -> FAIL. Cloud 10 Dec: arm PASS (12.6 ms+), red FAIL (2.7 ms).
PC rows: ft_gate_on, ft_gate_off_red (headless OK), then ft_pc_default windowed with REACH_FIRETIME_V68=on to read the new total.
