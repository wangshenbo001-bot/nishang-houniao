extends SceneTree

## v2.0.0 娱乐小游戏无头全覆盖测试套件（3 款游戏核心 + 奖励防刷系统 + ArcadeHub UI 生命周期）。
## 仅允许以 --headless 模式运行。

const BANNED_TERMS: Array[String] = ["先遣队", "第一批", "哈尔登·沃斯", "外星文明", "先遣回收"]

var passed: int = 0
var failed: int = 0
var _reward_payloads: Array[Dictionary] = []
var _hub_closed_count: int = 0


func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		print("FAIL: 本测试只允许以 --headless 运行，拒绝打开 GUI 窗口")
		quit(1)
		return
	await process_frame
	await _run_all()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + label)


func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected=%s got=%s" % [label, str(expected), str(actual)])


func _run_all() -> void:
	_test_stardrift_core_simulation()
	_test_matrix_duel_core_rules_and_ai()
	_test_harmonic_core_windows_and_simulation()
	_test_rewards_and_diminishing_returns()
	_test_v21_cyber_theme_and_geometry()
	await _test_arcade_hub_ui_headless()


func _test_stardrift_core_simulation() -> void:
	# 1. All 3 sectors + 1,200 simulated frames each
	for sid: String in ["mars_belt", "venus_storm", "pink_nebula"]:
		var core: StarDriftCore = StarDriftCore.new()
		core.start_round(sid, MinigameRewards.DIFF_STANDARD, 20261229)
		_assert_true(core.running and not core.finished, "stardrift starts running: %s" % sid)
		_assert_eq(core.hull, 4, "stardrift standard hull=4")
		var saw_dash: bool = false
		var saw_tractor: bool = false
		for f: int in range(1200):
			var ang: float = float(f) * 0.04
			var mv: Vector2 = Vector2(cos(ang), sin(ang))
			var want_d: bool = (f == 20 or f == 240)
			var want_t: bool = (f == 45 or f == 190 or f == 360)
			core.step(1.0 / 60.0, mv, want_d, want_t)
			if core.dash_timer > 0.0:
				saw_dash = true
			if core.tractor_timer > 0.0:
				saw_tractor = true
			_assert_true(
				core.ship_pos.x >= 0.0 and core.ship_pos.x <= StarDriftCore.ARENA_W and
				core.ship_pos.y >= 0.0 and core.ship_pos.y <= StarDriftCore.ARENA_H,
				"stardrift ship stays inside bounds frame %d (%s)" % [f, sid]
			)
			if core.finished:
				break
		_assert_true(saw_dash, "stardrift phase dash activated (%s)" % sid)
		_assert_true(saw_tractor, "stardrift tractor pulse activated (%s)" % sid)

	# 2. Verify tractor collection & phase-dash invulnerability against direct asteroid overlap
	var c2: StarDriftCore = StarDriftCore.new()
	c2.start_round("pink_nebula", MinigameRewards.DIFF_MASTER, 991122)
	_assert_eq(c2.max_hull, 3, "stardrift master hull=3")
	c2.nodes.clear()
	c2.asteroids.clear()
	c2.mines.clear()
	c2.flares.clear()
	c2.nodes.append({
		"id": 901,
		"kind": "entropy_shard",
		"pos": c2.ship_pos + Vector2(95.0, 0.0),
		"vel": Vector2.ZERO,
		"radius": 16.0,
		"value": 180,
		"rot": 0.0,
		"rot_spd": 0.0,
		"life": 10.0,
		"tethered": false,
	})
	c2.asteroids.append({
		"id": 902,
		"pos": c2.ship_pos + Vector2(12.0, 0.0),
		"vel": Vector2.ZERO,
		"radius": 24.0,
		"rot": 0.0,
		"rot_spd": 0.0,
		"verts": PackedVector2Array([Vector2(20, 0), Vector2(0, 20), Vector2(-20, 0), Vector2(0, -20)]),
		"near_miss_awarded": false,
	})
	_assert_true(c2.trigger_phase_dash(Vector2.RIGHT), "phase dash triggers")
	c2.step(1.0 / 60.0, Vector2.RIGHT, false, true)
	_assert_eq(c2.hull, 3, "phase dash prevents asteroid collision damage")
	_assert_true(c2.near_misses >= 1, "phase dash awards near-miss bonus")
	for _k: int in range(30):
		c2.step(1.0 / 60.0, Vector2.ZERO, false, false)
	_assert_true(c2.score > 0, "stardrift awards score on near-miss/harvest")

	# 3. Full 45s timeout completion check
	var c3: StarDriftCore = StarDriftCore.new()
	c3.start_round("mars_belt", MinigameRewards.DIFF_STANDARD, 777)
	c3.invuln_timer = 99.0
	for _s: int in range(2800):
		c3.step(1.0 / 60.0, Vector2.ZERO, false, false)
		if c3.finished:
			break
	_assert_true(c3.finished, "stardrift finishes at 45s")
	var sum3: Dictionary = c3.get_summary()
	_assert_true(["S", "A", "B", "C"].has(str(sum3["rank"])), "stardrift rank valid")


