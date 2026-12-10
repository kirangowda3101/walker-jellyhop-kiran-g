extends "res://tests/a9_base.gd"
## A9 R2 Aim (CHANGE-BRIEF.md §4.3, Revision 1: strike band 125 px; the Idle -> Track tick counts when the
## jelly is already in the band): Track -> Telegraph once the jelly is present with dx <= 125 for 6
## consecutive ticks; leaving the strike band resets the count.
## Route: on the table between P0 and P1 the jelly presses against P1's side (x 485.48, dx 124.51, in the
## band) and steps back out (dx > 125): two visits of 5 band ticks, then one visit held until Telegraph.
## Control: a checker that counts band ticks across visits must disagree with the real trace.
## Run: scripts/run-test.sh test_a9_aim.gd 60

func run() -> void:
	suite = "A9 AIM"
	await start_level2("wall")
	await skip_intro()
	for visit in range(2):
		hold(RIGHT)
		# Reversal sent when the sampled consecutive count reads 4: the jelly is still in the band on the next
		# tick (5) and out on the one after (the key is read one tick after it is sent).
		await wait_until(func() -> bool: return _streak(now() - 1) >= 4, 300)
		release(RIGHT)
		hold(LEFT)
		await wait_until(func() -> bool: return not in_band(now() - 1, 1, T.AI_STRIKE_PX), 10)
		await tick(6)
		release(LEFT)
	hold(RIGHT)
	var tg: int = await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 300)
	release(RIGHT)
	hold(LEFT)
	await tick(30)
	release(LEFT)

	var visits := _visits(1)
	print("VISITS fork=1 %s" % [visits])
	var fives := 0
	for v in visits:
		if v.len == 5 and v.end_state == Fork.AiState.TRACK:
			fives += 1
	check("R2-two-interrupted-visits-of-5-band-ticks", fives >= 2,
		"visits of exactly 5 consecutive band ticks that ended in Track (no Telegraph): %d" % fives)
	var real := _model(1, false)
	check("R2-aim-count-matches-consecutive-band-ticks", real.bad.is_empty() and real.track_ticks > 0,
		"%d Track ticks checked; mismatches %s" % [real.track_ticks, real.bad.slice(0, 4)])
	check("R2-telegraph-on-the-6th-consecutive-band-tick", tg > 0 and real.predicted_telegraph == tg and _streak(tg) == T.AI_AIM_TICKS,
		"observed Telegraph start %d; predicted from the trace %d; consecutive band ticks ending there %d" % [tg, real.predicted_telegraph, _streak(tg)])
	check("R2-no-telegraph-before-6-consecutive", entries(1, Fork.AiState.TELEGRAPH).size() == 1 and entries(1, Fork.AiState.TELEGRAPH)[0] == tg,
		"Telegraph starts %s" % [entries(1, Fork.AiState.TELEGRAPH)])
	var cum := _model(1, true)
	check("R2-control-cumulative-count-checker-fails", cum.predicted_telegraph != tg or not cum.bad.is_empty(),
		"a checker counting band ticks across visits predicts Telegraph at %d (observed %d), %d aim mismatches" % [cum.predicted_telegraph, tg, cum.bad.size()])

func _streak(t: int) -> int:
	## Consecutive PLAYING ticks ending at t with the jelly in fork 1's strike band.
	var k := 0
	while playing(t - k) and in_band(t - k, 1, T.AI_STRIKE_PX):
		k += 1
	return k

func _visits(i: int) -> Array:
	var out: Array = []
	var ts: Array = rows.keys()
	ts.sort()
	var start := -1
	for t in ts:
		var inb := playing(t) and in_band(t, i, T.AI_STRIKE_PX)
		if inb and start < 0:
			start = t
		if start >= 0 and (not inb or ai_at(t, i) == Fork.AiState.TELEGRAPH):
			var end: int = t - 1 if not inb else t
			out.append({"from": start, "to": end, "len": end - start + 1, "end_state": ai_at(end, i)})
			start = -1
	return out

func _model(i: int, cumulative: bool) -> Dictionary:
	## Expected aim per Track tick from the trace: 1 or 0 on the Idle -> Track tick, then +1 on a band tick,
	## reset to 0 otherwise (cumulative = true: never reset, the control). Telegraph when it reaches 6.
	var ts: Array = rows.keys()
	ts.sort()
	var aim := 0
	var out := {"bad": [], "track_ticks": 0, "predicted_telegraph": -1}
	for t in ts:
		if not rows.has(t - 1):
			continue
		var prev := fr(t - 1, i)
		var cur := fr(t, i)
		var inb := in_band(t, i, T.AI_STRIKE_PX)
		if prev.ai == Fork.AiState.IDLE and cur.ai != Fork.AiState.IDLE:
			aim = 1 if inb else 0
		elif prev.ai == Fork.AiState.TRACK and cur.ai != Fork.AiState.IDLE:
			aim = aim + 1 if inb else (aim if cumulative else 0)
		else:
			continue
		if aim >= T.AI_AIM_TICKS:
			if out.predicted_telegraph < 0:
				out.predicted_telegraph = t
			aim = 0
			continue
		if cur.ai == Fork.AiState.TRACK:
			out.track_ticks += 1
			if cur.aim != aim:
				out.bad.append("t=%d observed aim %d expected %d" % [t, cur.aim, aim])
	return out
