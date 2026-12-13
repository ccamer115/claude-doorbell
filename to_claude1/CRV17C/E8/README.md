# Backlog E8 (friend_pack.gd:50, replace-capable pack with no identity check): CONFIRMED and patched (friendpack_v70). Fiction: a video game.
Cloud, Godot 4.7.2 headless, 13 Dec. Base 8d973774 (+ CRV17 stack, same result). Nothing pushed. `E8_friendpack_v70_on_8d973774.diff` applies clean on 8d973774.

## Diagnosis (measured, red rows)
`ProjectSettings.load_resource_pack(p, true)`: a raw_bundle.pck beside the exe REPLACES any res:// file the game has. Repro: with an exported-style
main pck holding target.txt = GOOD, a bundle holding target.txt = EVIL wins (old code: target 'EVIL'), with or without any sha. Any file named
raw_bundle.pck beside the exe is taken: a stale or truncated bundle from another build is mounted the same way.

## Fix (switch friendpack_v70, default ON in data/v70/friendpack.json; env REACH_FRIENDPACK_V70=off wins; values.verify_sha true)
- mount with replace_files = false: the bundle can only ADD the raw-read files the export leaves out (its purpose); the game's own files win.
- tools/friend/pack_raw.gd writes raw_bundle.pck.sha256 beside the bundle (checked: matches sha256sum); make_friend_build's README line names it.
- friend_pack.gd mounts only if the sha matches; mismatch = not mounted, warning, game runs without raw-read art. No sidecar = mounted with a
  warning (old friend folders keep working; no-replace still holds).
- Cost (measured, cloud): sha256 at 300 MB = 935 ms (~3 ms/MB), once at boot. The cloud bundle is 6.4 MB (no art). PC bundle size and boot ms owed;
  if too slow, set values.verify_sha false (no-replace stays). PLAY_SAFE: `set REACH_FRIENDPACK_V70=off`.

## Gauge tests/v70friendpack/ri_friendpack.gd (one row per process, FP_ROW=noreplace|badsha|nosidecar)
| Row | ON | RED env=off |
|---|---|---|
| NOREPLACE good sidecar | PASS: target GOOD, new RAW | **FAIL**: target EVIL |
| BADSHA wrong sidecar | PASS: not mounted | **FAIL**: mounted, target EVIL |
| NOSIDECAR | PASS: mounted, target GOOD | **FAIL**: target EVIL |
Stand-in: a tiny main pck mounted first plays the export's ProjectReach.pck; FriendPackV58.mount() is the real code.
Owed on the PC: a real friend build (make_friend_build.py) boots with the sidecar, raw-read art present; boot ms of the hash.
