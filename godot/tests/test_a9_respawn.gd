extends "res://tests/a9_base.gd"
## A9 R7 Respawn, checkpoint fork only (CHANGE-BRIEF.md §4.3, §4.5), real input:
## (a) splat with the checkpoint on reactive P1 while fork 1 telegraphs: held raised at once (Telegraph
##     dropped), then Idle with a fresh 48-tick cooldown when control returns;
## (b) the same with fork 1 mid-Stab: the Stab finishes (and the Retract), then it holds;
## (c) a second reactive fork (fork 2, not the checkpoint fork) mid-Telegraph at the splat: its Stab still
##     starts on Telegraph tick 72, and no non-checkpoint fork tracks or aims during SPLAT and REFORM.
## Run: scripts/run-test.sh test_a9_respawn.gd 60

func run() -> void:
	suite = "A9 RESPAWN"
	# ---- (a) walk off P1's right rim into the sauce while fork 1 telegraphs
	await start_level2("a-telegraph")
	await skip_intro()
	var sa := await walk_off_p1_into_sauce()
	var ra: int = await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 200)
	await tick(T.AI_COOLDOWN_TICKS + 8)
	_pre("a", sa, Fork.AiState.TELEGRAPH)
	var f := fr(sa, 1)
	check("R7a-held-raised-at-once", bool(f.held) and int(f.ai) == Fork.AiState.IDLE and int(f.phase) == Fork.Phase.SAFE and float(f.warning) == 0.0,
		"splat tick %d (after the session's hold): %s held=%s phase=%s warning=%.3f" % [sa, S[f.ai], f.held, Fork.Phase.keys()[f.phase], f.warning])
	_held_until_control("a", sa, ra)
	_fresh_cooldown("a", ra)
	_no_tracking_in_splat_reform("a", sa, ra, 1)

	# ---- (b) stand on P1 and be struck: fork 1 is mid-Stab at the splat
	await start_level2("b-stab")
	await skip_intro()
	await hop_to_p1_left_side()
	var sb: int = await wait_until(func() -> bool: return game.state == Game.State.SPLAT, 200)
	var rb: int = await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 200)
	await tick(T.AI_COOLDOWN_TICKS + 8)
	_pre("b", sb, Fork.AiState.STAB)
	var s0: int = entries(1, Fork.AiState.STAB)[0]
	var r0 := s0 + run_length(1, s0, Fork.AiState.STAB)
	var h0 := r0 + run_length(1, r0, Fork.AiState.RETRACT)
	check("R7b-stab-finishes-then-retract-then-hold", bool(fr(sb, 1).pending) and r0 - s0 == 25 and h0 - r0 == 17 and bool(fr(h0, 1).held) and h0 < rb,
		"Stab %d..%d (%d ticks), Retract %d..%d (%d ticks), held from %d, control returns %d; hold pending at the splat: %s" % [
		s0, r0 - 1, r0 - s0, r0, h0 - 1, h0 - r0, h0, rb, fr(sb, 1).pending])
	_held_until_control("b", h0, rb)
	_fresh_cooldown("b", rb)
	_no_tracking_in_splat_reform("b", sb, rb, 1)

	# ---- (c) bait fork 2 from P1, then fall into the sauce: checkpoint P1, fork 2 mid-Telegraph
	await start_level2("c-other-fork")
	await skip_intro()
	var sc := await bait_p2_into_sauce()
	var rc: int = await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 200)
	await tick(10)
	var f2 := fr(sc, 2)
	var reached: bool = sc > 0 and rows[sc].checkpoint == 1 and int(f2.get("ai", -1)) == Fork.AiState.TELEGRAPH
	check("R7c-route-reached-fork2-mid-telegraph-at-splat", reached,
		"splat tick %d cause %s checkpoint plate %d; fork 2 %s tick %d" % [sc, game.splat_cause, int(rows.get(sc, {}).get("checkpoint", -1)),
		S[maxi(int(f2.get("ai", -1)), 0)], int(f2.get("n", -1))])
	if reached:
		var tel: int = sc - int(f2.n)
		var st := entries(2, Fork.AiState.STAB, tel)
		check("R7c-fork2-stab-on-telegraph-tick-72", not st.is_empty() and st[0] == tel + T.AI_TELEGRAPH_TICKS and rows[st[0]].state != Game.State.PLAYING,
			"fork 2 Telegraph from %d; Stab at %s (want %d), session then %s" % [tel, st, tel + 72, Game.State.keys()[rows[st[0]].state] if not st.is_empty() else "-"])
		var never_held := true
		for t in range(sc, rc + 1):
			never_held = never_held and not bool(fr(t, 2).held) and not bool(fr(t, 2).pending)
		check("R7c-fork2-not-held", never_held, "fork 2 neither held nor hold-pending from the splat %d to control return %d" % [sc, rc])
		var f1 := fr(sc, 1)
		check("R7c-checkpoint-fork1-held-or-finishing", bool(f1.held) or bool(f1.pending),
			"fork 1 at the splat: %s held=%s pending=%s" % [S[f1.ai], f1.held, f1.pending])
		_no_tracking_in_splat_reform("c", sc, rc, 1)

