# Lance first-shot stutter: cloud findings (handover to FF3 thread, 15 Dec 02:25Z)
Tree: v7a (11273cdc + REVIEW_STACK_v6v7a). Probe: probe_lf.gd (put at tests/v70lancefix/), run
`godot --headless --fixed-fps 60 --path . --script res://tests/v70lancefix/probe_lf.gd -- --shot [--parts]`
(survival row, buys a Lance via req.request, seats, 5 bursts of 20 frames; logs wall ms per physics frame).
Cloud stand-in: assets/s4g/snd/br_c.wav is missing in the cloud tree; I used a 1.2 s 44.1k stereo stand-in (211 KB, size is a guess).

## Measured (cloud CPU only, no GPU)
- Frame of the first press: 26-32 ms vs parked median 15-18 ms; bursts 2-5 show no spike (worst 17-22 ms, noise).
- Inside Lance guns.tick on round 1: 7.56 ms (later rounds 0.2-0.3 ms):
  - Rounds.of(craft) first use = 5.2-5.4 ms: builds GunRoundsV66 (fps/v66/gunlook/rounds.gd _make: SurfaceTool meshes, 3 NEW ShaderMaterials (fx/puff/solid), 3 MultiMeshes whose instance loops fill the caps, OmniLight lamp).
  - Gun sound first use = 2.0 ms: craftgunsnd.slot_stream("shot") -> approvedsnd.load_any = AudioStreamWAV.load_from_file of s4g br_c.wav at run time (cached after).
  - Runner node 0.01 ms; ray/setup 0.04 ms; vehnet note 0.01 ms.
- Remaining ~2-3 ms of the first frame is outside guns.tick (unsplit).
## Cause (named)
Nothing pre-builds the shared rounds renderer: rounds.gd _ready says "the first frame draws every shader once (behind the loading screen)", but that only holds if Rounds.of() runs at load; for the Lance it first runs on the first shot. On the PC the same frame also compiles the 3 new shaders on first draw (+ first visible lamp) = the big stutter; the cloud can only show the CPU 7.5 ms part. PC frame row needed for the GPU part.
## Suggested fix (not built)
lancewarm: at desert load (desload pump / firstshot stage, or desert_game_node setup) call Rounds.of(game) so its 0.25 s draw-once runs behind the load screen; flash the lamp at energy 0 for a few frames; prefill craftgunsnd slot_stream for every cgs_sounds id. Gauge: first-burst frame-0 guns.tick ms <= later + margin (time guns.tick, the whole-frame wall time is too noisy in cloud); red: switch off = 5+ ms first-round tick.
