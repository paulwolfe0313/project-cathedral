extends Node2D
# Camera-relative distant planes, one static playable layer and capped moving detail.
const BASE := "res://assets/environment/"
const BLOCK := preload("res://assets/environment/masonry/abutments.png")
const TIMBER := preload("res://assets/environment/architecture/scaffold.png")
const PROP := preload("res://assets/environment/props/reliquary.png")
const PLANT := preload("res://assets/environment/vegetation/herbarium.png")
const MIST := preload("res://assets/environment/weather/mist.png")
const NEAR := preload("res://assets/environment/foregrounds/thorns.png")
const HALO := preload("res://assets/environment/lighting/halo.png")
const MILL := preload("res://assets/environment/animated/mill.png")
const SPLASH := preload("res://assets/environment/water/crowns.png")
const ROOFS := [[36,207],[407,548],[573,731],[892,1029],[1138,1308],[1499,1683]]
const PROFILES := {"Clear":[0,.2,.04],"Light rain":[.39,.35,.2],"Heavy rain":[.88,.73,.3],
	"Storm":[1,1,.4],"Mist":[0,.22,.52],"Dense fog":[0,.16,.9],"Gale":[0,1,.35],
	"Ash":[0,.34,.47],"Leaves":[0,.4,.23]}
const CLIMATE := {"market":"Heavy rain","court":"Leaves","cell":"Mist","nave":"Clear",
	"loft":"Gale","weir":"Dense fog","sump":"Mist","kiln":"Ash"}
const LIGHTS := {"market":[[185,55],[301,95],[526,55],[709,55],[609,95],[1007,55],[1145,96],[1286,55],[1661,55]],
	"nave":[[252,49],[582,21],[716,24],[934,44],[1190,42]],"court":[[101,60],[730,52],[1448,28]],
	"loft":[[156,63],[542,345],[845,165],[1090,85]],"cell":[[181,42],[424,24],[602,55]],
	"sump":[[195,46],[404,57],[919,130],[1362,64]],"kiln":[[142,84],[370,116],[638,114],[872,90]],
	"weir":[[174,58],[574,128],[862,65]]}
const POOLS := {"market":[[245,370,2],[553,570,2],[727,771,3],[1045,1132,2],[1393,1498,3],[1685,1745,2]],
	"court":[[595,802,5],[1102,1211,4]],"cell":[[248,343,4],[451,552,3]],
	"sump":[[25,1695,9]],"weir":[[25,1051,9]]}
var rope
var room
var game
var id: String
var ground: int
var width: int
var sky: Sprite2D
var row: Sprite2D
var facade: Sprite2D
var floor_art := Node2D.new()
var air := Node2D.new()
var near := Node2D.new()
var breeze := ShaderMaterial.new()
var rubble := []
var rafters := 3.0
var lamps := []
var planes := []
var drops := []
var waves := []
var wildlife := []
var layers := {}
var clock := 0.0
var rain := 0.0
var fog := 0.0
var wind := 0.0
var gust := 0.0
var strength := 1.0
var direction := 1.0
var gust_period := 7.0
var gust_duration := 2.4
var light := 1.0
var density := 1.0
var wind_scale := 1.0
var water_speed := 1.0
var fog_scale := 1.0
var rain_scale := 1.0
var parallax := true
var enabled := true
var reflections := true
var shadows := true
var calm := false
var weather := ""
var guided := false
var cycle := 0
var shelter := 0.0
var flash := 0.0
var next_storm := 6.0
var thunder := -1.0
var detail_at := 2.0
var rng := RandomNumberGenerator.new()
var focus := Vector2.ZERO
var phase := 1
var quake := 0.0
var tide := 0.0
var tide_target := 0.0
var spray_tick := 0.0

