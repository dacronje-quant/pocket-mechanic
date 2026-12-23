class_name Kit
extends RefCounted
## Builds the solid shapes of the game: gears, pipes, bolts, robots. Say which
## material comes next with `mat`, where with `at`, then call shapes.
## `commit` gives one mesh with a surface for each material.

class Part:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var i := PackedInt32Array()

var at := Transform3D.IDENTITY
var _parts: Dictionary[String, Part] = {}
var _p: Part
var ink := true
var bold := false

static var _cache: Dictionary[String, ArrayMesh] = {}


func mat(name: String) -> Kit:
	if not _parts.has(name):
		_parts[name] = Part.new()
	_p = _parts[name]
	return self


func put(pos: Vector3, basis := Basis.IDENTITY) -> Kit:
	at = Transform3D(basis, pos)
	return self


func _vert(p: Vector3, n: Vector3) -> int:
	_p.v.append(at * p)
	_p.n.append((at.basis * n).normalized())
	return _p.v.size() - 1


func _tri(a: int, b: int, c: int) -> void:
	# Godot shows the side where the corners run clockwise.
	var g := (_p.v[b] - _p.v[a]).cross(_p.v[c] - _p.v[a])
	if g.dot(_p.n[a] + _p.n[b] + _p.n[c]) > 0.0:
		_p.i.append_array([a, c, b])
	else:
		_p.i.append_array([a, b, c])


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	var i := _vert(a, n)
	_vert(b, n); _vert(c, n); _vert(d, n)
	_tri(i, i + 1, i + 2)
	_tri(i, i + 2, i + 3)


## A box with soft edges.
func box(mid: Vector3, size: Vector3, bevel := 0.03) -> void:
	var h := size * 0.5
	var b := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.9)
	var s := h - Vector3.ONE * b
	for ax in 3:
		var u := (ax + 1) % 3
		var w := (ax + 2) % 3
		for sg: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[ax] = sg
			var c: Array[Vector3] = []
			for k: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var p := Vector3.ZERO
				p[ax] = h[ax] * sg
				p[u] = s[u] * k[0]
				p[w] = s[w] * k[1]
				c.append(mid + p)
			quad(c[0], c[1], c[2], c[3], n)
			# the slanted strips along two of the edges
			for sg2: float in [-1.0, 1.0]:
				var n2 := Vector3.ZERO
				n2[ax] = sg
				n2[u] = sg2
				var e: Array[Vector3] = []
				for k2: float in [-1.0, 1.0]:
					var p1 := Vector3.ZERO
					p1[ax] = h[ax] * sg; p1[u] = s[u] * sg2; p1[w] = s[w] * k2
					var p2 := Vector3.ZERO
					p2[ax] = s[ax] * sg; p2[u] = h[u] * sg2; p2[w] = s[w] * k2
					e.append(mid + p1); e.append(mid + p2)
				quad(e[0], e[1], e[3], e[2], n2.normalized())
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var n3 := Vector3(x, y, z).normalized()
				var i := _vert(mid + Vector3(h.x * x, s.y * y, s.z * z), n3)
				_vert(mid + Vector3(s.x * x, h.y * y, s.z * z), n3)
				_vert(mid + Vector3(s.x * x, s.y * y, h.z * z), n3)
				_tri(i, i + 1, i + 2)


