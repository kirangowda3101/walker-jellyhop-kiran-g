extends Node2D
## A9 R11 debug view (Level 2 only, toggled with F3, hidden by default). One per reactive fork, as a
## child of the fork, so (0, 0) is the plate's landing surface at the plate centre.
## Shows the detection band (220 px) and strike band (125 px), the state name and ticks in state, the aim
## count and the cooldown, and a line to the jelly while in Track. It only reads the fork through its
## getters; it never writes fork, jelly or session state.

const T = preload("res://game/slice_tuning.gd")
const DETECT_COLOR := Color(0.35, 0.75, 1.0, 0.16)
const STRIKE_COLOR := Color(1.0, 0.45, 0.2, 0.22)
const LINE_COLOR := Color(1.0, 0.95, 0.3, 0.9)
const INK := Color("fff6ea")
const OUTLINE := Color("1b1716")
const BAND_TOP := -260.0      # the bands are drawn from this height down to the table
const BAND_BOTTOM := 30.0

var fork: Node2D

func _ready() -> void:
	z_as_relative = false
	z_index = 50

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _band(half: float, color: Color) -> void:
	draw_rect(Rect2(-half, BAND_TOP, half * 2.0, BAND_BOTTOM - BAND_TOP), color, true)
	draw_line(Vector2(-half, BAND_TOP), Vector2(-half, BAND_BOTTOM), Color(color, 0.9), 2.0)
	draw_line(Vector2(half, BAND_TOP), Vector2(half, BAND_BOTTOM), Color(color, 0.9), 2.0)

func _text(text: String, at: Vector2, size_px: int) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x
	var p := at - Vector2(w / 2.0, 0.0)
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 6, OUTLINE)
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, INK)

func _draw() -> void:
	if not is_instance_valid(fork):
		return
	_band(T.AI_DETECT_PX, DETECT_COLOR)
	_band(T.AI_STRIKE_PX, STRIKE_COLOR)
	var label := "%s %d" % [fork.ai_state_name(), fork.ticks_in_state()]
	if fork.is_held():
		label += " (held)"
	elif fork.is_hold_pending():
		label += " (hold after attack)"
	_text(label, Vector2(0.0, BAND_TOP - 34.0), 22)
	_text("aim %d/%d   cooldown %d" % [fork.aim_count(), T.AI_AIM_TICKS, fork.cooldown_left()], Vector2(0.0, BAND_TOP - 10.0), 18)
	if fork.ai_state() == fork.AiState.TRACK and is_instance_valid(fork.target):
		var jelly: Vector2 = to_local(fork.target.global_position) + Vector2(0.0, -29.0)
		draw_line(Vector2(0.0, BAND_TOP + 20.0), jelly, LINE_COLOR, 3.0)
		_text("dx %d" % roundi(fork.jelly_dx()), jelly + Vector2(0.0, -40.0), 18)
