// The walls of the town of steel: dark panels with rows of windows, most of them dead, a few still lit.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
varying vec3 o;
varying vec3 on;
varying flat float id;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { o = VERTEX; on = NORMAL; id = floor(h(floor(MODEL_MATRIX[3].xz)) * 64.0); }
void fragment() {
	vec3 a = abs(normalize(on)); float side = a.x > a.z ? 1.0 : 0.0, u = mix(o.x, o.z, side) + 50.0; vec2 cell = vec2(1.7, 3.2), g = vec2(u, o.y + 32.0) / cell, k = floor(g), f = fract(g); float s = id + side * 7.0;
	vec3 wall = mix(vec3(0.11, 0.11, 0.22), vec3(0.19, 0.11, 0.26), h(vec2(id, 1.0))); wall = mix(wall, vec3(0.09, 0.17, 0.27), step(0.62, h(vec2(id, 2.0)))); wall *= mix(0.80, 1.15, step(0.5, h(vec2(floor(k.x / 4.0) + s, floor(k.y / 3.0)))));
	float seam = step(f.y, 0.05) + step(fract(k.x / 4.0 + f.x / 4.0), 0.025), far = smoothstep(180.0, 60.0, length(VERTEX)); wall *= 1.0 - 0.35 * clamp(seam, 0.0, 1.0) * far;
	float blank = step(0.70, h(vec2(floor(k.x / 4.0) + s * 3.0, floor(k.y / 5.0)))), pane = step(0.14, f.x) * step(f.x, 0.86) * step(0.26, f.y) * step(f.y, 0.80) * (1.0 - blank) * step(a.y, 0.5), r = h(k + s * 13.0); vec3 glass = mix(vec3(0.045, 0.05, 0.12), vec3(0.07, 0.08, 0.18), step(0.6, f.y));
	float lit = step(0.84, r) * step(0.35, h(vec2(floor(k.x / 4.0) - s, floor(k.y / 2.0)))); vec3 lamp = mix(vec3(1.0, 0.70, 0.36), vec3(0.36, 0.86, 0.92), step(0.945, r)); lamp *= mix(1.0, 0.72, step(f.y, 0.42));
	wall += mix(vec3(0.16, 0.03, 0.12), vec3(0.02, 0.10, 0.14), step(0.5, h(vec2(id, 5.0)))) * smoothstep(16.0, 0.0, o.y);      // the glow of the street
	vec3 c = mix(wall, glass, pane); ALBEDO = c; EMISSION = c * mix(0.95, 0.62, side) + lamp * lit * pane * 0.85;
	if (a.y > 0.5) { ALBEDO = wall * 0.8; EMISSION = wall * 0.7; }
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.55) * step(0.1, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8; }
