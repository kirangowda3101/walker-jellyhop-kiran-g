extends "res://tests/a9_base.gd"
## A9 film capture driver (Claude Code, session 05, 2026-12-09). SCRIPTED-INPUT CAPTURE, not a human playtest.
## Lives in the film folder; capture/run_captures.sh copies it into a disposable `git archive` copy of the game
## (godot/capture/capture_driver.gd there) and never into the repository.
##
## It extends the committed A9 rule-test harness (godot/tests/a9_base.gd), so it uses exactly the tests' input
## path and routes:
## - Level 2 is res://game/level2.tscn, instantiated as a player opens it;
## - keys go only through Input.parse_input_event + Input.flush_buffered_events, each sent at the end of the
##   tick before the tick that reads it;
## - a hook at physics priority 1000 samples state with read-only queries.
## It reads state to decide when to press a key. It never writes fork, jelly or session state, with one
## disclosed exception, as in the A2-A7 films: game.test_mode = true (its only effect: no pause on focus loss,
## which a windowed Movie Maker run could otherwise trigger).
##
## F3 (toggle_ai_debug) is pressed during the intro in every scenario, so the debug view is on throughout.
## Scenarios (CHANGE-BRIEF.md §4.6), chosen with the environment variable SCENARIO:
##   1  single reactive fork (fork 1): approach P1, linger until it telegraphs, dodge back to P0, watch the
##      committed Stab hit the empty plate, then bait-then-cross: run over P1 while fork 1 is in its cooldown,
##      on to P2.
##   2  two adjacent reactive forks (2 and 3, across the 120 px gap): stand on P2 until fork 2 telegraphs, cross
##      to P3 (fork 3 tracks, aims, telegraphs; fork 2's Stab hits empty P2), return to P2 once fork 2 is in its
##      cooldown and before fork 3's Stab, then cross to P3 again during fork 3's Retract and cooldown while
##      fork 2's next attack hits the empty P2. The staggered telegraphs make each crossing a timing decision.
##   3  respawn on a reactive checkpoint plate: the R7 (c) route (bait_p2_into_sauce): checkpoint P1, fork 2
##      mid-Telegraph at the splat; fork 1 (checkpoint fork) holds, after finishing an attack under way; fork 2's
##      committed attack plays out during SPLAT and REFORM; on return fork 1 is Idle with a fresh cooldown.
## Session 06 (2026-12-09) adds three short scenarios for Kiran's decision 2 (film coverage):
##   4  L loads Level 2 from Level 1's win screen: Level 1 (res://game/main.tscn) played to the dome by key
##      events chosen with tests/route_driver.gd's read-only plan() over the fixed fork rhythms (the same route
##      as tests/test_dome_glints_state.gd), then L once "press any key to play again" is shown; Level 2 must
##      replace Level 1 (its own scene file, level 2, four reactive forks) and play its intro.
##   5  Esc pause freezes the forks mid-telegraph (R8): Level 2, F3 on, fork 1 telegraphs at the jelly on P1;
##      Esc on Telegraph tick 20, 90 ticks paused, Esc again; then the S1 dodge back to P0, so the Stab lands
##      on an empty plate 72 playing ticks after the Telegraph started.
##   6  Level 1 keeps its fixed cycle (R9): Level 1; F3 (an ordinary key there: no debug view); the jelly stands
##      on P0 for 300 ticks while fork 1 strikes the empty P1 on schedule, then the planner route hops to P1 and
##      P2. Every Level 1 fork is CYCLE, and its cycle position (read-only `t`) advances by exactly 1 per PLAYING
##      tick whatever the jelly does.
## Scenario 4 sets SceneTree.current_scene to the Level 1 node it adds (a tree setting, not game state), so that
## the game's own L handler (change_scene_to_file) replaces it as it does when Level 1 is the main scene.
## Every frame carries an on-screen label added by this driver (a CanvasLayer in the root, outside the game's
## scenes, copy-only): "Scripted input — real game, not human play".
## Exit 0 and "CAPTURE OK" only if the route completed and every check passed. With CAPTURE_MAX_TICKS set, the
## driver stops after that many ticks from the start and prints "DRY RUN STOP" (a dry run proves the tooling only).
## Log (CAPTURE_LOG): one JSON line per physics tick (after every node ran that tick), plus event lines.

