extends "res://tests/last_contact.gd"

# Same pose and camera, two renders. Debug never advances the combat clock.
func pair(label: String, actor) -> void:
	var hold: int = g.process_mode
	g.process_mode = Node.PROCESS_MODE_DISABLED
	var epoch: float = p.swing_time
	var cell: int = p.art.pose
	await snap(label)
	p.art.debug=true
	g.fx.geometry=true
	for item in [p.art,g.fx,actor.art]: item.queue_redraw()
	await process_frame
	await snap(label+"_debug")
	check(p.swing_time==epoch and p.art.pose==cell,label+" identical pose across renders")
	p.art.debug=false
	g.fx.geometry=false
	for item in [p.art,g.fx,actor.art]: item.queue_redraw()
	g.process_mode=hold

func keybeats(weapon: String) -> void:
	var actions := ["lead","return","heavy","miss"]
	if weapon=="cudgel": actions.append("inside")
	for method in actions:
		var strong: bool = method in ["heavy","inside"]
		var whiff: bool = method in ["miss","inside"]
		var name: String = ("wood" if weapon!="" else "hand")+"_"+method
		await reset(weapon)
		var spacing := 30 if method!="miss" else (59 if weapon!="" else 45)
		# The weighty overhand travels outside a close target. Keep that
		# original 30 px miss in the matrix alongside a 45 px connection.
		if method=="heavy" and weapon=="cudgel": spacing=45
		var f = spawn("archer",spacing)
		var hp: int = f.hp
		f.poise=18.
		f.maximum_poise=18.
		var action: int = p.action_id
		var pressed := -1
		var start := -1
		var observed := -1
		var active_start := -1
		var active_end := -1
		var after := -1
		var captured := false
		var cost := 0.
		var trace := []
		for step in 110:
			set_button("power",strong and step<26)
			if strong and step==26: pressed=step
			var use_light: bool = step==0 and not strong
			if method=="return" and p.action_id==action+1 and p.swing_time<.07 and p.queued=="":
				use_light=true
			set_button("attack",use_light)
			if use_light: pressed=step
			await physics_frame
			if p.action_id<=action+int(method=="return"): continue
			if start==-1:
				start=step
				hp=f.hp
				cost=100-p.stamina
			if p.active_contact():
				if active_start==-1: active_start=step
				active_end=step
				var edge: PackedVector2Array = p.live_edge
				trace.append([step-pressed,edge[0]-p.position,edge[1]-p.position,p.art.pose,f.hp,g.freeze])
				if f.hp<hp and observed==-1:
					observed=step
					print("HIT ",name," point ",p.strike_point," marker ",edge," contact cel ",p.art.pose)
				if not captured and (observed>=0 or (whiff and step>=active_start+(4 if strong else 2))):
					await pair(name,f)
					captured=true
			if p.swing_time+p.recovering<=0 and start>=0:
				after=step
				break
		check(captured and active_start>=start and after>active_end,name+" complete action")
		check((observed<0 and hp==f.hp) if whiff else (observed>=active_start and hp>f.hp),name+" outcome")
		var entry = {"weapon":weapon,"input":method,"spacing":spacing,"start":start-pressed,
			"active":[active_start-pressed,active_end-pressed],"touch":observed-pressed if observed>=0 else -1,
			"after":after-pressed,"loss":hp-f.hp,"stamina_spent":cost,"tips":trace}
		print("WINDOW ",JSON.stringify(entry))
		data.append(entry)
		Input.action_release("attack")
		Input.action_release("power")

func other_conditions() -> void:
	await reset("")
	p.hit(9,-1,"cudgel",p.position-Vector2(0,40))
	await wait_ticks(7)
	await snap("compression")
	await reset("")
	await tap("jump")
	await wait_ticks(6)
	var before: float=p.velocity.y
	p.hit(11,-1,"cudgel",p.position-Vector2(0,44))
	check(before<0 and p.velocity.y==before and p.hurt_high,"airborne hit retains vertical momentum")
	await wait_ticks(6)
	await snap("airborne")
	await reset("")
	p.ladder=[407,100,500]
	p.velocity=Vector2.ZERO
	p.hit(11,1,"cudgel",p.position-Vector2(0,20))
	check(p.ladder.is_empty() and p.velocity.y==0 and p.hurt_side==1,"ladder contact releases with no vertical launch")
	await wait_ticks(7)
	await snap("rear")
	await reset("")
	var f = spawn("archer",30)
	g.hud.prefs.values[4]=true
	f.receive(5,.24)
	check(f.art.material and f.art.material.get_shader_parameter("amount")<=.25,"subdued reduced-motion flash")
	await snap("reduced")
	g.hud.prefs.values[4]=false
	g.mode="pause"
	await wait_ticks(6)
	check(f.art.material!=null,"pause holds simulation")
	g.mode="play"
	await wait_ticks(8)
	check(not f.art.material,"no flash left after release")
	f.receive(5,.24)
	var old=weakref(f.art)
	g.enter("nave","font")
	await wait_ticks(8)
	check(old.get_ref()==null and g.fx.highlights.is_empty() and g.fx.streaks.is_empty(),"room change discards contact material and particles")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args)
	g=DEMO.instantiate()
	g.save_path=""
	root.add_child(g)
	g.resume_data={"items":["cudgel"],"gear":{"weapon":"","armor":"","relic":""},"flags":{"intake.lot":true},"bound":"nave"}
	g.begin(true)
	p=g.hero
	g.settings[0]=false
	g.settings[1]=false
	g.sound.muted.Master=true
	pictures=DisplayServer.get_name()!="headless"
	scale="double_" if DisplayServer.window_get_size().x>800 else ""
	check(g.current=="nave" and g.physical and g.save_path.is_empty() and g.hud.prefs.path.is_empty(),"isolated campaign")
	await keybeats("")
	await keybeats("cudgel")
	await other_conditions()
	if pictures:
		var detail := FileAccess.open(OUT+scale+"windows.json",FileAccess.WRITE)
		detail.store_string(JSON.stringify(data,"\t"))
		detail.close()
	g.sound.stop_all()
	await wait_ticks(25)
	await finish()
