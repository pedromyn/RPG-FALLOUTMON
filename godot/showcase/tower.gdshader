// A tall building at night: rows of windows, lit here and there, and bands of coloured light that climb it. The windows follow the wall, so the models need none.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 wall : source_color = vec3(0.16, 0.12, 0.30);
uniform vec3 lit : source_color = vec3(1.0, 0.78, 0.40);
uniform vec3 neon : source_color = vec3(1.0, 0.20, 0.62);
uniform vec2 pitch = vec2(3.0, 3.6);
uniform float many = 0.55;       // how many windows are lit
uniform float bands = 0.5;       // how strong the climbing light is
varying vec3 o;
varying vec3 on;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { o = VERTEX; on = NORMAL; }
void fragment() {
	vec2 side = normalize(vec2(on.z, -on.x) + vec2(1e-5)); vec2 p = vec2(dot(o.xz, side), o.y) / pitch, id = floor(p), f = fract(p), px = fwidth(p); float seed = floor(dot(on, vec3(7.0, 3.0, 5.0)) * 2.0);
	float near = 1.0 - smoothstep(0.25, 0.7, max(px.x, px.y)), pane = step(0.16, f.x) * step(f.x, 0.84) * step(0.22, f.y) * step(f.y, 0.86), k = h(id + seed), shine = step(1.0 - many, k); shine *= step(0.02, abs(k - 0.8) + 0.03 * step(0.5, fract(TIME * 0.1 + k * 40.0)));
	vec3 room = mix(lit, neon, step(0.86, h(id + seed + 5.0))) * (0.75 + 0.45 * h(id + 2.0)); vec3 c = wall * (0.75 + 0.5 * step(0.94, fract(p.y))); float mean = many * 0.42;
	float run = smoothstep(0.80, 1.0, fract(o.y / 34.0 - TIME * 0.12)) * bands; vec3 glow = mix(room * mean, room * shine * pane, near) + neon * run * mix(0.6, 1.0 - pane, near) + neon * bands * 0.22 * smoothstep(30.0, 0.0, o.y);
	c = mix(c, vec3(0.05, 0.05, 0.14), pane * near * (1.0 - shine)); ALBEDO = c; EMISSION = c * vec3(0.55, 0.50, 0.95) + glow;
}
void light() { if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.9) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI * ATTENUATION; } else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI; } }
