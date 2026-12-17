extends "res://tests/demo_harness.gd"

const Studio := preload("res://scenes/tests/enemy_studio.tscn")
const Foe := preload("res://scripts/demo/opponent.gd")
const Motion := preload("res://scripts/demo/foe_motion.gd")
var studio

func _initialize() -> void:
	run.call_deferred()

func atlas(id: String) -> void:
	var m := Motion.new(id)
	var data: Dictionary = m.data
	var meta = JSON.parse_string(FileAccess.get_file_as_string(Motion.PATH+id+".json"))
	var bounds := Rect2(Vector2.ZERO,data.texture.get_size())
	var valid: bool = data.tags.size()>=16 and data.cells.size()==meta.frames.size()
	var clocks := true
	var contacts := true
	var full := Image.new()
	var page := Image.new()
	var src := FileAccess.get_file_as_bytes(Motion.PATH+id+".png")
	var compact := FileAccess.get_file_as_bytes(Motion.PATH+id+".page.png")
	valid = valid and full.load_png_from_buffer(src)==OK and page.load_png_from_buffer(compact)==OK
	var rebuilt := true
	var distinct := {}
	for tag in data.tags:
		var info: Dictionary = data.tags[tag]
		var ms := 0
		for frame in info.count:
			var i: int = info.start+frame
			m.seek(tag,float(ms)/info.ms)
			valid = valid and bounds.encloses(m.cell) and m.index==i and m.local==frame
			ms += int(meta.frames[i].duration)
			clocks = clocks and ms==info.times[frame+1]
			contacts = contacts and m.active==(tag in data.moves and frame>=7 and frame<=10)
			distinct[m.cell] = true
			var b: Dictionary = meta.frames[i].frame
			var rect := Rect2i(b.x,b.y,b.w,b.h)
			var cell := full.get_region(rect)
			var pixels := cell.get_used_rect()
			rebuilt = rebuilt and pixels.size==Vector2i(m.cell.size) and cell.get_region(pixels).get_data()==page.get_region(Rect2i(m.cell)).get_data()
	check(valid and distinct.size()==int(data.unique),id+" bounded atlas, complete tags and unique count")
	check(rebuilt,id+" every packed image matches master export")
	check(clocks,id+" individual cel durations and transitions")
	check(contacts,id+" exact active flags on frames 8-11")
	print("CELS ",id," ",data.unique,"/",data.cells.size()," tags ",data.tags.size())

func phase_tests(enemy) -> void:
	var id: String = enemy.kind
	var ok := true
	var tip_ok := true
	for tag in enemy.motion.data.moves:
		enemy.move = tag
		enemy.aim = p.position-Vector2(0,23)
		enemy.landed = false
		enemy.change_state("tell",.84)
		ok = ok and not enemy.has_contact(enemy.hit_zone())
		var count: int = g.fx.shots.size()
		enemy._release()
		if tag in Foe.SHOTS:
			tip_ok = tip_ok and g.fx.shots.size()==count+1 and g.fx.shots[-1][0]==enemy.world_at(enemy.motion.tip)
		for side in [-1,1]:
			enemy.face = side
			for i in 4:
				enemy.motion.segment(tag,7,11,float(i)/4.0)
				var endpoint: Vector2 = enemy.world_at(enemy.motion.tip)
				var at_tip := Rect2(endpoint-Vector2.ONE,Vector2(2,2))
				if tag not in Foe.SHOTS and tag not in Foe.SPELLS:
					ok = ok and enemy.has_contact(at_tip) and not enemy.has_contact(Rect2(0,-100,5,5))
					enemy.landed = true
					ok = ok and not enemy.has_contact(at_tip)
					enemy.landed = false
		enemy.change_state("recover",.8)
		ok = ok and not enemy.motion.active and not enemy.has_contact(enemy.hit_zone())
	check(ok,id+" contact follows mirrored cels, excludes tell, follow-through and repeat")
	if id in ["archer","sister","wraith"]:
		check(tip_ok,id+" projectile spawns at release marker")

func actor(id: String) -> void:
	studio.select(id)
	await wait_ticks(1)
	studio.reset()
	var enemy = studio.foe
	var visited := {}
	var aligned := true
	var locked := true
	var side := 0
	for tick in 280:
		await physics_frame
		visited[enemy.state] = true
		if enemy.state=="tell":
			if not side: side = enemy.face
			locked = locked and side==enemy.face and not enemy.motion.active
		elif enemy.state=="strike":
			locked = locked and side==enemy.face and enemy.motion.active
		elif enemy.state=="recover":
			break
		var chest: Vector2 = enemy.world_at(enemy.motion.heart)
		aligned = aligned and (enemy.intangible() or enemy.hurt_regions()[0].has_point(chest))
		aligned = aligned and enemy.position.x>=enemy.patrol.x and enemy.position.x<=enemy.patrol.y
	check(visited.has("tell") and visited.has("strike") and visited.has("recover") and locked,id+" natural windup, commitment and recovery "+str(visited.keys()))
	check(aligned,id+" live torso and territory")
	phase_tests(enemy)
	enemy.receive(3000,4)
	await wait_ticks(80)
	check(enemy.state=="dead" and enemy.motion.clip=="corpse" and not enemy.is_physics_processing(),id+" unique defeat then resting body")

