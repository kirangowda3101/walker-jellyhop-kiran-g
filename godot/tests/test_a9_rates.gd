extends "res://tests/a9_base.gd"
## A9 RR rendered-rate check (CHANGE-BRIEF.md §4.2, §4.5), separate from the rule tests: run at
## --fixed-fps 30 and 144. A Telegraph still lasts 72 physics ticks, and 1.2 s of game time within one
## frame period. Game time = the sum of _process delta (one rendered frame each), read at the physics
## ticks on which Telegraph and Stab are first sampled.
## Run: scripts/run-test.sh test_a9_rates.gd 30   and   scripts/run-test.sh test_a9_rates.gd 144

class FrameClock extends Node:
	var game_time := 0.0
	var frames := 0
	var last_delta := 0.0
	func _process(delta: float) -> void:
		game_time += delta
		frames += 1
		last_delta = delta

var clock: FrameClock
var times: Dictionary = {}   # physics tick -> game time

func run() -> void:
	suite = "A9 RATES"
	clock = FrameClock.new()
	root.add_child(clock)
	on_tick = func() -> void: times[now()] = clock.game_time
	await start_level2("rates")
	await skip_intro()
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 400)
	await hop_left_to(0)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 400)
	await tick(2)
	var tels := entries(1, Fork.AiState.TELEGRAPH)
	var stabs := entries(1, Fork.AiState.STAB)
	var frame_period := clock.last_delta
	print("RATE frames=%d physics_ticks_sampled=%d frame_period=%.6f frames_per_tick=%.3f" % [clock.frames, rows.size(), frame_period, float(clock.frames) / float(maxi(rows.size(), 1))])
	if not check("RR-one-telegraph-and-stab", tels.size() == 1 and stabs.size() == 1, "Telegraph starts %s, Stab starts %s" % [tels, stabs]):
		return
	var ticks: int = stabs[0] - tels[0]
	check("RR-telegraph-72-physics-ticks", ticks == T.AI_TELEGRAPH_TICKS and run_length(1, tels[0], Fork.AiState.TELEGRAPH) == T.AI_TELEGRAPH_TICKS,
		"Telegraph %d -> Stab %d: %d physics ticks" % [tels[0], stabs[0], ticks])
	var dt: float = times[stabs[0]] - times[tels[0]]
	check("RR-telegraph-1.2-s-within-one-frame", absf(dt - 1.2) <= frame_period + 1e-6,
		"game time %.6f s (|dt - 1.2| = %.6f, one frame period %.6f s)" % [dt, absf(dt - 1.2), frame_period])
