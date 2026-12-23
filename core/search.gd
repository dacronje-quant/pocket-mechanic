class_name Search
extends RefCounted
## Finds the way to a goal, for the hints of puzzles made of moves.
## moves(state) gives [[move, next state], ...]; key(state) names a state; goal(state) says
## whether it is done. guess(state), if given, says roughly how far there is to go.
## Returns the moves, or an empty list when it gave up after `limit` states.

static func path(start: Variant, moves: Callable, key: Callable, goal: Callable, guess := Callable(), limit := 9000) -> Array:
	var states := [start]
	var from := PackedInt32Array([-1])
	var by := [null]
	var far := PackedInt32Array([0])
	var seen := {key.call(start): true}
	var bins: Array = [[0]]
	var low := 0
	var looked := 0
	while low < bins.size():
		var bin: Array = bins[low]
		if bin.is_empty():
			low += 1
			continue
		var i: int = bin.pop_back() if guess.is_valid() else bin.pop_front()
		looked += 1
		if goal.call(states[i]):
			var out := []
			while from[i] >= 0:
				out.push_front(by[i])
				i = from[i]
			return out
		if looked > limit:
			return []
		for m: Array in moves.call(states[i]):
			var k: Variant = key.call(m[1])
			if seen.has(k):
				continue
			seen[k] = true
			states.append(m[1])
			from.append(i)
			by.append(m[0])
			far.append(far[i] + 1)
			var f: int = far[i] + 1
			if guess.is_valid():
				f += int(guess.call(m[1])) * 4
			while bins.size() <= f:
				bins.append([])
			(bins[f] as Array).append(states.size() - 1)
			low = mini(low, f)
	return []
