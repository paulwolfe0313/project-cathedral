extends AnimatableBody2D
# Layer 16 is physical cover for weapons. Add layer 1 when this should
# also impede locomotion. The same node works as a moving screen or lift.
var extent: Vector2
var durability := -1
var surface := "wood"
var travel := Vector2.ZERO
var clock := 0.0
var rest: Vector2
var impacts := 0

func mount(center: Vector2,dimensions: Vector2,material_id: String,life:=-1) -> void:
	position = center
	rest = center
	extent = dimensions
	durability = life
	surface = material_id
	set_meta("surface",surface)
	sync_to_physics = false
	collision_layer = 16
	collision_mask = 0
	z_index = 4
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = dimensions
	add_child(shape)

func _physics_process(dt: float) -> void:
	if travel!=Vector2.ZERO:
		clock += dt
		position = rest+travel*sin(clock*2.3)

func absorb(_kind: String) -> void:
	impacts += 1
	if durability<0: return
	durability -= 1
	if durability<=0:
		collision_layer = 0
		queue_free()

func _draw() -> void:
	var box := Rect2(-extent/2,extent)
	draw_rect(box.grow(1),Color("141222"))
	draw_rect(box,Color("713e2b") if surface=="wood" else Color("51556a"))
	for i in range(2,int(extent.x)-1,4):
		var top := box.position+Vector2(i,0)
		draw_line(top,top+Vector2(0,extent.y),Color("c08b55") if surface=="wood" else Color("9aa1ac"))
	for j in [0,extent.y-3]:
		draw_rect(Rect2(box.position+Vector2(0,j),Vector2(extent.x,3)),Color("ad844a"))
	for j in range(5,int(extent.y),16):
		draw_rect(Rect2(box.position+Vector2(0,j),Vector2(extent.x,3)),Color("292333"))
