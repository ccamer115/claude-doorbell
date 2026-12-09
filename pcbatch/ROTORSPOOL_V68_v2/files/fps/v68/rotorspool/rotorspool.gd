## V68 ROTORSPOOL (rotorspool_v68): a hit rotor winds down (Costa 6 Dec 01:05Z: "a hit rotor loses power slowly (momentum), with a slider for how long";
## Crash Lab rev 18/19, Crossbow hover signed off 01:21Z). Fiction: a video game.
##
## Read in code first: ENGDMG (fps/v66/enginedmg/engines.gd) marks an engine out in _blowout(); under F1 (flightdmg_v67) it stores a_blow (the thrust factor
## it had) and fade = 1, and pre() sets e.a = F.fade_a(e, dt) every tick: a SMOOTHSTEP from a_blow to ZERO over fade_s (4 s). That is the only place the
## thrust of an out engine is decided, so this is a one-line hook there (marked "V68 ROTORSPOOL"). Nothing else changes:
##   - the torque, lift, roll and the way down are F1's own physics (sum of r x F about the centre of mass), now fed by the rotor's live thrust;
##   - the lab's extra roll bias (hit_roll_dps) is NOT ported: in the game F1's torque already rolls the craft toward the weak rotor, and a second, scripted
##     roll would be double-counting (and a script). No assist, no hold, no level-out (flight-no-assists rule).
##   - repair (K) clears e.out as before, so a repaired rotor is back at full.
## The curve (the lab's, lab.js line 889): rs = lerp(1, share, t / spool), so e.a = a_blow x (share + (1 - share) x fade), fade going 1 -> 0 over hit_spool_s.
## Jets (not hover aircraft) keep F1's fade exactly.
extends RefCounted

const RL := preload("res://fps/v68/rotorspool/loader.gd")
const BFL := "res://fps/v66/bfflight/loader.gd"

static var calls := 0        ## gauge counters only
static var applied := 0


## true when this craft's out engines wind down by the rotor rule (switch ON, a hover aircraft or a listed craft, in a listed mode)
static func wants(c) -> bool:
	if not RL.on():
		return false
	calls += 1
	var aid := String(c.get("actor_id")) if c.get("actor_id") != null else ""
	var list: Array = RL.value("crafts", [])
	var ok := false
	if RL.control() == "allcraft":
		ok = true   # red control only: jets too (the jet arm must go red)
	elif not list.is_empty():
		ok = list.has(aid)
	elif ResourceLoader.exists(BFL):
		ok = bool(load(BFL).is_hover_aircraft(aid))
	if not ok:
		return false
	var mode := "flight" if (c.has_method("plane_mode") and bool(c.plane_mode())) else "hover"
	return (RL.value("modes", ["hover", "flight"]) as Array).has(mode)


## An out rotor's thrust factor this tick. Shares e.fade / e.a_blow with F1 (set in ENGDMG _blowout), so switching mid-fade is continuous.
static func spool_a(e: Dictionary, dt: float) -> float:
	applied += 1
	var share := clampf(float(RL.value("hit_rotor_share", 0.2)), 0.0, 1.0)
	var ctl := RL.control()
	if ctl == "zero":
		share = 0.0             # red control only: winds to nothing (ROT-HOLD must go red)
	if ctl == "instant":
		e.fade = 0.0            # red control only: no momentum (ROT-SPOOL must go red)
	else:
		var sp := maxf(float(RL.value("hit_spool_s", 5.0)), 0.05)
		e.fade = maxf(0.0, float(e.get("fade", 1.0)) - dt / sp)
	return float(e.get("a_blow", 1.0)) * (share + (1.0 - share) * float(e.fade))
