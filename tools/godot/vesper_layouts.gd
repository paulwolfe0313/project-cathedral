extends SceneTree

const DEMO := preload("res://scenes/demo/pilgrimage.tscn")
const DEST := "res://.godot/vesper-review/"
var g
var h
var checks := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool,msg: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ",msg)

func wait(n:=4) -> void:
	for i in n: await RenderingServer.frame_post_draw

func click(x,y,b:=MOUSE_BUTTON_LEFT) -> void:
	for pressed in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = Vector2(x,y)+h.position
		e.button_index = b
		e.pressed = pressed
		root.push_input(e,true)
		await wait(3)

func shot(id: String) -> void:
	var im := root.get_texture().get_image()
	verify(im.save_png(DEST+id+".png")==OK,"save "+id)

func mouse() -> void:
	await click(160,151)
	verify(g.mode=="title" and g.resume_data.is_empty(),"blank Continue inert")
	await click(165,230)
	verify(g.mode=="book" and g.page==4,"title to controls")
	await click(35,55,MOUSE_BUTTON_RIGHT)
	verify(g.mode=="title","back returns to title")
	await click(150,178)
	verify(g.mode=="play" and g.hero.swing_time<=0,"new game via mouse without attack")
	g.items = g.Gear.ITEMS.keys()
	g.book(0)
	await wait()
	await click(143,139)
	verify(h.book.selected()=="great" and g.gear.weapon=="blade","mouse item inspection")
	await click(516,290)
	verify(h.modal=="equip","mouse gear confirmation")
	await click(236,210)
	verify(h.modal=="" and g.gear.weapon=="blade","cancel by click")
	await click(515,290)
	await click(405,209)
	verify(g.gear.weapon=="great" and h.book.preview.kit.selected[5]==3,"equip updates preview")
	await click(314,25)
	verify(g.page==2,"mouse opens Rose")
	await click(284,210)
	verify(g.selected=="P2","select nearest pane by mouse")
	await click(288,215,MOUSE_BUTTON_WHEEL_UP)
	verify(g.zoom>1,"scroll glass")
	await click(435,24)
	await wait(20)
	await click(228,190)
	await wait(20)
	await click(537,261)
	verify(g.pins.has("nave"),"recenter and pin by mouse")
	await click(230,169,MOUSE_BUTTON_RIGHT)
	verify(g.mode=="play" and g.hero.rolling<=0 and g.hero.charge<=0 and g.hero.swing_time<=0,"right click close suppresses combat")

func layout(label: String) -> void:
	await wait(14)
	var native := root.get_texture().get_size()
	print(label," client ",root.size," render ",native," mode ",root.mode)
	verify(native.x>=640 and native.y>=360,label+" game area")
	verify(h.position.x>=0 and h.position.y>=0,label+" viewport offset")
	for i in 5:
		g.book(i)
		await wait(10)
		var good := true
		for child in h.strip.get_children():
			if child.position.x<0 or child.get_rect().end.x>640: good = false
		verify(good,label+" prompt row "+str(i))
		verify(h.book.size==Vector2(640,360),label+" page "+str(i))
		if i==2: shot("layout_"+label)

func run() -> void:
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	h = g.hud
	await wait(15)
	var desk := DisplayServer.screen_get_size()
	print("Desktop ",desk," controller IDs ",Input.get_connected_joypads())
	await mouse()
	g.begin(false)
	g.hero.inspect_safe = true
	g.items = g.Gear.ITEMS.keys()
	g.attributes = [3,3,2,3,2,2]
	g.Gear.apply_build(g)
	g.skills = ["E1","E2","B1","B2"]
	g.notice_time = 0
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_RIGHT_SHOULDER
	pad.pressed = false
	root.push_input(pad,true)
	await wait()
	verify(g.use_pad,"automatic Xbox prompts")
	for res in h.prefs.SIZES:
		if res.x>desk.x or res.y>desk.y:
			print("Outside display ",res)
			continue
		root.size = res
		await layout("window_"+str(res.y))
		verify(root.size==res,"client matches "+str(res))
	root.mode = Window.MODE_FULLSCREEN
	await layout("fullscreen")
	verify(root.mode==Window.MODE_FULLSCREEN,"native borderless")
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	await wait(8)
	print(checks," checks, ",failed," failed")
	quit(1 if failed else 0)
