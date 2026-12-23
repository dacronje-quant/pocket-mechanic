class_name Wear
extends RefCounted
## What Kip and Tess have on, out of what is remembered.

const PAINTS := {"copper": "copper", "red": "#cf4a3c", "blue": "#3f7fc0", "gold": "gold", "teal": "teal", "plum": "#8a5a9c"}


static func kip() -> Kip:
	var k := Kip.new()
	k.stands = true
	dress(k)
	return k


static func tess() -> Kip:
	var k := Kip.new(true)
	k.stands = true
	dress(k)
	return k


static func dress(k: Kip) -> void:
	var m := Save.me
	k.hat = str(m.tess_hat if k.tess else m.hat)
	k.key_kind = str(m.tess_key if k.tess else m.key)
	if not k.tess: k.body_paint = PAINTS.get(m.paint, "copper")


static func has(kind: String, id: String) -> bool:
	return id in ["eight", "heart", "copper", "teal"] or (kind + ":" + id) in Save.me.gifts


static func gift(kind: String, id: String) -> void:
	if not (kind + ":" + id) in Save.me.gifts: Save.me.gifts.append(kind + ":" + id)
	Save.me[{"hat": "hat", "key": "key", "paint": "paint"}[kind]] = id
	Save.write()


static func show_thing(kind: String, id: String) -> Node3D:
	if kind == "hat": return KipWear.hat(id)
	if kind == "key": return KipWear.key(id)
	return Kit.once("paintpot" + id, func(k: Kit) -> void:
		k.mat("steel").post(0.3, 0.3, -0.3, 0.2, 0.03, 24)
		k.mat(PAINTS.get(id, "copper")).post(0.27, 0.27, 0.16, 0.24, 0.02, 24)
		k.post(0.305, 0.305, -0.14, 0.04, 0.0, 24)
		k.mat("iron").torus(Vector3(0, 0.22, 0), 0.32, 0.02, Vector3(0, 0.35, 1).normalized(), 24))
