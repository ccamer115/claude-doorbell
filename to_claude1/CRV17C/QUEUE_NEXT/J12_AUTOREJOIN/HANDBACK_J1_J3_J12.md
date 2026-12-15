# Refill 20 J1 + J3 + J12 (net hardening), 15 Dec, cloud
Base: 11273cdc + v6 + v7a + ENGOFFCLEAR + ENGOFFPAUSE + G8 + G1 + G2 + CRV05_GEMINI/PAIRS (local tag `pairs`). Apply in this order:
J1_PEERFORGET/J1_peerkey_on_pairs.diff, then J3_LINKREFUSE/J3_linkrefuse_on_J1.diff, then J12_AUTOREJOIN/J12_autorejoin_on_J3.diff. All three switches are
ON. PLAY_SAFE lines are in PLAY_SAFE_11273cdc_v7_refill20.bat (here; this bat also has DEATHSYNC): REACH_PEERKEY_V70=off, REACH_LINKREFUSE_V70=off,
REACH_AUTOREJOIN_V70=off.

## J1 peerkey_v70 (RESCORE fix 1): DONE
- Confirmed: nothing called the forget() in netauth2, hitbudget, inputflood, chatrate or joinhit (session called only NetRed2.forget). Damage budgets and the
  ff3mfix replay record were keyed by the ENet peer id, so a rejoin got a full bank and an empty record.
- On: session._on_peer_disconnected -> PeerKey.forget_peer (the 5 forgets plus smallbudget/blastbudget/replay on the peer id). bid(from) gives a negative
  budget id per machine token (heldtoken HELLO token), else the peer id. Used by hitbudget (world), blast/smallbudget (survnet), vhit/vboom (vehnet),
  joinhit buckets, and the ff3mfix replay record (static seen_by, capped at 128). Tokens are capped at 64; the oldest go first.
- Gauge tests/v70peerkey: 8/8 ON. The red fails PK1-PK4 and PK7: a drained bank refills on rejoin (100 of 100 paid), a replayed claim is accepted, and 4 of 4 link
  states are kept.

## J3 linkrefuse_v70 (RESCORE fix 3): 2 of 3 parts DONE, part 3 NOT BUILT (reason below)
- A wrong-build REFUSE and a "game is full" REFUSE kept the link. Each one held one of the 2 spare ENet slots. A link that never sent HELLO stayed up as long as
  ENet pinged it.
- On: both refusals close the link after the REFUSE (peer_disconnect_later). A link not in the roster 15 s after link-up is closed (sweep in pump; HELLO is
  read in the same pump as the connect event, so a stalled host frame cannot close a joiner that said HELLO).
- Gauge tests/v70linkrefuse: the real session host plus raw ENet clients on 127.0.0.1, 5/5 ON. The red fails LR1-LR3 (the links stay open).
- NOT BUILT, part 3 "bind the picked adapter, not all": lanpick_v70 (CRV-05 risk 1, ON) deliberately listens on every card. A one-card bind is what broke all
  six joins on a PC with a virtual 192.168 card. A one-card bind also breaks 127.0.0.1 joins on the host machine (every pair gauge, and same-PC testing). The
  exposure it guards against is already covered: lanbind's HELLO check refuses non-private addresses and closes the link. Costa call if he wants it anyway.

## J12 autorejoin_v70 (RESCORE fix 11): DONE
- After START, any joiner link drop ended its game ("the host closed the game"), although the host holds the body 30 s for name + token.
- On: the joiner rejoins by itself, up to 4 tries, 2 s apart. A try with no answer after 8 s moves to the next one (not ENet's ~30 s), so 4 tries cover the host's
  30 s hold. There is no failed() while it tries (the "host left" panel stays shut), and the chat corner says "rejoining" / "back in the game". Past the
  tries, the old ending. The host's stop() first sends each joiner REFUSE "the host closed the game" with peer_disconnect_later and services up to 300 ms, so a
  real quit ends joiners at once with no retries. The joiner also reads any packets that came with the drop before it retries.
- Gauge tests/v70autorejoin (2 real sessions in one process): 5/5 ON (AR5: a host that vanishes with no word ends after the tries, 17 s with 2 tries). The red
  fails AR2-AR4.
- Two-process pair tests/v70autorejoinpair/run_pair.sh (hangar rig): the host drops the joiner after START. The joiner rejoins by itself and gets the SAME body
  (net id 2, 0.0 m from where it stood). The off red fails A1-A3.

## Gates (logs/gates): hdr 221, swreg, swdoc, readers, gaugecov 234, u5scan, growscan (after the seen_by cap), deadcode, covmap 254, playsafe 247: all GREEN.
## Regression: tests/v70netpair/run_all.sh is GREEN after J1+J3+J12 (logs/netpair_all3.log).
## PC rows owed
- J12-PC: LAN, 2 machines, in a game: pull the joiner's network cable for 5 s and plug it back in. The joiner is back in its own body within ~10 s and the "host
  left" panel never shows. Then quit the host: the joiner sees "The host left the game" at once.
- J3-PC: an old build joins: it is refused and the host's slot is freed (a 6th friend can still join).
