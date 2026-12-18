extends "res://tests/demo_harness.gd"

const Rehearsal := preload("rusk_driver.gd")
const OUT := "res://reviews/held_sea/4d4/rusk/"
var f
var args := OS.get_cmdline_user_args()
var pilot = Rehearsal.new()
var title := "yard"
var history := []
var beginning: int
var gate_tick: int

var keys := {}
var chapter := []

func freeze_image(id: String) -> void:
	if DisplayServer.get_name()=="headless" or keys.has(id): return
	keys[id] = true
	chapter.append([Engine.get_physics_frames()-beginning,id])
	RenderingServer.frame_post_draw.connect(func():
		var im := root.get_texture().get_image()
		if im.get_width()!=640: im.resize(640,360,Image.INTERPOLATE_NEAREST)
		im.save_png(OUT+title+"_"+id+".png")
		im.resize(1280,720,Image.INTERPOLATE_NEAREST)
		im.save_png(OUT+title+"_"+id+"@2.png")
	,CONNECT_ONE_SHOT)

func document_tick() -> void:
	if f.preview:
		if f.state in ["ledger","demo","listen","recognize","order","brake"] and f.cinema_t>.54: freeze_image(f.state)
		return
	if f.state=="ready": freeze_image("response")
	if f.state=="tell" and f.elapsed+2>=f.span: freeze_image("warning_"+f.move)
	if f.state=="strike" and f.elapsed==int(f.span*.5): freeze_image("strike_"+f.move)
	if f.flying and absf(f.projectile.x-p.position.x)<72: freeze_image("cast")
	if p.low_slide and p.roll_tick>=7: freeze_image("under")
	if f.state=="pin" and f.elapsed==6: freeze_image("pin"+str(f.pin_count))
	if f.state=="phase" and f.elapsed==29: freeze_image("phase")
	if f.state=="turn" and f.elapsed==10: freeze_image("turn")
	if f.state=="stun" and f.elapsed==36: freeze_image("break")
	if p.healing>0 and p.healing<.88: freeze_image("sip")
	if f.plate>=0 and f.scales.age==50: freeze_image("drop")
	if f.plate>=0 and f.scales.age==26: freeze_image("latch")
	if f.hp<=0: freeze_image("death")

func _initialize() -> void:
	go.call_deferred()

func arena() -> void:
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	p = g.hero
	f = g.second.rusk
	beginning = Engine.get_physics_frames()
	check(g.current=="yard" and g.save_path=="" and g.physical and f!=null,"disposable yard")
	if not f: return
	for t in 1800:
		if not f.preview: break
		document_tick()
		await physics_frame
	gate_tick = Engine.get_physics_frames()
	check(not f.preview and g.playing() and not p.inspect_safe,"no immunity after control returns")
	check(p.health==p.max_hp and p.flasks==2 and g.gear.weapon=="cudgel","unmodified baseline loadout")
	print("START hp=",p.health," stamina=",p.stamina," x=",p.position.x," face=",p.facing," gear=",g.gear," body=",f.position," control=",gate_tick-beginning)

func duel_run() -> void:
	var count := 0
	var previous := ""
	for t in 4400:
		if f.hp<=0 or p.health<=0: break
		if "--passive" in args: pilot.buttons(f.tick,1 if f.tick==68 else 0,"roll" if f.tick==68 else "")
		elif "--static" not in args: pilot.step(g)
		await physics_frame
		document_tick()
		var step: String = f.state+"-"+f.move
		if "--detail" in args and ((t%10==0 and g.playing()) or step!=previous):
			print("STEP %d %s %d | %.1f<%.1f>%.1f %.1f %s %.2f %.2f %s %.2f | %d v %d"%[f.tick,step,f.elapsed,p.position.x,f.aim.x,f.position.x,p.stamina,p.form,p.swing_time,p.rolling,p.body_stop,p.charge,p.health,f.hp])
		previous = step
		while count<f.events.size():
			var row: Dictionary = f.events[count]
			count += 1
			var note := "%d %s %s %s  %d < %d > %d  hp %d v %d  sp %d  p.%s"%[row.at,row.event,row.move,row.state,row.player,row.aim,row.x,row.hero_hp,row.hp,p.stamina,p.form]
			print("DUEL ",note)
			history.append([Engine.get_physics_frames()-beginning,note])
	pilot.release()
	if p.health>0:
		await wait_ticks(98)
		freeze_image("victory")
		await wait_ticks(50)
	var result := "%s  handoff %d  spans %d  hp %d  flasks %d  boss %d  pins %d  slide %s  attacks %s"%[title,gate_tick-beginning,Engine.get_physics_frames()-beginning,p.health,p.flasks,f.hp,f.pin_count,pilot.used_slide,str(f.history)]
	print("RESULT ",result)
	var name := title
	for a in args:
		if a.begins_with("--take=") and a.trim_prefix("--take=").is_valid_filename():
			name = a.trim_prefix("--take=")
	var out := FileAccess.open(OUT+name+".json",FileAccess.WRITE)
	out.store_string(JSON.stringify({"result":result,"events":f.events,"actions":pilot.actions,"times":history,"stills":chapter},"\t"))
	out.close()
	if "--passive" in args or "--static" in args:
		check(p.health==0,"passive entrant eventually dies")
		return
	check(f.hp==0 and p.health>0 and g.second.has("dead"),"real victory")
	check(f.pin_count==0 if pilot.stone else f.pin_count>=1,"trap strategy")
	if pilot.pin_heal: check(p.flasks==1,"legitimate full drink")

func go() -> void:
	if not "--trial" in args or not "--intake" in args or ("--count=retry" not in args and "--count=yard" not in args):
		push_error("Use -- --trial --intake --count=retry or --count=yard")
		quit(2)
		return
	pilot.stone = "--stone" in args
	pilot.pin_heal = "--heal" in args
	title = "stone" if pilot.stone else "yard"
	await arena()
	if f: await duel_run()
	await finish()