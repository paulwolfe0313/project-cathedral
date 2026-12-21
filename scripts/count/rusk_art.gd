extends "res://assets/paint.gd"

const PATH := "res://assets/environment/count/scales.png"
const Marks := preload("res://scripts/veyr/marks.gd")
@onready var f := get_parent()
var sheet: Texture2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet = load(PATH)

# Pivot is bottom center of a 128 x 96 mechanism cel.
func at(i: int,x: float,y: float,alpha:=1.0) -> void:
	var target := Rect2(Vector2(x-64,y-96).round(),Vector2(128,96))
	draw_texture_rect_region(sheet,target,Rect2(128*(i%8),96*floori(i/8.0),128,96),Color(1,1,1,alpha))

func chain(x: float,low: float,tight: bool) -> void:
	while low>0:
		at(4 if tight else 5,x,low)
		low -= 84

# The lower flange is assembled from the bolted weight sill. Its width
# exactly matches the working brass, including edge plants. Keep the chest
# of the block behind the struggling porter, then lay the sill on the rim.
func _flange(px: float,low: float) -> void:
	for dx in [-36,16]:
		var crop := Rect2(7*128+44+(20 if dx>0 else 0),87,20,7)
		draw_texture_rect_region(sheet,Rect2(Vector2(px+dx,low-7).round(),Vector2(20,7)),crop)
	draw_texture_rect_region(sheet,Rect2(Vector2(px-16,low-7).round(),Vector2(32,7)),Rect2(7*128+48,87,32,7))

func _beds() -> void:
	var b = f.scales
	for n in 2:
		var px: float = b.X[n]
		var live: bool = n==b.index
		var ready: bool = b.ready_at(n)
		var y: float = b.height() if live else b.TOP
		chain(px,y-39,live or (f.preview and n==1))
		at(6,px,44)
		at(3 if live else (0 if ready else (1 if b.spent[n]>0 else 2)),px,315)
		if live and b.age<=b.DELAY:
			for dx in [-12,0,12]: at(8+clampi(b.age/14,0,3),px+dx,305)
			at(22+clampi(b.age/6,0,3),px,104)
		at(7,px,y)
		if not live or b.age<45: _flange(px,y)
	if f.state in ["lift","lower","yield","descend","brake","phase"] or (f.move=="hoist" and f.state in ["tell","strike"]):
		var end: Vector2 = f.socket(11)
		chain(end.x,end.y,true)
		at(26,end.x,29)
		at(27,end.x,end.y+5)

func _diagnostic() -> void:
	var b = f.scales
	for idx in 2:
		draw_rect(Rect2(b.X[idx]-b.HALF,292,b.HALF*2,12),Color("efc597"),false)
	if f.plate>=0:
		draw_rect(Rect2(b.X[f.plate]-20,b.height()-45,40,45),Color("ff5d40"),false)
		draw_rect(Rect2(b.X[f.plate]-b.HALF,b.height()-7,b.HALF*2,7),Color("ff5d40"),false)
	var now := ""
	for id in f.Selector.MOVES:
		now += "%s %d   "%[id,maxi(0,f.choices.cooldown.get(id,0)-f.tick)]
	var who := ""
	for id in f.choices.rejected: who += id+" "+f.choices.rejected[id]+"   "
	var lines := [
		"%d   %s / %s   %d of %d   aim %d %s   exposure %.2f"%[f.tick,f.move,f.state,f.elapsed,f.span,f.aim.x,"locked" if f.locked else "free",f.exposure],
		"Cooldowns    "+now,"Rejected    "+who,
		"Lane %d   clearance %d   plate %d   spent %s   pin %d   slide %s"%[absf(f.position.x-f.game.hero.position.x)-f.RADIUS,f.airborne,f.plate,str(b.spent),f.pin_count,str(f.game.hero.slide)]]
	for j in lines.size():
		draw_rect(Rect2(141,47+j*12,474,12),Color("090a13dd"))
		draw_string(ThemeDB.fallback_font,Vector2(143,57+j*12),lines[j],0,472,10,Color("ffdea6"))
	for r in f.hurt_regions(): draw_rect(r,Color("7ceeab"),false)
	if f.flying:
		line(f.projectile,f.projectile+f.packet*.10,Color("f4764a97"),2)
	if f.state=="strike" and f.motion.active:
		var points: PackedVector2Array = f.attack_edge()
		line(points[0],points[1],Color("f4764a97"),2*f.contact_radius())

