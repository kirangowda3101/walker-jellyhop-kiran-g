extends "res://tests/a9_base.gd"
## A9 R1 Detection (CHANGE-BRIEF.md §4.3): Idle -> Track on the first tick the jelly is present, dx <= 220
## and the cooldown is over; Track -> Idle on the first tick dx > 220 or the jelly isn't present.
## Position crossings are asserted on the crossing tick itself (the fork runs after the player in the same
## tick), so a fork reading the previous tick's position fails. Presence comes from the session state the
## fork reads at the start of its tick (the session sets SPLAT later in that tick, session.gd order), so a
## presence change is seen on the next tick: within 1 tick.
## Control: the same checker on the real state trace shifted one tick late must fail.
## Run: scripts/run-test.sh test_a9_detection.gd 60

func run() -> void:
	suite = "A9 DETECTION"
	# ---- run 1: on the table between P0 and P1, cross x = center(1) - 220 back and forth (fork 1)
	await start_level2("table")
	await skip_intro()
	var c1 := center(1)
	for rep in range(2):
		hold(RIGHT)
		await wait_until(func() -> bool: return px() >= c1 - 210.0, 300)
		release(RIGHT)
		await tick(12)
		hold(LEFT)
		await wait_until(func() -> bool: return px() <= c1 - 224.0 or (on_floor() and absf(game.player.velocity.x) < 1.0 and px() < c1 - 220.0), 120)
		await tick(8)
		release(LEFT)
		await tick(6)
	var r1 := _check_trace(1, 0, "table")
	check("R1-table-idle-to-track-crossings-observed", r1.in_pos >= 2, "Idle->Track on a position crossing: %d (need >= 2)" % r1.in_pos)
	check("R1-table-track-to-idle-crossings-observed", r1.out_pos >= 2, "Track->Idle on a position crossing: %d (need >= 2)" % r1.out_pos)
	check("R1-table-every-transition-on-the-crossing-tick", r1.bad.is_empty() and r1.total > 0,
		"%d transition ticks checked, mismatches %s" % [r1.total, r1.bad])
	var late := _check_trace(1, 1, "table-late")
	check("R1-control-one-tick-late-trace-fails-checker", not late.bad.is_empty(),
		"checker on the state trace shifted one tick late: %d mismatches (must be > 0), first %s" % [late.bad.size(), late.bad.slice(0, 2)])

	# ---- run 2: walk off P1's right rim into the sauce; fork 2 tracks, then the jelly isn't present
	await start_level2("presence")
	await skip_intro()
	var splat := await walk_off_p1_into_sauce()
	await tick(4)
	check("R1-presence-route-splat-in-sauce", splat > 0 and game.splat_cause == "sauce", "splat tick %d cause %s" % [splat, game.splat_cause])
	check("R1-presence-fork2-tracking-at-splat", ai_at(splat, 2) == Fork.AiState.TRACK,
		"fork 2 on the splat tick: %s dx %.2f" % [S[maxi(ai_at(splat, 2), 0)], float(fr(splat, 2).get("dx", INF))])
	check("R1-presence-track-to-idle-within-1-tick", ai_at(splat + 1, 2) == Fork.AiState.IDLE,
		"splat (session SPLAT) on tick %d; fork 2 on tick %d: %s with dx %.2f <= 220 (the fork reads the session state at the start of its tick)" % [
		splat, splat + 1, S[maxi(ai_at(splat + 1, 2), 0)], float(fr(splat + 1, 2).get("dx", INF))])
	var r2 := _check_trace(2, 0, "presence")
	check("R1-presence-every-transition-matches-rule", r2.bad.is_empty() and r2.out_absent >= 1,
		"%d transition ticks checked, Track->Idle by absence %d, mismatches %s" % [r2.total, r2.out_absent, r2.bad])

func _check_trace(i: int, shift: int, label: String) -> Dictionary:
	## For every sampled tick t whose previous tick is Idle (cooldown over, not held) or Track, the rule gives
	## the state at t from the jelly's dx on tick t and the presence the fork reads (session state of t - 1).
	## shift = 1 checks the trace as a one-tick-late fork would produce it (state(t) := observed state(t - 1)).
	var ts: Array = rows.keys()
	ts.sort()
	var out := {"total": 0, "bad": [], "in_pos": 0, "out_pos": 0, "out_absent": 0}
	for t in ts:
		if not (rows.has(t - 1 - shift) and rows.has(t - shift) and rows.has(t - 1)):
			continue
		if rows[t - 1].state == Game.State.INTRO or rows[t].state == Game.State.INTRO:
			continue
		var prev := fr(t - 1 - shift, i)
		var cur := fr(t - shift, i)
		if prev.held or prev.pending:
			continue
		var present: bool = rows[t - 1].state == Game.State.PLAYING
		var dx: float = fr(t, i).dx
		var want := -1
		if prev.ai == Fork.AiState.IDLE and prev.cool == 0:
			want = Fork.AiState.TRACK if (present and dx <= T.AI_DETECT_PX) else Fork.AiState.IDLE
		elif prev.ai == Fork.AiState.TRACK:
			if not present or dx > T.AI_DETECT_PX:
				want = Fork.AiState.IDLE
			else:
				want = Fork.AiState.TELEGRAPH if cur.ai == Fork.AiState.TELEGRAPH else Fork.AiState.TRACK
		else:
			continue
		out.total += 1
		var got: int = cur.ai
		if got != want:
			out.bad.append("t=%d prev=%s got=%s want=%s dx=%.2f present=%s" % [t, S[prev.ai], S[got], S[want], dx, present])
		elif got != prev.ai:
			if got == Fork.AiState.TRACK:
				out.in_pos += 1
			elif got == Fork.AiState.IDLE and not present:
				out.out_absent += 1
			elif got == Fork.AiState.IDLE:
				out.out_pos += 1
			if shift == 0:
				print("CROSS %s fork=%d t=%d %s->%s dx(t)=%.3f dx(t-1)=%.3f present=%s" % [label, i, t, S[prev.ai], S[got], dx, float(fr(t - 1, i).dx), present])
	return out
