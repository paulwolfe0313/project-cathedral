extends SceneTree

# GL at 60 simulation ticks per second. Still frames are captured in live
# populated rooms. Individual bout reels use the matching isolated arena.
const DEST := "res://.godot/watch-review/"
const STUDIO := preload("res://scenes/tests/enemy_studio.tscn")
const BOUTS := {
	"sentinel":["market",563,626], "archer":["market",1481,1642],
	"guardian":["cell",354,439], "penitent":["sump",173,265],
	"halberdier":["court",1017,1116], "sister":["cell",357,498],
	"hound":["sump",1365,1459], "wraith":["loft",673,808],
	"pell":["kiln",380,539], "antler":["weir",410,651]}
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

func stills() -> void:
	await frames(19)
	shot("studio")
	s.select("halberdier")
	s.geometry = true
	g.fx.geometry = true
	s.paused = true
	s.foe.motion.segment("thrust",7,11,.35)
	s._preview()
	await frames(2)
	shot("geometry")
	s.geometry = false
	s.guide.visible = false
	s.set_process(false)
	g.visible = true
	g.hud.visible = true
	p.art.visible = true
	p.inspect_safe = true
	for row in [["market","nave",1168,480],["court","nave",1043,480],["sump","weir",255,660],["loft","court",857,348],["cell","loft",242,308],["nave","market",179,500]]:
		g.enter(row[0],row[1])
		p.place(Vector2(row[2],row[3]-.2))
		g._track(0,true)
		g.intro = 0
		await frames(31)
		shot("room_"+row[0])

func drink() -> void:
	s.guide.visible = false
	s.set_process(false)
	g.visible = true
	g.hud.visible = true
	p.art.visible = true
	g.enter("nave","font")
	g.intro = 0
	p.place(Vector2(741,499.8))
	g._track(0,true)
	p.health = 34
	await frames(35)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST+"drink"))
	for i in 111:
		if i==9: Input.action_press("drink")
		if i==12: Input.action_release("drink")
		await frames(1)
		if i%3==0: shot("drink/%03d" % (i/3))
	stamp("drink",37,3)

func button(key: String,on: bool) -> void:
	if on: Input.action_press(key)
	else: Input.action_release(key)

func bout(id: String) -> void:
	var row: Array = BOUTS[id]
	s.encounter(id,row[0],row[1],row[2])
	s.guide.visible = false
	s.set_process(false)
	var enemy = s.foe
	var boss: bool = enemy.boss
	var second := -1
	var n := 0
	var step := 5 if boss else 4
	var seen := {}
	var folder := DEST+id
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if boss:
		g.attributes = [3,1,3,1,0,0]
		g.skills = ["B1","B2","B3","E1","E2","E3","E4"]
		for key in ["great","plate","band"]:
			g.award(key)
			g.equip(key)
		g.Gear.apply_build(g)
		p.rest()
	for i in (2400 if boss else 219):
		var dx: float = enemy.position.x-p.position.x
		var walk: bool = absf(dx)>51 or dx*p.facing<0
		if boss:
			if second<0 and enemy.phase==2: second = i
			button("move_right",walk and dx>0 and i>130)
			button("move_left",walk and dx<0 and i>130)
			button("attack",absf(dx)<68 and i%9==0 and i>155 and second<0)
			button("roll",enemy.state=="tell" and enemy.timer<.115 and i>140)
		else:
			button("move_right",i>=132 and dx>0 and walk)
			button("move_left",i>=132 and dx<0 and walk)
			button("attack",i>=151 and absf(dx)<60 and i%19==0)
			button("roll",i==93 and id in ["archer","sister","halberdier"])
		await frames(1)
		seen[enemy.motion.clip] = true
		if i%step==0 and (not boss or i<246 or second>=0):
			shot(id+"/%03d" % n)
			n += 1
		if second>=0 and i-second>283: break
	for action in ["move_right","move_left","roll","attack"]:
		Input.action_release(action)
	stamp(id,n,step)
	print("POSES ",id," ",seen.keys()," phase ",enemy.phase)
	if boss and second<0: push_error("Phase two missing for "+id)

func run() -> void:
	s = STUDIO.instantiate()
	root.add_child(s)
	g = s.game
	p = g.hero
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or "rooms" in args: await stills()
	if args.is_empty() or "drink" in args: await drink()
	for id in BOUTS:
		if args.is_empty() or id in args: await bout(id)
	quit()
