extends "res://tests/demo_harness.gd"

const Booth := preload("res://scenes/tests/enemy_studio.tscn")
const Cover := preload("res://scripts/demo/cover.gd")
const Trace := preload("res://scripts/demo/trajectory.gd")
var s

func _initialize() -> void:
	run.call_deferred()

func place_cover(x: int,y: int,w: int,h: int):
	var cover := Cover.new()
	cover.mount(Vector2(x,y),Vector2(w,h),"wood")
	g.room.add_child(cover)
	return cover

func wait_for_aim() -> void:
	for i in 150:
		if s.foe.state=="tell" and s.foe.timer<.15: return
		await physics_frame

func lanes() -> void:
	s.encounter("archer","market",365,572)
	await wait_for_aim()
	check(s.foe.state=="tell" and g.fx.shots.is_empty(),"archer prepares an unobstructed shot")
	place_cover(506,441,3,78)
	await wait_ticks(10)
	check(s.foe.state=="flank" and g.fx.shots.is_empty(),"lane obstructed before release cancels aim")
	var mark: float = s.foe.point
	p.position.x -= 20
	await wait_ticks(8)
	check(s.foe.point==mark and s.foe.velocity.x!=0,"seeks firing position without tracking hidden movement")
	s.encounter("archer","market",365,572)
	p.inspect_safe = false
	var shield = place_cover(340,441,5,78)
	for i in 150:
		if not g.fx.shots.is_empty(): break
		await physics_frame
	check(g.fx.shots.size()==1 and shield.impacts==0,"E actual arrow released while visible")
	Input.action_press("move_left")
	Input.action_press("stride")
	await wait_ticks(23)
	Input.action_release("stride")
	Input.action_release("move_left")
	await wait_ticks(47)
	check(p.position.x<shield.position.x and shield.impacts==1 and p.health==100,"E player runs behind stationary cover in flight")
	s.encounter("sentinel","market",365,403)
	place_cover(386,442,3,78)
	await wait_ticks(4)
	p.facing = 1
	await tap("attack")
	await wait_ticks(19)
	check(s.foe.hp==s.foe.maximum and p.hit_stone,"wall prevents real blade path and produces impact")
	g.enter("nave","font")
	s.set_process(false)
	p.place(Vector2(1208,499.9))
	await wait_ticks(5)
	g.fx.launch(Vector2(1293,474),Vector2(-12000,0),20,"arrow")
	await wait_ticks(3)
	check(g.fx.shots.is_empty() and p.health==100 and not g.fx.sparks.is_empty(),"closed gate intercepts live arrow")
	p.invulnerable = 0
	p.inspect_safe = false
	g.flags.gate = true
	g.fx.launch(Vector2(1293,474),Vector2(-12000,0),20,"arrow")
	await wait_ticks(4)
	check(p.health==80,"same direction through open doorway hits")
	g.enter("market","nave")
	await wait_ticks(4)
	for xy in [[317,423],[423,317]]:
		var shot := [Vector2(500,xy[0]),Vector2(0,signi(xy[1]-xy[0])*12000),18,"needle",1.0,false]
		check(not g.fx.advance(shot,.016) and shot[0].y in [354.0,366.0],"stop at first one-way face "+str(xy))
	var above := Trace.terrain(g.room,Vector2(576,322),Vector2(576,444))
	check(above.is_empty(),"free lane past lip")
	var deck = place_cover(572,304,46,3)
	deck.travel = Vector2(0,35)
	await wait_ticks(25)
	var result := Trace.terrain(g.room,Vector2(572,261),Vector2(572,430))
	check(result.get("body")==deck and absf(result.at.y-deck.position.y+1.5)<2,"moving deck uses current surface")

func commitment() -> void:
	s.encounter("guardian","market",380,443)
	await wait_ticks(3)
	var foe = s.foe
	foe.change_state("recover",.4)
	foe.receive(1,1)
	var damaged: float = foe.poise
	check(damaged>0 and damaged<foe.maximum_poise,"posture accumulates")
	await wait_ticks(37)
	check(foe.poise==damaged,"regeneration delay")
	await wait_ticks(64)
	check(foe.poise>damaged,"regeneration after delay")
	foe.receive(2,50)
	check(foe.guard_break and foe.opening>0 and foe.state=="stun","dedicated posture break")
	await wait_ticks(17)
	var rest: float = foe.timer
	foe.receive(1,50)
	check(foe.timer==rest and foe.break_lock>0,"repeated heavy cannot restart stagger")
	await wait_ticks(103)
	check(foe.break_lock<=0 and foe.poise==foe.maximum_poise,"posture restored after lock")
	s.encounter("sentinel","market",365,680)
	await wait_ticks(5)
	p.rest()
	Input.action_press("power")
	await wait_ticks(18)
	check(p.charge>0 and p.swing_time==0,"heavy hold waits for release")
	await wait_ticks(33)
	Input.action_release("power")
	check(p.form=="heavy" and p.swing_damage>55 and p.stamina==64,"full charge has distinct cost and damage")
	await wait_ticks(32)
	check(p.attack_phase()=="recovery","whiff extends recovery")
	Input.action_press("roll")
	await wait_ticks(2)
	Input.action_release("roll")
	check(p.rolling<=0,"miss cannot dodge during recovery")
	s.encounter("guardian","market",365,414)
	await wait_ticks(3)
	await tap("attack")
	for i in 18:
		if p.swing_time>0 and p.swing_time<p.swing_total*.12: break
		await physics_frame
	check(not p.struck.is_empty(),"light connects before roll")
	await tap("roll")
	check(p.rolling>0 and p.swing_time==0,"late recovery grants earned cancel")

func run() -> void:
	s = Booth.instantiate()
	root.add_child(s)
	g = s.game
	p = g.hero
	await lanes()
	await commitment()
	finish()
