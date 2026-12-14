# walkerfeet_nomerge_v66: STAYS OFF by design (reason written 2026-12-14T14:42Z)
It is a measuring arm, not a feature: fps/v66/desert/walkermerge.gd:12 "nomerge arm: walkers are never merged (their parts always draw). A comparison arm for the draw-call cost." tests/v66walkerfeet/probe_desert_drawn.gd uses it as --arm=nomerge.
ON would only add draw calls (every walker part drawn separately) against the 1,000-draw rule; nothing a player wants.
Proposed (needs Costa's OK, nothing deleted here): retire it from data flags into a control env (REACH_WALKERFEET_CONTROL=nomerge) like the other 113 control arms, in the next fold batch. No ON date.
