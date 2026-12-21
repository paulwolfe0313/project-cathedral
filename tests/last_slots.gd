extends "res://tests/last_route.gd"
# One step per process, through Pilgrimage's actual title and --last-slot resolver.
# No preferences, personal slots or older laboratories are eligible.
const Store = preload("res://scripts/demo/chronicle.gd")
const LAB5 := "res://reviews/held_sea/4d5/lab/"
var private_slot := ""
var seal_file := ""
var phase5 := -1

func authorized() -> bool:
	var a := OS.get_cmdline_user_args()
	if DisplayServer.get_name()!="headless" or "--trial" not in a or "--intake" not in a: return false
	var n := ""
	for opt in a:
		if opt in ["--intake","--trial"]: continue
		if opt.begins_with("--last-slot=") and n.is_empty():
			n = opt.trim_prefix("--last-slot=")
		elif opt.begins_with("--disk-step=") and phase5==-1:
			var digit := opt.trim_prefix("--disk-step=")
			if not digit.is_valid_int(): return false
			phase5 = digit.to_int()
		else:
			return false
	if not n.is_valid_int() or n.length()>8 or n.to_int()<1 or n!=str(n.to_int()) or phase5 not in range(22): return false
	var folder := LAB5+n
	private_slot = folder+"/character.json"
	seal_file = folder+"/last_slots.test"
	if phase5==0: return not DirAccess.dir_exists_absolute(folder)
	return FileAccess.file_exists(seal_file) and FileAccess.get_file_as_string(seal_file)=="last_slots:"+n+":"+str(phase5)

func complete() -> void:
	if failed==0:
		var stamp_file := FileAccess.open(seal_file,FileAccess.WRITE)
		stamp_file.store_string("last_slots:"+private_slot.get_base_dir().get_file()+":"+str(phase5+1))
		stamp_file.close()
	release()
	g.sound.stop_all()
	await finish()

func inspect_facts() -> void:
	var f: Dictionary = g.flags
	var live: bool = phase5>=2
	var down: bool = phase5>=4
	var owns: bool = phase5>=6
	var open: bool = phase5>=11
	var unarmed: bool = not owns or phase5 in [7,8,9]
	check(g.mode==("play" if live else "collection"),"safe mode after load")
	check(f.get("last.revision")==1 and g.current=="intake","fresh opening revision in campaign")
	check(g.intake.has("wicket")==live and g.intake.barriers.has("wicket")!=live,"wicket collision")
	check(g.intake.has("subdued")==down and (foe.hp==0)==down and (foe.state=="down")==down,"one living or grounded guard")
	check(g.intake.has("keys")==owns and g.intake.has("cudgel")==owns and g.items.count("cudgel")==int(owns),"one coherent grant")
	check(g.gear.weapon==("" if unarmed else "cudgel") and p.art.kit.selected[5]==(0 if unarmed else 6),"wear and artwork reflect saved choice")
	check(g.intake.has("service")==open and g.intake.barriers.has("service")!=open,"west gate collision")
	check(not g.second.has("keyring") and g.second.has("drawer")== (phase5>=12) and g.second.has("slip")== (phase5>=12),"optional evidence independent of every lock")
	check(g.intake.has("mara")== (phase5>=13) and g.intake.has("shutter")== (phase5>=13),"Mara choice and shutter")
	check(p.flask_capacity==(2 if phase5>=14 else 0) and p.flasks==p.flask_capacity,"capacity restored")
	check(g.bound==("witness" if phase5>=15 else "lot47"),"checkpoint "+str(g.bound))
	check(g.intake.has("dead")== (phase5>=16) and g.intake.has("pass")== (phase5>=17),"independent Watchman and pass")
	check(g.intake.has("bridge")== (phase5>=17) and g.intake.barriers.has("socket")== (phase5<17),"bridge and east gap")
	check((g.intake.watch!=null)==(open and phase5<16) and g.brass==(38 if phase5>=16 else 0),"later officer and one reward")
	if live:
		check(p.is_on_floor() and p.health==p.max_hp and p.stamina==p.max_sp and p.hurt==0 and p.rolling<=0 and not p.story_locked,"safe standing spawn")
		check(not dir.intro and g.second.has("heard.collect0.1") and not g.second.has("heard.collect5.1"),"only presented dialogue remembered")
	if down:
		check(int(foe.position.x)==int(f["last.rest_x"]) and foe.face==(1 if f["last.right"] else -1),"body in place")

func stage5(at: Vector2) -> void:
	p.place(at-Vector2(0,.18))
	await wait_ticks(7)

