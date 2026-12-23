// The rows of the arena, full of people who hold up lights.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 o;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { o = VERTEX; }
void fragment() { float r = length(o.xz); vec2 p = vec2(atan(o.x, o.z) * 150.0, r / 0.85), i = floor(p); float far = smoothstep(0.3, 0.9, fwidth(p.y)), k = h(i); vec3 c = mix(vec3(0.30, 0.07, 0.22), vec3(0.46, 0.12, 0.28), step(0.5, fract(r / 1.7))); float who = step(length(fract(p) - 0.5), 0.36) * step(0.35, k); vec3 tint = vec3(0.16, 0.08, 0.24); if (k > 0.75) { tint = vec3(1.0, 0.8, 0.3); } if (k > 0.9) { tint = vec3(0.3, 0.9, 1.0); } c = mix(mix(c, tint, who), vec3(0.42, 0.18, 0.30), far); ALBEDO = c; EMISSION = c * vec3(0.7, 0.6, 1.0) + tint * who * step(0.75, k) * (0.6 + 0.6 * sin(TIME * 3.0 + k * 60.0)) * (1.0 - far); }