## Turned on a lathe round the z axis (or y with `upright`): profile of (radius, height).
func lathe(profile: PackedVector2Array, segs := 24, upright := false, smooth := true, arc := TAU) -> void:
	var cnt := profile.size()
	# the outside is on the right of a line that goes up; turn it round if it was drawn downwards
	var up := 0.0
	for k in cnt - 1:
		up += (profile[k].x + profile[k + 1].x) * (profile[k + 1].y - profile[k].y)
	if up < 0.0:
		profile = profile.duplicate()
		profile.reverse()
	for k in cnt - 1:
		var a := profile[k]
		var b := profile[k + 1]
		if a.distance_squared_to(b) < 1e-9:
			continue
		var d := (b - a).normalized()
		var nn := Vector2(d.y, -d.x)
		var na := nn
		var nb := nn
		if smooth:
			if k > 0:
				var pd := (a - profile[k - 1]).normalized()
				if pd.dot(d) > 0.72:
					na = (nn + Vector2(pd.y, -pd.x)).normalized()
			if k < cnt - 2:
				var nd := (profile[k + 2] - b).normalized()
				if nd.dot(d) > 0.72:
					nb = (nn + Vector2(nd.y, -nd.x)).normalized()
		var first := _p.v.size()
		for s in segs + 1:
			var t := arc * s / segs
			var c := cos(t)
			var sn := sin(t)
			if upright:
				_vert(Vector3(a.x * c, a.y, a.x * sn), Vector3(na.x * c, na.y, na.x * sn))
				_vert(Vector3(b.x * c, b.y, b.x * sn), Vector3(nb.x * c, nb.y, nb.x * sn))
			else:
				_vert(Vector3(a.x * c, a.x * sn, a.y), Vector3(na.x * c, na.x * sn, na.y))
				_vert(Vector3(b.x * c, b.x * sn, b.y), Vector3(nb.x * c, nb.x * sn, nb.y))
		for s in segs:
			var i := first + s * 2
			_tri(i, i + 1, i + 3)
			_tri(i, i + 3, i + 2)


## A disc with soft edges, lying in the xy plane between z0 and z1.
func disc(r: float, z0: float, z1: float, bevel := 0.03, segs := 28, r_in := 0.0) -> void:
	var b := minf(bevel, minf(r * 0.45, absf(z1 - z0) * 0.45))
	var p := PackedVector2Array()
	if r_in <= 0.0:
		p = [Vector2(0, z0), Vector2(r - b, z0), Vector2(r, z0 + b), Vector2(r, z1 - b), Vector2(r - b, z1), Vector2(0, z1)]
	else:
		b = minf(b, (r - r_in) * 0.4)
		p = [Vector2(r_in + b, z0), Vector2(r - b, z0), Vector2(r, z0 + b), Vector2(r, z1 - b), Vector2(r - b, z1), Vector2(r_in + b, z1), Vector2(r_in, z1 - b), Vector2(r_in, z0 + b), Vector2(r_in + b, z0)]
	lathe(p, segs, false, false)


## The same, standing up: a post, a jar, a coin on its rim.
func post(r0: float, r1: float, y0: float, y1: float, bevel := 0.03, segs := 20) -> void:
	var b := minf(bevel, minf(maxf(r0, r1) * 0.45, absf(y1 - y0) * 0.45))
	lathe([Vector2(0, y0), Vector2(maxf(r0 - b, 0), y0), Vector2(r0, y0 + b), Vector2(r1, y1 - b), Vector2(maxf(r1 - b, 0), y1), Vector2(0, y1)], segs, true, false)


func ball(mid: Vector3, r: float, squash := Vector3.ONE, rings := 12, segs := 20, from := 0.0, to := PI) -> void:
	var first := _p.v.size()
	for k in rings + 1:
		var a := lerpf(from, to, float(k) / rings)
		for s in segs + 1:
			var t := TAU * s / segs
			var d := Vector3(sin(a) * cos(t), cos(a), sin(a) * sin(t))
			_vert(mid + d * r * squash, d / squash)
	for k in rings:
		for s in segs:
			var i := first + k * (segs + 1) + s
			_tri(i, i + 1, i + segs + 2)
			_tri(i, i + segs + 2, i + segs + 1)


