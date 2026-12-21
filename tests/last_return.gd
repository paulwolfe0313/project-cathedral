extends "res://tests/last_route.gd"
# Review only. Start a live, interactive copy at the same state as the
# continuous run. A verified fixture contains flags and no stored transforms.
func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not ("--trial" in args and "--intake" in args and "--last-return" in args):
		quit(2)
		return
	var file := OUT5+"end_of_walk.json"
	if not FileAccess.file_exists(file):
		quit(2)
		return
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	current_scene = g
	p = g.hero
	await wait_ticks(3)
	g.resume_data = g.Chronicle.load_slot(file)
	if g.resume_data.is_empty() or g.save_path!="" or g.hud.prefs.path!="":
		quit(2)
		return
	g.begin(true)
	g.enter("intake","lot47")
	p.facing = -1
	await wait_ticks(8)
	check(g.intake.has("service") and g.intake.has("bridge") and g.intake.last.guard.hp==0 and p.art.kit.selected[5]==6 and not g.intake.barriers.has("wicket"),"interactive no-save return")
	g.resume_data.clear()
	if "--check-return" in args:
		await wait_ticks(98)
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(OUT5+"review.png")==OK,"saved live view")
		await tap("pack")
		await wait_ticks(15)
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(OUT5+"review_inventory.png")==OK and g.mode=="book","inventory in the restored trial")
		await tap("cancel")
		await wait_ticks(4)
		await tap("quit_game")
		check(g.mode=="pause" and g.save_path=="" and g.hud.prefs.path=="","pause and no persistent state")
		await tap("north")
		await tap("accept")
		check(g.hud.modal=="title" and g.hud.answer==0,"confirm leaving trial")
		await tap("move_right")
		await tap("accept")
		await wait_ticks(5)
		check(g.mode=="title" and g.cursor==1 and g.resume_data.is_empty(),"return selects New Game")
		await tap("accept")
		await wait_ticks(8)
		check(g.mode=="collection" and g.items.is_empty() and g.intake.last.guard.hp==40 and not g.intake.has("wicket"),"fresh opening from review")
		await tap("hush")
		await wait_ticks(5)
		check(g.mode=="play" and p.health==100 and not g.intake.has("keys") and g.save_path=="","ready to fight")
		await finish()
	elif failed:
		quit(2)
