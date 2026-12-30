extends SceneTree
## v3.0 Wave 2 · Track 2A Comprehensive Verification Suite
## Tests at BOTH 1920x1080 and 1280x720:
##  1. 417 Front-Facing Combat Avatar (never back-of-head crop) & Entropic Weakness HUD Badge
##  2. 0-EP Right-Arm ProstheticArmHudWidget across all 7 elements, Emergency Overdrive (+35%), [F] keybind & Flipbook VFX
##  3. FlipbookVfxPlayer + all 3 .gdshader shaders + CardVfxDirector dispatch across all 224 cards (0 triangulation errors)
##  4. Turn-1 MulliganOverlay (swap up to 3 cards, locks after first play) & Auto-Element Resonance callout
##  5. AAA 5-Tab SettingsPanelContent & SettingsOverlay (GameSettingsV3 persistence) + TacticalRetreatConfirmModal -> battle_retreated

const TEST_V3_SETTINGS_PATH: String = "user://test_v3_ui_settings.json"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
	_cleanup_temp()
	GameSettingsV3.reset_defaults()
	GameSettings.reset_to_defaults()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _cleanup_temp() -> void:
	for p: String in [TEST_V3_SETTINGS_PATH, TEST_V3_SETTINGS_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func assert_true(cond: bool, label: String) -> void:
	assert_eq(cond, true, label)


func _is_inside_scroll(node: Node, stop_at: Node) -> bool:
	var p: Node = node.get_parent()
	while p != null and p != stop_at:
		if p is ScrollContainer or p is FannedHand:
			return true
		p = p.get_parent()
	return false


func _check_bounds(ui: Control, sz: Vector2i, label: String) -> void:
	var screen: Rect2 = Rect2(Vector2.ZERO, Vector2(sz))
	var offscreen: int = 0
	for node: Node in ui.find_children("*", "Control", true, false):
		var c: Control = node as Control
		if not c.is_visible_in_tree():
			continue
		if _is_inside_scroll(c, ui):
			continue
		var r: Rect2 = c.get_global_rect()
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			continue
		if not screen.encloses(r):
			offscreen += 1
			push_error("OFFSCREEN [%s %s] %s: %s" % [label, str(sz), str(ui.get_path_to(c)), str(r)])
	assert_eq(offscreen, 0, "all visible controls inside %s during %s" % [str(sz), label])


func _run_all() -> void:
	_cleanup_temp()
	GameSettingsV3.reset_defaults()
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader loads all data")
	if not bool(loaded.get("ok", false)):
		return
	var gd: GameData = loaded["data"] as GameData
	assert_eq(gd.cards.size(), 224, "224 cards loaded")

	await _test_01_front_facing_417_avatar_and_weakness_badge(gd)
	await _test_02_prosthetic_arm_hud_7_elements_overdrive_and_execution(gd)
	await _test_03_flipbook_vfx_shaders_and_224_cards(gd)
	await _test_04_mulligan_and_auto_element_resonance(gd)
	await _test_05_aaa_5tab_settings_and_tactical_retreat(gd)

	FlipbookVfxPlayer.clear_fallback_cache()
	ArtRegistry.clear_cache()
	CommercialUiTheme.clear_v2_cache()
	UnitToken.clear_shared_mesh()


func _test_01_front_facing_417_avatar_and_weakness_badge(gd: GameData) -> void:
	# 1. Verify ArtRegistry never crops back-of-head unit_player_417.png for HUD avatar
	ArtRegistry.clear_cache()
	var av: Texture2D = ArtRegistry.get_unit_avatar("player", "417")
	assert_true(av != null, "ArtRegistry.get_unit_avatar('player', '417') returns non-null texture")
	if av != null:
		var raw_path: String = av.resource_path
		if av is AtlasTexture:
			var at: AtlasTexture = av as AtlasTexture
			raw_path = at.atlas.resource_path if at.atlas != null else ""
		assert_eq(raw_path.contains("unit_player_417"), false, "417 HUD avatar NEVER crops rear-facing unit_player_417.png (got %s)" % raw_path)
		assert_true(
			raw_path.contains("hero_417_combat_avatar") or raw_path.contains("prologue/avatars/417") or raw_path.contains("prologue/portraits/417"),
			"417 HUD avatar uses genuine front-facing portrait/avatar (got %s)" % raw_path
		)

	# 2. Live BattleScreen check at both 1920x1080 and 1280x720 + Entropic Weakness HUD badge
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	for sz: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		var vp: SubViewport = SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var bs: BattleScreen = packed.instantiate() as BattleScreen
		vp.add_child(bs)
		await process_frame
		await process_frame

		var eng: BattleEngine = BattleEngine.create_battle(
			gd, "z1_riot_pair", "furnace", 31001, [], [],
			{ "weakness_stacks": 0, "equipped_elements": ["thermal", "kinetic", "gravity"] }
		)
		bs.start_external_battle(eng, { "node_label": "测试战区" })
		await process_frame
		assert_true(bs._ui_player_avatar.texture != null, "BattleScreen top-left 417 avatar loaded at %s" % str(sz))
		assert_eq(bs._weakness_badge_pill.visible, false, "Entropic Weakness badge hidden when weakness_stacks == 0 at %s" % str(sz))
		_check_bounds(bs, sz, "battle_healthy")

		eng.state.weakness_stacks = 2
		bs.refresh_all(false)
		await process_frame
		assert_eq(bs._weakness_badge_pill.visible, true, "Entropic Weakness badge visible when weakness_stacks == 2 at %s" % str(sz))
		assert_true(bs._weakness_badge_lbl.text.contains("熵蚀虚弱") and bs._weakness_badge_lbl.text.contains("40%"), "Entropic Weakness badge shows stack & -40%% penalty (got %s)" % bs._weakness_badge_lbl.text)
		_check_bounds(bs, sz, "battle_weakness")

		vp.queue_free()
		await process_frame


func _test_02_prosthetic_arm_hud_7_elements_overdrive_and_execution(gd: GameData) -> void:
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var bs: BattleScreen = packed.instantiate() as BattleScreen
	vp.add_child(bs)
	await process_frame
	await process_frame

	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 31002, [], [],
		{ "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	bs.start_external_battle(eng, { "node_label": "义体实测" })
	await process_frame

	assert_true(bs._prosthetic_widget != null, "ProstheticArmHudWidget mounted on BattleScreen")
	var pw: ProstheticArmHudWidget = bs._prosthetic_widget

	# Verify widget updates cleanly across all 7 elements
	for el: String in ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]:
		eng.state.current_element = el
		bs.refresh_all(false)
		var expected_nm: String = str((ProstheticArmSystem.ELEMENTAL_STRIKES[el] as Dictionary)["name"])
		assert_eq(pw.get_strike_name(), expected_nm, "ProstheticArmHudWidget displays %s for %s" % [expected_nm, el])
		assert_eq(pw.is_strike_ready(), true, "ProstheticArmHudWidget ready for %s" % el)

	# Verify Emergency Overdrive (+35%) activates when hand has 0 playable cards (ep = 0 & no 0-cost cards)
	eng.state.current_element = "kinetic"
	eng.state.hand.clear()
	eng.state.ep = 0
	bs.refresh_all(false)
	await process_frame
	assert_eq(pw.is_overdrive_highlighted(), true, "ProstheticArmHudWidget highlights Emergency Overdrive when 0 playable cards")
	assert_eq(pw._overdrive_banner.visible, true, "Overdrive banner visible when 0 playable cards")
	assert_true(pw._overdrive_lbl.text.contains("+35%"), "Overdrive banner advertises +35%% boost")

	# Verify [F] hotkey triggers prosthetic strike + flipbook VFX + cooling state
	var e0: Dictionary = eng.state.get_alive_enemies()[0]
	var hp_before: int = int(e0["hp"]) + int(e0["shield"])
	bs.vfx_director.clear_transient()
	var ev_f: InputEventKey = InputEventKey.new()
	ev_f.pressed = true
	ev_f.keycode = KEY_F
	bs._unhandled_input(ev_f)
	await process_frame

	var hp_after: int = int(e0["hp"]) + int(e0["shield"])
	assert_true(hp_after < hp_before, "[F] prosthetic strike dealt damage (%d -> %d)" % [hp_before, hp_after])
	assert_eq(eng.state.prosthetic_strike_used_this_turn, true, "prosthetic_strike_used_this_turn flagged after [F]")
	assert_eq(pw.is_strike_ready(), false, "ProstheticArmHudWidget transitions to cooling state")
	assert_true(pw._status_lbl.text.contains("下回合充能"), "Cooling state text shown")
	var last_vfx: Dictionary = bs.vfx_director.get_last_played_info()
	assert_eq(str(last_vfx.get("flipbook_key", "")), "prosthetic", "Prosthetic strike triggered prosthetic FlipbookVfxPlayer")
	assert_eq(bool(last_vfx.get("overdrive", false)), true, "Prosthetic strike VFX flagged overdrive=true")

	# Ensure 0 bare unstyled ColorRects in BattleScreen even with ProstheticArmHudWidget shader overlay
	var bare_cr: int = 0
	for n: Node in bs.find_children("*", "ColorRect", true, false):
		var cr: ColorRect = n as ColorRect
		if cr.material == null:
			bare_cr += 1
	assert_eq(bare_cr, 0, "BattleScreen maintains 0 bare unstyled ColorRects with v3 widgets mounted")

	vp.queue_free()
	await process_frame


func _test_03_flipbook_vfx_shaders_and_224_cards(gd: GameData) -> void:
	# 1. Verify all 3 custom v3.0 .gdshader files exist and compile cleanly
	for spath: String in [
		"res://assets/shaders/vfx_additive_flipbook.gdshader",
		"res://assets/shaders/vfx_shockwave_distortion.gdshader",
		"res://assets/shaders/prosthetic_overdrive_aura.gdshader",
	]:
		assert_true(ResourceLoader.exists(spath), "shader exists: %s" % spath)
		var sh: Shader = ResourceLoader.load(spath) as Shader
		assert_true(sh != null and sh.code.length() > 100, "shader loads cleanly: %s" % spath)
	assert_eq(FlipbookVfxPlayer.are_shaders_compiled(), true, "FlipbookVfxPlayer shaders compiled")

	# 2. Verify particle quality scaling matches low=40%, medium=75%, high=100%, ultra=140%
	var expected_scales: Dictionary = { "low": 0.40, "medium": 0.75, "high": 1.00, "ultra": 1.40 }
	for q_k: Variant in expected_scales.keys():
		GameSettingsV3.particle_quality = str(q_k)
		assert_true(absf(FlipbookVfxPlayer.get_particle_quality_multiplier() - float(expected_scales[q_k])) < 0.01, "particle quality %s -> %.2f" % [str(q_k), float(expected_scales[q_k])])
	GameSettingsV3.particle_quality = "high"

	# 3. Dispatch CardVfxDirector + FlipbookVfxPlayer across ALL 224 cards
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var dir: CardVfxDirector = CardVfxDirector.new()
	vp.add_child(dir)
	var juice: ArenaJuice = ArenaJuice.new()
	vp.add_child(juice)
	var sfx: SfxSynth = SfxSynth.new()
	vp.add_child(sfx)
	await process_frame

	dir.reset_invalid_polygon_count()
	var seen_fb_keys: Dictionary = {}
	var enemies_p: Array[Vector2] = [Vector2(860.0, 360.0), Vector2(960.0, 410.0)]
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		dir.clear_transient()
		var info: Dictionary = dir.play_card_vfx({
			"type": "card_vfx",
			"card_id": cid,
			"element": str(cdef.get("element", "universal")),
			"vfx_profile": cdef.get("vfx_profile", {}) as Dictionary,
		}, Vector2(360.0, 380.0), Vector2(860.0, 360.0), enemies_p, juice, sfx, str(cdef.get("name", cid)))
		var fbk: String = str(info.get("flipbook_key", ""))
		assert_true(FlipbookVfxPlayer.FLIPBOOK_KEYS.has(fbk), "card %s resolves valid flipbook key '%s'" % [cid, fbk])
		seen_fb_keys[fbk] = true
		var fbi: Dictionary = info.get("flipbook_info", {}) as Dictionary
		assert_eq(bool(fbi.get("shader_ready", false)), true, "flipbook shader bound for %s" % cid)
		assert_true(int(fbi.get("particle_count", 0)) >= 4, "CPUParticles2D spawned for %s" % cid)
		dir.flipbook_player.step_for_test(0.08)

	# Verify all 10 flipbook keys covered across 224 cards + prosthetic strike
	assert_eq(seen_fb_keys.size(), 10, "all 10 v3 flipbook keys exercised across 224 cards (%s)" % str(seen_fb_keys.keys()))
	dir.flipbook_player.step_for_test(1.2)
	assert_eq(dir.flipbook_player.get_active_count(), 0, "FlipbookVfxPlayer cleans up expired instances cleanly")
	assert_eq(dir.get_invalid_polygon_count(), 0, "0 invalid/un-triangulable polygons across all 224 cards")

	vp.queue_free()
	await process_frame


func _test_04_mulligan_and_auto_element_resonance(gd: GameData) -> void:
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var bs: BattleScreen = packed.instantiate() as BattleScreen
	vp.add_child(bs)
	await process_frame
	await process_frame

	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var presets: Array[Dictionary] = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 31004, presets[0]["cards"] as Array, [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "auto_element_shift": true }
	)
	bs.start_external_battle(eng, { "node_label": "调度与共鸣测试" })
	await process_frame

	# 1. Turn-1 Mulligan button visible & MulliganOverlay swaps up to 3 cards
	assert_eq(bs._mulligan_btn.visible, true, "Turn-1 Mulligan button visible before playing cards")
	bs.open_mulligan_overlay()
	await process_frame
	assert_eq(bs._mulligan_overlay.visible, true, "MulliganOverlay opens cleanly")
	_check_bounds(bs, Vector2i(1280, 720), "mulligan_overlay_720p")

	var hand_ids: Array[int] = []
	for ci: CardInstance in eng.state.hand:
		hand_ids.append(ci.instance_id)
	assert_true(hand_ids.size() >= 4, "opening hand has >= 4 cards")
	assert_eq(bs._mulligan_overlay.toggle_card(hand_ids[0]), true, "select card 1 for mulligan")
	assert_eq(bs._mulligan_overlay.toggle_card(hand_ids[1]), true, "select card 2 for mulligan")
	assert_eq(bs._mulligan_overlay.toggle_card(hand_ids[2]), true, "select card 3 for mulligan")
	assert_eq(bs._mulligan_overlay.toggle_card(hand_ids[3]), false, "4th card rejected (max 3)")
	bs._mulligan_overlay.confirm_selection()
	await process_frame

	assert_eq(bs._mulligan_overlay.visible, false, "MulliganOverlay closes after confirm")
	assert_eq(eng.state.mulligan_used, true, "engine.state.mulligan_used == true after confirm")
	assert_eq(bs._mulligan_btn.visible, false, "Turn-1 Mulligan button hides after use")
	assert_true(eng.state.check_zone_invariant().is_empty(), "zone invariant holds after UI mulligan")

	# 2. Auto-Element Resonance Shift feedback on playing equipped element card
	eng.state.current_element = "thermal"
	eng.state.ep = 6
	var rp_ci: CardInstance = eng._create_card_instance("rocket_punch", [] as Array[String], eng.state.hand)
	var e0: Dictionary = eng.state.get_alive_enemies()[0]
	e0["tile"] = eng.state.player_tile + 1
	bs.refresh_all(false)
	bs._commit_play_card(rp_ci.instance_id, { "enemy_uid": int(e0["uid"]), "tile": int(e0["tile"]) })
	await process_frame
	assert_eq(eng.state.current_element, "kinetic", "Auto-Element Resonance shifted active element to kinetic")
	assert_true(bs._last_headline.contains("相位自动共鸣") and bs._last_headline.contains("动能"), "Auto-Element Resonance callout banner popped (got '%s')" % bs._last_headline)

	# 3. Playing a card first on Turn 1 immediately locks & hides Mulligan button
	var eng2: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 31005, presets[0]["cards"] as Array, [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"] }
	)
	bs.start_external_battle(eng2, { "node_label": "首牌锁调度" })
	await process_frame
	assert_eq(bs._mulligan_btn.visible, true, "fresh Turn 1 shows Mulligan button")
	var hs_ci: CardInstance = eng2._create_card_instance("hard_shell", [] as Array[String], eng2.state.hand)
	bs._commit_play_card(hs_ci.instance_id, {})
	await process_frame
	assert_eq(bs._mulligan_btn.visible, false, "Mulligan button locks & hides after first card played")

	vp.queue_free()
	await process_frame


