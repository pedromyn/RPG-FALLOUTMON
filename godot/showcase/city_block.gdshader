// The high blocks behind the streets: nobody lives in them, every lamp is on.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 tint : source_color = vec3(0.9, 0.8, 0.75);
uniform vec3 shade : source_color = vec3(0.62, 0.56, 0.76);
uniform float seed = 0.0;
uniform float bay = 1.5;
varying vec3 p;
varying vec3 n;
float h(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { p = VERTEX * vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); n = NORMAL; }
void fragment() {
	vec2 c = vec2((abs(n.x) > 0.5 ? p.z : p.x) / bay, p.y / 1.7), f = fract(c), id = floor(c); float side = step(abs(n.y), 0.5);
	float soft = max(fwidth(c.x), fwidth(c.y)); float near = clamp(1.6 - soft * 2.2, 0.0, 1.0);
	float pane = step(0.27, f.x) * step(f.x, 0.73) * step(0.22, f.y) * step(f.y, 0.80) * side;
	float rib = step(f.x, 0.10) * side;
	vec3 wall = tint * mix(1.0, 1.07, rib);
	float on = step(0.22, h(id + seed)); vec3 glow = mix(vec3(1.0, 0.80, 0.46), vec3(1.0, 0.90, 0.66), h(id * 1.7 + seed));
	ALBEDO = wall * (1.0 - pane * near); EMISSION = wall * shade * (1.0 - pane * near) + pane * near * mix(vec3(0.36, 0.38, 0.56), glow, on);
	ROUGHNESS = 1.0;
}
void light() { if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += (vec3(1.0) - shade) * smoothstep(-0.05, 0.08, dot(NORMAL, LIGHT)) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; } }
