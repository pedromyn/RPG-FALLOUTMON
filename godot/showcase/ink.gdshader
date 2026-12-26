// Draws the outlines and the soft shade in corners over the whole picture at once, from the depth alone, so no model is drawn twice.
// On a flat face the depth changes evenly from pixel to pixel. Where it does not there is an edge, a fold or a corner.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 ink : source_color = vec4(0.07, 0.03, 0.06, 1.0);
uniform vec4 dusk : source_color = vec4(0.16, 0.10, 0.30, 1.0);    // the shade in corners
uniform float width = 2.7;       // pixels at 1080p
uniform bool fine = true;        // softer lines, for twice the work
uniform float corners = 0.55;    // 0 leaves the corners out, which saves most of the work
uniform float reach = 0.55;      // metres
uniform vec2 mist = vec2(60.0, 120.0);  // where the fog begins and ends: the ink goes with it
const vec2 WAYS[4] = { vec2(1.0, 0.0), vec2(0.0, 1.0), vec2(0.707, 0.707), vec2(0.707, -0.707) };
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
float at(sampler2D t, vec2 uv) { return max(texture(t, uv).r, 1e-7); }      // 1 is close, 0 is far
void fragment() {
	float c = at(depth_tex, SCREEN_UV);
	vec4 v = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, OUTPUT_IS_SRGB ? c * 2.0 - 1.0 : c, 1.0);      // OpenGL counts depth from -1
	float z = -v.z / v.w;                                                // metres
	float clear = 1.0 - smoothstep(mist.x, mist.y, z);
	if (clear < 0.01) { discard; }
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float thick = max(width * VIEWPORT_SIZE.y / 1080.0 * mix(1.0, 0.7, smoothstep(6.0, 30.0, z)), 0.8);
	float edge = 0.0, bulge = 0.0, slope = 0.0, inner = 0.0;
	for (int i = 0; i < (fine ? 8 : 4); i++) {                           // across, down and both diagonals, then again from closer by, which softens the line
		vec2 o = WAYS[i & 3] * px * thick * (i < 4 ? 1.0 : 0.5);
		float a = at(depth_tex, SCREEN_UV + o), b = at(depth_tex, SCREEN_UV - o), bend = (a + b) / c - 2.0;      // below 0 bulges out, above 0 folds in
		edge += smoothstep(0.012, 0.030, -bend);
		if (i < 4) { bulge = max(bulge, -bend); inner = max(inner, bend); slope = max(slope, abs(a - b) / c); }
	}
	edge = smoothstep(0.0, fine ? 2.6 : 2.0, edge) * (1.0 - 0.4 * smoothstep(14.0, 50.0, z));
	// folds in a surface, not on one seen from the side, which bends more by itself
	float fold = smoothstep(0.0020, 0.0042, max(bulge, inner * 0.8) / thick * VIEWPORT_SIZE.y / 900.0 - slope * 0.16) * 0.55 * smoothstep(18.0, 6.0, z) * step(inner, 0.02);
	float line = max(edge, fold) * clear;
	float shade = 0.0;
	if (corners > 0.0 && z < 40.0) {
		float k = reach * PROJECTION_MATRIX[1][1] * 0.5 / z;             // the reach on the screen
		k = min(k, 0.16);
		float turn = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		for (int i = 0; i < 8; i++) {
			float a = (float(i) + turn) * 0.3927, far = (i & 1) == 0 ? 1.0 : 0.45;
			vec2 o = vec2(cos(a), sin(a)) * k * far * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0);
			float h = ((at(depth_tex, SCREEN_UV + o) + at(depth_tex, SCREEN_UV - o)) / c - 2.0) * z / (reach * far);
			shade += smoothstep(0.08, 0.75, h) * (1.0 - smoothstep(1.2, 3.0, h));
		}
		shade = corners * smoothstep(0.08, 0.75, shade / 8.0) * smoothstep(40.0, 22.0, z) * clear;
	}
	float a = 1.0 - (1.0 - shade) * (1.0 - line * ink.a);
	ALBEDO = mix(dusk.rgb, ink.rgb, line);
	ALPHA = a;
}
