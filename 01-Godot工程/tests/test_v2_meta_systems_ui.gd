extends SceneTree
## Wave 2 Track 2B Headless Verification Suite:
## 1. 4-Branch Constellation Tech Tree UI (17 nodes, prereqs, 3-tier wallet & planet locate, 0 clip)
## 2. 4-Tab Armory Backpack UI (14 specialties, 192-card codex & explicit acquisition text, 5x30 presets, 8 crew)
## 3. Linked Detective Clue Board UI (causal edges, thread filters, 5-tier epistemic gate CH00..CH14)
## 4. InterstellarMerchantUI & CrewCommissionUI (singles, element pack, mythic synthesis, all 8 crew commissions)
## 5. Star Map Dynamic Backtracking Alerts + 14/14 Spheres Visibility & Zero-Overlap Regression

const TEST_SAVE_PATH: String = "user://test_v2_meta_systems_ui_save.json"

var passed: int = 0
var failed: int = 0
var gd: GameData = null
var pd: PrologueData = null
var reg: OntologyRegistry = null


func _initialize() -> void:
	await _run_all()
	_cleanup_save()
	ArtRegistry.clear_cache()
	PrologueTheme.clear_cache()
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


func _cleanup_save() -> void:
	for p: String in [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _make_state() -> PrologueStateManager:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(202602)
	st.ensure_v2_presets_initialized(gd)
	return st


func _is_inside_scroll(node: Node, stop_at: Node) -> bool:
	var p: Node = node.get_parent()
	while p != null and p != stop_at:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func _check_bounds_inside(ui: Control, sz: Vector2i, label: String) -> void:
	var screen: Rect2 = Rect2(Vector2(-2.0, -2.0), Vector2(sz) + Vector2(4.0, 4.0))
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
	assert_eq(offscreen, 0, "%s: 0 offscreen visible controls at %s" % [label, str(sz)])


func _run_all() -> void:
	await process_frame
	_cleanup_save()
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "GameData loads cleanly")
	gd = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "PrologueData loads cleanly")
	pd = pd_res.get("data") as PrologueData
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads cleanly")
	reg = reg_res.get("registry") as OntologyRegistry
	if gd == null or pd == null or reg == null:
		return

	var tests: Array[String] = [
		"test_01_constellation_tech_tree_ui",
		"test_02_armory_backpack_14mats_192codex_5x30presets",
		"test_03_clue_board_causal_graph_and_epistemic_gates",
		"test_04_interstellar_merchant_and_8_crew_commissions",
		"test_05_star_map_dynamic_alerts_and_14_sphere_regression",
		"test_06_v21_cyber_cosmos_chrome_and_explore_hud",
	]
	for t: String in tests:
		var res: Variant = await call(t)
		if res != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly" % t)


