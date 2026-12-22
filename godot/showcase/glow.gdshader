shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.35);
uniform float power = 1.3;
void fragment() { ALBEDO = tint * power; }
