extends "res://tests/a9_base.gd"
## A9 R8 Freeze (CHANGE-BRIEF.md §4.3, §4.5): while paused, during the intro, or at the win, no reactive state
## or tick counter changes. Pause: a real Esc press mid-Telegraph; frozen, then resumes by exactly 1 tick.
## Win: a real-input route through the whole of Level 2 (hold D, hop at each plate's centre + 70 px).
## Run: scripts/run-test.sh test_a9_freeze.gd 60

func run() -> void:
	suite = "A9 FREEZE"
	# ---- intro: 90 ticks of the pan, then skip
	await start_level2("intro")
	await tick(90)
	var intro_ticks := 0
	var ts: Array = rows.keys()
	ts.sort()
	var first_key := _key(ts[0])
	var same := true
	for t in ts:
		if rows[t].state == Game.State.INTRO:
			intro_ticks += 1
			same = same and _key(t) == first_key
	check("R8-intro-frozen", intro_ticks >= 85 and same, "%d INTRO ticks, all four reactive forks unchanged: %s (%s)" % [intro_ticks, same, first_key])

	# ---- pause: Esc on Telegraph tick 20, 40 ticks paused, Esc again
	await skip_intro()
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH and fork(1).ticks_in_state() >= 19, 200)
	tap(KEY_ESCAPE)
	await wait_until(func() -> bool: return game.state == Game.State.PAUSED, 10)
	await tick(40)
	tap(KEY_ESCAPE)
	await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 10)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.STAB, 100)
	await tick(2)
	# The Esc event is handled when it is flushed at the end of a tick, after that tick's sample, so the
	# pause span is taken from the sampled rows: first PAUSED row, then the first PLAYING row after it.
	var p0 := first_tick(0, last_tick(), func(r: Dictionary) -> bool: return r.state == Game.State.PAUSED)
	var u0 := first_tick(p0, last_tick(), func(r: Dictionary) -> bool: return r.state == Game.State.PLAYING)
	var before := _key(p0 - 1)
	var frozen := true
	var paused := 0
	for t in range(p0, u0):
		paused += 1
		frozen = frozen and rows[t].state == Game.State.PAUSED and _key(t) == before
	check("R8-pause-frozen", paused >= 40 and frozen, "PAUSED ticks %d..%d (%d), every reactive fork's state, n, aim, cooldown and hold flags equal to tick %d: %s" % [p0, u0 - 1, paused, p0 - 1, frozen])
	var n_before: int = fr(p0 - 1, 1).n
	check("R8-pause-resume-by-exactly-1-tick", int(fr(u0, 1).n) == n_before + 1 and ai_at(u0, 1) == Fork.AiState.TELEGRAPH,
		"Telegraph tick %d before the pause, %d on the first PLAYING tick %d after it" % [n_before, int(fr(u0, 1).n), u0])
	var tel: int = entries(1, Fork.AiState.TELEGRAPH)[0]
	var stab: int = entries(1, Fork.AiState.STAB)[0]
	var playing_ticks := 0
	for t in range(tel, stab):
		if ai_at(t, 1) == Fork.AiState.TELEGRAPH and rows[t].state == Game.State.PLAYING:
			playing_ticks += 1
	check("R8-pause-telegraph-still-72-playing-ticks", stab - tel == T.AI_TELEGRAPH_TICKS + paused and playing_ticks == T.AI_TELEGRAPH_TICKS,
		"Telegraph %d -> Stab %d: %d ticks = 72 + %d paused; Telegraph ticks while PLAYING %d" % [tel, stab, stab - tel, paused, playing_ticks])

	# ---- win: the whole level, then 120 ticks on the win screen
	await start_level2("win")
	quiet = true
	await skip_intro()
	var w0 := await win_route()
	await tick(120)
	var won := check("R8-win-route-reaches-the-dome", w0 > 0 and rows[w0].state == Game.State.WON,
		"first non-PLAYING tick %d: %s (cause %s)" % [w0, Game.State.keys()[rows[w0].state] if rows.has(w0) else "-", game.splat_cause])
	if won:
		var k0 := _key(w0)
		var wf := true
		var wt := 0
		for t in range(w0, last_tick() + 1):
			wt += 1
			wf = wf and rows[t].state == Game.State.WON and _key(t) == k0
		check("R8-win-frozen", wt >= 120 and wf, "WON ticks %d..%d (%d, prompt shown %s), every reactive fork unchanged: %s (%s)" % [w0, last_tick(), wt, game.prompt_shown, wf, k0])

func _key(t: int) -> String:
	var parts: Array[String] = []
	for i in [1, 2, 3, 4]:
		var f := fr(t, i)
		parts.append("%d:%s/%d/a%d/c%d/%s/%s" % [i, S[int(f.ai)], f.n, f.aim, f.cool, f.held, f.pending])
	return " ".join(parts)
