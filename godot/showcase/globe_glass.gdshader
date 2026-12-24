// The glass of the great snow globes: nearly clear in the middle, bright at its rim, with two broad reflections. It is open where the way goes through, and torn where the violet ice has broken it.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec3 mid;                    // the middle of the globe
uniform float reach = 48.0;
uniform float foot = -1000.0;         // nothing of it below this height
uniform vec3 door1;                  // where the way enters and leaves
uniform vec3 door2;
uniform vec3 door3;
uniform float hole = 6.2;
uniform float broken = 0.0;          // 0: whole, 1: much of it is gone
uniform vec3 tint : source_color = vec3(0.80, 0.92, 1.0);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
vec3 cell(vec2 p) {
	vec2 i = floor(p), f = fract(p); float a = 8.0, b = 8.0, id = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)), o = vec2(h(i + g), h(i + g + 17.3)); float d = length(g + o - f); if (d < a) { b = a; a = d; id = h(i + g + 3.1); } else if (d < b) { b = d; } }
	return vec3(b - a, id, 0.0);
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (w.y < foot || length(w - door1) < hole || length(w - door2) < hole || length(w - door3) < hole) { discard; }
	vec3 d = normalize(w - mid); vec3 v = normalize(w - CAMERA_POSITION_WORLD); float rim = 1.0 - abs(dot(d, v)); float a = 0.05 + 0.34 * smoothstep(0.55, 0.95, rim) + 0.40 * smoothstep(0.90, 0.97, rim);
	vec2 q = vec2(atan(d.x, d.z), d.y); float shine = step(abs(q.y - 0.55 - 0.10 * sin(q.x * 2.0)), 0.13) * step(abs(fract(q.x / 6.2832 + 0.62) - 0.5), 0.07) + step(abs(q.y - 0.55 - 0.10 * sin(q.x * 2.0)), 0.13) * step(abs(fract(q.x / 6.2832 + 0.545) - 0.5), 0.012); a = max(a, 0.34 * shine);
	if (broken > 0.0) { vec3 c = cell(vec2(q.x * 3.2, q.y * 3.6)); float gone = broken * (0.35 + 0.75 * smoothstep(-0.2, 0.8, d.y)); if (c.y < gone) { discard; } a = max(a, 0.75 * step(c.x, 0.05)); }
	ALBEDO = mix(tint, vec3(1.0), 0.5 * shine + 0.6 * smoothstep(0.90, 0.97, rim)); ALPHA = a;
}
