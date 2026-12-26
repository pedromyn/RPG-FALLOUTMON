// The empty circle at the end of the temple: only light, in rings that slowly go inward and never arrive.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p); if (r > 1.0) discard; float k = fract(-log(r + 0.002) * 1.6 - TIME * 0.05); vec3 c = mix(vec3(0.80, 0.81, 0.83), vec3(0.89, 0.895, 0.91), step(0.5, k)); c = mix(c, vec3(1.0), smoothstep(0.62, 0.50, r)); ALBEDO = c; }
