// A sheet of mist that lies in the valley and fades where something stands in it.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 tint : source_color = vec3(0.97, 0.90, 0.83);
uniform float thick = 0.75;
uniform float seed = 0.0;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float z = texture(depth_tex, SCREEN_UV).r;
	if (OUTPUT_IS_SRGB) { z = z * 2.0 - 1.0; }          // OpenGL keeps depth in another range
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); v.xyz /= v.w;
	float n = n2(w.xz * 0.045 + seed + TIME * 0.012) * 0.6 + n2(w.xz * 0.12 - TIME * 0.02 + seed) * 0.4;
	vec2 e = abs(UV - 0.5) * 2.0; float edge = smoothstep(1.0, 0.6, max(e.x, e.y));
	ALBEDO = tint; ALPHA = thick * smoothstep(0.30, 0.62, n) * edge * smoothstep(0.0, 5.0, VERTEX.z - v.z) * smoothstep(4.0, 16.0, -VERTEX.z);
}
