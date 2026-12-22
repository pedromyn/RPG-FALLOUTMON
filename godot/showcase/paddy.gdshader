// Still water over flooded fields: it holds the sky and slow clouds, and turns into the sea's colour where the fields end.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
uniform vec3 clear : source_color = vec3(0.45, 0.88, 0.86);
uniform float shore = -90.0;                              // where the fields end, along z
uniform float past = 0.60;                               // how much of it is left beyond them
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float flat_ = 1.0 - clamp(dot(normalize(VIEW), normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)), 0.0, 1.0);
	vec3 sky = mix(vec3(0.30, 0.62, 0.80), vec3(0.66, 0.86, 0.94), smoothstep(0.55, 1.0, flat_));
	float cloud = n2(w.xz * vec2(0.10, 0.16) + TIME * 0.02) * 0.65 + n2(w.xz * vec2(0.32, 0.45) - TIME * 0.015) * 0.35;
	sky = mix(sky, vec3(0.97, 0.96, 1.0), smoothstep(0.56, 0.58, cloud) * 0.75);
	float line = step(0.86, n2(vec2(w.x * 0.7, w.z * 5.0 + TIME * 0.3))); sky = mix(sky, vec3(0.95, 1.0, 1.0), line * 0.45);
	float out_ = smoothstep(shore, shore - 10.0, w.z);
	ALBEDO = mix(sky, clear, out_);
	ALPHA = mix(mix(0.72, 0.92, flat_), past, out_);
}
