extends Node2D
## The fork: its update loop and its greybox drawing. Provided; you don't edit this file.
## Each physics tick it does three things, in this order:
##   1. SENSE   read where the jelly is: dx = horizontal distance from the jelly's centre to the fork's centre
##   2. DECIDE  run the state machine (each exercise's fork script chooses whose code runs in which state)
##   3. ACT     show the decision: raise or lower the tines, grow the shadow, write the state on screen
## The fork never moves the jelly, and the jelly never changes the fork's state.

const Brain = preload("res://common/brain.gd")
# Drawing only. The rules live in the decision code.
const DRAW_DETECT_PX := 220.0
const DRAW_STRIKE_PX := 125.0
const DRAW_TELEGRAPH_TICKS := 72
const DRAW_DOWN_TICKS := 7
const DRAW_UP_TICKS := 17
const RAISED_TIP_Y := -240.0   # tine tips when raised, relative to the plate (0 = touching it)
const TINE_SPAN := 200.0
const TINE_LENGTH := 120.0

@export var jelly_path: NodePath
var jelly: Node2D
var brain := Brain.new()
var dx := INF
var part := "IDLE"   # what the fork shows this tick: the state name, or DOWN / HOLD during the Stab

func _ready() -> void:
	process_physics_priority = 10   # after the jelly (priority 0) has moved in this tick
	jelly = get_node(jelly_path)

func _physics_process(_delta: float) -> void:
	dx = absf(jelly.global_position.x - global_position.x)   # 1. SENSE
	brain.ticks += 1
	decide(brain, dx)                                          # 2. DECIDE
	part = describe(brain)                                     # 3. ACT (drawn in _draw)
	queue_redraw()

func decide(_b: Brain, _dx: float) -> void:
	pass   # each exercise's fork script overrides this

func describe(b: Brain) -> String:
	return Brain.NAMES[b.state]

# ---- read-only queries (the on-screen display and the checks use only these)

func state_name() -> String:
	return Brain.NAMES[brain.state]

func ticks_in_state() -> int:
	return brain.ticks

func aim_count() -> int:
	return brain.aim

func cooldown_ticks() -> int:
	return brain.cooldown

func part_name() -> String:
	return part

func jelly_dx() -> float:
	return dx

# ---- drawing

func _tip_y() -> float:
	if brain.state == Brain.STAB:
		if part == "DOWN":
			var k := clampf(float(brain.ticks + 1) / float(DRAW_DOWN_TICKS), 0.0, 1.0)
			return lerpf(RAISED_TIP_Y, 0.0, k * k)
		if part == "HOLD":
			return 0.0
		return RAISED_TIP_Y / 2.0   # Stab without a DOWN / HOLD part yet (Exercise 3 not finished)
	if brain.state == Brain.RETRACT:
		var k := clampf(float(brain.ticks + 1) / float(DRAW_UP_TICKS), 0.0, 1.0)
		return lerpf(0.0, RAISED_TIP_Y, 1.0 - (1.0 - k) * (1.0 - k))
	return RAISED_TIP_Y

func _draw() -> void:
	# Bands: detection (220 px each side) and strike (125 px each side), on the floor.
	draw_rect(Rect2(-DRAW_DETECT_PX, -300.0, DRAW_DETECT_PX * 2.0, 300.0), Color(0.35, 0.75, 1.0, 0.10))
	draw_rect(Rect2(-DRAW_STRIKE_PX, -300.0, DRAW_STRIKE_PX * 2.0, 300.0), Color(1.0, 0.5, 0.2, 0.14))
	for x in [-DRAW_DETECT_PX, DRAW_DETECT_PX]:
		draw_line(Vector2(x, -300.0), Vector2(x, 0.0), Color(0.35, 0.75, 1.0, 0.7), 2.0)
	for x in [-DRAW_STRIKE_PX, DRAW_STRIKE_PX]:
		draw_line(Vector2(x, -300.0), Vector2(x, 0.0), Color(1.0, 0.5, 0.2, 0.7), 2.0)
	# Plate.
	draw_rect(Rect2(-100.0, -6.0, 200.0, 6.0), Color(0.85, 0.85, 0.82))
	# Shadow: grows through the Telegraph, full during the Stab.
	var shadow := 0.0
	if brain.state == Brain.TELEGRAPH:
		shadow = clampf(float(brain.ticks + 1) / float(DRAW_TELEGRAPH_TICKS), 0.0, 1.0)
	elif brain.state == Brain.STAB:
		shadow = 1.0
	if shadow > 0.0:
		var half := (TINE_SPAN / 2.0) * lerpf(0.25, 1.0, shadow)
		draw_rect(Rect2(-half, -10.0, half * 2.0, 8.0), Color(0.0, 0.0, 0.0, 0.25 + 0.45 * shadow))
	# Fork head: four tines and a bar, with the handle going up.
	var tip := _tip_y()
	var top := tip - TINE_LENGTH
	var colour := Color(0.75, 0.78, 0.82) if brain.state != Brain.TELEGRAPH else Color(1.0, 0.55, 0.45)
	for i in range(4):
		var x := -TINE_SPAN / 2.0 + 10.0 + i * (TINE_SPAN - 20.0) / 3.0
		draw_rect(Rect2(x - 7.0, top, 14.0, TINE_LENGTH), colour)
	draw_rect(Rect2(-TINE_SPAN / 2.0, top - 16.0, TINE_SPAN, 16.0), colour)
	draw_rect(Rect2(-12.0, top - 400.0, 24.0, 384.0), colour)
	# Line to the jelly while tracking.
	if brain.state == Brain.TRACK and is_instance_valid(jelly):
		draw_line(Vector2(0.0, top - 20.0), to_local(jelly.global_position) + Vector2(0.0, -22.0), Color(1.0, 0.95, 0.3, 0.9), 3.0)
	# State display.
	var font := ThemeDB.fallback_font
	var label := "%s   tick %d" % [part, brain.ticks]
	var info := "dx %d   aim %d/6   cooldown %d" % [roundi(dx) if dx < INF else -1, brain.aim, brain.cooldown]
	draw_string(font, Vector2(-160.0, -330.0), label, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 26, Color(1, 1, 1))
	draw_string(font, Vector2(-160.0, -304.0), info, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 18, Color(0.85, 0.85, 0.85))