func test_01_constellation_tech_tree_ui() -> bool:
	var st: PrologueStateManager = _make_state()
	st.set_flag("m2_em_unlocked", true)
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)

	var tree: PrologueSkillTreeModal = PrologueSkillTreeModal.new()
	vp.add_child(tree)
	await process_frame
	tree.open_tree(st, pd, gd)
	await process_frame
	await process_frame

	assert_true(tree.is_open(), "TechTree opens")
	assert_eq(tree.get_all_node_ids().size(), 17, "4-branch constellation matrix has 17 nodes")
	for bid: String in ["combat", "entropy", "resonance", "expedition"]:
		assert_true(tree.get_branch_nodes(bid).size() >= 4, "branch %s has >= 4 nodes" % bid)
	assert_eq(tree._list.get_child_count(), 6, "legacy Mars 6-skill compat list preserved")
	_check_bounds_inside(tree, Vector2i(1920, 1080), "TechTree_1080p")

	# Verify constellation nodes have zero screen overlap at 1920x1080
	var pos_map: Dictionary = tree.get_node_screen_positions()
	assert_eq(pos_map.size(), 17, "all 17 constellation nodes have projected 2D coordinates")
	var min_node_dist: float = 9999.0
	var nids: Array = pos_map.keys()
	for i: int in range(nids.size()):
		for j: int in range(i + 1, nids.size()):
			var d: float = (pos_map[nids[i]] as Vector2).distance_to(pos_map[nids[j]] as Vector2)
			min_node_dist = minf(min_node_dist, d)
	assert_true(min_node_dist >= 68.0, "constellation node medallions non-overlapping (min_dist=%.1fpx)" % min_node_dist)

	# Verify prerequisite + Tier-2 specialty gating & 1-click planet locate signal
	var located_planets: Array[String] = []
	tree.planet_locate_requested.connect(func(pid: String) -> void: located_planets.append(pid))
	tree.select_node("overcap_bank_1")
	assert_eq(bool(tree.can_unlock_node("overcap_bank_1").get("ok", true)), false, "overcap_bank_1 blocked without SP & specialty materials")
	tree._on_locate_planet_pressed()
	assert_true(located_planets.size() == 1 and (located_planets[0] == "mars" or located_planets[0] == "venus"), "1-click planet locate emits origin planet (%s)" % str(located_planets))

	# Fund 3-tier wallet & SP -> unlock overcap_bank_1 -> unlock overcap_efficiency & overcap_bank_2 -> unlock ep_capstone_12
	st.add_skill_points(15)
	st.add_shards(600)
	st.entropy_dust = 400
	st.singularity_cores = 4
	for mid: String in [
		"mat_mars_hematite_core", "mat_venus_sulfur_crystal", "mat_proxima_flarestone",
		"mat_trappist_magnet_coil", "mat_toi700_aurora_frost", "mat_k186_frostfire_ore",
		"mat_k442_violet_prism", "mat_k452_chrono_alloy",
	]:
		st.add_planet_material(mid, 5)

	assert_eq(bool(tree.can_unlock_node("overcap_efficiency").get("ok", true)), false, "overcap_efficiency blocked before overcap_bank_1")
	assert_true(bool(tree.unlock_node("overcap_bank_1").get("ok", false)), "unlock overcap_bank_1 succeeds with Mars+Venus specialties")
	assert_true(st.has_skill("overcap_bank_1"), "overcap_bank_1 persisted in state.skills")
	assert_true(bool(tree.unlock_node("overcap_efficiency").get("ok", false)), "unlock overcap_efficiency succeeds after prereq")
	assert_true(bool(tree.unlock_node("overcap_bank_2").get("ok", false)), "unlock overcap_bank_2 succeeds with Tier 3 core")
	assert_true(bool(tree.unlock_node("ep_capstone_12").get("ok", false)), "unlock ep_capstone_12 (11->12 EP capstone) succeeds")
	assert_true(st.is_flag_true("ep_capstone_12_unlocked"), "ep_capstone_12 sets capstone flag")

	# Summary drawer lists all active bonuses
	tree.toggle_summary_drawer()
	await process_frame
	assert_true(tree.get_active_bonus_summary().size() >= 4, "global bonus summary reports >= 4 active buffs")

	# Also check 1280x720 responsiveness
	vp.size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	_check_bounds_inside(tree, Vector2i(1280, 720), "TechTree_720p")

	vp.queue_free()
	st.free()
	await process_frame
	return true


