# CRV17C M3 (MONDAY, not for the 13 Dec cut): lifecount_v70, a joiner killed from full hp now dies on its own screen (the J10 fix, option A)
Claude2, cloud, 13 Dec 2026 ~18:33Z. Fiction: a video game. Source and gauge only, no binaries.

## Apply
On 8d973774 + main 895bbfae diff + I5 v3 + `CRV17C/J10/J10_fullkill_repro_gauge_on_v3.diff`, then `M3_lifecount_v70_MONDAY_on_v3_main895_J10.diff`. All four were checked with git apply, clean, in that order. 5 files: data/v70/lifecount.json (ON), fps/v70/lifecount/lifecount.gd (reader), fps/v67/net/world.gd (+17/-6), and the J10 gauge, which gains its red and the mixed-build modes.
PLAY_SAFE.bat line: `set "REACH_LIFECOUNT_V70=off"`.

## What it does
- **Host:** each joiner's player record carries flag bit 7 ("counter present") plus that joiner's death count mod 8 in bits 4-6. Bits 0-3 stay the alive/crouch/trigger/airborne bits, which every reader takes by mask.
- **Joiner:** a changed counter means the host killed it, so its own game dies the same death, from any hp. While the counter is present, "hp back to full" is a heal, not a death. The old hp guess still runs when no counter comes (an old host, or the switch off).
- **Net cost:** 0 bytes in steady state. +1 byte per death per client (the flags field is sent only when it changes, delta'd against the acked snapshot, so a lost packet is re-sent until acked). No new message type, so opclash is unchanged.
- **OFF (either side) = the old path.** Off on the host gives bits = 0, so the record is byte-identical to before. Off on the joiner makes the reader return -1, so the old hp guess runs unchanged.
- The joiner's relink resets the counter baseline (a rejoin starts a fresh count).

## Checks (logs/runs.txt)
| run | result |
|---|---|
| J10 gauge, ON | **PASS**: TWOSNAP, FULLONE and SPLITONE each die once |
| red `REACH_LIFECOUNT_V70=off` | **FAIL** FULLONE, SPLITONE (0 deaths, dragged 750.8 m): exactly J10's bug |
| old host + new joiner (LC_HOST=off) | TWOSNAP OK. The full-hp rows still miss, as today, so nothing is worse |
| new host + old joiner (LC_JOIN=off) | TWOSNAP OK, as today |
| B2 respawnsync gauge with M3 ON | PASS (LOCAL and HOSTKILL, snaps 0/2 as before) |
Parse: lifecount.gd, world.gd and the gauge pass --check-only after --import.

## Limits / notes
- The death goes through the game's own vitals.damage, like the old path, so a joiner seated in a vehicle at the moment of the kill (vitals ignores damage unless on foot) is still not killed on its screen. That is unchanged from today, and it is a separate item if wanted.
- The counter wraps at 8. More than 7 host-side deaths of one joiner between two acked snapshots cannot happen in play (the respawn alone takes seconds).
- Not measured on the PC or the laptop. Monday rows: the J10 gauge pair on the laptop joiner, and a short LAN match check that a death on the joiner's screen matches the host's kill feed.