const LEVEL1 := "res://game/main.tscn"
const Route = preload("res://tests/route_driver.gd")
const LABEL_TEXT := "Scripted input — real game, not human play"

var scenario := 0
var log_file: FileAccess
var start_tick := 0
var max_ticks := 0
var notes: Array[String] = []

func run() -> void:
	scenario = int(OS.get_environment("SCENARIO"))
	max_ticks = int(OS.get_environment("CAPTURE_MAX_TICKS"))
	var path := OS.get_environment("CAPTURE_LOG")
	if path == "" or scenario < 1 or scenario > 6:
		check("capture-environment", false, "CAPTURE_LOG=%s SCENARIO=%s" % [path, OS.get_environment("SCENARIO")])
		return
	log_file = FileAccess.open(path, FileAccess.WRITE)
	suite = "A9 CAPTURE S%d" % scenario
	quiet = true
	_add_label()
	var level := 1 if scenario in [4, 6] else 2
	if level == 1:
		await start_level1("s%d" % scenario)
	else:
		await start_level2("s%d" % scenario)
	game.test_mode = true   # disclosed above
	start_tick = now()
	for f in reactive_forks():
		var idx: int = f.plate_index
		f.ai_event.connect(func(n: String) -> void: _log({"event": "ai_event", "fork": idx, "name": n}))
	on_tick = _log_row
	_log({"event": "start", "scenario": scenario, "level": game.level, "engine": Engine.get_version_info().string,
		"rendering_method": ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"physics_ticks_per_second": Engine.physics_ticks_per_second, "dry_run_max_ticks": max_ticks,
		"label": LABEL_TEXT, "plates": game.plates.map(func(p) -> float: return p.center)})
	if level == 2:
		# F3 during the intro: the debug view only toggles; the pan keeps running (session.gd _unhandled_input).
		await tick(20)
		tap(KEY_F3)
		await tick(30)
		await skip_intro()
		check("debug-view-on", game.ai_debug_views.all(func(v) -> bool: return v.visible),
			"%d debug views visible" % game.ai_debug_views.filter(func(v) -> bool: return v.visible).size())
	else:
		await tick(50)   # part of the intro pan, as in Level 2's takes
		await skip_intro()
	match scenario:
		1:
			await _scenario_1()
		2:
			await _scenario_2()
		3:
			await _scenario_3()
		4:
			await _scenario_4()
		5:
			await _scenario_5()
		6:
			await _scenario_6()
	await tick(30)
	print("CAPTURE %s: scenario=%d checks=%d failures=%d ticks=%d..%d %s" % ["OK" if failures == 0 else "FAILED",
		scenario, checks, failures, start_tick, now(), "; ".join(notes)])
	_log({"event": "end", "ok": failures == 0, "checks": checks, "failures": failures})

# ---------------------------------------------------------------- scenarios

func _scenario_1() -> void:
	var t0 := now()
	var landed := await hop_to_p1_left_side()
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	var tel := entered(1, Fork.AiState.TELEGRAPH, t0)
	check("s1-fork1-telegraphs-while-jelly-lingers", tel > 0, "landed on P1 at %d, Telegraph from %d" % [landed, tel])
	_phase("linger: fork 1 telegraph", tel)
	await wait_until(func() -> bool: return fork(1).ticks_in_state() >= 30, 60)
	var back := await hop_left_to(0)
	_phase("dodge: back on P0", back)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.STAB, 120)
	var stab := entered(1, Fork.AiState.STAB, tel)
	check("s1-committed-stab-on-telegraph-tick-72", stab == tel + 72 and playing(stab) and px() < center(1) - 124.5,
		"Stab from %d = Telegraph + %d, jelly on P0 (x %.0f), state PLAYING" % [stab, stab - tel, px()])
	# bait then cross: start running when fork 1 begins its Retract, so the jelly lands on P1 during the
	# cooldown; then run on to P2. R5: after the Retract the fork ignores the jelly for 48 Idle ticks.
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 60)
	_phase("fork 1 Retract: start the cross", entered(1, Fork.AiState.RETRACT, stab))
	var on_p1 := await hop_right_to(1)
	var idle := entered(1, Fork.AiState.IDLE, stab)
	_phase("fork 1 Idle, cooldown starts", idle)
	_phase("cross: on P1", on_p1)
	var on_p2 := await hop_right_to(2)
	_phase("cross: on P2", on_p2)
	var ignored := 0   # Idle cooldown ticks with the jelly inside fork 1's strike band
	for t in range(idle, idle + T.AI_COOLDOWN_TICKS):
		if rows.has(t) and ai_at(t, 1) == Fork.AiState.IDLE and in_band(t, 1, T.AI_STRIKE_PX):
			ignored += 1
	var next_stab := entered(1, Fork.AiState.STAB, idle)
	check("s1-bait-then-cross-during-cooldown", idle > 0 and on_p1 > idle and on_p1 - idle < T.AI_COOLDOWN_TICKS
		and on_p2 > 0 and ignored > 0 and (next_stab < 0 or next_stab > on_p2),
		"fork 1 Idle %d; landed on P1 on cooldown tick %d; %d cooldown ticks ignored the jelly inside 125 px; on P2 %d; fork 1's next Stab %d" % [
		idle, on_p1 - idle, ignored, on_p2, next_stab])
	_no_splat()

