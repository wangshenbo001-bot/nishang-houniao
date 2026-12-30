extends SceneTree

const TEST_SAVE_PATH: String = "user://test_v2_grand_e2e_save.json"

var passed: int = 0
var failed: int = 0
var _t0_ms: int = 0


func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: %s" % label)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: %s (expected=%s, actual=%s)" % [label, str(expected), str(actual)])


func _initialize() -> void:
	_t0_ms = Time.get_ticks_msec()
	call_deferred("_run_all")


func _spawn_main() -> PrologueMain:
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main)
	await process_frame
	if main.p_state != null:
		main.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	return main


func _free_main(main: PrologueMain) -> void:
	if main != null and is_instance_valid(main):
		if main.battle_bridge != null:
			main.battle_bridge.close_battle()
		main.queue_free()
	await process_frame
	await process_frame


func _run_all() -> void:
	await _test_01_full_e2e_commercial_loop()
	await _test_02_all_18_v2_qa_presets()
	await _test_03_signals_audio_art_and_lore_gates()

	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))

	var elapsed_ms: int = Time.get_ticks_msec() - _t0_ms
	print("Results: %d passed, %d failed (elapsed=%dms)" % [passed, failed, elapsed_ms])
	quit(0 if failed == 0 else 1)


func _test_01_full_e2e_commercial_loop() -> void:
	var main: PrologueMain = await _spawn_main()
	assert_true(main != null and main.gd != null and main.p_state != null, "PrologueMain boots with GameData and PrologueState")
	main._prep_v2_showcase_state()
	main.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	main.p_state.sealed_veins_harvested.clear()
	main.p_state.commissions_done.clear()
	main.p_state.merchant_bought.clear()
	main.p_state.last_ceremony_ep_max = 7

	# 1. Enter CH08 TOI-700 d main hub -> pink_purple_twilight_ambient BGM + crystal spores
	var ok_hub: bool = main._enter_gameplay_area("toi700_night", "start")
	await process_frame
	assert_true(ok_hub, "enters CH08 toi700_night hub")
	assert_eq(main.audio.current_bgm_track, "pink_purple_twilight_ambient", "toi700_night plays pink_purple_twilight_ambient BGM")
	assert_eq(main.current_area.particle_mode, "pink_crystal_spores", "toi700_night enables pink_crystal_spores particles")
	var wild_portal: Dictionary = main.current_area.get_portal("WILD_GATE_TOI_700_D")
	assert_true(not wild_portal.is_empty(), "toi700_night mounts WILD_GATE_TOI_700_D portal")

	# 2. Traverse Wild Sector Portal -> AreaWildExpedition (2560x1440)
	main._handle_area_exit(wild_portal["meta"] as Dictionary)
	await process_frame
	assert_eq(main.p_state.current_area, "toi700_wild", "portal transitions into toi700_wild")
	assert_true(main.current_area is AreaWildExpedition, "current_area is AreaWildExpedition")
	assert_eq(main.current_area.get_map_size(), Vector2(2560.0, 1440.0), "toi700_wild map size is 2560x1440")
	assert_eq(main.camera.limit_right, 2560, "camera limit_right expands to 2560 in wild sector")
	assert_eq(main.camera.limit_bottom, 1440, "camera limit_bottom expands to 1440 in wild sector")
	assert_eq(main.audio.current_bgm_track, "pink_purple_twilight_ambient", "toi700_wild plays pink_purple_twilight_ambient BGM")

	# 3. Specialty Vein Harvest under Star-Tide Surge (2x yield) + cooldown check
	var mat_id: String = "mat_toi700_aurora_frost"
	var mat_before: int = int(main.p_state.planet_materials.get(mat_id, 0))
	var dust_before: int = main.p_state.entropy_dust
	var wild_area: AreaWildExpedition = main.current_area as AreaWildExpedition
	var vein_id: String = ""
	for it: Dictionary in wild_area.interactables:
		var m: Dictionary = it.get("meta", {}) as Dictionary
		if str(m.get("type", "")) == "specialty_vein":
			vein_id = str(it.get("id", ""))
			break
	assert_true(vein_id != "", "toi700_wild has specialty vein interactable")
	var v_res: Dictionary = wild_area.interact_expansion_hotspot(vein_id, main.p_state, main.gd, 8)
	assert_true(bool(v_res.get("ok", false)), "specialty vein harvest succeeds")
	assert_eq(bool(v_res.get("surge_active", false)), true, "star_tide_surge 2x multiplier applied")
	assert_true(int(main.p_state.planet_materials.get(mat_id, 0)) > mat_before, "planet specialty material increased")
	assert_true(main.p_state.entropy_dust > dust_before, "entropy dust increased on harvest")
	var v_cd: Dictionary = wild_area.interact_expansion_hotspot(vein_id, main.p_state, main.gd, 8)
	assert_eq(bool(v_cd.get("ok", true)), false, "immediate re-harvest blocked by cooldown")

	# 4. Metroidvania Sealed Vein Crack
	var sv_mat_before: int = int(main.p_state.planet_materials.get(mat_id, 0))
	var sv_res: Dictionary = wild_area.interact_expansion_hotspot("WILD_SEALED_VEIN", main.p_state, main.gd, 8)
	assert_true(bool(sv_res.get("ok", false)), "sealed vein cracked cleanly with unlocked elements")
	assert_true(main.p_state.sealed_veins_harvested.has("vein_toi700_ice_cavern"), "sealed vein recorded in PrologueState")
	assert_true(int(main.p_state.planet_materials.get(mat_id, 0)) >= sv_mat_before + 5, "sealed vein grants +5 aurora frost")

	# 5. Wild Patrol -> PreBattleLoadoutUI -> 3-Element 30-Card BattleScreen -> Victory -> Cooldown Refreshed
	main.force_prebattle_ui = true
	main.skip_prebattle = false
	var patrol_res: Dictionary = wild_area.interact_expansion_hotspot("WILD_PATROL", main.p_state, main.gd, 8)
	await process_frame
	assert_true(bool(patrol_res.get("ok", false)), "WILD_PATROL triggered payload")
	assert_true(main.pre_battle_ui.visible, "PreBattleLoadoutUI opens before Wild Patrol battle")
	assert_eq(main.audio.current_bgm_track, "tactical_warroom_theme", "PreBattleLoadoutUI switches BGM to tactical_warroom_theme")
	assert_eq(main.pre_battle_ui.get_equipped_elements().size(), 3, "PreBattleLoadoutUI has 3 equipped elements")
	assert_eq(main.pre_battle_ui.get_deck_cards().size(), 30, "PreBattleLoadoutUI has 30-card deck")
	var chosen_elems: Array[String] = main.pre_battle_ui.get_equipped_elements()
	var confirm_ok: bool = main.pre_battle_ui.confirm_loadout()
	assert_true(confirm_ok, "PreBattleLoadoutUI confirm_loadout succeeds")
	for _i: int in range(4):
		await process_frame
	var bscreen: BattleScreen = main.battle_bridge.get_active_screen()
	assert_true(bscreen != null and bscreen.engine != null, "BattleScreen launched from PreBattleLoadoutUI handoff")
	assert_eq(bscreen.engine.state.equipped_elements, chosen_elems, "BattleEngine receives exact 3 equipped elements")
	var total_cards_in_battle: int = bscreen.engine.state.draw_pile.size() + bscreen.engine.state.hand.size() + bscreen.engine.state.discard_pile.size()
	assert_eq(total_cards_in_battle, 30, "BattleEngine starts with exact 30-card loadout")

	var creds_before_win: int = main.p_state.shards
	bscreen.external_battle_finished.emit("victory", bscreen.engine.state)
	for _j: int in range(3):
		await process_frame
	assert_true(not main._in_battle, "exited battle state after wild patrol victory")
	assert_true(main.p_state.shards > creds_before_win, "wild patrol victory grants star credits")
	assert_eq(WorldExpansionRegistry.is_vein_on_cooldown(main.p_state, vein_id), false, "wild patrol victory refreshes vein cooldown epoch")

	# 6. Dynamic Elite Bounty -> Boss Overdrive Climax BGM + Guaranteed Singularity Core
	main.force_prebattle_ui = false
	main.skip_prebattle = true
	main.p_state.sector_alerts.append({
		"planet_id": "toi_700_d",
		"alert_type": "elite_bounty",
		"bonus_material_qty": 3,
		"guaranteed_singularity_core": 1,
		"bonus_star_credits": 55,
		"completed": false,
	})
	wild_area.refresh_visual_state(main.p_state)
	var cores_before: int = main.p_state.singularity_cores
	var elite_res: Dictionary = wild_area.interact_expansion_hotspot("WILD_ELITE_BOUNTY", main.p_state, main.gd, 8)
	for _k: int in range(4):
		await process_frame
	assert_true(bool(elite_res.get("ok", false)), "WILD_ELITE_BOUNTY triggered")
	assert_eq(main.audio.current_bgm_track, "boss_overdrive_climax", "Elite Bounty plays boss_overdrive_climax BGM")
	var escreen: BattleScreen = main.battle_bridge.get_active_screen()
	assert_true(escreen != null, "Elite Bounty BattleScreen active")
	escreen.external_battle_finished.emit("victory", escreen.engine.state)
	for _m: int in range(3):
		await process_frame
	assert_eq(main.p_state.singularity_cores, cores_before + 1, "Elite Bounty victory grants +1 Singularity Core")

	# 7. InterstellarMerchantUI Buy + CrewCommissionUI Complete
	main.open_merchant_ui("toi_700_d", "singles")
	await process_frame
	assert_true(main.merchant_ui.visible, "InterstellarMerchantUI visible")
	assert_eq(main.audio.current_bgm_track, "interstellar_bazaar_theme", "InterstellarMerchantUI plays interstellar_bazaar_theme")
	var catalog_items: Array[String] = main.gd.merchant_catalog_order
	assert_true(not catalog_items.is_empty(), "merchant catalog has catalog_items")
	var first_item_id: String = catalog_items[0]
	var buy_res: Dictionary = main.merchant_ui.purchase_catalog_item(first_item_id)
	assert_true(bool(buy_res.get("ok", false)), "merchant single purchase succeeds: %s" % first_item_id)
	main.merchant_ui.close_merchant()
	await process_frame

	main.open_commission_ui("chen")
	await process_frame
	assert_true(main.commission_ui.visible, "CrewCommissionUI visible")
	var comm_res: Dictionary = main.commission_ui.execute_commission_by_id("comm_chen_capacitor_weld")
	assert_true(bool(comm_res.get("ok", false)), "crew commission comm_chen_capacitor_weld completes cleanly")
	assert_true(main.p_state.commissions_done.has("comm_chen_capacitor_weld"), "commission recorded in PrologueState")
	main.commission_ui.close_commissions()
	await process_frame

	# 8. MinigameArcadeHub Open -> Play & Claim Reward -> Wallet + Card Unlock
	main.open_arcade_hub("toi_700_d")
	await process_frame
	assert_true(main.arcade_hub.visible, "MinigameArcadeHub visible")
	assert_eq(main.audio.current_bgm_track, "crew_arcade_lounge_theme", "MinigameArcadeHub plays crew_arcade_lounge_theme")
	var shards_pre_mg: int = main.p_state.shards
	var cores_pre_mg: int = main.p_state.singularity_cores
	var mg_payload: Dictionary = main.arcade_hub.rewards.settle_run(
		MinigameRewards.GAME_STARDRIFT, 4500, "S", MinigameRewards.DIFF_STANDARD, 35.0, "pink_nebula", false
	)
	main.arcade_hub.reward_claimed.emit(mg_payload)
	await process_frame
	assert_true(main.p_state.shards > shards_pre_mg, "minigame reward_claimed credits star_credits")
	assert_true(main.p_state.singularity_cores > cores_pre_mg, "minigame S-rank milestone grants +1 Singularity Core")
	main.arcade_hub.close_hub()
	await process_frame

	# 9. Story Entropy Breakthrough Ceremony (ch10 -> 10 EP)
	var cer_triggered: bool = main._check_and_trigger_chapter_progression("ch10", true)
	await process_frame
	assert_true(cer_triggered, "ch10 EP breakthrough ceremony triggered")
	assert_true(main.ep_ceremony_ui.is_ceremony_active(), "EpBreakthroughCeremonyUI active")
	assert_eq(main.p_state.last_ceremony_ep_max, 10, "last_ceremony_ep_max updated to 10")
	assert_eq(main.ep_ceremony_ui.get_ceremony_audio_path(), "res://assets/audio/sfx_v2/ep_cap_breakthrough.ogg", "EP ceremony bound to ep_cap_breakthrough.ogg")
	main.ep_ceremony_ui.complete_immediately()
	await process_frame
	assert_eq(main.ep_ceremony_ui.is_ceremony_active(), false, "EP ceremony dismissed cleanly")

	# 10. Save & Load SAVE_VERSION = 2 Round-Trip
	var save_err: Error = main.p_state.save_game()
	assert_eq(save_err, OK, "SAVE_VERSION=2 save_game returns OK")
	var snap_before: Dictionary = main.p_state.to_save_dict()
	assert_eq(int(snap_before.get("version", 0)), PrologueStateManager.SAVE_VERSION, "save dict uses SAVE_VERSION = 2")

	var reloaded: PrologueStateManager = PrologueStateManager.new()
	reloaded.set_save_path_for_test(TEST_SAVE_PATH)
	reloaded.ensure_data_loaded(main.gd)
	var load_ok: bool = reloaded.load_game()
	assert_true(load_ok, "fresh PrologueStateManager loads SAVE_VERSION = 2 save")
	assert_eq(reloaded.current_area, "toi700_wild", "round-trip preserves wild current_area toi700_wild")
	assert_eq(reloaded.shards, main.p_state.shards, "round-trip preserves star credits")
	assert_eq(reloaded.entropy_dust, main.p_state.entropy_dust, "round-trip preserves entropy_dust")
	assert_eq(reloaded.singularity_cores, main.p_state.singularity_cores, "round-trip preserves singularity_cores")
	assert_eq(reloaded.last_ceremony_ep_max, 10, "round-trip preserves last_ceremony_ep_max")
	assert_true(reloaded.sealed_veins_harvested.has("vein_toi700_ice_cavern"), "round-trip preserves sealed_veins_harvested")
	assert_true(reloaded.commissions_done.has("comm_chen_capacitor_weld"), "round-trip preserves commissions_done")
	assert_eq(reloaded.deck_presets.size(), 5, "round-trip preserves all 5x30 deck presets")
	assert_true(not reloaded.sector_alerts.is_empty(), "round-trip preserves dynamic sector_alerts")
	reloaded.free()

	await _free_main(main)


