extends SceneTree
## CPU cost of the A9 reactive forks (CHANGE-BRIEF.md §4.7 and Revision 1). Supplemental measurement, not a
## rule test. Reuses the method of cost_effects.gd: an empty-scene control, 60 warm-up frames, then 300 timed
## frames per case, the same per-frame timers, intro skipped with a real Enter key event, test_mode set and
## the effects driver removed after load (both as cost_effects.gd does for its game cases).
## Three repeats = three fresh processes: run this script three times, one wrapper call each:
##   ./scripts/run-test.sh cost_ai.gd 60 300
## Each run writes its own evidence/cost-ai-<unix time>.json.
##
## Cases (one process measures each case once, in this order):
##   empty      a bare Node2D: the control, the price of this script's own frame loop
##   forks_off  cost_ai_fixture.gd (the real session with a test-only level): table, one plate, the jelly
##              standing on it, no forks
##   forks_8    the same fixture with 8 REACTIVE forks, the jelly inside every 220 px detection band and
##              outside every 125 px strike band (all 8 in Track every tick), debug views hidden (off)
## What is timed, per frame (at --fixed-fps 60 one frame = one physics tick):
##   wall            PRIMARY. Time.get_ticks_usec() between consecutive process frames seen by this script:
##                   one whole engine frame, which holds that frame's one physics tick (every node's
##                   _physics_process, including the session's _advance_forks(), where each fork's advance()
##                   runs, and the physics server step) plus its idle step and the dummy render. --fixed-fps
##                   does not throttle a headless run, so frames run back to back and wall is CPU-bound work.
##                   This is the measure cost_effects.gd's verdicts use.
##   engine_physics  Performance.TIME_PHYSICS_PROCESS and
##   engine_process  Performance.TIME_PROCESS, recorded for reference only: headless they do not separate the
##                   cases (0.0000 ms in this script's first attempt; one constant value across all of
##                   cost_effects.gd's cases, logs/godot_cost_effects_60fps.log).
## Per-fork cost = (mean wall of forks_8 - mean wall of forks_off) / 8, per run; the verdict across runs is
## made from the three JSON files (CHANGE-BRIEF.md §4.7: budget 0.02 ms per fork per tick).
## Headless the renderer is a dummy, so this is CPU time only.
const DRIVER := preload("res://effects/effects_driver.gd")
const FIXTURE := preload("res://tests/cost_ai_fixture.gd")
const Game = preload("res://game/session.gd")
const Fork = preload("res://features/fork/fork.gd")
const CASES := ["empty", "forks_off", "forks_8"]
const WARMUP_FRAMES := 60
const MEASURE_FRAMES := 300
const FORKS := 8
const BUDGET_MS_PER_FORK := 0.02
var out := {}

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	print("COST display server: ", DisplayServer.get_name())
	print("COST rendering method: ", RenderingServer.get_current_rendering_method())
	print("COST physics ticks/s: ", Engine.physics_ticks_per_second, "  max_fps: ", Engine.max_fps)
	if Engine.physics_ticks_per_second != 60:
		push_error("COST precondition: physics_ticks_per_second is %d, not 60" % Engine.physics_ticks_per_second)
		quit(1)
		return
	var ok := true
	for c in CASES:
		ok = (await measure_case(c)) and ok
	report(ok)

func measure_case(c: String) -> bool:
	var scene: Node2D
	var info := {}
	if c == "empty":
		scene = Node2D.new()
		root.add_child(scene)
	else:
		scene = FIXTURE.new()
		scene.fork_count = FORKS if c == "forks_8" else 0
		scene.test_mode = true
		root.add_child(scene)
		await setup_game(scene)
	for i in range(WARMUP_FRAMES):
		await process_frame
	var ticks0 := Engine.get_physics_frames()
	var wall: Array = []
	var process: Array = []
	var physics: Array = []
	var last := Time.get_ticks_usec()
	for i in range(MEASURE_FRAMES):
		await process_frame
		var now := Time.get_ticks_usec()
		wall.append((now - last) / 1000.0)
		last = now
		process.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		physics.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	var measured_ticks := Engine.get_physics_frames() - ticks0
	var ok := true
	if c != "empty":
		# Read-only checks after the timed loop (nothing extra runs inside it): the session stayed in PLAYING,
		# and in forks_8 every fork was in Track for the whole measurement (ticks in state >= measured ticks).
		info.state = Game.State.keys()[scene.state]
		info.measured_ticks = measured_ticks
		var reactive: Array = []
		for f in scene.forks:
			if f:
				reactive.append(f)
		info.reactive_forks = reactive.size()
		info.fork_states = reactive.map(func(f): return "%s/%d dx %.1f" % [f.ai_state_name(), f.ticks_in_state(), f.jelly_dx()])
		var all_track := true
		for f in reactive:
			all_track = all_track and f.ai_state() == Fork.AiState.TRACK and f.ticks_in_state() >= measured_ticks
		info.all_track_through_measurement = all_track if c == "forks_8" else null
		info.debug_views_visible = scene.ai_debug_views.filter(func(v): return v.visible).size()
		ok = scene.state == Game.State.PLAYING and reactive.size() == (FORKS if c == "forks_8" else 0) and (all_track or c != "forks_8") and info.debug_views_visible == 0
		print("COST %s check: state %s, %d reactive forks, all in Track through %d measured ticks: %s, debug views visible %d, forks %s" % [
			c, info.state, reactive.size(), measured_ticks, str(info.all_track_through_measurement), info.debug_views_visible, info.fork_states])
		if not ok:
			push_error("COST case %s did not hold its conditions during measurement" % c)
	out[c] = {"frames": wall.size(), "wall": stats(wall), "engine_process": stats(process), "engine_physics": stats(physics), "conditions": info, "conditions_held": ok}
	print("COST %-9s wall %.4f ms (sd %.4f, min %.4f, p95 %.4f, max %.4f) | engine physics %.4f ms | engine process %.4f ms" % [c,
		out[c].wall.mean_ms, out[c].wall.stdev_ms, out[c].wall.min_ms, out[c].wall.p95_ms, out[c].wall.max_ms,
		out[c].engine_physics.mean_ms, out[c].engine_process.mean_ms])
	scene.queue_free()
	for i in range(10):
		await process_frame
	return ok

