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
## Exit 0 and "CAPTURE OK" only if the route completed and every check passed. With CAPTURE_MAX_TICKS set, the
## driver stops after that many ticks from the start and prints "DRY RUN STOP" (a dry run proves the tooling only).
## Log (CAPTURE_LOG): one JSON line per physics tick (after every node ran that tick), plus event lines.

var scenario := 0
var log_file: FileAccess
var start_tick := 0
var max_ticks := 0
var notes: Array[String] = []

func run() -> void:
	scenario = int(OS.get_environment("SCENARIO"))
	max_ticks = int(OS.get_environment("CAPTURE_MAX_TICKS"))
	var path := OS.get_environment("CAPTURE_LOG")
	if path == "" or scenario < 1 or scenario > 3:
		check("capture-environment", false, "CAPTURE_LOG=%s SCENARIO=%s" % [path, OS.get_environment("SCENARIO")])
		return
	log_file = FileAccess.open(path, FileAccess.WRITE)
	suite = "A9 CAPTURE S%d" % scenario
	quiet = true
	await start_level2("s%d" % scenario)
	game.test_mode = true   # disclosed above
	start_tick = now()
	for f in reactive_forks():
		var idx: int = f.plate_index
		f.ai_event.connect(func(n: String) -> void: _log({"event": "ai_event", "fork": idx, "name": n}))
	on_tick = _log_row
	_log({"event": "start", "scenario": scenario, "engine": Engine.get_version_info().string,
		"rendering_method": ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"physics_ticks_per_second": Engine.physics_ticks_per_second, "dry_run_max_ticks": max_ticks,
		"plates": game.plates.map(func(p) -> float: return p.center)})
	# F3 during the intro: the debug view only toggles; the pan keeps running (session.gd _unhandled_input).
	await tick(20)
	tap(KEY_F3)
	await tick(30)
	await skip_intro()
	check("debug-view-on", game.ai_debug_views.all(func(v) -> bool: return v.visible),
		"%d debug views visible" % game.ai_debug_views.filter(func(v) -> bool: return v.visible).size())
	match scenario:
		1:
			await _scenario_1()
		2:
			await _scenario_2()
		3:
			await _scenario_3()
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
	_log({"tick": t, "pframe": Engine.get_process_frames(), "state": Game.State.keys()[row.state],
		"x": snappedf(row.x, 0.01), "y": snappedf(row.y, 0.01), "floor": row.floor, "checkpoint": row.checkpoint,
		"debug": game.ai_debug_views.any(func(v) -> bool: return v.visible), "forks": forks})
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
