shader_type canvas_item;
render_mode unshaded;

uniform sampler2D surface : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	float depth = UV.y;
	float row = floor(FRAGCOORD.y * 0.5);
	float ripple = sin(0.53 * row + TIME * 2.0) + sin(1.33 * row + TIME * 3.8);
	vec2 reflected = SCREEN_UV + vec2(ripple * (1.0 + 4.0 * depth), -depth * 220.0) * SCREEN_PIXEL_SIZE;
	vec3 image = texture(surface, clamp(reflected, vec2(0.0), vec2(1.0))).rgb;
	vec3 tint = vec3(0.02, 0.105, 0.16) * (1.0 - 0.77 * depth);
	float foam = step(1.39, ripple + sin(UV.x * 147.0 + row + TIME)) * (1.0-depth);
	COLOR = vec4(tint + image * vec3(0.35, 0.61, 0.64) * (1.0-depth)
		+ foam * vec3(0.02, 0.14, 0.16), 0.8);
}
