import sys
def edit(T, path, a, b):
    p=T+'/'+path; s=open(p).read(); assert s.count(a)==1, (path, a[:70], s.count(a)); s=s.replace(a,b); open(p,'w').write(s)
SN='fps/v68/survnet/survnet.gd'; AC='fps/v70/airclaim/airclaim.gd'; VN='fps/v67/vehnet/vehnet.gd'; SS='fps/v67/net/session.gd'; WD='fps/v67/net/world.gd'
PAYA="""	var nid: int = int(r.net_id)
	AirDmg.damage(game, craft, minf(raw, cap), cls,"""
def pay_hook(T, line):
    s=open(T+'/'+SN).read()
    if 'var pay := minf(raw, cap)' not in s:
        edit(T, SN, PAYA, """	var nid: int = int(r.net_id)
	var pay := minf(raw, cap)
	if pay <= 0.0:
		stats["airhit_budget_zero"] = int(stats.get("airhit_budget_zero", 0)) + 1
		return
	AirDmg.damage(game, craft, pay, cls,""")
    edit(T, SN, "	var pay := minf(raw, cap)\n", "	var pay := minf(raw, cap)\n" + line)
def smallbudget(T):
    pay_hook(T, '	pay = load("res://fps/v70/smallbudget/smallbudget.gd").pay(from, cls, pay, now_ms())   # CRV17C EE1 (smallbudget_v70): small/medium claims from a per-joiner damage bucket (off: as claimed)\n')
def blastbudget(T):
    pay_hook(T, '	pay = load("res://fps/v70/blastbudget/blastbudget.gd").pay(from, cls, pay, now_ms())   # CRV17C EE1 (blastbudget_v70): blast/missile/plasma claims from per-joiner buckets (off: as claimed)\n')
def salvobank(T):
    edit(T, SN, """		if not _rate(from, "airhit_heavy@%d" % i, SC.per_craft()):
			return "too many heavy claims on one craft\"""",
"""		var SB = load("res://fps/v70/salvobank/salvobank.gd")   # CRV17C EE1 (salvobank_v70): per-craft bucket with a two-salvo bank (off: M2's 1 s window)
		if not (SB.fits(from, i, SC.per_craft(), now_ms()) if SB.on() else _rate(from, "airhit_heavy@%d" % i, SC.per_craft())):
			return "too many heavy claims on one craft\"""")
def seatgun(T):
    edit(T, AC, """	var rc = v.get("rounds_cfg")   # vehicle_v58: a shell gun on an arc (Scorpion, Wraith, Cobra ...)
	if rc is Dictionary and not (rc as Dictionary).is_empty():""",
"""	var SG = load("res://fps/v70/seatgun/seatgun.gd")   # CRV17C EE1 (seatgun_v70): a heavy gun counts only for the seat that fires it (off: every non-troop seat)
	var rc = v.get("rounds_cfg")   # vehicle_v58: a shell gun on an arc (Scorpion, Wraith, Cobra ...)
	if rc is Dictionary and not (rc as Dictionary).is_empty() and SG.fires(role, "shell"):""")
    edit(T, AC, """	if hog != null and is_instance_valid(hog) and hog.get("weapon") is Dictionary and String((hog.get("weapon") as Dictionary).get("kind", "gauss")) == "rocket":""",
"""	if hog != null and is_instance_valid(hog) and hog.get("weapon") is Dictionary and String((hog.get("weapon") as Dictionary).get("kind", "gauss")) == "rocket" and SG.fires(role, "rocket"):""")
    edit(T, AC, """	if ResourceLoader.exists("res://fps/v66/gunlook/salvo.gd"):   # J-97 a bound rocket salvo (none bound today)""",
"""	if ResourceLoader.exists("res://fps/v66/gunlook/salvo.gd") and SG.fires(role, "pilot"):   # J-97 a bound rocket salvo (none bound today)""")
    edit(T, AC, """	if ResourceLoader.exists("res://fps/v66/vulghost/vulguns.gd"):   # the Vulture's bay missiles (heavy shell_hit)""",
"""	if ResourceLoader.exists("res://fps/v66/vulghost/vulguns.gd") and SG.fires(role, "pilot"):   # the Vulture's bay missiles (heavy shell_hit)""")
def drivepace(T):
    edit(T, VN, """		wall_why = DriveWallV70.check(v as Node3D, d.last_ok_pos, stt[0])
	if (stt[2] as Vector3).length() > vmax""",
"""		wall_why = DriveWallV70.check(v as Node3D, d.last_ok_pos, stt[0])
	if wall_why == "" and (stt[2] as Vector3).length() <= vmax and jump <= vmax * dt_s + float(val("jump_slack_m", 2.5)):   # CRV17C EE1 (drivepace_v70): the sustained pace too (off: "")
		wall_why = load("res://fps/v70/drivepace/drivepace.gd").why(d, stt[0], top, now, load("res://fps/v66/crash/airdmg.gd").is_craft(v))
	if (stt[2] as Vector3).length() > vmax""")
