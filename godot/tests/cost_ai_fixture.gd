extends "res://game/session.gd"
## Test-only fixture for cost_ai.gd (CHANGE-BRIEF.md §4.7, Revision 1: "the cost measurement uses a test-only
## fixture with 8 reactive forks; Level 2 itself has 4"). It is the real session (state machine, player,
## camera, HUD, sound, music, contact checks, _advance_forks() at physics priority 10); only the level is
## different. _build_level() is overridden to build a short table with one plate under the jelly and, when
## `fork_count` is 8, eight REACTIVE forks whose centres are 135, 160, 185 and 210 px to each side of the
## jelly's spawn point. Every fork therefore has the jelly inside its 220 px detection band and outside its
## 125 px strike band, so all eight stay in Track every tick (the brief's worst case: "all tracking at once")
## and nothing strikes, which keeps the session in PLAYING for the whole measurement.
## Each fork gets a hidden debug view, as in Level 2 (debug view off). No game file is changed.

const SPAWN_X := 700.0
const FORK_OFFSETS := [-210.0, -185.0, -160.0, -135.0, 135.0, 160.0, 185.0, 210.0]

var fork_count := 0   # 0 = forks_off, 8 = forks_8; set by cost_ai.gd before the fixture enters the tree

func _build_level() -> void:
	var width := T.level_width()
	_add_solid(Rect2(-64, T.TABLE_TOP, width + 128, 200))   # table top: the floor
	_add_solid(Rect2(-64, -400, 64, 1120))                  # left end wall
	_add_solid(Rect2(width, -400, 64, 1120))                # right end wall
	var land_y := T.plate_landing_y()
	var half := T.plate_landing_half_width()
	var body := _add_solid(Rect2(SPAWN_X - half, land_y, half * 2.0, T.TABLE_TOP - land_y))
	plates.append({"index": 0, "left": SPAWN_X - T.plate_width() / 2.0, "center": SPAWN_X, "body": body})
	forks.append(null)   # forks[checkpoint 0]: no fork over the spawn plate, so no hold or restart call
	for i in range(fork_count):
		var reactive := Fork.new()
		reactive.position = Vector2(SPAWN_X + FORK_OFFSETS[i], land_y)
		add_child(reactive)
		reactive.setup_reactive(i + 1, func() -> bool: return state == State.PLAYING)
		forks.append(reactive)
		var view := AiDebugView.new()
		view.fork = reactive
		view.visible = false
		reactive.add_child(view)
		ai_debug_views.append(view)
	# The goal exists (the session checks it every PLAYING tick) but is far from the jelly.
	goal = _add_area(Rect2(T.dome_left() + 40.0, T.TABLE_TOP - 100.0, T.dome_width() - 80.0, 100.0), 16)
