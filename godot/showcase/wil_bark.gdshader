// The bark: blue-violet, with veins of gold light that run up through it from the hollow and beat slowly.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 tree = vec3(0.0, 0.0, -190.0);
varying vec3 w;
varying vec3 nw;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	vec3 n = normalize(nw); vec3 v = w - tree; float a = atan(v.x, v.z) + v.y * 0.012; float t = dot(n, normalize(vec3(0.35, 0.45, 0.82))) * 0.5 + 0.5; vec3 c = mix(vec3(0.085, 0.15, 0.29), vec3(0.13, 0.235, 0.385), step(0.45, t)); c = mix(c, vec3(0.20, 0.34, 0.47), step(0.74, t)); c *= 0.88 + 0.22 * step(0.5, n2(vec2(a * 26.0, v.y * 0.05 + length(v.xz) * 0.05)));
	float line = abs(n2(vec2(a * 7.0, v.y * 0.045 + length(v.xz) * 0.03)) - 0.5); float beat = 0.55 + 0.45 * sin(v.y * 0.09 + length(v.xz) * 0.06 - TIME * 1.1); float vein = step(line, 0.028); c = mix(c, mix(vec3(0.20, 0.62, 0.55), vec3(1.0, 0.80, 0.42), step(0.4, beat)), vein); ALBEDO = c; EMISSION = c * mix(0.95, 1.15, vein);
}
void light() { if (!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI; }
