extends "res://tests/a9_base.gd"
## A9 R4 Strike (CHANGE-BRIEF.md §4.3): Stab lasts exactly 25 ticks, down for ticks(STRIKE_DOWN) = 7 and
## hold for ticks(STRIKE_HOLD) = 18; then Retract lasts ticks(STRIKE_UP) = 17; then Idle.
## Run A: the jelly hops back to P0 after the Telegraph starts (a full attack with nobody under it).
## Run B: the jelly stays and is struck (the attack still runs its full length; checkpoint fork, R7).
## Run: scripts/run-test.sh test_a9_strike.gd 60

func run() -> void:
	suite = "A9 STRIKE"
	check("R4-constants-reused", T.ticks(T.STRIKE_DOWN) == 7 and T.ticks(T.STRIKE_HOLD) == 18 and T.ticks(T.STRIKE_UP) == 17,
		"ticks(STRIKE_DOWN)=%d ticks(STRIKE_HOLD)=%d ticks(STRIKE_UP)=%d" % [T.ticks(T.STRIKE_DOWN), T.ticks(T.STRIKE_HOLD), T.ticks(T.STRIKE_UP)])
	await start_level2("away")
	await skip_intro()
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	await hop_left_to(0)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.IDLE, 200)
	await tick(3)
	_assert_strike("A-away", false)

	await start_level2("struck")
	await skip_intro()
	await hop_to_p1_left_side()
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 200)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.IDLE, 60)
	await tick(3)
	var splat := first_tick(0, last_tick(), func(r: Dictionary) -> bool: return r.state == Game.State.SPLAT)
	check("R4-B-struck-jelly-splat-by-fork-during-stab", splat > 0 and game.splat_cause == "fork" and ai_at(splat, 1) == Fork.AiState.STAB,
		"splat tick %d cause %s; fork 1 %s tick %d" % [splat, game.splat_cause, S[maxi(ai_at(splat, 1), 0)], int(fr(splat, 1).get("n", -1))])
	_assert_strike("B-struck", true)

func _assert_strike(label: String, struck: bool) -> void:
	var stabs := entries(1, Fork.AiState.STAB)
	if not check("R4-%s-one-stab" % label, stabs.size() == 1, "Stab starts %s" % [stabs]):
		return
	var s0: int = stabs[0]
	var down := 0
	var hold := 0
	var phases_ok := true
	for k in range(25):
		var f := fr(s0 + k, 1)
		var want_phase := Fork.Phase.DOWN if k < 7 else Fork.Phase.HOLD
		phases_ok = phases_ok and int(f.ai) == Fork.AiState.STAB and int(f.n) == k and int(f.phase) == want_phase
		if int(f.phase) == Fork.Phase.DOWN:
			down += 1
		elif int(f.phase) == Fork.Phase.HOLD:
			hold += 1
	var stab_len := run_length(1, s0, Fork.AiState.STAB)
	var r0 := s0 + stab_len
	var retract_len := run_length(1, r0, Fork.AiState.RETRACT)
	var up_ok := true
	for k in range(retract_len):
		up_ok = up_ok and int(fr(r0 + k, 1).phase) == Fork.Phase.UP and int(fr(r0 + k, 1).n) == k
	var after := r0 + retract_len
	print("STRIKE %s stab=%d down=%d hold=%d stab_len=%d retract=%d retract_len=%d idle=%d idle_held=%s cool=%d" % [label, s0, down, hold,
		stab_len, r0, retract_len, after, fr(after, 1).get("held"), int(fr(after, 1).get("cool", -1))])
	check("R4-%s-down-7-ticks" % label, down == 7, "DOWN ticks %d" % down)
	check("R4-%s-hold-18-ticks" % label, hold == 18, "HOLD ticks %d" % hold)
	check("R4-%s-stab-25-ticks-with-phases" % label, stab_len == 25 and phases_ok, "Stab %d ticks from %d; per-tick n and phase as DOWN 0-6, HOLD 7-24: %s" % [stab_len, s0, phases_ok])
	check("R4-%s-retract-17-ticks" % label, retract_len == 17 and up_ok, "Retract %d ticks from %d, phase UP throughout: %s" % [retract_len, r0, up_ok])
	check("R4-%s-then-idle" % label, ai_at(after, 1) == Fork.AiState.IDLE,
		"tick %d: %s held=%s (struck: the checkpoint fork then holds, R7)" % [after, S[maxi(ai_at(after, 1), 0)], fr(after, 1).get("held")])
	if struck:
		check("R4-%s-hold-after-attack" % label, bool(fr(after, 1).held), "held after the attack: %s" % fr(after, 1).held)
	else:
		check("R4-%s-cooldown-after-attack" % label, not bool(fr(after, 1).held) and int(fr(after, 1).cool) == T.AI_COOLDOWN_TICKS - 1,
			"Idle cooldown_left on the entry tick %d (cooldown tick 0 of 48)" % int(fr(after, 1).cool))
