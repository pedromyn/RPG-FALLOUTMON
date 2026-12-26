// Behind a heavy blow: nothing but paper and lines that run to it, under the figures of shadow.gdshader.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec3 paper : source_color = vec3(0.93, 0.91, 0.86);
uniform vec3 ink : source_color = vec3(0.03, 0.02, 0.04);
uniform float dark = 0.0;        // 1: black paper
uniform vec2 at = vec2(0.5);     // where the blow lands on the screen
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
void fragment() {
	vec2 p = (SCREEN_UV - at) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float a = atan(p.y, p.x) * 24.0;                                        // thin wedges from the rim inwards
	float line = step(0.80, h(vec2(floor(a), 3.0 + dark))) * step(abs(fract(a) - 0.5), 0.34 * smoothstep(0.30, 1.0, length(p)));
	ALBEDO = mix(mix(paper, ink, dark), mix(ink, paper, dark), line);
	ALPHA = 1.0;
}
