using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>Loads VFX shaders from disk, with embedded fallbacks if a file is missing.</summary>
public static class ArenaShaders
{
    public static Shader Load(string resPath, string fallbackCode)
    {
        try
        {
            if (ResourceLoader.Exists(resPath))
            {
                var loaded = ResourceLoader.Load<Shader>(resPath);
                if (loaded is not null) return loaded;
            }
        }
        catch
        {
            // Parallel branches may not have imported the shader yet.
        }

        try
        {
            if (global::Godot.FileAccess.FileExists(resPath))
            {
                using var file = global::Godot.FileAccess.Open(resPath, global::Godot.FileAccess.ModeFlags.Read);
                if (file is not null)
                {
                    var shader = new Shader { Code = file.GetAsText() };
                    return shader;
                }
            }
        }
        catch
        {
            // Fall through to the embedded source.
        }

        return new Shader { Code = fallbackCode };
    }

    public static Shader Terrain => Load("res://assets/vfx/shaders/ps2_terrain.gdshader", TerrainFallback);
    public static Shader Water => Load("res://assets/vfx/shaders/water.gdshader", WaterFallback);
    public static Shader Fire => Load("res://assets/vfx/shaders/fire.gdshader", FireFallback);
    public static Shader Highlight => Load("res://assets/vfx/shaders/highlight.gdshader", HighlightFallback);
    public static Shader Unit => Load("res://assets/vfx/shaders/unit.gdshader", UnitFallback);
    public static Shader HpBar => Load("res://assets/vfx/shaders/hp_bar.gdshader", HpBarFallback);
    public static Shader Steam => Load("res://assets/vfx/shaders/steam.gdshader", SteamFallback);

    const string TerrainFallback = """
        shader_type spatial;
        render_mode cull_back, diffuse_burley, specular_schlick_ggx;
        uniform vec4 albedo : source_color = vec4(0.42, 0.55, 0.28, 1.0);
        uniform float roughness = 0.88;
        uniform float metallic = 0.0;
        uniform float dither_strength = 0.045;
        uniform vec4 rim_color : source_color = vec4(1.0, 0.90, 0.70, 1.0);
        uniform float rim_strength = 0.10;
        uniform float tile_contrast = 0.18;
        varying vec3 v_world;
        void vertex() { v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
        float hash21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
        void fragment() {
            vec2 grid = floor(v_world.xz * 2.0);
            float n = hash21(grid) * 0.08;
            vec3 base = albedo.rgb * (0.94 + n);
            float dither = hash21(FRAGCOORD.xy) - 0.5;
            base += dither * dither_strength;
            float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.4) * rim_strength;
            ALBEDO = clamp(base + rim_color.rgb * rim, 0.0, 1.0);
            ROUGHNESS = roughness;
            METALLIC = metallic;
        }
        """;

    const string WaterFallback = """
        shader_type spatial;
        render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
        uniform vec4 shallow : source_color = vec4(0.28, 0.62, 0.72, 0.82);
        uniform vec4 deep : source_color = vec4(0.10, 0.32, 0.48, 0.92);
        varying float v_wave;
        void vertex() {
            vec3 wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
            v_wave = sin(wpos.x * 2.4 + TIME * 0.55) * 0.55 + cos(wpos.z * 1.9 - TIME * 0.66) * 0.45;
            VERTEX.y += v_wave * 0.035;
        }
        void fragment() {
            float fres = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.2);
            vec3 col = mix(deep.rgb, shallow.rgb, 0.45 + v_wave * 0.2);
            ALBEDO = mix(col, vec3(0.78, 0.90, 0.95), fres * 0.45);
            ALPHA = mix(deep.a, 0.95, fres);
            ROUGHNESS = 0.12;
            METALLIC = 0.08;
        }
        """;

