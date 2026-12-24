// The sea of cloud under a way through the air. Its colours come from the scene, for the hour.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 dark : source_color = vec3(0.60, 0.66, 0.86);
uniform vec3 mid : source_color = vec3(0.76, 0.82, 0.94);
uniform vec3 lit : source_color = vec3(0.96, 0.97, 1.0);
uniform vec3 far : source_color = vec3(0.90, 0.93, 0.98);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float puffs(vec2 p) { float d = 0.0; for (int k = 0; k < 3; k++) { vec2 i = floor(p), f = fract(p); float b = 0.0; for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)), o = vec2(h(i + g), h(i + g + 7.7)); b = max(b, 1.0 - length(g + o - f)); } d += b * (0.62 - 0.17 * float(k)); p = p * 1.9 + 3.7; } return d; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz * 0.017 + vec2(TIME * 0.004, 0.0); float n = puffs(p), l = n - puffs(p + vec2(0.12, -0.10)); vec3 c = mix(mid, lit, step(0.03, l)); c = mix(c, dark, step(l, -0.10)); c = mix(c, dark, 0.5 * step(n, 0.55));
	ALBEDO = mix(c, far, smoothstep(180.0, 800.0, length(w - CAMERA_POSITION_WORLD)));
}
