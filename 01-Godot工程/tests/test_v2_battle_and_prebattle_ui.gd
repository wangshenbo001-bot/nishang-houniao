extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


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
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader loads all data")
	if not bool(loaded.get("ok", false)):
		return
	var gd: GameData = loaded["data"] as GameData
	assert_eq(gd.cards.size(), 224, "224 cards loaded")

	await _test_v21_cyber_typography_and_plates()
	await _test_prebattle_loadout_ui(gd)
	await _test_cardview_v2_all_192_cards(gd)
	await _test_vfx_director_all_192_cards_and_26_styles(gd)
	await _test_ep_breakthrough_ceremony_all_milestones()
	await _test_battle_screen_v2_integration_and_audit(gd)

	ArtRegistry.clear_cache()
	CommercialUiTheme.clear_v2_cache()
	UnitToken.clear_shared_mesh()


func _test_v21_cyber_typography_and_plates() -> void:
	# Verify all 4 SIL OFL-1.1 sci-fi font files exist and load cleanly
	for fpath: String in [
		CommercialUiTheme.FONT_ORBITRON_BOLD,
		CommercialUiTheme.FONT_CHAKRA_BOLD,
		CommercialUiTheme.FONT_CHAKRA_SEMIBOLD,
		CommercialUiTheme.FONT_SHARETECH_MONO,
	]:
		assert_true(ResourceLoader.exists(fpath), "v2.1 OFL font exists: %s" % fpath)
	var disp_f: Font = CommercialUiTheme.get_display_font()
	var tact_f: Font = CommercialUiTheme.get_tactical_font(false)
	var tact_b: Font = CommercialUiTheme.get_tactical_font(true)
	var tele_f: Font = CommercialUiTheme.get_telemetry_font()
	assert_true(disp_f is FontVariation, "v2.1 display font is composite FontVariation (Orbitron + emboldened NotoSansSC)")
	assert_true(tact_f is FontVariation, "v2.1 tactical font is composite FontVariation (ChakraPetch-SemiBold + emboldened NotoSansSC)")
	assert_true(tact_b is FontVariation, "v2.1 tactical bold font is composite FontVariation (ChakraPetch-Bold + emboldened NotoSansSC)")
	assert_true(tele_f is FontVariation, "v2.1 telemetry font is composite FontVariation (ShareTechMono + NotoSansSC)")
	assert_true(not (disp_f as FontVariation).fallbacks.is_empty(), "v2.1 display font carries CJK fallback")
	assert_true(not (tact_f as FontVariation).fallbacks.is_empty(), "v2.1 tactical font carries CJK fallback")
	assert_true(not (tele_f as FontVariation).fallbacks.is_empty(), "v2.1 telemetry font carries CJK fallback")

	# Verify asymmetric 45° cut-corner polygon triangulates cleanly across small/medium/large panels
	for sz_p: Vector2 in [Vector2(48.0, 24.0), Vector2(360.0, 112.0), Vector2(720.0, 500.0), Vector2(1880.0, 74.0)]:
		var poly: PackedVector2Array = CommercialUiTheme.build_asymmetric_cyber_poly(Rect2(Vector2.ZERO, sz_p), 18.0, 5.0, 22.0, 5.0, true)
		var tris: PackedInt32Array = Geometry2D.triangulate_polygon(poly)
		assert_true(not tris.is_empty(), "v2.1 asymmetric cyber polygon triangulates cleanly at %s" % str(sz_p))

	# Verify apply_cyber_label_style configures outline + shadow
	var lbl: Label = Label.new()
	CommercialUiTheme.apply_cyber_label_style(lbl, "display", CommercialUiTheme.COL_CYBER_CYAN, 20)
	assert_true(lbl.get_theme_constant("outline_size") >= 3, "v2.1 display cyber label has >= 3px ink outline")
	assert_eq(lbl.get_theme_constant("shadow_offset_y"), 2, "v2.1 display cyber label has 2px drop shadow")
	lbl.free()


