extends Control
# Shared native-pixel typography, nine-slices and input regions for the journal and HUD.
const Gear := preload("res://scripts/demo/arsenal.gd")
const District := preload("res://scripts/demo/district.gd")
const BG := Color("080a14")
const IV := Color("ffedc6")
const GOLD := Color("e4b574")
const FAINT := Color("b7bdc8")
const TEAL := Color("83ded0")
const ROSE := Color("ff9480")
const LINE := Color("634737")
const METAL := preload("res://assets/ui/panels.png")
const SCROLL := preload("res://assets/ui/selection.png")
const ICONS := preload("res://assets/ui/inventory_icons.png")
const SLOTS := preload("res://assets/ui/equipment_slots.png")
const GLYPHS := preload("res://assets/ui/illuminations.png")
const PROMPTS := preload("res://assets/ui/controller_prompts.png")
const ART := preload("res://assets/ui/hud.png")
const WINDOW := preload("res://assets/ui/rose_window.png")
const SIGNET := preload("res://assets/environment/veyr/signet.png")
const GLASS := preload("res://assets/ui/skill_nodes.png")
const PARCHMENT := preload("res://assets/ui/cartography.png")
static var book_font: SystemFont
static var styles := {}
var g
var clock := 0.0
var hits := []
var hover := ""

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not book_font:
		book_font = SystemFont.new()
		book_font.font_names = PackedStringArray(["Georgia","Cambria","DejaVu Serif"])
		book_font.font_weight = 600
		book_font.hinting = TextServer.HINTING_NORMAL
		book_font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	theme = Theme.new()
	theme.default_font = ThemeDB.fallback_font
	theme.default_font_size = 11
	theme.set_font("font","Heading",book_font)

func box(x,y,w,h,c) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func line(a: Vector2,b: Vector2,c: Color) -> void:
	draw_line(a.round(),b.round(),c)

func jewel(x,y,r,c) -> void:
	for i in range(-r,r+1):
		box(x-r+abs(i),y+i,2*(r-abs(i))+1,1,c)

func rule(x,y,w) -> void:
	box(x-w/2,y,w,1,LINE)
	jewel(x,y,3,LINE)
	jewel(x,y,1,GOLD)
	for side in [-1,1]: jewel(x+side*w/2,y,1,GOLD)

func text_at(value,x,y,sz:=11,col:=IV,align:=0,width:=0,serif:=false) -> void:
	var f: Font = book_font if serif else theme.default_font
	var s := str(value)
	var wide := f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	while width>0 and wide>width and sz>10:
		sz -= 1
		wide = f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var at := Vector2(roundf(x-wide*(align+1)*.5),roundf(y))
	draw_string(f,at+Vector2(0,1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color("060611"))
	draw_string(f,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func heading(s,x,y,sz:=16,c:=IV,w:=0) -> void:
	text_at(s,x,y,sz,c,0,w,true)

func prose(s: String,x,y,w,sz:=11,c:=FAINT) -> void:
	var row := ""
	for word in s.split(" "):
		var candidate := (row+" "+word).strip_edges()
		if theme.default_font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w and row!="":
			text_at(row,x,y,sz,c,-1)
			y += sz+3
			row = word
		else: row = candidate
	text_at(row,x,y,sz,c,-1)

func stamp(i: int,x,y) -> void:
	part(SIGNET,x-8,y-8,i*16,0,16,16)

func part(tex,x,y,u,v,w,h,tint:=Color.WHITE,scale_by:=1.0) -> void:
	draw_texture_rect_region(tex,Rect2(roundf(x),roundf(y),w*scale_by,h*scale_by),Rect2(u,v,w,h),tint)

func icon(i: int,x,y,tint:=Color.WHITE) -> void:
	part(GLYPHS,x-8,y-8,i%16*16,floori(i/16.0)*16,16,16,tint)

func item(key: String,x,y,zoom:=1) -> void:
	if key=="cudgel":
		if zoom==1: preload("res://scripts/player/soldier/last_baton.gd").icon(self,Vector2(x,y))
		else: part(preload("res://assets/characters/last_hero/baton.png"),x-11*zoom,y-11*zoom,0,0,22,22,Color.WHITE,float(zoom))
		return
	# Keep the original atlas positions stable as new items get their own icons.
	var i: int = {"flask":12,"brass":13}.get(key,Gear.ITEMS.keys().find(key))
	if i>=0: part(ICONS,x-12*zoom,y-12*zoom,(i%7)*24,24*floori(i/7.0),24,24,Color.WHITE,float(zoom))

func panel(x,y,w,h,kind:=0) -> void:
	if not styles.has(kind):
		var st := StyleBoxTexture.new()
		st.texture = METAL if kind<3 else SCROLL
		st.region_rect = Rect2(kind*64,0,64,64) if kind<3 else Rect2(0,32*(kind-3),192,32)
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: st.set_texture_margin(side,16 if kind<3 else 19)
		if kind>=3:
			st.set_texture_margin(SIDE_TOP,9)
			st.set_texture_margin(SIDE_BOTTOM,9)
		styles[kind] = st
	draw_style_box(styles[kind],Rect2(x,y,w,h))

func hit(id: String,x,y,w,h) -> void:
	hits.append([id,Rect2(x,y,w,h)])

func pick(at: Vector2) -> String:
	for i in range(hits.size()-1,-1,-1):
		if hits[i][1].has_point(at): return hits[i][0]
	return ""

func choice(id: String,title: String,x,y,w,on:=false,disabled:=false,h:=27) -> void:
	var focus := (hover==id or on) and not disabled
	if not disabled: hit(id,x-w/2,y-h/2,w,h)
	if focus:
		panel(x-w/2,y-h/2-3,w,h+6,3 if on else 4)
		for side in [-1,1]: jewel(roundf(x+side*(w/2-8+sin(clock*4)*2)),y,2,IV)
	text_at(title,x,y+4,13 if h>=24 else 11,Color("84808a") if disabled else IV if focus else Color("ddd1bd"),0,w-32,h>=24)

func key_hint(k: String,pad: String) -> String:
	return pad if g.use_pad else k

func halo(at: Vector2,r: float,c: Color) -> void:
	for i in range(1,7): draw_circle(at,r*i/6,Color(c,c.a*(7-i)/21.0))