func setup_game(game: Node2D) -> void:
	# Remove the effects driver and its glints, as cost_effects.gd does, so neither case contains its work.
	# Find first, free after the loop (freeing the glints, also a session child, inside the loop is an error).
	var driver: Node = null
	for child in game.get_children():
		if child.get_script() == DRIVER:
			driver = child
	if driver == null:
		push_error("COST effects driver not found under the session")
		return
	var glints: Node = driver.glints
	game.remove_child(driver)
	driver.free()
	glints.free()
	# Skip the intro pan with a real key event (session.gd _unhandled_input), as cost_effects.gd does.
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.physical_keycode = KEY_ENTER
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	if game.state != Game.State.PLAYING:
		push_error("COST intro skip did not reach PLAYING: %s" % Game.State.keys()[game.state])

func mean(a: Array) -> float:
	var s := 0.0
	for v in a:
		s += v
	return s / a.size()

func stdev(a: Array) -> float:
	var m := mean(a)
	var s := 0.0
	for v in a:
		s += (v - m) * (v - m)
	return sqrt(s / (a.size() - 1))

func percentile(a: Array, p: float) -> float:
	var b := a.duplicate()
	b.sort()
	return b[clampi(int(round(p * (b.size() - 1))), 0, b.size() - 1)]

func stats(a: Array) -> Dictionary:
	return {"mean_ms": snappedf(mean(a), 0.000001), "stdev_ms": snappedf(stdev(a), 0.000001), "min_ms": snappedf(a.min(), 0.000001),
		"p95_ms": snappedf(percentile(a, 0.95), 0.000001), "max_ms": snappedf(a.max(), 0.000001)}

func report(ok: bool) -> void:
	var diff: float = out.forks_8.wall.mean_ms - out.forks_off.wall.mean_ms
	var per_fork := diff / FORKS
	var control: float = out.forks_off.wall.mean_ms - out.empty.wall.mean_ms
	print("COST control: forks_off - empty wall %+.4f ms per tick" % control)
	print("COST this run: forks_8 - forks_off wall %+.4f ms per tick; per fork %+.5f ms (budget %.2f ms per fork per tick)" % [diff, per_fork, BUDGET_MS_PER_FORK])
	var report_json := {"scope": "Headless CPU time per frame at --fixed-fps 60 (one physics tick per frame; dummy renderer). wall (primary) = time between process frames seen by this script: one whole frame including its physics tick. engine_physics = Performance.TIME_PHYSICS_PROCESS and engine_process = Performance.TIME_PROCESS, reference only (they do not separate cases headless).",
		"engine": Engine.get_version_info().string, "created_at": Time.get_datetime_string_from_system(true),
		"display_server": DisplayServer.get_name(), "rendering_method": RenderingServer.get_current_rendering_method(),
		"physics_ticks_per_second": Engine.physics_ticks_per_second, "warmup_frames": WARMUP_FRAMES, "measure_frames": MEASURE_FRAMES,
		"case_order": CASES, "cases": out, "forks": FORKS,
		"forks_8_minus_forks_off_wall_ms": snappedf(diff, 0.000001), "per_fork_ms_this_run": snappedf(per_fork, 0.000001),
		"forks_off_minus_empty_wall_ms": snappedf(control, 0.000001),
		"budget_ms_per_fork_per_tick": BUDGET_MS_PER_FORK, "conditions_held": ok,
		"verdict_note": "One run only. The verdict is made across three runs in three fresh processes (see TEST-REPORT.md, A9)."}
	var dir := ProjectSettings.globalize_path("res://../evidence")
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir + "/cost-ai-" + str(Time.get_unix_time_from_system()) + ".json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(report_json, "  "))
	file.close()
	print("COST evidence: ", path)
	print("COST AI: %d cases x %d frames after %d warm-up; conditions held: %s" % [CASES.size(), MEASURE_FRAMES, WARMUP_FRAMES, ok])
	quit(0 if ok else 1)