## A round bar along a line; `closed` joins its ends. `thin` gives each point its own radius.
func tube(line: PackedVector3Array, r: float, sides := 8, closed := false, caps := true, thin := PackedFloat32Array()) -> void:
	var cnt := line.size()
	if cnt < 2:
		return
	var up := Vector3.ZERO
	var first := _p.v.size()
	for k in cnt + (1 if closed else 0):
		var j := k % cnt
		var a := line[(j - 1 + cnt) % cnt] if closed or j > 0 else line[j]
		var b := line[(j + 1) % cnt] if closed or j < cnt - 1 else line[j]
		var dir := (b - a).normalized()
		if up == Vector3.ZERO:
			up = dir.cross(Vector3(0.13, 0.31, 0.94) if absf(dir.z) < 0.9 else Vector3.UP).normalized()
		up = (up - dir * up.dot(dir)).normalized()
		var side := dir.cross(up)
		var rr := r * (thin[j] if thin.size() > j else 1.0)
		for s in sides + 1:
			var t := TAU * s / sides
			var n := up * cos(t) + side * sin(t)
			_vert(line[j] + n * rr, n)
	var rows := cnt + (1 if closed else 0)
	for k in rows - 1:
		for s in sides:
			var i := first + k * (sides + 1) + s
			_tri(i, i + 1, i + sides + 2)
			_tri(i, i + sides + 2, i + sides + 1)
	if caps and not closed:
		for e in 2:
			var j2 := 0 if e == 0 else cnt - 1
			var d2 := (line[0] - line[1] if e == 0 else line[cnt - 1] - line[cnt - 2]).normalized()
			var c := _vert(line[j2], d2)
			var ring := first + (0 if e == 0 else (cnt - 1) * (sides + 1))
			var i0 := _p.v.size()
			var back := at.affine_inverse()
			for s in sides + 1:
				_vert(back * _p.v[ring + s], d2)
			for s in sides:
				_tri(c, i0 + s, i0 + s + 1)


func torus(mid: Vector3, big: float, small: float, axis := Vector3.BACK, segs := 28, sides := 8) -> void:
	var u := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := axis.cross(u).normalized()
	var line := PackedVector3Array()
	for s in segs:
		var t := TAU * s / segs
		line.append(mid + (u * cos(t) + w * sin(t)) * big)
	tube(line, small, sides, true)


func spring(from: Vector3, to: Vector3, r: float, wire: float, turns: float, per_turn := 12) -> void:
	var d := to - from
	var axis := d.normalized()
	var u := axis.cross(Vector3.BACK if absf(axis.z) < 0.9 else Vector3.UP).normalized()
	var w := axis.cross(u)
	var line := PackedVector3Array()
	var cnt := int(turns * per_turn)
	for k in cnt + 1:
		var t := float(k) / cnt
		line.append(from + d * t + (u * cos(TAU * turns * t) + w * sin(TAU * turns * t)) * r)
	tube(line, wire, 6)


## Any flat outline, cut out of a sheet from z0 to z1 with soft edges. Counter-clockwise.
func prism(poly: PackedVector2Array, z0: float, z1: float, bevel := 0.03) -> void:
	var pts := poly
	if Geometry2D.is_polygon_clockwise(pts):
		pts = poly.duplicate()
		pts.reverse()
	var cnt := pts.size()
	var norms := PackedVector2Array()
	for k in cnt:
		var e := (pts[(k + 1) % cnt] - pts[k]).normalized()
		norms.append(Vector2(e.y, -e.x))
	var inner := PackedVector2Array()
	for k in cnt:
		var m := norms[(k - 1 + cnt) % cnt] + norms[k]
		var l := maxf(m.length_squared() * 0.5, 0.35)
		inner.append(pts[k] - m / l * bevel)
	var tris := Geometry2D.triangulate_polygon(inner)
	if tris.is_empty():
		inner = pts
		tris = Geometry2D.triangulate_polygon(pts)
	for z: Array in [[z1, 1.0], [z0, -1.0]]:
		var first := _p.v.size()
		for q in inner:
			_vert(Vector3(q.x, q.y, z[0]), Vector3(0, 0, z[1]))
		for t in range(0, tris.size(), 3):
			_tri(first + tris[t], first + tris[t + 1], first + tris[t + 2])
	for k in cnt:
		var j := (k + 1) % cnt
		var n := Vector3(norms[k].x, norms[k].y, 0)
		var a := pts[k]
		var b := pts[j]
		quad(Vector3(a.x, a.y, z0 + bevel), Vector3(b.x, b.y, z0 + bevel), Vector3(b.x, b.y, z1 - bevel), Vector3(a.x, a.y, z1 - bevel), n)
		if bevel > 0.0:
			for z: Array in [[z1, -1.0], [z0, 1.0]]:
				var zz: float = z[0]
				var ze: float = zz + bevel * z[1]
				quad(Vector3(a.x, a.y, ze), Vector3(b.x, b.y, ze), Vector3(inner[j].x, inner[j].y, zz), Vector3(inner[k].x, inner[k].y, zz), (n - Vector3(0, 0, z[1])).normalized())


