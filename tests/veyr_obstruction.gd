extends "res://tests/demo_harness.gd"
# The ordinary blade and barrier are borrowed for a single fileless collision fixture.
const DEST := "res://reviews/held_sea/4d4/motion/"
func _initialize() -> void:
	call_deferred("check_stop")

func still(id: String) -> void:
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(DEST+id+".png")==OK,id)

func check_stop() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	assert(DisplayServer.get_name()!="headless")
	await start()
	check(g.save_path.is_empty() and g.physical,"no slot")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	g.gear.weapon = "blade"
	g.Gear.apply_build(g)
	p.place(Vector2(944,301.8))
	p.facing = 1
	g._track(0,true)
	await wait_ticks(5)
	await tap("attack")
	var spark := false
	for tick in 47:
		await physics_frame
		if not spark and g.fx.contact_art.strikes.any(func(u): return u[0]==6):
			spark = true
			await still("bars")
	check(spark,"real metal edge")
	p.rest()
	p.place(Vector2(925,301.8))
	p.facing = 1
	g._track(0,true)
	await wait_ticks(5)
	await tap("roll")
	var jammed := false
	for tick in 35:
		await physics_frame
		if not jammed and g.fx.contact_art.blocked:
			jammed = true
			await still("blocked")
	check(jammed and p.position.x<975 and p.rolling<=0,"stopped on legal side")
	await finish()
