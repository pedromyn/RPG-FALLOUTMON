// Drawn with a nervous pen: a flat grey with strokes of ink over it, a few in the light, more across them in the shade.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 ink : source_color = vec4(0.04, 0.03, 0.06, 1.0);
uniform vec3 shade : source_color = vec3(0.55, 0.52, 0.66);
uniform float size = 12.0;       // metres to one unit of the model
uniform float much = 1.0;        // how much is scrawled on it
uniform float rim = 0.2;
uniform float flash = 0.0;
varying vec3 at;
varying vec3 world_n;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
// Strokes along y: each trembles, has its own thickness, and breaks off.
float strokes(vec2 q, float many, float width) {
	q.x += (n2(q * 2.3) - 0.5) * 0.30 + (n2(q * 9.0) - 0.5) * 0.05;
	float x = q.x * many; float i = floor(x); float own = h(vec2(i, 3.0));
	float len = n2(vec2(i * 7.3, q.y * (1.2 + 1.5 * own) + own * 40.0));
	float w = width * (0.35 + 0.9 * own) * smoothstep(0.34, 0.62, len);
	float d = abs(fract(x) - 0.5) - w * 0.5; float aa = fwidth(x) * 0.8 + 0.001;
	return (1.0 - smoothstep(-aa, aa, d)) * step(0.02, w) * (1.0 - smoothstep(0.25, 0.7, fwidth(x)));
}
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz / size; world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec3 b = abs(world_n); vec2 q = b.y > max(b.x, b.z) ? at.xz : (b.x > b.z ? at.zy : at.xy);
	float dark = smoothstep(0.35, -0.25, dot(world_n, normalize(vec3(0.45, 0.75, 0.5))));
	float s = strokes(q, 5.0, 0.16) * 0.8;
	s = max(s, strokes(q * mat2(vec2(0.88, 0.47), vec2(-0.47, 0.88)) + 5.0, 9.0, 0.42 * dark));
	s = max(s, strokes(q * mat2(vec2(0.72, -0.69), vec2(0.69, 0.72)) + 11.0, 11.0, 0.40 * smoothstep(0.5, 1.0, dark)));
	vec3 c = tint.rgb * mix(0.86, 1.05, step(0.5, n2(q * 1.7)));
	c = mix(c, ink.rgb, clamp(s * much, 0.0, 1.0));
	ALBEDO = c; EMISSION = c * shade * mix(0.62, 1.0, smoothstep(-0.35, 0.40, world_n.y));
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); EMISSION += rim * smoothstep(0.68, 0.76, f) * (0.3 + c) * clamp(world_n.y * 0.6 + 0.5, 0.0, 1.0);
	EMISSION = mix(EMISSION, vec3(1.2), flash); ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) { float lit = smoothstep(-0.06, 0.06, nl) * smoothstep(0.35, 0.65, ATTENUATION); DIFFUSE_LIGHT += (vec3(1.0) - shade) * lit * mix(0.80, 1.12, smoothstep(0.46, 0.58, nl)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, nl) * ATTENUATION * LIGHT_COLOR / PI; }
}
