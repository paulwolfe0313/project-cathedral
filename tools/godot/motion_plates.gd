extends SceneTree
# Contact sheets from the same atlas renderer as the running game.
const Art := preload("res://scripts/player/soldier/soldier_art.gd")
const Enemy := preload("res://scripts/demo/opponent_art.gd")
const Kit := preload("res://scripts/player/soldier/regalia.gd")
const DEST := "res://.godot/motion-review/"
const AMBER := Color("ecbc7b")
const SILVER := Color("b4c4d0")
const TEAL := Color("87cec4")
const INK := Color("10131f")
var view: SubViewport
var w: int
var h: int

func _initialize() -> void:
	run.call_deferred()

func box(rect: Rect2,color: Color) -> void:
	var tile := ColorRect.new()
	tile.position = rect.position
	tile.size = rect.size
	tile.color = color
	view.add_child(tile)

func label(title: String,x: int,y: int,size: int,color: Color) -> void:
	var node := Label.new()
	node.text = title
	node.position = Vector2(x,y)
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",color)
	view.add_child(node)

func start(heading: String,info: String,cols: int,rows: int,width: int,height: int) -> void:
	w = width
	h = height
	view = SubViewport.new()
	view.size = Vector2i(w*cols+32,h*rows+86)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(view)
	box(Rect2(Vector2.ZERO,Vector2(view.size)),INK)
	label("PROJECT  CATHEDRAL     /     "+heading,22,17,21,AMBER)
	label(info,view.size.x-431,21,16,TEAL)

func cell(x: int,y: int,floor_y: int) -> Vector2:
	var left := 18+w*x
	var top := 66+h*y
	box(Rect2(left,top,w-5,h-5),Color("383947") if (x+y)%2==0 else Color("303442"))
	box(Rect2(left,top+floor_y,w-5,1),Color("827363"))
	return Vector2(left,top)

func pose(x: int,y: int,id: String,progress: float,kit: int,side: int,scale: int,base: int,origin: int,title: String) -> void:
	var at := cell(x,y,base)
	var art := Art.new()
	art.playing = false
	art.kit.dress(kit)
	if kit==7 and y==1:
		art.kit.selected[6] = 2
	art.scale = Vector2(side*scale,scale)
	art.position = at+Vector2(origin if side>0 else w-origin,base)
	view.add_child(art)
	art.sample(id,progress)
	var live := art.live_edge
	var line := int(at.y)+h-36
	label(title,int(at.x)+13,line,15,AMBER if live else SILVER)
	label("%02d   /   %d%%" % [art.pose-art.first_pose+1,roundi(100*progress)],int(at.x)+w-91,line,14,TEAL)
	if live:
		box(Rect2(at.x,at.y,5,h-5),AMBER)

func finish(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var shot := view.get_texture().get_image()
	var err := shot.save_png(DEST+id+".png")
	print(id,"  ",shot.get_size(),"  ",error_string(err))
	if err!=OK:
		quit(1)
	view.queue_free()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	start("FOOTWORK","NEAR AND FAR SUPPORT     /     56 PX     /     3×",6,4,354,236)
	for row in 4:
		var id: String = ["step","walk","run","roll"][row]
		for i in 6:
			pose(i,row,id,[.02,.16,.32,.51,.69,.85][i],row%3,1,3,189,98 if row!=3 else 157,id.to_upper())
	await finish("footwork")
	start("BLADE STUDY","AMBER   /   ACTIVE WINDOW       •       56 PX     /     2×",6,4,292,229)
	for row in 4:
		var id: String = ["cross","return","thrust","heavy"][row]
		for i in 6:
			pose(i,row,id,[.04,.24,.385,.48,.598,.79][i],0,1,2,186,130,id.to_upper())
	await finish("swords")
	start("VERTICAL MOTION","AIR AND LADDER     /     56 PX     /     2×",5,4,292,285)
	for row in 4:
		var id: String = ["rise","plunge","air_cut","ladder"][row]
		for i in 5:
			pose(i,row,id,[.06,.27,.48,.58,.82][i],1,-1,2,133 if row==1 else 198,115,id.to_upper())
	await finish("vertical")
	start("FITTING","TIERS AND MIXED KITS     /     56 PX     /     3×",4,4,382,266)
	for row in 4:
		for i in 4:
			var index := i+4*(row%2)
			var name: String = Kit.TIERS[index] if index<3 else Kit.MIXES[index-3]
			pose(i,row,"walk" if row<2 else "cross",.08 if row<2 else .48,index,1 if row<2 else -1,3,214,108,name)
	await finish("outfits")
	start("FALLEN SENTINEL","WAX MARKET     /     FALCHION     /     3×",5,4,330,262)
	for row in 4:
		for i in 5:
			var id: String = ["march","tell","strike","defeat"][row]
			var t: float = [.01,.24,.47,.66,.92][i]
			var at := cell(i,row,216)
			var art := Sprite2D.new()
			art.texture = Enemy.sample(id,t)
			art.centered = false
			art.scale = Vector2(-3,3)
			art.position = at+Vector2(179+216,216-240)
			view.add_child(art)
			label(id.to_upper(),int(at.x)+15,int(at.y)+222,15,AMBER)
			label("%02d%%" % roundi(t*100),int(at.x)+w-61,int(at.y)+222,15,TEAL)
	await finish("mask")
	quit()
