extends "res://showcase/aspect.gd"
## What the second forms of the three faction leaders share. Each is its leader, larger than before, with what grew out of him or her.
## The person is the same as on foot (person.gd); the rest comes from the leader's own model. In metres.

const Person := preload("res://showcase/person.gd")

var person: Person
var body := 1.0              # how much larger the person is than on foot
var act := "Idle_Loop"       # what the person does, a movement of the library
var anchor := "J_Bip_C_UpperChest"

func _who() -> String: return ""
func _size() -> float: return 1.0
func _inside() -> Array: return []

func _ready() -> void:
	person = Person.new()
	person.who = _who()
	add_child(person)
	person.scale = Vector3.ONE * body
	super()

func animate(dt: float) -> void:
	person.play(act)
	person.animate(dt)
	_dress()
	super(dt)

## Changes the person after its movement: hidden limbs, a turned head.
func _dress() -> void: pass

func _fold(bone: String) -> void: person.hero.set_bone_pose_scale(person.hero.find_bone("J_Bip_" + bone), Vector3.ONE * 0.001)

## Hides these things of the person.
func _strip(names: Array) -> void:
	for p in person.parts: if p[2] in names: p[0].set_surface_override_material(p[1], none)

## How far a bone of the person has moved from its place at rest, in this model's own space.
func _carried(bone: String) -> Transform3D:
	var h: Skeleton3D = person.hero
	var i := h.find_bone(bone)
	var to := global_transform.affine_inverse() * h.global_transform
	return to * h.get_bone_global_pose(i) * h.get_bone_global_rest(i).affine_inverse() * to.affine_inverse()
