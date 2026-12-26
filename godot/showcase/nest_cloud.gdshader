// A heap of cloud in three flat tones and a bright rim on top, like con_cloud, in colours of its own.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 sun = vec3(-0.4, 0.5, 0.6);
uniform vec3 low : source_color = vec3(0.72, 0.64, 0.86);
uniform vec3 mid : source_color = vec3(0.90, 0.80, 0.90);
uniform vec3 lit : source_color = vec3(1.0, 0.93, 0.88);
uniform vec3 top : source_color = vec3(1.0, 0.98, 0.93);
uniform vec3 far : source_color = vec3(1.0, 0.86, 0.80);
varying vec3 n; varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { n = normalize(MODEL_NORMAL_MATRIX * NORMAL); w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX += NORMAL * 0.4 * (n2(w.xz * 0.5 + w.y * 0.4) - 0.5); }
void fragment() {
	float l = dot(normalize(n), normalize(sun)) * 0.55 + n.y * 0.5 + 0.22 * (n2(w.xy * 0.35 + w.z * 0.3) - 0.5);
	vec3 c = mix(low, mid, smoothstep(-0.10, -0.03, l)); c = mix(c, lit, smoothstep(0.26, 0.32, l)); c = mix(c, top, smoothstep(0.62, 0.68, l));
	ALBEDO = mix(c, far, smoothstep(140.0, 800.0, length(VERTEX)) * 0.85);
}
