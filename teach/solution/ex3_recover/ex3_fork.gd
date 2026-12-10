extends "res://common/fork_base.gd"
## Exercise 3 fork. Provided; you don't edit this file.
## Detection and Telegraph are provided. Stab, Retract and the cooldown in Idle run YOUR code
## (ex3_your_code.gd). Press R to restart the scene.

const Provided = preload("res://common/provided.gd")
const YourCode = preload("res://ex3_recover/ex3_your_code.gd")

func decide(b: Brain, dx: float) -> void:
	match b.state:
		Brain.IDLE:
			if YourCode.cooldown_over(b):
				Provided.detect(b, dx)
		Brain.TRACK:
			Provided.detect(b, dx)
		Brain.TELEGRAPH:
			Provided.telegraph(b)
		Brain.STAB:
			YourCode.step_stab(b)
		Brain.RETRACT:
			YourCode.step_retract(b)

func describe(b: Brain) -> String:
	if b.state == Brain.STAB:
		return YourCode.stab_part(b)
	return Brain.NAMES[b.state]