func _test_prebattle_loadout_ui(gd: GameData) -> void:
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	# Add extra elemental cards for testing 7-element loadout & recommendations
	for cid_v: Variant in gd.cards.keys():
		var cid: String = str(cid_v)
		var cdef: Dictionary = gd.get_card(cid)
		if not bool(cdef.get("uncollectible", false)) and not col.has(cid):
			col[cid] = DeckBuilder.copy_limit_for_card(cdef)

	# 1. Bounds check at both 1280x720 and 1920x1080
	for sz: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var vp: SubViewport = SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var ui: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
		ui.theme = UiTheme.build_theme()
		vp.add_child(ui)
		var unlocked_partial: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic"]
		ui.open_briefing(gd, "z2_boss_smelter", unlocked_partial, col, [], 0, { "start_weather": "heatwave" })
		await process_frame
		await process_frame
		assert_true(ui.visible, "PreBattleLoadoutUI visible at %s" % str(sz))
		_check_bounds(ui, sz, "prebattle")
		vp.queue_free()
		await process_frame

	# 2. Interactive workflow: Enemy briefing, 3-element enforcement, 5x30 presets, Smart Build, signal emission
	var vp2: SubViewport = SubViewport.new()
	vp2.size = Vector2i(1920, 1080)
	root.add_child(vp2)
	var pre: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
	pre.theme = UiTheme.build_theme()
	vp2.add_child(pre)
	var unlocked: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic", "pressure"]
	pre.open_briefing(gd, "z2_boss_smelter", unlocked, col, [], 0, { "start_weather": "heatwave" })
	await process_frame

	var br: Dictionary = pre.get_briefing()
	assert_eq(str(br.get("encounter_id", "")), "z2_boss_smelter", "briefing encounter_id populated")
	assert_true((br.get("enemies", []) as Array).size() >= 1, "briefing enemy roster populated")
	assert_eq(pre._enemy_list_vb.get_child_count(), (br.get("enemies", []) as Array).size(), "enemy dossier cards match briefing enemy count")

	# Wave 4B P1-3 regression: L-bracket inner padding >= 22x14 & weather box smart wrap with 0 truncation
	for pname_panel: String in ["PreBattleHeader", "OpponentDossierPanel", "ElementLoadoutRack", "PresetWorkbenchPanel", "ActiveDeckPanel"]:
		var pnode: PanelContainer = pre.find_child(pname_panel, true, false) as PanelContainer
		assert_true(pnode != null, "PreBattle panel exists: %s" % pname_panel)
		if pnode != null:
			var sb: StyleBoxFlat = pnode.get_theme_stylebox("panel") as StyleBoxFlat
			assert_true(sb != null and sb.content_margin_left >= 22.0 and sb.content_margin_top >= 14.0, "P1-3 %s L-bracket safe padding >= 22x14" % pname_panel)
	assert_eq(pre._weather_desc_lbl.clip_text, false, "P1-3 weather forecast label disables clip_text")
	assert_eq(pre._weather_desc_lbl.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART, "P1-3 weather forecast label enables smart wrap")
	assert_true(pre._weather_desc_lbl.custom_minimum_size.x >= 360.0, "P1-3 weather forecast label wide enough for full TOI-700d text")

	# v2.1 Cosmic-Cyberpunk PreBattle Console verification
	assert_true(pre._holo_stage_ctrl != null and pre._holo_stage_ctrl.size.y >= 180.0, "v2.1 HoloTargetProjectionStage renders heroic projection height >= 180px")
	assert_true(pre._holo_sprite_rect != null and pre._holo_sprite_rect.texture != null, "v2.1 HoloEnemySprite displays projected boss/enemy artwork")
	assert_true(pre._triad_reactor_ctrl != null and pre._triad_reactor_ctrl.size.y >= 70.0, "v2.1 TriadHexReactorMatrix mounted above element arsenal")
	assert_true(pre._deck_list_vb.get_child_count() >= 5, "v2.1 Panoramic Card-Art Decklist cartridges populated")
	assert_true(pre._engage_btn.find_child("CyberEngageBackdrop", false, false) != null, "v2.1 Mecha Ignition ENGAGE trigger backdrop mounted")

	# 3-element selection limit enforcement
	assert_eq(pre.get_equipped_elements().size(), 3, "initial preset equips 3 elements")
	assert_eq(pre.toggle_element("radiation"), false, "locked element radiation cannot be selected")
	assert_eq(pre.toggle_element("electromagnetic"), false, "4th unlocked element rejected while 3 equipped")
	var first_el: String = pre.get_equipped_elements()[0]
	assert_eq(pre.toggle_element(first_el), true, "deselecting 1 of 3 elements succeeds")
	assert_eq(pre.get_equipped_elements().size(), 2, "2 elements equipped after deselect")
	assert_eq(pre.toggle_element("electromagnetic"), true, "selecting electromagnetic as 3rd element succeeds")
	assert_eq(pre.get_equipped_elements().size(), 3, "3 elements equipped after swap")
	assert_true(pre.get_equipped_elements().has("electromagnetic"), "electromagnetic is now equipped")

	# 5x30 Preset switching
	for slot: int in range(DeckBuilder.PRESET_SLOTS):
		pre.select_preset(slot)
		assert_eq(pre.get_active_preset_index(), slot, "switched to preset slot %d" % slot)
		assert_eq(pre.get_deck_cards().size(), DeckBuilder.DECK_SIZE, "preset %d has 30 cards" % slot)

	# Collection drawer & deck edit
	pre.toggle_collection_drawer()
	assert_true(pre._collection_drawer_panel.visible, "collection swap drawer expands")
	var rem_cid: String = pre.get_deck_cards()[0]
	assert_eq(pre.remove_card_from_deck(rem_cid), true, "removing 1 card from 30-card deck succeeds")
	assert_eq(pre.get_deck_cards().size(), 29, "deck size is 29 after remove")
	assert_eq(pre._engage_btn.disabled, true, "ENGAGE disabled when deck has 29 cards")
	assert_eq(pre.add_card_to_deck(rem_cid), true, "adding card back restores 30 cards")
	assert_eq(pre.get_deck_cards().size(), 30, "deck size restored to 30")
	assert_eq(pre._engage_btn.disabled, false, "ENGAGE enabled when deck is legal 30 cards")

	# Smart Counter-Build button
	var rec: Dictionary = pre.apply_smart_recommendation()
	assert_true(bool(rec.get("ok", false)), "Smart Counter-Build produces valid recommendation")
	assert_eq(pre.get_deck_cards().size(), 30, "Smart Counter-Build populates 30 cards")
	assert_true(pre.get_equipped_elements().size() <= 3 and not pre.get_equipped_elements().is_empty(), "Smart Counter-Build selects 1..3 elements")

	# Confirm & signal emission
	var sig_result: Dictionary = { "fired": false, "elems": [], "cards": [], "slot": -1 }
	pre.loadout_confirmed.connect(func(eq: Array, dc: Array, sl: int) -> void:
		sig_result["fired"] = true
		sig_result["elems"] = eq
		sig_result["cards"] = dc
		sig_result["slot"] = sl
	)
	assert_eq(pre.confirm_loadout(), true, "confirm_loadout succeeds on valid loadout")
	assert_eq(bool(sig_result["fired"]), true, "loadout_confirmed signal emitted")
	assert_eq((sig_result["cards"] as Array).size(), 30, "loadout_confirmed carries 30 cards")
	assert_true((sig_result["elems"] as Array).size() <= 3, "loadout_confirmed carries <= 3 elements")
	assert_eq(pre.visible, false, "PreBattleLoadoutUI hides after confirm")

	# Auto-confirm headless flag
	pre.auto_confirm_headless = true
	sig_result["fired"] = false
	pre.open_briefing(gd, "z1_riot_pair", unlocked, col, [], 0, {})
	assert_eq(bool(sig_result["fired"]), true, "auto_confirm_headless immediately emits loadout_confirmed")
	assert_eq(pre.visible, false, "auto_confirm_headless does not block UI")

	vp2.queue_free()
	await process_frame


