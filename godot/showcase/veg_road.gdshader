// The piece of the avenue that tore loose, seen from both sides.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
void fragment() { float x = abs(UV.x - 0.5) * 2.0; vec3 c = mix(vec3(0.10, 0.07, 0.21), vec3(0.16, 0.10, 0.30), step(0.5, fract(UV.y * 0.5))); c = mix(c, vec3(1.0, 0.78, 0.34), max(step(x, 0.025), step(abs(x - 0.5), 0.02) * step(0.5, fract(UV.y * 0.7)))); if (!FRONT_FACING) { c = mix(vec3(0.26, 0.10, 0.30), vec3(0.40, 0.14, 0.40), step(0.6, fract(UV.y * 0.5))); } ALBEDO = c; }
