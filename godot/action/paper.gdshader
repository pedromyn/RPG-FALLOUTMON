// What the last blow of a fight looks like: the picture turns to white paper with one red sun, under the ink figures of shadow.gdshader.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec3 paper : source_color = vec3(0.93, 0.91, 0.86);
uniform vec3 ink : source_color = vec3(0.03, 0.02, 0.04);
uniform float dark = 0.0;        // 1: black paper
uniform float red = 0.0;         // how large the sun has grown
uniform float cut = 0.0;         // how far the last cut is drawn
uniform float rays = 0.0;        // lines that run to the blow
uniform float show = 1.0;
uniform vec2 at = vec2(0.5);     // where the blow lands on the screen
uniform float slant = -0.5;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
void fragment() {
	vec2 p = (SCREEN_UV - at) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	vec3 c = mix(paper, ink, dark);
	c *= 1.0 - 0.05 * n2(SCREEN_UV * VIEWPORT_SIZE * 0.35) * (1.0 - dark);
	float r = length(p + vec2(0.0, 0.10));
	c = mix(c, vec3(0.80, 0.035, 0.02), red > 0.0 ? 1.0 - smoothstep(0.0, 0.004, r - 0.36 * red - 0.003 * n2(p * 90.0)) : 0.0);
	float a = atan(p.y, p.x) * 24.0;                                        // thin wedges from the rim inwards
	float line = step(0.80, h(vec2(floor(a), 3.0))) * step(abs(fract(a) - 0.5), 0.34 * smoothstep(0.30, 1.0, length(p)));
	c = mix(c, mix(ink, paper, dark), line * rays);
	vec2 q = mat2(vec2(cos(slant), sin(slant)), vec2(-sin(slant), cos(slant))) * p;
	q.y += q.x * q.x * 0.16;                                                // the cut bends a little
	float run = q.x * 0.55 + 0.5;
	float wide = 0.030 * sin(clamp(run, 0.0, 1.0) * PI) * (0.75 + 0.5 * n2(vec2(q.x * 5.0, 2.0)));
	float brush = step(abs(q.y), wide) * step(run, cut) * step(0.0, run) * step(0.16, n2(vec2(q.x * 3.0, q.y * 190.0)));
	c = mix(c, mix(ink, paper, dark), brush);
	ALBEDO = c;
	ALPHA = show;
}
