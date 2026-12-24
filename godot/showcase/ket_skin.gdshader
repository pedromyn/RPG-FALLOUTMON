// Porcelain: white, violet in its shade, with cracks of gold that grow from where it is broken. `hurt` is that place, `reach` how far the cracks go.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 hurt = vec3(46.0, 134.0, 60.0);
uniform float reach = 95.0;
uniform float cell = 17.0;
uniform float wide = 0.050;
varying vec3 o;
vec3 h3(vec3 p) { return fract(sin(vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)))) * 43758.5); }
float crack(vec3 p) { vec3 i = floor(p), f = fract(p); float a = 9.0, b = 9.0; for (int z = -1; z <= 1; z++) for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec3 g = vec3(float(x), float(y), float(z)); float d = length(g + h3(i + g) * 0.8 - f); if (d < a) { b = a; a = d; } else if (d < b) b = d; } return b - a; }
void vertex() { o = VERTEX; }
void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL; float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y; vec3 c = vec3(0.94, 0.90, 0.89); float far = length(o - hurt), n = crack((o + 2.0 * sin(o.yzx * 0.21)) / cell); float line = wide * smoothstep(reach, reach * 0.2, far); float g = step(n, line);
	c = mix(c, vec3(1.0, 0.74, 0.28), g); ALBEDO = c; EMISSION = c * mix(mix(vec3(0.40, 0.34, 0.62), vec3(0.54, 0.47, 0.68), smoothstep(-0.2, 0.5, up)), vec3(1.0), g);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.38, 0.35, 0.25) * smoothstep(0.35, 0.65, ATTENUATION) * (0.45 * smoothstep(-0.05, 0.02, dot(NORMAL, LIGHT)) + 0.55 * smoothstep(0.42, 0.49, dot(NORMAL, LIGHT))) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
