// Old stone in three flat tones, by the way it faces. The day comes from the far end, high up. Candles still warm it.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 tint : source_color = vec3(0.5);
uniform float blocks = 1.0;              // 1: walls of blocks with stains; 0: plain, as of cloth or things
uniform float veil = 0.0;                // 1: the sheet, through which you make out the windows of what it hides
uniform float broken = 0.0;              // 1: the vault, which has fallen in over the bier
uniform vec3 hole = vec3(0.0, 136.0, -250.0);
varying vec3 w;
varying vec3 nw;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	vec3 n = normalize(nw); if (!FRONT_FACING) n = -n; float far = length(VERTEX);
	if (broken > 0.5) { float r = length((w.xz - hole.xz) / vec2(1.0, 1.7)); float e = r - 27.0 - 13.0 * n2(w.xz * 0.12) - 4.0 * h(floor(w.xz / 3.0)); if (e < 0.0) discard; }
	float t = dot(n, normalize(vec3(0.34, 0.80, 0.30))) * 0.5 + 0.5; float side = abs(n.x) > abs(n.z) ? w.z : w.x;
	float k = mix(0.42, 0.66, step(0.42, t)); k = mix(k, 0.86, step(0.62, t)); k = mix(k, 1.06, step(0.84, t));
	if (blocks > 0.5) { bool flat_ = abs(n.y) > 0.7; vec2 p = flat_ ? w.xz / vec2(3.6, 1.7) : vec2(side / 3.6, w.y / 1.7); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); float near = smoothstep(90.0, 25.0, far); k *= 0.94 + 0.12 * h(floor(p)); k *= 1.0 - 0.28 * near * step(min(min(f.x, 1.0 - f.x) * 3.6, min(f.y, 1.0 - f.y) * 1.7), 0.07); float s = n2(flat_ ? w.xz * 0.12 : vec2(side * 0.5, w.y * 0.035)); k *= mix(1.0, 0.80, smoothstep(0.60, 0.64, s)); }
	if (veil > 0.5) { vec2 p = vec2(side / 3.2, w.y / 4.2); vec2 f = fract(p); float win = step(0.28, f.x) * step(f.x, 0.78) * step(0.30, f.y) * step(f.y, 0.76); k *= 1.0 - 0.17 * win * step(abs(n.y), 0.42) * step(24.0, w.y) * step(0.28, h(floor(p))); }
	k *= mix(0.74, 1.0, smoothstep(-2.0, 34.0, w.y)); ALBEDO = tint * 1.3; EMISSION = tint * k;
}
void light() { if (!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += smoothstep(0.0, 1.0, min(ATTENUATION, 1.0)) * LIGHT_COLOR / PI * 1.1; }
