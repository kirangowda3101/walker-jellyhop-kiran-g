extends SceneTree
## Shared harness for the three exercise checks. This file is identical in teach/starter and teach/solution.
## How a check works:
##   - It first asserts Engine.physics_ticks_per_second == 60 (every rule counts physics ticks at 60 per second).
##   - It loads only its own exercise scene and drives the jelly with real key events
##     (Input.parse_input_event). A key event sent at the end of tick t is read by the jelly on tick t + 1.
##   - A sampler at physics priority 1000 (after the jelly at 0 and the fork at 10) records, every tick, what the
##     fork shows (its read-only queries) and the jelly's distance. It never calls your code and never changes
##     the fork or the jelly.
##   - It prints one PASS or FAIL line per assertion; after a FAIL, a MESSAGE line says what to fix.
##   - It exits with 1 if any assertion failed.

var title := "CHECK"
var checks := 0
var failures := 0
var scene: Node
var fork: Node2D
var jelly: Node2D
var rows: Dictionary = {}   # physics tick -> {state, part, ticks, aim, cooldown, dx}
var pending: Array = []     # [read_tick, keycode, pressed]
var last_trace := ""

class Sampler extends Node:
	var cb: Callable
	func _physics_process(_delta: float) -> void:
		cb.call()

func _initialize() -> void:
	call_deferred("_main")

func _main() -> void:
	var sampler := Sampler.new()
	sampler.process_physics_priority = 1000
	sampler.cb = _on_tick
	root.add_child(sampler)
	var ok := check("physics-ticks-per-second-is-60", Engine.physics_ticks_per_second == 60,
		"Engine.physics_ticks_per_second = %d" % Engine.physics_ticks_per_second,
		"Set physics/common/physics_ticks_per_second=60 in project.godot: every rule counts physics ticks at 60 per second.")
	if ok:
		await run()
	print("%s: %d checks, %d passed, %d failed" % [title, checks, checks - failures, failures])
	print("RESULT: %s" % ("PASS" if failures == 0 else "FAIL"))
	if is_instance_valid(scene):
		scene.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures > 0 else 0)

func run() -> void:
	pass   # each check overrides this

func check(id: String, passed: bool, observed: String, message: String) -> bool:
	checks += 1
	print("%s %s: %s" % ["PASS" if passed else "FAIL", id, observed])
	if not passed:
		failures += 1
		print("  MESSAGE: %s" % message)
	return passed

func now() -> int:
	return Engine.get_physics_frames()

func tick(n: int) -> void:
	for i in range(n):
		await physics_frame

func load_scene(path: String) -> void:
	## A fresh copy of the exercise scene, with no key held.
	if is_instance_valid(scene):
		scene.queue_free()
		await process_frame
	for code in [KEY_A, KEY_D]:
		_send(code, false)
	rows.clear()
	pending.clear()
	last_trace = ""
	scene = load(path).instantiate()
	root.add_child(scene)
	fork = scene.get_node("Fork")
	jelly = scene.get_node("Jelly")
	print("SCENE %s loaded on tick %d" % [path, now()])

func key_at(read_tick: int, code: Key, pressed: bool) -> void:
	## The jelly reads this key event on physics tick `read_tick` (it is sent at the end of read_tick - 1).
	pending.append([read_tick, code, pressed])

func _send(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _on_tick() -> void:
	if is_instance_valid(fork) and is_instance_valid(jelly):
		var row := {"state": fork.state_name(), "part": fork.part_name(), "ticks": fork.ticks_in_state(),
			"aim": fork.aim_count(), "cooldown": fork.cooldown_ticks(), "dx": absf(jelly.global_position.x - fork.global_position.x)}
		rows[now()] = row
		var trace := "%s aim=%d cooldown=%d" % [row.part, row.aim, row.cooldown]
		if trace != last_trace:
			print("TRACE tick %d: dx=%.0f %s (ticks in state %d)" % [now(), row.dx, trace, row.ticks])
			last_trace = trace
	var keep: Array = []
	for e in pending:
		if int(e[0]) == now() + 1:
			_send(e[1], e[2])
		elif int(e[0]) <= now():
			check("harness-key-event-sent-in-time", false, "key event for tick %d, now tick %d" % [e[0], now()],
				"This is a problem in the check itself, not in your code.")
		else:
			keep.append(e)
	pending = keep

# ---- reading the recorded ticks

func state_at(t: int) -> String:
	return str(rows.get(t, {}).get("state", "-"))

func dx_at(t: int) -> float:
	return float(rows.get(t, {}).get("dx", INF))

func first_state(state: String, from: int, to: int) -> int:
	## First recorded tick in [from, to] on which the fork is in `state`, or -1.
	for t in range(from, to + 1):
		if state_at(t) == state:
			return t
	return -1

func all_state(state: String, from: int, to: int) -> bool:
	for t in range(from, to + 1):
		if state_at(t) != state:
			return false
	return true
