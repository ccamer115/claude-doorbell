# V7E_QUITSTALL: byeonce_v70 ON, the host's quit says goodbye once (Claude2 cloud, 15 Dec ~09:55Z)

**Result:** P1 v7d finding 2 is reproduced and fixed. Measured on a real two-process ENet pair (127.0.0.1, SURVIVAL_JOIN.bat env):

| arm | quit time (boot.shutdown) | bye passes | 'peer is null' engine errors |
|:--|--:|:--|--:|
| joiner not answering (hung/busy), before | **705 ms** | hostbye + AutoRejoin | 0 |
| joiner not answering, after | **404 ms** (hostbye's own 400 ms wait) | hostbye only | 0 |
| joiner answering, before | 28 ms | hostbye + AutoRejoin | **2** (AutoRejoin sent to links ENet had freed) |
| joiner answering, after | 13 ms | hostbye only | 0 |

In every arm the joiner is told "the host closed the game" once, with no rejoin loop.

## Cause
1. boot.shutdown runs HostByeV70.bye: REFUSE, then disconnect_later, then a wait of up to 400 ms.
2. session.stop() then runs AutoRejoin.bye: the same REFUSE again, then disconnect_later, then a wait of up to bye_ms 300 ms.

Both passes run on every host quit. A joiner that does not answer costs both waits.

## Fix (byeonce_v70, ON; PLAY_SAFE `set "REACH_BYEONCE_V70=off"`)
- **boot.shutdown:** after HostByeV70.bye it calls ByeOnceV70.said(session). That marks the session, only when hostbye is on.
- **session.stop:** it skips AutoRejoin.bye when the session is marked.
- **Every other stop()** (no hostbye before it) keeps AutoRejoin's bye unchanged.
- **Off:** both byes run, as before.
- **The switch read:** once (cached), not per call.
- **Files:**
  - fps/v70/byeonce/byeonce.gd and data/v70/byeonce.json (new);
  - fps/v67/net/boot.gd (+1 line);
  - fps/v67/net/session.gd (stop: 1 line becomes 2);
  - swreg entry;
  - tests/v70byeonce/ (bo_pair.gd, bo_pair.sh, run.sh).

## Checks
- **Gauge:** `GODOT=... sh tests/v70byeonce/run.sh` (3 real pairs, about 6 min) gives "BYEONCE run.sh: GREEN (red failed as it must)". Output: runs/run_sh.txt.
  - ON, frozen joiner (BO_FREEZE=1 blocks the joiner's main thread for 4 s across the quit): BO-ONCE and BO-STALL (≤ 450 ms) PASS.
  - ON, answering joiner: BO-ONCE, BO-STALL, BO-TOLD (told once) and BO-NULL PASS.
  - Red REACH_BYEONCE_V70=off, frozen joiner: BO-ONCE FAIL and BO-STALL FAIL (705 ms).
- **Existing exit-paths pair** `tests/v70exitpaths/ep_pair.sh EP_MODE=quitlobby`: still PASS with the fix.
- **Gates (v7dq tree with the new bat):** SWREG, DUPKEYS, PLAYSAFE (313), HDR, U5SCAN, GROWSCAN, GAUGECOV, COMDRIFT, flagdoc, EXLEDGER, DEADCODE and RMFLAG are green. one_damage shows the old aa.gd:242 only.

## Where
- `byeonce_on_v7d_q3_s6.diff` (sha 43f5ff98). It is on 40c89b29 + REVIEW_STACK_v7d + my Q3/S6 delta (REBASE_40c89b29_SURV/on_v7d/), and touches only the files above. It also applies on plain v7d: the two net hunks don't touch Q3/S6 files, and swreg is a single new key.
- `PLAY_SAFE_40c89b29_v7d_q3_s6_byeonce.bat` (sha 60812a61) = the on_v7d bat plus the BYEONCE line after STORMSPACE.

## Not done / owed
- The 400 ms hostbye wait with a hung joiner is kept on purpose: it is what lets a slow joiner still get the reason.
- A two-machine row (a real cable) is owed.
- Finding 4 (env read per call) names my ghoststep, ghostshake and survcapdata. That is not touched here and could be the next small item.