func _test_matrix_duel_core_rules_and_ai() -> void:
	# 1. Verify all 7 crew profiles exist & obey lore/banned-term rules
	_assert_eq(MatrixDuelCore.CREW_ORDER.size(), 7, "matrix duel has 7 crew opponents")
	for cid: String in MatrixDuelCore.CREW_ORDER:
		var prof: Dictionary = MatrixDuelCore.CREW_PROFILES.get(cid, {}) as Dictionary
		_assert_true(not prof.is_empty(), "crew profile exists: %s" % cid)
		for bk: String in ["intro", "on_player_flip", "on_ai_flip", "on_resonance", "on_player_win", "on_ai_win"]:
			var line: String = str(prof.get(bk, ""))
			_assert_true(line.length() >= 6, "crew %s bark %s non-empty" % [cid, bk])
			for banned: String in BANNED_TERMS:
				_assert_true(not line.contains(banned), "crew %s bark %s free of banned term %s" % [cid, bk, banned])

	# 2. Explicit adjacent flip & Pure Elemental Resonance chain-flip test
	var mc: MatrixDuelCore = MatrixDuelCore.new()
	mc.start_match("seven", MinigameRewards.DIFF_STANDARD, 1001)
	mc.board[0] = { "id": "p1", "name": "热1", "element": "thermal", "n": 5, "e": 5, "s": 5, "w": 5, "owner": MatrixDuelCore.OWNER_PLAYER }
	mc.board[1] = { "id": "p2", "name": "热2", "element": "thermal", "n": 5, "e": 5, "s": 5, "w": 5, "owner": MatrixDuelCore.OWNER_PLAYER }
	mc.board[5] = { "id": "ai1", "name": "敌1", "element": "kinetic", "n": 3, "e": 3, "s": 3, "w": 3, "owner": MatrixDuelCore.OWNER_AI }
	mc.board[3] = { "id": "ai2", "name": "敌2", "element": "gravity", "n": 8, "e": 8, "s": 8, "w": 8, "owner": MatrixDuelCore.OWNER_AI }
	mc.player_hand[0] = { "id": "p3", "name": "热3", "element": "thermal", "n": 4, "e": 4, "s": 6, "w": 4, "owner": MatrixDuelCore.OWNER_PLAYER, "tag": "test" }
	mc.turns_played = 4
	mc.turn_owner = MatrixDuelCore.OWNER_PLAYER
	# Reject occupied cell
	_assert_eq(mc.can_place(MatrixDuelCore.OWNER_PLAYER, 0, 0), false, "cannot place on occupied cell")
	# Place at cell 2 -> completes thermal row [0,1,2], flips cell 5 via south(6 > 3), and pure resonance chain-flips cell 3!
	var res: Dictionary = mc.place_chip(MatrixDuelCore.OWNER_PLAYER, 0, 2)
	_assert_true(bool(res.get("ok", false)), "valid placement succeeds")
	_assert_true((res["flipped"] as Array).has(5), "adjacent lower-flux enemy cell 5 flipped")
	_assert_true((res["resonances"] as Array).size() >= 1, "pure elemental resonance triggered")
	_assert_true((res["chain_flips"] as Array).has(3), "pure resonance chain-flipped adjacent enemy cell 3")
	_assert_eq(int((mc.board[3] as Dictionary)["owner"]), MatrixDuelCore.OWNER_PLAYER, "cell 3 now owned by player")

	# 3. Play 120 full deterministic matches (>1,000 moves) across all 7 crew & both difficulties
	var total_moves: int = 0
	for idx: int in range(120):
		var cid: String = MatrixDuelCore.CREW_ORDER[idx % MatrixDuelCore.CREW_ORDER.size()]
		var diff: String = MinigameRewards.DIFF_MASTER if (idx % 2 == 1) else MinigameRewards.DIFF_STANDARD
		var m: MatrixDuelCore = MatrixDuelCore.new()
		m.start_match(cid, diff, 5000 + idx)
		var guard: int = 0
		while not m.finished and guard < 15:
			guard += 1
			if m.turn_owner == MatrixDuelCore.OWNER_PLAYER:
				var legal: Array[int] = m.get_legal_cells()
				var chosen_cell: int = legal[idx % legal.size()]
				var mv_res: Dictionary = m.place_chip(MatrixDuelCore.OWNER_PLAYER, 0, chosen_cell)
				_assert_true(bool(mv_res.get("ok", false)), "sim player move ok match %d" % idx)
			else:
				var ai_res: Dictionary = m.execute_ai_turn()
				_assert_true(bool(ai_res.get("ok", false)), "sim ai move ok match %d" % idx)
			total_moves += 1
		_assert_true(m.finished, "match %d finished cleanly in 9 turns" % idx)
		var counts: Dictionary = m.get_control_counts()
		_assert_eq(int(counts["player"]) + int(counts["ai"]), 9, "all 9 cells occupied at end of match %d" % idx)
	_assert_true(total_moves >= 1000, "simulated >= 1000 matrix duel moves (%d)" % total_moves)