func _test_02_all_18_v2_qa_presets() -> void:
	var presets: Array[String] = [
		"v2_prebattle_briefing",
		"v2_battle_3elem_overcap",
		"v2_ep_ceremony",
		"v2_tech_constellation",
		"v2_armory_specialties",
		"v2_armory_codex",
		"v2_armory_deckbuilder",
		"v2_clue_deduction",
		"v2_merchant_bazaar",
		"v2_crew_commissions",
		"v2_starmap_alerts",
		"v2_pink_planet_main",
		"v2_pink_planet_wild",
		"v2_pink_planet_battle",
		"v2_minigame_hub",
		"v2_minigame_stardrift",
		"v2_minigame_matrix",
		"v2_minigame_harmonic",
	]
	assert_eq(presets.size(), 18, "all 18 GPU QA presets listed")

	for pname: String in presets:
		var main: PrologueMain = await _spawn_main()
		main.apply_stage_preset(pname)
		for _f: int in range(3):
			await process_frame

		match pname:
			"v2_prebattle_briefing":
				assert_true(main.pre_battle_ui.visible, "preset %s: pre_battle_ui visible" % pname)
				assert_eq(main.audio.current_bgm_track, "tactical_warroom_theme", "preset %s: warroom BGM" % pname)
			"v2_battle_3elem_overcap":
				var scr: BattleScreen = main.battle_bridge.get_active_screen()
				assert_true(scr != null and scr.engine != null, "preset %s: BattleScreen active" % pname)
				assert_true(scr.engine.state.ep >= 11, "preset %s: Overcap EP active (%d)" % [pname, scr.engine.state.ep])
				assert_eq(scr.engine.state.equipped_elements.size(), 3, "preset %s: 3 equipped elements" % pname)
			"v2_ep_ceremony":
				assert_true(main.ep_ceremony_ui.is_ceremony_active(), "preset %s: ceremony active" % pname)
				assert_eq(int(main.ep_ceremony_ui.get_ceremony_data().get("new_ep", 0)), 8, "preset %s: 7->8 EP ceremony" % pname)
			"v2_tech_constellation":
				assert_true(main.skill_tree.visible, "preset %s: constellation tech tree visible" % pname)
				assert_eq(main.skill_tree.get_all_node_ids().size(), 17, "preset %s: 17 tech constellation nodes" % pname)
			"v2_armory_specialties":
				assert_true(main.armory_ui.visible and main.armory_ui.get_active_tab() == "materials", "preset %s: armory materials tab" % pname)
			"v2_armory_codex":
				assert_true(main.armory_ui.visible and main.armory_ui.get_active_tab() == "codex", "preset %s: armory codex tab" % pname)
			"v2_armory_deckbuilder":
				assert_true(main.armory_ui.visible and main.armory_ui.get_active_tab() == "presets", "preset %s: armory presets tab" % pname)
			"v2_clue_deduction":
				assert_true(main.clue_board.visible, "preset %s: clue board visible" % pname)
				assert_true(not main.clue_board.get_visible_causal_edges().is_empty(), "preset %s: causal edges populated" % pname)
			"v2_merchant_bazaar":
				assert_true(main.merchant_ui.visible, "preset %s: merchant bazaar visible" % pname)
				assert_eq(main.audio.current_bgm_track, "interstellar_bazaar_theme", "preset %s: bazaar BGM" % pname)
			"v2_crew_commissions":
				assert_true(main.commission_ui.visible, "preset %s: crew commissions visible" % pname)
			"v2_starmap_alerts":
				assert_true(main.star_map.visible, "preset %s: star map visible" % pname)
				assert_true(not main.star_map.get_active_planet_badge_texts("toi_700_d").is_empty(), "preset %s: TOI-700d alert badges visible" % pname)
				var diag: Array[Dictionary] = main.star_map._globe.call("get_drawn_sphere_diagnostics") as Array[Dictionary]
				assert_eq(diag.size(), 14, "preset %s: all 14 planet spheres rendered" % pname)
			"v2_pink_planet_main":
				assert_eq(main.p_state.current_area, "toi700_night", "preset %s: toi700_night loaded" % pname)
				assert_eq(main.current_area.particle_mode, "pink_crystal_spores", "preset %s: pink crystal spores" % pname)
			"v2_pink_planet_wild":
				assert_eq(main.p_state.current_area, "toi700_wild", "preset %s: toi700_wild loaded" % pname)
				assert_eq(main.current_area.get_map_size(), Vector2(2560.0, 1440.0), "preset %s: 2560x1440 wild map" % pname)
			"v2_pink_planet_battle":
				var pscr: BattleScreen = main.battle_bridge.get_active_screen()
				assert_true(pscr != null and pscr.engine != null, "preset %s: pink planet battle active" % pname)
				assert_eq(main.audio.current_bgm_track, "boss_overdrive_climax", "preset %s: Boss BGM active" % pname)
			"v2_minigame_hub":
				assert_true(main.arcade_hub.visible, "preset %s: arcade hub visible" % pname)
				assert_eq(main.audio.current_bgm_track, "crew_arcade_lounge_theme", "preset %s: arcade BGM" % pname)
			"v2_minigame_stardrift":
				assert_true(main.arcade_hub.visible and main.arcade_hub._stardrift_view.visible, "preset %s: stardrift active" % pname)
			"v2_minigame_matrix":
				assert_true(main.arcade_hub.visible and main.arcade_hub._matrix_view.visible, "preset %s: matrix duel active" % pname)
			"v2_minigame_harmonic":
				assert_true(main.arcade_hub.visible and main.arcade_hub._harmonic_view.visible, "preset %s: harmonic core active" % pname)

		await _free_main(main)


