extends "res://tests/journey.gd"

# A second continuous route. No level, equipment, key or opened gate required.
func run() -> void:
	await start()
	await walk(884)
	await cross()
	if not report(g.current=="sump" and g.high,"descend from the Nave with the initial tide"):
		return
	await walk(726)
	await climb("south",96)
	if not report(absf(p.position.y-412)<2,"first Sump ladder"):
		return
	await walk(763)
	await climb("south",69)
	await walk(945)
	await climb("south",40)
	if not report(p.position.y>590 and g.current=="sump","reach the lower masonry"):
		return
	await duel(g.foes[2],490)
	if not report(g.foes[2].hp==0,"defeat culvert sentinel"):
		return
	await walk(1160)
	await jump_gap(true)
	if not report(p.position.x>=1269 and g.mode=="play","jump the flood channel"):
		return
	await duel(g.foes[3],480)
	await walk(1664)
	await cross()
	if not report(g.current=="court" and not g.flags.has("gate") and not g.items.has("key"),"keyless route from Sump to Countercourt"):
		return
	await duel(g.foes[0],480)
	await walk(714)
	await cross()
	await cross()
	await wait_ticks(63)
	if not report(g.current=="loft" and g.flags.has("lift"),"open brake and take rising lift"):
		return
	await cross()
	await wait_ticks(63)
	if not report(g.current=="court" and g.level()==1,"ride lift back without spending brass"):
		return
	finish()
