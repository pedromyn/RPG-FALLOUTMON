// A searchlight.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_add, cull_disabled, depth_draw_never;
void fragment() { ALBEDO = vec3(1.0, 0.80, 0.50); ALPHA = 0.13 * (1.0 - UV.y) * smoothstep(0.0, 0.6, abs(dot(NORMAL, VIEW))); }
