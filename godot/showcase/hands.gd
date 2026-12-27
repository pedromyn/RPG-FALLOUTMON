extends RefCounted
## Bends the arms of a VRoid character so that its hands hold something at a given place, whatever the rest of the body is doing.
## Places are seen from the character: x to its right, y up, z behind it.

const HAND := Vector3(0.616, 1.533, -0.029)      # the right hand's bone in the models' own space; the left one is its mirror
const GRIP := Vector3(0.69, 1.512, 0)            # where it holds
const BENT := ["UpperArm", "LowerArm", "Hand"]

## How a weapon is held: `point` is where it points, `back` where the back of the hand looks.
static func hold(point: Vector3, back: Vector3) -> Basis:
	var z := -point.normalized()
	var y := (back - z * back.dot(z)).normalized()
	return Basis(y.cross(z), y, z)

static func side(s: String) -> Vector3: return Vector3(1.0 if s == "R" else -1.0, 1, 1)

static func _aim(hero: Skeleton3D, bone: int, to: Quaternion) -> void:
	hero.set_bone_pose_rotation(bone, hero.get_bone_global_pose(hero.get_bone_parent(bone)).basis.get_rotation_quaternion().inverse() * to)

## s is "R" or "L". weight 0 leaves the arm to the animation, 1 takes it over.
static func bend(hero: Skeleton3D, s: String, at: Vector3, how: Basis, elbow: Vector3, weight := 1.0) -> void:
	var m := side(s).x
	var bones := BENT.map(func(b): return hero.find_bone("J_Bip_%s_%s" % [s, b]))
	var was := bones.map(func(b): return hero.get_bone_pose_rotation(b))
	var rest := bones.map(func(b): return hero.get_bone_global_rest(b).origin)
	var a: float = rest[0].distance_to(rest[1])
	var b: float = rest[1].distance_to(rest[2])
	var from := hero.get_bone_global_pose(bones[0]).origin
	var d := at - how * ((GRIP - HAND) * side(s)) - from
	var far := clampf(d.length(), 0.08, (a + b) * 0.995)
	d = d.normalized()
	var pole := (elbow - d * elbow.dot(d)).normalized()
	var along := (a * a - b * b + far * far) / (2.0 * far)
	var joint := from + d * along + pole * sqrt(maxf(a * a - along * along, 0.0))
	var hinge := d.cross(pole).normalized()
	for part in [[bones[0], joint - from], [bones[1], from + d * far - joint]]:
		var x: Vector3 = part[1].normalized() * m
		_aim(hero, part[0], Basis(x, hinge.cross(x), hinge).orthonormalized().get_rotation_quaternion())
	_aim(hero, bones[2], how.get_rotation_quaternion())
	if weight < 1.0: for k in 3: hero.set_bone_pose_rotation(bones[k], was[k].slerp(hero.get_bone_pose_rotation(bones[k]), weight))

## Closes the left hand like the right one.
static func fist(hero: Skeleton3D) -> void:
	for f in ["Index", "Middle", "Ring", "Little", "Thumb"]:
		for k in [1, 2, 3]:
			var q := hero.get_bone_pose_rotation(hero.find_bone("J_Bip_R_%s%d" % [f, k]))
			hero.set_bone_pose_rotation(hero.find_bone("J_Bip_L_%s%d" % [f, k]), Quaternion(q.x, -q.y, -q.z, q.w))

## Where what is held lies, seen from the character.
static func place(hero: Skeleton3D, s: String) -> Transform3D:
	return hero.get_bone_global_pose(hero.find_bone("J_Bip_%s_Hand" % s)) * Transform3D(Basis.IDENTITY, (GRIP - HAND) * side(s))

## Hands that carry something from below and never let it go, which moves along with the chest. holds: see HOLDS in guides.gd.
static func carry(hero: Skeleton3D, holds: Dictionary) -> void:
	var chest := hero.find_bone("J_Bip_C_UpperChest")
	var with := hero.get_bone_global_pose(chest) * hero.get_bone_global_rest(chest).affine_inverse()
	for s: String in holds:
		var m := side(s).x
		var x: Vector3 = with.basis * holds[s][1].normalized() * m
		var y: Vector3 = with.basis * holds[s][2]
		y = (y - x * y.dot(x)).normalized()
		bend(hero, s, with * holds[s][0], Basis(x, y, x.cross(y)), with.basis * holds[s][3])
		for f in ["Index", "Middle", "Ring", "Little"]:
			for k in [1, 2, 3]: hero.set_bone_pose_rotation(hero.find_bone("J_Bip_%s_%s%d" % [s, f, k]), Quaternion(Vector3.BACK, -m * 0.22))
		for k in [1, 2, 3]: hero.set_bone_pose_rotation(hero.find_bone("J_Bip_%s_Thumb%d" % [s, k]), Quaternion(Vector3.UP, m * 0.10))

## grasp: {"R": [at, hold, elbow], "L": the same}
static func apply(hero: Skeleton3D, grasp: Dictionary, weight: float) -> void:
	for s in ["R", "L"]: if grasp.has(s): bend(hero, s, grasp[s][0], grasp[s][1], grasp[s][2], weight)
