extends "res://common/fork_base.gd"
## ==========================================================================================================
## SCRIPTED SCAFFOLDING - not part of the technique. It reaches Telegraph by a fixed rig so this exercise works
## even if Exercise 1 isn't done; real detection is Exercise 1.
## Why it looks different from Exercise 1 on screen:
##   - Track starts only when the jelly reaches the orange strike band (125 px), not the blue detection band
##     (220 px), because the rig has no detection band.
##   - The aim display stays 0, because the rig doesn't count consecutive ticks; it starts the Telegraph a fixed
##     5 ticks after Track starts. That is the same tick Exercise 1's rule gives when the jelly walks straight in
##     and stays (the Track tick counts as aim 1, so the 6th strike-band tick is Track + 5).
## The state display shows "scripted setup" while the rig is in control.
## ==========================================================================================================
## Exercise 2 fork. Provided; you don't edit this file.
## Telegraph runs YOUR countdown (ex2_your_code.gd). Stab is where this exercise ends: the fork then stays down
## (Exercise 3 brings it back up). Press R to restart the scene.
##
## Before the Telegraph, this scene runs a fixed rig, not the Exercise 1 rules: it doesn't use the detection band,
## never goes back to Idle, and doesn't count consecutive ticks. The first tick the jelly is inside the strike
## band, the rig shows Track, and RIG_TRACK_TICKS ticks later it starts the Telegraph, whatever the jelly does.

const YourCode = preload("res://ex2_commit/ex2_your_code.gd")
const RIG_BAND_PX := 125.0
const RIG_TRACK_TICKS := 5

var clock := 0              # this fork's own tick clock
var telegraph_on := -1      # the clock tick on which the rig starts the Telegraph

func decide(b: Brain, dx: float) -> void:
	clock += 1
	match b.state:
		Brain.IDLE:
			if dx <= RIG_BAND_PX:
				b.enter(Brain.TRACK)
				telegraph_on = clock + RIG_TRACK_TICKS
		Brain.TRACK:
			if clock == telegraph_on:
				b.enter(Brain.TELEGRAPH)
		Brain.TELEGRAPH:
			YourCode.step_telegraph(b, dx)

func _draw() -> void:
	super._draw()
	if brain.state == Brain.IDLE or brain.state == Brain.TRACK:   # the states the rig drives in this scene
		draw_string(ThemeDB.fallback_font, Vector2(-160.0, -282.0), "scripted setup", HORIZONTAL_ALIGNMENT_CENTER, 320.0, 16, Color(1.0, 0.85, 0.4))
