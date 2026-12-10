extends SceneTree
## Shared harness for the A9 rule tests (test_a9_*.gd extend this file; it is not a test itself).
## CHANGE-BRIEF.md §4.5 rule for every headless test:
## - read-only queries only (phase(), warning(), harmless_in(k), the reactive getters, positions, session
##   state); never advance(), hold_raised(), restart_at_safe(), reset_cycle() or any transition, and never
##   an assignment to fork, jelly or session state;
## - the game moves only through the real loop; the jelly is driven by real key events
##   (Input.parse_input_event + flush, scheduled by physics tick, as test_a7_pins.gd does);
## - a per-tick sampler at physics priority 1000 (after the player 0, session 10 and effects driver 20);
## - the first assertion is Engine.physics_ticks_per_second == 60.
## Scripted input through the real game loop; this is not human playtesting.

const Game = preload("res://game/session.gd")
const Fork = preload("res://features/fork/fork.gd")
const T = preload("res://game/slice_tuning.gd")
const LEVEL2 := "res://game/level2.tscn"
const RIGHT := KEY_D
const LEFT := KEY_A
const JUMP := KEY_SPACE
const S := ["IDLE", "TRACK", "TELEGRAPH", "STAB", "RETRACT"]

var suite := "A9"
var checks := 0
var failures := 0
var game: Node2D
var hook: Node
var run_name := ""
var rows: Dictionary = {}      # physics tick -> row (see _sample)
var events: Array = []         # {tick, fork, name}: ai_event emissions, logged when they fire
var pending: Array = []        # [code, pressed, read_tick]
var held_keys: Dictionary = {}
var on_tick: Callable          # optional per-tick extra sampler for a test (read only)
var quiet := false             # true: no TICK lines (long runs)

class TickHook extends Node:
	var cb: Callable
	func _physics_process(_delta: float) -> void:
		cb.call()

func _initialize() -> void:
	call_deferred("_main")

func _main() -> void:
	hook = TickHook.new()
	hook.process_physics_priority = 1000
	hook.cb = _on_tick
	root.add_child(hook)
	var cfg := ConfigFile.new()
	cfg.load("res://project.godot")
	check("precondition-physics-ticks-per-second-60", Engine.physics_ticks_per_second == 60,
		"Engine.physics_ticks_per_second=%d; project.godot physics/common/physics_ticks_per_second=%s" % [
		Engine.physics_ticks_per_second, str(cfg.get_value("physics", "common/physics_ticks_per_second", "absent"))])
	# The rule checks compare against the tuning block (T.AI_*), so pin that block to the brief's literal values
	# (CHANGE-BRIEF.md §4.3 and Revision 1). Without this, a drifted tuning value would pass every rule test.
	check("brief-values-pinned", T.AI_DETECT_PX == 220.0 and T.AI_STRIKE_PX == 125.0 and T.AI_AIM_TICKS == 6
		and T.AI_TELEGRAPH_TICKS == 72 and T.AI_COOLDOWN_TICKS == 48 and T.ticks(T.STRIKE_DOWN) == 7
		and T.ticks(T.STRIKE_HOLD) == 18 and T.ticks(T.STRIKE_UP) == 17,
		"detect %.1f (220) strike %.1f (125) aim %d (6) telegraph %d (72) cooldown %d (48) down %d (7) hold %d (18) up %d (17)" % [
		T.AI_DETECT_PX, T.AI_STRIKE_PX, T.AI_AIM_TICKS, T.AI_TELEGRAPH_TICKS, T.AI_COOLDOWN_TICKS,
		T.ticks(T.STRIKE_DOWN), T.ticks(T.STRIKE_HOLD), T.ticks(T.STRIKE_UP)])
	if failures == 0:
		await run()
	await finish()

func run() -> void:
	pass   # overridden by each test

func finish() -> void:
	print("%s: %d checks / %d failures" % [suite, checks, failures])
	run_name = ""
	if is_instance_valid(game):
		game.queue_free()
	for i in range(5):
		await process_frame
	quit(1 if failures else 0)

func check(id: String, passed: bool, observed: String) -> bool:
	checks += 1
	if not passed:
		failures += 1
	print("%s %s: %s" % ["PASS" if passed else "FAIL", id, observed])
	return passed

func now() -> int:
	return Engine.get_physics_frames()

# ---------------------------------------------------------------- game

func start_level2(name: String) -> void:
	## A fresh Level 2 (level2.tscn instantiated, as a player opens it), in INTRO.
	await end_run()
	rows.clear()
	events.clear()
	pending.clear()
	held_keys.clear()
	game = load(LEVEL2).instantiate()
	root.add_child(game)
	run_name = name
	for f in reactive_forks():
		var idx: int = f.plate_index
		f.ai_event.connect(func(n: String) -> void:
			events.append({"tick": now(), "fork": idx, "name": n})
			print("EVENT %s tick=%d fork=%d name=%s" % [run_name, now(), idx, n]))
	print("RUN %s start_tick=%d level=%d" % [name, now(), game.level])

