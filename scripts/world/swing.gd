extends Node2D
# Hold Grip at the lower end. This small optional arc sits over existing safe ground.
@export var length := 126.0
var angle := 0.0
var angular_velocity := 0.0
var wind := 0.0
var held := false
var lock := 0.0

func end_point() -> Vector2:
	return Vector2(sin(angle),cos(angle))*length

func move_rider(p,dt: float) -> bool:
	lock = maxf(0,lock-dt)
	var wants := Input.is_action_pressed("grip")
	var jump := Input.is_action_just_pressed("jump")
	var grip := global_position+end_point()+Vector2(0,31)
	if held and (not wants or jump or p.hurt>0 or p.position.distance_to(grip)>35):
		held = false
		lock = .28
		if p.hurt<=0:
			p.velocity = Vector2(cos(angle),-sin(angle))*angular_velocity*length
			if jump: p.velocity.y -= 173
			p.game.sound.one("leaf",p.position)
		return false
	if not held and wants and lock<=0 and p.position.distance_to(grip)<23 and p.hurt<=0 and p.swing_time+p.healing+p.rolling<=0:
		held = true
		angular_velocity = clampf(p.velocity.x/length,-1.7,1.7)
		p.game.sound.one("rope",grip)
	if not held: return false
	angular_velocity += Input.get_axis("move_left","move_right")*dt*5.0
	p.velocity = Vector2.ZERO
	if (p.game.physical and not p.Footing.can_step(p,grip)) or p.move_and_collide(grip-p.position):
		held = false
		lock = .22
		return false
	if absf(angular_velocity)>1.2: p.game.sound.one("rope",grip,-5,1,.7)
	return true

func _physics_process(dt: float) -> void:
	if not get_parent().game.playing(): return
	angular_velocity += (-8.5*sin(angle)+wind*.25)*dt
	angular_velocity *= exp(-dt*(.22 if held else .94))
	angle += angular_velocity*dt
	if absf(angle)>.95:
		angle = signf(angle)*.95
		angular_velocity *= -.35
	queue_redraw()

func _draw() -> void:
	var tip := end_point()
	# Match the raised hands while preserving the rider's root and collision arc.
	if get_parent().game.hero.tuned: tip.y -= 27
	for i in 22:
		var pos := tip*i/22.0
		var sway := sin(PI*i/22)*angular_velocity*2
		pos.x += sway
		draw_line(pos,pos+tip/21,Color("20191c"),4)
		draw_line(pos,pos+tip/23,Color("b99764"),2)
		if i%3==0: draw_circle(pos+Vector2(3,1),3,Color("547141"))
	draw_circle(tip,5,Color("795635"))
	draw_circle(tip,3,Color("ffd586"))