func _pre(label: String, s: int, want: int) -> void:
	check("R7%s-splat-with-checkpoint-on-reactive-p1" % label, s > 0 and rows[s].checkpoint == 1 and ai_at(s - 1, 1) == want,
		"splat tick %d cause %s checkpoint plate %d; fork 1 on the tick before: %s" % [s, game.splat_cause, int(rows.get(s, {}).get("checkpoint", -1)), S[maxi(ai_at(s - 1, 1), 0)]])

func _held_until_control(label: String, from: int, ret: int) -> void:
	var ok := true
	var shadows := 0
	for t in range(from, ret):
		var f := fr(t, 1)
		ok = ok and bool(f.held) and int(f.ai) == Fork.AiState.IDLE and int(f.phase) == Fork.Phase.SAFE
	for e in events:
		if e.fork == 1 and e.tick > from and e.tick < ret:
			shadows += 1
	check("R7%s-held-raised-until-control-returns" % label, ok and shadows == 0, "fork 1 held, Idle, raised on ticks %d..%d; events in that span %d" % [from, ret - 1, shadows])

func _fresh_cooldown(label: String, ret: int) -> void:
	var f := fr(ret, 1)
	check("R7%s-control-returns-idle-fresh-cooldown" % label, int(f.ai) == Fork.AiState.IDLE and not bool(f.held) and int(f.n) == 0 and int(f.cool) == T.AI_COOLDOWN_TICKS - 1,
		"first PLAYING tick %d: %s n=%d held=%s cooldown_left=%d (cooldown tick 0 of 48)" % [ret, S[f.ai], f.n, f.held, f.cool])
	# The jelly re-forms at P1's centre (in the strike band): Track exactly when the cooldown ends.
	var tr := ret + T.AI_COOLDOWN_TICKS
	check("R7%s-cooldown-is-48-ticks-after-return" % label, run_length(1, ret, Fork.AiState.IDLE) == T.AI_COOLDOWN_TICKS and ai_at(tr, 1) == Fork.AiState.TRACK,
		"Idle %d ticks from %d with the jelly at dx %.1f; tick %d: %s" % [run_length(1, ret, Fork.AiState.IDLE), ret, float(fr(ret, 1).dx), tr, S[maxi(ai_at(tr, 1), 0)]])

func _no_tracking_in_splat_reform(label: String, s: int, ret: int, checkpoint_fork: int) -> void:
	## From the tick after the splat (the first tick a fork reads the jelly as absent) to the last REFORM tick.
	var bad: Array = []
	var in_detect := 0
	for t in range(s + 1, ret):
		for i in [1, 2, 3, 4]:
			if i == checkpoint_fork:
				continue
			var f := fr(t, i)
			if int(f.ai) == Fork.AiState.TRACK or (int(f.ai) == Fork.AiState.TELEGRAPH and int(f.n) == 0) or int(f.aim) > 0:
				bad.append("t=%d fork %d %s/%d aim %d" % [t, i, S[f.ai], f.n, f.aim])
			if float(f.dx) <= T.AI_DETECT_PX and int(f.ai) == Fork.AiState.IDLE:
				in_detect += 1
	check("R7%s-no-tracking-or-aiming-in-splat-and-reform" % label, bad.is_empty(),
		"non-checkpoint forks over ticks %d..%d: Track / new Telegraph / aim>0 %s; Idle fork-ticks with the jelly inside 220 px: %d" % [s + 1, ret - 1, bad.slice(0, 3), in_detect])
