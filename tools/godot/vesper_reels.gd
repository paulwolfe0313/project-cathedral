extends SceneTree

# GL at 60 simulation ticks per second. Still frames are captured in live
# populated rooms. Individual bout reels use the matching isolated arena.
const DEST := "res://.godot/vesper-review/"
const STUDIO := preload("res://scenes/tests/enemy_studio.tscn")
var s
var g
var p

func _initialize() -> void:
	run.call_deferred()

func shot(id: String) -> void:
	var im := root.get_texture().get_image()
	if im.get_size()!=Vector2i(640,360) or im.save_png(DEST+id+".png")!=OK:
		push_error("Failed native capture "+id)
		quit(1)

func frames(n: int) -> void:
	for i in n: await RenderingServer.frame_post_draw

func stamp(id: String,n: int,step: int) -> void:
	var f := FileAccess.open(DEST+id+"/count.txt",FileAccess.WRITE)
	f.store_string("%d %d" % [n,step])
	f.close()
	print(id," ",n," frames")

func run() -> void:
	s = STUDIO.instantiate()
	root.add_child(s)
	g = s.game
	p = g.hero
	s.guide.visible = false
	s.set_process(false)
	await frames(8)
	var extra := "extra" in OS.get_cmdline_user_args()
	for which in range(7 if extra else 0,9):
		var id: String = ["reckless","deliberate","critical","wall","chase","spam","combo","shelter","heavy"][which]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST+id))
		if which==7:
			s.drill = -1
			s.encounter("archer","market",365,572)
			p.inspect_safe = false
			s.shutter = s.Screen.new()
			s.shutter.mount(Vector2(340,441),Vector2(5,78),"wood")
			g.room.add_child(s.shutter)
		elif which in [6,8]:
			s.drill = -1
			s.encounter("sentinel","market",370,686)
		else: s.practice(which)
		var released := -1
		var total := 144 if which<6 else 216
		var moves := []
		for i in total:
			var keys := []
			match which:
				0,5:
					if i%5<=1: keys.append("attack")
				1:
					if i in [3,4,68,69]: keys.append("attack")
					if i in [46,47]: keys.append("roll")
					if i>=64 and i<=69: keys.append("move_left")
				2:
					if i in [4,5]: keys.append("power")
					if i in [43,44]: keys.append("critical")
				3:
					if i==78: s.volley()
				6:
					if i==107: p.rest()
					if i in [8,9,22,23,109,110,170,171]: keys.append("attack")
					if i in [38,39,124,125]: keys.append("power")
				7:
					if released<0 and not g.fx.shots.is_empty(): released = i
					if released>=0 and i<released+23: keys.append_array(["move_left","stride"])
				8:
					if i==108: p.rest()
					if i in [10,11,37,38,120,121]: keys.append("power")
					if i in [148,149]: keys.append("attack")
			for a in ["attack","roll","move_left","stride","power","critical"]:
				if a in keys:
					if not Input.is_action_pressed(a): Input.action_press(a)
				else: Input.action_release(a)
			await frames(1)
			if p.form!="" and not p.form in moves: moves.append(p.form)
			if i%3==0: shot(id+"/%03d" % (i/3))
		print(id," ",moves," HP ",p.health," enemy ",s.foe.hp)
		if which==7: print("Stationary cover impacts ",s.shutter.impacts," hero ",p.position.x)
		stamp(id,total/3,3)
	quit()
