extends RefCounted
## The story so far: Rook at the gate, the village, and the troubled guardian on its spring.

const REACH := 2.6
var game
var step := "none"           # none, asked, ended, thanked
var ending := ""             # calmed, caught, beaten
var learned := false         # you saw why the guardian is upset
var passed := false          # Rook lets you into the village
var met := []                # villagers you have spoken to

## What to do next and where, for the corner of the screen.
func goal() -> Array:
	if not passed: return ["Follow the path north to the village", game.rival.home]
	if step == "none": return ["Talk to Wenna at the far end of the village", _place("wenna")]
	if step == "asked":
		if not learned: return ["Find out what troubles the guardian", game.guardian.position]
		return ["Bring the guardian a Tide monster, or deal with it your way", game.guardian.position]
	if step == "ended": return ["Tell Wenna about the spring", _place("wenna")]
	return ["Light the old beacon" if not game.won else "The beacon is lit", game.world.goal]

func _place(who: String) -> Vector3: return game.world.village.people[who].position

## The villager you could talk to here, or "".
func near() -> String:
	for who in game.world.village.people:
		if game.hero.position.distance_to(_place(who)) < REACH: return who
	return ""

func label(who: String) -> String:
	if who in met:
		if who == "olla": return "Rest at the inn"
		if who == "tamsin": return "Swap monsters"
	return "Talk to " + who.capitalize()

func talk(who: String) -> void:
	var first := not who in met
	if first: met.append(who)
	match who:
		"olla":
			if first: game.talk("Olla", ["Come in, stranger! You look like a Sodger rolled over you. I'm Olla, and this is my inn.", "A bed costs nothing here. Talk to me again when you want to rest, and you'll wake up here if anything goes wrong outside."])
			else: game.sleep()
		"tamsin":
			if first:
				var lines := ["I'm Tamsin. I look after monsters that need a break from walking.", "You can carry five. Any more than that wait here with me, and you can swap them whenever you like."]
				if step in ["none", "asked"]: lines.append("Keep a Bottlenewt or a Brollibat close, if you have one. With the spring dry, everything here is thirsty.")
				game.talk("Tamsin", lines)
			else: game.open_bag(true, true)
		"wenna": _wenna()
	game.save()

func _wenna() -> void:
	match step:
		"none":
			step = "asked"
			game.talk("Wenna", ["Rook let you in? Then you may be the help we need, stranger.", "Our spring ran dry. Basinback, the old guardian, has settled on top of it and roars at everyone who comes near. It was never like this.", "Drive it away, take it with you, or find out what hurts it. I leave that to you. But go quietly: it's frightened, too."])
		"asked":
			if learned: game.talk("Wenna", ["Dry? Of course. It carries its own water, and the water ran out when the spring did.", "A Tide monster could fill its fountain. Bottlenewts live by the ponds, and Brollibats drift about the plaza."])
			else: game.talk("Wenna", ["It used to hum while the water ran through its fountain. I haven't heard it for weeks.", "If you sneak, it may let you come close enough to look."])
		"ended":
			step = "thanked"
			match ending:
				"calmed":
					game.hero.most = 4
					game.hero.flasks = 4
					game.talk("Wenna", ["Do you hear that? It's humming again! All it needed was a drink.", "Take this flask, filled from the first of the water. You can carry four now.", "The spring turns the wheel under our beacon. Go and light it, so that everyone out there knows we're still here."])
				"caught": game.talk("Wenna", ["So it travels with you now. Keep its fountain full, please.", "The spring runs again without it, and it turns the wheel under our beacon. Go and light it, so that everyone out there knows we're still here."])
				_:
					game.hero.charm = true
					game.talk("Wenna", ["The water is back, and we'll live. But I heard it cry when it left.", "I don't blame you. It dropped this piece of its shell. Tie it to your weapon, and your heavy swings will hit harder.", "The spring turns the wheel under our beacon. Go and light it, so that everyone out there knows we're still here."])
		_: game.talk("Wenna", [{"calmed": "Listen to it hum. I sleep so well now.", "caught": "Give Basinback my love, and fresh water every day.", "beaten": "I still leave a bowl of water out, in case it comes back."}[ending]])

## The guardian no longer blocks the spring.
func end(how: String) -> void:
	if step in ["ended", "thanked"]: return
	step = "ended"
	ending = how
	game.world.village.flow(true)
	game.sound("end_victory", -4.0)
	game.tell({"calmed": "Basinback is calm. The spring runs again!", "caught": "Basinback comes with you. The spring runs again!", "beaten": "Basinback has fled. The spring runs again."}[how], 6.0)
	game.save()

func rook_line() -> String:
	if step == "thanked" or step == "ended":
		return {"calmed": "You gave it a drink? Ha! I'd been sharpening my axe for a week. I like your way better.", "caught": "You caught the guardian? Remind me never to play cards with you.", "beaten": "So you beat the old thing. Someone had to. I'm glad it wasn't me."}[ending]
	if game.duel == "won": return "You two earned that axe. Now go on in. Wenna is at the far end, and she needs help."
	return "Go on in. Wenna is at the far end, and she needs help."
