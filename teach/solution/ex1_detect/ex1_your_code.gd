extends RefCounted
## ==========================================================================================================
## EXERCISE 1 - DETECT THE JELLY.  Your code goes in this file, and only in this file.
## ==========================================================================================================
## The fork calls detect() once per physics tick while it is in IDLE or TRACK, after the jelly has moved in
## that tick. `dx` is the horizontal distance from the jelly's centre to the fork's centre, in pixels.
##   b.state      the current state: Brain.IDLE, Brain.TRACK, Brain.TELEGRAPH, ...
##   b.aim        your counter: consecutive ticks with the jelly in the strike band
##   b.enter(s)   switch to state s (this also resets b.ticks and b.aim to 0)
## The rules:
##   Idle  -> Track      on the first tick dx <= DETECT_PX.
##   Track -> Idle       on the first tick dx >  DETECT_PX.
##   In Track, count the consecutive ticks with dx <= STRIKE_PX; leaving the strike band resets the count.
##   The Idle -> Track tick already counts as 1 if the jelly is in the strike band on that tick.
##   Track -> Telegraph  on the AIM_TICKS-th (6th) consecutive strike-band tick.
## Check: GODOT_PROJECT=teach/<project> ./scripts/run-test.sh check_detection.gd 60   (from the repository root)

const Brain = preload("res://common/brain.gd")
const DETECT_PX := 220.0
const STRIKE_PX := 125.0
const AIM_TICKS := 6

static func detect(b: Brain, dx: float) -> void:
	if b.state == Brain.IDLE:
		if dx <= DETECT_PX:
			b.enter(Brain.TRACK)
			if dx <= STRIKE_PX:
				b.aim = 1
	elif b.state == Brain.TRACK:
		if dx > DETECT_PX:
			b.enter(Brain.IDLE)
			return
		if dx <= STRIKE_PX:
			b.aim += 1
		else:
			b.aim = 0
		if b.aim >= AIM_TICKS:
			b.enter(Brain.TELEGRAPH)
