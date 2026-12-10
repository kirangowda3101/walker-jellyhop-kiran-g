extends "res://tests/a9_base.gd"
## A9 R10 harmless_in(k) guarantee (CHANGE-BRIEF.md §4.3, §4.5), by reachable-state exploration.
## True guarantees the fork is raised (Idle, Track, Telegraph, or held) exactly k ticks from now whatever the
## jelly does; false makes no promise. The sampler records fork 1's full state and harmless_in(k) for
## k = 0..200 on every tick (read only). On chosen ticks the test explores forward one tick at a time with a
## copy of the transition rules below and four jelly input classes per tick (absent; present outside 220;
## inside 220 but outside 125; inside 125). Identical states (state, ticks-in-state, aim, cooldown, hold
## flags) are merged, so each tick holds a set of reachable states; input sequences are never enumerated.
## Asserts (1) soundness: wherever harmless_in(k) is true, every state reachable at k is raised;
## (2) coverage: harmless_in(k) is true in every known-safe case of §4.3.
## Controls: a false-everywhere stub must fail coverage; a true-everywhere stub and a one-tick-too-long
## Telegraph stub must fail soundness. The model is also checked against the real trace.
## Run: scripts/run-test.sh test_a9_harmless.gd 60

const K := 200
const ABSENT := 0
const OUTSIDE := 1
const DETECT := 2
const STRIKE := 3
const IDLE := 0
const TRACK := 1
const TELEGRAPH := 2
const STAB := 3
const RETRACT := 4
const AIM := 6
const TEL := 72
const STAB_TICKS := 25   # ticks(STRIKE_DOWN) 7 + ticks(STRIKE_HOLD) 18
const UP := 17           # ticks(STRIKE_UP)
const COOL := 48

var h_rows: Dictionary = {}   # tick -> {state, h: PackedByteArray}

func run() -> void:
	suite = "A9 HARMLESS"
	check("R10-model-constants-match-tuning", AIM == T.AI_AIM_TICKS and TEL == T.AI_TELEGRAPH_TICKS and COOL == T.AI_COOLDOWN_TICKS
		and STAB_TICKS == T.ticks(T.STRIKE_DOWN) + T.ticks(T.STRIKE_HOLD) and UP == T.ticks(T.STRIKE_UP), "aim %d telegraph %d stab %d up %d cooldown %d" % [AIM, TEL, STAB_TICKS, UP, COOL])
	on_tick = _record_h
	await start_level2("states")
	quiet = true
	await skip_intro()
	# Attack with nobody under it, cooldown, bait and cross, then struck: Stab and Retract with a hold pending,
	# held through the respawn, then Idle with a fresh cooldown, Track and Telegraph again.
	await hop_right_to(1)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 200)
	await hop_left_to(0)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.RETRACT, 200)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.IDLE, 60)
	await hop_right_to(1)
	await wait_until(func() -> bool: return game.state == Game.State.SPLAT, 300)
	await wait_until(func() -> bool: return game.state == Game.State.PLAYING, 200)
	await wait_until(func() -> bool: return fork(1).ai_state() == Fork.AiState.TELEGRAPH, 120)
	await tick(10)
	on_tick = Callable()

	# ---- the model against the real trace (every pair of PLAYING / SPLAT / REFORM ticks with no session call between)
	var ts: Array = h_rows.keys()
	ts.sort()
	var pairs := 0
	var bad: Array = []
	for t in ts:
		if not (h_rows.has(t - 1) and rows.has(t - 1) and rows.has(t)):
			continue
		if rows[t].state != rows[t - 1].state or rows[t].state == Game.State.INTRO:
			continue   # the session's hold_raised / restart_at_safe / reset_cycle calls are not jelly input
		var cls := _class(rows[t - 1].state == Game.State.PLAYING, float(fr(t, 1).dx))
		var want := _step(h_rows[t - 1].state, cls)
		pairs += 1
		if want != h_rows[t].state:
			bad.append("t=%d %s -> model %s, observed %s" % [t, _name(h_rows[t - 1].state), _name(want), _name(h_rows[t].state)])
	check("R10-model-matches-real-trace", bad.is_empty() and pairs > 300, "%d consecutive tick pairs; mismatches %s" % [pairs, bad.slice(0, 3)])

	# ---- chosen ticks: first, middle and last tick of each kind of state
	var groups := {}
	for t in ts:
		var s: Dictionary = h_rows[t].state
		var kind := "%s%s%s%s" % [_name_ai(s.ai), "-held" if s.held else "", "-pending" if s.pending else "",
			"-cooldown" if (s.ai == IDLE and s.cool > 0 and not s.held) else ""]
		if not groups.has(kind):
			groups[kind] = []
		groups[kind].append(t)
	var chosen: Array = []
	for kind in groups:
		var g: Array = groups[kind]
		for t in [g[0], g[g.size() / 2], g[g.size() - 1]]:
			if not chosen.has(t):
				chosen.append(t)
	chosen.sort()
	print("GROUPS %s" % [groups.keys()])
	var need := ["IDLE", "IDLE-cooldown", "TRACK", "TELEGRAPH", "STAB", "RETRACT", "STAB-pending", "RETRACT-pending", "IDLE-held"]
	var missing: Array = []
	for n in need:
		if not groups.has(n):
			missing.append(n)
	check("R10-chosen-states-cover-idle-track-telegraph-stab-retract-held", missing.is_empty(), "kinds sampled %s; missing %s" % [groups.keys(), missing])

	var stub_false := PackedByteArray()
	var stub_true := PackedByteArray()
	stub_false.resize(K + 1)
	stub_true.resize(K + 1)
	stub_false.fill(0)
	stub_true.fill(1)
	var ctrl := {"false_cov_fail": 0, "true_sound_fail": 0, "long_sound_fail": 0, "long_n": 0}
	for t in chosen:
		var s: Dictionary = h_rows[t].state
		var h: PackedByteArray = h_rows[t].h
		var unsafe := _explore(s)   # unsafe[k] = 1 when some reachable state at k is not raised
		var sound := _soundness(h, unsafe)
		var cov := _coverage(s, h)
		var trues := 0
		for k in range(K + 1):
			trues += h[k]
		check("R10-sound-t%d-%s" % [t, _name(s)], sound.is_empty(), "harmless_in true on %d of k = 0..200; true where an unraised state is reachable: %s" % [trues, sound.slice(0, 5)])
		check("R10-coverage-t%d-%s" % [t, _name(s)], cov.missing.is_empty(), "known-safe row '%s': k in %s; false at %s" % [cov.row, cov.range, cov.missing.slice(0, 5)])
		if not _coverage(s, stub_false).missing.is_empty():
			ctrl.false_cov_fail += 1
		if not _soundness(stub_true, unsafe).is_empty():
			ctrl.true_sound_fail += 1
		if s.ai == TELEGRAPH and not s.held:
			# One tick too long: true for k <= L (L = Telegraph ticks left), i.e. through the Stab start.
			var longer := PackedByteArray()
			longer.resize(K + 1)
			for k in range(K + 1):
				longer[k] = 1 if k <= TEL - s.n else 0
			ctrl.long_n += 1
			if not _soundness(longer, unsafe).is_empty():
				ctrl.long_sound_fail += 1
	check("R10-control-false-everywhere-fails-coverage", ctrl.false_cov_fail == chosen.size(), "a stub returning false everywhere fails coverage on %d of %d chosen ticks" % [ctrl.false_cov_fail, chosen.size()])
	check("R10-control-true-everywhere-fails-soundness", ctrl.true_sound_fail > 0, "a stub returning true everywhere fails soundness on %d of %d chosen ticks" % [ctrl.true_sound_fail, chosen.size()])
	check("R10-control-telegraph-one-tick-too-long-fails-soundness", ctrl.long_n > 0 and ctrl.long_sound_fail == ctrl.long_n,
		"a stub true for k <= L in Telegraph fails soundness on %d of %d Telegraph ticks" % [ctrl.long_sound_fail, ctrl.long_n])

