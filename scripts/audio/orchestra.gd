extends Node
# Local two-deck score. A single composition contains each boss intro and both phases.
var g
var stage
var decks := []
var target := ""
var last_bed := ""
var bookmarks := {}
var speed := .7
var cue_left := 0.0
var cue := ""
var previous := ""
var combat := 0.0
var wall_time := 0.0
const WATCH := [[2.1,"wood",-12,.76],[5.0,"gear",-14,1.12],[7.3,"stone",-11,.78],[7.86,"stone",-12,.9],[13.2,"chain",-13,.84],[17.8,"bell",-14,.82],[21.9,"rope",-12,.75]]

func bind(session, bus=null) -> void:
	g = session
	stage = bus if bus else g.sound
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = "Music"
		add_child(player)
		decks.append({"player":player,"key":"","weight":0.0,"end":0.0,"start":0.0})

func sting(key: String) -> void:
	var name_id := "score."+key
	if not stage.library.available(name_id): return
	cue = name_id
	cue_left = stage.library.entries[name_id].seconds
	switch(cue,.45)

func follow(live: bool) -> void:
	if g.mode=="inspect" or not g.visible:
		last_bed = ""
		stage.ambience("")
		switch("",.4)
		return
	var region: String = g.current
	var bed: String = stage.Library.NAVE if region=="nave" else region
	if region=="intake":
		bed = "loft" if g.hero.position.y>600 and g.hero.position.x<1100 else "cell"
	if region in ["office","ropewalk","archive","yard"]: bed = "loft" if region in ["ropewalk","yard"] else "cell"
	if region in ["cistern","lift"]: bed = "kiln" if region=="cistern" else "loft"
	if not live: bed = "wind"
	elif g.mode=="travel": bed = ""
	if bed!=last_bed:
		last_bed = bed
		stage.ambience(bed,1.0,1.0,-8.0 if bed=="loft" and region in ["intake","yard","ropewalk","lift"] else 0.0)
		stage.acoustics(.28 if bed=="kiln" else .06 if region in ["market","court"] else .18,false)
	if live and g.mode=="dead":
		if previous!="dead": sting("death")
		previous = "dead"
		return
	if live and region=="yard" and g.second:
		cue_left = 0
		previous = g.mode
		var officer = g.second.rusk
		if not g.second.downbeat or not officer or officer.hp<=0: switch("",.3)
		else:
			var music := "score.rusk" if stage.library.available("score.rusk") else "score.pell"
			switch(music+("#2" if officer.phase==2 else "#1"),.27)
		return
	if live and is_instance_valid(g.boss) and g.boss.active and g.boss.hp>0:
		cue_left = 0
		previous = "boss"
		switch("score."+g.boss.kind+("#2" if g.boss.phase==2 else "#1"),.65)
		return
	if previous=="boss" and g.victory_delay>0:
		sting("victory")
	if previous!="victory" and g.mode=="victory" and g.flags.has("boss.kiln.pell") and g.flags.has("boss.weir.antler"):
		sting("end")
	previous = g.mode
	if not live: cue_left = 0
	if cue_left>0 or g.mode=="travel": return
	if live and region in ["office","archive","ropewalk","lift","cistern"]:
		switch("score.kiln" if region=="cistern" else "score.loft" if region=="ropewalk" else "",1.2)
		return
	if live and region=="intake":
		switch("" if g.flags.has("intake.dead") or (g.intake and g.intake.last and not g.intake.has("service")) else "score.cell",.48 if g.mode=="collection" else 1.7)
		return
	switch("score."+region if live else "score.court",1.65)

func switch(key: String, fade: float) -> void:
	if target==key: return
	target = key
	speed = 1/maxf(fade,.08)
	for d in decks:
		if d.key==key and d.player.playing: return
	if key=="": return
	var base := key.get_slice("#",0)
	var clip: AudioStream = stage.library.select(base)
	if not clip: return
	var deck: Dictionary = decks[0] if decks[0].weight<=decks[1].weight else decks[1]
	var phase := key.get_slice("#",1)
	var entry: Dictionary = stage.library.entries[base]
	var start := 102.0 if phase=="2" else 0.0
	if phase=="" and entry.loop: start = bookmarks.get(key,0.0)
	deck.key = key
	deck.start = 6.0 if phase=="1" else 102.0 if phase=="2" else 0.0
	deck.end = 102.0 if phase=="1" else entry.seconds if entry.loop else 0.0
	deck.weight = 0.0
	deck.player.stream = clip
	deck.player.volume_db = -80
	deck.player.play(start)

func _process(dt: float) -> void:
	if g and last_bed=="wind" and g.mode=="title":
		var next := wall_time+dt
		for marker in WATCH:
			if wall_time<marker[0] and next>=marker[0]:
				stage.one(marker[1],null,marker[2],marker[3],.1,"Ambience")
		wall_time = fposmod(next,24.)
	elif g and g.mode=="play":
		wall_time = 0.0
	cue_left = maxf(0,cue_left-dt)
	combat = move_toward(combat,1.0 if g and g.hero.swing_time>0 else 0.0,dt)
	for d in decks:
		if d.key=="": continue
		var current: bool = d.key==target
		var pos: float = d.player.get_playback_position()
		d.weight = move_toward(d.weight,1 if current else 0,dt*speed)
		if d.weight<=0 and not current:
			if d.end>0 and "#" not in d.key: bookmarks[d.key] = fmod(pos,d.end)
			d.player.stop()
			d.player.stream = null
			d.key = ""
			continue
		var boss: bool = "#" in d.key
		var volume: float = (-8.0 if boss else -12.0 if d.end>0 else -10.0)-stage.duck*17+combat*1.8
		if d.end>0 and current:
			# Cross the boundary with an overlap. Never let phase one run on into phase two.
			if pos>=d.end-.55 or not d.player.playing:
				var other: Dictionary = decks[1] if d==decks[0] else decks[0]
				if other.key=="":
					other.player.stream = d.player.stream
					other.player.volume_db = -80
					other.weight = 0.0
					other.key = target
					other.start = d.start
					other.end = d.end
					other.player.play(d.start)
					d.key = "out"
					speed = 2.1
		if g and g.current=="yard" and g.second and g.second.rusk and g.second.rusk.pinned: volume -= 12.
		d.player.volume_db = volume+linear_to_db(maxf(.0001,sin(d.weight*PI*.5)))
