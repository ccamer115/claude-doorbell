## V68 CREWFIX killcredit_v68: is this hit the player's own, for the kill sound, hit marker and medals? Fiction: a video game.
## Before: FeelBus.on_damage and HitFeed.on_damage took only gun names that begin "player_" (the rifle, the vehicle MG through director.player_hit).
## The player's tank shell (shellkill_v66: "tank_shell"), the blast of a vehicle his shell wrecks ("vehicle_blast", src id -1000), his ram ("ram"),
## his craft guns ("craft_*", "salvo") and his grenades ("grenade_*") reach Soldier.take_damage as shooter -1000 under other names: the score counted
## them (score_v64 keys on -1000 only) but no kill sound and no medal. On: those names count as the player's too.
extends RefCounted

const L := preload("res://fps/v68/crewfix/loader.gd")

static var stats := {"credited": 0, "by_gun": {}}


## Off (or the red control nocredit): exactly the old test (shooter -1000 and a "player_" gun).
static func player_gun(shooter_id: int, gun: String) -> bool:
	if shooter_id != -1000:
		return false
	if gun.begins_with("player_"):
		return true
	if not L.flag("killcredit_v68") or L.control() == "nocredit":
		return false
	for p in L.value("credit_prefixes", []):
		if gun.begins_with(String(p)):
			stats.credited = int(stats.credited) + 1
			var bg: Dictionary = stats.by_gun
			bg[gun] = int(bg.get(gun, 0)) + 1
			return true
	return false