func test_02_armory_backpack_14mats_192codex_5x30presets() -> bool:
	var st: PrologueStateManager = _make_state()
	st.set_flag("m2_em_unlocked", true)
	st.set_flag("ch2_pressure_unlocked", true)
	st.sector_alerts = EconomyEngine.refresh_sector_alerts(gd, ["earth", "mars", "venus", "proxima_b"], 4, 202602)
	st.add_planet_material("mat_k442_violet_prism", 3)

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)

	var armory: ArmoryBackpackUI = ArmoryBackpackUI.new()
	vp.add_child(armory)
	await process_frame
	armory.open_armory(st, pd, gd, "materials")
	await process_frame
	await process_frame

	assert_true(armory.is_open(), "ArmoryBackpackUI opens")
	assert_eq(armory.get_displayed_material_count(), 14, "Tab 1 displays all 14 planetary specialties")
	_check_bounds_inside(armory, Vector2i(1920, 1080), "Armory_Materials_1080p")

	# Tab 2: 192-Card Master Codex & Explicit Acquisition Guide for EVERY card
	armory.set_active_tab("codex")
	await process_frame
	assert_eq(armory.get_filtered_codex_card_ids().size(), 224, "Codex unfiltered shows exact 224 cards")

	armory.set_codex_filters("all", "11-14", "all", "all")
	assert_eq(armory.get_filtered_codex_card_ids().size(), 9, "Codex 11-14 EP filter shows exact 9 Mythic Overcap Ultimates")
	armory.set_codex_filters("thermal", "all", "all", "all")
	assert_eq(armory.get_filtered_codex_card_ids().size(), 20, "Codex thermal filter shows exact 20 Thermal cards")
	armory.set_codex_filters("all", "all", "mythic", "all")
	assert_eq(armory.get_filtered_codex_card_ids().size(), 9, "Codex mythic filter shows exact 9 Mythic cards")
	armory.set_codex_filters("all", "all", "all", "owned")
	assert_true(armory.get_filtered_codex_card_ids().size() >= 20, "Codex owned filter shows starter collection cards")
	armory.set_codex_filters("all", "all", "all", "all")

	# Verify ALL 192 cards have explicit non-empty Chinese acquisition pathways & ZERO raw snake_case VFX/tag programmer IDs!
	var missing_acq: int = 0
	var raw_codex_ids: int = 0
	for cid: String in gd.card_order:
		var acq_lines: Array[String] = armory.get_card_acquisition_summary(cid)
		if acq_lines.is_empty():
			missing_acq += 1
		armory.select_codex_card(cid)
		var vtxt: String = armory._card_det_vfx.text
		var ttxt: String = armory._card_det_tags.text
		if vtxt.contains("vfx_") or vtxt.contains("_") or ttxt.contains("#") or ttxt.contains("_"):
			raw_codex_ids += 1
			push_error("RAW CODEX ID on %s: vfx='%s' tags='%s'" % [cid, vtxt, ttxt])
	assert_eq(missing_acq, 0, "ALL 192/192 cards have explicit non-empty acquisition guide lines")
	assert_eq(raw_codex_ids, 0, "P2-3 Codex: 0 raw snake_case vfx_ / # programmer IDs across all 192 cards")

	# Spot-check a merchant card & crew commission card dossier
	armory.select_codex_card("ult_thermal_supernova")
	var ult_acq: String = " | ".join(armory.get_card_acquisition_summary("ult_thermal_supernova"))
	assert_true(ult_acq.contains("奇点母核") and ult_acq.contains("寒岸霜火矿珀"), "Mythic card acquisition lists exact Singularity Core + planet specialty")

	# Tab 3: 5x30-Card Preset Deck Builder
	armory.set_active_tab("presets")
	await process_frame
	assert_eq(st.deck_presets.size(), 5, "5 named deck presets available")
	armory.select_preset_slot(1)
	# Currently 3 elements equipped -> adding 4th must be rejected
	assert_eq(armory.toggle_preset_element("electromagnetic"), false, "Preset deck builder rejects 4th element beyond 3-element cap")
	# Remove gravity, equip electromagnetic, smart-fill to 30 cards, and save
	assert_true(armory.toggle_preset_element("gravity"), "Removing 1 of 3 elements succeeds")
	assert_true(armory.toggle_preset_element("electromagnetic"), "Equipping unlocked electromagnetic succeeds")
	armory.smart_fill_current_preset()
	var save_res: Dictionary = armory.save_current_preset()
	assert_true(bool(save_res.get("ok", false)), "Saving edited 30-card preset passes DeckBuilder validation (%s)" % str(save_res))
	assert_eq((st.deck_presets[1]["cards"] as Array).size(), 30, "Saved preset 2 has exact 30 cards")
	assert_true((st.deck_presets[1]["elements"] as Array).has("electromagnetic"), "Saved preset 2 carries electromagnetic")

	# Tab 4: Relics & 8-Crew Dossier + Spoiler & Lore Check
	armory.set_active_tab("crew")
	await process_frame
	_check_bounds_inside(armory, Vector2i(1920, 1080), "Armory_Crew_1080p")
	for cd: Dictionary in ArmoryBackpackUI.CREW_DOSSIER:
		var bio: String = str(cd.get("bio", ""))
		var leaks: Array[String] = reg.validate_text_spoiler_gate(bio, int(cd.get("join_chapter", 0)), true)
		assert_eq(leaks.size(), 0, "Crew dossier %s passes epistemic & banned-term gate (%s)" % [str(cd["id"]), str(leaks)])

	vp.queue_free()
	st.free()
	await process_frame
	return true


