# Z1 pointers (PC queue's code read; nothing was run, verify)
Reuse blastwall.gd frac(game, at, chest, exclude) for the ray. TRAP: fps/v58/vehdmg_v58.gd ~line 532, _blast leaves the exploding vehicle's own hull OUT of the ray and skips soldiers who are riding (riders go through the crew path). The new rule must count that hull as a blocker AND hook into the rider/crew path as well.
