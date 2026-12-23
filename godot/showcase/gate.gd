extends Node3D
## What moves on the gate of the soldiers' city: a clock for each guardian and two iron doors that open into the city. Stands at the gate, looking out along +Z.
## `start(i)` sets a clock going (0 the spring, 1 the lighthouse, 2 the engine), `still(i)` stops it at ten past six again. `opened` turns the doors: 0 shut, 1 open.
const Looks := preload("res://showcase/looks.gd")
const SIGNS := ["sign_spring", "sign_light", "sign_fire"]
const CLOCKS := [[Vector3(-10.4, 14.58, 2.66), 1.06], [Vector3(0, 16.6, 1.72), 1.60], [Vector3(10.4, 14.58, 2.66), 1.06]]      # where, and its radius
const STOPPED := 370.0           # minutes after twelve: ten past six
const PACE := 4.0                # minutes the hands move in a second
const HINGE := Vector3(7.34, 0, -1.25)
const SWING := 1.72

@export_range(0.0, 1.0) var opened := 0.0: set = _open
var going := [false, false, false]
var minutes := [STOPPED, STOPPED, STOPPED]
var hands := [[], [], []]        # the long and the short hands of each clock, outside and inside
var faces := [[], [], []]
var signs := [[], [], []]
var doors: Array[Node3D] = []

func _ready() -> void:
	var iron := Color(0.52, 0.47, 0.68)
	var gold := _c("f2b544", Color(0.62, 0.46, 0.50), {"gloss": 0.5}, 1.2)
	var dark := _c("3a3048", iron, {}, 0.0)
	var parts := {}
	var scene: Node = load("res://showcase/gate.glb").instantiate()
	for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
	scene.free()
	for i in 3:
		for side in [1.0, -1.0]:      # the same clock looks into the city
			var c := Node3D.new()
			var at: Vector3 = CLOCKS[i][0]
			c.position = Vector3(at.x, at.y, at.z * side)
			c.rotation.y = 0.0 if side > 0.0 else PI
			c.scale = Vector3.ONE * float(CLOCKS[i][1])
			add_child(c)
			_part(c, parts["gclock"], gold)
			_part(c, parts["gclock_ink"], dark)
			faces[i].append(_part(c, parts["gclock_face"], null))
			var mark := _part(c, parts[SIGNS[i]], null)
			mark.transform = Transform3D(Basis.from_scale(Vector3(1.35, 1.35, 1.0)), Vector3(-0.37, 0.90, 0))      # up on the left, where the stopped hands don't cover it
			signs[i].append(mark)
			hands[i].append([_part(c, parts["gclock_long"], dark), _part(c, parts["gclock_short"], dark)])
		_light(i)
		_set_hands(i)
	for side in [1.0, -1.0]:
		var d := Node3D.new()
		d.position = Vector3(HINGE.x * side, HINGE.y, HINGE.z)
		add_child(d)
		doors.append(d)
		_part(d, parts["gdoor"], _c("33506e", iron, {"gloss": 0.4}, 1.3), true)
		_part(d, parts["gdoor_gold"], gold)
	_open(opened)

func start(i: int) -> void: going[i] = true; _light(i)
func still(i: int) -> void:
	going[i] = false
	minutes[i] = STOPPED
	_light(i)
	_set_hands(i)
func animate(dt: float) -> void:
	for i in 3:
		if going[i]:
			minutes[i] = fposmod(minutes[i] + dt * PACE, 720.0)
			_set_hands(i)

func _process(dt: float) -> void: animate(dt)
func _open(v: float) -> void:
	opened = v
	for i in doors.size(): doors[i].rotation.y = -SWING * v if i == 0 else PI + SWING * v      # the left door is the right one turned around
func _set_hands(i: int) -> void:
	for h: Array in hands[i]:
		h[0].rotation.z = -minutes[i] / 60.0 * TAU
		h[1].rotation.z = -minutes[i] / 720.0 * TAU
func _light(i: int) -> void:      # a stopped clock is dull, one that goes is lit, and so is its guardian's sign
	var face := _g("fff2d0", 1.12) if going[i] else _g("bfb2c8", 0.92)
	var sign_ := _g(["2fb8d8", "f2a62c", "f2603a"][i], 1.0) if going[i] else _g("7d6f8c", 0.95)
	for m: MeshInstance3D in faces[i]: m.material_override = face
	for m: MeshInstance3D in signs[i]: m.material_override = sign_
func _part(to: Node3D, mesh: Mesh, look: Material, shade := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = look
	m.lod_bias = 3.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shade else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(m)
	return m
func _c(tint: String, shade: Color, more := {}, ink := 1.2) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)
func _g(tint: String, power: float) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