func test_03_clue_board_causal_graph_and_epistemic_gates() -> bool:
	var st: PrologueStateManager = _make_state()
	for cid: String in ["C01", "C02", "C03", "C04", "C05", "C06", "C07", "C08", "C09", "C10", "C11", "C12"]:
		st.add_clue(cid, false)

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)

	var board: PrologueClueBoard = PrologueClueBoard.new()
	vp.add_child(board)
	await process_frame
	board.open_board(st, pd, false)
	await process_frame
	await process_frame

	assert_eq(board.get_visible_clue_ids().size(), 12, "All 12 clues displayed on constellation deduction board")
	assert_true(board.get_detail_text().length() >= 10, "P2-4 ClueBoardUI auto-selects first unlocked clue on open")
	# v2.1 R2 P1-3 regression: Evidence Dossier uses ScrollContainer with clip_contents=true and C01 fits cleanly without mid-glyph horizontal slicing
	assert_true(board._detail_scroll is ScrollContainer, "P1-3 ClueBoardUI Evidence Dossier wraps body in ScrollContainer")
	assert_true(board._detail_scroll.clip_contents, "P1-3 ClueBoardUI Evidence Dossier ScrollContainer enables clip_contents")
	assert_eq(board._detail_scroll.horizontal_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED, "P1-3 ClueBoardUI Evidence Dossier disables horizontal scroll")
	assert_eq(board._detail_body.get_visible_line_count(), board._detail_body.get_line_count(), "P1-3 ClueBoardUI C01 detail body has 0 clipped lines")
	assert_eq(board._detail_quote_lbl.get_visible_line_count(), board._detail_quote_lbl.get_line_count(), "P1-3 ClueBoardUI C01 voice memo has 0 clipped lines")
	assert_true(
		board._detail_inner.get_combined_minimum_size().y <= board._detail_scroll.size.y + 1.0,
		"P1-3 ClueBoardUI C01 dossier content (%.1fpx) fits cleanly inside ScrollContainer (%.1fpx) without slicing" % [
			board._detail_inner.get_combined_minimum_size().y,
			board._detail_scroll.size.y,
		]
	)
	var all_edges: Array[Dictionary] = board.get_visible_causal_edges()
	assert_true(all_edges.size() >= 12, "Causal deduction graph connects clues with >= 12 edges (got %d)" % all_edges.size())

	# Thread type filters
	board.set_thread_filter("person")
	var p_edges: Array[Dictionary] = board.get_visible_causal_edges()
	assert_true(p_edges.size() >= 4 and p_edges.size() < all_edges.size(), "Person thread filter narrows visible edges (%d)" % p_edges.size())
	board.set_thread_filter("orbit")
	assert_true(board.get_visible_causal_edges().size() >= 3, "Orbit thread filter shows orbit links")
	board.set_thread_filter("anomaly")
	assert_true(board.get_visible_causal_edges().size() >= 4, "Anomaly thread filter shows anomaly links")
	board.set_thread_filter("all")

	# Synthesis still works seamlessly
	board.place_clue_in_next_slot("C01")
	board.place_clue_in_next_slot("C03")
	board.place_clue_in_next_slot("C04")
	var s01: Dictionary = board.attempt_current_synth()
	assert_true(bool(s01.get("ok", false)) and str(s01.get("synth_id", "")) == "S01", "S01 synthesis succeeds on redesigned board")
	_check_bounds_inside(board, Vector2i(1920, 1080), "ClueBoard_1080p")

	# STRICT 5-tier Epistemic Gate verification across EVERY chapter CH00..CH14
	var total_leaks: int = 0
	for ch: int in range(15):
		var clusters: Array[Dictionary] = PrologueClueBoard.get_epistemic_cluster_summaries(ch)
		assert_eq(clusters.size(), 4, "CH%02d renders 4 thematic deduction clusters" % ch)
		if ch < 8:
			assert_eq(str(clusters[3]["title"]), "【未解锁认知层级】", "CH%02d masks Cluster 4 behind epistemic gate" % ch)
		for cl: Dictionary in clusters:
			var txt: String = "%s %s" % [str(cl["title"]), str(cl["sub"])]
			var leaks_c: Array[String] = reg.validate_text_spoiler_gate(txt, ch, true)
			if not leaks_c.is_empty():
				total_leaks += leaks_c.size()
				push_error("SPOILER LEAK Cluster CH%02d: %s -> %s" % [ch, txt, str(leaks_c)])
		var syn_txt: String = PrologueClueBoard.get_current_epistemic_synthesis_text(ch, ["S01", "S02", "S03"])
		var leaks_s: Array[String] = reg.validate_text_spoiler_gate(syn_txt, ch, true)
		if not leaks_s.is_empty():
			total_leaks += leaks_s.size()
			push_error("SPOILER LEAK Synthesis CH%02d: %s -> %s" % [ch, syn_txt, str(leaks_s)])
	assert_eq(total_leaks, 0, "ZERO epistemic spoiler leaks across CH00..CH14 clusters & syntheses")

	vp.queue_free()
	st.free()
	await process_frame
	return true


