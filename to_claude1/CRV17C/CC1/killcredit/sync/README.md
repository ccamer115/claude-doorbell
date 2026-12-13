# CRV17C killcredit SYNC: the joiner sees the points its kills earned (add-on, same switch killcredit_v70, DEFAULT OFF). Fiction: a video game.
Cloud, 13 Dec ~20:50Z; refreshed 20:35Z for 6f (op 20 + AFTER_6F variant).
- **Diff:** `killcredit_sync_addon.diff`. Apply it AFTER ../killcredit_v70_on_cut.diff (checked: cut + killcredit + sync applies clean). There is no new switch and no new PLAY_SAFE line; `REACH_KILLCREDIT_V70=off` covers both.

## What it does
- **Host:** survnet `_host_tick` calls `killcredit.host_tick`. Every 0.5 s, each joiner's seat `net:<peer>` EARNED total goes to that joiner when it has changed (new survnet op **OP_EARN 20**, reliable, u32).
- **Joiner:** survnet `_on_packet` op 13 → `killcredit.join_rx` awards the rise since the last total it saw to its own local seat (`ledger.award(local, "kill (host)", rise)`). The points chip and the buy menu already read `ledger.points(local)` and redraw on `ledger.changed`, so **the buy menu layout is untouched**. Only the value it reads moves.
- **Only earnings travel, never the balance.** The joiner's own spends stay on its own book: pad reservations, settles, strikes, shop. So the joiner's number is never above the host's number for the same seat, and V2_c reqpoints never refuses first.
- **OPCLASH (op moved 13 → 20 at 20:25Z):** Step 6f (CRV17C/L8) uses survnet 13 OP_UPLINK and 14 OP_STRIKE, so OP_EARN is **20**. OPCLASH PASS on cut + killcredit + sync (surv ops 13) and on cut + **6f** + killcredit + sync (surv ops 15; logs/opclash_cut_6f_killcredit_sync.txt)..
- **Off:** host_tick and join_rx return at once. No op 13 is sent, and the joiner ignores one.

## Pair gauge (real 2-process pair): `tests/v70killcredit/kcsync_pair.sh <label> <port> REACH_KILLCREDIT_V70=on|off`
- **Setup:** both books start at 0. The host applies 5 kills for the joiner through `killcredit.as_joiner` + `points.on_soldier_death`, which is what world.gd `_host_hit` wraps round a killing claim. The cloud has no soldier art for a real shot.
- **ON: KCSYNC PASS.**
  - Host: net seat earned 500, host's own seat +0.
  - The joiner SEES 500 points 9.6 s later (one OP_EARN).
  - The joiner buys a Coywolf (450): its own reservation passes (points 500 → 50).
  - Host answer: "could not be made", meaning it passed the points check; the cloud has no vehicle art. The reservation was refunded.
- **RED (=off): KCSYNC FAIL.**
  - The host's own seat earned the 500, and the net seat stayed at 0.
  - The joiner still showed 0 after 40 s.
  - Its buy was refused: "Not enough points (Coywolf costs 450, you have 0)".
- Logs: logs/pair_on.txt, logs/pair_red_off.txt.

## Limits
- A rejoin gets a new peer id, so a fresh `net:<peer>` seat on the host (CC1 noted this). The joiner's `_seen` total is per process, so a reconnect in the same process sees the new seat's total as a rise from its last total. Its first message after a rejoin awards only the part above what it had already seen. Fine while each seat starts at 0 earned; a PC row should check a rejoin.
- The sync rides survnet, so it runs wherever LAN buys run (lanveh already needs survnet live).
- A real-kill row (2 joiners, real soldiers) is owed on the PC/laptop, as for the killcredit base diff.

## With Step 6f (L8): use ../killcredit_with_sync_AFTER_6F.diff instead
6f-3 changes the killer id of a joiner's claim from -1000 to -2000 - net id. points.gd `on_soldier_death` only pays -1000, so **once 6f lands, joiner kills pay nobody** (no longer the host either). The v64 score works the same way.
- `../killcredit_with_sync_AFTER_6F.diff` is on cut + 6f_on_v3_main895bbfae.diff. It holds the base diff, this sync and that fix, as ONE diff:
  - world.gd wraps 6f's own claim line;
  - points.gd and score.gd also pay a killer id <= -2000 **only while killcredit has set a net: seat**, so with the switch off 6f behaves exactly as 6f alone.
- Gauge on that tree:
  - unit ON: PASS, including the new **K6F** arm (3 joiners' kills with their 6f ids pay their seats; the same id with no seat pays nobody);
  - red: FAIL, 4 bad;
  - pair ON: KCSYNC PASS (the joiner saw 500 after 10.1 s, and its buy reserved);
  - pair red: FAIL.
  
  Logs: ../logs/gauge_*_AFTER_6F.txt, logs/pair_*_AFTER_6F.txt.