func _record_h() -> void:
	## Sampler extension (priority 1000, read only): fork 1's full state and harmless_in(k), k = 0..200.
	if not is_instance_valid(game) or game.forks.size() < 2:
		return
	var f = fork(1)
	var h := PackedByteArray()
	h.resize(K + 1)
	for k in range(K + 1):
		h[k] = 1 if f.harmless_in(k) else 0
	h_rows[now()] = {"state": {"ai": int(f.ai_state()), "n": f.ticks_in_state(), "aim": f.aim_count(), "cool": f.cooldown_left(),
		"held": f.is_held(), "pending": f.is_hold_pending()}, "h": h}

# ---------------------------------------------------------------- the model (a copy of the rules in CHANGE-BRIEF.md §4.3)

func _class(present: bool, dx: float) -> int:
	if not present:
		return ABSENT
	if dx > T.AI_DETECT_PX:
		return OUTSIDE
	return STRIKE if dx <= T.AI_STRIKE_PX else DETECT

## States are packed into one int for speed: ai | n << 3 | aim << 14 | cool << 17 | held << 23 | pending << 24.
## Two states are merged exactly when every field is equal (state, ticks-in-state, aim, cooldown, hold flags).

func _pack(s: Dictionary) -> int:
	return int(s.ai) | (int(s.n) << 3) | (int(s.aim) << 14) | (int(s.cool) << 17) | (int(s.held) << 23) | (int(s.pending) << 24)

func _unpack(v: int) -> Dictionary:
	return {"ai": v & 7, "n": (v >> 3) & 2047, "aim": (v >> 14) & 7, "cool": (v >> 17) & 63, "held": ((v >> 23) & 1) == 1, "pending": ((v >> 24) & 1) == 1}

func _mk(ai: int, n: int, aim: int, cool: int, flags: int) -> int:
	return ai | (n << 3) | (aim << 14) | (cool << 17) | flags

