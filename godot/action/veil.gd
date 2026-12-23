extends RefCounted
## What stands between the camera and you is left out in a soft round hole. For places with walls all round: the towers and the soldiers' city.

const PEEK := "	vec3 to_hero = hero - CAMERA_POSITION_WORLD; vec3 to_here = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD;
	float deep = length(to_hero); float along = dot(to_here, to_hero) / deep;
	if (peek > 0.5 && along < deep - 0.55 && to_here.y + CAMERA_POSITION_WORLD.y > hero.y - 0.80) {
		float r = length(to_here - to_hero / deep * along) / (0.35 + 2.3 * along / deep);
		if (r < 0.80 + 0.35 * fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))))) { discard; }
	}
"
var veils: Array = []

## Only the materials used under this node get the hole.
func over(place: Node) -> void:
	var made := {}
	var all := {}
	for g in place.find_children("*", "GeometryInstance3D", true, false):
		var m: Material = g.material_override
		while m is ShaderMaterial:
			all[m] = true
			m = m.next_pass
	for m: ShaderMaterial in all:
		if not m.shader.resource_path.get_file() in ["toon.gdshader", "outline.gdshader", "wallpaper.gdshader", "glow.gdshader"]: continue
		var from := m.shader
		if not made.has(from):
			made[from] = Shader.new()
			made[from].code = from.code.replace("void fragment() {", "uniform vec3 hero;\nuniform float peek = 0.0;\nvoid fragment() {\n" + PEEK)
		m.shader = made[from]
		veils.append(m)

func look(near: bool, at: Vector3) -> void:
	for m in veils:
		m.set_shader_parameter("peek", 1.0 if near else 0.0)
		if near: m.set_shader_parameter("hero", at)