    const string FireFallback = """
        shader_type spatial;
        render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;

        uniform vec4 core_color : source_color = vec4(1.0, 0.86, 0.32, 1.0);
        uniform vec4 edge_color : source_color = vec4(0.95, 0.24, 0.04, 1.0);

        varying float v_seed;

        void vertex() {
        	vec3 origin = MODEL_MATRIX[3].xyz;
        	v_seed = fract(origin.x * 3.7 + origin.z * 5.3) * 6.28;
        	float up = 1.0 - UV.y;
        	VERTEX.x += sin(TIME * 7.0 + v_seed + up * 4.0) * 0.10 * up;
        }

        void fragment() {
        	float up = 1.0 - UV.y;
        	// A licking tongue: wide at the base, a point at the top, with a height that flickers.
        	float tall = 0.82 + 0.16 * sin(TIME * 9.0 + v_seed * 3.0);
        	float h = up / tall;
        	float wobble = 0.05 * sin(up * 16.0 - TIME * 11.0 + v_seed);
        	float half_width = 0.46 * sqrt(max(0.0, 1.0 - h)) * smoothstep(-0.15, 0.25, h);
        	float d = abs(UV.x - 0.5 + wobble) / max(half_width, 0.001);
        	// Hard steps instead of a soft glow keep the PS2 look and stay visible on bright grass.
        	if (d > 1.0 || h > 1.0) discard;
        	ALBEDO = mix(core_color.rgb, edge_color.rgb, smoothstep(0.35, 0.75, max(d, h)));
        	ALPHA = 0.94;
        }
        """;

    const string HighlightFallback = """
        shader_type spatial;
        render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
        uniform vec4 tint : source_color = vec4(0.25, 0.55, 1.0, 0.42);
        uniform float fill = 0.22;
        uniform float pulse_speed = 2.4;
        uniform float rim = 0.85;
        varying vec2 v_uv;
        void vertex() { v_uv = UV; }
        void fragment() {
            vec2 p = abs(v_uv - 0.5) * 2.0;
            float border = smoothstep(rim, 1.0, max(p.x, p.y));
            ALBEDO = tint.rgb;
            ALPHA = mix(fill, 0.92, border) * tint.a;
        }
        """;

    const string UnitFallback = """
        shader_type spatial;
        render_mode cull_back, diffuse_burley, specular_schlick_ggx;
        uniform vec4 albedo : source_color = vec4(0.8, 0.7, 0.55, 1.0);
        uniform vec4 team_rim : source_color = vec4(0.35, 0.75, 1.0, 1.0);
        uniform vec4 emission_color : source_color = vec4(0.0);
        uniform float emission_energy = 0.0;
        uniform float roughness = 0.72;
        uniform float metallic = 0.05;
        uniform float hit_flash = 0.0;
        void fragment() {
            float wrap = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
            float rim = pow(1.0 - wrap, 2.0);
            vec3 col = albedo.rgb * (0.42 + 0.58 * wrap);
            col += team_rim.rgb * rim * 0.38;
            col = mix(col, vec3(1.0), hit_flash);
            ALBEDO = clamp(col, 0.0, 1.0);
            ROUGHNESS = roughness;
            METALLIC = metallic;
            EMISSION = emission_color.rgb * emission_energy + vec3(hit_flash);
        }
        """;

    const string HpBarFallback = """
        shader_type spatial;
        // Billboarded health bar, always readable over scenery.
        render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
        uniform vec4 fill_color : source_color = vec4(0.42, 0.88, 0.36, 1.0);
        uniform float fill : hint_range(0.0, 1.0) = 1.0;
        void vertex() {
        	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
        }
        void fragment() {
        	bool frame = UV.x < 0.03 || UV.x > 0.97 || UV.y < 0.2 || UV.y > 0.8;
        	float along = (UV.x - 0.03) / 0.94;
        	vec3 inside = along <= fill ? fill_color.rgb : vec3(0.20, 0.17, 0.15);
        	ALBEDO = frame ? vec3(0.05, 0.04, 0.035) : inside;
        }
        """;

    const string SteamFallback = """
        shader_type spatial;
        render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
        uniform vec4 steam_color : source_color = vec4(0.86, 0.90, 0.92, 0.55);
        varying vec2 v_uv;
        void vertex() { v_uv = UV; }
        void fragment() {
            float d = distance(v_uv, vec2(0.5));
            ALBEDO = steam_color.rgb;
            ALPHA = smoothstep(0.5, 0.12, d) * steam_color.a;
        }
        """;
}
