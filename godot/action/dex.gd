extends RefCounted
## Everything the player can read about: monsters, their moves, weapons and outfits.

const STRONG := {"Ember": ["Bloom", "Scrap"], "Tide": ["Ember", "Stone"], "Bloom": ["Tide", "Volt"], "Volt": ["Tide", "Scrap"], "Stone": ["Ember", "Volt"], "Scrap": ["Bloom", "Stone"]}   # same chart as the grid game
const TINT := {"Ember": Color("ff8a34"), "Tide": Color("4fb8e0"), "Bloom": Color("86c24a"), "Volt": Color("ffd23a"), "Scrap": Color("a77ac0"), "": Color("d8cdb8")}
const ORDER := ["kilnip", "bottlenewt", "sodger", "tinhorn", "filamoth"]
## rest: seconds between its own attacks. wait: seconds before the special is ready again.
const MONSTERS := {
	"kilnip": {"name": "Kilnip", "type": "Ember", "size": 0.78, "rest": 2.8, "wait": 7.0, "special": "Big cinder", "does": "Throws a fireball that stuns"},
	"bottlenewt": {"name": "Bottlenewt", "type": "Tide", "size": 0.78, "rest": 2.8, "wait": 14.0, "special": "Spring rain", "does": "Heals you by 35"},
	"sodger": {"name": "Sodger", "type": "Bloom", "size": 0.80, "rest": 3.4, "wait": 12.0, "special": "Turf wall", "does": "Blocks the next hit on you"},
	"tinhorn": {"name": "Tinhorn", "type": "Scrap", "size": 0.80, "rest": 3.4, "wait": 9.0, "special": "Full charge", "does": "Rams the enemy, long stun"},
	"filamoth": {"name": "Filamoth", "type": "Volt", "size": 0.78, "rest": 2.6, "wait": 9.0, "special": "Chain spark", "does": "Strikes up to 4 enemies"}}
const WEAPONS := {
	"blade": {"name": "Scrap blade", "note": "Balanced", "damage": 1.0, "speed": 1.0, "reach": 0.0, "stagger": 0.0, "breaks": false},
	"maul": {"name": "Cog maul", "note": "Slow and heavy. Goes through armour", "damage": 1.6, "speed": 0.76, "reach": 0.1, "stagger": 0.55, "breaks": true},
	"axe": {"name": "Sign axe", "note": "Quick, with a shorter reach", "damage": 0.84, "speed": 1.30, "reach": -0.25, "stagger": 0.0, "breaks": false}}
const OUTFITS := {
	"coat": {"name": "Field coat", "note": "Light and quiet", "guard": 1.0, "roll": 24.0, "noise": 1.0},
	"plates": {"name": "Road plates", "note": "Hits hurt a third less. Louder, and rolling tires you more", "guard": 0.65, "roll": 34.0, "noise": 1.35}}

static func power(attack: String, defend: String) -> float:
	if defend in STRONG.get(attack, []): return 1.5
	if attack in STRONG.get(defend, []): return 0.5
	return 1.0