func end_run() -> void:
	for code in held_keys.keys():
		if held_keys[code]:
			send(code, false)
	held_keys.clear()
	run_name = ""
	if is_instance_valid(game):
		game.queue_free()
		await process_frame
		await process_frame
	game = null

func reactive_forks() -> Array:
	var out: Array = []
	if is_instance_valid(game):
		for f in game.forks:
			if f and f.mode == Fork.Mode.REACTIVE:
				out.append(f)
	return out

func fork(i: int) -> Node2D:
	return game.forks[i]

func skip_intro() -> int:
	## A real Enter press in INTRO (any key skips the pan). Returns the first PLAYING tick.
	await tick(2)
	tap(KEY_ENTER)
	var t: int = await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 30)
	await tick(3)
	return t

# ---------------------------------------------------------------- input (real key events only)

func send(code: Key, pressed: bool) -> void:
	## The game's InputMap holds InputEventKey events with physical_keycode (session.gd _setup_input).
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	# Applied now (end of this physics frame), read by the player on the next physics frame.
	Input.flush_buffered_events()
	print("INPUT %s tick=%d key=%s pressed=%s" % [run_name, now(), OS.get_keycode_string(code), pressed])

func key_at(read_tick: int, code: Key, pressed: bool) -> void:
	## Schedules a key event to be read on physics frame read_tick (sent at the end of read_tick - 1).
	if now() > read_tick - 1:
		check("harness-input-scheduled-in-time", false, "read_tick %d now %d" % [read_tick, now()])
	pending.append([code, pressed, read_tick])

func hold(code: Key) -> void:
	## Called at the start of a frame: the key is read as pressed from the next frame.
	held_keys[code] = true
	key_at(now() + 1, code, true)

func release(code: Key) -> void:
	held_keys[code] = false
	key_at(now() + 1, code, false)

func tap(code: Key) -> void:
	key_at(now() + 1, code, true)
	key_at(now() + 3, code, false)

func tick(n: int = 1) -> void:
	for i in range(n):
		await physics_frame

func wait_until(cond: Callable, max_ticks: int) -> int:
	## Waits until cond() holds on the live game after a completed tick; returns that tick, or -1.
	for i in range(max_ticks):
		await physics_frame
		if cond.call():
			return now() - 1
	return -1

# ---------------------------------------------------------------- per-tick sampler (priority 1000, read only)

func _on_tick() -> void:
	if run_name != "" and is_instance_valid(game) and game.player != null:
		_sample()
		if on_tick.is_valid():
			on_tick.call()
	var keep: Array = []
	for e in pending:
		if int(e[2]) == now() + 1:
			send(e[0], e[1])
		elif int(e[2]) <= now():
			check("harness-input-sent-in-time", false, "read_tick %d now %d" % [e[2], now()])
		else:
			keep.append(e)
	pending = keep

func _sample() -> void:
	var p = game.player
	var t := now()
	var row := {"tick": t, "state": game.state, "x": p.position.x, "y": p.position.y, "floor": p.is_on_floor(),
		"checkpoint": game.checkpoint, "forks": {}}
	var parts: Array[String] = []
	for f in reactive_forks():
		var fr := {"ai": f.ai_state(), "n": f.ticks_in_state(), "aim": f.aim_count(), "cool": f.cooldown_left(),
			"held": f.is_held(), "pending": f.is_hold_pending(), "warning": f.warning(), "phase": f.phase(),
			"dx": f.jelly_dx(), "announced": f.announced, "on_screen": game.shadow_on_screen(f),
			"jelly_plate": game.jelly_plate}
		row.forks[f.plate_index] = fr
		parts.append("f%d=%s/%d/a%d/c%d%s%s w=%.4f dx=%.1f" % [f.plate_index, S[fr.ai], fr.n, fr.aim, fr.cool,
			"/H" if fr.held else "", "/P" if fr.pending else "", fr.warning, fr.dx])
	rows[t] = row
	if not quiet:
		print("TICK %s t=%d st=%s x=%.2f y=%.2f floor=%s cp=%d | %s" % [run_name, t, Game.State.keys()[row.state],
			row.x, row.y, row.floor, row.checkpoint, " ".join(parts)])

func fr(t: int, i: int) -> Dictionary:
	## Fork i's sampled row on tick t ({} if not sampled).
	return rows.get(t, {}).get("forks", {}).get(i, {})

func first_tick(from: int, to: int, cond: Callable) -> int:
	for t in range(from, to + 1):
		if rows.has(t) and cond.call(rows[t]):
			return t
	return -1

func last_tick() -> int:
	var m := -1
	for t in rows:
		m = maxi(m, t)
	return m

# ---------------------------------------------------------------- routes (closed loop on read-only positions)

