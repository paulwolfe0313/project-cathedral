extends "res://tests/demo_harness.gd"

# From the title through the optional upper route, the west key and the first
# boss. No placement, teleports, stat changes or combat bypass in this suite.
func _initialize() -> void:
	run.call_deferred()

func walk(to: int, limit:=750, sprint:=false) -> void:
	var direction := signf(to-p.position.x)
	var action := "move_right" if direction>0 else "move_left"
	if sprint:
		Input.action_press("stride")
	for i in limit:
		if (to-p.position.x)*direction<6 or g.mode!="play":
			break
		Input.action_press(action)
		await physics_frame
	Input.action_release(action)
	Input.action_release("stride")
	await wait_ticks(9)

func climb(direction: String, ticks: int) -> void:
	Input.action_press(direction)
	await wait_ticks(ticks)
	Input.action_release(direction)
	await wait_ticks(6)

func cross() -> void:
	await tap("use")
	await wait_ticks(22)

func leap(to: int) -> void:
	Input.action_press("jump")
	var before: float = p.position.x
	await walk(to,49)
	Input.action_release("jump")
	await wait_ticks(46 if absf(before-to)<35 else 25)

func jump_gap(right: bool) -> void:
	var action := "move_right" if right else "move_left"
	Input.action_press(action)
	await wait_ticks(8)
	Input.action_press("jump")
	await wait_ticks(48)
	Input.action_release("jump")
	Input.action_release(action)
	await wait_ticks(9)

func report(ok: bool,detail: String) -> bool:
	check(ok,detail)
	if not ok:
		print("Location ",g.current," ",p.position," HP ",p.health," mode ",g.mode)
		finish()
	return ok

func run() -> void:
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	await wait_ticks(6)
	await tap("accept")
	await wait_ticks(8)
	await walk(453)
	await climb("north",107)
	await walk(530)
	await cross()
	if not report(g.current=="loft","title to upper exit on foot"):
		return
	await leap(611)
	await walk(611)
	await climb("north",104)
	if not report(absf(p.position.y-474)<1,"Loft jump through scaffold and climb"):
		return
	await walk(556)
	await leap(482)
	await walk(429)
	await leap(353)
	await walk(330)
	await leap(245)
	await walk(108)
	if not report(absf(p.position.y-288)<2,"reach west plaster by chained jumps"):
		return
	await tap("attack")
	await wait_ticks(30)
	await cross()
	if not report(g.current=="cell","strike seal and enter cell"):
		return
	await cross()
	await walk(128)
	Input.action_press("south")
	await tap("jump")
	Input.action_release("south")
	await wait_ticks(74)
	await walk(313)
	await jump_gap(true)
	await walk(620)
	await cross()
	if not report(g.current=="nave","return by dropping, jumping the pit and descending"):
		return
	await walk(56)
	await cross()
	if not report(g.current=="market","Nave to Market"):
		return
	for i in [3,2]:
		await duel(g.foes[i],500)
		if not report(g.foes[i].hp==0,"fight east market sentry "+str(i)):
			return
	await walk(877)
	await jump_gap(false)
	if not report(p.position.x<772 and g.mode=="play","westward pit jump"):
		return
	for i in [0,1]:
		await duel(g.foes[i],500)
		if not report(g.foes[i].hp==0,"fight west market sentry "+str(i)):
			return
	await walk(315)
	await climb("north",105)
	await walk(214)
	await cross()
	if not report(g.items.has("key") and g.brass>=45,"climb to Foundry Key after earning brass"):
		return
	await walk(745)
	await jump_gap(true)
	await walk(1754)
	await cross()
	await walk(652)
	await tap("use")
	await tap("accept")
	await tap("move_right")
	await tap("accept")
	await tap("cancel")
	if not report(g.current=="nave" and g.level()==2,"backtrack, rest and spend earnings"):
		return
	await walk(1264)
	await cross()
	await cross()
	if not report(g.current=="court" and g.flags.has("gate"),"open keyway and enter Countercourt"):
		return
	for i in 3:
		await duel(g.foes[i],650)
		if not report(g.foes[i].hp<=0,"clear court opponent "+str(i)):
			return
	await walk(1448)
	await tap("use")
	await tap("cancel")
	await walk(1614)
	await cross()
	if not report(g.current=="kiln" and g.bound=="court","bind at second font and enter kiln"):
		return
	var pell = g.foes[0]
	await duel(pell,3000)
	await wait_ticks(70)
	report(g.mode=="victory" and g.items.has("shears"),"connected run to Pell victory")
	if not failed:
		finish()
