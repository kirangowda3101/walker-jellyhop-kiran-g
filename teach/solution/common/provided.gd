extends RefCounted
## Provided working code for Exercises 2 and 3 (CHANGE-BRIEF.md §5: Exercise 2 provides working detection;
## Exercise 3 provides working detection and Telegraph). You don't edit this file.

const Brain = preload("res://common/brain.gd")
const DETECT_PX := 220.0
const STRIKE_PX := 125.0
const AIM_TICKS := 6
const TELEGRAPH_TICKS := 72

static func detect(b: Brain, dx: float) -> void:
	## Idle <-> Track, and Track -> Telegraph after 6 consecutive strike-band ticks.
	if b.state == Brain.IDLE:
		if dx <= DETECT_PX:
			b.enter(Brain.TRACK)
			if dx <= STRIKE_PX:
				b.aim = 1   # this tick already counts when the jelly is in the strike band
	elif b.state == Brain.TRACK:
		if dx > DETECT_PX:
			b.enter(Brain.IDLE)
			return
		b.aim = b.aim + 1 if dx <= STRIKE_PX else 0
		if b.aim >= AIM_TICKS:
			b.enter(Brain.TELEGRAPH)

static func telegraph(b: Brain) -> void:
	## The committed warning: Stab on Telegraph tick 72, whatever the jelly does.
	if b.ticks >= TELEGRAPH_TICKS:
		b.enter(Brain.STAB)
