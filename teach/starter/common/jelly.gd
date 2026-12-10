extends Node2D
## The greybox jelly. Provided; you don't edit this file.
## A / D or the arrow keys move it; R restarts the scene. It moves exactly 5 px per physics tick while a key
## is held, so every distance in the checks is exact. Its origin is its bottom centre.

const SPEED_PER_TICK := 5.0
const HALF_WIDTH := 26.0
const HEIGHT := 44.0
const MIN_X := 40.0
const MAX_X := 1240.0

func _enter_tree() -> void:
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("restart", [KEY_R])

func _add_action(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)

func _physics_process(_delta: float) -> void:
	# Physics priority 0 (the default): the jelly moves first in each tick, then the fork (priority 10) senses it.
	var direction := Input.get_axis("move_left", "move_right")
	position.x = clampf(position.x + direction * SPEED_PER_TICK, MIN_X, MAX_X)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()

func _draw() -> void:
	draw_rect(Rect2(-HALF_WIDTH, -HEIGHT, HALF_WIDTH * 2.0, HEIGHT), Color(0.45, 0.85, 0.6))
	draw_rect(Rect2(-HALF_WIDTH, -HEIGHT, HALF_WIDTH * 2.0, HEIGHT), Color(0.1, 0.25, 0.15), false, 2.0)
	draw_circle(Vector2(-9.0, -28.0), 4.0, Color(0.08, 0.08, 0.1))
	draw_circle(Vector2(9.0, -28.0), 4.0, Color(0.08, 0.08, 0.1))
	draw_line(Vector2(0.0, -HEIGHT), Vector2(0.0, 0.0), Color(1, 1, 1, 0.35), 1.0)   # its centre: dx is measured from here
