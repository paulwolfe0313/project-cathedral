extends "res://tests/demo_harness.gd"
# Fileless miss sweeps, sampled in process order with the promoted actor and a fixed root.
# This does not replay legal input chains or collect a fictitious damage result.
const DEST := "res://reviews/held_sea/4d4/motion/"
const HANDS := ["","blade","shears","great","knife","tine","cudgel"]

func _initialize() -> void:
	call_deferred("audit")

func audit() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	await start()
	check(g.save_path.is_empty(),"fileless controller")
	g.enter("office","intake")
	p.place(Vector2(339,299.8))
	await wait_ticks(4)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	var csv := FileAccess.open(DEST+"windows.csv",FileAccess.WRITE)
	csv.store_line("weapon,form,side,span_seconds,speed,stamina_base,first_visible_tick,commit_14pct,first_active_tick,first_active_cel,last_active_tick,last_active_cel,swing_end,post_miss_ready_tick,maximum_tip_from_pivot")
	for id in HANDS.size():
		g.gear.weapon = HANDS[id]
		g.Gear.apply_build(g)
		p.sync_equipment()
		check(p.art.kit.selected[5]==id,"weapon "+str(id))
		for form in p.Forms.DATA:
			var move: Array = p.Forms.DATA[form]
			for side in [-1,1]:
				p.facing = side
				p.swing_time = float(move[0])/p.speed_factor+p.Forms.windup_delta(id,form)
				p.swing_total = p.swing_time
				p.whiff_duration = maxf(.016,float(move[6])/p.speed_factor+p.Forms.miss_delta(id,form))
				p.swing_heard = true
				p.missed = false
				p.airborne = form in ["plunge","air_cut"]
				p.attack_line = -1 if form=="rise" else 1 if form=="plunge" else 0
				p.heavy = form in ["heavy","sundering","judgement","pierce","plunge","rake"]
				p.form = form
				p.recovering = 0
				p.struck.clear()
				var first := -1
				var last := -1
				var commit := -1
				var a := -1
				var b := -1
				var maximum := 0.
				var tick := 0
				while p.swing_time>0 and tick<110:
					tick += 1
					p._attack_step(1./60.)
					if p.swing_time<=0: break
					if commit<0 and p.art.phase>=.14: commit = tick
					if p.active_contact():
						if first<0:
							first = tick
							a = p.art.pose
						last = tick
						b = p.art.pose
						var edge: PackedVector2Array = p.edge()
						if edge.size()>1: maximum = maxf(maximum,edge[1].distance_to(edge[0]))
				if first<=0 or tick>=110 or last<first or p.recovering<=0:
					check(false,"window "+form+" / "+str(id))
				var free := tick
				while p.recovering>0 and free<150:
					free += 1
					p.recovering = maxf(0,p.recovering-1./60.)
				csv.store_line("%s,%s,%d,%.6f,%.3f,%d,1,%d,%d,%d,%d,%d,%d,%d,%.3f"%["empty" if id==0 else HANDS[id],form,side,p.swing_total,p.speed_factor,move[1],commit,first,a,last,b,tick,free,maximum])
	csv.close()
	print(2*HANDS.size()*p.Forms.DATA.size()," isolated miss traces")
	await finish()