func _scenario_2() -> void:
	var t0 := now()
	await hop_right_to(1)
	await hop_right_to(2)
	await wait_until(func() -> bool: return fork(2).ai_state() == Fork.AiState.TELEGRAPH, 200)
	var tel2 := entered(2, Fork.AiState.TELEGRAPH, t0)
	check("s2-fork2-telegraphs", tel2 > 0, "fork 2 Telegraph from %d" % tel2)
	_phase("fork 2 telegraph", tel2)
	await wait_until(func() -> bool: return fork(2).ticks_in_state() >= 20, 60)
	var on_p3 := await hop_right_to(3)
	_phase("cross: on P3", on_p3)
	var both := first_tick(tel2, now(), func(r) -> bool: return r.forks[3].ai != Fork.AiState.IDLE and r.forks[2].ai == Fork.AiState.TELEGRAPH)
	check("s2-both-forks-active-together", both > 0, "first tick with fork 2 in Telegraph and fork 3 tracking or later: %d" % both)
	await wait_until(func() -> bool: return fork(3).ai_state() == Fork.AiState.TELEGRAPH, 120)
	var tel3 := entered(3, Fork.AiState.TELEGRAPH, tel2)
	_phase("fork 3 telegraph", tel3)
	await wait_until(func() -> bool: return fork(2).ai_state() == Fork.AiState.IDLE, 150)
	var cool2 := entered(2, Fork.AiState.IDLE, tel2)
	_phase("fork 2 Idle (cooldown)", cool2)
	check("s2-staggered", tel3 > tel2 and cool2 > 0 and fork(3).ai_state() == Fork.AiState.TELEGRAPH,
		"fork 2 Telegraph %d, fork 3 Telegraph %d, fork 2 Idle %d, fork 3 now %s" % [tel2, tel3, cool2, S[fork(3).ai_state()]])
	var back := await hop_left_to(2)
	_phase("back on P2", back)
	var stab2 := entered(2, Fork.AiState.STAB, tel2)
	await wait_until(func() -> bool: return fork(3).ai_state() in [Fork.AiState.RETRACT, Fork.AiState.IDLE], 120)
	var stab3 := entered(3, Fork.AiState.STAB, tel3)
	check("s2-left-p3-before-fork3-stab-back-on-p2-after-fork2-stab", back > 0 and stab2 > 0 and stab3 > 0
		and stab3 < back and back >= stab2 + 25,
		"fork 2 Stab %d..%d, fork 3 Stab %d, back on P2 at %d" % [stab2, stab2 + 24, stab3, back])
	# Second leg: fork 2's cooldown is over and it is re-aiming at the jelly on P2, while fork 3 has just
	# struck: cross back to P3 during fork 3's Retract and cooldown; fork 2's new attack hits the empty P2.
	var again := await hop_right_to(3)
	_phase("again on P3", again)
	await wait_until(func() -> bool: return fork(2).ai_state() == Fork.AiState.STAB, 150)
	var stab2b := entered(2, Fork.AiState.STAB, back)
	_phase("fork 2 strikes empty P2", stab2b)
	check("s2-second-leg-fork2-strikes-empty-p2", again > 0 and stab2b > again and rows.has(stab2b)
		and rows[stab2b].x > center(3) - 124.5,
		"on P3 again at %d, fork 2's next Stab %d with the jelly at x %.0f (P3 from %.0f)" % [again, stab2b,
		float(rows.get(stab2b, {}).get("x", -1.0)), center(3) - 124.5])
	await tick(20)
	_no_splat()

