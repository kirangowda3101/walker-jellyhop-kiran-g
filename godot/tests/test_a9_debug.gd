extends "res://tests/a9_base.gd"
## A9 R11 Debug view (CHANGE-BRIEF.md §4.3, §4.5; Revision 1: Level 2 only): F3 (toggle_ai_debug, off by
## default) flips the visibility of each reactive fork's debug view, and the state trace is the same with
## the view on and off. Two runs of the same scripted route; run B presses F3 (in the intro and at the
## end) and has the view on throughout play. Whether the view shows the decision is a human check.
## Run: scripts/run-test.sh test_a9_debug.gd 60

func run() -> void:
	suite = "A9 DEBUG"
	var md5_off := await _route("off", false)
	var md5_on := await _route("on", true)
	check("R11-state-trace-md5-same-debug-on-and-off", md5_off.md5 == md5_on.md5 and md5_off.lines == md5_on.lines and md5_off.lines > 300,
		"debug off %s (%d lines), debug on %s (%d lines)" % [md5_off.md5, md5_off.lines, md5_on.md5, md5_on.lines])

func _views_visible() -> Array:
	var out: Array = []
	for v in game.ai_debug_views:
		out.append(v.visible)
	return out

func _route(label: String, debug: bool) -> Dictionary:
	await start_level2("debug-" + label)
	var start := now()
	check("R11-%s-four-views-hidden-by-default" % label, game.ai_debug_views.size() == 4 and not _views_visible().has(true),
		"debug views %d, visible %s" % [game.ai_debug_views.size(), _views_visible()])
	await tick(1)
	if debug:
		tap(KEY_F3)   # read in the intro: toggles the view; it must not skip the intro
	await tick(4)
	if debug:
		check("R11-f3-in-intro-shows-views-and-does-not-skip", _views_visible() == [true, true, true, true] and game.state == Game.State.INTRO,
			"visible %s, state %s" % [_views_visible(), Game.State.keys()[game.state]])
	await skip_intro()
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	await hop_left_to(0)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.IDLE, 200)
	await hop_right_to(1)
	await wait_until(func() -> bool: return game.state == Game.State.SPLAT, 300)
	await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 200)
	await tick(20)
	if debug:
		check("R11-views-stayed-on-through-play", _views_visible() == [true, true, true, true], "visible %s" % [_views_visible()])
		tap(KEY_F3)
		await tick(4)
		check("R11-f3-again-hides-views", _views_visible() == [false, false, false, false] and game.state == Game.State.PLAYING,
			"visible %s, state %s" % [_views_visible(), Game.State.keys()[game.state]])
	else:
		await tick(4)
	# State trace: tick relative to the run start, session state, jelly position, every reactive fork.
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	var ts: Array = rows.keys()
	ts.sort()
	var lines := 0
	for t in ts:
		var r: Dictionary = rows[t]
		var parts: Array[String] = ["%d %s %.3f %.3f" % [t - start, Game.State.keys()[r.state], r.x, r.y]]
		for i in [1, 2, 3, 4]:
			var f := fr(t, i)
			parts.append("%s/%d/%d/%d/%s/%s/%.6f" % [S[f.ai], f.n, f.aim, f.cool, f.held, f.pending, f.warning])
		ctx.update((" ".join(parts) + "\n").to_utf8_buffer())
		lines += 1
	var md5 := ctx.finish().hex_encode()
	print("TRACEMD5 %s %s lines=%d" % [label, md5, lines])
	return {"md5": md5, "lines": lines}