def renamelock(T):
    edit(T, SS, """			nm = _unique_name(nm, from, tok)   # 12 Dec""", """			if load("res://fps/v70/renamelock/renamelock.gd").on() and roster.has(from):   # CRV17C EE1 (renamelock_v70): a link already in the roster keeps its name (off: the asked name)
				nm = load("res://fps/v70/renamelock/renamelock.gd").name_for(roster, from, nm)
			else:
				nm = _unique_name(nm, from, tok)   # 12 Dec""")
def chatrate(T):
    edit(T, SS, """			if not r.ok or text == "":
				return
			chat_seq += 1""", """			if not r.ok or text == "":
				return
			var crw: String = load("res://fps/v70/chatrate/chatrate.gd").why(from, now_ms())   # CRV17C EE1 (chatrate_v70): a per-joiner line budget (off: "")
			if crw != "":
				if crw == "drop+notice":
					say("NETCHAT host: dropping lines from %s (peer %d): too many too fast" % [String(roster[from].name), from])
					_send_chat_line(from, {"from": 1, "name": host_name, "text": "(too many lines too fast: some were not sent)", "seq": 0, "mine": false, "rt_ms": -1}, 0)
				return
			chat_seq += 1""")
def inputflood(T):
    edit(T, WD, """				var rm = remotes.get(from)
				if rm == null:
					return
				var ack: int = r.u32()""", """				var rm = remotes.get(from)
				if rm == null:
					return
				if load("res://fps/v70/inputflood/inputflood.gd").drop(from, now_ms()):   # CRV17C EE1 (inputflood_v70): a per-joiner packet budget, checked before the records are read (off: false)
					return
				var ack: int = r.u32()""")
    edit(T, WD, """						rm.q.append(rec)
						last_q = int(rec.seq)""", """						rm.q.append(rec)
						last_q = int(rec.seq)
				load("res://fps/v70/inputflood/inputflood.gd").trim(rm.q)   # CRV17C EE1 (inputflood_v70): the 12-input cut at once (off: only on the host tick)""")
def hitbudget(T):
    s=open(T+'/'+WD).read()
    a="""		victim.take_damage(minf(float(c.dmg), float(L.value("hit_dmg_max", 150.0))), part,"""
    i=s.index(a); j=s.index('\n',i); rest=s[i+len(a):j]
    s=s[:i]+"""		var hdmg: float = load("res://fps/v70/hitbudget/hitbudget.gd").pay(from, minf(float(c.dmg), float(L.value("hit_dmg_max", 150.0))), now_ms())   # CRV17C EE1 (hitbudget_v70): a per-joiner damage bucket (off: as claimed)
		if hdmg > 0.0:
			victim.take_damage(hdmg, part,"""+rest+s[j:]
    open(T+'/'+WD,'w').write(s)
ITEMS=['smallbudget','blastbudget','drivepace','chatrate','inputflood','renamelock','hitbudget','seatgun','salvobank']
if __name__=='__main__':
    T=sys.argv[1]
    for it in sys.argv[2:]:
        globals()[it](T)