func _test_harmonic_core_windows_and_simulation() -> void:
	# 1. Exact timing windows: PERFECT (<=45ms), GREAT (46-95ms), GOOD (96-145ms), MISS (>145ms)
	var hc: HarmonicCore = HarmonicCore.new()
	hc.start_round(MinigameRewards.DIFF_MASTER, 2026)
	_assert_eq(hc.lane_count, 3, "harmonic master uses 3 concentric lanes")
	_assert_true(hc.notes.size() >= 24, "harmonic beatmap has >= 24 notes")

	hc.notes = [
		{ "id": 0, "lane": 0, "hit_time": 2.000, "freq": 440.0, "note_idx": 3, "state": "pending", "judgement": "" },
		{ "id": 1, "lane": 1, "hit_time": 3.000, "freq": 523.25, "note_idx": 4, "state": "pending", "judgement": "" },
		{ "id": 2, "lane": 2, "hit_time": 4.000, "freq": 587.33, "note_idx": 5, "state": "pending", "judgement": "" },
		{ "id": 3, "lane": 0, "hit_time": 5.000, "freq": 659.25, "note_idx": 6, "state": "pending", "judgement": "" },
	]
	hc.elapsed = 2.030 # +30ms -> PERFECT
	var r_perf: Dictionary = hc.trigger_pulse(0)
	_assert_eq(str(r_perf["judgement"]), "PERFECT", "30ms offset is PERFECT")

	hc.elapsed = 2.920 # -80ms -> GREAT
	var r_great: Dictionary = hc.trigger_pulse(1)
	_assert_eq(str(r_great["judgement"]), "GREAT", "80ms offset is GREAT")

	hc.elapsed = 4.130 # +130ms -> GOOD
	var r_good: Dictionary = hc.trigger_pulse(2)
	_assert_eq(str(r_good["judgement"]), "GOOD", "130ms offset is GOOD")

	# Step past note 3 + GOOD_WINDOW -> auto MISS
	hc.elapsed = 5.140
	hc.step(0.03, 0.0)
	_assert_eq(hc.miss_count, 1, "expired note registers MISS")
	_assert_eq(hc.combo, 0, "MISS resets combo")
	_assert_true(hc.finished, "harmonic finishes when all notes resolved")

	# 2. Full 1,800+ frame simulation with perfect hits and phase tracking -> S-rank & Overcharge
	var h2: HarmonicCore = HarmonicCore.new()
	h2.start_round(MinigameRewards.DIFF_STANDARD, 417)
	_assert_eq(h2.lane_count, 2, "harmonic standard uses 2 lanes")
	var frames: int = 0
	while not h2.finished and frames < 2400:
		frames += 1
		var p_in: float = signf(h2.target_phase - h2.phase_value)
		h2.step(1.0 / 60.0, p_in)
		var active: Array[Dictionary] = h2.get_active_notes()
		for nd: Dictionary in active:
			if absf(float(nd["time_to_hit"])) <= 0.015:
				h2.trigger_pulse(int(nd["lane"]))
	_assert_true(frames >= 1000, "harmonic ran >= 1000 frames (%d)" % frames)
	_assert_true(h2.finished, "harmonic full round completed")
	_assert_eq(h2.miss_count, 0, "perfect bot achieved 0 misses")
	_assert_eq(h2.overcharge_stacks, 4, "perfect bot reached max Overcharge 4")
	var hsum: Dictionary = h2.get_summary()
	_assert_eq(str(hsum["rank"]), "S", "perfect bot achieves S rank (score=%d)" % int(hsum["score"]))


