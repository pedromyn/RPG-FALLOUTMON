// Light that pours out of the broken lamp, as a shaft with moving bands.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.36);
void fragment() { float side = pow(abs(dot(NORMAL, VIEW)), 1.6), run = 0.75 + 0.25 * sin(UV.x * 60.0 + sin(UV.y * 14.0 - TIME * 2.0)); ALBEDO = tint; ALPHA = 0.34 * side * run * smoothstep(1.0, 0.75, UV.y) * smoothstep(0.0, 0.06, UV.y); }
