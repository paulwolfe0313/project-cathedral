shader_type canvas_item;
// Keep offsets on whole texels. Architecture and collision edges stay planted.
uniform int zone;
uniform float gust;
uniform float seconds;
uniform float intensity;
void fragment() {
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	float ground = 1.0/TEXTURE_PIXEL_SIZE.y-80.;
	float h = ground-p.y;
	float a = sin(seconds*2.4+p.y*.065+p.x*.017);
	float dx = 0.;
	if (zone==0 && h>70. && h<120.) {
		dx = gust*a*2.6*smoothstep(0.,50.,120.-h);
	} else if (zone==1 && h>143. && h<313.) {
		float d = min(min(abs(p.x-188.),abs(p.x-478.)),min(abs(p.x-841.),abs(p.x-1143.)));
		if(d<24.) dx = gust*a*5.*smoothstep(0.,132.,313.-h);
	} else if (zone==4 || zone==6) {
		float crown = smoothstep(75.,259.,h);
		dx = gust*crown*(2.*sin(seconds*1.8+p.x*.008)+1.7*a);
	} else if (zone==7 && h>36. && h<190.) {
		dx = (sin(seconds*6.+p.y*.16)+sin(seconds*8.4+p.y*.1+p.x*.05))*intensity*.59;
	}
	vec4 ink = texture(TEXTURE,UV+vec2(round(dx)*TEXTURE_PIXEL_SIZE.x,0.));
	COLOR = ink;
}
