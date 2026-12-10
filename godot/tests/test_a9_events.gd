extends "res://tests/a9_base.gd"
## A9 R6 Events (CHANGE-BRIEF.md §4.3, §4.5): in REACTIVE mode the fork emits ai_event(name) from inside its
## own tick with the string advance() returns. The test logs Engine.get_physics_frames() for each event; the
## priority-1000 sampler records state and warning() on the same tick.
## Asserts: "shadow" exactly once per attack, on the tick the state first reads Telegraph and warning reads
## 1/72; "down" exactly once, on the tick the state first reads Stab; warning = (k + 1) / 72 on Telegraph
## tick k and 0 in Idle and Track. SFX-WARN (fork.announced, set by the session from advance()'s "down") is a
## consistency check only, on "down" ticks where its on-screen and plate conditions held.
## Level 1 run: the CYCLE path never emits ai_event.
## Run: scripts/run-test.sh test_a9_events.gd 60

const EPS := 1e-9

func run() -> void:
	suite = "A9 EVENTS"
	# ---- Level 2 run 1: two attacks by fork 1 (bait and cross, then struck), then the respawn
	await start_level2("two-attacks")
	await skip_intro()
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	await hop_left_to(0)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 200)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.IDLE, 60)
	await hop_right_to(1)
	await wait_until(func() -> bool: return game.state == Game.State.SPLAT, 300)
	await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 200)
	await tick(10)
	_assert_events("L2-two-attacks", 2)
	# ---- Level 2 run 2: fork 2 attacks while the jelly splats elsewhere (R7(c) route)
	await start_level2("splat-elsewhere")
	await skip_intro()
	await bait_p2_into_sauce()
	await wait_until(func() -> bool: return fork(2).ai_state() == Fork.AiState.IDLE, 200)
	await tick(5)
	_assert_events("L2-splat-elsewhere", 1)
	await end_run()

	# ---- Level 1: CYCLE forks never emit ai_event, while their own cycle produces shadow and down phases
	var l1: Node2D = Game.new()
	root.add_child(l1)
	var count := {"emitted": 0, "shadow_starts": 0}
	var conns := 0
	for f in l1.forks:
		if f:
			f.ai_event.connect(func(_n: String) -> void: count.emitted += 1)
			conns += 1
	await tick(2)
	game = l1
	run_name = "level1"
	tap(KEY_ENTER)
	var last := {}
	for k in range(600):
		await physics_frame
		for f in l1.forks:
			if f:
				var ph: int = f.phase()
				if last.get(f.plate_index, -1) != Fork.Phase.SHADOW and ph == Fork.Phase.SHADOW:
					count.shadow_starts += 1
				last[f.plate_index] = ph
	check("R6-level1-cycle-path-never-emits", conns == 5 and count.emitted == 0 and count.shadow_starts >= 3,
		"%d CYCLE forks connected; %d shadow-phase starts in 600 ticks; ai_event emissions %d" % [conns, count.shadow_starts, count.emitted])

func _assert_events(label: String, want_attacks_fork1_or_2: int) -> void:
	for i in [1, 2, 3, 4]:
		var tels := entries(i, Fork.AiState.TELEGRAPH)
		var stabs := entries(i, Fork.AiState.STAB)
		var shadow_ticks: Array = []
		var down_ticks: Array = []
		var other: Array = []
		for e in events:
			if e.fork != i:
				continue
			if e.name == "shadow":
				shadow_ticks.append(e.tick)
			elif e.name == "down":
				down_ticks.append(e.tick)
			else:
				other.append(e)
		var first_w_ok := true
		for t in tels:
			first_w_ok = first_w_ok and absf(float(fr(t, i).warning) - 1.0 / 72.0) < EPS and int(fr(t, i).n) == 0
		check("R6-%s-fork%d-shadow-once-per-attack-on-telegraph-start" % [label, i], shadow_ticks == tels and first_w_ok and other.is_empty(),
			"shadow events on %s; Telegraph first sampled on %s; warning there = 1/72: %s" % [shadow_ticks, tels, first_w_ok])
		check("R6-%s-fork%d-down-once-per-attack-on-stab-start" % [label, i], down_ticks == stabs and stabs.size() == tels.size(),
			"down events on %s; Stab first sampled on %s" % [down_ticks, stabs])
		if i == 1 or i == 2:
			var attacks := tels.size()
			if (label == "L2-two-attacks" and i == 1) or (label == "L2-splat-elsewhere" and i == 2):
				check("R6-%s-fork%d-attacks-observed" % [label, i], attacks == want_attacks_fork1_or_2, "attacks %d (want %d)" % [attacks, want_attacks_fork1_or_2])
		# warning() per tick
		var bad: Array = []
		var ts: Array = rows.keys()
		ts.sort()
		for t in ts:
			var f := fr(t, i)
			var w: float = f.warning
			if int(f.ai) == Fork.AiState.TELEGRAPH:
				if absf(w - float(int(f.n) + 1) / 72.0) > EPS:
					bad.append("t=%d k=%d w=%.6f" % [t, f.n, w])
			elif int(f.ai) in [Fork.AiState.IDLE, Fork.AiState.TRACK] and w != 0.0:
				bad.append("t=%d %s w=%.6f" % [t, S[f.ai], w])
		check("R6-%s-fork%d-warning-ramp-and-zero" % [label, i], bad.is_empty(), "warning = (k+1)/72 in Telegraph, 0 in Idle and Track; violations %s" % [bad.slice(0, 3)])
		# SFX-WARN consistency for "down": session's conditions as of the start of that tick (end of t - 1)
		for t in down_ticks:
			var prev := fr(t - 1, i)
			var cond: bool = prev.on_screen and i in [int(prev.jelly_plate), int(prev.jelly_plate) + 1]
			if cond:
				check("R6-%s-fork%d-sfx-warn-consistent-t%d" % [label, i, t], bool(fr(t, i).announced),
					"down on %d with the shadow on screen and plate %d in [jelly_plate %d, +1]: announced %s" % [t, i, prev.jelly_plate, fr(t, i).announced])
			else:
				print("SFXWARN %s fork=%d t=%d conditions not met (on_screen=%s jelly_plate=%d): not evidence" % [label, i, t, prev.on_screen, prev.jelly_plate])
