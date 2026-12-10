extends "res://tests/check_base.gd"
## Exercise 3 check: seven ticks of descent, eighteen of hold, seventeen of retract and forty-eight of cooldown,
## each transition, and no tracking or new Telegraph during the cooldown (CHANGE-BRIEF.md §5, Exercise 3).
## Identical in teach/starter and teach/solution. Run from the repository root:
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_recovery.gd 60
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_recovery.gd 60
## Route: the jelly walks to dx 120 (inside the 125 px strike band) and stands there for the whole run, so a
## fork that ignores its cooldown reacts at once. Expected, from the Stab start S:
##   Stab S..S+24 (DOWN on S..S+6, HOLD on S+7..S+24), Retract S+25..S+41, Idle I = S+42 for 48 ticks
##   (I..I+47), Track on I+48 (the jelly is already in the strike band, so that tick counts as aim 1),
##   Telegraph on I+53.

const SCENE := "res://ex3_recover/ex3_recover.tscn"
const MSG_COOLDOWN := "The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires."

func run() -> void:
	title = "CHECK RECOVERY (Exercise 3)"
	await load_scene(SCENE)
	await tick(5)
	var s := now()
	key_at(s + 1, KEY_D, true)
	key_at(s + 46, KEY_D, false)
	await tick(250)
	var last := now() - 1

	var tel := first_state("TELEGRAPH", s, last)
	var st := first_state("STAB", maxi(tel, s), last) if tel >= 0 else -1
	if not check("provided-detection-and-telegraph-reach-stab", tel >= 0 and st == tel + 72,
			"Telegraph from %s, Stab from %s (expected Telegraph + 72)" % [_rel(tel, s, "s"), _rel(st, s, "s")],
			"This is a problem in the provided code or the check, not in your code."):
		return

	var parts: Array = []
	var parts_ok := true
	for k in range(25):
		var want := "DOWN" if k < 7 else "HOLD"
		var got := str(rows.get(st + k, {}).get("part", "-"))
		parts_ok = parts_ok and got == want and state_at(st + k) == "STAB"
		if parts.is_empty() or parts.back()[0] != got:
			parts.append([got, 0])
		parts.back()[1] += 1
	check("stab-7-ticks-down-then-18-ticks-hold", parts_ok,
		"Stab ticks S..S+24 show %s (expected DOWN x7, HOLD x18)" % [_runs(parts)],
		"The Stab must show 7 ticks going down (DOWN), then 18 ticks held down (HOLD). stab_part() decides which, from the ticks in Stab.")

	var stab_run := 0
	while state_at(st + stab_run) == "STAB":
		stab_run += 1
	var r0 := st + stab_run if state_at(st + stab_run) == "RETRACT" else -1
	var msg_stab := "Stab lasted %d ticks; it must last 25 (7 down + 18 hold), then switch to Retract." % stab_run
	if state_at(st + stab_run) == "-":
		msg_stab = "The fork never left Stab. After 25 Stab ticks (7 down + 18 hold), switch to Retract."
	check("stab-lasts-25-ticks-then-retract", stab_run == 25 and r0 == st + 25,
		"Stab for %d ticks from S = s+%d; then %s" % [stab_run, st - s, state_at(st + stab_run)], msg_stab)

	var i0 := -1
	var retract_run := 0
	if r0 >= 0:
		while state_at(r0 + retract_run) == "RETRACT":
			retract_run += 1
		if state_at(r0 + retract_run) == "IDLE":
			i0 = r0 + retract_run
	var msg_retract := "The fork never reached Retract, so the Retract could not be checked."
	if r0 >= 0 and state_at(r0 + retract_run) == "-":
		msg_retract = "The fork never left Retract. After 17 Retract ticks, switch to Idle."
	elif r0 >= 0:
		msg_retract = "Retract lasted %d ticks, then %s; it must last 17 ticks, then switch to Idle." % [retract_run, state_at(r0 + retract_run)]
	check("retract-lasts-17-ticks-then-idle", r0 >= 0 and retract_run == 17 and i0 == r0 + 17,
		"Retract for %d ticks from %s; then %s" % [retract_run, _rel(r0, st, "S"), state_at(r0 + retract_run) if r0 >= 0 else "-"], msg_retract)

	var idle_run := 0
	var in_band := true
	if i0 >= 0:
		while state_at(i0 + idle_run) == "IDLE" and idle_run < 200:
			idle_run += 1
		for t in range(i0, i0 + 48):
			in_band = in_band and dx_at(t) <= 125.0
	var msg_cool := "The fork never went back to Idle after the attack, so the cooldown could not be checked."
	if i0 >= 0 and idle_run < 48:
		msg_cool = MSG_COOLDOWN
	check("cooldown-idle-48-ticks-ignoring-the-jelly", i0 >= 0 and idle_run >= 48 and in_band,
		"Idle from I = %s for %d ticks, then %s, with the jelly in the strike band (dx <= 125) on Idle ticks 0..47: %s" % [
		_rel(i0, st, "S"), idle_run, state_at(i0 + idle_run) if i0 >= 0 else "-", in_band], msg_cool)

	var msg_again := "The fork never went back to Idle after the attack, so the end of the cooldown could not be checked."
	if i0 >= 0 and idle_run > 48:
		msg_again = "The cooldown lasted %d ticks. The fork must react again on Idle tick 48 (Idle ticks 0 to 47 ignore the jelly)." % idle_run
	elif i0 >= 0 and idle_run < 48:
		msg_again = "The fork reacted on Idle tick %d; it must react again on Idle tick 48, not before." % idle_run
	check("reacts-again-on-idle-tick-48", i0 >= 0 and idle_run == 48 and state_at(i0 + 48) == "TRACK" and first_state("TELEGRAPH", i0, last) == i0 + 53,
		"Idle tick 48 (%s): %s; next Telegraph %s (expected I+53)" % [_rel(i0 + 48, st, "S") if i0 >= 0 else "-", state_at(i0 + 48) if i0 >= 0 else "-",
		_rel(first_state("TELEGRAPH", i0, last), i0, "I") if i0 >= 0 else "-"], msg_again)

func _runs(parts: Array) -> String:
	var out: Array[String] = []
	for p in parts:
		out.append("%s x%d" % [p[0], p[1]])
	return ", ".join(out)

func _rel(t: int, base: int, name: String) -> String:
	return "none" if t < 0 else "%s+%d" % [name, t - base]