func _scenario_3() -> void:
	var sc := await bait_p2_into_sauce()
	_phase("splat", sc)
	var tel2 := entries(2, Fork.AiState.TELEGRAPH, start_tick, sc)
	var ok_splat: bool = sc > 0 and rows[sc].checkpoint == 1 and ai_at(sc, 2) == Fork.AiState.TELEGRAPH and not tel2.is_empty()
	check("s3-splat-checkpoint-p1-fork2-mid-telegraph", ok_splat, "splat %d, checkpoint %s, fork 2 %s, Telegraph entries %s" % [
		sc, str(rows.get(sc, {}).get("checkpoint", "-")), S[ai_at(sc, 2)] if sc > 0 else "-", str(tel2)])
	await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 260)
	var ret := first_tick(sc, now(), func(r) -> bool: return r.state == Game.State.PLAYING)
	_phase("control returns", ret)
	await tick(60)
	if not ok_splat or ret < 0:
		return
	var t2: int = tel2.back()
	var stab2 := first_tick(t2, ret, func(r) -> bool: return r.forks[2].ai == Fork.AiState.STAB)
	check("s3-other-fork-stab-on-telegraph-tick-72", stab2 == t2 + 72, "fork 2 Telegraph %d, Stab %d (+%d)" % [t2, stab2, stab2 - t2])
	# R7: the checkpoint fork is held at once (Idle, Track, Telegraph) or finishes its Stab / Retract first
	# (hold pending), then holds until control returns; it never starts a new attack meanwhile.
	var ok := true
	var was_held := false
	var held_from := -1
	for t in range(sc + 1, ret):
		var f := fr(t, 1)
		var h := bool(f.get("held", false))
		ok = ok and rows.has(t) and (h or bool(f.get("pending", false))) and not (was_held and not h)
		if h and not was_held:
			held_from = t
		was_held = was_held or h
	check("s3-checkpoint-fork-held-or-finishing-then-held", ok and was_held,
		"fork 1 at the splat: %s; hold pending or held on every tick %d..%d, held from %d: %s" % [
		S[ai_at(sc, 1)], sc + 1, ret - 1, held_from, ok and was_held])
	var f1 := fr(ret, 1)
	check("s3-checkpoint-fork-fresh-cooldown-on-return", int(f1.get("ai", -1)) == Fork.AiState.IDLE and int(f1.get("cool", -1)) == T.AI_COOLDOWN_TICKS - 1,
		"fork 1 on return tick %d: %s, cooldown %d" % [ret, S[int(f1.get("ai", 0))], int(f1.get("cool", -1))])

func _scenario_4() -> void:
	## L on Level 1's win screen loads Level 2.
	var r := await _planner_route(-1)
	var won := first_tick(start_tick, now(), func(row) -> bool: return row.state == Game.State.WON)
	_phase("Level 1 WON", won)
	check("s4-level1-won-by-keys-no-splat", game.state == Game.State.WON and game.splats == 0,
		"state %s, splats %d, hops %s" % [Game.State.keys()[game.state], game.splats, str(r.hops)])
	if game.state != Game.State.WON:
		return
	await wait_until(func() -> bool: return game.prompt_shown, 240)
	_phase("win prompt shown", now())
	await tick(45)   # the prompt stays on screen for 0.75 s before the key
	var old_id := game.get_instance_id()
	var l_read := now() + 1
	tap(KEY_L)
	var changed := -1
	for i in range(30):
		await tick(1)
		var cs := current_scene
		if cs != null and cs.get_instance_id() != old_id:
			changed = now()
			break
	var cs2 := current_scene
	var ok_new: bool = changed > 0 and cs2 != null and cs2.scene_file_path == LEVEL2 and int(cs2.get("level")) == 2
	_phase("L read; Level 2 is the current scene", changed)
	_log({"event": "scene_changed", "l_read_tick": l_read, "at": changed, "scene": cs2.scene_file_path if cs2 else "",
		"old_level1_freed": not is_instance_valid(instance_from_id(old_id))})
	if not ok_new:
		check("s4-L-loads-level2", false, "after L (read on %d): current scene %s" % [l_read, cs2.scene_file_path if cs2 else "none"])
		return
	game = cs2
	game.test_mode = true   # disclosed above (the new Level 2 instance)
	await tick(5)
	check("s4-L-loads-level2", is_instance_valid(game) and game.level == 2 and reactive_forks().size() == 4
		and not is_instance_valid(instance_from_id(old_id)) and game.state == Game.State.INTRO,
		"L read on %d; on %d the current scene is %s, level %d, %d reactive forks, state %s; Level 1 node freed: %s" % [
		l_read, changed, game.scene_file_path, game.level, reactive_forks().size(), Game.State.keys()[game.state],
		not is_instance_valid(instance_from_id(old_id))])
	await tick(150)   # Level 2's intro pan, on screen

