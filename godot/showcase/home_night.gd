extends "res://showcase/home_town.gd"
## Poco Fundo on the night of the banishment: the water is back and glows, and nobody is glad. The village stands on both sides of the way to the gate, the father before them, the hero already beneath the ring.

## Who stands where: model, x, z, and the colours that differ from the model's own.
const CROWD := [
	["home_carrier", -3.6, 91.0, {}], ["home_potter", -4.7, 92.6, {}], ["home_carrier", -5.5, 90.2, {"mantle": "b79ae0", "tail": "4f7fc0", "gown": "5a4f7e", "scarf": "e58f78"}], ["home_potter", -3.3, 88.8, {"mantle": "e58f78", "coat": "3f8f94", "scarf": "f4c95c"}],
	["home_potter", 3.7, 91.2, {"mantle": "4f7fc0", "coat": "c86a7c", "scarf": "f1ead8"}], ["home_carrier", 4.8, 92.4, {"mantle": "7fc4bc", "tail": "8a6fae", "gown": "3a4a7c", "scarf": "f4c95c"}], ["home_potter", 5.4, 90.0, {"mantle": "f4c95c", "coat": "4a5a8c", "scarf": "8f78b8"}], ["home_carrier", 3.4, 88.9, {"mantle": "e58f78", "tail": "3f8f94", "gown": "7a4a6e", "scarf": "f1ead8"}]]

func _init() -> void: night = true
func _crowd() -> void:
	for c: Array in CROWD:
		var b := add_body(c[0], c[1], c[2], -signf(c[1]) * 0.95 + 0.0, 1.0); recolour(b, c[3])
		put("jarlamp", Vector3(c[1] + signf(c[1]) * 0.75, 0.0, c[2] + 0.5), c[1], 0.62)
	for c in [["home_carrier", PI + 0.10, 55.6, {"mantle": "b79ae0", "tail": "4f7fc0", "gown": "5a4f7e"}], ["home_potter", PI + 0.145, 55.2, {}], ["home_carrier", PI - 0.20, 55.8, {}]]: var p := at(c[1], c[2]); recolour(add_body(c[0], p.x, p.z, c[1]), c[3])      # some look at the street that burnt
	add_body("home_father", 0.0, 92.0, 0.0)
	add_body("hero", 0.5, 100.4, 0.18).wear("", "coat")      # they took the blade from him
	add_body("atrilebre", -0.95, 99.3, 0.35)
	_light(Vector3(0, 2.6, 94.5), 11.0, 0.9)
## Dresses a villager in other colours.
func recolour(body: Node3D, tints: Dictionary) -> void:
	for p: Array in body.parts:
		if not tints.has(p[2]): continue
		var m: ShaderMaterial = p[3].duplicate(); m.set_shader_parameter("tint", Color(tints[p[2]])); (p[0] as MeshInstance3D).set_surface_override_material(p[1], m)