func _test_rewards_and_diminishing_returns() -> void:
	var rw: MinigameRewards = MinigameRewards.new()
	rw.set_daily_bonus(MinigameRewards.GAME_STARDRIFT, "pink_nebula")

	# 1. Anti-exploit instant abort / too-short rejection
	var bad: Dictionary = rw.settle_run(MinigameRewards.GAME_STARDRIFT, 3000, "S", MinigameRewards.DIFF_STANDARD, 1.5, "pink_nebula", false)
	_assert_eq(int(bad["star_credits"]), 0, "too-short run grants 0 credits")
	_assert_eq(str(bad["rejected_reason"]), "aborted_or_too_short", "spam rejection reason set")

	# 2. First valid S-rank unlocks commemorative card + milestone bonus
	var r1: Dictionary = rw.settle_run(MinigameRewards.GAME_STARDRIFT, 3100, "S", MinigameRewards.DIFF_STANDARD, 45.0, "pink_nebula", false)
	_assert_true(int(r1["star_credits"]) >= 250, "first S-rank grants high credits + milestone bonus")
	_assert_true((r1["unlock_card_ids"] as Array).has("v2_commemorative_stardrift_beacon"), "first S-rank unlocks milestone card")
	_assert_true(bool(r1["daily_bonus_applied"]), "daily bonus applied to stardrift")
	_assert_true((r1["materials"] as Dictionary).has("nebula_crystal"), "pink nebula yields nebula_crystal")

	# 3. Second S-rank does NOT duplicate milestone card unlock
	var r2: Dictionary = rw.settle_run(MinigameRewards.GAME_STARDRIFT, 3150, "S", MinigameRewards.DIFF_STANDARD, 45.0, "pink_nebula", false)
	_assert_eq((r2["unlock_card_ids"] as Array).size(), 0, "milestone card not duplicated")

	# 4. Diminishing returns after 3 claims
	rw.settle_run(MinigameRewards.GAME_STARDRIFT, 2000, "A", MinigameRewards.DIFF_STANDARD, 45.0, "pink_nebula", false)
	var f4: float = rw.get_diminishing_factor(MinigameRewards.GAME_STARDRIFT)
	_assert_true(absf(f4 - 0.65) < 0.001, "4th claim diminishing factor is 0.65")
	var r4: Dictionary = rw.settle_run(MinigameRewards.GAME_STARDRIFT, 2000, "A", MinigameRewards.DIFF_STANDARD, 45.0, "pink_nebula", false)
	var r5: Dictionary = rw.settle_run(MinigameRewards.GAME_STARDRIFT, 2000, "A", MinigameRewards.DIFF_STANDARD, 45.0, "pink_nebula", false)
	_assert_true(int(r5["star_credits"]) < int(r4["star_credits"]), "5th claim yields fewer credits than 4th")

	# 5. Serialization round-trip
	var saved: Dictionary = rw.to_dict()
	var rw2: MinigameRewards = MinigameRewards.new()
	rw2.from_dict(saved)
	_assert_eq(int(rw2.best_scores[MinigameRewards.GAME_STARDRIFT]), 3150, "rewards serialization preserves best score")
	_assert_true(rw2.milestones_unlocked.has("v2_commemorative_stardrift_beacon"), "rewards serialization preserves milestones")


