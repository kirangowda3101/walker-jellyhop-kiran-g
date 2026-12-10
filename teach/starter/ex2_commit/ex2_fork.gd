extends "res://common/fork_base.gd"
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
