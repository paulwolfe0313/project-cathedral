extends "res://tests/demo_harness.gd"

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for version in 4:
		g = DEMO.instantiate()
		g.set_meta(&"trial_variant",version)
		g.save_path = ""
		root.add_child(g)
		g.begin(false)
		p = g.hero
		for foe in g.foes: foe.set_physics_process(false)
		await wait_ticks(4)
		for skip in [false,true]:
			g.skills = ["P4"] if skip else []
			g.Gear.apply_build(g)
			p.place(Vector2(641,499.8))
			p.rest()
			p.facing = 1
			await wait_ticks(4)
			p.invulnerable = 0
			var start_x: float = p.position.x
			Input.action_press("roll")
			var moving := 0
			var protected := 0
			var locked := 0.0
			for tick in range(1,40):
				await physics_frame
				if tick==1: Input.action_release("roll")
				if p.rolling>0:
					moving += 1
					locked = p.position.x-start_x
				if p.invulnerable>0: protected += 1
				if not skip and tick<=31:
					print("ROLL ",version," tick ",tick," x ",snapped(p.position.x-start_x,.01)," velocity ",p.velocity.x," inv ",int(p.invulnerable>0)," pose ",p.art.clip," ",1+p.art.pose-p.art.first_pose)
			print("RESULT ",version," skip ",skip," moving ",moving," protected ",protected," locked ",locked," settled ",p.position.x-start_x," stamina ",p.stamina)
			check(protected==(14 if skip else 17),"protection ticks")
			check(moving==[20,20,24,22][version],"roll ticks")
			check(absf(locked-p.ROLL_DISTANCE)<.01,"same roll distance")
			if version>=2: check(absf(p.position.x-start_x-locked)<.01,"no coast")
		if "--original-only" in OS.get_cmdline_user_args(): break
		if version<3:
			g.queue_free()
			await wait_ticks(4)
	finish()
