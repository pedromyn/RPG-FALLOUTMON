shader_type canvas_item;
// Colours the map. Red says what a point is (the kinds in map.gd), green how high it lies, blue how far from your own height.
uniform vec2 pixels = vec2(400.0);
uniform sampler2D ground : filter_nearest;

vec3 read(vec2 uv) {
	vec4 t = textureLod(ground, (floor(clamp(uv, vec2(0.0), vec2(0.9999)) * pixels) + 0.5) / pixels, 0.0);
	return floor(t.rgb * 255.0 + 0.5);
}

void fragment() {
	vec3 t = read(UV);
	int kind = int(t.r);
	vec2 one = 1.0 / pixels;
	vec3 paper = vec3(0.36, 0.27, 0.32);
	float high = t.g / 2.5;
	vec3 c = paper * (0.92 + 0.08 * step(0.5, fract((UV.x * pixels.x + UV.y * pixels.y) / 9.0)));
	float a = 1.0;
	if (kind == 1) c = vec3(0.24, 0.17, 0.22);
	else if (kind == 6) c = vec3(0.47, 0.50, 0.38);
	else if (kind == 4) c = vec3(0.35, 0.60, 0.68) + 0.03 * sin(UV.y * pixels.y * 1.3 + 2.0 * sin(UV.x * pixels.x * 0.25));
	else if (kind != 0) {
		c = vec3(0.86, 0.78, 0.60);
		if (kind == 3) c = vec3(0.98, 0.88, 0.66);
		if (kind == 5) c = vec3(0.52, 0.66, 0.36);
		c *= 0.86 + 0.14 * sin(high * 0.35 + 0.6);
		c = mix(c, vec3(0.55, 0.46, 0.50), clamp(t.b / 4.0 - 3.0, 0.0, 9.0) / 9.0 * 0.75);
		// ink where the ground ends or drops
		for (int i = 0; i < 4; i++) {
			vec2 way = i < 2 ? vec2(one.x, 0.0) : vec2(0.0, one.y);
			if (i == 1 || i == 3) way = -way;
			vec3 n = read(UV + way);
			int o = int(n.r);
			if (o == 0 || o == 1) c = mix(c, vec3(0.16, 0.11, 0.15), 0.55);
			else if (o != 4 && abs(n.g - t.g) > 3.5) c = mix(c, vec3(0.30, 0.20, 0.24), 0.35);
		}
	}
	COLOR = vec4(c, a);
}
