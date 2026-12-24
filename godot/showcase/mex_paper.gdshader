// Cut paper: a coloured sheet with holes in a pattern and a fringe, that moves in the wind.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 tint : source_color;
void vertex() { VERTEX.z += 0.25 * UV.y * sin(TIME * 2.0 + MODEL_MATRIX[3].x * 1.3 + UV.x * 2.0); }
void fragment() {
	vec2 p = UV; vec2 q = vec2(abs(p.x - 0.5), p.y); float hole = 0.0; float r = length(vec2(q.x, p.y - 0.44)), a = atan(p.y - 0.44, p.x - 0.5);
	hole = step(r, 0.20 + 0.06 * cos(a * 6.0)) * step(0.09, r); hole = max(hole, step(length(vec2(q.x - 0.36, abs(p.y - 0.44) - 0.26)), 0.06)); hole = max(hole, step(length(vec2(q.x - 0.38, p.y - 0.44)), 0.045)); hole = max(hole, step(0.86, p.y) * step(0.5, fract(p.x * 7.0)));
	if (hole > 0.5) discard;
	ALBEDO = tint * (FRONT_FACING ? 1.0 : 0.86);
}
