extends "res://tests/a9_base.gd"
## A9 R9 Level 1 unchanged (CHANGE-BRIEF.md §4.1, §4.3): every Level 1 fork is in CYCLE mode. The earlier
## suites themselves are re-run at their pinned rates as the rest of R9 (counts against the baseline).
## Also: Level 1 input as at a8 (no toggle_ai_debug action; F3 still counts as "any key" in the intro),
## CYCLE harmless_in() still the a8 formula, and Level 2 the same width as Level 1 (dome unchanged).
## Run: scripts/run-test.sh test_a9_level1.gd 60

func run() -> void:
	suite = "A9 LEVEL1"
	var l1: Node2D = Game.new()
	root.add_child(l1)
	await tick(2)
	var modes: Array = []
	var cycle_count := 0
	var want_count := 0
	for c in T.FORK_CYCLES:
		if c != null:
			want_count += 1
	for f in l1.forks:
		if f:
			modes.append(Fork.Mode.keys()[f.mode])
			if f.mode == Fork.Mode.CYCLE:
				cycle_count += 1
	check("R9-level1-default-level-is-1", l1.level == 1, "Game.new().level = %d" % l1.level)
	check("R9-level1-every-fork-cycle", cycle_count == want_count and modes.size() == want_count, "fork modes %s (want %d CYCLE)" % [modes, want_count])
	var lefts := T.plate_lefts()
	var centres_ok: bool = l1.plates.size() == lefts.size()
	for i in range(mini(l1.plates.size(), lefts.size())):
		centres_ok = centres_ok and is_equal_approx(l1.plates[i].center, lefts[i] + T.plate_width() / 2.0)
	check("R9-level1-layout-from-a8-constants", centres_ok and l1.sauce_areas.size() == 3, "%d plates at the a8 centres: %s; sauce areas %d" % [l1.plates.size(), centres_ok, l1.sauce_areas.size()])
	check("R9-level1-no-debug-views-or-action", l1.ai_debug_views.is_empty() and not InputMap.has_action("toggle_ai_debug"),
		"debug views %d; InputMap has toggle_ai_debug: %s" % [l1.ai_debug_views.size(), InputMap.has_action("toggle_ai_debug")])
	# CYCLE harmless_in: the a8 formula (held, or phase_of(t + k) is SAFE or SHADOW), read only.
	var mism := 0
	for f in l1.forks:
		if f:
			for k in range(201):
				var want: bool = f.held or f.phase_of(f.t + k) in [Fork.Phase.SAFE, Fork.Phase.SHADOW]
				if f.harmless_in(k) != want:
					mism += 1
	check("R9-level1-cycle-harmless-in-unchanged", mism == 0, "harmless_in(k) vs the a8 formula, 5 forks x k = 0..200: %d mismatches" % mism)
	# F3 in the Level 1 intro is "any key", as at a8.
	game = l1
	run_name = "level1"
	check("R9-level1-in-intro", l1.state == Game.State.INTRO, "state %s" % Game.State.keys()[l1.state])
	tap(KEY_F3)
	await tick(4)
	check("R9-level1-f3-skips-intro-as-any-key", l1.state == Game.State.PLAYING, "state after F3 in the intro: %s" % Game.State.keys()[l1.state])
	var main: Node2D = load("res://game/main.tscn").instantiate()
	check("R9-main-tscn-is-level1", main.level == 1, "main.tscn level = %d" % main.level)
	main.free()
	var l2: Node2D = load(LEVEL2).instantiate()
	check("R9-level2-tscn-is-level2", l2.level == 2, "level2.tscn level = %d" % l2.level)
	l2.free()
	var l2_lefts := T.plate_lefts_from(T.L2_PLATE_GAPS)
	check("R9-level2-same-width-dome-unchanged", is_equal_approx(l2_lefts.back(), lefts.back()) and l2_lefts.size() == lefts.size(),
		"last plate left: Level 1 %.4f, Level 2 %.4f (dome_left() %.4f is shared)" % [lefts.back(), l2_lefts.back(), T.dome_left()])
