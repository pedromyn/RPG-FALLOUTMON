extends RefCounted
## The story so far: Rook at the gate, the village and the troubled guardian on its spring, then the seaside and the crab in chains.

const REACH := 2.6
const BEACH := Vector3(12.6, 0, -328.4)
var game
var step := "none"           # none, asked, ended, thanked
var ending := ""             # calmed, caught, beaten
var learned := false         # you saw why the guardian is upset
var passed := false          # Rook lets you into the village
var by_sea := false          # Rook waits on the beach
var sea := "none"            # none, told, ended, done
var sea_ending := ""         # freed, beaten
var broken := []             # which of the two chains
var met := []                # villagers you have spoken to

## What to do next and where, for the corner of the screen.
func goal() -> Array:
	if game.visiting: return ["Look round the soldiers' city. Esc, then V, takes you back", game.hero.position]
	if not passed: return ["Follow the path north to the village", game.rival.home]
	if step == "none": return ["Talk to Wenna at the far end of the village", _place("wenna")]
	if step == "asked":
		if not learned: return ["Find out what troubles the guardian", game.guardian.position]
		return ["Bring the guardian a Tide monster, or deal with it your way", game.guardian.position]
	if step == "ended": return ["Tell Wenna about the spring", _place("wenna")]
	if sea == "none": return ["Talk to Rook on the beach", BEACH] if by_sea else ["Take the road past the tram station to the sea", Vector3(11.5, 0, -150.0)]
	if sea == "told":
		if broken.is_empty(): return ["Free the crab from its two chains, or defeat it", game.world.seaside.post(0)]
		return ["Break the other chain", game.world.seaside.post(1 if 0 in broken else 0)]
	if sea == "ended": return ["Tell Rook on the beach", BEACH]
	return ["Explore the ruins and the sea", game.hero.position]

func _place(who: String) -> Vector3: return game.world.village.people[who].position

## The villager you could talk to here, or "".
func near() -> String:
	for who in game.world.village.people:
		if game.hero.position.distance_to(_place(who)) < REACH: return who
	return ""

func label(who: String) -> String:
	if game.side.news(who) != "": return "Talk to " + who.capitalize()
	if who in met:
		if who == "olla": return "Rest at the inn"
		if who == "tamsin": return "Swap monsters"
	return "Talk to " + who.capitalize()

func talk(who: String) -> void:
	if game.side.news(who) != "": return game.side.talk(who)
	var first := not who in met
	if first: met.append(who)
	match who:
		"olla":
			if first: game.talk("Olla", ["Come in, stranger! You look like a Sodger rolled over you. I'm Olla, and this is my inn.", "A bed costs nothing here. Talk to me again when you want to rest, and you'll wake up here if anything goes wrong outside."])
			else: game.sleep()
		"tamsin":
			if first:
				var lines := ["I'm Tamsin. I look after monsters that need a break from walking.", "You can carry five. The others live with me on the green, out through the arch behind you. Visit them, and swap them whenever you like."]
				if step in ["none", "asked"]: lines.append("Keep a Bottlenewt close, if you have one. With the spring dry, everything here is thirsty.")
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
			if learned: game.talk("Wenna", ["Dry? Of course. It carries its own water, and the water ran out when the spring did.", "A Tide monster could fill its fountain. Bottlenewts live by the ponds in the meadow, and there is one on the plaza."])
			else: game.talk("Wenna", ["It used to hum while the water ran through its fountain. I haven't heard it for weeks.", "If you sneak, it may let you come close enough to look."])
		"ended":
			step = "thanked"
			game.world.light_beacon()
			match ending:
				"calmed":
					game.hero.most = 4
					game.hero.flasks = 4
					game.talk("Wenna", ["Do you hear that? It's humming again! All it needed was a drink.", "Take this flask, filled from the first of the water. You can carry four now.", "The spring turns the wheel of our beacon again. Rook saw it and went down to the sea, past the old tram station. Something out there worries him."])
				"caught": game.talk("Wenna", ["So it travels with you now. Keep its fountain full, please.", "The spring runs again without it, and our beacon burns once more. Rook went down to the sea, past the old tram station. Something out there worries him."])
				_:
					game.hero.charm = true
					game.talk("Wenna", ["The water is back, and we'll live. But I heard it cry when it left.", "I don't blame you. It dropped this piece of its shell. Tie it to your weapon, and your heavy swings will hit harder.", "The spring turns the wheel of our beacon again. Rook saw it and went down to the sea, past the old tram station. Something out there worries him."])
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

