// A shallow sunny sea in flat tones: clear over sand, deep further out, with foam where something stands in it.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 clear : source_color = vec3(0.45, 0.90, 0.84);
uniform vec3 mid : source_color = vec3(0.16, 0.68, 0.76);
uniform vec3 deep : source_color = vec3(0.07, 0.42, 0.62);
uniform vec3 haze : source_color = vec3(0.80, 0.90, 0.90);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float cells(vec2 p) {                                  // the net of light on shallow water
	vec2 i = floor(p), f = fract(p); float a = 8.0, b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)); vec2 o = vec2(h(i + g), h(i + g + 17.3)); o = 0.5 + 0.38 * sin(TIME * 0.7 + 6.28 * o);
		float d = length(g + o - f); if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
	}
	return b - a;
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float z = texture(depth_tex, SCREEN_UV).r;
	if (OUTPUT_IS_SRGB) { z = z * 2.0 - 1.0; }          // OpenGL keeps depth in another range
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); v.xyz /= v.w;
	vec3 floor_ = (INV_VIEW_MATRIX * vec4(v.xyz, 1.0)).xyz;
	float down = max(w.y - floor_.y, 0.0), far = length(VERTEX);
	float n = n2(w.xz * 0.35 + TIME * 0.05) * 0.6 + n2(w.xz * 1.1 - TIME * 0.08) * 0.4;
	vec3 c = mix(clear, mid, smoothstep(0.55, 0.75, down + (n - 0.5) * 0.5)); c = mix(c, deep, smoothstep(1.7, 2.1, down + (n - 0.5) * 0.9));
	float a = mix(0.42, 0.93, smoothstep(0.1, 2.2, down));
	float near = 1.0 - smoothstep(22.0, 60.0, far);
	float web = 1.0 - step(0.055, cells(w.xz * 0.75 + n * 0.5)); c = mix(c, vec3(0.86, 1.0, 0.96), web * 0.55 * near); a = max(a, web * 0.7 * near);
	float glint = step(0.80, n2(vec2(w.x * 0.45, w.z * 2.6) + vec2(TIME * 0.25, TIME * 0.4))) * smoothstep(12.0, 40.0, far); c = mix(c, vec3(0.93, 1.0, 0.98), glint * 0.65);
	float edge = down + (n2(w.xz * 2.2 + TIME * 0.3) - 0.5) * 0.16; float ripple = step(abs(fract(edge * 2.6 - TIME * 0.16) - 0.5), 0.07) * step(edge, 0.55);
	float foam = max(step(edge, 0.10), ripple * 0.8); c = mix(c, vec3(0.97, 1.0, 0.99), foam); a = max(a, foam * 0.95);
	c = mix(c, haze, smoothstep(60.0, 260.0, far) * 0.75);
	ALBEDO = c; ALPHA = clamp(a, 0.0, 1.0);
}