func _test_cardview_v2_all_192_cards(gd: GameData) -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)

	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 7777, [], [],
		{ "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	var cv: CardView = CardView.new()
	cv.theme = UiTheme.build_theme()
	vp.add_child(cv)
	await process_frame

	var missing_art: int = 0
	var missing_frame: int = 0
	var clipped: int = 0
	var overcap_count: int = 0
	var bare_colorrects_in_card: int = 0

	for node: Node in cv.find_children("*", "ColorRect", true, false):
		var cr: ColorRect = node as ColorRect
		if cr.material == null:
			bare_colorrects_in_card += 1
	assert_eq(bare_colorrects_in_card, 0, "CardView v2 has 0 bare unstyled ColorRects")

	for cid_v: Variant in gd.cards.keys():
		var cid: String = str(cid_v)
		var cdef: Dictionary = gd.get_card(cid)
		var ci: CardInstance = eng._create_card_instance(cid, [], eng.state.hand)
		var el: String = str(cdef.get("element", ""))
		eng.state.ep = 18
		eng.state.current_element = el if el != "" else "thermal"
		cv.render_card(ci, eng, "normal", false, false)
		await process_frame

		if cv.get_art_texture() == null:
			missing_art += 1
		if cv.get_frame_texture() == null:
			missing_frame += 1

		var lbl: Label = cv._desc_lbl
		var total_lines: int = lbl.get_line_count()
		var vis_lines: int = lbl.get_visible_line_count()
		var line_h: int = lbl.get_line_height()
		var ls: int = lbl.get_theme_constant("line_spacing")
		var needed_h: float = float(total_lines) * float(line_h) + float(maxi(0, total_lines - 1)) * float(ls)
		if vis_lines < total_lines or needed_h > lbl.size.y + 1.5:
			clipped += 1

		var expected_overcap: bool = (int(roundf(float(cdef.get("cost", 0)))) >= 11 or str(cdef.get("rarity", "")) == "mythic")
		assert_eq(cv.is_overcap_card(), expected_overcap, "CardView overcap flag matches for %s" % cid)
		if expected_overcap:
			overcap_count += 1

	assert_eq(missing_art, 0, "CardView v2: 0 missing art textures across all 192 cards")
	assert_eq(missing_frame, 0, "CardView v2: 0 missing frame textures across all 192 cards")
	assert_eq(clipped, 0, "CardView v2: 0 clipped descriptions across all 192 cards")
	assert_eq(overcap_count, 9, "CardView v2: all 9 Mythic 11-14 EP Overcap Ultimates flagged")
	assert_true(cv._using_v2_frame, "P1-1 CardView uses painted v2 frames")
	assert_true(cv._desc_vb.offset_left >= 7.0 and cv._desc_vb.offset_right <= -7.0 and cv._desc_vb.offset_bottom <= -3.0, "P1-1 CardView v2 desc safe inset >= 7px horiz / 3px bottom")

	cv.queue_free()
	vp.queue_free()
	await process_frame


func _test_vfx_director_all_192_cards_and_26_styles(gd: GameData) -> void:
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

	var supported: Array[String] = CardVfxDirector.get_supported_styles()
	assert_eq(supported.size(), 26, "CardVfxDirector supports all 26 VFX style families")

	var seen_styles: Dictionary = {}
	var seen_vfx_ids: Dictionary = {}
	var mythic_triggered: int = 0
	var enemies_pos: Array[Vector2] = [Vector2(860.0, 360.0), Vector2(960.0, 410.0)]

	for cid_v: Variant in gd.cards.keys():
		var cid: String = str(cid_v)
		var cdef: Dictionary = gd.get_card(cid)
		var prof: Dictionary = cdef.get("vfx_profile", {}) as Dictionary
		assert_true(not prof.is_empty(), "card %s has vfx_profile" % cid)
		var style: String = str(prof.get("style", ""))
		assert_true(supported.has(style), "style '%s' for card %s is explicitly supported" % [style, cid])

		dir.clear_transient()
		var ev: Dictionary = {
			"type": "card_vfx",
			"card_id": cid,
			"element": str(cdef.get("element", "universal")),
			"target_tile": 9,
			"target_enemy_uid": 1,
			"vfx_profile": prof,
		}
		var info: Dictionary = dir.play_card_vfx(ev, Vector2(360.0, 380.0), Vector2(860.0, 360.0), enemies_pos, juice, sfx, str(cdef.get("name", cid)))
		assert_eq(str(info.get("style", "")), style, "director played exact style for %s" % cid)
		assert_true(dir.get_active_effect_count() >= 1, "director spawned active effect layer for %s" % cid)
		seen_styles[style] = true
		seen_vfx_ids[str(info.get("vfx_id", ""))] = true
		if bool(info.get("is_mythic", false)):
			mythic_triggered += 1
			assert_true(dir.get_active_effect_count() >= 2, "mythic card %s spawned both finisher effect + overcap callout banner" % cid)

	assert_eq(seen_styles.size(), 26, "all 26 distinct VFX style families exercised")
	assert_eq(seen_vfx_ids.size(), 224, "all 224 unique card vfx_ids exercised")
	assert_eq(mythic_triggered, 9, "all 9 Mythic Overcap Ultimates triggered mythic spectacle")

	# Wave 4B P0-1 regression: validate safe polygon triangulation across ALL 192 cards at multiple phase slices (0 invalid polygons!)
	dir.reset_invalid_polygon_count()
	assert_eq(CardVfxDirector.is_valid_triangulable_polygon(PackedVector2Array([Vector2(0, 0), Vector2(0, 0), Vector2(1, 0)])), false, "P0-1 degenerate polygon rejected by guard")
	assert_eq(CardVfxDirector.is_valid_triangulable_polygon(PackedVector2Array([Vector2(0, 0), Vector2(40, 0), Vector2(40, 30), Vector2(0, 30)])), true, "P0-1 valid quad accepted by guard")
	for cid_v2: Variant in gd.cards.keys():
		var cid2: String = str(cid_v2)
		var cdef2: Dictionary = gd.get_card(cid2)
		dir.clear_transient()
		dir.play_card_vfx({
			"type": "card_vfx",
			"card_id": cid2,
			"element": str(cdef2.get("element", "universal")),
			"vfx_profile": cdef2.get("vfx_profile", {}) as Dictionary,
		}, Vector2(360.0, 380.0), Vector2(860.0, 360.0), enemies_pos, null, null, str(cdef2.get("name", cid2)))
		for u_slice: float in [0.05, 0.45, 0.92]:
			for fx_d: Dictionary in dir._effects:
				fx_d["t"] = float(fx_d["dur"]) * u_slice
			if not dir._mythic_banner.is_empty():
				dir._mythic_banner["t"] = float(dir._mythic_banner["dur"]) * u_slice
			dir.queue_redraw()
	await process_frame
	assert_eq(dir.get_invalid_polygon_count(), 0, "P0-1 CardVfxDirector: 0 invalid/un-triangulable polygons across all 192 cards")

	vp.queue_free()
	await process_frame


func _test_ep_breakthrough_ceremony_all_milestones() -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)

	var cer: EpBreakthroughCeremonyUI = EpBreakthroughCeremonyUI.new()
	cer.theme = UiTheme.build_theme()
	vp.add_child(cer)
	await process_frame

	var counter: Dictionary = { "n": 0 }
	cer.ceremony_completed.connect(func() -> void: counter["n"] = int(counter["n"]) + 1)

	var chapters: Array[String] = ["ch00", "ch02", "ch04", "ch06", "ch08", "ch10", "ch12", "ch13"]
	for i: int in range(chapters.size()):
		var ch_id: String = chapters[i]
		var expected_new_ep: int = 5 + i
		var expected_prev_ep: int = 4 + i
		assert_eq(cer.play_ceremony(ch_id), true, "ceremony plays for %s" % ch_id)
		await process_frame
		assert_true(cer.is_ceremony_active(), "ceremony active for %s" % ch_id)
		assert_true(cer._numeral_lbl.text.contains("%d EP" % expected_prev_ep) and cer._numeral_lbl.text.contains("%d EP" % expected_new_ep), "numeral morphs %d -> %d EP for %s" % [expected_prev_ep, expected_new_ep, ch_id])
		assert_true(cer._overcap_lbl.text.contains("%d EP" % EpProgression.compute_overcap_limit(expected_new_ep)), "overcap ceiling displayed for %s" % ch_id)
		assert_true(cer._title_lbl.text.length() >= 4, "ceremony title non-empty for %s" % ch_id)
		assert_true(cer._quote_lbl.text.length() >= 10, "ceremony quote non-empty for %s" % ch_id)
		assert_eq(cer._note_lbl.text.contains("->"), false, "P2-2 ceremony note uses Unicode → (0 ASCII '->') for %s" % ch_id)
		assert_true(cer._core_crest != null and cer._core_crest.visible and cer._core_crest.texture != null, "P2-2 ceremony crest displays ep_breakthrough_core.png for %s" % ch_id)
		_check_bounds(cer, Vector2i(1280, 720), "ceremony_%s" % ch_id)
		cer.complete_immediately()
		assert_eq(cer.is_ceremony_active(), false, "ceremony hides on complete for %s" % ch_id)

	assert_eq(int(counter["n"]), 8, "ceremony_completed emitted for all 8 milestones (5..12 EP)")

	# Also verify ch14 alias resolves cleanly to 11->12 EP capstone
	assert_eq(cer.play_ceremony("ch14"), true, "ceremony accepts ch14 alias")
	assert_true(cer._numeral_lbl.text.contains("12 EP"), "ch14 alias displays 12 EP")
	cer.complete_immediately()

	vp.queue_free()
	await process_frame


