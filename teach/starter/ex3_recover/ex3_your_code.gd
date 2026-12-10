extends RefCounted
## ==========================================================================================================
## EXERCISE 3 - RECOVER BEFORE ATTACKING AGAIN.  Your code goes in this file, and only in this file.
## ==========================================================================================================
## This scene's fork plays Track and Telegraph for you (see ex3_fork.gd). It calls, once per physics tick:
##   step_stab(b)       while in STAB (not on the tick the Stab starts)
##   stab_part(b)       during STAB, to show whether the tines are going "DOWN" or holding ("HOLD")
##   step_retract(b)    while in RETRACT (not on the tick the Retract starts)
##   cooldown_over(b)   on each IDLE tick (not on the tick Idle starts); detection runs only if it returns true
##   b.ticks      ticks in the current state: 0 on the tick the state starts, then 1, 2, 3 ...
##   b.cooldown   yours: how many Idle ticks to ignore the jelly for (b.enter() resets it to 0)
##   b.enter(s)   switch to state s (resets b.ticks and b.cooldown to 0)
## The rules:
##   Stab: DOWN_TICKS (7) ticks going down, then HOLD_TICKS (18) ticks held down: 25 ticks, then Retract.
##   Retract: UP_TICKS (17) ticks, then Idle.
##   After the Retract, the fork stays Idle for COOLDOWN_TICKS (48) ticks, Idle ticks 0 to 47, and ignores the
##   jelly even inside the strike band. On Idle tick 48 detection runs again.
## Check: GODOT_PROJECT=teach/<project> ./scripts/run-test.sh check_recovery.gd 60   (from the repository root)

const Brain = preload("res://common/brain.gd")
const DOWN_TICKS := 7
const HOLD_TICKS := 18
const UP_TICKS := 17
const COOLDOWN_TICKS := 48

@warning_ignore("unused_parameter")
static func step_stab(b: Brain) -> void:
	# TODO (Exercise 3): switch to Retract after 7 + 18 Stab ticks. Until you do, the fork stays in Stab.
	pass

@warning_ignore("unused_parameter")
static func stab_part(b: Brain) -> String:
	# TODO (Exercise 3): return "DOWN" for the first 7 Stab ticks, then "HOLD".
	return "STAB"

@warning_ignore("unused_parameter")
static func step_retract(b: Brain) -> void:
	# TODO (Exercise 3): switch to Idle after 17 Retract ticks, and start the 48-tick cooldown.
	pass

@warning_ignore("unused_parameter")
static func cooldown_over(b: Brain) -> bool:
	# TODO (Exercise 3): return false while the cooldown is running. Until you do, there is no cooldown.
	return true