func test_04_interstellar_merchant_and_8_crew_commissions() -> bool:
	var st: PrologueStateManager = _make_state()
	st.set_flag("m2_em_unlocked", true)
	st.set_flag("ch2_pressure_unlocked", true)
	st.set_flag("ch3_radiation_unlocked", true)
	st.set_flag("ch9_biochemical_unlocked", true)
	st.add_shards(3000)
	st.entropy_dust = 2000
	st.singularity_cores = 6
	for mid: String in gd.planet_material_order:
		st.add_planet_material(mid, 12)

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)

	var merch: InterstellarMerchantUI = InterstellarMerchantUI.new()
	vp.add_child(merch)
	await process_frame
	merch.open_merchant(st, gd, "singles", 13)
	await process_frame
	await process_frame

	assert_true(merch.is_open(), "InterstellarMerchantUI opens")
	assert_true(merch.get_singles_listing_count() >= 20, "Merchant singles lists >= 20 cards (got %d)" % merch.get_singles_listing_count())
	assert_eq(merch.get_mythic_listing_count(), 9, "Merchant Mythic Forge lists exact 9 11-14 EP Ultimates")
	_check_bounds_inside(merch, Vector2i(1920, 1080), "Merchant_1080p")

	# 1. Direct Single Card purchase
	var pre_gather: int = int(st.card_collection.get("kinetic_gather_hook", 0))
	var buy_res: Dictionary = merch.purchase_catalog_item("shop_kinetic_gather")
	assert_true(bool(buy_res.get("ok", false)), "Merchant direct card purchase succeeds")
	assert_eq(int(st.card_collection.get("kinetic_gather_hook", 0)), pre_gather + 1, "Purchased card added to collection")

	# 2. Element Encrypted Pack decryption (3 cards of chosen element)
	merch.set_active_section("packs")
	await process_frame
	var pack_res: Dictionary = merch.decrypt_element_pack("kinetic", 77701)
	assert_true(bool(pack_res.get("ok", false)), "Element encrypted pack decrypts cleanly")
	var rolled: Array = pack_res.get("cards", []) as Array
	assert_eq(rolled.size(), 3, "Encrypted pack grants 3 cards")
	for rc_v: Variant in rolled:
		assert_eq(str(gd.get_card(str(rc_v)).get("element", "")), "kinetic", "Pack card %s belongs to kinetic" % str(rc_v))

	# 3. Mythic Overcap Ultimate forging
	merch.set_active_section("mythic")
	await process_frame
	var cores_before: int = st.singularity_cores
	var myth_res: Dictionary = merch.purchase_catalog_item("mythic_kinetic_drop")
	assert_true(bool(myth_res.get("ok", false)), "Mythic Overcap Ultimate forging succeeds (%s)" % str(myth_res))
	assert_eq(int(st.card_collection.get("ult_kinetic_orbital_drop", 0)), 1, "Forged Mythic Ultimate added to collection")
	assert_eq(st.singularity_cores, cores_before - 2, "Forging consumed 2 Singularity Cores")

	# 4. Standalone & Embedded CrewCommissionUI — Execute ALL 8 Crew Commissions!
	merch.set_active_section("commissions")
	await process_frame
	var comm_ui: CrewCommissionUI = merch.get_commissions_ui()
	assert_eq(comm_ui.get_displayed_commission_count(), 8, "CrewCommissionUI displays all 8 crew commissions")

	# Verify chapter lock on Lin Yan commission at CH02 before unlocking CH13
	var comm_standalone: CrewCommissionUI = CrewCommissionUI.new()
	vp.add_child(comm_standalone)
	await process_frame
	comm_standalone.open_commissions(st, gd, 2)
	var lin_locked: Dictionary = comm_standalone.execute_commission_by_id("comm_linyan_cryo_optic")
	assert_eq(bool(lin_locked.get("ok", true)), false, "Lin Yan commission blocked at CH02")
	assert_eq(str(lin_locked.get("reason", "")), "chapter_locked", "Lin Yan commission lock reason is chapter_locked")

	# Now execute ALL 8 commissions at CH13
	comm_standalone.open_commissions(st, gd, 13)
	await process_frame
	_check_bounds_inside(comm_standalone, Vector2i(1920, 1080), "CrewCommissions_1080p")
	var sp_before: int = st.skill_points
	for comm_id: String in gd.crew_commission_order:
		var cres: Dictionary = comm_standalone.execute_commission_by_id(comm_id)
		assert_true(bool(cres.get("ok", false)), "Crew commission %s completes cleanly" % comm_id)
	assert_eq(st.commissions_done.size(), 8, "All 8 crew commissions recorded as completed")
	assert_true(st.skill_points > sp_before, "Crew commissions granted skill points")
	# Duplicate completion blocked
	var dup_comm: Dictionary = comm_standalone.execute_commission_by_id("comm_chen_capacitor_weld")
	assert_eq(str(dup_comm.get("reason", "")), "already_completed", "Duplicate crew commission blocked")

	vp.queue_free()
	st.free()
	await process_frame
	return true


