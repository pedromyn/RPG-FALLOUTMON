extends RefCounted
## The story so far: Rook at the gate, the village and the troubled guardian on its spring, the seaside and the crab in chains, the mountain town with its hungry stoker, and the soldiers' city where the time stands still.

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
var rail := "none"           # none, told, ended, done
var rail_ending := ""        # kindled, beaten
var coal := []               # which heaps you have taken
var stoking := 0.0           # 0..1 while your monster lights the old engine
var city := "none"           # none, open, asked, done
var city_ending := ""        # beaten
var met := []                # villagers you have spoken to

## What to do next and where, for the corner of the screen.
func goal() -> Array:
	if game.world.capital.here(Vector2(game.hero.position.x, game.hero.position.z)): return _city_goal()
	var up: bool = game.world.railway.here(Vector2(game.hero.position.x, game.hero.position.z))
	if up and rail != "done": return _rail_goal()
	var g := _goal()
	if up != game.world.railway.here(Vector2(g[1].x, g[1].z)): g[1] = game.world.railway.MOUTH if up else _tunnel()      # it lies on the other side of the mountain
	return g

func _tunnel() -> Vector3: return game.world.hill.place(game.world.Hill.GATE.x, game.world.Hill.GATE.z)

func _rail_goal() -> Array:
	var town = game.world.railway
	if rail == "none": return ["Read the notice on the platform", town.NOTICE]
	if rail == "ended": return ["Read the new notice on the platform", town.NOTICE]
	if coal.size() == 3: return ["Light the old engine at the top with an Ember monster, or defeat Mapinguard", town.TURNTABLE + town.AT]
	var best := Vector3.INF
	for k in 3: if not k in coal and game.hero.position.distance_to(town.COAL[k]) < game.hero.position.distance_to(best): best = town.COAL[k]
	return ["Gather coal for the old engine, %d of 3, or defeat Mapinguard" % coal.size(), best]

func _goal() -> Array:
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
	if rail == "none": return ["Take the path past the soldiers' camp up to the mountains", _tunnel()]
	if rail != "done": return _rail_goal()
	if city_ending == "": return ["Ride the tram from the mountain town to the soldiers' city", game.world.railway.TRAM]
	return ["Ride the tram to the soldiers' city, and walk out into the world", game.world.railway.TRAM]

## Which guardians you have settled, in the order of the clocks on the city's gate.
func settled() -> Array: return [ending != "", sea_ending != "", rail_ending != ""]

func _city_goal() -> Array:
	if city_ending != "": return ["Walk out through the gate into the world, or ride the tram back", game.world.Capital.WAY]
	if false in settled(): return ["Settle all three guardians to open the gate, %d of 3" % settled().count(true), game.world.Capital.STOP]
	return ["Find who keeps the clocks, before the clock hall", game.master.home]

func meet_master() -> void:
	city = "asked"
	game.master.asked = true
	game.talk("Stationmaster", ["I'm the Stationmaster. One evening everything stopped, and nobody could tell me why. So I stopped the clocks as well.",
		"As long as it's ten past six, nothing more can be lost. When I know what happened, I'll let the world go on. Not one minute before.",
		"Rook used to understand that. His post is still open, by the way. You may tell him.",
		"But you've set three of my clocks going. Do you hear them? Every tick takes the answer further away. Give me my minute back, or take it from me."])
	game.save()

## The Stationmaster is beaten, and the time goes on.
func city_end() -> void:
	if city_ending != "": return
	city_ending = "beaten"
	city = "done"
	game.sound("end_victory", -2.0)
	game.tell("It is eleven past six.", 6.0)
	game.sky_at = game.stats.time + 3.0
	game.later(2.2, func(): game.talk("Stationmaster", ["Eleven past six. I'd forgotten what that sounds like.", "I never found the answer. Maybe it isn't in here. Go on, then. The city is open."]))
	game.save()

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
				if step in ["none", "asked"]: lines.append("Keep a Lunaleia close, if you have one. With the spring dry, everything here is thirsty.")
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
			if learned: game.talk("Wenna", ["Dry? Of course. It carries its own water, and the water ran out when the spring did.", "A Tide monster could fill its fountain. Lunaleias live by the ponds in the meadow, and there is one on the plaza."])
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
	if city == "none" and not false in settled() and game.world.capital.visible:
		city = "open"
		game.tell("All three clocks go. The gate of the soldiers' city opens!", 6.0)
		game.sound("round", 0.0, 0.5)
	var gift := "mitts" if rail_ending == "kindled" else "cinder"
	if rail == "done" and not gift in game.hero.finds and not game.more_to_say():
		game.give(gift)
		game.save()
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

## The notice on the platform of the mountain town. The families stay behind their doors.
func read_notice() -> void:
	if rail == "none":
		rail = "told" if rail_ending == "" else "ended"
		if rail == "told":
			game.talk("You", ["A notice, in many different hands: \"Dear traveller, please don't knock. We keep our doors shut and our stoves lit.\"",
				"\"Mapinguard stoked every engine here. When the trains stopped, it swallowed their fire, so that we would stay warm. Now it burns from the inside, and it's always hungry.\"",
				"\"It would give the fire back to an engine that runs. The old one on the turntable might, with three loads of coal and an Ember monster to light it. The coal lies by the street, by the square and across the bridge.\"",
				"\"Go quietly up there. It guards that engine. And if there's no other way, put its fire out. Signed, everyone in the carriages.\""])
			game.save()
			return
	if rail == "ended":
		rail = "done"
		if rail_ending == "kindled": game.talk("You", ["A new notice: \"The cable car runs! The kettle sings! And it sleeps beside its engine and snores like one.\"", "\"These are the mitts it wore when it was small enough for them. You've earned them. Everyone in the carriages.\""])
		else: game.talk("You", ["A new notice: \"It's quiet now, and cold. We've put on everything we own.\"", "\"We don't say you were wrong. This was still glowing where it fell. Take it, it frightens the children. Everyone in the carriages.\""])
		game.save()
	else: game.talk("You", ["\"Three loads of coal: by the street, by the square, and across the bridge. An Ember monster to light it. And please go quietly.\""] if rail == "told" else ["\"Mind the step. Mind the gap. Mind Mapinguard's tail.\"" if rail_ending == "kindled" else "\"Please shut the door behind you. It lets the cold in.\""])

func take_coal(k: int) -> void:
	coal.append(k)
	game.world.railway.take(k)
	game.tell("A load of coal, %d of 3." % coal.size() + (" That should fill the old engine." if coal.size() == 3 else ""), 4.0)
	game.sound("step_path", -2.0, 0.6)
	game.save()

## Mapinguard gave the fire back, or lost it.
func rail_end(how: String) -> void:
	if rail_ending != "": return
	rail_ending = how
	if rail in ["none", "told"]: rail = "ended"
	game.world.railway.look_in(how)
	if how == "kindled":
		game.stoker.give_back()
		game.partner.gain(game.stoker.worth())
	game.sound("end_victory", -4.0)
	game.tell({"kindled": "The old engine breathes, and Mapinguard gives its fire back. The cable car runs again!", "beaten": "Mapinguard's fire is out. The town grows cold."}[how], 6.0)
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
