extends "res://showcase/dragon.gd"
## Design for Binah: wine-red loops out of a bank of storm clouds. Model: tools/sculpt/nimbo.py.

func _model() -> String: return "nimbo"
func _tints() -> Dictionary: return {"scale": "a02850", "scale_b": "7c1c44", "skin": "8f224a", "belly": "f6dcd0", "belly_b": "e8c2b8", "mane": "fbeee0", "mane_b": "efd2c4", "horn": "3a2340", "claw": "fbeee0", "eye": "ffe88a", "light": "ffe88a", "spark": "fff6d0", "cloud": "7683ae"}

var gone := {}               # the clouds that were torn off him: number: 1 gone
func _move(t: float, o: float) -> void:
	super._move(t, o)
	for i in gone: _bone("cloud%d" % i, Vector3.ZERO, Vector3.ONE * maxf(1.0 - gone[i], 0.001))