func _scenario_5() -> void:
	## Esc pause freezes the forks mid-telegraph (R8).
	var landed := await hop_to_p1_left_side()
	_phase("on P1", landed)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH and fork(1).ticks_in_state() >= 19, 200)
	tap(KEY_ESCAPE)
	await wait_until(func() -> bool: return game.state == Game.State.PAUSED, 10)
	await tick(90)
	tap(KEY_ESCAPE)
	await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 10)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH and fork(1).ticks_in_state() >= 30, 60)
	var back := await hop_left_to(0)
	_phase("dodge: back on P0", back)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.STAB, 120)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 60)
	await tick(20)
	# As test_a9_freeze.gd: the pause span comes from the sampled rows.
	var p0 := first_tick(start_tick, last_tick(), func(row: Dictionary) -> bool: return row.state == Game.State.PAUSED)
	var u0 := first_tick(p0, last_tick(), func(row: Dictionary) -> bool: return row.state == Game.State.PLAYING) if p0 > 0 else -1
	_phase("paused", p0)
	_phase("resumed", u0)
	if p0 < 0 or u0 < 0:
		check("s5-paused-and-resumed", false, "first PAUSED %d, first PLAYING after it %d" % [p0, u0])
		return
	var before := _forks_key(p0 - 1)
	var frozen := true
	for t in range(p0, u0):
		frozen = frozen and rows.has(t) and rows[t].state == Game.State.PAUSED and _forks_key(t) == before
	var paused := u0 - p0
	check("s5-pause-frozen-mid-telegraph", paused >= 90 and frozen and ai_at(p0 - 1, 1) == Fork.AiState.TELEGRAPH,
		"PAUSED ticks %d..%d (%d); fork 1 in Telegraph tick %d at the pause; every reactive fork's state, n, aim, cooldown and hold flags unchanged: %s" % [
		p0, u0 - 1, paused, int(fr(p0 - 1, 1).get("n", -1)), frozen])
	check("s5-resume-by-exactly-1-tick", int(fr(u0, 1).get("n", -1)) == int(fr(p0 - 1, 1).get("n", -9)) + 1,
		"fork 1 Telegraph tick %d before the pause, %d on the first PLAYING tick %d" % [int(fr(p0 - 1, 1).get("n", -1)), int(fr(u0, 1).get("n", -1)), u0])
	var tel := entered(1, Fork.AiState.TELEGRAPH, start_tick)
	var stab := entered(1, Fork.AiState.STAB, tel)
	_phase("fork 1 telegraph", tel)
	_phase("fork 1 stab", stab)
	check("s5-stab-after-72-playing-ticks-on-empty-plate", stab - tel == T.AI_TELEGRAPH_TICKS + paused and rows.has(stab)
		and rows[stab].x < center(1) - 124.5,
		"Telegraph %d -> Stab %d: %d ticks = 72 + %d paused; jelly x %.0f at the Stab (P1 from %.0f)" % [tel, stab, stab - tel, paused,
		float(rows.get(stab, {}).get("x", -1.0)), center(1) - 124.5])
	_no_splat()

