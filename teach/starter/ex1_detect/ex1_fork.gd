extends "res://common/fork_base.gd"
## Exercise 1 fork. Provided; you don't edit this file.
## In Idle and Track it runs YOUR detection code (ex1_your_code.gd). Telegraph is where this exercise ends:
## the fork then stays in Telegraph (Exercise 2 makes it strike). Press R to restart the scene.

const YourCode = preload("res://ex1_detect/ex1_your_code.gd")

func decide(b: Brain, dx: float) -> void:
	if b.state == Brain.IDLE or b.state == Brain.TRACK:
		YourCode.detect(b, dx)
