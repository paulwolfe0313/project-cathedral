extends RefCounted
# Input-only rehearsal. The controller remains authoritative over dodges,
# stamina, contacts and the outcome. No changes to either actor.
const ACTIONS := ["move_left","move_right","stride","attack","power","drink","roll","jump"]
var stone := false
var pin_heal := false
var actions: Array = []
var used_slide := false
var last_attack := -99
var last_roll := -99

func release() -> void:
	for a in ACTIONS: Input.action_release(a)

func buttons(t: int,axis:=0,what:="",run:=false) -> void:
	var held: Array = []
	if axis!=0: held.append("move_right" if axis>0 else "move_left")
	if what!="": held.append(what)
	if run: held.append("stride")
	for a in ACTIONS:
		if a in held and not Input.is_action_pressed(a): Input.action_press(a)
		if not a in held and Input.is_action_pressed(a): Input.action_release(a)
	if what=="roll": last_roll = t
	if what in ["attack","power"]: last_attack = t
	if actions.is_empty() or actions.back().held!=held:
		actions.append({"t":t,"held":held})

func step(game) -> void:
	var f = game.second.rusk
	var p = game.hero
	if not game.playing(): return
	if f.hp<=0 or p.health<=0:
		release()
		return
	var dx: float = f.position.x-p.position.x
	var d: float = absf(dx)
	var face := int(signf(dx))
	var t: int = f.tick
	var axis := 0
	var what := ""
	var run := false
	var free: bool = p.hurt+p.rolling+p.healing+p.swing_time+p.recovering+p.charge<=0 and not p.exhausted
	var can: bool = free and p.can_dodge() and t-last_roll>30
	var stamina: float = p.stamina
	var edge: float = p.position.x-31 if face>0 else 609-p.position.x
	used_slide = used_slide or p.slide
	if f.helper and f.helper.hp>0:
		dx = f.helper.position.x-p.position.x
		face = int(signf(dx))
		d = absf(dx)
		axis = face
		if free and d<47 and stamina>=23:
			what = "attack"
	elif f.opener and f.state in ["ready","tell","strike","recover"]:
		if not stone:
			if f.tick>=68 and can and last_roll<0:
				axis = 1
				what = "roll"
			elif f.tick>=95 and p.position.x>148:
				axis = -1
		else:
			if p.position.x<262: axis = 1
			if can and f.tick>=57 and last_roll<0:
				axis = 1
				what = "roll"
	elif f.move=="drive" and f.state in ["tell","strike"]:
		if f.locked and can and f.state=="tell" and f.timer<.14:
			axis = -face
			what = "roll"
		elif last_roll<f.tick-63 and f.state=="tell" and stone and d>78:
			axis = face
	elif f.move=="throw" and f.state in ["tell","strike","recover"] and (f.flying or f.state=="tell"):
		axis = face
		if can and f.flying and absf(f.projectile.x-p.position.x)<116: what = "roll"
	elif f.move=="hoist" and f.state in ["tell","lift","strike"]:
		if f.state=="strike" and f.elapsed>=4 and can and d<70 and dx*f.face<0:
			axis = face
			what = "roll"
		elif f.state!="strike" and d>42: axis = face
	elif f.move=="check" and f.state=="recover" and stone and edge>110:
		axis = face if d>115 else 0
	elif f.move=="check" and f.state in ["tell","strike"]:
		if f.state=="tell" and f.timer<.09 and can:
			axis = -face
			what = "roll"
		elif f.state=="tell" and d<54: axis = -face
	elif f.state in ["recover","pin","free","stun","turn","phase","whistle"]:
		if f.plate>=0 and not f.scales.landed and (not pin_heal or f.pin_count>0):
			axis = face if d>87 else 0
		elif f.pinned and pin_heal and p.health<p.max_hp and p.flasks>0 and f.timer>1.45 and free and p.is_on_floor():
			what = "drink"
		elif d>41:
			axis = face
			run = d>66 and stamina>=36
		elif free and t-last_attack>5 and stamina>44 and f.timer>.18:
			axis = face
			what = "power" if f.span>61 and f.timer>.53 and stamina>=62 else "attack"
		elif p.facing!=face:
			axis = face
	elif f.state=="idle" and d>62 and f.range_reset<f.tick and (stone or f.history.size()>1):
		axis = 0 if stone and f.move=="check" and edge>110 else face
	if p.charge>0 and p.charge<.30: what = "power"
	buttons(t,axis,what,run)