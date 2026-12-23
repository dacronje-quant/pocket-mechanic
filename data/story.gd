class_name Tale
extends RefCounted
## The whole story: the order in which things happen, and every scene as a list of beats.
##
## on who x [from]      somebody comes in: from L, R, door, up (flies) or pop
## off who [to]         and goes
## say id               a recorded line; whoever says it nods along, the camera leans in
## turn who right?      looks the other way         jump who
## thing name x         the broken treasure lands on the ledge    thing_go    mended (it glows)
## kip / tess what      walk x | hop x | mood m | any act of Kip's | in x | out
## wait s  sfx id [pitch]  music id  cam x y closer  bell  fx what x y  shadow  light v
## gift kind id         something to wear, for Kip       tgift for Tess
## give id who          a lost thing goes back to whose it was

const STEPS := ["prologue", "r1d", "@r1", "r1r", "r2d", "@r2", "r2r", "r3d", "@r3", "r3r", "a1c", "r4d", "@r4", "r4r",
	"r5d", "@r5", "r5r", "tb", "r6d", "@r6", "r6r", "bs", "r7d", "@r7", "r7r", "r8d", "@r8", "ep", "ct"]

const GIFTS := {"hats": ["chef", "party", "captain", "feather", "top", "grad", "crown", "bow", "flowers"], "keys": ["eight", "heart", "whisk", "note", "star", "anchor"]}