func _draw() -> void:
	if not sheet or not f.motion: return
	draw_set_transform(-f.position)
	_beds()
	if f.state=="tell" and f.move in ["throw","drive"]:
		at(20 if f.move=="throw" else 21,f.aim.x,305,.95 if f.locked else .56)
	if f.move=="drive" and f.state=="strike": at(21,f.aim.x,305)
	glow(Vector2(f.position.x,300),39,5,Color("080708bd"))
	draw_set_transform(Vector2.ZERO,0,Vector2(f.face,1))
	var turning: bool = f.state=="listen" and f.cinema_t>.57 and f.cinema_t<.79
	if turning:
		# Replay the existing loaded turn around the authored facing change.
		var j := clampi(floori((f.cinema_t-.57)*10./.22),0,9)
		var idx: int = f.motion.data.tags.turn.start+j
		var rect: Rect2 = f.motion.data.cells[idx]
		draw_texture_rect_region(f.motion.data.texture,Rect2(-f.motion.data.anchors[idx],rect.size),rect)
	else: f.motion.paint(self)
	if not turning and f.state in ["listen","recognize","order"] and f.game.second:
		var scene = f.game.second
		var syllable := 0
		if scene.line>=0:
			var start: float = [8.54,9.92,11.60,13.86][scene.line]
			var beat := floori((scene.elapsed-start)*14)
			if beat>=0 and beat<15:
				syllable = [1,2,3,4,5,6,7,0,0,2,3,4,2,1,0][beat]
		Marks.acting(self,5,f.motion.head,syllable)
	draw_set_transform(-f.position)
	if f.blink>0 and f.game.fx.enabled and not f.game.clean_view:
		glow(f.world_at(f.motion.heart),28,28,Color(1,.6,.38,f.blink*3.3))
	if f.state=="tell" and f.move=="throw" and f.locked:
		var grip: Vector2 = f.socket(9)
		at(28+floori(f.tick/4.0)%3,grip.x,grip.y+12)
	if f.flying: at(16+floori(f.tick/2.0)%4,f.projectile.x,f.projectile.y+8)
	var b = f.scales
	if f.plate>=0 and b.age>=45:
		var px: float = b.X[f.plate]
		_flange(px,b.height())
		if b.dust>0 and not f.game.clean_view and f.game.fx.enabled:
			at(12+clampi((15-b.dust)/4,0,3),px,304)
	if f.game.fx.geometry and f.game.save_path.is_empty(): _diagnostic()
	if not f.game.fx.enabled or f.game.clean_view or f.game.hud.prefs.values[4]: return
	if f.flying and f.tick-f.first_tick<6:
		Marks.contact(self,12,f.projectile-f.position,f.tick-f.first_tick,f.face)
	if b.index>=0:
		var x: float = b.X[b.index]-f.position.x
		if b.age<13:
			Marks.contact(self,13,Vector2(x,300-f.position.y),floori(b.age/2.2))
		if b.age>=24 and b.age<43:
			Marks.contact(self,14,Vector2(x,77-f.position.y),5-floori((b.age-24)/3.2))
		if b.dust>0:
			Marks.contact(self,15,Vector2(x,b.height()-f.position.y),floori((15-b.dust)/2.5))
	elif f.move=="drive" and f.state=="recover" and f.elapsed<12 and absf(f.motion.tip.y)<5:
		Marks.contact(self,13,Vector2(f.motion.tip.x*f.face,0),floori(f.elapsed*.5))
