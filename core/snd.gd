extends Node
## All sound: effects, tuned notes, music and voices.
## Snd.play("clunk"), Snd.note(4, "box"), Snd.music("clock"), Snd.say("r1d.1").

signal said(id: String)

const VOICES := 14
const LOUDER := {"tick": 0.7, "tock": 0.7, "click": 0.8, "thunder": 0.8, "ratchet": 0.7, "obj_tower": 1.2}

var _players: Array[AudioStreamPlayer] = []
var _cache: Dictionary[String, AudioStream] = {}
var _last: Dictionary[String, int] = {}
var _music: Array[AudioStreamPlayer] = []
var _tune := ""
var _on := 0
var _voice: AudioStreamPlayer
var _queue: Array[String] = []
var speaking := ""
var _hush := 1.0
var _loop: Dictionary[String, AudioStreamPlayer] = {}
var silent := false   # for tests
var deaf := false     # while a puzzle nobody is looking at does its thing: see Puzzle
var asked: Dictionary[String, int] = {}   # how often each sound was asked for, for tests
var _fading: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	silent = DisplayServer.get_name() == "headless"
	for bus: String in ["Music", "Sfx", "Voice"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		_players.append(_player("Sfx"))
	for i in 2:
		_music.append(_player("Music"))
	_voice = _player("Voice")
	_voice.finished.connect(_voice_done)
	volumes()


func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func volumes() -> void:
	for b: Array in [["Music", "music", 0.42], ["Sfx", "sfx", 0.8], ["Voice", "voice", 1.0]]:
		var v := float(Save.settings[b[1]]) * float(b[2])
		var i := AudioServer.get_bus_index(b[0])
		AudioServer.set_bus_mute(i, v <= 0.001)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))


func _get_stream(path: String) -> AudioStream:
	if not _cache.has(path):
		if not ResourceLoader.exists(path):
			push_warning("No sound: " + path)
			_cache[path] = null
		else:
			_cache[path] = load(path)
	return _cache[path]


func play(id: String, pitch := 1.0, gain := 1.0) -> void:
	if deaf: return
	asked[id] = int(asked.get(id, 0)) + 1
	if silent:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -1000)) < 30:
		return
	_last[id] = now
	if id == "clunk":
		id = "clunk%d" % randi_range(1, 3)
	var s := _get_stream("res://audio/sfx/%s.ogg" % id)
	if s == null:
		return
	var best := _players[0]
	for p in _players:
		if not p.playing:
			best = p
			break
		if p.get_playback_position() > best.get_playback_position():
			best = p
	_fading.erase(best)
	best.stream = s
	best.pitch_scale = clampf(pitch, 0.2, 4.0)
	best.volume_db = linear_to_db(gain * float(LOUDER.get(id, 1.0)))
	best.play()


## Steps of the major scale from C: 0 is the C above the middle one, 7 the next.
func note(step: int, instrument := "box", gain := 0.8) -> void:
	var oct := floori(step / 7.0)
	var semi: int = [0, 2, 4, 5, 7, 9, 11][step - oct * 7] + 12 * oct + 3
	_last.erase("note_" + instrument)
	play("note_" + instrument, pow(2.0, semi / 12.0), gain)


## What still rings from before dies away: for leaving a place. The press of the button itself may finish.
func settle() -> void:
	for p in _players:
		var new_one := p.playing and p.get_playback_position() < 0.15 and p.stream.get_length() < 1.0
		if p.playing and not new_one and not p in _fading: _fading.append(p)


## A sound that goes on for as long as it is asked for. Level 0 stops it.
func hold(id: String, level: float, pitch := 1.0) -> void:
	if deaf: level = 0.0
	if silent:
		return
	if not _loop.has(id):
		if level <= 0.0:
			return
		var p := _player("Sfx")
		p.stream = _get_stream("res://audio/sfx/%s.ogg" % id)
		p.finished.connect(func() -> void:
			if p.volume_db > -50: p.play())
		_loop[id] = p
	var q := _loop[id]
	q.volume_db = linear_to_db(maxf(level, 0.001))
	q.pitch_scale = pitch
	if level > 0.0 and not q.playing:
		q.play()
	elif level <= 0.0 and q.playing:
		q.stop()


func quiet_loops() -> void:
	for id in _loop:
		hold(id, 0.0)


func music(id: String) -> void:
	if id == _tune:
		return
	_tune = id
	_on = 1 - _on
	if silent:
		return
	if id != "":
		var s := _get_stream("res://audio/music/%s.ogg" % id)
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
		_music[_on].stream = s
		_music[_on].volume_db = -50.0
		_music[_on].play()


## Says a recorded line; `now` stops whatever is being said.
func say(id: String, now := true) -> void:
	if deaf: return
	asked[id] = int(asked.get(id, 0)) + 1
	if now:
		hush()
	_queue.append(id)
	if speaking == "":
		_next()


func hush() -> void:
	_queue.clear()
	speaking = ""
	_voice.stop()


func length(id: String) -> float:
	var s := _get_stream(Lines.path(id))
	return s.get_length() if s else 1.5


func _next() -> void:
	if _queue.is_empty():
		return
	var id: String = _queue.pop_front()
	var path := Lines.path(id)
	if silent or path == "" or float(Save.settings.voice) <= 0.0:
		speaking = ""
		said.emit.call_deferred(id)
		_next()
		return
	speaking = id
	_voice.stream = _get_stream(path)
	_voice.play()


func _voice_done() -> void:
	var id := speaking
	speaking = ""
	said.emit(id)
	_next()


func _process(dt: float) -> void:
	for p: AudioStreamPlayer in _fading.duplicate():
		p.volume_db -= dt * 110.0
		if p.volume_db < -36.0 or not p.playing:
			p.stop()
			_fading.erase(p)
	_hush = move_toward(_hush, 0.32 if speaking != "" else 1.0, dt * 2.0)
	for i in 2:
		var p := _music[i]
		if not p.playing:
			continue
		var goal := _hush if i == _on and _tune != "" else 0.0
		var v := move_toward(db_to_linear(p.volume_db), goal, dt * 0.9)
		p.volume_db = linear_to_db(maxf(v, 0.0001))
		if goal == 0.0 and v <= 0.001:
			p.stop()
