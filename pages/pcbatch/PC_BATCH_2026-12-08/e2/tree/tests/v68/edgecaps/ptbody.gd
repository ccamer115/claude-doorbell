extends CharacterBody3D
## EDGECAPS_V68 95d: a test body with the two members fps/v61/veh/unstick.gd reads from the player controller (capsule, active),
## so ptick.gd can call the REAL unstick code (PT_REAL=1). Fiction (a video game).
var capsule: CollisionShape3D
var active := true
