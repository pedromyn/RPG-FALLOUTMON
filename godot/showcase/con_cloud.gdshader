// A heap of cloud: lit from the sun's side, lilac below, its rim soft against the sky.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 sun = vec3(0.5, 0.3, 0.6);
varying vec3 n; varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { n = normalize(MODEL_NORMAL_MATRIX * NORMAL); w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX += NORMAL * 0.5 * (n2(w.xz * 0.5 + w.y * 0.4) - 0.5); }
void fragment() {
	float l = dot(normalize(n), normalize(sun)) * 0.6 + n.y * 0.5 + 0.22 * (n2(w.xy * 0.35 + w.z * 0.3) - 0.5); vec3 c = mix(vec3(0.72, 0.64, 0.88), vec3(0.89, 0.78, 0.91), smoothstep(-0.12, -0.02, l)); c = mix(c, vec3(1.0, 0.92, 0.90), smoothstep(0.22, 0.32, l)); c = mix(c, vec3(1.0, 0.98, 0.93), smoothstep(0.60, 0.68, l)); ALBEDO = mix(c, vec3(0.98, 0.80, 0.78), smoothstep(260.0, 1100.0, length(VERTEX)) * 0.8);
}