func _scenario_6() -> void:
	## Level 1 keeps its fixed cycle (R9).
	var f3_tick := now() + 1
	tap(KEY_F3)
	await tick(10)
	check("s6-level1-no-debug-view-f3-ordinary", game.level == 1 and game.ai_debug_views.is_empty() and game.state == Game.State.PLAYING,
		"level %d, %d debug views, state %s after F3 (read on %d)" % [game.level, game.ai_debug_views.size(), Game.State.keys()[game.state], f3_tick])
	var stand_from := now()
	await tick(300)   # the jelly stands on P0; fork 1 runs its fixed cycle over the empty P1
	_phase("stood on P0", stand_from)
	var r := await _planner_route(2)
	_phase("route to P2 done", now())
	await tick(20)
	# Every Level 1 fork: CYCLE mode, and its cycle position advanced by exactly 1 on every PLAYING tick.
	var modes_ok := true
	var n_forks := 0
	for f in game.forks:
		if f != null:
			n_forks += 1
			modes_ok = modes_ok and f.mode == Fork.Mode.CYCLE
	var steps := 0
	var bad := []
	var ts: Array = cyc.keys()
	ts.sort()
	for t in ts:
		if not cyc.has(t - 1) or not playing(t) or not playing(t - 1):
			continue
		for i in cyc[t]:
			var a: Array = cyc[t - 1][i]
			var b: Array = cyc[t][i]
			steps += 1
			if b[0] != posmod(a[0] + 1, b[2]) or b[1] != b[3]:
				bad.append("f%d@%d" % [i, t])
	check("s6-level1-forks-cycle-mode-advance-1-per-tick", n_forks > 0 and modes_ok and reactive_forks().is_empty() and steps > 0 and bad.is_empty(),
		"%d Level 1 forks, all CYCLE: %s; %d fork-ticks checked, cycle position +1 and phase() == phase_of(position) on all but %d %s" % [
		n_forks, modes_ok, steps, bad.size(), str(bad.slice(0, 5))])
	var downs := []
	for t in ts:
		if cyc.has(t - 1) and cyc[t].has(1) and cyc[t][1][1] == Fork.Phase.DOWN and cyc[t - 1][1][1] != Fork.Phase.DOWN \
				and rows.has(t) and rows[t].x < center(1) - 124.5:
			downs.append(t)
	check("s6-fork1-strikes-empty-p1-on-schedule", not downs.is_empty(),
		"fork 1 started descending on %s with the jelly on P0 (x < %.0f)" % [str(downs), center(1) - 124.5])
	check("s6-route-reached-p2", r.hops.size() == 2 and rows.has(now() - 1) and absf(float(rows[now() - 1].x) - center(2)) < 124.5,
		"hops %s; jelly x %.0f, P2 centre %.0f" % [str(r.hops), float(rows.get(now() - 1, {}).get("x", -1.0)), center(2)])
	_no_splat()

# ---------------------------------------------------------------- Level 1 (session 06)

var cyc: Dictionary = {}          # tick -> {fork index: [t, phase, period, phase_of(t)]} (Level 1, read only)
var route_state: Dictionary = {}

func start_level1(name: String) -> void:
	## A fresh Level 1 (main.tscn, the project's main scene), in INTRO, made the tree's current scene.
	await end_run()
	rows.clear()
	events.clear()
	pending.clear()
	held_keys.clear()
	cyc.clear()
	game = load(LEVEL1).instantiate()
	root.add_child(game)
	current_scene = game
	run_name = name
	print("RUN %s start_tick=%d level=%d" % [name, now(), game.level])

func _planner_route(stop_at: int) -> Dictionary:
	## tests/route_driver.gd's jump marks and read-only plan() over the fixed rhythms, as key events, decided
	## once per tick after every node ran (in _log_row) and read on the next tick, as in test_dome_glints_state.gd:
	## hold D until the next jump mark, release; at the planned tick press D and Space (Space for one tick).
	## With stop_at >= 0 it stops at plate stop_at's jump mark; otherwise it runs into the dome.
	route_state = {"route": Route.new(), "d": false, "space": false, "hop_at": -1, "ticks": 0, "hops": [], "done": false, "stop_at": stop_at}
	await wait_until(func() -> bool: return route_state.done, 3000)
	var out := {"hops": route_state.hops, "ticks": route_state.ticks}
	route_state = {}
	return out

func _route_tick() -> void:
	var rs := route_state
	if rs.is_empty() or rs.done:
		return
	if rs.space:
		send(KEY_SPACE, false)
		rs.space = false
	if game.state != Game.State.PLAYING:
		_route_end()
		return
	rs.ticks += 1
	var p = game.player
	var route = rs.route
	var want_d := true
	var jump := false
	if route.next_jump < route.jump_marks.size() and p.is_on_floor() and p.position.x >= route.jump_marks[route.next_jump]:
		want_d = false
		if rs.stop_at >= 0 and route.next_jump >= rs.stop_at:
			_route_end()
			return
		if rs.hop_at < 0:
			rs.hop_at = rs.ticks + route.plan(game.forks, route.next_jump)
		if rs.ticks >= rs.hop_at:
			want_d = true
			jump = true
			rs.hops.append({"plate": route.next_jump + 1, "tick": now()})
			route.next_jump += 1
			rs.hop_at = -1
	if want_d != rs.d:
		send(KEY_D, want_d)
		rs.d = want_d
	if jump:
		send(KEY_SPACE, true)
		rs.space = true

