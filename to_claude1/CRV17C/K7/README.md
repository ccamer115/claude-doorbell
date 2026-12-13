# CRV17C K7: second-eyes review of five risky patches (cloud, 13 Dec 2026, delivered ~18:15Z)

Read on 8d973774 + I5 v3 (61f92b37); E2 also read against main 895bbfae's shellair.gd. Code read only, no patch (nothing found is a must-fix before the cut).
E1 drivewall was written by this same thread, so its section is a re-read, not an independent review: ask another thread for a fresh read if it matters.

## Verdict per patch
| patch | verdict | must fix before cut? |
|---|---|---|
| F6 sweepfast | sound as used today; 2 conditions it silently depends on | no |
| E2 airhit | works for honest joiners; it RAISES the worst case for a lying one, and heavy rate may bite a future 12-rocket salvo | no (LAN friends), decide later |
| A3 heldtoken | nothing found; one limit (one token per machine) | no |
| B2 respawnsync | sound; one reorder case gives one snap-back under packet loss; T_RESPAWN is unchecked (self-heal) | no |
| E1 drivewall (own) | sound; one data question to check on the PC | no |

## F6 crv17c_f6_sweepfast (fps/actors/dropship/controller.gd rotate_local_safe, lines ~582-589)
1. The "start and end open => every pose between open" argument holds only because cp66_clear goes to FCTL67.open_air (bombardlag_v67 ON): the hull box grown by margin_m 4 m and tested as a volume. With REACH_BOMBARDLAG_V67=off, cp66_clear is the old two rays (down + along velocity) from the hull centre: two clear end rays say nothing about the poses between. Today every bat sets bombardlag ON (PLAY_SAFE too), so this is latent. Hardening (1 line): add `and FCTL67.lag_on()` to the shortcut's condition.
2. The bound also needs margin_m to cover the in-between hull. For a turn of 15 deg about the craft origin, a hull point at radius rho moves at most 2*rho*sin(3.75 deg) = 0.13*rho from the nearer end pose: 2.1 m for a 16 m radius (Bombard/Drawbridge size), under the 4 m margin. If someone lowers bombardlag margin_m below about 2.5 m, the shortcut is no longer provably the same answer. Note it beside margin_m in the data doc, or tie steps<=60 to margin_m.
3. The two paths are identical only if writing and reading back global_transform is exact. The off path re-reads global_transform every step, but the shortcut composes in a local variable. That is exact under an identity parent (the game root, as now); under a moved parent the results can differ by float rounding. The gauge shows 0 difference today.
4. Fine: the off path's crawl exception (crash_state=="crawl") can't be skipped, since the shortcut needs an open-air start; rotation_blocked semantics are unchanged.

## E2 crv17c_e2_airhit (fps/v68/survnet/survnet.gd _host_airhit ~1244-1258, airhit_cap ~1265, hull_reach ~1285)
1. `cls` comes from the joiner's packet and is not checked against the weapon it holds. A lying joiner that labels every claim "heavy" gets cap 1170 with SHELLAIR on (260 x 4.5), 5.85x the old 200. Worst case per second: old 30 x 200 = 6,000; new 8 heavy x 1170 + 22 medium x 200 = 13,760 (blast and missile have their own 8/s buckets on top). So the honest-joiner fix (Bull 720 now lands) also more than doubles what a modified client can do. Cheap guard if wanted: heavy only when the joiner is seated in a vehicle with a shell gun (vehnet riders/drive table), else cap at small.
2. The heavy, blast and missile rates are three separate 8/s buckets ("airhit_heavy", "airhit_blast", "airhit_missile"); one shared bucket was probably meant.
3. The salvo_12 profile (data/v66/gunlook.json: 12 tubes, 0.11 s) fires about 9 rockets a second, and every craft caught in a burst makes one claim. Once salvo_12 is bound to a vehicle a joiner drives (gunlook bind.salvo is empty today), 8/s heavy would refuse 1-4 rockets of each full salvo. Set airhit_rate_heavy >= 12 before binding it.
4. hull_reach only runs in _host_claim (base-gun claims). With survnet_noguns_v70 ON (default), _guns() returns null, so every base-gun claim is refused "no such gun" first: the hull_reach change is dead code today. No harm, but its gauge row tests a path the game doesn't reach.
5. No double multiplier: shellair applies craft_heavy_x before AirDmg.damage (vehdmg shell_hit/splash), claim_air sends that raw, and the host's AirDmg.damage does not multiply again.
6. "medium" claims use the default 200 cap (the match has no medium row). That is the same as before, just not written down.

## A3 heldtoken_v70 (fps/v70/heldtoken/heldtoken.gd; session.gd HELLO/_unique_name; world.gd _held_for/_rejoin/_on_peer_left)
1. Nothing found in the logic. Off is exactly the old code. A token-less HELLO matches only a body held with "". A host with the switch off reads a token-bearing HELLO unchanged, because the token comes after the name. The token is never re-sent.
2. Limit: the token lives in user://net_token_v70.txt, one per machine and user profile. Two game copies on one machine with the same user dir (a bot soak with several joiners on one PC, or a host and joiner on one box) share it, so the token can't tell them apart and the old name rule applies between them. This is harmless today, because names differ, but don't write a gauge that expects two same-machine joiners to be told apart unless each has its own REACH_SETTINGS_DIR / user dir.

## B2 respawnsync_v70 (fps/v70/respawnsync/respawnsync.gd; world.gd _on_packet 45 + _own_hp; vitals._recover_c1; foefire._player_up_c1)
1. Reorder under loss: T_RESPAWN goes reliable on channel 0, and inputs go on their own channel. If T_RESPAWN is lost and resent, an input with seq > the respawn seq can reach the host first. The host then moves the old body from the death spot, and the snapshot acks that seq at the death spot. The joiner holds that seq in `pending`, because only older ones were cleared, so it snaps back once, then forward again when T_RESPAWN lands. This shows only under packet loss (rare on LAN). A fix would carry the respawn in the input stream, or have the host hold inputs with seq > s until T_RESPAWN.
2. The host does not check that the joiner died. Any T_RESPAWN within accept_m (30 m) of the base target or the demo start teleports the body there and sets hp 100. An honest client sends it only from the two death doors; a modified one could self-heal. This is LAN-only and low risk.
3. Fine: in-flight snapshots from before the respawn can't snap the joiner back, because `pending` is cleared and _reconcile returns when the ack is not pending. hold_hp drops the first full or expired reading too (my_hp is set, no damage is read). A respawn far from the base and the start is refused, which gives the old behaviour (fail-safe).

## E1 drivewall_v70 (own patch; fps/v70/drivewall/drivewall.gd, vehnet.gd _host_drive ~929-943)
1. Refusal re-anchors last_ok_pos on the host's copy (vehnet ~938-943), so one refusal can't cascade into a run of refusals from a stale pose.
2. Open data question: UNDER compares the vehicle origin with Terrain.height_at with under_m 2 m. If the built ground tiles or the Rim v4 bake are lower than the sampler by more than about 2 m anywhere a vehicle can drive (a crater, a dig, a rim edge), a legal drive there is refused and the vehicle rubber-bands. To check on the PC: the max of (height_at - tile collision height) over drivable ground. The cloud has stand-in heights only, so it can't measure this.
3. WALL skips only DesTile_* ground; parked hulls are layer 4 and not tested. A thin layer-1 thing that vehicles DO pass through (if any has a collision exception with vehicles) would be refused; none were found in the tree read, but the PC E1 joiner-driving pair row (K3 list) is the real test.
