extends RefCounted
# Presentation receives actual contacts. It never drives a timer, attack or collision.
var game
var last := ""
var steps := 0
var next_breath := 0.0
var fall_speed := 0.0
var ladder_step := 0
var strike_index := 0
var plate_index := 0
var exhausted := false
var last_direction := 0

func reset() -> void:
	last = ""
	last_direction = 0
	next_breath = 3
	fall_speed = 0
	strike_index = 0
	plate_index = 0

func surface(at: Vector2) -> String:
	if game.intake and at.y>850: return "stone"
	if game.current=="cistern" and at.y>465: return "metal"
	if game.current=="lift" and at.y>=598: return "metal"
	return game.room.world.material(at) if game.room.world else "stone"

func step(p, gait: String) -> void:
	var at: Vector2 = p.global_position
	steps += 1
	var db: float = {"step":-6,"walk":-2,"run":1}[gait]
	if game.intake: game.intake.on_floor_beat()
	if p.barefoot():
		game.sound.one("wet" if surface(at)=="wet" else "dirt",at,db-2,1.18 if steps%2 else 1.12)
	else: game.sound.one(surface(at),at,db,1.06 if gait=="run" else 1.0)
	if game.room.world: game.room.world.ripple(at,1.08 if gait=="run" else .62)
	if steps%2 or gait=="run":
		var kit: String = {"plate":"plate","coat":"mail"}.get(game.gear.armor,"cloth" if steps%3 or p.barefoot() else "leather")
		game.sound.one(kit,at,db,1,.18)

func motion(p,dt: float) -> void:
	var at: Vector2 = p.global_position
	var clip: String = p.art.clip
	var sound = game.sound
	if p.is_on_floor() and absf(p.velocity.x)>40:
		var direction := int(signf(p.velocity.x))
		if last_direction!=0 and last_direction!=direction: sound.one("gravel",at,-8,1.12,.35)
		last_direction = direction
	if not game.physical and last=="fall" and p.velocity.y>410: sound.one("effort",at,-5,1.06,3)
	fall_speed = maxf(fall_speed,p.velocity.y)
	if clip!=last:
		match clip:
			"roll": sound.one("roll",at)
			"jump":
				sound.one("jump",at)
				sound.one("jump_vo",at,-3,1,2.5)
				if game.room.world: game.room.world.ripple(at,1.15,true)
			"fall":
				if last!="apex": sound.one("cloth",at,-4)
			"land":
				if p.fall_brace>0:
					last = clip
					fall_speed = 0
					return
				sound.one("land",at,clampf(fall_speed*.025-10,-7,2))
				sound.one(surface(at),at,-2)
				if fall_speed>365: sound.one("effort",at,-3,.9)
				if game.room.world: game.room.world.ripple(at,clampf(fall_speed/237,.7,2.4),true)
		if last=="ladder": sound.one("climb",at,-2)
		if last=="roll": sound.one("gravel",at,-5)
		last = clip
	if p.is_on_floor(): fall_speed = 0
	if clip=="ladder" and ladder_step!=int(p.climbing*2):
		ladder_step = int(p.climbing*2)
		sound.one("climb",at)
		sound.one("jump_vo",at,-7,.94,3)
	if p.exhausted and not exhausted: sound.one("tired",at)
	exhausted = p.exhausted
	next_breath -= dt
	if next_breath<=0:
		if clip=="idle": sound.one("tired" if p.health<p.max_hp*.28 else "breath",at,-4)
		for foe in game.foes:
			if is_instance_valid(foe) and foe.kind!="watchman" and foe.hp>0 and at.distance_to(foe.position)<465 and foe.state in ["patrol","idle","return","dormant"]:
				sound.one(foe.kind+"_idle",foe.position,-1,1,1.8)
				break
		next_breath = sound.library.rng.randf_range(4.5,8.5)

func cut(p) -> void:
	var at: Vector2 = p.global_position-Vector2(0,25)
	var id: String = game.gear.weapon
	var pitch: float = {"cross":1.0,"return":1.06,"thrust":1.08,"running_cut":1.02,
		"counter":1.14,"rake":.9,"judgement":.78,"reprise":1.04,"sundering":.74,"plunge":.81,
		"heavy":.92,"air_cut":1.09,"rise":1.13,"pierce":.87,"mercy":.76}.get(p.form,1)
	if id in ["great","tine"]: pitch *= .88
	var effect := "heavy" if p.heavy or p.form=="mercy" else "slash"
	if p.form in ["thrust","pierce"]: effect = "thrust"
	if id=="knife": effect = "knife"
	if id=="shears": effect = "shears"
	if id=="": effect = "cloth"
	if id=="cudgel":
		effect = "cloth"
		game.sound.one("flight",at,-12,.8 if p.heavy else 1.08)
	if not p.heavy and id=="blade" and strike_index%4==0:
		game.sound.play_cue(game.sound.Library.SWING,at,{"pitch":pitch})
	else: game.sound.one(effect,at,0,pitch)
	strike_index += 1
	if p.heavy or p.combo==3: game.sound.one("power" if p.swing_damage>45 else "effort",at)
	elif strike_index%3==0: game.sound.one("effort",at,-3)
	if p.heavy and game.room.world: game.room.world.ripple(p.position,1.75,true)

# Resolve only the material under a confirmed contact. Secondary rattles share its position.
func armor_of(foe) -> String:
	return {"watchman":"leather","guardian":"plate","pell":"plate","sentinel":"plate","halberdier":"mail",
		"archer":"leather","sister":"cloth","wraith":"spirit"}.get(foe.kind,"flesh")

