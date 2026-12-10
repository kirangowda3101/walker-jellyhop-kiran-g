extends "res://tests/a9_base.gd"
## A9 R5 Cooldown (CHANGE-BRIEF.md §4.3): after Retract the fork stays Idle for 48 ticks and ignores the
## jelly, even inside the strike band; then R1 applies again ("bait, then cross").
## Revision 1: the Idle -> Track tick counts toward the aim when the jelly is already in the strike band,
## so with the jelly standing on P1 Track starts on Idle tick 48 with aim 1 and Telegraph on Idle tick 53.
## Route: bait fork 1, hop back to P0, and on the Idle entry tick hop back onto P1 and stand there.
## Run: scripts/run-test.sh test_a9_cooldown.gd 60

func run() -> void:
	suite = "A9 COOLDOWN"
	await start_level2("bait-cross")
	await skip_intro()
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	await hop_left_to(0)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 200)
	var i0: int = await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.IDLE, 60)
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 120)
	await tick(3)

	var idle_ok := true
	var cool_ok := true
	var band_ticks := 0
	var first_band := -1
	for k in range(T.AI_COOLDOWN_TICKS):
		var f := fr(i0 + k, 1)
		idle_ok = idle_ok and int(f.ai) == Fork.AiState.IDLE and int(f.n) == k and playing(i0 + k)
		cool_ok = cool_ok and int(f.cool) == T.AI_COOLDOWN_TICKS - 1 - k
		if in_band(i0 + k, 1, T.AI_STRIKE_PX):
			band_ticks += 1
			if first_band < 0:
				first_band = k
	print("COOLDOWN idle_entry=%d first_band_idle_tick=%d band_ticks_during_cooldown=%d" % [i0, first_band, band_ticks])
	check("R5-idle-entry-after-retract", ai_at(i0 - 1, 1) == Fork.AiState.RETRACT and ai_at(i0, 1) == Fork.AiState.IDLE, "Retract on %d, Idle on %d" % [i0 - 1, i0])
	check("R5-idle-for-48-ticks-while-playing", idle_ok, "Idle with n = 0..47 on ticks %d..%d, session PLAYING throughout" % [i0, i0 + 47])
	check("R5-cooldown-left-counts-47-to-0", cool_ok, "cooldown_left() = 47 - n on each cooldown tick")
	check("R5-jelly-in-strike-band-during-cooldown", band_ticks >= T.AI_AIM_TICKS and first_band >= 0 and first_band <= T.AI_COOLDOWN_TICKS - T.AI_AIM_TICKS,
		"%d cooldown ticks with dx <= 125, from Idle tick %d (without the cooldown, 6 such ticks would start a Telegraph)" % [band_ticks, first_band])
	var tr := i0 + T.AI_COOLDOWN_TICKS
	check("R5-track-on-idle-tick-48", ai_at(tr, 1) == Fork.AiState.TRACK and ai_at(tr - 1, 1) == Fork.AiState.IDLE,
		"tick %d (Idle tick 48): %s" % [tr, S[maxi(ai_at(tr, 1), 0)]])
	check("R5-revision1-track-tick-counts-toward-aim", int(fr(tr, 1).get("aim", -1)) == 1 and in_band(tr, 1, T.AI_STRIKE_PX),
		"aim on the Track entry tick %d, dx %.2f" % [int(fr(tr, 1).get("aim", -1)), float(fr(tr, 1).get("dx", INF))])
	var tels := entries(1, Fork.AiState.TELEGRAPH, i0)
	check("R5-telegraph-on-idle-tick-53", tels.size() == 1 and tels[0] == tr + T.AI_AIM_TICKS - 1,
		"Telegraph starts after the cooldown %s (want [%d])" % [tels, tr + T.AI_AIM_TICKS - 1])