func test_05_star_map_dynamic_alerts_and_14_sphere_regression() -> bool:
	var st: PrologueStateManager = _make_state()
	st.set_flag("m2_em_unlocked", true)
	st.set_flag("ch2_pressure_unlocked", true)
	st.sector_alerts = EconomyEngine.refresh_sector_alerts(gd, ["earth", "mars", "venus", "proxima_b"], 4, 202602)

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)

	var sm: PrologueStarMapOverlay = PrologueStarMapOverlay.new()
	vp.add_child(sm)
	await process_frame
	sm.set_unlocked_flags({
		"chapter1_done": true, "m5_complete": true, "ch2_venus_complete": true,
		"ch3_proxima_complete": true, "ch4_tauceti_complete": true, "ch5_teegarden_complete": true,
		"ch6_trappist_complete": true, "ch7_lhs1140_complete": true, "ch8_toi700_complete": true,
		"ch9_k218b_complete": true, "ch10_kepler186_complete": true, "ch11_kepler442_complete": true,
		"ch12_kepler452_complete": true, "ch13_earth_complete": true, "ch14_guichao_named": true,
	})
	sm.set_economy_context(st, gd)
	sm.open_map()
	await process_frame
	await process_frame

	var globe: PrologueStarGlobe = sm._globe as PrologueStarGlobe
	globe.recompute_layout_now()

	# 1. Verify dynamic backtracking alerts synced to StarGlobe & Sidebar pills
	var g_alerts: Dictionary = globe.get_planet_alerts()
	assert_true(g_alerts.size() >= 2, "StarGlobe holds dynamic alert/vein indicators for >= 2 planets (%d)" % g_alerts.size())
	var mars_badges: Array[String] = sm.get_active_planet_badge_texts("mars")
	assert_true(mars_badges.has("◆ 深层封锁矿脉可破障"), "Mars shows breakable sealed_vein badge once pressure unlocked")

	var surge_pid: String = str(st.sector_alerts[0]["planet_id"])
	var bounty_pid: String = str(st.sector_alerts[1]["planet_id"])
	assert_true(sm.get_active_planet_badge_texts(surge_pid).has("◆ 星象丰产潮 (特产掉落 ×2)"), "Star-Tide Surge planet shows 2x yield badge")
	assert_true(sm.get_active_planet_badge_texts(bounty_pid).has("★ 异变精英悬赏 (必掉逆熵奇点母核)"), "Elite Bounty planet shows Singularity Core badge")

	# 2. Batch 4 P1-2 Regression Check: ALL 14/14 spheres visible, z > 0, zero sphere-on-sphere & zero label overlap!
	var diag: Array[Dictionary] = globe.get_drawn_sphere_diagnostics()
	assert_eq(diag.size(), 14, "StarMap regression: all 14/14 planet spheres drawn")
	var min_edge_gap: float = 999.0
	for i: int in range(diag.size()):
		assert_true(bool(diag[i]["visible"]) and int(diag[i]["z_index"]) > 0, "Sphere %s visible with z > 0" % str(diag[i]["id"]))
		for j: int in range(i + 1, diag.size()):
			var pi: Vector2 = diag[i]["pos"] as Vector2
			var pj: Vector2 = diag[j]["pos"] as Vector2
			min_edge_gap = minf(min_edge_gap, pi.distance_to(pj) - (float(diag[i]["radius"]) + float(diag[j]["radius"])))
	assert_true(min_edge_gap >= 20.0, "StarMap 720p min_edge_gap >= 20px (got %.1fpx)" % min_edge_gap)

	var lrects: Dictionary = globe.get_planet_label_rects()
	var circles: Dictionary = globe.get_planet_sphere_circles()
	var ids: Array = lrects.keys()
	var label_overlaps: int = 0
	var sphere_occlusions: int = 0
	for i: int in range(ids.size()):
		var lr: Rect2 = lrects[ids[i]] as Rect2
		for j: int in range(i + 1, ids.size()):
			if lr.intersects(lrects[ids[j]] as Rect2):
				label_overlaps += 1
		for sid_v: Variant in circles.keys():
			var c: Dictionary = circles[str(sid_v)] as Dictionary
			var cp: Vector2 = c["pos"] as Vector2
			var cr: float = float(c["radius"])
			var nx: float = clampf(cp.x, lr.position.x, lr.end.x)
			var ny: float = clampf(cp.y, lr.position.y, lr.end.y)
			if cp.distance_to(Vector2(nx, ny)) < cr - 0.5:
				sphere_occlusions += 1
	assert_eq(label_overlaps, 0, "StarMap regression: 0 label-vs-label overlaps")
	assert_eq(sphere_occlusions, 0, "StarMap regression: 0 label-vs-sphere occlusions")

	# Check 1920x1080 clearance >= +36px & center_dist >= 95px & 0 ShipBridgeQuickBar overlaps at BOTH default AND toi_700_d focused views!
	vp.size = Vector2i(1920, 1080)
	await process_frame
	for view_tag: String in ["default", "toi_700_d"]:
		if view_tag == "default":
			sm.open_map()
		else:
			sm.focus_planet_by_id("toi_700_d")
		await process_frame
		globe.recompute_layout_now()
		var diag_1080: Array[Dictionary] = globe.get_drawn_sphere_diagnostics()
		assert_eq(diag_1080.size(), 14, "P1-2 StarMap 1080p (%s): all 14 spheres drawn" % view_tag)
		var min_gap_1080: float = 999.0
		var min_cdist_1080: float = 999.0
		for i: int in range(diag_1080.size()):
			for j: int in range(i + 1, diag_1080.size()):
				var pi2: Vector2 = diag_1080[i]["pos"] as Vector2
				var pj2: Vector2 = diag_1080[j]["pos"] as Vector2
				var cdist: float = pi2.distance_to(pj2)
				min_cdist_1080 = minf(min_cdist_1080, cdist)
				min_gap_1080 = minf(min_gap_1080, cdist - (float(diag_1080[i]["radius"]) + float(diag_1080[j]["radius"])))
		assert_true(min_gap_1080 >= 39.0, "P1-2 StarMap 1080p (%s): all 91 sphere pairs >= +39px clearance (got +%.1fpx)" % [view_tag, min_gap_1080])
		assert_true(min_cdist_1080 >= 95.0, "P1-2 StarMap 1080p (%s): all 91 sphere pairs center_dist >= 95px (got %.1fpx)" % [view_tag, min_cdist_1080])
		var bar_r: Rect2 = sm.get_bridge_quick_bar_rect()
		var bar_hits: int = 0
		for d_s: Dictionary in diag_1080:
			var sp_p: Vector2 = d_s["pos"] as Vector2
			var sp_r: float = float(d_s["radius"])
			var nx_b: float = clampf(sp_p.x, bar_r.position.x, bar_r.end.x)
			var ny_b: float = clampf(sp_p.y, bar_r.position.y, bar_r.end.y)
			if sp_p.distance_to(Vector2(nx_b, ny_b)) < sp_r + 2.0:
				bar_hits += 1
		var lrects_1080: Dictionary = globe.get_planet_label_rects()
		for lr_v: Variant in lrects_1080.values():
			if bar_r.intersects(lr_v as Rect2):
				bar_hits += 1
		assert_eq(bar_hits, 0, "P1-2 StarMap 1080p (%s): 0 intersections between quick-access bar and all 14 spheres + 14 labels" % view_tag)

	# Test 1-click focus_planet_by_id
	sm.focus_planet_by_id("kepler_442b")
	assert_eq(sm._selected_id, "kepler_442b", "focus_planet_by_id focuses Pink-Purple planet Kepler-442b")

	vp.queue_free()
	st.free()
	await process_frame
	return true


