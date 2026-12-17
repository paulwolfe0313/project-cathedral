extends SceneTree

const DEST := "res://.godot/vesper-review/"
var g
var p
var prefix := "after_"


func _initialize() -> void:
	run.call_deferred()

func shot(id: String) -> void:
	var im := root.get_texture().get_image()
	if im.get_size()!=Vector2i(640,360) or im.save_png(DEST+id+".png")!=OK:
		push_error("Failed native capture "+id)
		quit(1)

func frames(n: int) -> void:
	for i in n: await RenderingServer.frame_post_draw


func take(id: String, delay:=16) -> void:
	await frames(delay)
	shot(prefix+id)

func prepare() -> void:
	g.begin(false)
	g.enter("market","nave")
	p.inspect_safe = true
	p.place(Vector2(1168,479.8))
	g._track(0,true)
	g.intro = 0
	g.items = g.Gear.ITEMS.keys()
	g.brass = 268
	g.attributes = [3,2,1,2,1,2]
	g.skills = ["B1","B2","B3","E1","E2","EP","P1","P2","P3"]
	g.gear = {"weapon":"blade","armor":"plate","relic":"band"}
	for k in g.District.ROOMS: g.seen[k] = true
	for k in g.seen: g.survey[k] = 63
	g.survey.market = 47
	g.pins["court"] = [.42,.25]
	g.flags = {"gate":true,"lift":true,"seal":true,"boss.kiln.pell":true,"loot.key":true}
	g.Gear.apply_build(g)
	p.rest()
	p.health -= 31
	p.flasks = 2

func run() -> void:
	g = preload("res://scenes/demo/pilgrimage.tscn").instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	await take("title",44)
	prepare()
	await take("hud",32)
	g.award("key")
	await take("treasure")
	g.notice_time = 0
	for i in 5:
		g.book(i,true)
		if i==0: g.cursor = 2
		g.selected = "E3"
		await take(["inventory","character","rose","map","notes"][i])
		if i==3:
			g.zoom = 1.5
			g.hud.book.chart.focus()
			await take("detail",32)
	g.gear.weapon = "great"
	g.Gear.apply_build(g)
	g.book(0)
	await take("greatsword")
	g.book(1,true)
	await take("greatsword_sheet")
	g.cursor = 0
	for state in ["pause","settings","dead","victory"]:
		g.mode = state
		g.previous = "pause"
		g.cleared = "pell"
		g.transition = 1.35
		await take(state)
	for mode in ["confirm","credits"]:
		g.mode = mode
		g.cursor = 0
		await take(mode)
	g.gear.weapon = "blade"
	g.Gear.apply_build(g)
	g.enter("nave","font")
	g.use("font")
	await take("font")
	g.hud.arm("level","Raise Vitality for %d brass?" % g.price())
	await take("confirm_level")
	g.hud.modal = ""
	g.notice_time = 0
	g.book(2,true)
	g.hud.arm("skill","Light True Line for 1 point?")
	await take("confirm_skill")
	g.hud.modal = ""
	g.book(0)
	g.hud.arm("equip","Remove Keeper's Blade?")
	await take("confirm_gear")
	g.hud.modal = ""
	g.flags.erase("boss.kiln.pell")
	g.enter("kiln","court")
	p.place(Vector2(428,313.9))
	g._track(0,true)
	g.boss = g.foes[0]
	g.boss._engage()
	await take("intro")
	g.boss.phase = 2
	await take("boss",133)
	g.cleared = "antler"
	g.mode = "victory"
	await take("secret")
	quit()