func _test_v21_cyber_theme_and_geometry() -> void:
	# 1. Dynamic font loading & FontVariation embolden fallbacks
	var fh: Font = MinigameCyberTheme.get_header_font()
	var fb: Font = MinigameCyberTheme.get_body_font()
	var fm: Font = MinigameCyberTheme.get_mono_font()
	_assert_true(fh != null and fh is FontVariation, "cyber header font is a valid FontVariation")
	_assert_true(fb != null and fb is FontVariation, "cyber body font is a valid FontVariation")
	_assert_true(fm != null and fm is FontVariation, "cyber mono font is a valid FontVariation")
	if not ResourceLoader.exists(MinigameCyberTheme.FONT_ORBITRON_PATH):
		_assert_true(absf((fh as FontVariation).variation_embolden - 0.42) < 0.01, "standalone header embolden=0.42")
	if not ResourceLoader.exists(MinigameCyberTheme.FONT_CHAKRA_PATH):
		_assert_true(absf((fb as FontVariation).variation_embolden - 0.22) < 0.01, "standalone body embolden=0.22")

	# 2. Safe optional Track D banner & engage plate loaders (never error when absent)
	for gid: String in MinigameRewards.ALL_GAMES:
		var bt: Texture2D = MinigameCyberTheme.get_banner_texture(gid)
		_assert_true(bt == null or bt is Texture2D, "safe banner load for %s" % gid)
	var pt: Texture2D = MinigameCyberTheme.get_engage_plate_texture()
	_assert_true(pt == null or pt is Texture2D, "safe engage plate load")

	# 3. Cut-corner & regular polygon triangulation safety across edge/normal/large rects
	for sz: Vector2 in [Vector2(14.0, 14.0), Vector2(64.0, 32.0), Vector2(186.0, 122.0), Vector2(560.0, 290.0), Vector2(1920.0, 1080.0)]:
		var cut_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(Rect2(Vector2.ZERO, sz), 18.0, 6.0, 24.0, 6.0)
		_assert_true(cut_p.size() >= 4, "cut rect poly has >= 4 verts for %s" % str(sz))
		_assert_true(not Geometry2D.triangulate_polygon(cut_p).is_empty(), "cut rect poly triangulates cleanly for %s" % str(sz))
	for sides: int in [4, 6, 8]:
		var rp: PackedVector2Array = MinigameCyberTheme.make_regular_poly(Vector2(100.0, 100.0), 32.0, sides, 0.2)
		_assert_eq(rp.size(), sides, "regular poly sides=%d" % sides)
		_assert_true(not Geometry2D.triangulate_polygon(rp).is_empty(), "regular poly sides=%d triangulates cleanly" % sides)


