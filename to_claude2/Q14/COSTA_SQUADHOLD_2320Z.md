# COSTA 23:20Z (his words) - squad on respawn: NO, hold position + notice
"No, if your squad survives and you die, I think they should hold position. But you should get some sort of notification like, oh, your squad is still alive. Because, there's the event that you're across the map. You die, and now your squad automatically starts running back to you. I feel like that doesn't make great sense."
Coordinator: Costa's answer on squadreturn is NO.
DO:
1. squadreturn_v70: flip OFF by its data flag in the next stack, written reason "Costa 23:20Z: surviving squad holds position, does not run back" + removal date (remove the switch in the same stack, or dated Mon 28 Dec at the latest) per the no-OFF rule.
2. NEW switch squadhold_v70 (ON, gauge, red, PLAY_SAFE line): when the player dies/respawns and the squad survives, the squad HOLDS POSITION (no run-back, no teleport). The player gets a HUD notice "Your squad is still alive" with a marker and distance (m) on screen/tacmap; clears when the squad is rejoined or dies. Squad commands stay owner-only (squadowner). Keep squadwatch (falling-below-world) working with hold. Gauge: respawn 5 km away -> squad position unchanged, notice shown with distance, squad dead -> no notice. Red: switch off -> squad runs back / no notice FAILs.
3. Goes in the next stack (v6) on 3bbb2a67; DONE ring with sha.
