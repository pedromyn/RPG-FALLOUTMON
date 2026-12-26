// Stained glass with the evening behind it: leaded panes in gold, rose and violet.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
varying vec3 o;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { o = VERTEX; }
void fragment() {
	vec2 p = vec2(o.x + o.z, o.y) * 1.7, g = vec2(p.x + p.y * 0.6, p.y - p.x * 0.6), id = floor(g), f = fract(g); float k = h(id), lead = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	vec3 c = mix(vec3(1.0, 0.72, 0.28), vec3(1.0, 0.42, 0.34), step(0.45, k)); c = mix(c, vec3(0.62, 0.36, 0.95), step(0.72, k)); c = mix(c, vec3(1.0, 0.92, 0.62), step(0.90, k));
	ALBEDO = mix(vec3(0.16, 0.10, 0.22), c * 1.15, smoothstep(0.03, 0.05 + fwidth(g.x), lead));
}
