shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;

uniform vec4 core_color : source_color = vec4(1.0, 0.92, 0.45, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.32, 0.08, 1.0);
uniform float flicker = 1.0;

varying vec2 v_uv;
varying float v_h;

void vertex() {
	v_uv = UV;
	v_h = VERTEX.y;
	float sway = sin(TIME * 9.0 * flicker + VERTEX.y * 6.0) * 0.04 * VERTEX.y;
	VERTEX.x += sway;
	VERTEX.z += cos(TIME * 7.0 * flicker + VERTEX.y * 5.0) * 0.03 * VERTEX.y;
}

void fragment() {
	float body = smoothstep(0.0, 0.18, v_uv.x) * smoothstep(1.0, 0.82, v_uv.x);
	float rise = smoothstep(0.0, 0.12, v_uv.y) * smoothstep(1.0, 0.55, v_uv.y);
	float pulse = 0.75 + 0.25 * sin(TIME * 14.0 * flicker + v_h * 8.0);
	vec3 col = mix(edge_color.rgb, core_color.rgb, rise * pulse);
	ALBEDO = col;
	ALPHA = body * rise * pulse;
}