func impact(source: String, material: String, at: Vector2, damage: int, speed: float, heavy:=false) -> void:
	var sound = game.sound
	var db := clampf((speed-235.0)*.008+(damage-20)*.055,-4,1.5)
	var pitch := .84 if source in ["guardian","antler","great"] else 1.12 if source=="knife" else 1.0
	var ranged := source in ["arrow","fire","bolt"]
	var hard := material in ["plate","mail","metal"]
	var event := "flesh"
	if source=="cudgel":
		event = "iron" if hard else "wood" if material in ["wood","stone"] else "flesh"
		sound.one("stick",at,-3,.72 if heavy else .96,.04)
	elif source in ["star","needle","chime","spell","wraith","curse"] or material=="spirit":
		event = "magic"
	elif source in ["wick","wax"]:
		event = "wax"
	elif material=="stone":
		event = sound.Library.STONE if ranged else "blade_rock"
	elif material=="wood":
		event = "stick"
	elif hard:
		if material=="plate" and source in ["blade","great","tine","shears"]:
			event = sound.Library.PLATE if plate_index%4==0 else "steel"
			plate_index += 1
		else:
			event = "ring" if material=="mail" or ranged or source in ["hound","guardian"] else "steel"
	elif ranged:
		event = "pierce"
	elif material in ["cloth","leather"]:
		event = "tear"
	if event in [sound.Library.PLATE,sound.Library.STONE]:
		sound.play_cue(event,at,{"db":db,"pitch":pitch})
	else:
		sound.one(event,at,db,pitch,.035,"Impacts")
	if material=="leather":
		sound.one("leather",at,-4,.92,.12)
	if hard and (heavy or source in ["guardian","antler","pell"]):
		if event!="ring": sound.one("ring",at,-5,.83)
		sound.one("plate" if material=="plate" else "mail",at,-3,.88,.12)
	elif source=="guardian" and material=="stone":
		sound.one("small",at,-3,.82,.16)
	elif source=="hound" and hard:
		sound.one("claw",at,-6,1.12,.18,"Impacts")

func contact(p,foe,damage: int) -> void:
	var at: Vector2 = foe.global_position-Vector2(0,foe.size_px.y*.61)
	var speed: float = p.reach/maxf(.1,p.swing_total*.62)+p.velocity.length()
	if foe.kind=="turnkey" and game.gear.weapon=="":
		# A blunt, muffled strike. Never play the sword/flesh cue here.
		game.sound.one("land",at,-2,.94 if p.heavy else 1.25,0.0,"Impacts")
		game.sound.one("cloth",at,-4,.78,0.0,"Impacts")
		if foe.hp<=0: game.sound.one("tired",at,-2,.88)
	else:
		impact(game.gear.weapon,armor_of(foe),at,damage,speed,p.heavy)
	if p.form=="mercy": game.sound.one("critical",at)
	if game.room.world and p.heavy: game.room.world.quake = .27

func enemy_step(foe) -> void:
	var pos: Vector2 = foe.global_position
	if game.hero.position.distance_to(pos)>520: return
	if foe.uid=="cistern.raker":
		game.second.sound("drain_step",pos)
		return
	var db := 0 if foe.boss else -8
	game.sound.one("iron" if foe.armored() else surface(pos),pos,db,.86 if foe.boss else 1,.09,"Bosses" if foe.boss else "Enemies")
	if game.room.world: game.room.world.ripple(pos,1.83 if foe.boss else .68,foe.boss)

func enemy(foe,state: String) -> void:
	var pos: Vector2 = foe.global_position
	if foe.is_queued_for_deletion() or pos.distance_to(game.hero.global_position)>680: return
	var sound = game.sound
	var kind: String = foe.kind
	match state:
		"alert","tell","intro":
			sound.one(kind+"_warn",pos,0,1,.55)
			if state=="tell":
				var prep: String = {"archer":"draw","sister":"spell","wraith":"spell","guardian":"plate","pell":"shears","penitent":"chain","antler":"roots","hound":"gravel"}.get(kind,"draw_sword")
				sound.one(prep,pos,-3)
		"strike":
			var attack: String = {"archer":"bow","guardian":"mace","pell":"shears","antler":"emerge","sister":"magic","wraith":"magic","hound":"claw","halberdier":"thrust"}.get(kind,"slash")
			if foe.move=="bash": attack = "heavy"
			if foe.move in ["veil","shift"]: attack = "spell"
			if foe.move=="wax": attack = "wax"
			sound.one(attack,pos)
			if foe.boss and game.room.world:
				game.room.world.quake = .6
				game.room.world.ripple(pos,2.4,true)
		"transform":
			sound.one("transform" if kind=="pell" else "crown",pos)
			if game.room.world: game.room.world.quake = 1.4
		"stun":
			if foe.guard_break: sound.one("block",pos)
		"investigate": sound.one(kind+"_idle",pos,-5,1,1.8)
		"flank","return": sound.one("leather",pos,-6,1,1.5,"Enemies")
		"recover": sound.one("mail" if foe.armored() else "leather",pos,-5)
		"dead":
			sound.cooldowns.erase("Enemy vocals")
			sound.one(kind+"_death",pos)
			sound.one("crash" if foe.armored() else "land",pos)
			if game.room.world: game.room.world.ripple(pos,1.7,true)

func hurt(p,taken: int,source: String,at: Vector2,speed: float) -> void:
	var armor: String = {"plate":"plate","coat":"mail"}.get(game.gear.armor,"flesh")
	impact(source,armor,at if at.is_finite() else p.global_position-Vector2(0,22),taken,speed)
	game.sound.cooldowns.erase("Player vocals")
	game.sound.one("fall" if p.health<=0 else "agony" if taken>25 else "hurt",p.global_position)
