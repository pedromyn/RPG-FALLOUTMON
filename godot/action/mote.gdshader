// Flat anime motes: flame, drop, spark, leaf, chip or dust. Shape and age ride in the instance data.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled, depth_draw_never;
uniform bool glow = false;
varying vec4 tint;
varying vec4 data;

void vertex() {
	tint = COLOR;
	data = INSTANCE_CUSTOM;
}

float box(vec2 p, vec2 b) {
	vec2 d = abs(p) - b;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	float age = data.g;
	int shape = int(data.r * 5.0 + 0.5);
	float mask = 0.0;
	float core = 0.0;
	if (shape == 1 || shape == 2) {           // flame or drop: round at the foot, drawn to a point at the tip
		float h = clamp((p.y + 0.95) / 1.9, 0.0, 1.0);
		float lick = shape == 1 ? 0.22 * sin(age * 16.0 + data.b * 8.0) * h * h : 0.0;
		float w = 1.25 * sqrt(h) * pow(1.0 - h, 0.9);
		float d = abs(p.x - lick) - w;
		mask = (1.0 - smoothstep(-0.05, 0.03, d)) * step(0.001, w);
		core = shape == 1 ? 1.0 - smoothstep(0.1, 0.6, length(vec2(p.x - lick, (p.y + 0.35) * 0.8))) : 1.0 - smoothstep(0.08, 0.2, length(p - vec2(-0.2, -0.35)));
	} else if (shape == 3) {                  // spark: a thin slash
		float d = box(p, vec2(0.10 + 0.08 * (1.0 - age), 0.78));
		mask = 1.0 - smoothstep(-0.02, 0.08, d);
		core = 1.0 - smoothstep(0.0, 0.18, abs(p.x));
	} else if (shape == 4) {                  // leaf
		vec2 q = p;
		q.x *= 1.0 + 0.35 * q.y;
		float d = length(q * vec2(1.35, 0.72)) - 0.58;
		mask = 1.0 - smoothstep(-0.03, 0.08, d);
		core = 1.0 - smoothstep(0.0, 0.08, abs(p.x) + abs(p.y) * 0.15);
	} else if (shape == 5) {                  // chip of stone or scrap
		float d = box(p, vec2(0.42, 0.28));
		mask = 1.0 - smoothstep(-0.02, 0.07, d);
		core = step(p.y, 0.0) * 0.35;
	} else {                                  // dust
		float d = length(p) - 0.62;
		mask = 1.0 - smoothstep(-0.08, 0.16, d);
		core = 1.0 - smoothstep(0.0, 0.45, length(p));
	}
	if (mask < 0.04) discard;
	vec3 ink = vec3(0.16, 0.08, 0.12);
	float rim = smoothstep(0.18, 0.72, 1.0 - mask);
	vec3 col = mix(tint.rgb, vec3(1.0, 0.96, 0.82), core * (glow ? 0.55 : 0.28));
	col = mix(col, ink, rim * (glow ? 0.18 : 0.42));
	ALBEDO = col * (glow ? 1.35 : 1.0);
	ALPHA = mask * tint.a * (glow ? 0.92 : 0.88);
}
