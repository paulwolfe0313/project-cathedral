extends RefCounted
# All placements in native pixels relative to the distant skyline or fixed to the room.
const FINISH := preload("res://assets/environment/veyr/coping.png")
const BAY := preload("res://assets/environment/veyr/watch_bay.png")
const SHEET := preload("res://assets/environment/veyr/workcourt.png")
const CARRY := preload("res://assets/environment/veyr/yoke.png")
const CEL := preload("res://assets/environment/veyr/yoke.json")
const FAINT := Color("d6c7c5d8")

static func piece(n,i: int,at: Vector2,tint:=Color.WHITE) -> void:
	var from := Vector2(96*(i%4),80*floori(i/4.))
	n.draw_texture_rect_region(SHEET,Rect2(at.round(),Vector2(96,80)),Rect2(from,Vector2(96,80)),tint)

static func yoke(n,at: Vector2,cycle: float,tint:=Color.WHITE,courier:=false) -> void:
	var left := int(fposmod(cycle,1.0)*2400)
	var entries: Array = CEL.data.frames
	for a in entries:
		left -= int(a.duration)
		if left<0 or a==entries.back():
			var size := Vector2(18,64) if courier else Vector2(92,64)
			var src := Vector2(a.frame.x+(92 if courier else 0),a.frame.y)
			n.draw_texture_rect_region(CARRY,Rect2(at.round(),size),Rect2(src,size),tint)
			if not courier:
				# The patch is re-pinned to the chest. The hand binding follows the pad.
				var j := floori(a.frame.x/112.0)+4*floori(a.frame.y/64.0)
				var number := at+Vector2(75,39+[0,0,-1,-3,-3,-1,0,0,-1,-3,-3,-1][j])
				n.draw_texture_rect_region(FINISH,Rect2(number.round(),Vector2(5,6)),Rect2(66,6,5,6),tint)
				var palm := at+Vector2([34,33,31,30,28,25,22,21,26,30,33,34][j]-1,33+[0,0,1,3,6,7,8,7,5,2,0,0][j])
				n.draw_texture_rect_region(FINISH,Rect2(palm.round(),Vector2(3,3)),Rect2(76,6,3,3),tint)
			return

static func vista(n,origin: Vector2,tint: Color,quiet: bool) -> void:
	var muted := Color(.79,.8,.9,.96)*tint
	var view: Rect2 = n.get_viewport_rect().grow(110)
	var to_screen: Transform2D = n.get_global_transform_with_canvas()
	for entry in [[0,219,121],[4,303,142],[5,391,149],[1,478,153],[0,563,139],
			[18,196,168],[3,277,188],[14,370,184],[2,465,194],[15,559,181]]:
		var at := origin+Vector2(entry[1],entry[2])
		if view.has_point(to_screen*(at+Vector2(48,40))): piece(n,entry[0],at,muted)
	var t := 0.0 if quiet else Engine.get_physics_frames()/288.0
	# Shallow court on the near side of the city. Paint only lamp-side details here.
	for part in [[288,224,0,50,105,46],[486,152,105,12,60,84],[366,183,166,38,116,58],[450,232,12,0,45,38]]:
		var place := origin+Vector2(part[0],part[1])
		if view.has_point(to_screen*place):
			var extent := Vector2(part[4],part[5])
			n.draw_texture_rect_region(FINISH,Rect2(place,extent),Rect2(Vector2(part[2],part[3]),extent),muted)
	yoke(n,origin+Vector2(342,207),t,tint)
	piece(n,6,origin+Vector2(223,218),muted)
	piece(n,16,origin+Vector2(519,224),muted)

static func labor(n,id: String,_quiet: bool) -> void:
	if id=="office":
		piece(n,8,Vector2(119,106),FAINT)
		piece(n,10,Vector2(205,107),FAINT)
		piece(n,9,Vector2(611,105),FAINT)
		piece(n,12,Vector2(226,178),FAINT)
		n.draw_texture_rect_region(BAY,Rect2(262,207,34,17),Rect2(151,65,34,17),FAINT)
		piece(n,17,Vector2(708,116),FAINT)
	elif id=="archive":
		piece(n,11,Vector2(144,110),FAINT)
		piece(n,13,Vector2(229,112),FAINT)
		piece(n,19,Vector2(526,109),FAINT)
		n.draw_texture_rect_region(FINISH,Rect2(562,156,20,10),Rect2(265,6,20,10),FAINT)
