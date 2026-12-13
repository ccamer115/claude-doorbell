# Backlog A3: held bodies keyed by session token (heldtoken_v70). CRV-02 Astra #6. Fiction: a video game.
Cloud, Godot 4.7.2 Linux headless, 13 Dec 2026. Base main 8d973774 (b0b31650 + main_from_b0b31650.diff + ac57a0e2_to_8d973774.diff). Nothing pushed.
Patch `A3_heldtoken_v70_on_8d973774.diff` applies clean on 8d973774 AND on 8d973774 + every CRV17 patch (3/5/6/8/9, 1+2+12, 10, 11, 13-17; checked with git apply).

## Diagnosis (confirmed, source + gauge)
- world.gd `_on_peer_left` holds a dropped joiner's body grace_s (30 s) in `held[name]`; `_add_remote` gives it to ANY new peer whose roster name equals it.
- session.gd `_unique_name` counts only CONNECTED names as taken, so a held name is free to anyone.
- Result (Astra's case, reproduced by the red below): Alex (machine A) drops at 12 hp, a different machine joins as "Alex" inside 30 s and gets A's body, net id 7 and 12 hp; the real Alex then comes back as "Alex 2" with a fresh body.

## Fix (switch heldtoken_v70, default ON in data/v70/heldtoken.json; env REACH_HELDTOKEN_V70=off wins; reader fps/v70/heldtoken/heldtoken.gd)
- Joiner appends a machine token (16 hex, random once, kept in user://net_token_v70.txt so an early re-join or a game restart keeps it; env REACH_NET_TOKEN overrides for gauges) after the name in HELLO.
- Host reads it only if bytes remain (a HELLO without it = token "", old name rule), keeps it in roster[pid].token. The ROSTER packet still sends names only, so other players never see a token.
- Held body stores the token; `_held_for(pid, name)` (new, the exact predicate `_add_remote` uses) needs name AND token to match.
- `_unique_name` treats a name held for ANOTHER machine as taken, so the impostor becomes "Alex 2" and the real Alex gets "Alex" and his body back.
- OFF = old code exactly (every hook is `if HeldToken.on():`). Wire proto unchanged: an OFF host ignores the trailing token.
- PLAY_SAFE.bat: add `set REACH_HELDTOKEN_V70=off`.

## Gauge tests/v70heldtoken/ri_heldtoken.gd (gauge.txt, measured)
Real session.gd (HELLO parse, _unique_name) + real world.gd (_on_peer_left, _held_for, _add_remote -> _rejoin) on a host with no ENet.
| Row | ON (env unset) | RED env=off |
|---|---|---|
| TOKEN 16 hex, stable, kept in file | PASS | PASS |
| HOLD body held with A's token | PASS | PASS (no token) |
| IMPOSTOR machine B as "Alex" in grace | PASS: named "Alex 2", no body | **FAIL: got net id 7, hp 12** |
| IMPOSTOR2 world.gd check alone, exact name | PASS | PASS (body already stolen) |
| OWNER A back as "Alex" | PASS: net id 7, hp 12 | **FAIL: named "Alex 2", new body** |
| OLDHELLO no-token HELLO parses | PASS | PASS |
ON `HELDTOKEN RESULT PASS` exit 0; OFF `HELDTOKEN RESULT FAIL IMPOSTOR OWNER` exit 1. Same on 8d973774 alone and on the full CRV17 stack.
Stand-ins: a CharacterBody3D for Alex's body and the remotes entry of his first join (the Infantry-building part of _add_remote needs the desert).

## Not run (owed, PC or 2-process pair)
- tests/v67net_core/net_core.gd REJOIN row (same name back = same body, other name = new body) on a real pair. Expected unchanged: both processes on one machine share the token file, and the match also needs the name.
- No timed rows touched; no perf effect expected (one string per HELLO).

## Fold
`git apply A3_heldtoken_v70_on_8d973774.diff` (new: data/v70/heldtoken.json, fps/v70/heldtoken/heldtoken.gd, tests/v70heldtoken/ri_heldtoken.gd; changed: fps/v67/net/session.gd, fps/v67/net/world.gd). Run the gauge ON and with env off.