func _test_03_signals_audio_art_and_lore_gates() -> void:
	var main: PrologueMain = await _spawn_main()
	main._prep_v2_showcase_state()

	# 1. All 5 bgm_v2 tracks + 6 sfx_v2 stingers loaded in PrologueAudio
	var info: Dictionary = main.audio.get_bgm_track_info()
	var tracks: Dictionary = info.get("tracks", {}) as Dictionary
	for bgm_k: String in [
		"tactical_warroom_theme",
		"pink_purple_twilight_ambient",
		"interstellar_bazaar_theme",
		"crew_arcade_lounge_theme",
		"boss_overdrive_climax",
	]:
		var td: Dictionary = tracks.get(bgm_k, {}) as Dictionary
		assert_true(bool(td.get("loaded", false)), "PrologueAudio loaded bgm_v2: %s" % bgm_k)
		assert_true(bool(td.get("loop", false)), "PrologueAudio loop=true for bgm_v2: %s" % bgm_k)

	var sfx_names: Array[String] = main.audio.get_sfx_names()
	for sfx_k: String in [
		"overcap_ultimate_awaken",
		"thermal_shock_shatter",
		"singularity_implode",
		"kinetic_gather_vortex",
		"ep_cap_breakthrough",
		"sealed_vein_crack",
	]:
		assert_true(sfx_names.has(sfx_k), "PrologueAudio loaded sfx_v2: %s" % sfx_k)

	# 2. CardVfxDirector sfx_v2 mapping
	assert_eq(CardVfxDirector._resolve_sfx_v2_id("mythic_timestop_burst", true), "overcap_ultimate_awaken", "VFX mythic maps to overcap_ultimate_awaken")
	assert_eq(CardVfxDirector._resolve_sfx_v2_id("thermobaric_shock_fracture", false), "thermal_shock_shatter", "VFX thermal maps to thermal_shock_shatter")
	assert_eq(CardVfxDirector._resolve_sfx_v2_id("event_horizon_implosion", false), "singularity_implode", "VFX gravity maps to singularity_implode")
	assert_eq(CardVfxDirector._resolve_sfx_v2_id("magnetic_vortex_gather", false), "kinetic_gather_vortex", "VFX kinetic maps to kinetic_gather_vortex")

	# 3. Tech tree locate_planet_requested -> opens Star Map focused on planet
	main._enter_gameplay_area("toi700_night", "start")
	await process_frame
	main._open_skill_tree()
	await process_frame
	assert_true(main.skill_tree.visible, "skill tree opened")
	main.skill_tree.planet_locate_requested.emit("toi_700_d")
	await process_frame
	assert_eq(main.skill_tree.visible, false, "skill tree closed after locate_planet_requested")
	assert_true(main.star_map.visible, "star map opened from skill tree locate_planet_requested")
	assert_eq(main.star_map._selected_id, "toi_700_d", "star map focused on toi_700_d")
	main.star_map.close_map()
	await process_frame

	# 4. ArtRegistry Wave 3B Commercial Asset Live Binding Gate (all 25/25 v2_commercial PNGs + 9/9 Mythic + 5/5 Frames + 4/4 Pink Planet)
	var all_25_v2_assets: Array[String] = [
		"res://assets/art/v2_commercial/pink_planet/pink_planet_sphere.png",
		"res://assets/art/v2_commercial/pink_planet/pink_planet_explore_main.png",
		"res://assets/art/v2_commercial/pink_planet/pink_planet_explore_wild.png",
		"res://assets/art/v2_commercial/pink_planet/pink_planet_battle_deck.png",
		"res://assets/art/v2_commercial/ui/prebattle_holotable_bg.png",
		"res://assets/art/v2_commercial/ui/tech_tree_matrix_bg.png",
		"res://assets/art/v2_commercial/ui/backpack_armory_bg.png",
		"res://assets/art/v2_commercial/ui/clue_board_deduction_bg.png",
		"res://assets/art/v2_commercial/ui/merchant_bazaar_bg.png",
		"res://assets/art/v2_commercial/ui/ep_breakthrough_core.png",
		"res://assets/art/v2_commercial/ui/minigame_lounge_bg.png",
		"res://assets/art/v2_commercial/frames/card_frame_universal.png",
		"res://assets/art/v2_commercial/frames/card_frame_kinetic_gravity.png",
		"res://assets/art/v2_commercial/frames/card_frame_thermal_pressure.png",
		"res://assets/art/v2_commercial/frames/card_frame_em_radiation_bio.png",
		"res://assets/art/v2_commercial/frames/card_frame_overcap_mythic.png",
		"res://assets/art/v2_commercial/cards/ult_kinetic_starlight_pierce.png",
		"res://assets/art/v2_commercial/cards/ult_thermal_zero_supernova.png",
		"res://assets/art/v2_commercial/cards/ult_gravity_event_horizon.png",
		"res://assets/art/v2_commercial/cards/ult_em_skyfall_thundergrid.png",
		"res://assets/art/v2_commercial/cards/ult_pressure_atmospheric_collapse.png",
		"res://assets/art/v2_commercial/cards/ult_radiation_gamma_burst.png",
		"res://assets/art/v2_commercial/cards/ult_bio_gaia_overgrowth.png",
		"res://assets/art/v2_commercial/cards/ult_universal_negentropy_awakening.png",
		"res://assets/art/v2_commercial/cards/ult_universal_migratory_ark.png",
	]
	assert_eq(all_25_v2_assets.size(), 25, "v2_commercial manifest contains exactly 25 PNGs")
	for ap: String in all_25_v2_assets:
		assert_true(ResourceLoader.exists(ap), "v2_commercial asset exists: %s" % ap)
		var loaded_tex: Texture2D = ResourceLoader.load(ap) as Texture2D
		assert_true(loaded_tex != null and loaded_tex.get_size().x >= 256.0, "v2_commercial loads as valid Texture2D: %s" % ap)

	var expected_mythic_map: Dictionary = {
		"ult_uni_entropy_reversal": "res://assets/art/v2_commercial/cards/ult_universal_negentropy_awakening.png",
		"ult_uni_migratory_ark": "res://assets/art/v2_commercial/cards/ult_universal_migratory_ark.png",
		"ult_kinetic_orbital_drop": "res://assets/art/v2_commercial/cards/ult_kinetic_starlight_pierce.png",
		"ult_thermal_supernova": "res://assets/art/v2_commercial/cards/ult_thermal_zero_supernova.png",
		"ult_gravity_event_horizon": "res://assets/art/v2_commercial/cards/ult_gravity_event_horizon.png",
		"ult_em_global_blackout": "res://assets/art/v2_commercial/cards/ult_em_skyfall_thundergrid.png",
		"ult_pressure_hyperbaric_collapse": "res://assets/art/v2_commercial/cards/ult_pressure_atmospheric_collapse.png",
		"ult_radiation_critical_core": "res://assets/art/v2_commercial/cards/ult_radiation_gamma_burst.png",
		"ult_bio_apex_bloom": "res://assets/art/v2_commercial/cards/ult_bio_gaia_overgrowth.png",
	}
	for ult_id_v: Variant in expected_mythic_map.keys():
		var ult_id: String = str(ult_id_v)
		var tex: Texture2D = ArtRegistry.get_card_texture(ult_id)
		assert_true(tex != null, "ArtRegistry resolves Mythic card texture: %s" % ult_id)
		if tex != null:
			assert_eq(tex.resource_path, str(expected_mythic_map[ult_id]), "Mythic card %s binds exact v2_commercial PNG" % ult_id)

	# All 5 ornate v2 card frame groups bind & return calibrated v2 sockets
	var frame_samples: Array[Dictionary] = [
		{ "scope": "universal", "element": "", "cost": 1, "rarity": "common", "expect": "card_frame_universal.png" },
		{ "scope": "element", "element": "kinetic", "cost": 2, "rarity": "uncommon", "expect": "card_frame_kinetic_gravity.png" },
		{ "scope": "element", "element": "thermal", "cost": 2, "rarity": "uncommon", "expect": "card_frame_thermal_pressure.png" },
		{ "scope": "element", "element": "electromagnetic", "cost": 2, "rarity": "uncommon", "expect": "card_frame_em_radiation_bio.png" },
		{ "scope": "universal", "element": "", "cost": 14, "rarity": "mythic", "expect": "card_frame_overcap_mythic.png" },
	]
	for fs: Dictionary in frame_samples:
		var ftex: Texture2D = ArtRegistry.get_v2_card_frame_texture(fs)
		assert_true(ftex != null and ftex.resource_path.ends_with(str(fs["expect"])), "v2 frame binds %s" % str(fs["expect"]))
		var vsock: Dictionary = ArtRegistry.get_v2_frame_sockets(fs)
		assert_true(vsock.has("cavity") and vsock.has("cost") and vsock.has("name") and vsock.has("desc"), "v2 frame sockets complete for %s" % str(fs["expect"]))

	# CH08 TOI-700 d Pink-Purple Planet 4/4 live bindings (sphere, explore_main, explore_wild, battle_deck + BG_GRID)
	main._enter_gameplay_area("toi700_night", "start")
	await process_frame
	assert_eq(main.current_area.bg_path, WorldExpansionRegistry.PINK_PLANET_EXPLORE_MAIN_PATH, "CH08 toi700_night binds pink_planet_explore_main.png")
	var wild_ch08: AreaWildExpedition = AreaWildExpedition.create_for_planet("toi_700_d")
	wild_ch08.build_area()
	assert_eq(wild_ch08.bg_path, WorldExpansionRegistry.PINK_PLANET_EXPLORE_WILD_PATH, "CH08 toi700_wild binds pink_planet_explore_wild.png")
	wild_ch08.free()
	var battle_deck_tex: Texture2D = ArtRegistry.get_backdrop_for_encounter(main.gd, "n8_night_guards", "bg_toi700_tower_2d")
	assert_true(battle_deck_tex != null and battle_deck_tex.resource_path == ArtRegistry.PINK_PLANET_BATTLE_DECK, "CH08 battle binds pink_planet_battle_deck.png")
	assert_true(BattleStage.BG_GRID.has("pink_planet_battle_deck"), "BattleStage.BG_GRID includes calibrated pink_planet_battle_deck")
	main._on_star_map_requested()
	await process_frame
	var toi_sp: Sprite2D = main.star_map._globe.planet_nodes.get("toi_700_d") as Sprite2D
	assert_true(toi_sp != null and toi_sp.texture != null and toi_sp.texture.resource_path == WorldExpansionRegistry.PINK_PLANET_SPHERE_PATH, "StarGlobe toi_700_d binds pink_planet_sphere.png")
	main.star_map.close_map()
	await process_frame

	# 5. Zero legacy '待续' placeholder text in prologue_main.gd
	var main_src: String = FileAccess.get_file_as_string("res://src/prologue/scenes/prologue_main.gd")
	assert_eq(main_src.contains("待续"), false, "prologue_main.gd has 0 legacy 待续 placeholders")

	# 6. Wave 4B P1-4 & P2-5 & P2-6 Championship Polish Regressions
	# 6a) Exploration [E] prompt non-intersection with bottom-right HUD bar & Minimap pink-planet texture + wild objective wrap
	main._enter_gameplay_area("toi700_night", "start")
	await process_frame
	main.hud.set_interact_prompt("与伊内斯交谈（永夜盐冰与 20% 宜居度）")
	await process_frame
	var ip_r: Rect2 = main.hud._interact_pill.get_global_rect()
	var br_r: Rect2 = main.hud._bottom_right_bar.get_global_rect()
	assert_eq(ip_r.intersects(br_r), false, "P1-4 [E] prompt %s does not intersect bottom-right HUD bar %s" % [str(ip_r), str(br_r)])
	assert_eq(main.hud.minimap.get_resolved_minimap_bg_path(), WorldExpansionRegistry.PINK_PLANET_EXPLORE_MAIN_PATH, "P1-4 toi700_night minimap resolves pink_planet_explore_main.png")

	main._enter_gameplay_area("toi700_wild", "from_hub")
	await process_frame
	assert_eq(main.hud.minimap.get_resolved_minimap_bg_path(), WorldExpansionRegistry.PINK_PLANET_EXPLORE_WILD_PATH, "P1-4 toi700_wild minimap resolves pink_planet_explore_wild.png")
	assert_eq(main.hud.minimap.get_title_text(), "TOI-700 d · 粉紫暮光晶峡", "P1-4 toi700_wild minimap title clean concise 'TOI-700 d · 粉紫暮光晶峡'")
	assert_eq(main.hud._obj_lbl.clip_text, false, "P1-4 top-left objective box disables clip_text")
	assert_eq(main.hud._obj_lbl.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART, "P1-4 top-left objective box enables smart word wrap")

	# 6b) PauseSettingsModal v2.0 Chinese progression stats (0 raw 'furnace' / legacy v1 strings)
	main._open_pause_settings(true)
	await process_frame
	var pcore: String = main.pause_settings._core_lbl.text
	var psup: String = main.pause_settings._supplies_lbl.text
	var pdeck: String = main.pause_settings._deck_lbl.text
	assert_eq(pcore.contains("furnace"), false, "P2-5 PauseSettings has 0 raw 'furnace' ID")
	assert_true(pcore.contains("逆熵") and pcore.contains("EP"), "P2-5 PauseSettings displays localized core name & EP Max")
	assert_true(psup.contains("星际信用点") and psup.contains("逆熵晶尘") and psup.contains("奇点母核") and psup.contains("已挂载三元素"), "P2-5 PauseSettings displays v2 3-tier economy & 3 equipped elements")
	assert_true(pdeck.contains("30/30") and pdeck.contains("图鉴收集"), "P2-5 PauseSettings displays active 30/30 tactical preset & codex progress")
	main.pause_settings._close()
	await process_frame

	# 6c) CoreHarmonicCalibration initial center ring stays ready (never red MISS before player input!)
	main.open_arcade_hub("toi_700_d")
	main.arcade_hub.launch_game(MinigameRewards.GAME_HARMONIC)
	await process_frame
	var hv: HarmonicCoreView = main.arcade_hub._harmonic_view
	for _s: int in range(60):
		hv.core.step(0.04, 0.0)
	hv._process_events()
	assert_eq(hv._has_player_input, false, "P2-6 HarmonicCoreView tracks no player input yet")
	assert_eq(hv._last_judge_text, "", "P2-6 HarmonicCoreView does not show red MISS before first player input")
	main.arcade_hub.close_hub()
	await process_frame

	# 7. v2.1 Cosmic-Cyberpunk UI Plates (8/8) & SIL OFL-1.1 Sci-Fi Typography (4/4) Live Gate
	var v21_plates: Array[Dictionary] = [
		{ "file": "cyber_engage_button_plate.png", "w": 512, "h": 144 },
		{ "file": "cyber_header_banner_plate.png", "w": 1024, "h": 128 },
		{ "file": "cyber_holo_pedestal_ring.png", "w": 512, "h": 256 },
		{ "file": "cyber_element_hex_socket.png", "w": 256, "h": 256 },
		{ "file": "cyber_hud_unit_frame.png", "w": 640, "h": 192 },
		{ "file": "banner_stardrift.png", "w": 640, "h": 360 },
		{ "file": "banner_matrix_duel.png", "w": 640, "h": 360 },
		{ "file": "banner_harmonic.png", "w": 640, "h": 360 },
	]
	assert_eq(v21_plates.size(), 8, "v2.1 cyber UI manifest contains exactly 8 PNG assets")
	for vp: Dictionary in v21_plates:
		var fname: String = str(vp["file"])
		var full_p: String = "res://assets/art/v21_cyber_ui/" + fname
		assert_true(ResourceLoader.exists(full_p), "v2.1 asset exists: %s" % full_p)
		var vtex: Texture2D = ResourceLoader.load(full_p) as Texture2D
		assert_true(vtex != null, "v2.1 asset loads as valid Texture2D: %s" % fname)
		if vtex != null:
			assert_eq(vtex.get_width(), int(vp["w"]), "v2.1 asset %s width matches manifest" % fname)
			assert_eq(vtex.get_height(), int(vp["h"]), "v2.1 asset %s height matches manifest" % fname)
		assert_true(CommercialUiTheme.load_v21_texture_safe(fname) != null, "CommercialUiTheme loads v2.1 asset: %s" % fname)

	assert_true(V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_ENGAGE_PATH) != null, "V2MetaUiChrome loads cyber_engage_button_plate.png")
	assert_true(V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_HEADER_PATH) != null, "V2MetaUiChrome loads cyber_header_banner_plate.png")
	assert_true(V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_PEDESTAL_PATH) != null, "V2MetaUiChrome loads cyber_holo_pedestal_ring.png")
	assert_true(V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_HEX_SOCKET_PATH) != null, "V2MetaUiChrome loads cyber_element_hex_socket.png")
	assert_true(MinigameCyberTheme.get_engage_plate_texture() != null, "MinigameCyberTheme loads cyber_engage_button_plate.png")
	assert_true(MinigameCyberTheme.get_banner_texture(MinigameRewards.GAME_STARDRIFT) != null, "MinigameCyberTheme loads banner_stardrift.png")
	assert_true(MinigameCyberTheme.get_banner_texture(MinigameRewards.GAME_MATRIX_DUEL) != null, "MinigameCyberTheme loads banner_matrix_duel.png")
	assert_true(MinigameCyberTheme.get_banner_texture(MinigameRewards.GAME_HARMONIC) != null, "MinigameCyberTheme loads banner_harmonic.png")
	assert_eq(CommercialUiTheme.V21_PLATE_NINEPATCH.size(), 3, "CommercialUiTheme calibrates 9-patch margins for all 3 stretchable v2.1 plates")

	var v21_fonts: Array[String] = [
		"res://assets/fonts/Orbitron-Bold.ttf",
		"res://assets/fonts/ChakraPetch-Bold.ttf",
		"res://assets/fonts/ChakraPetch-SemiBold.ttf",
		"res://assets/fonts/ShareTechMono-Regular.ttf",
	]
	assert_eq(v21_fonts.size(), 4, "v2.1 SIL OFL-1.1 sci-fi font suite has 4 TTF files")
	for fp: String in v21_fonts:
		assert_true(ResourceLoader.exists(fp), "v2.1 font exists: %s" % fp)
		var ff: FontFile = ResourceLoader.load(fp) as FontFile
		assert_true(ff != null, "v2.1 font loads as valid FontFile: %s" % fp)
	for ofl: String in ["OFL-Orbitron.txt", "OFL-ChakraPetch.txt", "OFL-ShareTechMono.txt"]:
		assert_true(FileAccess.file_exists("res://assets/fonts/" + ofl), "v2.1 SIL OFL-1.1 license bundled: %s" % ofl)

	assert_true(CommercialUiTheme.get_display_font() is FontVariation, "CommercialUiTheme display font chains Orbitron + CJK fallback")
	assert_true(CommercialUiTheme.get_tactical_font(true) is FontVariation, "CommercialUiTheme tactical bold font chains ChakraPetch-Bold + CJK fallback")
	assert_true(CommercialUiTheme.get_tactical_font(false) is FontVariation, "CommercialUiTheme tactical font chains ChakraPetch-SemiBold + CJK fallback")
	assert_true(CommercialUiTheme.get_telemetry_font() is FontVariation, "CommercialUiTheme telemetry font chains ShareTechMono + CJK fallback")
	assert_true(V2MetaUiChrome.get_cyber_display_font() is FontVariation, "V2MetaUiChrome display font active")
	assert_true(V2MetaUiChrome.get_cyber_body_font() is FontVariation, "V2MetaUiChrome body font active")
	assert_true(V2MetaUiChrome.get_cyber_mono_font() is FontVariation, "V2MetaUiChrome mono font active")
	assert_true(MinigameCyberTheme.get_header_font() is FontVariation, "MinigameCyberTheme header font active")
	assert_true(MinigameCyberTheme.get_body_font() is FontVariation, "MinigameCyberTheme body font active")
	assert_true(MinigameCyberTheme.get_mono_font() is FontVariation, "MinigameCyberTheme mono font active")

	await _free_main(main)
