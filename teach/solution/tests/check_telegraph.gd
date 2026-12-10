extends "res://tests/check_base.gd"
## Exercise 2 check: Stab begins exactly 72 physics ticks after Telegraph starts, including when the jelly
## leaves and returns (CHANGE-BRIEF.md §5, Exercise 2). Identical in teach/starter and teach/solution.
## Run from the repository root:
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_telegraph.gd 60
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_telegraph.gd 60
## Run A (stays): the jelly walks to dx 120 and stands there; the provided detection starts the Telegraph.
## Run B (leaves and returns): the same until the Telegraph starts (tick T); on T+21 the jelly walks out to
##   dx 245 (outside the 220 px detection band from T+41), then back in to dx 120 by T+70.
## In both runs: Telegraph on ticks T..T+71, Stab on T+72.

const SCENE := "res://ex2_commit/ex2_commit.tscn"
const MSG_LEAVE := "Leaving range changed the attack time. Finish the committed countdown independently of detection."
const TELEGRAPH_TICKS := 72
const WINDOW := 170   # ticks watched after the Telegraph starts (a late Stab still shows up)

func run() -> void:
	title = "CHECK TELEGRAPH (Exercise 2)"
	# ---- run A: the jelly stays in the strike band
	await load_scene(SCENE)
	await tick(5)
	var s := now()
	key_at(s + 1, KEY_D, true)
	key_at(s + 46, KEY_D, false)
	await tick(60)
	var ta := first_state("TELEGRAPH", s, now() - 1)
	if not check("A-provided-detection-starts-telegraph", ta >= 0, "first Telegraph tick %s" % _rel(ta, s),
			"This is a problem in the provided code or the check, not in your code."):
		return
	await tick(ta + WINDOW - now() + 1)
	var a := _judge(ta)
	print("RUN A telegraph=s+%d stab=%s telegraph_ticks_before_stab=%d" % [ta - s, _rel(a.stab, ta, "T"), a.tel_run])
	check("A-stays-stab-on-telegraph-tick-72", a.ok,
		"Telegraph on T = s+%d for %d consecutive ticks; first Stab tick %s (expected T+72)" % [ta - s, a.tel_run, _rel(a.stab, ta, "T")],
		_message(a, ta))

	# ---- run B: the jelly leaves the detection band during the Telegraph and comes back
	await load_scene(SCENE)
	await tick(5)
	s = now()
	key_at(s + 1, KEY_D, true)
	key_at(s + 46, KEY_D, false)
	var tb := -1
	for i in range(80):
		await tick(1)
		if state_at(now() - 1) == "TELEGRAPH":
			tb = now() - 1
			break
	if not check("B-provided-detection-starts-telegraph", tb >= 0, "first Telegraph tick %s" % _rel(tb, s),
			"This is a problem in the provided code or the check, not in your code."):
		return
	key_at(tb + 21, KEY_A, true)    # dx 125 on T+21, 130 on T+22 ... 225 on T+41 ... 245 on T+45
	key_at(tb + 46, KEY_A, false)
	key_at(tb + 46, KEY_D, true)    # back: dx 240 on T+46 ... 120 on T+70
	key_at(tb + 71, KEY_D, false)
	await tick(tb + WINDOW - now() + 1)
	var out_of_range := 0
	for t in range(tb, tb + TELEGRAPH_TICKS):
		if dx_at(t) > 220.0:
			out_of_range += 1
	check("B-route-left-and-returned", out_of_range > 0 and dx_at(tb + 72) <= 125.0,
		"Telegraph ticks with the jelly outside 220 px: %d; dx on T+72: %.0f" % [out_of_range, dx_at(tb + 72)],
		"This is a problem in the check itself, not in your code.")
	var b := _judge(tb)
	print("RUN B telegraph=s+%d stab=%s telegraph_ticks_before_stab=%d" % [tb - s, _rel(b.stab, tb, "T"), b.tel_run])
	var msg_b := _message(b, tb)
	if a.ok and not b.ok:
		msg_b = MSG_LEAVE
	check("B-leaves-and-returns-stab-still-on-telegraph-tick-72", b.ok,
		"Telegraph on T = s+%d for %d consecutive ticks; first Stab tick %s (expected T+72)" % [tb - s, b.tel_run, _rel(b.stab, tb, "T")],
		msg_b)

func _judge(tel: int) -> Dictionary:
	var run := 0
	while state_at(tel + run) == "TELEGRAPH":
		run += 1
	var stab := first_state("STAB", tel, tel + WINDOW)
	return {"stab": stab, "tel_run": run, "ok": run == TELEGRAPH_TICKS and stab == tel + TELEGRAPH_TICKS}

func _message(r: Dictionary, tel: int) -> String:
	if r.stab < 0:
		return "Stab never started. Count the Telegraph ticks and switch to Stab when 72 have passed (Telegraph ticks 0 to 71, Stab on tick 72)."
	if r.tel_run != TELEGRAPH_TICKS and r.stab != tel + r.tel_run:
		return "The Telegraph was interrupted after %d ticks. Once it starts, it must run for 72 ticks, then switch to Stab." % r.tel_run
	return "Stab started %d ticks after the Telegraph started; it must start exactly 72 ticks after (Telegraph ticks 0 to 71, Stab on tick 72)." % (r.stab - tel)

func _rel(t: int, base: int, name: String = "s") -> String:
	return "none" if t < 0 else "%s+%d" % [name, t - base]