func controls(key: Key,reverse:=false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.shift_pressed = reverse
	studio._input(event)

func situations() -> void:
	studio.select("archer")
	studio.encounter("archer","market",1240,1410)
	var archer = studio.foe
	await wait_ticks(13)
	p.position.x -= 13
	await wait_ticks(4)
	var aim: Vector2 = archer.aim
	await wait_ticks(15)
	p.position.x -= 26
	await wait_ticks(5)
	check(archer.state=="tell" and aim.x==1227 and archer.aim==aim,"archer tracks early motion, locks before release")
	studio.encounter("sentinel","market",490,605)
	var soldier = studio.foe
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(10,120)
	wall.position = Vector2(540,430)
	wall.add_child(shape)
	g.room.add_child(wall)
	await wait_ticks(3)
	await tap("attack")
	await wait_ticks(15)
	check(soldier.state=="investigate" and not soldier._clear(Vector2(501,451),Vector2(620,451)),"stone blocks sight but a strike can be heard")
	g.fx.arrow(Vector2(571,457),p.position-Vector2(0,24),12)
	await wait_ticks(18)
	check(g.fx.shots.is_empty() and soldier.position.x>544,"projectile and pursuit stop at stone")
	await wait_ticks(126)
	check(soldier.memory<=0 and soldier.state not in ["chase","strike","tell"],"lost contact expires")
	studio.encounter("guardian","cell",383,440)
	var guardian = studio.foe
	guardian.face = -1
	guardian.receive(20,.2)
	var defended: int = guardian.maximum-guardian.hp
	p.position.x = 479
	guardian.receive(20,.2)
	check(defended<20 and guardian.maximum-guardian.hp-defended>20,"Guardian exposes its back")
	studio.encounter("sister","cell",386,480)
	var sister = studio.foe
	var ally := Foe.new()
	ally.setup(g,"choir",["sentinel",545,440,602])
	g.room.add_child(ally)
	g.foes.append(ally)
	sister.move = "bless"
	sister._release()
	check(ally.blessed>0,"Sister can strengthen a nearby ally")
	sister.move = "shift"
	sister._release()
	var x: float = sister.position.x
	var untouchable: bool = sister.hurt_regions().is_empty()
	await wait_ticks(24)
	check(untouchable and absf(sister.position.x-x)>70 and not sister.hurt_regions().is_empty(),"blink reforms on walkable stone with punishable recovery")
	studio.encounter("antler","weir",390,616)
	var hart = studio.foe
	hart.active = true
	hart.phase = 2
	hart.cycle = 4
	hart._plan()
	hart._release()
	var gap: bool = hart.move=="needles" and g.fx.shots.size()==6
	for needle in g.fx.shots:
		gap = gap and absf(needle[0].x-hart.aim.x)>=24 and needle[1].y>0
	check(gap,"second-phase six-needle fan leaves the marked central lane open")

func run() -> void:
	studio = Studio.instantiate()
	root.add_child(studio)
	g = studio.game
	p = g.hero
	controls(KEY_T)
	controls(KEY_G)
	controls(KEY_N)
	controls(KEY_F)
	await wait_ticks(4)
	check(studio.geometry and studio.paused and studio.slow and studio.foe.face==-1 and studio.foe.motion.local==1,"inspection pause and forward step")
	controls(KEY_N,true)
	check(studio.foe.motion.local==0,"reverse step")
	controls(KEY_B)
	controls(KEY_C)
	controls(KEY_V)
	controls(KEY_P)
	controls(KEY_R)
	check(studio.testing and p.inspect_safe and g.save_path=="" and g.foes.size()==1 and not g.fx.enabled,"one disposable opponent, reset and effect switch")
	controls(KEY_P)
	controls(KEY_V)
	controls(KEY_G)
	for id in Foe.TITLES:
		atlas(id)
		await actor(id)
	await situations()
	studio.queue_free()
	await wait_ticks(3)
	await start()
	await wait_ticks(240)
	check(p.health==p.max_hp and g.fx.shots.is_empty(),"safe starting font")
	g.enter("market","nave")
	var fallen: String = g.foes[0].uid
	g.foes[0].receive(300,4)
	g.enter("nave","font")
	g.enter("market","nave")
	check(g.foes[0].uid!=fallen and g.fallen.has(fallen),"death preserved during traversal")
	g.enter("nave","font")
	g.use("font")
	g.enter("market","nave")
	check(g.foes[0].uid==fallen and g.foes[0].hp==54,"font restores regular population")
	g.enter("sump","weir")
	p.inspect_safe = true
	p.place(Vector2(1440,659))
	var fair := true
	var seen := {}
	for i in 320:
		await physics_frame
		var attackers := 0
		for foe in g.foes:
			if foe.kind=="hound" and foe.state in ["tell","strike"]:
				attackers += 1
				seen[foe.uid] = true
		fair = fair and attackers<=1
	check(fair and seen.size()==2,"both hounds commit independently without simultaneous attacks")
	g.enter("market","nave")
	var on_stone := true
	for i in 138:
		await physics_frame
		for foe in g.foes:
			on_stone = on_stone and foe._floor(foe.position.x) and absf(foe.position.y-foe.home_y)<2
	check(on_stone and g.foes.size()==6,"multiple active patrols retain floor and upper ledges")
	finish()