func _ready() -> void:
	room = get_parent()
	game = room.game
	id = room.id
	width = int(room.dim.x)
	ground = room.ground
	rng.seed = hash("held/"+id)
	weather = CLIMATE[id]
	set_profile(weather,true)
	sky = _plane("backgrounds/"+id+"_horizon",-4)
	if id=="market": row = _plane("architecture/market_row",-3)
	facade = _plane("architecture/"+id,-2)
	breeze.shader = preload("res://scripts/world/breath.gdshader")
	breeze.set_shader_parameter("zone",["market","nave","loft","cell","court","sump","weir","kiln"].find(id))
	facade.material = breeze
	floor_art.draw.connect(_floor_art)
	floor_art.z_index = 1
	add_child(floor_art)
	air.z_index = 5
	air.draw.connect(_atmosphere)
	add_child(air)
	near.z_index = 6
	near.draw.connect(_foreground)
	add_child(near)
	for point in LIGHTS[id]:
		var lamp := PointLight2D.new()
		lamp.position = Vector2(point[0],ground-point[1])
		lamp.texture = HALO
		lamp.texture_scale = 2.25 if id=="kiln" else 1.55
		lamp.color = Color("94f7e7") if id in ["sump","weir"] else Color("ff943b")
		lamp.range_item_cull_mask = 2
		add_child(lamp)
		lamps.append(lamp)
	for layer in [facade,floor_art,self]: layer.light_mask = 2
	for span in ROOFS if id=="market" else []:
		var occluder := LightOccluder2D.new()
		var shape := OccluderPolygon2D.new()
		var length: float = span[1]-span[0]
		shape.polygon = PackedVector2Array([Vector2.ZERO,Vector2(length,0),Vector2(length,6),Vector2(0,6)])
		occluder.occluder = shape
		occluder.position = Vector2(span[0],ground-102)
		add_child(occluder)
	for i in 158:
		drops.append(Vector2(rng.randf_range(-380,380),rng.randf_range(-202,195)))
	for i in 4:
		wildlife.append([rng.randf_range(60,width-50),0.0,1 if i%2 else -1])
	if id=="court":
		rope = preload("res://scripts/world/swing.gd").new()
		rope.position = Vector2(711,ground-158)
		add_child(rope)
	_prepare_water()
	focus = game.camera.position
	_layers()
	_parallax()

