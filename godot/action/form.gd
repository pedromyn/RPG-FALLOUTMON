extends "res://action/soldier.gd"
## The body of a faction leader in the second half of the fight (leader.gd): the person has become a giant arm, a war machine or a serpent. The models are fist.gd, matriarch.gd and seraph.gd in showcase.
## Each attack says how the body stands while it winds up and while it strikes (POSES); leader.gd can ask for something else with hold(), and lead a hand to a place with reach().

const SHAPES := {"asc_champion": "fist", "res_general": "matriarch", "con_archmage": "seraph"}
const POSES := {
	"asc_champion": {"slam": [{"lift": 1.0, "grip": 1.0}, {"grip": 1.0}], "sweep": [{"lift": 0.25, "swing": -1.0, "grip": 0.6}, {"lift": 0.25, "swing": 0.8, "grip": 0.3}], "bite": [{"lift": 0.45, "swing": -0.5}, {"lift": 0.15, "swing": 0.7}],
		"horns": [{"lift": 0.55, "grip": 1.0}, {"grip": 0.2}], "quake": [{"lift": 1.0, "grip": 1.0}, {"grip": 1.0}], "leap": [{"lift": 0.8, "grip": 1.0}, {"lift": 0.5, "grip": 1.0}], "turn": [{"lift": 0.7, "grip": 1.0}, {"lift": 0.7, "grip": 1.0}]},
	"res_general": {"cleave": [{"raise": 1.0}, {"chop": 1.0}], "reap": [{"chop": 0.8, "twist": -1.0}, {"chop": 0.9, "twist": 0.6}], "blades": [{"spread": 1.0, "guard": 0.4}, {"spread": 1.0, "raise": 0.6}], "charge": [{"guard": 1.0, "bow": 0.25, "spread": 0.7}, {"guard": 1.0, "spread": 1.0, "bow": 0.15}],
		"stomp": [{"stamp": 1.0}, {}], "volley": [{"raise": 0.8, "spread": 0.5}, {"chop": 0.6}], "salute": [{"raise": 1.0, "spread": 1.0}, {"raise": 1.0, "spread": 1.0}], "turn": [{"spread": 1.0, "guard": 0.6}, {"spread": 1.0, "guard": 0.6}]},
	"con_archmage": {"gaze": [{"beat": -0.8, "reach_l": 0.7, "reach_r": 0.7}, {"beat": -1.0}], "feathers": [{"beat": -1.0}, {"beat": 0.8}], "hands": [{"reach_l": 1.0, "reach_r": 1.0}, {"reach_l": 0.5, "reach_r": 0.5}], "coil": [{"veil": 1.0, "beat": 0.6}, {"beat": -0.8}], "clock": [{"reach_l": 1.0, "reach_r": 1.0}, {"reach_l": 1.0, "reach_r": 1.0}],
		"sign": [{"reach_r": 1.0}, {"reach_r": 1.0, "beat": -0.4}], "eclipse": [{"veil": 1.0, "blink": 1.0, "beat": 0.7}, {"beat": -1.0}], "choir": [{"reach_l": 1.0, "reach_r": 1.0}, {"beat": -0.6}], "turn": [{"beat": -1.0}, {"beat": -1.0}]}}
const DIZZY := {"asc_champion": {"grip": 0.2}, "res_general": {"hatch": 1.0, "bow": 1.0}, "con_archmage": {"veil": 1.0, "blink": 1.0}}
const HANDS := {"asc_champion": [["arm0", "arm1", "hand"], ["hand", Vector3(0, -0.6, 0.6)]], "l": [["arm0_l", "arm1_l", "hand_l"], ["hand_l", Vector3(0, -0.2, 0.9)]], "r": [["arm0_r", "arm1_r", "hand_r"], ["hand_r", Vector3(0, -0.2, 0.9)]]}

var shape                    # the model
var asked := {}              # a pose asked for, until the attack ends
var acting := false          # it strikes now, and does not wind up any more
var winding := false
var turned := 0.0            # how far it has turned round itself, for blows that go all the way round
var values := {}

func _ready() -> void:
	shape = load("res://showcase/%s.gd" % SHAPES[species]).new()
	add_child(shape)
	person = shape.person
	skins.append_array(shape.skins)
	for p in person.parts:
		if p[3] is ShaderMaterial and p[3].shader.resource_path.ends_with("toon.gdshader") and not p[3] in skins: skins.append(p[3])
	for set_ in POSES[species].values() + [[DIZZY[species]]]:
		for pose in set_: for k in pose: values[k] = 0.0

## So much white at every blow would hurt the eyes.
func flash(amount: float) -> void: super(amount * 0.3)

func hold(pose: Dictionary) -> void: asked = pose

## Leads a hand to a place in the world; much: how far, 0 to 1.
func reach(which: String, to: Vector3, much: float) -> void:
	if not shape.aims.has(which): shape.aims[which] = {"chain": HANDS[which][0], "tip": HANDS[which][1], "to": to, "much": 0.0, "slack": 3.5}
	shape.aims[which].to = to
	shape.aims[which].much = clampf(much, 0.0, 1.0)

func let_go() -> void:
	asked = {}
	turned = 0.0

func animate(dt: float) -> void:
	clock += dt
	var goal: Dictionary = asked
	if dizzy: goal = DIZZY[species]
	elif goal.is_empty() and (winding or acting) and POSES[species].has(move): goal = POSES[species][move][1 if acting else 0]
	var quick := 1.0 - exp(-dt * (20.0 if acting and not dizzy else 6.0))
	for k in values:
		values[k] = lerpf(values[k], goal.get(k, 0.0), quick)
		shape.set(k, values[k])
	if "stride" in shape: shape.stride = lerpf(shape.stride, minf(walk, 1.0), 1.0 - exp(-dt * 6.0))
	if species == "asc_champion": shape.act = "Hit_Chest" if dizzy else "Jog_Fwd" if walk > 1.6 else "Walk_Formal" if walk > 0.12 else "Idle"
	if not acting: for a in shape.aims.values(): a.much = move_toward(a.much, 0.0, dt * 2.5)
	shape.rotation.y = turned
	shape.animate(dt)
