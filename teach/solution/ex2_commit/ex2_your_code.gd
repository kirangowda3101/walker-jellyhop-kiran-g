extends RefCounted
## ==========================================================================================================
## EXERCISE 2 - COMMIT THE ATTACK.  Your code goes in this file, and only in this file.
## ==========================================================================================================
## The fork calls step_telegraph() once per physics tick while it is in TELEGRAPH (not on the tick the
## Telegraph starts). This scene's fork starts the Telegraph for you (see ex2_fork.gd).
##   b.ticks      ticks in the current state: 0 on the tick Telegraph starts, then 1, 2, 3 ... (the fork
##                adds 1 at the start of each tick, before calling you)
##   b.enter(s)   switch to state s (resets b.ticks to 0)
##   dx           where the jelly is, in pixels from the fork's centre
## The rule: the Telegraph lasts exactly TELEGRAPH_TICKS (72) physics ticks, ticks 0 to 71, and the Stab
## starts on tick 72, whatever the jelly does: it may stay, leave, or come back. The warning is a promise.
## Check: GODOT_PROJECT=teach/<project> ./scripts/run-test.sh check_telegraph.gd 60   (from the repository root)

const Brain = preload("res://common/brain.gd")
const DETECT_PX := 220.0
const TELEGRAPH_TICKS := 72

@warning_ignore("unused_parameter")
static func step_telegraph(b: Brain, dx: float) -> void:
	# Committed: dx is deliberately not used. Only the tick count decides.
	if b.ticks >= TELEGRAPH_TICKS:
		b.enter(Brain.STAB)