func _route_end() -> void:
	if route_state.d:
		send(KEY_D, false)
		route_state.d = false
	route_state.done = true

func _forks_key(t: int) -> String:
	var parts: Array[String] = []
	for i in [1, 2, 3, 4]:
		var f := fr(t, i)
		parts.append("%s/%s/%s/%s/%s/%s" % [f.get("ai", "-"), f.get("n", "-"), f.get("aim", "-"), f.get("cool", "-"), f.get("held", "-"), f.get("pending", "-")])
	return " ".join(parts)

func _add_label() -> void:
	## The on-screen label on every frame (copy-only; outside the game's scenes).
	var layer := CanvasLayer.new()
	layer.layer = 128
	var panel := ColorRect.new()
	panel.color = Color(0.08, 0.07, 0.07, 0.82)
	panel.position = Vector2(16.0, 668.0)
	panel.size = Vector2(486.0, 36.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = LABEL_TEXT
	label.position = Vector2(28.0, 672.0)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("fff6ea"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	layer.add_child(label)
	root.add_child(layer)

# ---------------------------------------------------------------- helpers (read only)

func entered(i: int, state: int, from: int) -> int:
	## The first sampled tick >= from on which fork i entered `state` (read from the rows, not the live game).
	var e := entries(i, state, from, now())
	return e[0] if not e.is_empty() else -1

func _no_splat() -> void:
	var bad := first_tick(start_tick, now(), func(r) -> bool: return r.state in [Game.State.SPLAT, Game.State.REFORM])
	check("no-splat", bad < 0, "first SPLAT/REFORM tick: %d" % bad)

func _phase(name: String, t: int) -> void:
	notes.append("%s@%d" % [name, t])
	_log({"event": "phase", "name": name, "at": t})

func send(code: Key, pressed: bool) -> void:
	super(code, pressed)
	if log_file:
		_log({"event": "key_down" if pressed else "key_up", "key": OS.get_keycode_string(code), "read_tick": now() + 1})

func _log_row() -> void:
	var t := now()
	var row: Dictionary = rows[t]
	var forks := {}
	for i in row.forks:
		var f: Dictionary = row.forks[i]
		forks[str(i)] = {"ai": S[f.ai], "n": f.n, "aim": f.aim, "cool": f.cool, "held": f.held, "pending": f.pending,
			"warning": snappedf(f.warning, 0.0001), "dx": snappedf(f.dx, 0.01)}
	var entry := {"tick": t, "pframe": Engine.get_process_frames(), "level": game.level, "state": Game.State.keys()[row.state],
		"x": snappedf(row.x, 0.01), "y": snappedf(row.y, 0.01), "floor": row.floor, "checkpoint": row.checkpoint,
		"debug": game.ai_debug_views.any(func(v) -> bool: return v.visible), "forks": forks}
	if game.level == 1:
		# Level 1's fixed-cycle forks, read only: cycle position t, phase(), period, and phase_of(t).
		var c := {}
		var out := {}
		for f in game.forks:
			if f != null:
				c[f.plate_index] = [f.t, f.phase(), f.period, f.phase_of(f.t)]
				out[str(f.plate_index)] = {"mode": Fork.Mode.keys()[f.mode], "t": f.t, "phase": Fork.Phase.keys()[f.phase()]}
		cyc[t] = c
		entry["cycle"] = out
	_log(entry)
	_route_tick()
	if max_ticks > 0 and t - start_tick >= max_ticks:
		print("DRY RUN STOP at tick %d (%d ticks after start; the route is not finished; not for the film)" % [t, t - start_tick])
		_log({"event": "dry_run_stop", "ticks": t - start_tick})
		log_file.flush()
		quit(0)

func _log(entry: Dictionary) -> void:
	if not log_file:
		return
	if not entry.has("tick"):
		entry["physics_frame"] = now()
	log_file.store_line(JSON.stringify(entry))