## A band between a toothed or wavy outside and a round inside.
func rim(outside: PackedVector2Array, r_in: float, z0: float, z1: float, bevel := 0.03) -> void:
	var cnt := outside.size()
	var ins := PackedVector2Array()
	var shr := PackedVector2Array()
	for k in cnt:
		var a := outside[k].angle()
		ins.append(Vector2.from_angle(a) * r_in)
		var e0 := (outside[k] - outside[(k - 1 + cnt) % cnt]).normalized()
		var e1 := (outside[(k + 1) % cnt] - outside[k]).normalized()
		var m := Vector2(e0.y, -e0.x) + Vector2(e1.y, -e1.x)
		shr.append(outside[k] - m / maxf(m.length_squared() * 0.5, 0.35) * bevel)
	for z: Array in [[z1, 1.0], [z0, -1.0]]:
		var first := _p.v.size()
		var up := Vector3(0, 0, z[1])
		for k in cnt:
			_vert(Vector3(shr[k].x, shr[k].y, z[0]), up)
			_vert(Vector3(ins[k].x, ins[k].y, z[0]), up)
		for k in cnt:
			var i := first + k * 2
			var j := first + ((k + 1) % cnt) * 2
			_tri(i, j, j + 1)
			_tri(i, j + 1, i + 1)
	for k in cnt:
		var j := (k + 1) % cnt
		var a := outside[k]
		var b := outside[j]
		var e := (b - a).normalized()
		var n := Vector3(e.y, -e.x, 0)
		quad(Vector3(a.x, a.y, z0 + bevel), Vector3(b.x, b.y, z0 + bevel), Vector3(b.x, b.y, z1 - bevel), Vector3(a.x, a.y, z1 - bevel), n)
		quad(Vector3(a.x, a.y, z1 - bevel), Vector3(b.x, b.y, z1 - bevel), Vector3(shr[j].x, shr[j].y, z1), Vector3(shr[k].x, shr[k].y, z1), (n + Vector3.BACK).normalized())
		quad(Vector3(ins[k].x, ins[k].y, z0), Vector3(ins[j].x, ins[j].y, z0), Vector3(ins[j].x, ins[j].y, z1), Vector3(ins[k].x, ins[k].y, z1), Vector3(-a.x, -a.y, 0).normalized())


## A small round-headed bolt facing us.
func bolt(p: Vector3, r := 0.07) -> void:
	var keep := at
	at = at * Transform3D(Basis.IDENTITY, p)
	lathe([Vector2(r, 0), Vector2(r, r * 0.35), Vector2(r * 0.7, r * 0.75), Vector2(0, r * 0.9)], 10)
	at = keep


func commit() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	# One smooth direction for each point in space, for the pencil line.
	var soft: Dictionary[Vector3i, Vector3] = {}
	if ink:
		for name in _parts:
			var part := _parts[name]
			for k in part.v.size():
				var key := Vector3i((part.v[k] * 2000.0).round())
				soft[key] = (soft.get(key, Vector3.ZERO) as Vector3) + part.n[k]
	for name in _parts:
		var part := _parts[name]
		if part.i.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = part.v
		arr[Mesh.ARRAY_NORMAL] = part.n
		arr[Mesh.ARRAY_INDEX] = part.i
		var flags := 0
		if ink:
			var cus := PackedFloat32Array()
			cus.resize(part.v.size() * 3)
			for k in part.v.size():
				var s := soft[Vector3i((part.v[k] * 2000.0).round())].normalized()
				if s == Vector3.ZERO:
					s = part.n[k]
				cus[k * 3] = s.x
				cus[k * 3 + 1] = s.y
				cus[k * 3 + 2] = s.z
			arr[Mesh.ARRAY_CUSTOM0] = cus
			flags = Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
		mesh.surface_set_material(mesh.get_surface_count() - 1, Mats.of(name, ink, bold))
	return mesh


func node() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = commit()
	return m


## The mesh called `key`, made once by `make(kit)` and kept.
static func once(key: String, make: Callable, with_ink := true, thick := false) -> MeshInstance3D:
	if not _cache.has(key):
		var k := Kit.new()
		k.ink = with_ink
		k.bold = thick
		make.call(k)
		_cache[key] = k.commit()
	var m := MeshInstance3D.new()
	m.mesh = _cache[key]
	return m
