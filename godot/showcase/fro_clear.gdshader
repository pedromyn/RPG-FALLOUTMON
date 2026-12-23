// Clear ice that one sees through: a thin cold tone, bright at its edges.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back;
uniform vec3 tint : source_color = vec3(0.62, 0.95, 1.0);
uniform float body = 0.20;
void fragment() { float f = 1.0 - abs(dot(NORMAL, VIEW)); ALBEDO = mix(tint * 0.8, vec3(0.95, 1.0, 1.0), smoothstep(0.55, 0.8, f)); ALPHA = body + 0.55 * smoothstep(0.35, 0.9, f); }
