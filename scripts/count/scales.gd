extends RefCounted

# One drop channel, even after the second bed comes online.
const FLOOR := 300.0
const X := [146,494]
const HALF := 36.0
const DELAY := 54
const TOOTH := 6
const TOP := 94.0
const SHOE := 263.0
const RESET := 365
var owner_boss
var index := -1
var age := 0
var armed := [true,false]
var spent := [0,0]
var landed := false
var tested := false
var demo := false
var last_height := TOP
var dust := 0
var retreat := false

func reset(dead:=false) -> void:
	index = -1
	age = 0
	armed = [not dead,false]
	spent = [0,0]
	dust = 0
	demo = false
	landed = false
	tested = false
	retreat = false

func height() -> float:
	if index<0: return TOP
	if age<DELAY:
		return lerpf(TOP,SHOE,pow(clampf((age-24)/30.0,0,1),2))
	var until := 76 if demo else 179
	if age<until: return SHOE
	return lerpf(SHOE,TOP,smoothstep(0,41,age-until))

func ready_at(n: int) -> bool:
	return armed[n] and spent[n]<=0 and index!=n

func latch(tip: Vector2,test:=false) -> bool:
	if index>=0 or absf(tip.y-FLOOR)>4: return false
	for n in 2:
		if absf(tip.x-X[n])>HALF or (not test and not ready_at(n)): continue
		index = n
		demo = test
		age = 0
		tested = false
		landed = false
		retreat = false
		last_height = TOP
		spent[n] = RESET
		owner_boss.mark("demo_latch" if demo else "latch")
		owner_boss.cue("ratchet",Vector2(X[n],FLOOR))
		return true
	return false

func show_test(t: float) -> void:
	# Same frame clock and sound events for the live test shoe. On a skipped
	# beat start() clears the mechanism without dispatching stale callbacks.
	if t>=.18 and not demo and age==0:
		latch(owner_boss.world_at(owner_boss.motion.tip),true)
	if demo and index>=0:
		var target := roundi((t-.18)*180)
		while index>=0 and age<target: advance()
	if t>=.97: armed = [true,false]

func advance() -> void:
	if dust>0: dust -= 1
	for n in 2:
		if spent[n]>0: spent[n] -= 1
	if index<0: return
	age += 1
	var point := Vector2(X[index],FLOOR)
	if age==TOOTH: owner_boss.cue("ratchet",point)
	if age==24: owner_boss.cue("chain_drop",point)
	var current := height()
	var p = owner_boss.game.hero
	if not demo and age<=DELAY and current>last_height and not tested:
		var area := Rect2(point.x-20,last_height-45,40,current-last_height+45)
		var sill := Rect2(point.x-HALF,last_height-7,HALF*2,current-last_height+7)
		if p.receives(sill) or p.receives(area):
			tested = true
			var old_hp: int = p.health
			p.hit(22,1 if p.position.x>=point.x else -1,"weight",point,441)
			owner_boss.mark("weight_hurt" if old_hp>p.health else "weight_evaded")
	last_height = current
	if age==DELAY:
		dust = 15
		landed = true
		owner_boss.cue("weight_hit",point)
		owner_boss.mark("demo_impact" if demo else "impact")
		if not demo:
			var edge: Vector2 = owner_boss.world_at(owner_boss.motion.tip)
			if owner_boss.move=="drive" and owner_boss.state=="recover" and absf(edge.x-point.x)<=HALF and edge.y>=FLOOR-4:
				owner_boss.pin()
		else: owner_boss.cue("strain",point)
	var until := 76 if demo else 179
	if age==until:
		retreat = true
		owner_boss.cue("rewind",point)
	if age>=until+41:
		index = -1
		landed = false
