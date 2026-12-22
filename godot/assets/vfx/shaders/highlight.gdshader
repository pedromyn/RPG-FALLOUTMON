shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;

uniform vec4 tint : source_color = vec4(0.25, 0.55, 1.0, 0.42);
uniform float fill = 0.22;
uniform float pulse_speed = 2.4;
uniform float rim = 0.85;

varying vec2 v_uv;

void vertex() {
	v_uv = UV;
}

void fragment() {
	vec2 p = abs(v_uv - 0.5) * 2.0;
	float border = smoothstep(rim, 1.0, max(p.x, p.y));
	float inside = fill + 0.10 * sin(TIME * pulse_speed);
	float alpha = mix(inside, 0.92, border) * tint.a;
	ALBEDO = tint.rgb;
	ALPHA = alpha;
}
