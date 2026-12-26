extends RefCounted
## The languages of the game. The scripts say everything in English; whatever is drawn on the screen goes through t(), which looks it up in words_pt.gd.
## So new text needs nothing special: write it in English where it belongs, draw it with hud.say, tell, speak, talk or fx.number, and add a line to words_pt.gd.
## check/words.gd lists what is still missing there. Until then it is shown in English.

const PT := preload("res://action/words_pt.gd")
const NAMES := {"pt": "Português", "en": "English"}
const GAPS := ["   ", ". ", "! ", "? ", ": ", ", "]
static var language := "pt"
static var watch := false            # check/words.gd: remember what was not found
static var loud := "words=1" in OS.get_cmdline_user_args()      # any of the scripts in check/ says then what it drew without a translation
static var missed := {}
static var known := {}               # what was looked up before
static var plain := {}               # the lines as they are
static var forms: Array = []         # those with %s or %d in them: [RegEx, translation], the most telling first
static var ends := RegEx.create_from_string("[.!?:,]+$")

static func use(which: String) -> void:
	language = which if NAMES.has(which) else "pt"
	known.clear()

static func t(s: String) -> String:
	if language == "en" or s == "": return s
	if known.has(s): return known[s]
	if plain.is_empty(): _learn()
	if known.size() > 3000: known.clear()           # distances and numbers change all the time
	var r := _find(s)
	if r == "":
		r = s
		if watch and s.length() > 1 and s.to_lower() != s.to_upper(): missed[s] = true
		if loud and s.length() > 1 and s.to_lower() != s.to_upper(): print("NO WORDS: ", s)
	known[s] = r
	known[r] = r
	return r

## This is already in the right language: a piece of a line, for example.
static func keep(s: String) -> String:
	known[s] = s
	return s

static func _learn() -> void:
	for k: String in PT.ALL:
		var v: String = PT.ALL[k]
		k = k.strip_edges()
		if not ("%s" in k or "%d" in k):
			plain[k] = v.strip_edges()
			continue
		var code := ""
		var rest := k.replace("%%", "\u0001")
		while rest != "":
			var i := rest.find("%")
			if i < 0 or i + 1 >= rest.length():
				code += _escape(rest)
				break
			code += _escape(rest.left(i)) + ("(-?\\d+)" if rest[i + 1] == "d" else "(.+?)")
			rest = rest.substr(i + 2)
		forms.append([RegEx.create_from_string("^" + code.replace("\u0001", "%") + "$"), v.strip_edges(), k.replace("%s", "").replace("%d", "").length()])
	forms.sort_custom(func(a, b): return a[2] > b[2])

static func _escape(s: String) -> String:
	var r := ""
	for c in s: r += ("\\" + c) if c in "\\^$.|?*+()[]{}" else c
	return r

## The translation of a whole line, or "".
static func _find(s: String) -> String:
	var core := s.strip_edges()
	if core == "": return s
	var r := _whole(core)
	if r == "": r = _pieces(core)
	return "" if r == "" else s.left(s.find(core)) + r + s.substr(s.find(core) + core.length())

static func _whole(s: String) -> String:
	if plain.has(s): return plain[s]
	var r := _form(s)
	if r != "": return r
	var tail := ends.search(s)                       # "Scrap blade!" is "Scrap blade" and "!"
	if tail == null: return ""
	s = s.left(tail.get_start())
	r = plain[s] if plain.has(s) else _form(s)
	return r + tail.get_string() if r != "" else ""

static func _form(s: String) -> String:
	for f in forms:
		var m: RegExMatch = f[0].search(s)
		if m == null: continue
		var r: String = f[1].replace("%%", "\u0001")
		for i in range(1, m.get_group_count() + 1):
			var word := m.get_string(i)
			var inner := _find(word)
			var put := inner if inner != "" else word
			if "{%d}" % i in r: r = r.replace("{%d}" % i, put)      # when the order is another one
			else:
				var at := r.find("%")
				if at >= 0: r = r.left(at) + put.replace("%", "\u0001") + r.substr(at + 2)
		return r.replace("\u0001", "%")
	return ""

static func _cut(s: String, gap: String) -> Array:
	if gap == "   ": return Array(s.split(gap, false))
	var parts := []
	var from := 0
	for i in range(0, s.length() - 1):
		if s[i + 1] == " " and (s[i] in ".!?" if gap[0] in ".!?" else s[i] == gap[0]):
			parts.append(s.substr(from, i + 1 - from))
			from = i + 2
	parts.append(s.substr(from))
	return parts

## The parts a line would be translated in, for check/words.gd.
static func pieces(s: String) -> Array:
	for gap in GAPS: if gap in s: return _cut(s, gap)
	return [s]

## Lines put together from several: as much as possible of it at once.
static func _pieces(s: String) -> String:
	for gap in GAPS:
		if not gap in s: continue
		var parts := _cut(s, gap)
		var out := []
		var some := false
		var i := 0
		while i < parts.size():
			var n := parts.size() - i
			if gap == "   ": n = 1
			var got := ""
			while n > 0:
				if n < parts.size():
					got = _find(" ".join(parts.slice(i, i + n))) if n == 1 else _whole(" ".join(parts.slice(i, i + n)))
				if got != "": break
				n -= 1
			some = some or got != ""
			out.append(got if got != "" else parts[i])
			i += maxi(n, 1)
		if some: return ("          " if gap == "   " else " ").join(out)
	return ""
