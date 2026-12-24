// A hanging branch: green-blue above, gold further down, and a bright drop at its foot. Leaves are cut out of a plain band.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform vec3 tree = vec3(0.0, 0.0, -190.0);
varying float down;
varying float across;     // from -0.5 to 0.5
varying float tall;
varying flat float own;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { down = -VERTEX.y; across = abs(VERTEX.x) > abs(VERTEX.z) ? VERTEX.x : VERTEX.z; tall = length(MODEL_MATRIX[1].xyz); own = h(MODEL_MATRIX[3].xz); vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec2 way = normalize(MODEL_MATRIX[3].xz - tree.xz); m.xz += way * tall * 0.42 * sin(down * 1.35); float s = down * down * tall * 0.035; m.x += s * sin(TIME * 0.7 + own * 40.0 + down * 2.0); m.z += s * cos(TIME * 0.6 + own * 30.0 + down * 2.0); VERTEX = (inverse(MODEL_MATRIX) * vec4(m, 1.0)).xyz; }
void fragment() {
	float x = abs(across) * 2.0; float y = down * tall; float k = y / 2.2 + (across > 0.0 ? 0.5 : 0.0); vec2 q = vec2(x * 1.7, (fract(k) - 0.42) * 2.2); q -= vec2(0.72, 0.0); q = mat2(vec2(0.55, 0.83), vec2(-0.83, 0.55)) * q; float leaf = step(length(q / vec2(0.98, 0.25)), 1.0) * step(down, 0.97); float stem = step(x, 0.06); float end = (1.0 - down) * tall; float drop = step(length(vec2(x * 1.7, end - 0.95)), 0.80 - 0.18 * (end - 0.95));
	if (max(max(leaf, stem), drop) < 0.5) discard; float g = smoothstep(0.10, 0.95, down + 0.25 * (own - 0.5)); vec3 c = mix(vec3(0.06, 0.34, 0.40), vec3(0.20, 0.66, 0.56), smoothstep(0.0, 0.45, g)); c = mix(c, vec3(1.0, 0.80, 0.40), smoothstep(0.35, 0.85, g)); c *= 0.86 + 0.30 * step(0.5, fract(floor(y / 2.6) * 0.37 + own)); c = mix(c, vec3(1.35, 1.2, 0.85), drop); ALBEDO = c;
}