## Rook goes down to the beach once you are on your way there.
func tick() -> void:
	if by_sea or not passed or game.duel in ["on", "asked"] or game.hero.position.z > -130.0: return
	by_sea = true
	move_rook()

func move_rook() -> void:
	game.rival.home = BEACH
	game.rival.facing = 0.4
	game.rival.reset()

## Rook has something to say about the sea.
func rook_news() -> bool: return by_sea and sea in ["none", "ended"]

func rook_sea() -> void:
	if sea == "none":
		game.talk("Rook", ["You came all this way? Good. I've stood here every evening, and never got further than this beach.", "See the wreck to the east, past the rooftops? Soldiers. They want the old world back, and they chain up whatever helps them. I know, because I used to wear their colours.",
			"That's Pharnacle in the bay, with the lighthouse on its back. They chained it there to hold back the sea for them. It hasn't slept since.", "The chains hang on two posts beyond the pier. Break them, but sneak: it takes everyone for a soldier. Or fight it from the pier, and it will be over, one way or the other.", "And watch out for the creatures at the posts. They were like yours once. The army did that to them."])
		sea = "told" if sea_ending == "" else "ended"
	elif sea_ending == "freed": game.talk("Rook", ["I saw the chains fall. And it stayed! It holds the sea back because it wants to.", "I put a chain like that on a creature once. I've been trying to take it off ever since. Thank you, stranger.", "Here, a knot I learned at sea. Your line will hold faster with it."])
	else: game.talk("Rook", ["So the light is out. The soldiers can't use it any more, and neither can anyone else.", "The wild ones here loved that old crab. They won't forget your face.", "This washed up on the beach, from the lighthouse. You should have it."])
	if sea_ending != "": sea = "done"
	game.save()

## The crab is free, or beaten.
func sea_end(how: String) -> void:
	if sea_ending != "": return
	sea_ending = how
	if sea == "told": sea = "ended"
	if how == "freed":
		game.crab.set_free()
		game.world.seaside.shine()
		game.partner.gain(game.crab.worth())
	for k in 2: game.world.seaside.snap(k)
	game.sound("end_victory", -4.0)
	game.tell({"freed": "Pharnacle is free, and it stays. The old light shines again!", "beaten": "Pharnacle sinks into the bay. The light is out."}[how], 6.0)
	game.save()

func break_chain(k: int) -> void:
	broken.append(k)
	game.world.seaside.snap(k)
	if broken.size() == 2: sea_end("freed")
	else:
		game.tell("One chain is broken. Pharnacle pulls at the other one.", 5.0)
		game.save()

func rook_line() -> String:
	if by_sea:
		return {"": "Two posts, two chains. Sneak on the pier, or bring a very sharp blade.", "freed": "Look at it. I could watch that light all night.", "beaten": "Quiet, isn't it? I'm not sure I like it."}[sea_ending]
	if step == "thanked" or step == "ended":
		return {"calmed": "You gave it a drink? Ha! I'd been sharpening my axe for a week. I like your way better.", "caught": "You caught the guardian? Remind me never to play cards with you.", "beaten": "So you beat the old thing. Someone had to. I'm glad it wasn't me."}[ending]
	if game.duel == "won": return "You two earned that axe. Now go on in. Wenna is at the far end, and she needs help."
	return "Go on in. Wenna is at the far end, and she needs help."
