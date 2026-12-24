// Signs in a writing that nobody can read. Each has one colour; some of their letters have gone out.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
varying vec3 o;
varying vec3 on;
varying flat float id;
uniform float cell = 2.3;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { o = VERTEX; on = NORMAL; id = floor(h(floor(MODEL_MATRIX[3].xz)) * 64.0); }
void fragment() {
	vec2 p = vec2(abs(on.x) > 0.5 ? o.z : o.x, o.y) / cell, k = floor(p), f = (fract(p) - 0.12) / 0.76; vec2 g = floor(f * 5.0), e = fract(f * 5.0); float s = id + dot(k, vec2(17.0, 5.0));
	float ink = step(0.0, f.x) * step(f.x, 1.0) * step(0.0, f.y) * step(f.y, 1.0), row = step(0.45, h(vec2(g.y, s))) * step(1.0, mod(g.y, 2.0) + step(3.5, g.y) + step(g.y, 0.5)), col = step(0.5, h(vec2(g.x + 9.0, s))) * step(1.0, mod(g.x + 1.0, 2.0)); ink *= clamp(row + col, 0.0, 1.0);
	vec3 tint = mix(vec3(1.0, 0.22, 0.56), vec3(0.16, 0.84, 0.92), step(0.5, h(vec2(id, 3.0)))); tint = mix(tint, vec3(1.0, 0.66, 0.22), step(0.84, h(vec2(id, 4.0)))); float dead = step(0.80, h(k + id * 3.0));
	ALBEDO = mix(tint * 0.16 + vec3(0.03, 0.02, 0.07), mix(tint * 1.25, tint * 0.30, dead), ink);
}
