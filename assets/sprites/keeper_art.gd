extends "res://assets/sprites/knight_art.gd"

func _process(delta: float) -> void:
	super._process(delta if knight.game and knight.game.playing() else 0)

func _weapon(speed: float,bob: float,roll: float,air: bool) -> void:
	if roll>0 or not knight.game:
		return
	var gear: Dictionary = knight.game.gear
	if gear.armor!="":
		var rim := Color("7bb9bc") if gear.armor=="plate" else GOLD
		box(-11,-6,10,2,rim)
		box(-12,-4,3,7,rim)
		box(-6,-19,11,1,rim)
		box(-7,2,16,2,rim)
	if not knight.ladder.is_empty():
		var hand := Vector2(8,-10+sin(knight.position.y*0.17)*8)
		line(Vector2(1,-6),hand,DARK,6)
		line(Vector2(1,-6),hand,LIGHT,3)
		return
	var theta := 0.37-speed*0.34
	var pivot := Vector2(roundf(speed*2),-bob)
	var arm := Vector2(10,1)
	if knight.swing_time>0:
		theta = knight.swing_angle()
		arm = Vector2(6,-3)+Vector2.from_angle(theta)*10
	elif knight.charge>0:
		theta = -1.38-knight.charge*1.4
		arm = Vector2(6,-9)
	elif air:
		theta = -0.6
	elif gear.weapon in ["great","tine","shears"]:
		theta -= 0.2
	if knight.healing>0:
		arm = Vector2(9,-10)
	line(Vector2(5,-5),arm,DARK,7)
	line(Vector2(5,-5),arm,STEEL,4)
	draw_set_transform(pivot+arm,theta)
	if knight.healing>0:
		draw_circle(Vector2.ZERO,5,DARK)
		draw_circle(Vector2.ZERO,4,Color("ffaf4d"))
		glow(Vector2.ZERO,25,28,Color("ff9e3769"))
		return
	if gear.weapon=="":
		box(-3,-3,6,6,LIGHT)
		return
	var length: int = knight.reach-(15 if knight.swing_time>0 else 26)
	if knight.swing_time>0 and knight.heavy:
		length += 12
	var width := 5 if gear.weapon=="great" else 2
	box(-6,-2,11,4,DARK)
	box(-6,-1,3,2,GOLD)
	var edge := Color("ffd483") if gear.weapon=="shears" else (Color("92fffa") if gear.weapon=="tine" else WHITE)
	poly([3,-width-1,length-7,-width-1,length+1,0,length-7,width+1,3,width+1],DARK)
	poly([4,-width,length-7,-width,length,0,length-7,width,4,width],LIGHT)
	poly([4,-width,length-7,-width,length,0,4,0],edge)
	if gear.weapon=="great":
		box(7,0,length-17,2,STEEL)
		for i in 4:
			box(10+i*6,-3,2,2,GOLD)
	elif gear.weapon=="tine":
		for side in [-1,1]:
			poly([length-24,0,length-14,8*side,length-5,13*side,length-14,5*side],edge)
		glow(Vector2(length-10,0),19,15,Color("56f6ff80"))
	elif gear.weapon=="shears":
		poly([4,0,length-5,6,length-1,12,5,5],GOLD)
		draw_arc(Vector2(-4,5),4,0,TAU,12,GOLD,2)
		draw_arc(Vector2(-4,-4),4,0,TAU,12,GOLD,2)
	box(2,-6,2,12,GOLD)
	box(1,-2,4,4,Color("ffe9a0"))