func _test_battle_screen_v2_integration_and_audit(gd: GameData) -> void:
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	assert_true(packed != null, "battle_screen.tscn loads")
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var bs: BattleScreen = packed.instantiate() as BattleScreen
	vp.add_child(bs)
	await process_frame
	await process_frame

	# 1. Pre-battle -> 3-element combat flow via BattleScreen.show_pre_battle_briefing
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	bs.show_pre_battle_briefing("z1_riot_pair", "furnace", 1024, ["kinetic", "thermal", "gravity", "electromagnetic"], col, [], 0, {})
	await process_frame
	assert_true(bs.pre_battle_ui.visible, "BattleScreen opened PreBattleLoadoutUI")
	bs.pre_battle_ui.apply_smart_recommendation()
	var chosen_elems: Array[String] = bs.pre_battle_ui.get_equipped_elements()
	bs.pre_battle_ui.confirm_loadout()
	await process_frame

	assert_eq(bs.pre_battle_ui.visible, false, "PreBattleLoadoutUI closed after confirm")
	assert_true(bs.engine != null, "BattleEngine created from pre-battle loadout")
	assert_eq(bs.engine.state.equipped_elements, chosen_elems, "BattleState received exact 3 equipped elements")
	assert_eq(bs._shift_console.get_order(), chosen_elems, "ElementShiftConsole shows ONLY the 3 equipped elements in battle")
	assert_eq(bs._shift_console.is_compact(), false, "3-element switcher uses clean triad list layout")

	# Verify hotkey_shift maps Keys 1/2/3 to the 3 equipped elements
	bs.engine.state.ep = 10
	var alt_idx: int = 1 if chosen_elems[0] == bs.engine.state.current_element else 0
	var expected_el: String = chosen_elems[alt_idx]
	assert_eq(bs.hotkey_shift(alt_idx), true, "hotkey_shift switches among the 3 equipped elements")
	assert_eq(bs.engine.state.current_element, expected_el, "active element switched to equipped slot %d (%s)" % [alt_idx, expected_el])
	assert_eq(bs.hotkey_shift(4), false, "hotkey 5 ignored when only 3 elements equipped")

	# 2. Dual-Ring Overcap EP Reactor readout test (reserve + active overcap)
	bs.engine.state.ep_max = 8
	bs.engine.state.ep = 8
	bs.engine.state.stored_ep = 4
	bs.refresh_all(false)
	assert_true(bs._ep_reactor._sub_lbl.text.contains("蓄+4"), "EpReactorWidget displays stored_ep reserve (got %s)" % bs._ep_reactor._sub_lbl.text)
	assert_true(bs._top_ep_lbl.text.contains("(+4)"), "Top EP badge displays stored_ep (+4)")

	bs.engine.state.ep = 12
	bs.engine.state.stored_ep = 0
	bs.refresh_all(false)
	assert_true(bs._ep_reactor._sub_lbl.text.contains("超限+4"), "EpReactorWidget displays Overcap surge (got %s)" % bs._ep_reactor._sub_lbl.text)

	# 3. Live card play triggers CardVfxDirector via BattleStage visual event pipeline
	# Note: Track 2E balance guard prevents Turn-1 Mythic OTK; advance to Turn 2 for legitimate Overcap cast
	var ult_ci: CardInstance = bs.engine._create_card_instance("ult_uni_entropy_reversal", [], bs.engine.state.hand)
	bs.engine.state.turn = 2
	bs.engine.state.ep = 14
	bs.vfx_director.clear_transient()
	bs.refresh_all(false)
	bs.handle_card_click(ult_ci.instance_id)
	await process_frame
	var last_vfx: Dictionary = bs.vfx_director.get_last_played_info()
	assert_eq(str(last_vfx.get("card_id", "")), "ult_uni_entropy_reversal", "playing Mythic card dispatches card_vfx to CardVfxDirector")
	assert_eq(bool(last_vfx.get("is_mythic", false)), true, "Mythic Overcap Ultimate triggers mythic spectacle in live battle")

	# Wave 4B P0-1B regression: Overcap banner rect strictly clear of Left Player HUD & Right Enemy HUD, and suppresses simultaneous boss intro!
	bs.vfx._intro_active = true
	assert_eq(bs.vfx._intro_active, true, "boss intro active before Overcap callout")
	bs.vfx_director.play_card_vfx({
		"card_id": "ult_thermal_supernova",
		"element": "thermal",
		"vfx_profile": gd.get_card("ult_thermal_supernova").get("vfx_profile", {}) as Dictionary,
	}, Vector2(360.0, 380.0), Vector2(860.0, 360.0), [Vector2(860.0, 360.0)], null, null, "双极超新星")
	assert_eq(bs.vfx._intro_active, false, "P0-1B Overcap callout suppresses simultaneous boss intro banner")
	for check_sz: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		vp.size = check_sz
		await process_frame
		await process_frame
		var ob_r: Rect2 = bs.vfx_director.get_mythic_banner_rect()
		var pl_r: Rect2 = bs._ui_player_panel.get_global_rect()
		var en_r: Rect2 = bs._ui_enemy_panel.get_global_rect()
		assert_eq(ob_r.intersects(pl_r), false, "P0-1B Overcap banner %s does not intersect Left Player HUD %s at %s" % [str(ob_r), str(pl_r), str(check_sz)])
		assert_eq(ob_r.intersects(en_r), false, "P0-1B Overcap banner %s does not intersect Right Enemy HUD %s at %s" % [str(ob_r), str(en_r), str(check_sz)])
		assert_true(ob_r.size.x <= 680.5, "P0-1B Overcap banner width <= 680px at %s (got %.1f)" % [str(check_sz), ob_r.size.x])
	vp.size = Vector2i(1280, 720)
	await process_frame

	# 4. Ceremony trigger via BattleScreen
	assert_eq(bs.show_ep_breakthrough_ceremony("ch06"), true, "BattleScreen triggers EpBreakthroughCeremonyUI")
	assert_true(bs.ep_ceremony_ui.visible, "EpBreakthroughCeremonyUI visible on BattleScreen")
	bs.ep_ceremony_ui.complete_immediately()

	# 4b. v2.1 R2 P1-4 regression: 8-card (and 10-card) FannedHand leftmost card stays strictly >= ElementShiftConsole.right + 8px
	while bs.engine.state.hand.size() < 8:
		bs.engine._create_card_instance("pulse", [], bs.engine.state.hand)
	for hand_sz: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		vp.size = hand_sz
		await process_frame
		bs.refresh_all(false)
		await process_frame
		var cvs8: Array[CardView] = bs._hand.get_card_views()
		assert_true(cvs8.size() >= 8, "P1-4 8-card hand rendered at %s" % str(hand_sz))
		var first_cv: CardView = cvs8[0]
		var last_cv: CardView = cvs8[cvs8.size() - 1]
		var shift_r: Rect2 = bs._shift_console.get_global_rect()
		var end_btn_r: Rect2 = bs._end_turn_btn.get_global_rect()
		var card1_left: float = bs._hand.global_position.x + first_cv.position.x
		var tilt_rad: float = deg_to_rad(absf(first_cv.rotation_degrees))
		var rot_inset_x: float = FannedHand.CARD_H * 0.88 * sin(tilt_rad)
		var card1_rot_left: float = card1_left - rot_inset_x
		var card8_right: float = bs._hand.global_position.x + last_cv.position.x + FannedHand.CARD_W
		assert_true(
			card1_left >= shift_r.end.x + 8.0 and card1_rot_left >= shift_r.end.x + 8.0,
			"P1-4 8-card hand leftmost card (x=%.1f, rotated=%.1f) >= ElementShiftConsole.right + 8px (%.1f) at %s" % [card1_left, card1_rot_left, shift_r.end.x + 8.0, str(hand_sz)]
		)
		if hand_sz.x >= 1920:
			assert_true(card1_left >= 312.0, "P1-4 8-card hand leftmost card >= 312px at 1920x1080 (got %.1f)" % card1_left)
		assert_true(
			card8_right <= end_btn_r.position.x - 4.0,
			"P1-4 8-card hand rightmost card (%.1f) clears EndTurnButton (%.1f) at %s" % [card8_right, end_btn_r.position.x, str(hand_sz)]
		)
	vp.size = Vector2i(1280, 720)
	await process_frame

	# 5. Audit scan: ZERO bare unstyled placeholder ColorRect HUD blocks in BattleScreen!
	var bare_colorrects: Array[String] = []
	for node: Node in bs.find_children("*", "ColorRect", true, false):
		var cr: ColorRect = node as ColorRect
		if cr.material == null:
			bare_colorrects.append(str(bs.get_path_to(cr)))
	assert_eq(bare_colorrects.size(), 0, "BattleScreen has 0 bare unstyled ColorRect HUD blocks (found=%s)" % ", ".join(bare_colorrects))

	vp.queue_free()
	await process_frame
