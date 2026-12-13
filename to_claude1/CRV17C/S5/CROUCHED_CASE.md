# S5 side note: the "crouched" bool(null) in net/world.gd (Claude2, cloud, 13 Dec 2026 ~19:20Z). Fiction: a video game.
Tree: 8d973774 + I5 v3 + main 895bbfae. The PC's diff-03 does not touch this line.

## The line
`fps/v67/net/world.gd:717` (it was line 707 in the H1 tree, before main), in `_rec_player(p: CharacterBody3D, hp)`:
`var f := C.F_ALIVE | (C.F_CROUCH if bool(p.get("crouched")) else 0) | (0 if p.is_on_floor() else C.F_AIRBORNE)`
If `p` has no `crouched` property, `p.get("crouched")` is null and `bool(null)` raises "Invalid call. Nonexistent 'bool' constructor."

## Trigger: which p lacks "crouched", and when
- `_rec_player` is called by `_capture()` (lines 657-664) on every host snapshot for three kinds of body:
  - `game.player` (the host's own player),
  - each joiner's host body (`remotes[pid].body`),
  - each held (dropped, in grace) body.
- **In the shipped game, all three are Infantry.** `crouched` is declared in fps/actors/infantry/controller.gd:7.
  - The net layer attaches only from `fps/systems/demo.gd` (boot.gd header), whose player is `Infantry.new()` (demo.gd:108).
  - Joiner bodies are `Infantry.new()` (world.gd `_add_remote`, ~line 387). Held bodies are those same bodies.
- **Where it does fire: test harnesses that stand a plain `CharacterBody3D` in as the player or the remote body**, with net on:
  - tests/v70frozenfix/frozenfix.gd:28/:59,
  - the heli2once gauge.
  - H1's cloud logs show it 15-30 times per run at world.gd:707.
- Other non-Infantry players exist but never reach the net layer: desert_host.gd `NoPlayer` (gauges and benches), desert_map.gd, board.gd and ground_v58.gd plain bodies.
- So in the game it fires only if a future change gives `game.player` or a remote body a non-Infantry script (for example a possession that swaps `game.player` to a vehicle). Nothing in this tree does that. (`game.player =` appears only in board/kerel/garrison scenes, which have no net.)

## Effect on host and player
- **Today in the game: none.** No player sees it, and it does not reach the host log in a real LAN run.
- **In the test logs:** one SCRIPT ERROR plus a backtrace per body per host snapshot. That is log noise that can hide real errors (O4's log scan has to know it).
- **If it ever fired in a game:**
  - `_rec_player` would abort and return null for that body, so `w[id]` would be null in the snapshot.
  - The record for that body would not be built, and the next packing step would error too.
  - The joiner would stop seeing that body move: it freezes where it last was, every snapshot, for as long as the condition lasts.

## One-line fix
`var f := C.F_ALIVE | (C.F_CROUCH if p.get("crouched") == true else 0) | (0 if p.is_on_floor() else C.F_AIRBORNE)`
The answer is the same for Infantry, and there is no error for a body without the property. The same pattern is already used for `landed` in S5's craftgate diff. Not packed as a switch diff, because the game never takes this path. It can ride with any test-hygiene change.
