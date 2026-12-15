# COSTA 01:59Z (his words, G21b fly-in, PLAY_JOLT): "Also, I'm like 5 kilometers out and I can't see anything. Like, it's completely fogged."
DIAGNOSE BEFORE FIXING (rule: diagnose first). Which of these is fogging him from ~5 km out on the survival fly-in approach?
1. fog density/distance settings in G21b (env fog, volumetric, sky, per-map data; compare to the 5 km approach range);
2. storm wall timing + volume (stormvol): is the storm up/at full volume at fly-in time, and does its volume swallow the view from 5 km;
3. far-terrain + desfarall/desfarcache streaming: is far terrain drawn at 5 km (tiles/LOD), or is the fly-in start outside the drawn area so only fog shows;
4. fly-in start position vs drawn/streamed area (and the "-40 % altitude" change just queued: do not confuse height with distance).
Measure each in the cloud rig (headless render of the fly-in camera at 5 km out, with each factor toggled) and report which one is the cause with numbers.
GOAL: readable approach from 5 km: the base and terrain silhouette visible. FIX behind a switch (ON, gauge, red, PLAY_SAFE line), data numbers preferred. Deliver before/after STILLS from the fly-in camera (pages/review/FLYINFOG/) + ring DONE. Goes in v7; touch no perf-risky draw settings without a PC frame row listed.