const SCENES := {
	"prologue": {"place": "shop", "time": "night", "music": "home", "beats": [
		["light", 0.35], ["on", "nana", 0.0, "pop"], ["kip", "asleep", -2.6], ["wait", 1.0], ["say", "prologue.1"], ["cam", -1.2, -0.7, 0.75], ["say", "prologue.2"],
		["sfx", "ratchet"], ["wait", 0.4], ["sfx", "ratchet", 1.15], ["wait", 0.4], ["sfx", "ratchet", 1.3], ["cam", -2.6, -1.4, 0.45], ["light", 0.12], ["sfx", "crackle"], ["say", "prologue.3"], ["light", 1.0], ["sfx", "sparkle"], ["fx", "stars", -2.6, -1.0], ["kip", "mood", "wow"], ["wait", 1.2], ["sfx", "robot_classic"], ["kip", "wave"], ["say", "prologue.5"], ["kip", "mood", "happy"], ["kip", "cheer"], ["wait", 1.2], ["cam", -1.2, -0.7, 0.8], ["kip", "watch", "nana"], ["say", "prologue.7"], ["kip", "nod"], ["wait", 0.8]]},
	"r1d": {"place": "shop", "music": "shop", "beats": [
		["on", "nana", -4.6, "pop"], ["kip", "in", -1.6], ["wait", 0.5], ["bell"], ["wait", 0.5], ["on", "albert", 4.4, "door"], ["say", "r1d.1"], ["thing", "clock", 0.9], ["say", "r1d.2"], ["kip", "mood", "sad"], ["say", "r1d.3"], ["kip", "mood", "calm"], ["kip", "watch", "thing"], ["say", "r1d.4"], ["kip", "cheer"], ["shadow"], ["wait", 1.4], ["kip", "into"]]},
	"r1r": {"place": "street", "music": "shop", "beats": [
		["on", "nana", -4.6, "pop"], ["on", "albert", 4.2, "pop"], ["thing", "clock", 0.9], ["kip", "in", -1.6], ["wait", 0.6], ["sfx", "cuckoo"], ["on", "coo", 0.9, "clock"], ["wait", 0.9], ["jump", "albert"], ["say", "r1r.1"], ["give", "recipe", "albert"], ["say", "treasure.recipe"], ["say", "r1r.2"], ["gift", "key", "whisk"], ["say", "r1r.3"], ["fx", "hearts", 4.0, 1.0], ["shadow"], ["wait", 1.0]]},
	"r2d": {"place": "shop", "music": "shop", "beats": [
		["on", "nana", -4.6, "pop"], ["kip", "in", -1.6], ["bell"], ["wait", 0.5], ["on", "rosa", 4.0, "door"], ["say", "r2d.1"], ["kip", "wave"], ["wait", 0.6], ["thing", "musicbox", 1.0], ["say", "r2d.2"], ["kip", "mood", "sad"], ["say", "r2d.3"], ["kip", "mood", "calm"], ["kip", "nod"], ["wait", 0.8], ["kip", "into"]]},
	"r2r": {"place": "hill", "time": "dusk", "music": "musicbox", "beats": [
		["on", "rosa", 3.6, "pop"], ["on", "nana", -4.8, "pop"], ["thing", "musicbox", 0.8], ["kip", "in", -1.6], ["on", "clementine", 0.8, "clock"], ["wait", 2.2], ["say", "r2r.1"], ["fx", "hearts", 3.6, 0.6], ["give", "photo", "rosa"], ["say", "treasure.photo"], ["say", "r2r.2"], ["gift", "key", "note"], ["say", "r2r.3"], ["cam", 1.6, -0.4, 0.8], ["wait", 1.6]]},
	"r3d": {"place": "shop", "music": "shop", "beats": [
		["on", "nana", -5.0, "pop"], ["kip", "in", -1.9], ["bell"], ["on", "ada", 3.6, "door"], ["on", "theo", 6.4, "door"], ["say", "r3d.1"], ["thing", "train", 0.6], ["say", "r3d.2"], ["jump", "theo"], ["say", "r3d.3"], ["kip", "cheer"], ["wait", 1.2], ["kip", "into"]]},
	"r3r": {"place": "party", "music": "festival", "beats": [
		["on", "ada", 3.0, "pop"], ["on", "theo", 5.9, "pop"], ["on", "nana", -5.2, "pop"], ["on", "pip", -8.6, "pop"], ["kip", "in", -2.4], ["thing", "train", 0.2], ["sfx", "obj_train"], ["fx", "steam", 0.0, -0.6], ["wait", 0.8], ["jump", "theo"], ["say", "r3r.1"], ["give", "ticket", "theo"], ["say", "treasure.ticket"], ["say", "r3r.2"], ["gift", "hat", "party"], ["fx", "confetti", 0.0, 1.0], ["sfx", "cheer"], ["say", "r3r.3"], ["shadow"], ["wait", 1.0]]},
	"a1c": {"place": "shop", "time": "night", "music": "home", "beats": [
		["on", "nana", -4.2, "pop"], ["kip", "in", 0.6], ["light", 0.7], ["wait", 0.6], ["feather", 1.8], ["kip", "think"], ["wait", 0.8], ["cam", 0.4, -0.9, 0.62], ["say", "a1c.2"], ["kip", "mood", "wow"], ["cam", -1.5, -0.2, 0.85], ["say", "a1c.3"], ["shadow"], ["sfx", "flap"], ["kip", "watch", "window"], ["wait", 1.4]]},
	"r4d": {"place": "shop", "time": "storm", "music": "radio", "beats": [
		["on", "nana", -4.6, "pop"], ["kip", "in", -1.6], ["light", 0.75], ["sfx", "thunder"], ["wait", 0.8], ["bell"], ["on", "marigold", 4.2, "door"], ["say", "r4d.1"], ["thing", "radio", 0.9], ["say", "r4d.2"], ["sfx", "thunder", 0.8], ["kip", "shiver"], ["say", "r4d.3"], ["kip", "nod"], ["wait", 0.7], ["kip", "into"]]},
	"mr": {"room": "radio", "music": "radio", "beats": [
		["kip", "in", -3.4], ["wait", 0.6], ["sfx", "flap"], ["on", "magnus", 2.4, "up"], ["kip", "mood", "wow"], ["wait", 0.5], ["jump", "magnus"], ["say", "mr.1"], ["cam", 1.2, -0.6, 0.75], ["say", "mr.2"], ["kip", "shake"], ["wait", 0.8], ["say", "mr.4"], ["off", "magnus", "up"], ["sfx", "flap"], ["wait", 0.7], ["feather", 2.0], ["kip", "think"], ["wait", 1.2]]},
	"r4r": {"place": "harbour", "time": "storm", "music": "radio", "beats": [
		["on", "marigold", 3.8, "pop"], ["on", "nana", -5.0, "pop"], ["thing", "radio", 1.0], ["kip", "in", -1.7], ["sfx", "staticBurst"], ["wait", 0.6], ["say", "r4r.1"], ["cam", 2.0, 0.8, 1.1], ["sfx", "ins_horn"], ["wait", 1.0], ["on", "fisher", -8.0, "L"], ["say", "r4r.2"], ["jump", "fisher"], ["give", "medal", "marigold"], ["say", "treasure.medal"], ["say", "r4r.3"], ["gift", "hat", "captain"], ["fx", "stars", 0.0, 0.5], ["wait", 1.0]]},
	"r5d": {"place": "shop", "music": "tea", "beats": [
		["on", "nana", -4.6, "pop"], ["kip", "in", -1.6], ["bell"], ["bell"], ["on", "pepperwhistle", 4.3, "door"], ["say", "r5d.1"], ["thing", "tea", 0.9], ["fx", "steam", 0.9, -0.4], ["sfx", "hiss"], ["say", "r5d.2"], ["say", "r5d.3"], ["kip", "nod"], ["wait", 0.7], ["kip", "into"]]},
	"r5r": {"place": "street", "music": "tea", "beats": [
		["on", "pepperwhistle", 4.2, "pop"], ["on", "albert", 7.9, "pop"], ["on", "nana", -5.2, "pop"], ["on", "odum", -8.4, "pop"], ["thing", "tea", 0.8], ["kip", "in", -2.0], ["sfx", "ins_whistle"], ["fx", "steam", 0.9, 0.0], ["say", "r5r.1"], ["on", "steamington", 0.9, "clock"], ["wait", 0.8], ["give", "spoon", "pepperwhistle"], ["say", "treasure.spoon"], ["say", "r5r.2"], ["gift", "hat", "feather"], ["shadow"], ["wait", 1.0]]},
	"tb": {"place": "shop", "time": "night", "music": "home", "beats": [
		["light", 0.6], ["on", "nana", 0.0, "pop"], ["kip", "in", -3.0], ["kip", "mood", "calm"], ["wait", 0.6], ["say", "tb.1"], ["tess", "asleep", 2.2], ["kip", "mood", "wow"], ["cam", 0.6, -1.2, 0.62], ["sfx", "ratchet"], ["wait", 0.4], ["sfx", "ratchet", 1.2], ["wait", 0.4], ["light", 1.0], ["sfx", "sparkle"], ["fx", "stars", 2.2, -1.0], ["tess", "mood", "happy"], ["sfx", "robot_musicbox"], ["tess", "wave"], ["wait", 1.0], ["kip", "walk", 0.4], ["wait", 0.9], ["kip", "cheer"], ["tess", "cheer"], ["fx", "hearts", 1.5, -0.6], ["wait", 1.0], ["cam", 0.5, -0.4, 0.85], ["say", "tb.5"], ["wait", 0.6]]},
	"r6d": {"place": "shop", "music": "bertie", "beats": [
		["on", "nana", -4.8, "pop"], ["kip", "in", -1.7], ["tess", "in", -3.0], ["bell"], ["on", "pockets", 4.4, "door"], ["say", "r6d.1"], ["thing", "bertie", 0.9], ["say", "r6d.2"], ["say", "r6d.3"], ["kip", "think"], ["tess", "nod"], ["wait", 0.8], ["kip", "into"]]},
	"r6r": {"place": "fair", "music": "bertie", "beats": [
		["on", "pockets", 5.6, "pop"], ["on", "bertie", 0.8, "pop"], ["on", "nana", -5.8, "pop"], ["on", "busker", -8.9, "pop"], ["kip", "in", -2.6], ["tess", "in", -3.9], ["dance", "bertie"], ["say", "r6r.1"], ["fx", "confetti", 0.8, 1.0], ["kip", "cheer"], ["tess", "cheer"], ["say", "r6r.2"], ["gift", "hat", "top"], ["give", "plans", "pockets"], ["say", "treasure.plans"], ["sfx", "cheer"], ["shadow"], ["wait", 1.0]]},
	"bs": {"place": "street", "music": "home", "beats": [
		["on", "albert", 4.8, "pop"], ["on", "rosa", 1.6, "pop"], ["kip", "in", -2.6], ["tess", "in", -3.9], ["wait", 0.5], ["say", "bs.1"], ["cam", 2.6, 2.4, 0.8], ["wait", 1.4], ["say", "bs.2"], ["wait", 1.0], ["cam", 0, 0, 1.0], ["on", "nana", -6.0, "L"], ["say", "bs.3"], ["kip", "mood", "sad"], ["say", "bs.4"], ["wait", 0.6]]},
	"r7d": {"place": "shop", "music": "orrery", "beats": [
		["on", "nana", -4.8, "pop"], ["kip", "in", -1.7], ["tess", "in", -3.0], ["bell"], ["on", "juniper", 4.2, "door"], ["say", "r7d.1"], ["thing", "orrery", 0.9], ["say", "r7d.2"], ["say", "r7d.3"], ["kip", "cheer"], ["tess", "nod"], ["wait", 1.0], ["kip", "into"]]},
	"r7r": {"place": "hill", "time": "night", "music": "orrery", "beats": [
		["on", "juniper", 4.6, "pop"], ["on", "mateo", 7.4, "pop"], ["on", "girl", -8.2, "pop"], ["on", "nana", -5.2, "pop"], ["thing", "orrery", 1.4], ["kip", "in", -1.4], ["tess", "in", -2.7], ["wait", 0.5], ["on", "luma", 1.4, "clock"], ["cam", 0, 2.0, 1.1], ["say", "r7r.1"], ["wait", 0.8], ["cam", 0, 0, 1.0], ["give", "rocket", "juniper"], ["say", "treasure.rocket"], ["gift", "hat", "grad"], ["plan", 0.6], ["say", "r7r.2"], ["cam", -2.4, 0.0, 0.7], ["say", "r7r.3"], ["kip", "watch", "nana"], ["kip", "nod"], ["wait", 0.8], ["say", "r7r.5"], ["fx", "hearts", -4.6, 1.0], ["wait", 0.8]]},
	"r8d": {"place": "street", "time": "dusk", "music": "tower", "beats": [
		["on", "nana", -4.8, "pop"], ["kip", "in", -1.4], ["tess", "in", -2.7], ["cam", 2.6, 2.4, 0.8], ["say", "r8d.1"], ["cam", 0, 0, 1.0], ["on", "albert", 3.0, "R"], ["on", "marigold", 5.8, "R"], ["on", "pepperwhistle", 8.2, "R"], ["on", "bertie", 11.2, "R"], ["say", "r8d.2"], ["kip", "cheer"], ["tess", "cheer"], ["say", "r8d.4"], ["wait", 0.6]]},
	"mn": {"place": "nest", "time": "dusk", "music": "home", "beats": [
		["nest", 3.2, "full"], ["on", "magnus", 3.2, "nest"], ["wait", 0.6], ["kip", "in", -2.6], ["tess", "in", -3.9], ["wait", 0.6], ["cam", 1.4, -0.6, 0.8], ["say", "mn.1"], ["kip", "shake"], ["wait", 0.7], ["say", "mn.2"], ["kip", "mood", "sad"], ["wait", 0.7], ["kip", "walk", 0.3], ["wait", 0.7], ["kip", "mood", "happy"], ["kip", "wave"], ["wait", 0.9], ["jump", "magnus"], ["say", "mn.4"], ["fx", "hearts", 2.4, 0.4], ["wait", 0.8]]},
	"ep": {"place": "street", "music": "festival", "feast": true, "beats": [
		["on", "nana", -4.6, "pop"], ["on", "albert", 5.4, "pop"], ["on", "rosa", 8.2, "pop"], ["on", "juniper", -7.8, "pop"], ["on", "marigold", -10.6, "pop"], ["on", "pockets", 11.0, "pop"], ["kip", "in", -1.4], ["tess", "in", -2.7], ["on", "magnus", 1.8, "up"], ["fx", "gears", 1.8, 0.0], ["say", "ep.1"], ["kip", "nod"], ["wait", 0.6], ["say", "ep.2"], ["cam", 2.6, 2.4, 0.8], ["wait", 0.6], ["sfx", "bong"], ["wait", 1.5], ["sfx", "bong"], ["wait", 1.5], ["sfx", "bong"], ["fx", "confetti", 0.0, 1.5], ["cam", 0, 0, 1.0], ["say", "ep.3"], ["sfx", "cheer"], ["fx", "confetti", 3.0, 1.0], ["kip", "cheer"], ["tess", "cheer"], ["jump", "rosa"], ["jump", "albert"], ["wait", 1.0], ["cam", -2.6, -0.4, 0.7], ["say", "ep.4"], ["give", "screwdriver", "nana"], ["say", "treasure.screwdriver"], ["say", "ep.5"], ["gift", "hat", "crown"], ["fx", "hearts", -3.0, 0.6], ["cam", 1.4, -0.7, 0.8], ["jump", "magnus"], ["find", "attic-key", 1.8], ["say", "ep.6"], ["cam", 0, 0, 1.0], ["fx", "confetti", 0.0, 1.0], ["wait", 1.6]]},
	"ct": {"place": "shop", "time": "night", "music": "home", "beats": [
		["light", 0.6], ["on", "nana", -4.2, "pop"], ["on", "pudding", 4.6, "ledge"], ["on", "magnus", -8.2, "window"], ["kip", "in", 0.0], ["tess", "in", 1.4], ["wait", 0.5], ["say", "ct.1"], ["light", 0.3], ["kip", "mood", "sleep"], ["tess", "mood", "sleep"], ["cam", 0.6, -1.2, 0.6], ["say", "ct.3"], ["wait", 1.6]]},
	# all fifteen golden gears of a repair: something else turns up, and another present
	"g1": {"place": "shop", "music": "shop", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "albert", 3.8, "door"], ["say", "room.treasure"], ["give", "apron-button", "albert"], ["say", "treasure.apron-button"], ["say", "rewards.thanks"], ["gift", "hat", "chef"], ["wait", 0.8]]},
	"g2": {"place": "shop", "music": "musicbox", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "rosa", 3.8, "door"], ["say", "room.treasure"], ["give", "ribbon", "rosa"], ["say", "treasure.ribbon"], ["say", "rewards.thanks"], ["gift", "hat", "bow"], ["wait", 0.8]]},
	"g3": {"place": "shop", "music": "train", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "ada", 3.8, "door"], ["say", "room.treasure"], ["give", "tooth", "ada"], ["say", "treasure.tooth"], ["say", "rewards.thanks"], ["gift", "paint", "red"], ["wait", 0.8]]},
	"g4": {"place": "shop", "music": "radio", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "marigold", 3.8, "door"], ["say", "room.treasure"], ["give", "postcard", "marigold"], ["say", "treasure.postcard"], ["say", "rewards.thanks"], ["gift", "key", "anchor"], ["wait", 0.8]]},
	"g5": {"place": "shop", "music": "tea", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "pepperwhistle", 3.8, "door"], ["say", "room.treasure"], ["give", "hatpin", "pepperwhistle"], ["say", "treasure.hatpin"], ["say", "rewards.thanks"], ["gift", "hat", "flowers"], ["wait", 0.8]]},
	"g6": {"place": "shop", "music": "bertie", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "pockets", 3.8, "door"], ["say", "room.treasure"], ["give", "pocketwatch", "pockets"], ["say", "treasure.pocketwatch"], ["say", "rewards.thanks"], ["gift", "paint", "blue"], ["wait", 0.8]]},
	"g7": {"place": "shop", "music": "orrery", "beats": [["on", "nana", -4.6, "pop"], ["kip", "in", -1.4], ["on", "juniper", 3.8, "door"], ["say", "room.treasure"], ["give", "flower", "juniper"], ["say", "treasure.flower"], ["say", "rewards.thanks"], ["gift", "key", "star"], ["wait", 0.8]]},
	"g8": {"place": "shop", "time": "night", "music": "home", "beats": [["on", "nana", -3.4, "pop"], ["kip", "in", 0.4], ["tess", "in", 1.8], ["say", "room.treasure"], ["give", "locket", "nana"], ["say", "treasure.locket"], ["say", "rewards.thanks"], ["gift", "paint", "gold"], ["fx", "hearts", -3.0, 0.5], ["wait", 1.0]]},
}


## The first step that has not happened yet, or "" when the story is told.
static func next() -> String:
	for s: String in STEPS:
		if not Save.did(s): return s
	return ""


static func screen_of(step: String) -> String:
	return "house:" + step.substr(1) if step.begins_with("@") else "story:" + step


## Where to go once a scene is over: straight on to the machine or the thanks, else to the shop.
static func after(scene: String) -> String:
	if scene.begins_with("g"): return "shop"
	var n := next()
	if n == "": return "shop"
	if n.begins_with("@") and scene.ends_with("d"): return screen_of(n)
	if scene in ["prologue", "ep"] or n in ["a1c", "tb", "bs"]: return screen_of(n)
	return "shop"
