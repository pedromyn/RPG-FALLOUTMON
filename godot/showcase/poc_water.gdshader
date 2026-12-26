// The water at the bottom of the well: still, with rings that run inwards; shine: the night it came back, it glows.
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 middle = vec3(0.0);
uniform float size = 8.0;
uniform float shine = 0.0;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 s = w.xz - middle.xz; float r = length(s) + 0.9 * (n2(s * 0.35 + TIME * 0.15) - 0.5); vec3 deep = mix(vec3(0.10, 0.34, 0.44), vec3(0.03, 0.50, 0.72), shine), pale = mix(vec3(0.36, 0.66, 0.68), vec3(0.40, 1.0, 1.0), shine);
	float ring = smoothstep(0.84, 0.90, sin(r * 1.7 + TIME * 0.9)) * n2(s * 0.5 + 3.0); float net = smoothstep(0.08, 0.03, abs(n2(s * 0.8 + TIME * 0.2) - 0.5)) * smoothstep(0.35, 0.6, n2(s * 0.25 - TIME * 0.07));
	vec3 c = mix(deep, pale, clamp(ring * 0.7 + net * 0.55 + shine * smoothstep(size, 0.0, r) * 0.55, 0.0, 1.0)); c = mix(c, vec3(0.88, 1.0, 1.0), step(size - 0.35 - 0.25 * n2(s * 2.0), r)); c += shine * vec3(0.30, 0.55, 0.60) * smoothstep(7.0, 0.0, r);
	ALBEDO = c;
}
