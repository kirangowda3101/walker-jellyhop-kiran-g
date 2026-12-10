extends "res://tests/a9_base.gd"
## A9 R3 Committed telegraph (CHANGE-BRIEF.md §4.3): Telegraph lasts exactly 72 ticks, then Stab, whether
## the jelly stays, leaves, comes back, or splats somewhere else (§7 failure 1: leaving at Telegraph tick 30).
## Run: scripts/run-test.sh test_a9_commit.gd 60

const LEAVE_WAIT := 16   # walk left from P1 on Telegraph tick 16: first tick out of the band is tick 30 (route probe)

func run() -> void:
	suite = "A9 COMMIT"
	# ---- A: the jelly stays on P1 (it is struck)
	await start_level2("stays")
	await skip_intro()
	await hop_to_p1_left_side()
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.STAB, 120)
	await tick(2)
	_assert_committed("A-stays", 1, func(t: int, tel: int) -> bool:
		for k in range(T.AI_TELEGRAPH_TICKS):
			if not in_band(tel + k, 1, T.AI_STRIKE_PX):
				return false
		return true, "the jelly was in the strike band on every Telegraph tick")

	# ---- B: the jelly leaves at Telegraph tick 30 and stays away (walks to P0's side on the table)
	await start_level2("leaves")
	await skip_intro()
	await hop_to_p1_left_side()
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH and fork(1).ticks_in_state() >= LEAVE_WAIT, 200)
	hold(LEFT)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.STAB, 120)
	release(LEFT)
	await tick(2)
	_assert_committed("B-leaves", 1, func(t: int, tel: int) -> bool:
		return _first_out(tel) - tel == 30 and _back_in(tel, _first_out(tel)) < 0,
		"first tick out of the strike band is Telegraph tick 30 and the jelly does not come back")
	var tel_b: int = entries(1, Fork.AiState.TELEGRAPH)[0]
	check("R3-B-leaves-jelly-outside-detection-at-stab", not in_band(tel_b + 72, 1, T.AI_DETECT_PX),
		"dx at the Stab start %.1f > 220" % float(fr(tel_b + 72, 1).get("dx", 0.0)))

	# ---- C: the jelly leaves at Telegraph tick 30, then comes back onto P1 before tick 72 (it is struck)
	await start_level2("returns")
	await skip_intro()
	await hop_to_p1_left_side()
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH and fork(1).ticks_in_state() >= LEAVE_WAIT, 200)
	hold(LEFT)
	await wait_until(func() -> bool: return px() <= center(1) - 165.0, 60)
	release(LEFT)
	hold(RIGHT)
	tap(JUMP)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.STAB, 120)
	release(RIGHT)
	await tick(2)
	_assert_committed("C-returns", 1, func(t: int, tel: int) -> bool:
		var out := _first_out(tel)
		var back := _back_in(tel, out)
		return out - tel == 30 and back > out and back < tel + 72 and in_band(tel + 72, 1, T.AI_STRIKE_PX),
		"out of the band on Telegraph tick 30, back in before tick 72, in the band at the Stab start")

	# ---- D: the jelly splats somewhere else (sauce; checkpoint P1) while fork 2 telegraphs
	await start_level2("splat-elsewhere")
	await skip_intro()
	var splat := await bait_p2_into_sauce()
	await wait_until(func() -> bool: return fork(2).ai_state() == Fork.AiState.STAB, 120)
	await tick(2)
	check("D-splat-during-fork2-telegraph", splat > 0 and ai_at(splat, 2) == Fork.AiState.TELEGRAPH and rows[splat].checkpoint == 1,
		"splat tick %d cause %s; fork 2 %s tick %d; checkpoint plate %d" % [splat, game.splat_cause,
		S[maxi(ai_at(splat, 2), 0)], int(fr(splat, 2).get("n", -1)), int(rows.get(splat, {}).get("checkpoint", -1))])
	_assert_committed("D-splat-elsewhere", 2, func(t: int, tel: int) -> bool:
		return rows[tel + 72].state != Game.State.PLAYING, "the session is in SPLAT or REFORM at the Stab start")

func _first_out(tel: int, i: int = 1) -> int:
	for k in range(T.AI_TELEGRAPH_TICKS):
		if not in_band(tel + k, i, T.AI_STRIKE_PX):
			return tel + k
	return -1

func _back_in(tel: int, out: int, i: int = 1) -> int:
	if out < 0:
		return -1
	for t in range(out, tel + T.AI_TELEGRAPH_TICKS):
		if in_band(t, i, T.AI_STRIKE_PX):
			return t
	return -1

func _assert_committed(label: String, i: int, scenario: Callable, scenario_text: String) -> void:
	var tels := entries(i, Fork.AiState.TELEGRAPH)
	var stabs := entries(i, Fork.AiState.STAB)
	if not check("R3-%s-one-telegraph-and-stab" % label, tels.size() == 1 and stabs.size() == 1, "fork %d Telegraph starts %s, Stab starts %s" % [i, tels, stabs]):
		return
	var tel: int = tels[0]
	var ok_n := true
	for k in range(T.AI_TELEGRAPH_TICKS):
		ok_n = ok_n and ai_at(tel + k, i) == Fork.AiState.TELEGRAPH and int(fr(tel + k, i).n) == k
	check("R3-%s-telegraph-ticks-0-to-71-consecutive" % label, ok_n and run_length(i, tel, Fork.AiState.TELEGRAPH) == T.AI_TELEGRAPH_TICKS,
		"Telegraph from %d, %d consecutive ticks (want 72)" % [tel, run_length(i, tel, Fork.AiState.TELEGRAPH)])
	check("R3-%s-stab-starts-exactly-72-ticks-after-telegraph" % label, stabs[0] - tel == T.AI_TELEGRAPH_TICKS,
		"Telegraph %d, Stab %d, difference %d" % [tel, stabs[0], stabs[0] - tel])
	var out := _first_out(tel, i)
	var back := _back_in(tel, out, i)
	print("SCENARIO %s fork=%d telegraph=%d first_out=%s back_in=%s stab=%d state_at_stab=%s" % [label, i, tel,
		str(out - tel) if out >= 0 else "none", str(back - tel) if back >= 0 else "none", stabs[0], Game.State.keys()[rows[stabs[0]].state]])
	check("R3-%s-scenario" % label, scenario.call(0, tel), scenario_text)
