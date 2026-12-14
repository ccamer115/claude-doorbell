# U3 net authority audit: every packet handler on fec5a422 + REVIEW_STACK (Claude2 cloud, 14 Dec 2026). Fiction: a video game.
Base tree: PC main fec5a422 (cloud rebuild) + REVIEW_STACK_on_fec5a422.diff (sha 50280536). Line numbers are on that tree, before U3.
Scope: every ENet packet type the game reads (session 1-8, world 20-27/38/40/41/45/47/48, vehnet 28-36/44/46, survnet 37 + 16 sub-ops, gearnet 60/61).
Wire facts that hold for all rows: every read goes through SafeBuf (R2E fuzz + R3_7: no crash, no unguarded read). The joiner only talks to the host
(ENet client), so joiner-side handlers can only be forged by a host. "from" on the host is ENet's own peer id: a joiner cannot claim another peer id.

Legend: S = sender checked (peer is who it must be), O = ownership/seat checked, R = rate limited, V = values/ranges checked.
Verdict: OK = no gap found; FIXED U3 = fixed here (switch); FIX EXISTS = fixed in another diff that is NOT in the stack; NOTE = gap kept, reason given.

## Host side (joiner -> host): the authority surface
| # | type | handler | who may send | S | O | R | V | spoof / cheat class | verdict |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 T_HELLO | session.gd:417 | any link | proto | - | **no** | name 24 ch, token 64 | each HELLO resends 20 chat lines + roster to everyone (amplifier); renamelock keeps the name | **FIXED U3 hellorate_v70** |
| 2 | 4 T_CHAT_UP | session.gd:507 | roster | yes | - | chatrate_v70 | 200 ch | none left | OK |
| 3 | 8 T_CHAT_SEEN | session.gd:549 | roster | host role | - | - | seq lookup only | stats only | OK |
| 4 | >=20 (all world types) | session.gd:410 _dispatch | roster only | **no** | - | - | - | a link that was REFUSED (wrong proto, full) or never said HELLO stays connected and every listener reads its packets: T_ORDER, OP_STRIKE (no remotes check), T_VIEW reach the game | **FIXED U3 rosteronly_v70** |
| 5 | 25 T_HELLO_WORLD | world.gd:855 | roster | roster | - | - | - | none | OK |
| 6 | 41 T_INPUT | world.gd:862 | the link's own body | remotes | own body | inputflood + (cmdbudget: A) | mx/my i8, yaw u16; **pitch +-3.27 rad unclamped** (eye limit 1.35) | the host copy's eye turns past straight up; catch-up speed hack (4x) = CRV04 A cmdbudget | **FIXED U3 inputclamp_v70**; cmdbudget = FIX EXISTS (A) |
| 7 | 22 T_ORDER | world.gd:893 -> _apply_order | roster | **no** (fixed by #4) | **no** (any squad) | **no** | at finite; strings 256 | order flood: 100s of give() a tick re-path every squad (host CPU); any joiner may order any squad incl. the host's | **FIXED U3 orderrate_v70**; squad ownership = NOTE 1 |
| 8 | 27 T_HIT | world.gd:901 -> _host_hit | remotes | yes | own body pos | 24/s + hitbudget | dmg cap, range, LOS, positions at host time, ff3mfix replay | none left | OK |
| 9 | 45 T_RESPAWN | respawnsync.gd:91 | remotes | yes | **no death check** | **no** | pos within 30 m of base, finite | respawn at will = full heal + teleport home; NaN yaw | **FIX EXISTS: CRV04 A respawnauth_v70 (not in stack)** |
| 10 | 48 T_SNAPACK | snapchunk.gd:146 | remotes | yes | own stream | - | seq only | a forged ack only hurts the sender's own deltas | OK |
| 11 | 24 T_VIEW | world.gd:908 | remotes | **no** | - | **no** | 64 rows | telemetry; each row walks the history x DELAYS (host CPU) | **FIXED U3 viewcap_v70** |
| 12 | 30 T_VSEAT | vehnet.gd:518 | remotes | yes | seat free, reach 12 m, not busy, wreck, seatconfirm | - | at finite; exit point within 15 m | none left | OK |
| 13 | 30 T_VSEAT op 3 (role) | seatrole.gd:71 | the seated peer | yes | own seat | - | role in ROLES | none | OK |
| 14 | 30 T_VSEAT kind 1 (gun chair) | survnet.gd:675/701 | remotes | yes | chair free, reach 6 m | - | - | none | OK |
| 15 | 32 T_VDRIVE | vehnet.gd:907 | the driver | yes | drive[i].peer | seq | speed, jump, drivewall, drivepace, crash state | none left | OK |
| 16 | 46 T_VSTATE req | vehnet.gd:887 | the driver | yes | drive[i].peer | - | kind | none | OK |
| 17 | 36 T_VVIEW | vehnet.gd:977 | remotes | **no** | - | **no** | **255 rows** | telemetry; host CPU per row | **FIXED U3 viewcap_v70** |
| 18 | 35 T_VHIT | vehnet.gd:1497 | remotes | yes | - | 30/s | 200 raw cap, finite, point <=12 m, body within 600 m | **30 x 200 = 6,000 raw/s on any vehicle in reach, no LOS, no damage budget** (soldier T_HIT and craft OP_AIRHIT have budgets) | **FIXED U3 vhitbudget_v70** |
| 19 | 33 T_VBOOM | vehnet.gd:1525 | remotes | yes | - | 8/s | radius <=15, dmg <=600, class list, body within 600 m | **8 x 600-dmg 15 m bursts a second anywhere within 600 m: every vehicle, craft and fort turret in them** | **FIXED U3 vboombudget_v70** |
| 20 | 44 T_VFIRE | vehnet.gd:1344 | the driver / door gunner | yes | drive or gun rider | seq dedup only | finite, kind | **host relays each to every joiner** (amplifier); origin anywhere (draws shots from nowhere) | **FIXED U3 vfirecheck_v70** |
| 21 | 37 OP_AIM | survnet.gd:926 | the chair's sitter | yes | gun_seat | - | finite, pitch clamped | none | OK |
| 22 | 37 OP_SHOT | survnet.gd:1106 | the chair's sitter | yes | gun_seat | rate_hz x 1.5 + 2 | muzzle 15 m, speed | none (relayed, but rate-limited) | OK |
| 23 | 37 OP_CLAIM | survnet.gd:1159 | the chair's sitter | yes | gun_seat | yes | range, craft history, class vs gun | none | OK |
| 24 | 37 OP_AIRHIT | survnet.gd:1246 | remotes | yes | airclaim (seat class), collision = pilot only | salvo/E2 rates | class caps, budgets (small/blast) | none left | OK |
| 25 | 37 OP_STRIKE | survnet.gd:1231 -> strike node.gd:344 | remotes | **no** (fixed by #4) | - | cooldown per kind | type known, uplink, finite | **free strikes: the host never charges the joiner's seat** (500 per missile, 2,000 per lance; only the joiner's own copy pays, which a modified joiner skips) | **FIXED U3 strikepay_v70** |
| 26 | 22 T_ORDER "REQBUY#" | lanveh.gd:269 | roster | yes | seat net:<peer> pays | id order | item id | none | OK |
| 27 | 22 T_ORDER "VDRIVE#/VDISMOUNT#/VBOARD#" | lanveh.gd:280 | roster | yes | **any vehicle** | (orderrate) | index range | a joiner can dismount the AI crew of any vehicle, or send it anywhere (coop tac-map) | NOTE 1 |
| 28 | 61 T_GEAR_HIT | gearnet.gd:173 | **nobody** (GearNet.claim has no caller in the tree) | yes | - | 20/s | 200 raw, point 12 m, 600 m | a forged-only door: 4,000 raw/s on any listed vehicle, outside every budget | **FIXED U3 geardead_v70** |
| 29 | 26/38 T_SHOT(S) from a joiner | world.gd host match | - | dropped (host branch has no case) | | | | none | OK |
| 30 | link-level | CRV04 A lanbind_v70 / opseq_v70 | - | | | | | server binds every card; OP_STATE replays | FIX EXISTS (A) |

## Joiner side (host -> joiner): read for completeness
Only the host can send these (ENet client). ctlrole_v70 refuses WELCOME/REFUSE/ROSTER from a non-host; T_START checks from == 1.
| type | handler | checks | verdict |
|---|---|---|---|
| 2 WELCOME, 7 REFUSE, 3 ROSTER, 5 CHAT, 6 START | session.gd:460-560 | ctlrole, SafeBuf, roster <= 64 | OK |
| 20 SPAWN, 21 DESPAWN, 40 SNAP, 47 SNAPPART, 26 SHOT, 38 SHOTS, 23 ORDER_ACK | world.gd:951-1000 | SafeBuf, codec "__broken" | OK |
| 28 VMAP, 29 VSNAP, 31 VSEAT_ACK, 34 VHULL, 46 VSTATE, 44 VFIRE | vehnet.gd | map_ok, from != 1 refused for VFIRE | OK |
| 37 OP_STATE/END/WARN/BOMB/GUNS/SHOT/AUTOGUNS/UPLINK/AUTOSHOT/EARN/KILLFEED/REQSPAWN | survnet.gd:943-982 | SafeBuf; OP_STATE replay = CRV04 A opseq | OK / FIX EXISTS (A) |
| 60 T_GEAR | gearnet.gd:159 | SafeBuf | OK |

## Counts
30 host-side rows. 10 gaps fixed here (U3), 4 more already fixed by CRV04 A (respawnauth, cmdbudget, lanbind, opseq), which is NOT in fec5a422
nor in REVIEW_STACK (checked: no respawnauth/cmdbudget/opseq/lanbind file or reader in the stacked tree; the A diff 672a7742 still applies clean on it).
14 OK. 2 NOTE (one design question).

## NOTE 1 (design question, not fixed): squad and vehicle orders have no owner
Any joiner's T_ORDER may command any squad (including the host's own) and any AI-crewed vehicle (VDRIVE/VDISMOUNT/VBOARD). The game has no
squad-to-player owner on the wire today, so a fix needs a ruling (shared coop squads vs one owner each). Flood is bounded now (orderrate_v70).
