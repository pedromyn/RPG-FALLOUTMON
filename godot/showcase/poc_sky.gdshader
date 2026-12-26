// The sky over Poco Fundo. By day warm haze and flat clouds. By night stars that stand too neatly, in rows: nobody in the village knows that it is a dome.
shader_type sky;
uniform float night = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float up = max(d.y, 0.0), a = atan(d.x, -d.z); vec2 p = d.xz / (up + 0.18);
	vec3 day = mix(vec3(1.0, 0.88, 0.80), vec3(0.36, 0.64, 0.86), smoothstep(0.02, 0.55, up)); float c = n2(p * 0.9 + vec2(TIME * 0.006, 0.0)) * 0.65 + n2(p * 2.6) * 0.35; float k = smoothstep(0.64, 0.66, c) * smoothstep(0.04, 0.20, up); day = mix(day, mix(vec3(0.86, 0.80, 0.92), vec3(1.0, 0.97, 0.95), smoothstep(0.68, 0.76, c)), k * 0.9);
	vec3 dark = mix(vec3(0.16, 0.20, 0.40), vec3(0.035, 0.05, 0.16), smoothstep(0.0, 0.6, up)); dark = mix(dark, vec3(0.13, 0.15, 0.34), smoothstep(0.52, 0.60, c) * 0.5);
	float row = floor(asin(clamp(d.y, -1.0, 1.0)) / 0.075); float e = (row + 0.5) * 0.075; float n = floor(TAU * cos(e) / 0.082); float col = floor((a / TAU + 0.5) * n + 0.5 * mod(row, 2.0)); vec2 q = vec2((fract((a / TAU + 0.5) * n + 0.5 * mod(row, 2.0)) - 0.5) * 0.082, asin(clamp(d.y, -1.0, 1.0)) - e);
	float on = h(vec2(col, row)); dark += vec3(0.9, 0.95, 1.0) * step(0.30, on) * smoothstep(0.0030, 0.0018, length(q)) * (0.35 + on) * smoothstep(0.02, 0.15, up);
	COLOR = mix(day, dark, night);
}
