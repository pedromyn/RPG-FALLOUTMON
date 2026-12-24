// An eye as large as a house, down in the dark: it glows, and its pupil is a slit that widens and narrows.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
varying vec3 o;
void vertex() { o = VERTEX * 2.0; }
void fragment() { float r = length(o.xy), slit = abs(o.x) - (0.13 + 0.04 * sin(TIME * 0.6)) * sqrt(max(0.0, 1.0 - o.y * o.y)), ray = 0.5 + 0.5 * sin(atan(o.y, o.x) * 34.0); vec3 c = mix(vec3(0.75, 1.0, 0.35), vec3(0.12, 0.62, 0.46), smoothstep(0.2, 0.95, r + 0.12 * ray)); c = mix(c, vec3(0.02, 0.01, 0.06), step(slit, 0.0)); ALBEDO = mix(c, vec3(1.0), step(length(o.xy - vec2(-0.30, 0.42)), 0.10)) * 1.25; }