func _test_05_aaa_5tab_settings_and_tactical_retreat(gd: GameData) -> void:
	GameSettingsV3.load_settings(TEST_V3_SETTINGS_PATH)
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene

	for sz: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		var vp: SubViewport = SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var bs: BattleScreen = packed.instantiate() as BattleScreen
		vp.add_child(bs)
		await process_frame
		await process_frame

		var eng: BattleEngine = BattleEngine.create_battle(
			gd, "z1_riot_pair", "furnace", 31006, [], [],
			{ "weakness_stacks": 1 }
		)
		bs.start_external_battle(eng, { "node_label": "设置与撤退实测" })
		await process_frame

		# Open SettingsOverlay in-battle & sweep all 5 tabs for bounds & controls
		bs.open_settings_modal()
		await process_frame
		var sc: SettingsPanelContent = bs._settings_overlay.settings_content
		assert_eq(sc.get_tab_count(), 5, "SettingsPanelContent has 5 AAA tabs at %s" % str(sz))
		var titles: Array[String] = sc.get_tab_titles()
		assert_eq(titles, ["画面与清晰度", "音频混音", "战斗与辅助", "键位绑定", "存档与战局"], "exact 5 AAA tab names")

		for ti: int in range(5):
			sc.select_tab(ti)
			await process_frame
			_check_bounds(bs._settings_overlay, sz, "settings_tab_%d" % ti)

		# Test Tab 0 edits persist to GameSettingsV3
		sc.select_tab(0)
		sc.clarity_opt.item_selected.emit(2) # 125%
		sc.resolution_opt.item_selected.emit(2) # 1920x1080
		sc.msaa_opt.item_selected.emit(3) # 8x
		sc.quality_opt.item_selected.emit(3) # ultra
		sc.fps_opt.item_selected.emit(2) # 120 FPS
		sc.brightness_slider.value = 1.15
		assert_true(absf(GameSettingsV3.render_clarity_scale - 1.25) < 0.01, "clarity scale updated to 1.25")
		assert_eq(GameSettingsV3.window_resolution, "1920x1080", "resolution updated to 1920x1080")
		assert_eq(GameSettingsV3.msaa_2d, 3, "MSAA 2D updated to 8x")
		assert_eq(GameSettingsV3.particle_quality, "ultra", "particle quality updated to ultra")
		assert_eq(GameSettingsV3.fps_cap, 120, "FPS cap updated to 120")

		# Test Tab 1 5-channel audio sliders
		sc.select_tab(1)
		sc.master_slider.value = 0.70
		sc.bgm_slider.value = 0.60
		sc.sfx_slider.value = 0.75
		sc.voice_slider.value = 0.95
		sc.ui_slider.value = 0.50
		assert_true(absf(GameSettingsV3.ui_vol - 0.50) < 0.01, "UI channel volume persisted")

		# Test Tab 2 gameplay controls
		sc.select_tab(2)
		sc.anim_speed_opt.item_selected.emit(1) # 1.5x
		sc.hitstop_chk.button_pressed = false
		assert_true(absf(GameSettingsV3.battle_anim_speed - 1.5) < 0.01, "battle_anim_speed updated to 1.5x")
		assert_eq(GameSettingsV3.hitstop_enabled, false, "hitstop_enabled updated to false")

		# Test Tab 3 custom keybinding + conflict swap
		sc.select_tab(3)
		var swap_res: Dictionary = sc.apply_captured_key("prosthetic_strike", KEY_G)
		assert_eq(bool(swap_res.get("ok", false)), true, "rebind prosthetic_strike -> G succeeded")
		assert_eq(GameSettingsV3.get_keybind("prosthetic_strike"), KEY_G, "GameSettingsV3 keybind updated to G")
		var conflict_res: Dictionary = sc.apply_captured_key("prosthetic_strike", KEY_E)
		assert_eq(str(conflict_res.get("swapped_with", "")), "interact", "conflict with interact automatically swapped")
		assert_eq(GameSettingsV3.get_keybind("interact"), KEY_G, "interact received swapped key G")

		# Verify roundtrip reload from disk
		assert_eq(GameSettingsV3.save_settings(TEST_V3_SETTINGS_PATH), OK, "GameSettingsV3 saved to disk")
		GameSettingsV3.reset_defaults()
		assert_eq(GameSettingsV3.load_settings(TEST_V3_SETTINGS_PATH), true, "GameSettingsV3 reloaded from disk")
		assert_true(absf(GameSettingsV3.render_clarity_scale - 1.25) < 0.01, "reloaded clarity scale == 1.25")
		assert_eq(GameSettingsV3.window_resolution, "1920x1080", "reloaded resolution == 1920x1080")
		assert_eq(GameSettingsV3.get_keybind("prosthetic_strike"), KEY_E, "reloaded prosthetic_strike == E")

		# Test Tab 4 out-of-battle shows 4 save slots (Autosave + 3 manual)
		sc.set_context(false, null, 0)
		sc.select_tab(4)
		await process_frame
		assert_eq(sc._save_slots_box.visible, true, "out-of-battle shows save slots container")
		assert_eq(sc._in_battle_box.visible, false, "out-of-battle hides in-battle retreat box")
		assert_true(sc.find_child("SaveSlotCard_0", true, false) != null, "Autosave slot 0 card present")
		assert_true(sc.find_child("SaveSlotCard_3", true, false) != null, "Manual save slot 3 card present")

		# Test Tab 4 in-battle locks saves & triggers TacticalRetreatConfirmModal -> battle_retreated signal!
		sc.set_context(true, null, 1)
		sc.select_tab(4)
		await process_frame
		assert_eq(sc._save_slots_box.visible, false, "in-battle locks manual save slots")
		assert_eq(sc._in_battle_box.visible, true, "in-battle shows Emergency Retreat panel")
		assert_true(sc.retreat_battle_btn != null and sc.retreat_battle_btn.visible, "Emergency Retreat button visible in battle")

		var retreated: Dictionary = { "fired": false, "payload": {} }
		bs.battle_retreated.connect(func(p: Dictionary) -> void:
			retreated["fired"] = true
			retreated["payload"] = p
		)
		sc.retreat_battle_btn.pressed.emit()
		await process_frame
		assert_eq(bs._settings_overlay.visible, false, "SettingsOverlay closed when opening Retreat modal")
		assert_eq(bs._retreat_modal.visible, true, "TacticalRetreatConfirmModal opened")
		assert_true(bs._retreat_modal._penalty_lbl.text.contains("2 层") and bs._retreat_modal._penalty_lbl.text.contains("40%"), "Retreat modal computes 1 -> 2 stacks (-40%%)")
		assert_true(bs._retreat_modal._guide_lbl.text.contains("星际商人") and bs._retreat_modal._guide_lbl.text.contains("逆熵活性修复剂"), "Retreat modal guides player to Interstellar Merchant recovery potion")
		_check_bounds(bs._retreat_modal, sz, "retreat_modal")

		bs._retreat_modal.confirm_retreat()
		await process_frame
		assert_eq(bool(retreated["fired"]), true, "BattleScreen.battle_retreated emitted on confirm at %s" % str(sz))
		var pl: Dictionary = retreated["payload"] as Dictionary
		assert_eq(int(pl.get("next_weakness_stacks", 0)), 2, "retreat payload carries next_weakness_stacks == 2")
		assert_eq(int(pl.get("next_penalty_pct", 0)), 40, "retreat payload carries next_penalty_pct == 40")

		vp.queue_free()
		await process_frame
