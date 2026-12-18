extends "res://assets/environment/masonry.gd"
# Redraw movable props independently of the cached stonework.
const District = preload("district.gd")
@onready var game = get_parent().game
@onready var id: String = get_parent().id
@onready var ground: int = get_parent().ground
@onready var marks: Dictionary = get_parent().marks

func _draw() -> void:
	rng.seed = hash(id)
	if id=="weir":
		var y := ground-48
		box(519,-10,2,y+10,BRASS)
		if not get_parent().drained:
			diamond(520,y,8,16,PALE)
			diamond(520,y,4,11,Color("fff4ce"))
		else:
			box(463,ground-4,114,5,PALE)
	for key in marks:
		if not game.flags.has("loot."+key):
			_object(key,marks[key])

func _object(key: String, p: Vector2) -> void:
	draw_set_transform(p)
	if District.ROOMS.has(key):
		var rule := District.rule(id,key)
		if rule == "seal" and not game.flags.has("seal"):
			for j in 6:
				box(-26,-60+j*10,52,9,FACE)
				line(Vector2(-6+j%2*5,-60+j*10),Vector2(-1-j%2*5,-50+j*10),RIM,2)
		else:
			for width in [29,26,22,19]:
				var color: Color = [INK,RIM,FACE,INK][[29,26,22,19].find(width)]
				poly([-width,0,-width,-47,0,-47-width,width,-47,width,0],color)
			if game.blocked(key) != "":
				for i in range(-15,19,6):
					box(i,-49,3,49,RIM)
				box(-6,-34,12,11,BRASS)
				box(-1,-31,3,6,INK)
			else:
				glow(Vector2(0,-20),26,40,Color("6faac888"))
			if key=="intake":
				box(-15,-53,30,9,INK)
				box(-13,-52,26,1,BRASS)
				draw_string(ThemeDB.fallback_font,Vector2(-11,-45),"XLVII",HORIZONTAL_ALIGNMENT_LEFT,-1,8,PALE)
			if rule == "lift":
				for dx in [-23,22]:
					box(dx,-700,2,700,BRASS)
				box(-29,-4,58,4,PALE)
	elif key == "font":
		glow(Vector2(0,-32),53,68,Color("ffbe50aa"))
		box(-20,-6,40,6,INK)
		box(-9,-27,18,22,FACE)
		box(-14,-28,28,4,BRASS)
		diamond(0,-42,9,16,PALE)
		diamond(0,-42,5,10,Color("fffdd7"))
		draw_arc(Vector2(0,-42),18,0,TAU,36,PALE)
	elif key == "bell":
		for dx in [-16,13]:
			box(dx,-44,4,44,INK)
		box(-18,-47,36,5,BRASS)
		poly([-4,-41,4,-41,9,-27,12,-25,-12,-25,-9,-27],PALE)
		box(-3,-25,6,5,BRASS)
		diamond(0,-12,4,7,Color("81faf4") if game.high else Color("e97f43"))
	elif key == "coat":
		_banner(-3,-91)
		box(-23,-92,42,4,BRASS)
		poly([-19,-33,8,-35,13,-13,22,-2,-25,-1],INK)
		poly([-19,-30,-4,-34,17,-3,-21,-4],Color("522335"))
		box(8,-12,8,1,PALE)
		box(12,-15,1,7,PALE)
	else:
		box(-16,-17,32,17,INK)
		box(-14,-16,28,13,Color("714137"))
		box(-15,-12,30,2,PALE)
		for dx in [-11,-2,8]:
			box(dx,-17,3,16,BRASS)
		box(-3,-11,6,6,PALE)
		diamond(0,-26,3,5,Color("ffeda4"))
	draw_set_transform(Vector2.ZERO)
