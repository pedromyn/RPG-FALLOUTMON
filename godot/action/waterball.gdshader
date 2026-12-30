// A flying drop: clear teal body, hard highlight, inked rim, moving ripples.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(0.28, 0.72, 0.86);
varying vec3 world;
varying vec3 nrm;

float h(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 v) {
	vec2 i = floor(v), f = fract(v);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = NORMAL;
	float ripple = 0.014 * sin(VERTEX.y * 18.0 + TIME * 9.0) + 0.010 * sin(VERTEX.x * 14.0 - TIME * 7.0);
	VERTEX += NORMAL * ripple;
}

void fragment() {
	float fres = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float wave = n2(world.xz * 6.0 + vec2(TIME * 1.4, -TIME * 1.1)) * 0.55 + n2(world.xy * 8.0 - vec2(0.0, TIME * 1.8)) * 0.45;
	vec3 deep = tint * 0.62;
	vec3 mid = tint;
	vec3 foam = vec3(0.90, 0.98, 1.0);
	vec3 c = mix(deep, mid, 0.45 + wave * 0.4);
	c = mix(c, foam, smoothstep(0.62, 0.86, wave) * 0.55);
	float glint = step(0.42, nrm.y) * step(nrm.y, 0.86) * step(-0.70, nrm.x) * step(nrm.x, -0.22);
	c = mix(c, vec3(1.0), glint);
	float edge = smoothstep(0.62, 0.92, fres);
	c = mix(c, vec3(0.10, 0.22, 0.32), edge);
	ALBEDO = c;
	ALPHA = mix(0.62, 0.94, edge) + glint * 0.2;
}