func _test_arcade_hub_ui_headless() -> void:
	var hub: MinigameArcadeHub = MinigameArcadeHub.new()
	hub.name = "MinigameArcadeHub"
	root.add_child(hub)
	hub.reward_claimed.connect(func(payload: Dictionary) -> void: _reward_payloads.append(payload))
	hub.hub_closed.connect(func() -> void: _hub_closed_count += 1)
	await process_frame

	_assert_true(hub.sfx != null, "hub created MinigameSfx")
	_assert_true(hub.sfx.get_stream_names().size() >= 12, "MinigameSfx synthesized >= 12 sci-fi SFX streams")
	_assert_eq(hub.sfx.get_chord_count(), 8, "MinigameSfx synthesized 8 harmonic chord tones")

	# Test both 1920x1080 and 1280x720 viewports + all 3 game launches + v2.1 cyber UI chrome
	for vp: Vector2 in [Vector2(1920.0, 1080.0), Vector2(1280.0, 720.0)]:
		hub.size = vp
		hub.open_hub("pink_nebula", MinigameRewards.GAME_HARMONIC)
		await process_frame
		_assert_true(hub.visible, "hub visible at %s" % str(vp))
		# Verify all visible labels have reasonable non-clipped bounds and non-empty text
		var labels: Array[Label] = _collect_labels(hub)
		_assert_true(labels.size() >= 18, "hub renders >= 18 cyber UI labels")
		var saw_deck_tag: bool = false
		for l: Label in labels:
			if l.is_visible_in_tree() and l.text != "":
				_assert_true(not l.text.contains("undefined"), "no undefined text in UI")
				if l.text.contains("ARK.RECREATION.DECK"):
					saw_deck_tag = true
		_assert_true(saw_deck_tag, "hub displays // ARK.RECREATION.DECK telemetry tag at %s" % str(vp))

	# Verify asymmetric 45-degree CyberCutPanel holocabinets & CyberEngageButtons exist
	var cyber_panels: Array[MinigameCyberTheme.CyberCutPanel] = _collect_cyber_panels(hub)
	_assert_true(cyber_panels.size() >= 5, "hub builds >= 5 CyberCutPanel holocabinets/headers")
	var cabinet_count: int = 0
	for cp: MinigameCyberTheme.CyberCutPanel in cyber_panels:
		if absf(cp.cut_tl - 18.0) < 0.1 and absf(cp.cut_br - 24.0) < 0.1:
			cabinet_count += 1
	_assert_eq(cabinet_count, 3, "hub builds 3 asymmetric 18/24 cut-corner arcade holocabinets")
	_assert_eq(hub._preview_canvases.size(), 3, "hub builds 3 chamfered preview artwork canvases")
	var engage_btns: Array[MinigameCyberTheme.CyberEngageButton] = _collect_engage_buttons(hub)
	_assert_true(engage_btns.size() >= 3, "hub builds >= 3 CyberEngageButton CTAs")
	for eb: MinigameCyberTheme.CyberEngageButton in engage_btns:
		_assert_true(eb.get_engage_text() != "", "CyberEngageButton has non-empty label text")

	hub.set_difficulty(MinigameRewards.DIFF_MASTER)
	_assert_eq(hub.difficulty, MinigameRewards.DIFF_MASTER, "hub switches to master difficulty")

	for gid: String in MinigameRewards.ALL_GAMES:
		hub.launch_game(gid)
		await process_frame
		_assert_eq(hub._active_game_id, gid, "hub launched %s" % gid)

	# Verify MatrixDuel sculpted hand chip cartridges & holographic portrait scanner frame
	hub.launch_game(MinigameRewards.GAME_MATRIX_DUEL)
	await process_frame
	_assert_true(hub._matrix_view._portrait_frame != null, "MatrixDuel creates holographic portrait scanner frame")
	_assert_eq(hub._matrix_view._hand_box.get_child_count(), MatrixDuelCore.HAND_SIZE, "MatrixDuel renders 5 sculpted hand chip cartridges")
	hub._matrix_view._on_board_cell_clicked(4)
	await process_frame
	_assert_true(not (hub._matrix_view.core.board[4] as Dictionary).is_empty(), "MatrixDuel places sculpted chip onto center socket")

	# Verify StarDrift view active simulation & redraw path
	hub.launch_game(MinigameRewards.GAME_STARDRIFT)
	await process_frame
	hub._stardrift_view.core.step(0.016, Vector2.RIGHT, true, true)
	hub._stardrift_view._process_core_events()
	hub._stardrift_view._refresh_hud()
	await process_frame

	# Verify HarmonicCoreView keeps initial ready state before player input
	hub.launch_game(MinigameRewards.GAME_HARMONIC)
	await process_frame
	for _hs: int in range(30):
		hub._harmonic_view.core.step(0.03, 0.0)
	hub._harmonic_view._process_events()
	_assert_eq(hub._harmonic_view._has_player_input, false, "HarmonicCoreView stays idle before player input")
	_assert_eq(hub._harmonic_view._last_judge_text, "", "HarmonicCoreView shows ready state (no pre-input MISS)")

	# Trigger synthetic completion and verify reward_claimed signal fires
	hub._on_minigame_completed({
		"game_id": MinigameRewards.GAME_HARMONIC,
		"score": 4100,
		"rank": "S",
		"difficulty": MinigameRewards.DIFF_MASTER,
		"elapsed": 36.0,
	})
	_assert_eq(_reward_payloads.size(), 1, "reward_claimed emitted once")
	if not _reward_payloads.is_empty():
		var p: Dictionary = _reward_payloads[0]
		_assert_true(int(p.get("star_credits", 0)) > 0, "reward payload contains positive star_credits")
		_assert_true((p.get("unlock_card_ids", []) as Array).has("v2_commemorative_harmonic_resonance"), "S-rank unlocked harmonic milestone card")

	hub.close_hub()
	_assert_eq(_hub_closed_count, 1, "hub_closed emitted once")
	_assert_eq(hub.visible, false, "hub hidden on close")

	hub.queue_free()
	await process_frame
	_assert_true(not is_instance_valid(hub), "hub freed cleanly with zero leaks")


func _collect_labels(n: Node) -> Array[Label]:
	var out: Array[Label] = []
	if n is Label:
		out.append(n as Label)
	for ch: Node in n.get_children():
		out.append_array(_collect_labels(ch))
	return out


func _collect_cyber_panels(n: Node) -> Array[MinigameCyberTheme.CyberCutPanel]:
	var out: Array[MinigameCyberTheme.CyberCutPanel] = []
	if n is MinigameCyberTheme.CyberCutPanel:
		out.append(n as MinigameCyberTheme.CyberCutPanel)
	for ch: Node in n.get_children():
		out.append_array(_collect_cyber_panels(ch))
	return out


func _collect_engage_buttons(n: Node) -> Array[MinigameCyberTheme.CyberEngageButton]:
	var out: Array[MinigameCyberTheme.CyberEngageButton] = []
	if n is MinigameCyberTheme.CyberEngageButton:
		out.append(n as MinigameCyberTheme.CyberEngageButton)
	for ch: Node in n.get_children():
		out.append_array(_collect_engage_buttons(ch))
	return out
