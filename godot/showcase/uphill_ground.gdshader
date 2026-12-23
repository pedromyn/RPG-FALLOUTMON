// The hill between the sea and the mountain town: sand, tea-green steps held by dry stone walls, forest floor, and gold grass under fallen leaves.
// Vertex colour: r sandy, g trodden, b autumn, a wooded.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float sea = -0.35;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.55) * 0.7 + n2(w.xz * 2.2) * 0.3, rough = (n2(w.xz * 1.7) - 0.5) * 0.5;
	vec3 grass = mix(vec3(0.27, 0.47, 0.15), vec3(0.42, 0.58, 0.18), step(0.5, n));
	vec3 moss = mix(vec3(0.22, 0.34, 0.20), vec3(0.31, 0.42, 0.22), step(0.48, n)); moss = mix(moss, vec3(0.42, 0.36, 0.26), step(0.60, n2(w.xz * 0.8 + 4.0)));
	vec3 gold = mix(vec3(0.62, 0.52, 0.24), vec3(0.78, 0.64, 0.30), step(0.5, n));
	vec3 c = mix(mix(grass, moss, smoothstep(0.45, 0.55, COLOR.a + rough)), gold, smoothstep(0.45, 0.55, COLOR.b + rough));
	vec2 l = floor(w.xz * 6.0), lf = fract(w.xz * 6.0) - 0.5; float k = h(l + 0.7);
	float leaf = step(length(lf + (vec2(h(l + 2.0), h(l + 4.0)) - 0.5) * 0.4), 0.30) * step(1.0 - 0.60 * COLOR.b * smoothstep(0.25, 0.6, n2(w.xz * 0.35 + 2.0)), k);
	vec3 soil = mix(vec3(0.60, 0.46, 0.34), vec3(0.70, 0.56, 0.42), step(0.5, n2(w.xz * 3.1)));
	c = mix(c, soil, smoothstep(0.48, 0.52, COLOR.g + rough));
	c = mix(c, mix(vec3(0.82, 0.30, 0.16), vec3(0.95, 0.66, 0.24), step(0.5, h(l + 9.0))), leaf);
	float steep = smoothstep(0.80, 0.74, normalize(wn).y);                 // the walls of the steps, fitted without mortar
	vec2 g = vec2((abs(wn.x) > abs(wn.z) ? w.z : w.x) * 1.5 + n2(w.xz * 2.0) * 0.4, w.y * 2.6); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 id = floor(g), f = fract(g);
	float gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y) * 1.2);
	vec3 wall = mix(vec3(0.24, 0.22, 0.24), mix(vec3(0.52, 0.47, 0.45), vec3(0.68, 0.62, 0.56), h(id)), step(0.08, gap)); wall = mix(wall, vec3(0.36, 0.48, 0.22), step(0.60, n2(w.xz * 1.4 + w.y)));
	float r = n2(vec2((w.x + w.z) * 0.35, w.y * 1.1)) * 0.6 + n2(vec2((w.x - w.z) * 0.9, w.y * 2.6)) * 0.4;      // further up it is bare rock
	vec3 rock = mix(vec3(0.47, 0.43, 0.48), vec3(0.62, 0.57, 0.58), step(0.48, r)); rock = mix(rock, vec3(0.37, 0.43, 0.27), step(0.62, n2(w.xz * 0.5 + w.y * 0.3)));
	c = mix(c, mix(wall, rock, step(0.5, COLOR.a)), steep * step(COLOR.g, 0.6));
	vec3 sand = mix(vec3(0.80, 0.66, 0.44), vec3(0.88, 0.75, 0.53), step(0.5, n2(w.xz * 0.5) * 0.6 + n2(w.xz * 1.9) * 0.4));
	c = mix(c, sand, smoothstep(0.47, 0.53, COLOR.r + rough * 0.7));
	c = mix(vec3(0.62, 0.50, 0.36), c, smoothstep(sea + 0.08, sea + 0.11, w.y + (n - 0.5) * 0.10));
	ALBEDO = c; EMISSION = c * vec3(0.47, 0.50, 0.65) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.56, 0.50, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(0.05, 0.25, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
