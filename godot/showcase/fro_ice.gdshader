// The violet ice: every facet has a tone of its own; dark in its root, glowing and pale towards its points.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform float tall = 10.0;       // where it is palest, in metres above its foot
uniform float hall = 0.0;        // 1 inside the cave
varying vec3 o;
varying vec3 on;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX; on = NORMAL; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 q = floor(normalize(on) * 24.0 + 0.5); float facet = h(q.xy + q.z * 7.3), up = clamp(o.y / tall, 0.0, 1.0) + (facet - 0.5) * 0.34;
	vec3 c = mix(vec3(0.13, 0.03, 0.36), vec3(0.32, 0.08, 0.68), smoothstep(0.0, 0.42, up)); c = mix(c, vec3(0.58, 0.24, 0.94), smoothstep(0.38, 0.80, up)); c = mix(c, vec3(0.93, 0.72, 1.0), smoothstep(0.84, 1.10, up));
	float streak = n2(vec2(dot(o, vec3(0.8, 0.12, 0.6)) / tall * 26.0, o.y / tall * 5.0)); c *= 0.90 + 0.20 * step(0.52, streak);
	vec3 glow = vec3(0.90, 0.36, 1.0) * smoothstep(0.80, 0.98, facet) * 0.16;      // some facets are lit from within
	float rim = smoothstep(0.62, 0.80, 1.0 - abs(dot(NORMAL, VIEW))); c = mix(c, vec3(0.86, 0.68, 1.0), rim * 0.28 * (1.0 - hall));
	float snow = smoothstep(0.80, 0.86, normalize((MODEL_MATRIX * vec4(on, 0.0)).xyz).y) * (1.0 - hall) * step(up, 0.7); c = mix(c, vec3(0.88, 0.88, 1.0), snow);
	ALBEDO = c; EMISSION = c * mix(0.52, 0.80, clamp(up, 0.0, 1.0)) + glow * (1.0 - snow);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += (1.0 - hall) * vec3(0.55) * smoothstep(0.0, 0.08, dot(NORMAL, LIGHT)) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; SPECULAR_LIGHT += (1.0 - hall) * vec3(0.25) * step(0.965, dot(normalize(LIGHT + VIEW), NORMAL)); }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7 * (0.4 + 0.6 * step(0.2, dot(NORMAL, LIGHT))); }
}
