extends "res://common/fork_base.gd"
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
