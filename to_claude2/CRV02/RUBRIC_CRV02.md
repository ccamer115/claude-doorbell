# CRV-02 rubric (identical to CRV-01 and Gemini's 11 Dec review, so scores compare)

Bar for every score: a AAA studio shipping a 7-player (Costa + 6 friends, LAN, host = PC) combined-arms demo with 200 live soldiers. Demo = Desert Firebase survival, 26 Dec 2026. Scope = base game only (the code the desert demo runs); 2D space game, old prototypes and boarding work are out of scope except as dead code (area 16) and build upkeep (area 17).

## The scorecard (every reviewer, every section, plus an overall)
Score each area 0–10, with the evidence behind the number (file and line, or what's missing). Be honest, not kind: a score with no evidence doesn't count. Mark an area "n/a" for a section where it doesn't apply. Total out of 190 (or out of the areas that apply), also shown out of 100.

**How it's built**

| Area | What a 10 looks like |
|---|---|
| 1. Architecture | Clear layers; game state kept apart from what's drawn; the one-game rule and the driver rule hold (a state machine describes the thing, not who drives it) |
| 2. Code craft: how it's written | One consistent style; short functions that each do one job; clear names; types declared; comments explain why, not what; no copy-paste variants of the same logic |
| 3. Calls: how work is called | Few crossings between script and C++ each frame, batched rather than one call per soldier; signals or events instead of checking every frame where nothing changes; engine calls cached rather than repeated (node lookups, string names) |
| 4. Tuning in data | Health, damage, wave timings, costs and other tuning numbers live in data files that can be tweaked without touching code; one source for each number |
| 5. Built for the full game | The code holds up beyond the demo: six players, the whole 12 km map, more units, the space game joining later; nothing hard-wired to today's one scene (the end-goal rule, 9 Nov) |

**Speed and stability**

| Area | What a 10 looks like |
|---|---|
| 6. Performance engineering | Hot paths in C++; data laid out so the CPU reads it in straight lines; vector (SIMD) instructions where many soldiers get the same maths; visual-only work on the GPU; changes backed by measurements |
| 7. Memory | No objects created and thrown away every frame; pooling for bullets, effects and soldiers; no slow growth over a three-hour night (leaks, lists that only grow, caches never cleared) |
| 8. Threading | Work spread across the PC's 16 cores where it can be; nothing on the main thread that doesn't need to be; no data shared between threads without a guard; no race that only shows up sometimes |
| 9. Correctness and robustness | No crash paths; errors handled; bad input doesn't take the game down |
| 10. Determinism | The same inputs and seed always give the same result, on any machine: seeded randomness only, a fixed tick, no reliance on frame rate or thread timing in game logic, no GPU results feeding gameplay; golden hashes match |
| 11. Networking and systems | Clear authority (server decides hits and orders); only simple state goes over the wire; bandwidth and latency within targets |
| 12. Save safety | Old saves still load after a change (saves carry a version and get upgraded); a crash mid-save can't corrupt a save (write to a temp file, then swap); a bad save is caught, not loaded half-way |

**Seeing and checking**

| Area | What a 10 looks like |
|---|---|
| 13. Built-in measuring | The game can report its own frame times, its slowest parts, soldier counts and memory use while it runs, cheaply enough to leave on in test builds |
| 14. Logging and crash trail | A crash or freeze on the LAN night leaves enough behind to find the cause: a log on every machine with time, build, seed and the last events, written so it survives a crash; warnings that matter stand out from noise |
| 15. Testing and verification | Tests use real key presses and mouse look; probes catch planted defects; frame-rate and load checks done the house way |
| 16. Dead code | No old switches left on or off forever, no paths nothing calls, no retired systems still loaded; every switch has an owner and a reason |
| 17. Build, release and upkeep | Version control in use; builds reproducible; feature switches documented; a newcomer could find their way around |

**Security**

| Area | What a 10 looks like |
|---|---|
| 18. Network and cheat safety | The server checks everything a client sends and rejects what's impossible (moving too fast, shooting without line of sight, spending points it doesn't have); malformed or oversized packets are dropped, never crash the server; nothing a client sends can run code or touch files; the game only listens where it needs to (LAN), and joining needs the join code |
| 19. Files, add-ons and secrets | Save files, settings and any downloaded content can't run code when loaded (in Godot, resource files can carry scripts, so loading untrusted .tres or .res files is a known risk); third-party add-ons and downloaded assets come from known sources and are pinned to a version; no keys, passwords or tokens in the code or the builds handed to friends |

## The six sections

| # | Section | What it covers | What to look hardest at |
|---|---|---|---|
| 1 | Soldier brain and C++ | Squad and soldier decisions, the C++ soldier (GDExtension), spread pairs, sight and hearing, soldier tiers | Memory safety and crash risks at the script/C++ boundary; how often script calls into C++ each frame; determinism between machines; whether soldier work can run on several cores; the two-layer plan (slow squad routes, fast local moves). **Vector check:** is the soldier data laid out for vector instructions (arrays of positions, not one object per soldier), and where would SIMD pay off? |
| 2 | Soldier bodies, animation and hits | Pose and animation (fps/merge021/motion.gd `_pose`, 45.9 ms a frame and 143 calls a frame in the 9 Dec probe), hitboxes, headshots | Why the pose cost is so high; what can move to the GPU (baked animation textures for far soldiers); whether hits can be judged on stance hit shapes instead of the full pose (the Friday-night body split). **Vector check:** same as section 1 for anything left on the CPU |
| 3 | Networking and sessions | Network v1, what syncs to joiners, join and quit, saves | The host crash at quit; what's missing for survival craft, base guns, the end screen and building sync; bandwidth against 1 Mbps a player and 250 ms order replies; anything that would make two machines drift apart; whether each machine logs enough to explain a drop; save safety; network and cheat safety |
| 4 | Combat and waves | Amalgam wave table and director, weapons, damage, turrets, Command and the reactor | The fortress top gun and AA pods not firing; any trace of the grey miniguns he removed; the new wave shape (vehicles by minute 6, bigger by 10, Titan Beetles at 13); bullet and effect pooling; whether wave and weapon numbers sit in data |
| 5 | Vehicles and flight | Flight (stall, rolling takeoff, boost), aircraft health, crashes, seats, the Drawbridge, NPC drivers | Never-stuck collisions; health and resistance by size; one seat system for players and NPCs |
| 6 | World, loading and interface | Terrain, streaming and load (about 200 s to control), tactical map, orders, build placement, HUD | Where load time goes and what could load on other cores; the HUD stall (#74); map selection and orders in 3D; hex snapping and the nanite fill for buildings; settings files loading safely |
