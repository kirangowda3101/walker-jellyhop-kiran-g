extends RefCounted
## The fork's memory: which state it is in, and its counters. Provided; you don't edit this file.
## Idle -> Track -> Telegraph -> Stab -> Retract -> Idle.

enum { IDLE, TRACK, TELEGRAPH, STAB, RETRACT }
const NAMES := ["IDLE", "TRACK", "TELEGRAPH", "STAB", "RETRACT"]

var state: int = IDLE
## Ticks in the current state: 0 on the tick the state is entered. The fork adds 1 at the start of every
## physics tick, before it calls the decision code, so on the k-th tick of a state `ticks` reads k.
var ticks: int = 0
## Consecutive ticks with the jelly in the strike band, while tracking (Exercise 1).
var aim: int = 0
## How many Idle ticks to ignore the jelly for after an attack (Exercise 3).
var cooldown: int = 0

func enter(new_state: int) -> void:
	## Switch state. Resets ticks, aim and cooldown to 0; set any of them after calling this if you need to.
	state = new_state
	ticks = 0
	aim = 0
	cooldown = 0