func act5(at: Vector2,expected: String,ticks:=88) -> void:
	await stage5(at)
	check(g.room.near(p.position)==expected,"prompt "+expected+" at staged "+str(p.position))
	if failed: return
	await tap("use")
	await wait_ticks(ticks)
	check(not g.save_failed,"no error from "+expected)

func loss5(frames: int) -> void:
	var prev = g.intake.last.guard
	for k in 140:
		if g.playing() and not p.inspect_safe and p.invulnerable<=0 and not p.story_locked: break
		await physics_frame
	print("LETHAL PROBE ",g.mode," hp=",p.health," inv=",p.invulnerable," inspect=",p.inspect_safe," lock=",p.story_locked)
	p.hit(1000,1)
	check(g.mode=="dead" and p.health==0,"scripted lethal contact")
	await wait_ticks(frames)
	dir=g.intake.last
	foe=dir.guard
	check(g.mode=="play" and p.health==p.max_hp and not dir.intro and p.is_on_floor() and not is_instance_valid(prev),"retry rebuilt actors")
	check(not p.story_locked and p.hurt<=0 and not p.inspect_safe,"controls returned")

func drive5() -> void:
	match phase5:
		0:
			await wait_ticks(160)
			check(dir.spoken==0 and not g.intake.has("wicket"),"quit during first question")
		1:
			check(dir.elapsed<16 and not g.intake.has("keys"),"interrupted intro restarts at source")
			await follow_intro(340)
		2:
			await loss5(84)
			check(foe.hp==40 and g.foes.size()==1 and g.items.is_empty(),"ready on pre-duel retry")
		3:
			await fight(false)
			check(g.room.near(foe.position)=="search","unclaimed body remains searchable")
		4:
			await stage5(Vector2(956,302))
			check(g.room.near(p.position)=="fragment" and not g.intake.has("keys"),"leave body unclaimed")
			await stage5(foe.position+Vector2(13,0))
			check(g.room.near(p.position)=="search","return to body without searching")
			var original := FileAccess.get_sha256(private_slot)
			var rejected := private_slot.get_base_dir()+"/absent/refuse.json"
			g.save_path = rejected
			await tap("use")
			check(g.save_failed and not FileAccess.file_exists(rejected) and FileAccess.get_sha256(private_slot)==original,"denied search write kept primary intact")
			check(g.items.count("cudgel")==1 and g.intake.has("keys"),"failed disk write keeps coherent live grant")
			g.save_path=private_slot
		5:
			await act5(foe.position+Vector2(14,0),"search",0)
			check(g.intake.action=="search" and g.intake.has("keys") and g.gear.weapon=="cudgel","transaction durable before animation ends")
			for k in 4: await tap("use")
			check(g.items.count("cudgel")==1 and g.intake.action=="search","spam input cannot duplicate")
		6:
			check(g.room.near(foe.position)!="search","hook stays empty")
			g.equip("cudgel")
			check(g.gear.weapon=="" and g.items.has("cudgel"),"unequip without losing key")
		7:
			await loss5(130)
			check(foe.hp==0 and g.gear.weapon=="" and g.intake.has("keys") and g.intake.barriers.has("service"),"pre-Seal death keeps KO and unequip")
		8:
			await act5(Vector2(751,302),"service",16)
			check(g.intake.action=="service" and g.intake.barriers.has("service") and not g.intake.has("service"),"quit during turn before commit")
		9:
			check(dir.service==0 and g.intake.action=="","partial unlock rolls back")
			g.equip("cudgel")
			check(g.gear.weapon=="cudgel" and g.items.count("cudgel")==1,"manually re-equip")
		10:
			await act5(Vector2(751,302),"service")
			check(g.intake.has("service") and not g.intake.barriers.has("service"),"service lock released")
			await move_to(683)
			check(p.position.x<720,"cross from east")
			await move_to(822)
			check(p.position.x>790 and not g.intake.has("mara"),"return from west without rescue")
		11:
			await act5(Vector2(949,302),"fragment",95)
			check(g.second.has("slip") and not g.second.has("keyring"),"evidence committed independently")
		12:
			await act5(Vector2(828,302),"mara")
			check(g.intake.has("mara"),"Mara rescued later")
		13:
			await stage5(Vector2(395,920))
			check(g.room.near(p.position)!="cudgel","no duplicate wood")
			await act5(Vector2(479,920),"vial")
			check(p.flasks==2 and g.bound=="lot47","Cell still fallback after Vial")
		14:
			await act5(Vector2(830,920),"witness")
			check(g.bound=="witness","Seal bound")
			await tap("use")
			check(g.hud.modal=="witness" and g.hud.answer==0,"rest defaults to cancel")
			await tap("move_right")
			await tap("accept")
			await wait_ticks(48)
			check(g.from_font and g.mode=="book","rest and refill before reload")
		15:
			p.flasks=0
			await loss5(140)
			check(p.flasks==2 and p.position.distance_to(Vector2(830,920))<2,"death returns refilled to Seal")
			for k in 1500:
				if g.intake.watch.lower: break
				await physics_frame
			check(g.intake.watch.lower,"patrol reached gallery independently")
			g.intake.watch.receive(10000,10000.0)
			await wait_ticks(8)
			check(g.intake.has("dead") and g.brass==38 and not g.intake.has("pass"),"staged officer defeat recorded before pass")
		16:
			await act5(g.intake.pass_pos,"pass")
			await act5(Vector2(1526,302),"gate")
			await act5(Vector2(1340,302),"winch",205)
			check(g.intake.has("bridge") and g.intake.barriers.is_empty(),"all earned gates and bridge")
		17:
			await act5(Vector2(1446,302),"office",60)
			check(g.current=="office","entered Office by live prompt")
			g.enter("intake","office")
			await wait_ticks(12)
			await stage5(Vector2(937,302))
			check(g.intake.has("wicket") and g.intake.last.guard.state=="down" and g.gear.weapon=="cudgel","staged return to XLVII")
			g.save_now()
		18:
			check(g.seen.has("office") and Store.primary_ok(private_slot+".bak"),"Office memory and backup")
			# Deliberately damage this throwaway slot only after preserving its own backup.
			g.save_now()
			write_test5("{")
		19:
			check(g.recovered and not Store.primary_ok(private_slot),"current slot recovers from its own backup")
			g.save_now()
			check(Store.primary_ok(private_slot) and not g.save_failed,"backup recovery writes good primary")
		20:
			write_test5('{"version":99}')