func _step(s: Dictionary, c: int) -> Dictionary:
	return _unpack(_stepi(_pack(s), c))

func _stepi(v: int, c: int) -> int:
	var flags := v & ((1 << 23) | (1 << 24))
	if (v >> 23) & 1:
		return v   # held: raised, unchanged (the hold is assumed to last)
	var ai := v & 7
	var n := (v >> 3) & 2047
	var aim := (v >> 14) & 7
	var cool := (v >> 17) & 63
	match ai:
		IDLE:
			if cool > 0:
				return _mk(IDLE, n + 1, 0, cool - 1, flags)
			if c == DETECT or c == STRIKE:
				return _mk(TRACK, 0, 1 if c == STRIKE else 0, 0, flags)   # aim 1 cannot reach 6 here
			return _mk(IDLE, n + 1, 0, 0, flags)
		TRACK:
			if c == ABSENT or c == OUTSIDE:
				return _mk(IDLE, 0, 0, 0, flags)
			var a := aim + 1 if c == STRIKE else 0
			if a >= AIM:
				return _mk(TELEGRAPH, 0, 0, 0, flags)
			return _mk(TRACK, n + 1, a, 0, flags)
		TELEGRAPH:
			return _mk(STAB, 0, 0, 0, flags) if n + 1 >= TEL else _mk(TELEGRAPH, n + 1, 0, 0, flags)
		STAB:
			return _mk(RETRACT, 0, 0, 0, flags) if n + 1 >= STAB_TICKS else _mk(STAB, n + 1, 0, 0, flags)
		RETRACT:
			if n + 1 >= UP:
				if (v >> 24) & 1:
					return _mk(IDLE, 0, 0, 0, 1 << 23)   # the hold that was pending begins
				return _mk(IDLE, 0, 0, COOL - 1, flags)
			return _mk(RETRACT, n + 1, 0, 0, flags)
	return v

func _raisedi(v: int) -> bool:
	return ((v >> 23) & 1) == 1 or (v & 7) <= TELEGRAPH

func _explore(start: Dictionary) -> PackedByteArray:
	## unsafe[k] = 1 if any state reachable exactly k ticks from `start` is not raised.
	var unsafe := PackedByteArray()
	unsafe.resize(K + 1)
	unsafe.fill(0)
	var level := {_pack(start): true}
	var widest := 1
	var total := 0
	for k in range(K + 1):
		for v in level:
			if not _raisedi(v):
				unsafe[k] = 1
				break
		if k == K:
			break
		var next := {}
		for v in level:
			for c in [ABSENT, OUTSIDE, DETECT, STRIKE]:
				next[_stepi(v, c)] = true   # identical states merged
		level = next
		total += level.size()
		widest = maxi(widest, level.size())
	print("EXPLORE from %s widest_set=%d states_visited=%d unsafe_k=%s" % [_name(start), widest, total, _ranges(unsafe)])
	return unsafe

func _soundness(h: PackedByteArray, unsafe: PackedByteArray) -> Array:
	var out: Array = []
	for k in range(K + 1):
		if h[k] == 1 and unsafe[k] == 1:
			out.append(k)
	return out

func _coverage(s: Dictionary, h: PackedByteArray) -> Dictionary:
	## The known-safe rows of CHANGE-BRIEF.md §4.3 (r and L computed from the rules, not from the fork).
	var lo := 0
	var hi := -1   # inclusive
	var row := ""
	if s.held and not s.pending:
		row = "held"
		hi = K
	elif s.ai == TELEGRAPH:
		row = "Telegraph, L = %d left" % (TEL - s.n)
		hi = TEL - s.n - 1
	elif s.ai == TRACK:
		row = "Track"
		hi = TEL - 1
	elif s.ai == IDLE:
		row = "Idle, c = %d cooldown left" % s.cool
		hi = s.cool
	else:
		var r: int = (STAB_TICKS - s.n) + UP if s.ai == STAB else UP - s.n
		row = "%s, r = %d left" % [_name_ai(s.ai), r]
		lo = r
		hi = mini(r + COOL - 1, K)
	var missing: Array = []
	for k in range(lo, hi + 1):
		if h[k] == 0:
			missing.append(k)
	return {"row": row, "range": "[%d, %d]" % [lo, hi], "missing": missing}

func _ranges(b: PackedByteArray) -> String:
	var parts: Array[String] = []
	var start := -1
	for k in range(b.size() + 1):
		var on := k < b.size() and b[k] == 1
		if on and start < 0:
			start = k
		elif not on and start >= 0:
			parts.append("%d-%d" % [start, k - 1])
			start = -1
	return ",".join(parts) if not parts.is_empty() else "none"

func _name_ai(ai: int) -> String:
	return S[ai]

func _name(s: Dictionary) -> String:
	return "%s/%d/a%d/c%d%s%s" % [S[s.ai], s.n, s.aim, s.cool, "/H" if s.held else "", "/P" if s.pending else ""]
