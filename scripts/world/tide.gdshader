shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float time;
uniform float surface;
uniform float force;
uniform bool shallow;
uniform bool reflecting;
uniform bool drained;
void fragment() {
	float x = floor(SCREEN_UV.x*640.0);
	float y = floor((SCREEN_UV.y-surface)*360.0);
	float wave = sin(x*.074+time*2.6)+.65*sin(x*.24-time*3.2);
	float ripple = sin(time*3.0+y*.7+x*.044)+sin(y*1.77-time*2.0+x*.016);
	float offset = floor(ripple*(1.0+force)+wave);
	vec2 mirror = vec2(SCREEN_UV.x+offset/640.,surface-(max(y,0.)+3.)/360.);
	vec3 ref = reflecting ? texture(screen_tex,clamp(mirror,vec2(0.),vec2(1.))).rgb : vec3(.1,.21,.25);
	vec3 col = mix(ref*vec3(.63,.96,1.1)+vec3(.015,.08,.095),vec3(.022,.056,.103),UV.y*(shallow?.22:.98));
	if (ripple>1.78) col += vec3(.125,.19,.18);
	if(y<=max(0.,floor(wave*.7+force))) col = mix(col, vec3(.37,.72,.72),.54);
	float alpha = shallow?.61:.86;
	if(drained && abs(UV.x-.482)<.055) alpha = 0.;
	COLOR = vec4(col,alpha);
}
