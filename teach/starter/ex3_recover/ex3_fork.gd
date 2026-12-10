extends "res://common/fork_base.gd"
## ==========================================================================================================
## SCRIPTED SCAFFOLDING - not part of the technique. It reaches Telegraph by a fixed rig so this exercise works
## even if Exercise 1 isn't done; real detection is Exercise 1. It also starts the Stab from a fixed schedule,
## so this exercise works even if Exercise 2 isn't done; the real countdown is Exercise 2.
## Why it looks different from Exercise 1 on screen:
##   - Track starts only when the jelly reaches the orange strike band (125 px), not the blue detection band
##     (220 px), because the rig has no detection band.
##   - The aim display stays 0, because the rig doesn't count consecutive ticks; it starts the Telegraph a fixed
##     5 ticks after Track starts. That is the same tick Exercise 1's rule gives when the jelly walks straight in
##     and stays (the Track tick counts as aim 1, so the 6th strike-band tick is Track + 5).
## The state display shows "scripted setup" while the rig is in control (Track and Telegraph).
## ==========================================================================================================
## Exercise 3 fork. Provided; you don't edit this file.
## Stab, Retract and the cooldown in Idle run YOUR code (ex3_your_code.gd). Press R to restart the scene.
##
## Before the Stab, this scene runs a fixed rig, not the Exercise 1 or Exercise 2 answers: when the cooldown is
## over and the jelly is inside the strike band, the rig schedules one whole attack on this fork's own clock
## (Track now, Telegraph RIG_TRACK_TICKS later, Stab RIG_TELEGRAPH_TICKS after that) and then plays that
## schedule, whatever the jelly does. It doesn't use the detection band or count consecutive ticks.

const YourCode = preload("res://ex3_recover/ex3_your_code.gd")
const RIG_BAND_PX := 125.0
const RIG_TRACK_TICKS := 5
const RIG_TELEGRAPH_TICKS := 72

var clock := 0              # this fork's own tick clock
var telegraph_on := -1      # the clock tick on which the rig starts the Telegraph
var stab_on := -1           # the clock tick on which the rig starts the Stab

func decide(b: Brain, dx: float) -> void:
	clock += 1
	match b.state:
		Brain.IDLE:
			if YourCode.cooldown_over(b) and dx <= RIG_BAND_PX:
				b.enter(Brain.TRACK)
				telegraph_on = clock + RIG_TRACK_TICKS
				stab_on = telegraph_on + RIG_TELEGRAPH_TICKS
		Brain.TRACK:
			if clock == telegraph_on:
				b.enter(Brain.TELEGRAPH)
		Brain.TELEGRAPH:
			if clock == stab_on:
				b.enter(Brain.STAB)
		Brain.STAB:
			YourCode.step_stab(b)
		Brain.RETRACT:
			YourCode.step_retract(b)

func describe(b: Brain) -> String:
	if b.state == Brain.STAB:
		return YourCode.stab_part(b)
	return Brain.NAMES[b.state]

func _draw() -> void:
	super._draw()
	if brain.state == Brain.TRACK or brain.state == Brain.TELEGRAPH:   # the states the rig drives in this scene
		draw_string(ThemeDB.fallback_font, Vector2(-160.0, -282.0), "scripted setup", HORIZONTAL_ALIGNMENT_CENTER, 320.0, 16, Color(1.0, 0.85, 0.4))
