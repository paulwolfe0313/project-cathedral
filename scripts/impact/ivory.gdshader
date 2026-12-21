shader_type canvas_item;

uniform float amount : hint_range(0., 1.) = 0.;
uniform vec2 atlas = vec2(0.);

// The atlas only. Untextured debug primitives, HUD strokes, glows,
// droplets and multipart scenery on another sheet keep their own inks.
void fragment() {
	vec2 size = 1. / TEXTURE_PIXEL_SIZE;
	bool sheet = atlas.x == 0. ? min(size.x,size.y)>32. : all(lessThan(abs(size-atlas),vec2(.5)));
	if (sheet && COLOR.a > .91 && amount > 0.) {
		vec2 x = vec2(TEXTURE_PIXEL_SIZE.x,0.);
		vec2 y = vec2(0.,TEXTURE_PIXEL_SIZE.y);
		float rim = min(min(texture(TEXTURE,UV+x).a,texture(TEXTURE,UV-x).a),
						min(texture(TEXTURE,UV+y).a,texture(TEXTURE,UV-y).a));
		float ink = dot(COLOR.rgb,vec3(.21,.72,.07));
		vec3 dye = vec3(1.,.95,.83) * (.87+.13*COLOR.rgb);
		float grain = mix(.65,1.,smoothstep(.03,.32,ink));
		COLOR.rgb = mix(COLOR.rgb,dye,amount*mix(.16,grain,rim));
	}
}
