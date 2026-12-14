---
id: QUEUE_NEXT refill 3 R7 ERROR PATHS (net code)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (audit; no fix needed)
finished_utc: 2026-12-14T14:29:16Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# No unguarded missing-key or missing-node error path in the net code on fec5a422, so nothing to fix. Here is the evidence.

## What was done (measured)
- Scope: the 5 named files (fps/v67/net/session.gd, world.gd, client_world.gd, fps/v67/vehnet/vehnet.gd, fps/v68/survnet/survnet.gd; 6,338 lines), plus every fps/v69 and fps/v70 file that touches the net (57 files).
- Static scan, r7scan.py (kept here, not in the tree). It flags:
  - get_meta("k") with no has_meta("k") in the 4 lines before;
  - get_node( / $Path;
  - d["k"] reads with no has("k") nearby;
  - dot reads d.k on a variable typed Dictionary.
- Results:
  - The 5 core files: 0 META (every one of the 5 get_meta calls has its has_meta guard), 0 NODE, 1 SUBSCR, 323 DOT.
  - The 57 v69/v70 files: 0 META, 0 NODE, 1 SUBSCR, 201 DOT.
- Every hit was read by hand, top down by how often it occurs:
  - client_world.gd:256 st["p"]: last[nid] is only written by note_state, and all 4 callers (world.gd:428, 584, 620, 1101) put "p" in. Safe.
  - drbc12.gd:105 ch["k"]: a table the file builds itself. Safe.
  - DOT reads (r.ok, r.net_id, c.nid, c.dmg, c.part, c.gun, o.*, rec.seq, b.*, e.*): every dictionary that comes off the wire is built in one place with fixed keys from SafeBuf (world.gd:1488 claim, codec decode_world, vehnet and survnet SafeBuf readers), and is dropped when sb.ok is false. The rest are the files' own records with fixed shapes. None of them is a JSON or peer-supplied key set. The only JSON reads are the data files (net/loader.gd, vehnet.gd:114, survnet.gd:111), and those use .get() with defaults.
  - Raw StreamPeerBuffer gets: one, session.gd:229 (the type byte), and it sits behind a bytes.is_empty() check. Everything else reads through SafeBuf.
  - Chained game.get("x").y: one, world.gd:1600, guarded by an "is Dictionary" check on the line before.
- Runtime cross-check: today's pair logs (CRV04 A and B pairs, respawnauth 11 runs, lanbind 3, the survival c2_pair ON and OFF, w-lan18 veh_pair, RED R5 and R7 logs, LANREHEARSAL) have 0 SCRIPT ERROR lines inside fps/v67/net, fps/v67/vehnet or fps/v68/survnet. Every script error there is missing cloud art (rifle.gd:96/298, vehicle_v58:197 and so on, as in R2D).

## Checks run (incl. red)
- No code changed, so there is no red to show. The scanner itself was not run against a planted bad line. Instead, every hit was traced by hand, as listed above.
- Seen while reading, outside scope: fps/merge021/soldiers_net.gd (old prototype net, not wired to the v67 session) decodes with raw StreamPeerBuffer get_* and no length check. It is listed and not fixed, because it is not in today's net path.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/R3_7/: HANDBACK.md, r7scan.py, scan_core5_fec5a422.txt, scan_v69_v70_net57_fec5a422.txt.

## Questions / blockers
- None. Malformed-packet behaviour at runtime is refill 2 item E (fuzz), claimed by another thread. This audit doesn't replace it.

## Proposed next job
- The OFF backlog burn-down (Costa's standing rule, 14:07Z).