func test_06_v21_cyber_cosmos_chrome_and_explore_hud() -> bool:
	var st: PrologueStateManager = _make_state()
	st.set_flag("m2_em_unlocked", true)

	# 1. Verify sculpted cyber typography & convex cut-corner polygons
	var disp_f: Font = V2MetaUiChrome.get_cyber_display_font()
	var body_f: Font = V2MetaUiChrome.get_cyber_body_font()
	var mono_f: Font = V2MetaUiChrome.get_cyber_mono_font()
	assert_true(disp_f != null and body_f != null and mono_f != null, "v2.1 sculpted cyber display/body/mono fonts load cleanly")
	var cut_poly: PackedVector2Array = V2MetaUiChrome.make_cut_poly(Rect2(0.0, 0.0, 300.0, 120.0), 18.0, 8.0, 22.0, 8.0)
	assert_eq(cut_poly.size(), 8, "v2.1 asymmetric 45-degree cut-corner armor polygon builds 8 clean vertices")

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)

	# 2. Verify Tech Tree vertical clearance >= 14px between upper node titles and lower hex medallions
	var tree: PrologueSkillTreeModal = PrologueSkillTreeModal.new()
	vp.add_child(tree)
	await process_frame
	tree.open_tree(st, pd, gd)
	await process_frame
	var pos_map: Dictionary = tree.get_node_screen_positions()
	var min_vert_clear: float = 9999.0
	var nids: Array = pos_map.keys()
	for i: int in range(nids.size()):
		for j: int in range(nids.size()):
			if i == j:
				continue
			var pa: Vector2 = pos_map[nids[i]] as Vector2
			var pb: Vector2 = pos_map[nids[j]] as Vector2
			if pb.y > pa.y and absf(pa.x - pb.x) < 90.0:
				var upper_label_bot: float = pa.y + PrologueSkillTreeModal.ConstellationMatrixCanvas.NODE_RADIUS + 14.0
				var lower_hex_top: float = pb.y - PrologueSkillTreeModal.ConstellationMatrixCanvas.NODE_RADIUS
				min_vert_clear = minf(min_vert_clear, lower_hex_top - upper_label_bot)
	assert_true(min_vert_clear >= 14.0, "v2.1 TechTree upper title -> lower hex vertical clearance >= 14px (got %.1fpx)" % min_vert_clear)
	tree.queue_free()

	# 3. Verify Armory Tab 1 SpecimenPrismBadges, Tab 2 HoloPedestalCardDisplay, Tab 3 MiniCardArtCartridges
	var armory: ArmoryBackpackUI = ArmoryBackpackUI.new()
	vp.add_child(armory)
	await process_frame
	armory.open_armory(st, pd, gd, "materials")
	await process_frame
	assert_true(armory._mat_det_prism != null, "v2.1 Armory Tab 1 has Holographic SpecimenPrismBadge scanner")
	armory.set_active_tab("codex")
	await process_frame
	assert_true(armory._card_det_holo != null, "v2.1 Armory Tab 2 has HoloPedestalCardDisplay")
	armory.set_active_tab("presets")
	await process_frame
	assert_true(armory._preset_col_list.get_child_count() > 0, "v2.1 Armory Tab 3 Collection renders panoramic MiniCardArtCartridges")
	assert_true(armory._preset_col_list.get_child(0) is V2MetaUiChrome.MiniCardArtCartridge, "v2.1 Armory Tab 3 Collection row is MiniCardArtCartridge")
	assert_true(armory._preset_deck_list.get_child_count() > 0 and armory._preset_deck_list.get_child(0) is V2MetaUiChrome.MiniCardArtCartridge, "v2.1 Armory Tab 3 Active Deck row is MiniCardArtCartridge")
	armory.queue_free()

	# 4. Verify Exploration HUD + Minimap + Pause/Settings Modal zero clipping at 1080p & 720p
	var hud: PrologueHud = PrologueHud.new()
	vp.add_child(hud)
	var pause: ProloguePauseSettingsModal = ProloguePauseSettingsModal.new()
	vp.add_child(pause)
	await process_frame
	hud.sync_state(st, "TOI-700 d · 长夜紫晶极光星", "目标：勘探极夜冰海并采集极夜极光凝冰盐")
	hud.set_interact_prompt("接入逆熵信标终端")
	hud.show_toast("星域通讯稳定")
	hud.show_autosave_badge()
	await process_frame
	_check_bounds_inside(hud, Vector2i(1920, 1080), "ExploreHUD_1080p")

	# v2.1 R2 P1-2 regression: MinimapWidget full wild canyon title renders unclipped with >= 10px gap before [M]
	hud.minimap.set_area_snapshot({ "area_id": "toi700_wild", "size": Vector2(2560.0, 1440.0) }, "TOI-700 d · 粉紫暮光晶峡")
	await process_frame
	var mm_title_lbl: Label = hud.minimap._title_lbl
	var mm_hint_lbl: Label = hud.minimap.find_child("MapHotkeyHint", true, false) as Label
	var mm_font: Font = mm_title_lbl.get_theme_font("font")
	var mm_fsz: int = mm_title_lbl.get_theme_font_size("font_size")
	var mm_text_w: float = mm_font.get_string_size("TOI-700 d · 粉紫暮光晶峡", HORIZONTAL_ALIGNMENT_LEFT, -1, mm_fsz).x
	assert_true(mm_text_w <= mm_title_lbl.size.x, "P1-2 MinimapWidget wild canyon title fits without clipping (text=%.1fpx <= label=%.1fpx)" % [mm_text_w, mm_title_lbl.size.x])
	assert_true(mm_hint_lbl != null, "P1-2 MinimapWidget [M] hint label present")
	if mm_hint_lbl != null:
		var mm_gap: float = mm_hint_lbl.get_global_rect().position.x - (mm_title_lbl.get_global_rect().position.x + mm_text_w)
		assert_true(mm_gap >= 10.0, "P1-2 MinimapWidget gap before [M] >= 10px (got %.1fpx)" % mm_gap)

	# v2.1 R2 P2-Shared regression: CyberArmorPanel with telemetry_tag keeps top margin >= 22px clear of top border & micro-tag
	var tl_sb: StyleBox = hud._tl_panel.get_theme_stylebox("panel")
	assert_true(tl_sb != null and tl_sb.content_margin_top >= 22.0, "P2-Shared CyberArmorPanel telemetry top margin >= 22px (got %.1f)" % (tl_sb.content_margin_top if tl_sb != null else 0.0))

	pause.open_menu(st, gd, true)
	await process_frame
	_check_bounds_inside(pause, Vector2i(1920, 1080), "PauseModal_1080p")

	vp.size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	_check_bounds_inside(hud, Vector2i(1280, 720), "ExploreHUD_720p")
	_check_bounds_inside(pause, Vector2i(1280, 720), "PauseModal_720p")

	vp.queue_free()
	st.free()
	await process_frame
	return true