func write_test5(value: String) -> void:
	assert(phase5 in [18,20] and private_slot.begins_with(LAB5) and g.save_path==private_slot and FileAccess.file_exists(seal_file) and Store.primary_ok(private_slot+".bak"))
	var file := FileAccess.open(private_slot,FileAccess.WRITE)
	file.store_string(value)
	file.close()

func run() -> void:
	if not authorized():
		check(false,"fresh numeric --last-slot, --disk-step and explicit trial required")
		await finish()
		return
	assert(private_slot.begins_with(LAB5) and Store.review_run())
	flags = OS.get_cmdline_user_args()
	g=DEMO.instantiate()
	root.add_child(g)
	p=g.hero
	await wait_ticks(8)
	check(g.save_path==private_slot and g.hud.prefs.path.is_empty() and g.mode=="title" and g.physical,"isolated production title step "+str(phase5))
	if failed:
		await finish()
		return
	print("DISK ",phase5," ",private_slot," ",g.cursor," ",g.protected_slot)
	if phase5==21:
		var h := FileAccess.get_sha256(private_slot)
		await tap("accept")
		check(g.mode=="title" and g.protected_slot and Store.future(private_slot) and not Store.write(private_slot,g),"future version protected over valid backup")
		check(h==FileAccess.get_sha256(private_slot),"unsupported version untouched")
		await complete()
		return
	check((g.cursor==1 and g.resume_data.is_empty()) if phase5==0 else (g.cursor==0 and not g.resume_data.is_empty()),"New Game or Continue correctly available")
	if failed:
		await finish()
		return
	if phase5==3:
		await tap("south")
		await tap("accept")
		check(g.mode=="confirm" and g.cursor==0,"overwrite defaults to No")
		await tap("accept")
		check(g.mode=="title" and g.cursor==0,"cancel returns to Continue")
	await tap("accept")
	await wait_ticks(6)
	check(g.current=="intake" and g.intake!=null and g.intake.last!=null,"revised campaign loaded")
	if failed:
		await finish()
		return
	dir=g.intake.last
	foe=dir.guard
	started=Engine.get_physics_frames()
	print("STATE ",phase5," ",g.bound," ",g.mode," ",p.position," ",foe.state," ",g.flags)
	inspect_facts()
	if not failed: await drive5()
	if phase5 not in [4,18,20]:
		check(not g.save_failed and Store.primary_ok(private_slot),"valid durable snapshot")
	var data := Store.load_slot(private_slot)
	if not data.is_empty():
		for item in ["age","pose","fraction","intro","attack","hp","immunity","flash","actor","guard","velocity","timer"]:
			check(not data.has(item) and not data.flags.has("last."+item),"no transient "+item)
	await complete()
