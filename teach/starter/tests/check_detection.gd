extends "res://tests/check_base.gd"
## Exercise 1 check: detection boundaries, Telegraph after six qualifying ticks, and the counter reset when
## the jelly leaves the strike band (CHANGE-BRIEF.md §5, Exercise 1). Identical in teach/starter and teach/solution.
## Run from the repository root:
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_detection.gd 60
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_detection.gd 60
## Route: the jelly starts 345 px left of the fork and moves exactly 5 px per tick while a key is held.
##   s+25      dx 220: the first tick inside the detection band (Track expected here)
##   s+28      dx 225: the first tick outside it again (Idle expected here)
##   s+41      dx 220: inside again (Track)
##   s+60..64  dx 125: visit 1 to the strike band, 5 ticks, then one step out (dx 130)
##   s+70..74  dx 125: visit 2, 5 ticks, then one step out
##   s+80..    dx 125: visit 3, stays; the 6th consecutive strike-band tick is s+85 (Telegraph expected here)

const SCENE := "res://ex1_detect/ex1_detect.tscn"
const MSG_INTERRUPTED := "Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band."

func run() -> void:
	title = "CHECK DETECTION (Exercise 1)"
	await load_scene(SCENE)
	await tick(5)
	var s := now()
	key_at(s + 1, KEY_D, true)
	key_at(s + 27, KEY_D, false)
	key_at(s + 27, KEY_A, true)
	key_at(s + 30, KEY_A, false)
	key_at(s + 40, KEY_D, true)
	key_at(s + 61, KEY_D, false)
	key_at(s + 65, KEY_A, true)
	key_at(s + 66, KEY_A, false)
	key_at(s + 70, KEY_D, true)
	key_at(s + 71, KEY_D, false)
	key_at(s + 75, KEY_A, true)
	key_at(s + 76, KEY_A, false)
	key_at(s + 80, KEY_D, true)
	key_at(s + 81, KEY_D, false)
	await tick(110)

	var route_ok := dx_at(s + 25) == 220.0 and dx_at(s + 28) == 225.0 and dx_at(s + 41) == 220.0 and dx_at(s + 60) == 125.0 \
		and dx_at(s + 65) == 130.0 and dx_at(s + 70) == 125.0 and dx_at(s + 75) == 130.0 and dx_at(s + 85) == 125.0
	check("route-ran-as-planned", route_ok, "dx on s+25 %.0f, s+28 %.0f, s+41 %.0f, s+60 %.0f, s+65 %.0f, s+70 %.0f, s+75 %.0f, s+85 %.0f" % [
		dx_at(s + 25), dx_at(s + 28), dx_at(s + 41), dx_at(s + 60), dx_at(s + 65), dx_at(s + 70), dx_at(s + 75), dx_at(s + 85)],
		"This is a problem in the check itself, not in your code.")

	check("idle-while-farther-than-220", all_state("IDLE", s, s + 24),
		"ticks s..s+24 (dx 345 down to 225): %s" % _states(s, s + 24),
		"The fork left Idle while the jelly was farther than 220 px. Switch Idle -> Track only when dx <= 220.")

	check("track-on-first-tick-within-220", state_at(s + 25) == "TRACK",
		"tick s+25, dx %.0f: %s" % [dx_at(s + 25), state_at(s + 25)],
		"The fork did not start tracking on the first tick the jelly was within 220 px (dx = 220). Switch Idle -> Track when dx <= 220 (<=, not <).")

	check("idle-on-first-tick-beyond-220", state_at(s + 27) == "TRACK" and state_at(s + 28) == "IDLE",
		"tick s+27, dx %.0f: %s; tick s+28, dx %.0f: %s" % [dx_at(s + 27), state_at(s + 27), dx_at(s + 28), state_at(s + 28)],
		"The fork did not go back to Idle on the first tick the jelly was farther than 220 px (dx = 225). Switch Track -> Idle when dx > 220.")

	var aims: Array = []
	for t in range(s + 60, s + 65):
		aims.append(int(rows.get(t, {}).get("aim", -1)))
	check("aim-counts-consecutive-strike-band-ticks", aims == [1, 2, 3, 4, 5] and all_state("TRACK", s + 60, s + 64),
		"visit 1 (dx 125 on ticks s+60..s+64): aim %s, states %s" % [aims, _states(s + 60, s + 64)],
		"aim did not count the consecutive ticks with dx <= 125 (expected 1, 2, 3, 4, 5). Add 1 on each tick the jelly is in the strike band (<=, not <).")

	var tg := first_state("TELEGRAPH", s, s + 110)
	var after_interruption := tg >= s + 65 and tg < s + 85
	check("no-telegraph-after-interrupted-contact", not after_interruption,
		"first Telegraph tick: %s; visits of 5 band ticks on s+60..64 and s+70..74, each followed by a step out; aim on s+65 (out): %d" % [
		_rel(tg, s), int(rows.get(s + 65, {}).get("aim", -1))],
		MSG_INTERRUPTED)

	var msg_six := "The fork never started Telegraph. Switch Track -> Telegraph on the 6th consecutive tick with dx <= 125."
	if tg >= 0 and tg < s + 85:
		msg_six = "Telegraph started on tick %s, before the jelly had 6 consecutive ticks in the strike band (expected s+85)." % _rel(tg, s)
	elif tg > s + 85:
		msg_six = "Telegraph started on tick %s, after the 6th consecutive strike-band tick (expected s+85)." % _rel(tg, s)
	check("telegraph-on-6th-consecutive-strike-band-tick", tg == s + 85,
		"visit 3 starts on s+80 and stays; first Telegraph tick %s (expected s+85)" % _rel(tg, s), msg_six)

func _states(from: int, to: int) -> String:
	var seen: Array = []
	for t in range(from, to + 1):
		if seen.is_empty() or seen.back() != state_at(t):
			seen.append(state_at(t))
	return "->".join(seen)

func _rel(t: int, s: int) -> String:
	return "none" if t < 0 else "s+%d" % (t - s)
