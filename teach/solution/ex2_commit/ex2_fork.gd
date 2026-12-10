extends "res://common/fork_base.gd"
## Exercise 2 fork. Provided; you don't edit this file.
## Idle and Track run the provided detection; Telegraph runs YOUR countdown (ex2_your_code.gd). Stab is where
## this exercise ends: the fork then stays down (Exercise 3 brings it back up). Press R to restart the scene.

const Provided = preload("res://common/provided.gd")
const YourCode = preload("res://ex2_commit/ex2_your_code.gd")

func decide(b: Brain, dx: float) -> void:
	match b.state:
		Brain.IDLE, Brain.TRACK:
			Provided.detect(b, dx)
		Brain.TELEGRAPH:
			YourCode.step_telegraph(b, dx)
