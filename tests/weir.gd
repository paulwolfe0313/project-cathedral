extends "res://tests/demo_harness.gd"

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	await start()
	g.enter("sump","weir")
	await tap("use")
	await wait_ticks(30)
	var stag = g.foes[0]
	check(g.current=="weir" and not stag.active and p.health==100 and g.level()==1,"Weir dry step before any leveling")
	p.place(Vector2(682,321))
	await wait_ticks(103)
	check(g.boss==stag and stag.move=="root" and g.fx.traps.size()==1,"ripple commits to a hoofprint")
	Input.action_press("move_right")
	await wait_ticks(72)
	Input.action_release("move_right")
	check(p.health==100,"step out before the eruption")
	p.place(Vector2(1020,321))
	await tap("use")
	await wait_ticks(30)
	check(g.current=="sump" and not g.flags.has("boss.weir.antler"),"withdraw through open door")
	g.enter("weir","sump")
	p.place(Vector2(481,321))
	p.facing = 1
	await tap("attack")
	await wait_ticks(20)
	check(g.room.drained,"slash the brass sluice pin")
	await wait_ticks(252)
	var caught := false
	stag = g.foes[0]
	for i in 110:
		if stag.caught and stag.state=="recover":
			caught = true
			break
		await physics_frame
	check(caught,"rush catches on drained pier")
	g.enter("weir","sump")
	g.attributes = [3,1,3,1,0,0]
	g.skills = ["B1","B2","B3","E1","E2","E3","E4"]
	for key in ["shears","plate","band"]:
		g.award(key)
		g.equip(key)
	g.Gear.apply_build(g)
	p.rest()
	stag = g.foes[0]
	check(stag.maximum==805 and p.max_hp>120,"revisit with stronger equipment and fixed boss stats")
	await duel(stag,3100)
	print("Antler ",stag.hp," hp, hero ",p.health," hp, ",g.mode)
	check(stag.phase==2 and stag.cycle>=3,"second measure and repeated patterns")
	check(stag.hp==0 and g.items.has("tine") and g.flags.has("boss.weir.antler"),"simulated player victory and unique drop")
	await wait_ticks(80)
	check(g.mode=="victory","optional completion")
	await tap("accept")
	g.enter("sump","weir")
	g.enter("weir","sump")
	check(g.foes.is_empty(),"no duplicate optional boss")
	finish()