func px() -> float:
	return game.player.position.x

func on_floor() -> bool:
	return game.player.is_on_floor()

func center(i: int) -> float:
	return game.plates[i].center

func hop_right_to(i: int) -> int:
	## From the plate before i: run right, hop at center(i-1) + 70, land on plate i, stop. Returns the landing tick.
	hold(RIGHT)
	await wait_until(func() -> bool: return px() >= center(i - 1) + 70.0 and on_floor(), 400)
	tap(JUMP)
	await tick(4)
	var landed: int = await wait_until(func() -> bool: return on_floor() and absf(px() - center(i)) < 124.0, 120)
	release(RIGHT)
	return landed

func hop_left_to(i: int) -> int:
	## From plate i+1: run left, hop at center(i+1) - 50, land on plate i, stop. Returns the landing tick.
	hold(LEFT)
	await wait_until(func() -> bool: return px() <= center(i + 1) - 50.0 and on_floor(), 400)
	tap(JUMP)
	await tick(4)
	var landed: int = await wait_until(func() -> bool: return on_floor() and absf(px() - center(i)) < 124.0, 120)
	release(LEFT)
	return landed

func hop_to_p1_left_side(release_right: bool = true) -> int:
	## From P0: run right, hop at center(0) + 30, land on P1 near its left rim (x ~ 520). P1's Telegraph starts
	## around the landing. Returns the landing tick. With release_right = false, D stays held.
	hold(RIGHT)
	await wait_until(func() -> bool: return px() >= center(0) + 30.0 and on_floor(), 400)
	tap(JUMP)
	await tick(4)
	var landed: int = await wait_until(func() -> bool: return on_floor(), 120)
	if release_right:
		release(RIGHT)
	return landed

func walk_off_p1_into_sauce() -> int:
	## From P0 with D held throughout: hop onto P1, walk on and off P1's right rim into the sauce of gap 2.
	## The checkpoint becomes P1. Returns the splat tick (first tick sampled in SPLAT).
	await hop_to_p1_left_side(false)
	var s: int = await wait_until(func() -> bool: return game.state != Game.State.PLAYING, 200)
	release(RIGHT)
	return s

func bait_p2_into_sauce() -> int:
	## R7(c) route: hop onto P1 (checkpoint P1), run across it, hop from center(1) + 118 toward P2, reverse
	## (A) on the first tick the jelly is in P2's strike band, and fall back into the sauce of gap 2 while P2
	## telegraphs. Returns the splat tick, or -1.
	hold(RIGHT)
	await wait_until(func() -> bool: return px() >= center(0) + 70.0 and on_floor(), 400)
	tap(JUMP)
	await tick(4)
	await wait_until(func() -> bool: return on_floor(), 120)
	await wait_until(func() -> bool: return px() >= center(1) + 118.0 or not on_floor(), 200)
	tap(JUMP)
	await wait_until(func() -> bool: return fork(2).jelly_dx() <= T.AI_STRIKE_PX, 60)
	release(RIGHT)
	hold(LEFT)
	var s: int = await wait_until(func() -> bool: return game.state != Game.State.PLAYING or (on_floor() and px() > center(2) - 124.0), 80)
	release(LEFT)
	return s if rows.has(s) and rows[s].state == Game.State.SPLAT else -1

func win_route() -> int:
	## Hold D through the whole of Level 2 and hop from each plate at its centre + 70 px. Returns the
	## first tick sampled in a state other than PLAYING (WON on success).
	hold(RIGHT)
	var st := {"plate": 0}
	var end: int = await wait_until(func() -> bool:
		if game.state != Game.State.PLAYING:
			return true
		if on_floor() and st.plate < 5 and px() >= center(st.plate) + 70.0:
			tap(JUMP)
			st.plate += 1
		return false, 1500)
	release(RIGHT)
	return end

# ---------------------------------------------------------------- trace helpers (read the sampled rows only)

func ai_at(t: int, i: int) -> int:
	return int(fr(t, i).get("ai", -1))

func entries(i: int, state: int, from: int = 0, to: int = 1 << 30) -> Array:
	## Ticks on which fork i is first sampled in `state` (the previous sampled tick shows another state).
	var out: Array = []
	var ts: Array = rows.keys()
	ts.sort()
	for t in ts:
		if t < from or t > to:
			continue
		if ai_at(t, i) == state and rows.has(t - 1) and ai_at(t - 1, i) != state:
			out.append(t)
	return out

func run_length(i: int, start: int, state: int) -> int:
	## Consecutive sampled ticks from `start` on which fork i is in `state`.
	var k := 0
	while rows.has(start + k) and ai_at(start + k, i) == state:
		k += 1
	return k

func in_band(t: int, i: int, px_band: float) -> bool:
	return float(fr(t, i).get("dx", INF)) <= px_band

func playing(t: int) -> bool:
	return rows.has(t) and rows[t].state == Game.State.PLAYING
