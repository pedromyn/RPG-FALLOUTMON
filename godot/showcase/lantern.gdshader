// A lamp of coloured glass, lit from inside: small tiles that make rosettes, in panels round the globe. For models of 1 m to the side (tools/sculpt/istanbul.py, `lantern`).
// `crack` breaks it open at the front, so that you see the light inside.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float panels = 6.0;
uniform float rows = 2.0;
uniform float grain = 7.0;       // tiles in a panel
uniform float power = 1.15;
uniform float crack = 0.0;
varying vec3 o;
varying float own;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { o = VERTEX; own = fract(sin(dot(MODEL_MATRIX[3].xyz, vec3(0.71, 0.37, 0.53)))) ; }
vec3 glass(float k) {
	if (k < 0.5) { return vec3(0.02, 0.30, 0.72); } if (k < 1.5) { return vec3(0.95, 0.10, 0.12); } if (k < 2.5) { return vec3(0.02, 0.62, 0.60); } if (k < 3.5) { return vec3(1.0, 0.42, 0.04); }
	if (k < 4.5) { return vec3(0.42, 0.10, 0.75); } return vec3(1.0, 0.74, 0.16);
}
void fragment() {
	float a = atan(o.x, o.z), y = (o.y + 1.02) / 1.90; bool broken = false; float rim = 0.0;
	if (crack > 0.0) {
		float zig = 0.22 * abs(fract(o.y * 2.7) - 0.5) + 0.11 * abs(fract(o.y * 7.3 + 0.3) - 0.5), wide = crack * smoothstep(0.62, -0.25, o.y) * smoothstep(-0.98, -0.72, o.y), d = abs(a + 0.12 - zig) - wide - 0.05 * abs(fract(o.y * 11.0) - 0.5) * step(0.001, wide);
		if (d < 0.0) { discard; } rim = 1.0 - smoothstep(0.0, 0.055, d);
		float vein = min(abs(a - 0.5 - 0.5 * abs(fract(o.y * 3.1) - 0.5) - 0.3 * o.y), abs(a + 0.75 + 0.4 * abs(fract(o.y * 4.3) - 0.5) + 0.5 * o.y)); rim = max(rim, step(vein, 0.010) * step(o.y, 0.35));
	}
	vec2 p = vec2(a / 6.28318 * panels, y * rows); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 id = floor(p), f = fract(p);
	vec2 g = f * grain, t = floor(g), q = fract(g); vec2 at = (t + 0.5) / grain - 0.5; float r = length(at) * 2.0, turn = atan(at.y, at.x), petal = 0.52 + 0.20 * cos(turn * 6.0), set = floor(h(vec2(mod(id.x, panels), id.y) + 3.0) * 3.0 + own * 3.0);
	float k = mod(set + 3.0, 5.0); if (r < 0.86) { k = mod(set + 2.0, 5.0); } if (r < petal) { k = mod(set, 5.0); } if (r < 0.20) { k = 5.0; }
	vec3 c = glass(k) * (0.75 + 0.5 * h(t + id * 9.0));
	c = pow(c, vec3(1.7));
	float px = length(fwidth(g)), gap = min(min(q.x, 1.0 - q.x), min(q.y, 1.0 - q.y)), lead = (1.0 - smoothstep(0.05, 0.05 + px, gap)) * (1.0 - smoothstep(0.3, 0.9, px)); float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	c = mix(c, vec3(1.0, 0.72, 0.22), step(edge, 0.03)); float facing = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0); c = c * mix(0.70, 1.25, facing) + vec3(0.30, 0.16, 0.03) * pow(facing, 3.0); c = mix(c, vec3(0.10, 0.05, 0.07), lead * 0.85);
	if (!FRONT_FACING) { c = c * 0.7 + vec3(1.0, 0.62, 0.22) * 0.9; }
	ALBEDO = mix(c, vec3(1.0, 0.90, 0.62) * 1.5, rim) * power * (0.95 + 0.05 * sin(TIME * 2.0 + own * 20.0));
}
