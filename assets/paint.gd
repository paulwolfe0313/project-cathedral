extends Node2D

# Shared primitives in the 640 x 360 pixel grid.
static var halo: GradientTexture2D

func box(x: float, y: float, w: float, h: float, ink: Color) -> void:
	draw_rect(Rect2(x, y, w, h), ink)

func line(a: Vector2, b: Vector2, ink: Color, width := 1.0) -> void:
	draw_line(a, b, ink, width)

func poly(points: Array, ink: Color) -> void:
	var shape := PackedVector2Array()
	for i in range(0, points.size(), 2):
		shape.append(Vector2(points[i], points[i+1]))
	draw_colored_polygon(shape, ink)

func glow(at: Vector2, rx: float, ry: float, ink: Color) -> void:
	if not halo:
		halo = GradientTexture2D.new()
		halo.width = 256
		halo.height = 256
		halo.fill = GradientTexture2D.FILL_RADIAL
		halo.fill_from = Vector2(0.5, 0.5)
		halo.fill_to = Vector2(1, 0.5)
		halo.gradient = Gradient.new()
		halo.gradient.offsets = PackedFloat32Array([0, 0.24, 0.57, 1])
		halo.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.65), Color(1,1,1,0.18), Color(1,1,1,0)])
	var radius := Vector2(rx, ry)
	draw_texture_rect(halo, Rect2(at-radius, radius*2), false, ink)