func _plane(path: String, depth: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(BASE+path+".png")
	sprite.centered = false
	sprite.z_index = depth
	add_child(sprite)
	return sprite

func set_profile(key: String, snap:=false) -> void:
	if not PROFILES.has(key): return
	weather = key
	if snap:
		rain = PROFILES[key][0]
		wind = PROFILES[key][1]
		fog = PROFILES[key][2]

func sheltered(pos: Vector2) -> bool:
	if id=="market" and pos.y>=ground-94:
		for span in ROOFS:
			if pos.x>span[0] and pos.x<span[1]: return true
	return false

func material(pos: Vector2) -> String:
	if water_at(pos)>0: return "water"
	if pos.y<ground-4:
		if id in ["market","loft"]: return "wood"
		if id=="sump": return "metal"
		return "stone"
	match id:
		"market": return "stone" if sheltered(pos) else "wet"
		"kiln": return "ash"
		"court": return "grass" if int(pos.x/165)%2 else "dirt"
		"cell": return "debris"
		"loft": return "wood" if pos.x<841 else "metal"
		"weir","sump": return "wet"
	return "gravel" if pos.x<260 else "stone"

func _parallax() -> void:
	var origin := focus-Vector2(320,180)
	sky.position = (origin*Vector2(.77,.72)+Vector2(0,-109)).round() if parallax else (origin+Vector2(-110,-109)).round()
	if row: row.position = (origin*Vector2(.49,.16)).round() if parallax else origin-Vector2(250,174)

func _floor_art() -> void:
	var tile: int = {"market":0,"loft":1,"cell":2,"nave":2,"court":3,"kiln":4,"weir":2,"sump":0}[id]
	for r in room.stones:
		var plank: bool = r.size.y<50 and id in ["market","loft","sump"]
		var h := 12 if r.size.y<50 else 64
		if h==12:
			for side in [-1,1]:
				var a: Vector2 = r.get_center()+Vector2(side*(r.size.x*.5-13),6)
				var b := a-Vector2(20*side,-28)
				floor_art.draw_line(a,b,Color("111323"),6)
				floor_art.draw_line(a,b,Color("56423a" if plank else "354155"),3)
				if plank:
					floor_art.draw_line(a,a-Vector2(0,113),Color("1b1622"),2)
					floor_art.draw_line(a+Vector2(1,0),a-Vector2(-1,113),Color("815839"))
				elif id=="court":
					floor_art.draw_texture_rect_region(PLANT,Rect2(a.x-32,a.y,64,64),Rect2((int(a.x)%8)*64,64,64,64))
		for i in range(0,int(r.size.x),384):
			var w := mini(384,int(r.size.x)-i)
			var dest := Rect2(r.position+Vector2(i,0),Vector2(w,h))
			var v := (16 if id=="sump" else 0) if plank else 64*tile
			floor_art.draw_texture_rect_region(TIMBER if plank else BLOCK,dest,Rect2(0,v,w,h))
			if h==64:
				floor_art.draw_rect(Rect2(dest.position+Vector2(0,64),Vector2(w,21)),Color("090b16"))
	for l in room.ladders:
		for y in range(l[1]-6,l[2],90):
			var h := mini(90,l[2]-y)
			floor_art.draw_texture_rect_region(TIMBER,Rect2(l[0]-11,y,23,h),Rect2(0,30,23,h))
	for x in range(79,width,163):
		if _gap(x): continue
		var n := int(x/163)%8
		if id in ["nave","cell","kiln","sump"]:
			floor_art.draw_texture_rect_region(PROP,Rect2(x-32,ground-64,64,64),Rect2(n*64,128,64,64))

func _gap(x: float) -> bool:
	for gap in room.spec.gaps:
		if x>=gap[0] and x<=gap[0]+gap[1]: return true
	return false

func _layers() -> void:
	var list: Array = {"market":["rain","roof","drain"],"nave":["fire"],"loft":["wind"],
		"court":["wind","falls"],"cell":["fire"],"kiln":["fire"],"sump":["falls","deep"],"weir":["deep"]}[id]
	for key in list:
		var stream: AudioStream = game.sound.library.select(key)
		if stream==null: continue
		var player := AudioStreamPlayer.new()
		var data: Dictionary = game.sound.library.entries[key]
		player.bus = data.bus
		player.stream = game.sound.Library.with_loop(stream,true)
		player.volume_db = -70
		add_child(player)
		layers[key] = player

func _audio(dt: float) -> void:
	for key in layers:
		var player: AudioStreamPlayer = layers[key]
		var active: bool = enabled and game.hero.visible and game.mode!="travel"
		if active and not player.playing: player.play()
		var db: float = game.sound.library.entries[key].gain
		match key:
			"rain": db += linear_to_db(maxf(.001,rain))-shelter*19
			"roof": db += linear_to_db(maxf(.001,rain*shelter))-3
			"wind": db += linear_to_db(maxf(.05,absf(gust)))-3
			"drain": db -= minf(24,absf(game.hero.position.x-730)*.046)
			"fire": db += 4 if phase==2 else -2
		player.volume_db = move_toward(player.volume_db,db-game.sound.duck*12 if active else -70,dt*64)
		if not active and player.volume_db<=-69: player.stop()
	if not enabled or not game.playing(): return
	detail_at -= dt
	if detail_at<=0:
		var events: Array = {"nave":["bell","stonefall","chain"],"market":["canvas","shutter","gust","bird"],
			"loft":["rope","bell","gear","chain","gust"],"court":["leaf","tree","bird","insect"],
			"sump":["drop","chain","small"],"cell":["drop","chain"],"kiln":["wax","chain","gear"],
			"weir":["drop","roots","leaf"]}[id]
		var at := focus+Vector2(rng.randi_range(-315,315),rng.randi_range(-125,90))
		var event: String = events[rng.randi()%events.size()]
		game.sound.one(event,at,-3)
		if event=="drop": ripple(Vector2(at.x,ground),.28)
		detail_at = rng.randf_range(3.4,8.2)

func _process(dt: float) -> void:
	if not is_instance_valid(game) or not game.hero: return
	focus = game.camera.position
	_parallax()
	_audio(dt)
	if game.mode not in ["play","travel","victory","dead"]: return
	clock += dt
	if id=="market" and not guided and clock>(cycle+1)*39.0:
		cycle += 1
		set_profile(["Heavy rain","Light rain","Heavy rain","Storm"][cycle%4])
	if game.boss and is_instance_valid(game.boss): phase = game.boss.phase
	var profile: Array = PROFILES[weather]
	rain = move_toward(rain,clampf(profile[0]*rain_scale,0,1),dt*.45)
	fog = move_toward(fog,clampf(profile[2]*fog_scale,0,1),dt*.36)
	wind = move_toward(wind,profile[1]*wind_scale,dt*.43)
	if rope: rope.wind = gust
	gust = direction*strength*wind*(.7+.23*cos(clock*2.1)+.55*maxf(0,1-fmod(clock,gust_period)/gust_duration))
	breeze.set_shader_parameter("gust",gust if enabled and not game.hud.prefs.values[4] else 0.0)
	breeze.set_shader_parameter("seconds",clock if enabled and not game.hud.prefs.values[4] else 0.0)
	breeze.set_shader_parameter("intensity",float(phase))
	shelter = move_toward(shelter,1 if sheltered(game.hero.position) else 0,dt*4.2)
	if id=="market": game.sound.roof_filter.cutoff_hz = lerpf(19000,2100,shelter)
	flash = maxf(0,flash-dt*1.45)
	quake = maxf(0,quake-dt)
	if weather=="Storm" and enabled:
		next_storm -= dt
		if next_storm<=0:
			var distance := rng.randf_range(240,1350)
			thunder = distance/343.0
			flash = 0.0 if calm or game.hud.prefs.values[4] else .27
			next_storm = rng.randf_range(9,19)
	if thunder>=0:
		thunder -= dt
		if thunder<0: game.sound.one("thunder",focus+Vector2(185,-80))
	for lamp in lamps:
		lamp.enabled = enabled and light>0 and absf(lamp.position.x-focus.x)<420 and absf(lamp.position.y-focus.y)<260
		lamp.shadow_enabled = lamp.enabled and shadows and id=="market" and absf(lamp.position.x-focus.x)<175
		if lamp.enabled:
			lamp.energy = light*(1.15+.08*sin(clock*15+lamp.position.x)+.04*cos(clock*37)+quake*.3)*phase
	near.visible = enabled
	air.visible = enabled
	_water(dt)
	if enabled:
		_falling(dt)
		queue_redraw()
		air.queue_redraw()
		near.queue_redraw()

func _falling(dt: float) -> void:
	rafters -= dt
	if rafters<=0 and rubble.size()<5 and id in ["sump","cell","loft","kiln","weir","market"]:
		var x := clampf(focus.x+rng.randf_range(-285,285),33,width-33)
		rubble.append([Vector2(x,focus.y-180),rng.randf_range(20,55),rng.randf_range(.55,1.25)])
		rafters = rng.randf_range(4.5,10.5)
	for i in range(rubble.size()-1,-1,-1):
		var bit: Array = rubble[i]
		var prior: float = bit[0].y
		bit[1] += 480*dt
		bit[0].y += bit[1]*dt
		var surface := float(ground)-depth_at(bit[0].x)
		for l in room.spec.ledges:
			if prior<=l[1] and bit[0].x>=l[0] and bit[0].x<=l[0]+l[2]:
				surface = minf(surface,l[1])
		if bit[0].y>=surface:
			rubble.remove_at(i)
			if surface>ground-20 and _gap(bit[0].x): continue
			bit[0].y = surface
			var db := clampf(linear_to_db(maxf(.01,bit[1]*bit[2]/520.0)),-22,-1)
			if water_at(bit[0])>0: ripple(bit[0],bit[2],true)
			else: game.sound.one("shutter" if material(bit[0])=="wood" else "small",bit[0],db,1.23-bit[2]*.22)

func _draw() -> void:
	if not enabled: return
	for bit in rubble: draw_rect(Rect2(bit[0],Vector2(3,2)*bit[2]),Color("938079"))
	if id=="kiln":
		for x in [92,228,509,737,906]:
			for i in 4:
				var t := fposmod(clock*(.24+phase*.11)+i*.25,1)
				draw_rect(Rect2(x-12+i*7,ground-54+54*t,2,5),Color("ffd481ab"))
	if id in ["nave","loft"]:
		for x in [186,478,841,1143]:
			var y := ground-317 if id=="nave" else 200
			var u: int = x+int(5*gust*sin(clock+x))
			draw_texture_rect_region(MILL,Rect2(u-24,y,48,48),Rect2(posmod(int(clock*4),4)*48,0,48,48))
	if id=="market":
		for x in [168,439,908,1162,1516]:
			var sway := gust*3*sin(clock*2+x)
			draw_set_transform(Vector2(x,ground-131),sway*.045)
			draw_texture_rect_region(PROP,Rect2(-32,0,64,64),Rect2(448,0,64,64))
			draw_set_transform(Vector2.ZERO)
		for span in ROOFS:
			for x in span:
				for j in 4:
					var t := fposmod(clock*1.5+j*.25+x,.99)
					draw_line(Vector2(x+gust*5,ground-81+t*79),Vector2(x+gust*6,ground-78+t*79),Color(.56,.76,.87,rain*.65))
	if id=="loft" or id=="kiln":
		for j in 5:
			var x := 118+j*219
			var y := ground-172-(j%2)*78
			draw_texture_rect_region(MILL,Rect2(x,y,48,48),Rect2(posmod(int(clock*(4+phase*2)),4)*48,48,48,48))
			for k in 46:
				draw_rect(Rect2(x+22,y-6*k+int(clock*22)%6,2,4),Color("bc8356"))
	if id in ["court","market","sump","weir","cell","nave"]:
		for x in range(31,width,29 if id=="court" else 87):
			if absf(x-focus.x)>380 or _gap(x): continue
			var dx: float = x-game.hero.position.x
			var push: float = maxf(0,1-absf(dx)/47)*signf(dx)
			draw_set_transform(Vector2(x,ground),.07*gust*sin(x+clock*3)+.43*push,Vector2.ONE*(1.0 if id=="court" else .58))
			draw_texture_rect_region(PLANT,Rect2(-32,-64,64,64),Rect2((x%8)*64,0,64,64))
			draw_set_transform(Vector2.ZERO)
	if id=="sump":
		for x in [472,1202,1537]:
			for j in 10:
				var u: int = x+j*3
				var y := ground-180+posmod(int(clock*171*water_speed)+j*43,131)
				draw_line(Vector2(u,ground-175),Vector2(u,ground),Color("82e0d72f"),3)
				draw_line(Vector2(u,y),Vector2(u,y+22),Color("a7efea57"))
				draw_rect(Rect2(u,ground-tide-3-sin(j+clock*11)*2,4,6),Color("e5ffdfbc"))
	for j in wildlife.size():
		var a: Array = wildlife[j]
		var x: float = a[0]
		var y := ground-5
		var dist: float = absf(x-game.hero.position.x)
		if dist<89 and a[1]==0 and id in ["market","loft","court"]:
			a[1] = clock
			game.sound.one("wings" if j%2 else "rat",Vector2(x,y),-3,1,2)
		var age: float = clock-a[1] if a[1]>0 else 0
		if age>2.8:
			if dist>400: a[1] = 0
			continue
		x += age*93*a[2]
		if id in ["market","loft","court"]:
			if j%2:
				y -= 105+int(age*64)
				for side in [-1,1]:
					draw_line(Vector2(x,y),Vector2(x+side*6,y-3+sin(clock*18)*3),Color("10101c"),2)
			elif not _gap(x):
				draw_rect(Rect2(x,y,9,4),Color("14101a"))
				draw_line(Vector2(x,y+1),Vector2(x-8,y+sin(clock*7)*2),Color("100e16"))
		elif id in ["weir","sump"]:
			draw_arc(Vector2(x+cos(clock+j)*61,ground+4),7,0,PI,7,Color("61908f"))

func _atmosphere() -> void:
	var x0 := focus.x-320
	var y0 := focus.y-180
	var hero: Vector2 = game.hero.position
	if id in ["nave","market","loft","court","weir"]:
		for i in 4:
			var u: float = (652 if id=="nave" else 327)+i*397
			var a := Vector2(u,ground-232)
			for j in 5:
				var k := 7+j*8
				air.draw_colored_polygon(PackedVector2Array([a+Vector2(-k,0),a+Vector2(k,0),a+Vector2(k+171,226),a+Vector2(65-k,226)]),Color(.68,.85,1,.018*light))
	if flash>0:
		air.draw_rect(Rect2(x0,y0,640,360),Color(.7,.85,1,flash))
	for i in mini(158,roundi(150*rain*density)):
		var pos: Vector2 = drops[i]
		var y := y0+fposmod(pos.y+clock*(295+i%6*43),374)
		var x := x0+fposmod(pos.x+clock*75+gust*(y-y0)*.24,663)-9
		var until := float(ground)
		if id=="market":
			for span in ROOFS:
				if x>=span[0] and x<span[1]: until = ground-110
		for l in room.spec.ledges:
			if x>=l[0] and x<=l[0]+l[2]: until = minf(until,l[1])
		if y>until:
			if y-until<16:
				air.draw_line(Vector2(x-2,until-1),Vector2(x+3,until-1),Color("9ac4d28a"))
				air.draw_rect(Rect2(x+1,until-4,1,1),Color("def7ff"))
			continue
		var length := minf(until-y,5+i%9)
		air.draw_line(Vector2(x,y),Vector2(x+gust*length*.31,y+length),Color(.65,.8,.91,.22+(i%4)*.065))
	for i in mini(128,int(density*(88 if phase==2 else 54))):
		var t := clock*(9+i%29)
		var x := x0+fposmod(i*191+t*.45+sin(clock+i)*gust*18,651)
		var y := y0+fposmod(i*91+(-t if id=="kiln" or weather=="Ash" else t*.61),365)
		var k := Color("ffda9680")
		var size := Vector2.ONE
		if weather=="Ash" or id=="kiln":
			k = Color("ff943de1") if i%3 else Color("68524f")
			size.y = 2
		elif weather=="Leaves":
			k = Color("c5a359bf") if i%2 else Color("96a353d2")
			size = Vector2(3,1+sin(clock*5+i))
		elif id=="sump" or id=="weir": k = Color("74fff9b7")
		air.draw_rect(Rect2(x,y,size.x,size.y),k)
	for l in lamps:
		if not l.enabled: continue
		var a: Vector2 = l.position
		air.draw_texture_rect(HALO,Rect2(a-Vector2(43,43),Vector2(86,86)),false,Color(1,.43,.15,.27*light))
		for j in 8:
			var u := fposmod(clock*.38+j*.125,1)
			var q := a+Vector2(u*gust*24+sin(u*6+clock+a.x)*u*9,-59*u)
			if id in ["kiln","cell","nave"]:
				air.draw_texture_rect(MIST,Rect2(q.x-16,q.y-9,28+u*18,20),false,Color(.84,.77,.82,.78-u*.7))
			if j<3: air.draw_rect(Rect2(a.x+sin(clock*3+j)*10,a.y+cos(clock*4+j)*7,1,2),Color("ffe4a8"))
	for i in 8:
		var x := x0+fposmod(clock*(9+i)+i*172,1100)-356
		var y := y0+153+(i*47)%155
		air.draw_texture_rect(MIST,Rect2(x,y,387,58),false,Color(.74,.85,1,fog*1.8))
	if id in ["sump","weir"]:
		for i in 17:
			var x := x0+fposmod(i*39+clock*9,644)
			var y := ground+fposmod(i*13-clock*6,46)
			air.draw_rect(Rect2(x,y,2+i%5,1),Color("91c597b5"))
			if i%4==1:
				var u := x+cos(i+clock)*23
				air.draw_line(Vector2(u,y+6),Vector2(u+sin(clock*6)*8,y+8),Color("102937bf"),2)
	for w in waves:
		var n := mini(7,int(w[1]*14))
		var pos: Vector2 = w[0]
		var weight: float = w[2]
		air.draw_texture_rect_region(SPLASH,Rect2(pos-Vector2(16,27)*weight,Vector2(32,32)*weight),Rect2(n*32,0,32,32))
		air.draw_line(pos-Vector2(n*3,0),pos+Vector2(n*3,0),Color(.8,.94,1,.51*(1-n*.12)))

func _foreground() -> void:
	if id in ["court","market","weir","cell","sump"]:
		for j in 3:
			var x := focus.x-412+j*390-fposmod(focus.x*.26,271)
			var y := focus.y-275+11*sin(clock*1.2+j)
			near.draw_texture_rect_region(NEAR,Rect2(x,y,256,175),Rect2(0 if id=="court" else 256,0,256,192),Color(.28,.32,.45,.77))
	near.draw_rect(Rect2(focus.x-320,ground+54,640,26),Color("090b1688"))

func _prepare_water() -> void:
	tide = 12 if id=="sump" and game.high else 2
	for span in POOLS.get(id,[]):
		var water := ColorRect.new()
		water.mouse_filter = Control.MOUSE_FILTER_IGNORE
		water.z_index = 4
		water.position.x = span[0]
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/world/tide.gdshader")
		water.material = mat
		mat.set_shader_parameter("shallow",id not in ["weir","sump"])
		add_child(water)
		planes.append([water,span])
	_water(0)

func depth_at(x: float) -> float:
	for pair in planes:
		var span: Array = pair[1]
		if x>=span[0] and x<=span[1]:
			if id=="weir" and room.drained and absf(x-520)<58: return 0.0
			return tide if id in ["weir","sump"] else float(span[2])
	return 0

func water_at(pos: Vector2) -> float:
	var depth := depth_at(pos.x)
	return depth if depth>0 and pos.y>=ground-depth-2 else 0.0

func ripple(pos: Vector2, power: float, audible:=false) -> void:
	var depth := water_at(pos)
	if depth<=0 or not enabled: return
	var where := Vector2(pos.x,ground-depth)
	if waves.size()>=18: waves.pop_front()
	waves.append([where,0.0,clampf(power*(1.32 if depth>=8 else .82),.36,2.75)])
	if audible: game.sound.one("plunge" if power>=1.6 else "splash",where,-7+minf(power*3,6),1.13-power*.11,.1)

func _water(dt: float) -> void:
	tide_target = (13 if game.high else 2) if id=="sump" else 8+phase*2
	tide = move_toward(tide,tide_target,dt*12)
	for pair in planes:
		var plane: ColorRect = pair[0]
		var span: Array = pair[1]
		var depth := tide if id in ["weir","sump"] else float(span[2])
		plane.position.y = ground-depth
		plane.size = Vector2(span[1]-span[0],depth+(80 if id in ["weir","sump"] else 1))
		plane.visible = enabled
		plane.material.set_shader_parameter("time",clock*water_speed)
		plane.material.set_shader_parameter("surface",(plane.position.y-focus.y+180)/360.0)
		plane.material.set_shader_parameter("reflecting",reflections)
		plane.material.set_shader_parameter("force",quake+.22*phase)
		plane.material.set_shader_parameter("drained",id=="weir" and room.drained)
	for i in range(waves.size()-1,-1,-1):
		waves[i][1] += dt
		if waves[i][1]>.55: waves.remove_at(i)
	spray_tick -= dt
	if spray_tick<=0 and not planes.is_empty() and rain>0:
		spray_tick = .12/maxf(.02,rain)
		var span: Array = planes[rng.randi()%planes.size()][1]
		ripple(Vector2(rng.randf_range(span[0],span[1]),ground),.38)
