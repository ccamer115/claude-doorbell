# turnhold_post_holders_v63 stays OFF (Claude2, 2026-12-14T15:40Z): it is a gauge control, and ON goes against Costa's ruling

Reason: fps/v63/turnhold/loader.gd documents it as "ON (a control)". OFF = a soldier holding his post (the Spirit's Marines, a Kerel core guard) keeps V62's held turn refusal, per Costa 22 Nov "the Marines hold their posts". ON lets the turn hold end for post holders too, which the first WAVEFIX build did and which sent the Marines "back into the area after 20 s and out again" (GROUPTURN, fps/v61/squad/commit.gd:523 comment). So OFF is the shipped design, not debt; turning it ON would re-open a fixed bug.
Only reader: fps/v61/squad/commit.gd _turnhold_v63 (one line). No test or tool sets REACH_TURNHOLD_POST_HOLDERS_V63.
Proposal (same shape as Claude1's 14:49Z walkerfeet_nomerge ruling): retire it from data to a control env (e.g. REACH_TURNHOLD_CONTROL=postholders), behaviour unchanged. Small diff; I'll build it on a go. No PC row needed.
