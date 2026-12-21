extends SceneTree
# Isolated readback and draw probe. No campaign, slots, preferences or combat.
const Cast = preload("res://scripts/last/cast.gd")
const DIR := "res://reviews/held_sea/4d5/cast/"
const TARGETS := [Vector2(39,-47),Vector2(43,-42),Vector2(46,-36),Vector2(47,-30),Vector2(46,-27),Vector2(45,-24),Vector2(43,-22)]
var total := 0
var bad := 0

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		print("FAIL ",label)
		bad += 1

func sample(image: Image, i: int, point: Vector2) -> Color:
	var origin := Vector2(i%12,floori(float(i)/12))*Cast.SIZE+Cast.ORIGIN
	return image.get_pixelv(Vector2i(origin+point))

func inspect(who: String, tex: Texture2D, sheet: JSON) -> void:
	var img := tex.get_image()
	verify(not img.has_mipmaps(),who+" no mipmaps")
	var data: Dictionary = sheet.data
	var atlas: Dictionary = load("res://assets/characters/last_cast/"+who+".json").data
	verify(data.marks.size()==atlas.frames.size(),who+" cel count")
	for t in atlas.meta.frameTags:
		var score: Array = data.tags[t.name]
		var n := 0
		for i in range(int(t.from),int(t.to)+1):
			var tick := float(n)/float(score[1])
			verify(Cast.frame(who,t.name,tick)==i,who+" "+t.name+" timed cel "+str(i))
			verify(data.marks[i].size()==19 and Cast.mark(t.name,tick,"root",false,who)==Vector2.ZERO,who+" registration "+str(i))
			verify(sample(img,i,Vector2(0,0)).a==0.,who+" root invisible "+str(i))
			n += roundi(float(atlas.frames[i].duration)*.06)
		verify(n==int(score[1]),who+" "+t.name+" ticks")
		verify(Cast.frame(who,t.name,1.)==int(t.to),who+" "+t.name+" final")
	if who=="guard":
		for t in range(27,34):
			var phase := float(t)/64
			var tip := Cast.tip("strike",phase)
			var grip := Cast.grip("strike",phase)
			var i := Cast.frame("guard","strike",phase)
			verify(tip==TARGETS[t-27] and absf(tip.distance_to(grip)-23.)<.6,"baton vector "+str(t))
			verify(sample(img,i,tip).a==1. and sample(img,i,grip).a==1.,"painted tip and grip "+str(t))
		for i in 8:
			var f := float(i)/8
			var full := Cast.frame("guard","down",f)
			var empty := Cast.frame("guard","down",f,true)
			var end_pt := Cast.tip("down",f)
			verify(sample(img,full,end_pt).a==1. and sample(img,empty,end_pt).a==0.,"looted "+str(i))
		verify(Cast.mark("unlock",.5,"bow")==Vector2(20,-28),"wicket key")
		verify(Cast.mark("down",0,"chest") != Cast.mark("down",.375,"chest"),"breathing")

class ContactBoard extends Node2D:
	var roster := 0
	func _draw() -> void:
		draw_rect(Rect2(0,0,640,360),Color("242430"))
		var poses := ["walk","listen","order","turn","walk","turn","key","unlock","retreat","wait","reach","strike","strike","strike","hurt","hurt_high","hurt_rear","fall","down","down"]
		var offsets := [.12,.52,.5,.56,.6,.5,.53,.46,.21,.5,.5,.31,.46,.59,.27,.28,.24,.52,.31,.31]
		for i in 20:
			var at := Vector2(64+i%5*128,80+90*floori(float(i)/5))
			draw_line(at+Vector2(-52,0),at+Vector2(52,0),Color("70616a"),1)
			Cast.paint(self,"mask" if i<4 else "guard",at,roster,poses[i],offsets[i],i==19)

class MarkBoard extends Node2D:
	var clean := true
	var hand := 1
	func _draw() -> void:
		draw_rect(Rect2(0,0,640,360),Color("191b25"))
		var ticks := [0,12,18,21,25,26,27,28,29,30,31,32,33,34,39,62]
		for i in ticks.size():
			var tick := int(ticks[i])
			var active := tick >= 27 and tick < 34
			var t := tick/64.0
			var at := Vector2(80+i%4*160-hand*9,80+90*floori(float(i)/4))
			var color := Color("ffb952") if active else Color("b5b9c1")
			draw_line(at+Vector2(-65,0),at+Vector2(65,0),Color("655564"),1)
			var label := "%02d"%tick
			if active: label += "  ON"
			draw_string(ThemeDB.fallback_font,at+Vector2(-65,-62),label,HORIZONTAL_ALIGNMENT_LEFT,-1,11,color)
			Cast.paint(self,"guard",at,hand,"strike",t)
			if clean: continue
			var axis := Vector2(hand,1)
			var tip := at+Cast.tip("strike",t)*axis
			var grip := at+Cast.grip("strike",t)*axis
			var start := tip.move_toward(grip,minf(8,tip.distance_to(grip)*.45))
			var accent := Color("ffba56ac") if active else Color("8297a775")
			if active:
				draw_circle(start,3,accent)
				draw_circle(tip,3,accent)
				draw_line(start,tip,accent,6)
				if tick>27:
					draw_line(at+Cast.tip("strike",(tick-1)/64.)*axis,tip,Color("ffb24699"),1)
			draw_line(grip,tip,color,1)
			draw_circle(tip,2,Color("ff6376"))
			draw_circle(grip,2,Color("65eec5"))
			for key in ["hip","head","elbow","shoulder","heel","far_heel"]:
				draw_circle(at+Cast.mark("strike",t,key)*axis,1,Color("94a6ef"))

func markers() -> void:
	assert(DisplayServer.get_name()!="headless")
	var board := MarkBoard.new()
	board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(board)
	for hand in [-1,1]:
		for clean in [true,false]:
			board.hand = hand
			board.clean = clean
			board.queue_redraw()
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			var name := "left" if hand==-1 else "right"
			name += "_clean" if clean else "_markers"
			verify(img.save_png(DIR+name+".png")==OK,"draw "+name)
	board.queue_free()
	await process_frame
	print(total," checks, ",bad," failed")
	quit(1 if bad else 0)

func run() -> void:
	if "--markers-only" in OS.get_cmdline_user_args():
		await markers()
		return
	inspect("guard",Cast.GUARD,Cast.GUARD_SCORE)
	inspect("mask",Cast.MASK,Cast.MASK_SCORE)
	if DisplayServer.get_name()!="headless":
		var board := ContactBoard.new()
		board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(board)
		for side in [-1,1]:
			board.roster=side
			board.queue_redraw()
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			var label := "left" if side==-1 else "right"
			verify(img.save_png(DIR+label+".png")==OK,"draw "+label)
			verify(img.get_size()==Vector2i(640,360),"native viewport")
		board.queue_free()
		await process_frame
	print(total," checks, ",bad," failed")
	quit(1 if bad else 0)
