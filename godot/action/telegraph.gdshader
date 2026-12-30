// Warns on the ground where an attack will land. It fills up until the attack goes off.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never, cull_disabled;
uniform float fill = 0.0;
uniform bool lane = false;       // a strip instead of a circle
uniform float hole = 0.0;        // this part of a circle, from its middle, is spared
uniform vec3 tint : source_color = vec3(1.0, 0.28, 0.16);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edge, inside, full;
	if (lane) {
		edge = max(smoothstep(0.86, 0.90, abs(p.x)), smoothstep(0.97, 0.98, abs(p.y)));
		inside = 1.0; full = step(1.0 - UV.y, fill);
	} else {
		float r = length(p);
		float jag = 0.03 * (sin(atan(p.y, p.x) * 14.0) - 1.0);      // the rim of a blow is jagged
		inside = step(r, 1.0 + jag) * step(hole, r); edge = max(smoothstep(0.90, 0.93, r - jag), hole > 0.0 ? 1.0 - smoothstep(hole + 0.02, hole + 0.04, r) : 0.0); full = step(r, mix(hole, 1.0, fill));
	}
	ALBEDO = mix(tint, vec3(1.0, 0.85, 0.5), edge * 0.6);
	ALPHA = inside * max(edge * 0.95, mix(0.20, 0.55, full));
}
