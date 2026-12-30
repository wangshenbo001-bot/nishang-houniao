extends SceneTree

## v3.0 Wave 2 · Track 2B Comprehensive Headless Verification Suite
## Verifies:
##  1. 100.0% Live Character Voice Playback Resolution across dialogues.json (895/895),
##     crew_side_quests.json (49/49), chapter_deep_campaigns.json (168/168), and barks (28/28),
##     plus ExpeditionDilemmaModal live voice & resolution!
##  2. All 78 Exploration Maps (36 base + 14 wild + 28 new Deep-Sector maps) Load & Pass
##     100.0% A* Hotspot Reachability (0 sky cells, 0 unreachable hotspots, CH00 untouched tutorial)!
##  3. Periodic Patrolling Roaming Wild Monsters: walkable NavMesh patrol, combo victory rewards,
##     blueprint card assembly, respawn countdown, clean respawn, and Apex Mutated Alpha promotion!
##  4. Mature 6-Head-Tall Seinen Exploration Sprites (0 Chibi dolls for 417 & crew NPCs)!
##  5. End-to-End Retreat -> Entropic Weakness HUD -> Merchant Recovery Potion Cure Loop +
##     224-Card Armory Consumables + PauseSettings GameSettingsV3 & 3-Slot Save/Load + Zero-Freeze!

const TEST_SAVE_PATH: String = "user://test_v3_wave2b_save.json"
const TEST_V3_SETTINGS_PATH: String = "user://test_v3_wave2b_settings.json"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		print("FAIL: must run with --headless")
		quit(1)
		return
	await _run_all()
	_cleanup_temp()
	ChapterCampaignDirector.clear_cache()
	WorldExpansionRegistry.clear_cache()
	ArtRegistry.clear_cache()
	GameSettingsV3.reset_defaults()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _cleanup_temp() -> void:
	var paths: Array[String] = [
		TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp",
		TEST_V3_SETTINGS_PATH, TEST_V3_SETTINGS_PATH + ".tmp",
	]
	for si: int in range(1, 4):
		var sp: String = TEST_SAVE_PATH.substr(0, TEST_SAVE_PATH.length() - 5) + ("_slot_%d.json" % si)
		paths.append(sp)
		paths.append(sp + ".bak")
		paths.append(sp + ".tmp")
	for p: String in paths:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func assert_true(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + msg)
		print("  [FAIL] " + msg)


func assert_eq(actual: Variant, expected: Variant, msg: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: %s (got=%s, expected=%s)" % [msg, str(actual), str(expected)])
		print("  [FAIL] %s (got=%s, expected=%s)" % [msg, str(actual), str(expected)])


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return (parsed as Dictionary) if typeof(parsed) == TYPE_DICTIONARY else {}


func _run_all() -> void:
	_cleanup_temp()
	await process_frame
	print("=== v3.0 Wave 2B Verification Gate ===")
	await _test_01_live_character_voice_playback_100pct()
	await _test_02_all_78_maps_astar_reachability()
	await _test_03_roaming_wild_monsters_and_mature_seinen_actors()
	await _test_04_e2e_retreat_weakness_merchant_armory_settings_saves()


# ---------------------------------------------------------------------------
# TEST 1: 100.0% Live Character Voice Audio Resolution & Playback
# ---------------------------------------------------------------------------

func _test_01_live_character_voice_playback_100pct() -> void:
	print("[1/4] 100% Live Character Voice Playback Audit...")
	var dlg_box: PrologueDialogueBox = PrologueDialogueBox.new()
	root.add_child(dlg_box)
	await process_frame
	assert_true(AudioServer.get_bus_index(GameSettingsV3.BUS_VOICE) >= 0, "GameSettingsV3 Voice bus registered on AudioServer")
	assert_true(AudioServer.get_bus_index(GameSettingsV3.BUS_UI) >= 0, "GameSettingsV3 UI bus registered on AudioServer")
	assert_eq(dlg_box._voice_player.bus, GameSettingsV3.BUS_VOICE, "DialogueBox AudioStreamPlayer routed to Voice bus")

	# 1. 100% of dialogues.json (895/895)
	var dlgs_doc: Dictionary = _read_json("res://data/prologue/dialogues.json")
	var dlg_total: int = 0
	var dlg_ok: int = 0
	for d_raw: Variant in (dlgs_doc.get("dialogues", []) as Array):
		var d: Dictionary = d_raw as Dictionary
		var did: String = str(d.get("id", ""))
		var nodes: Array = d.get("nodes", []) as Array
		for i: int in range(nodes.size()):
			dlg_total += 1
			var nd: Dictionary = nodes[i] as Dictionary
			var st: AudioStream = dlg_box.resolve_voice_stream_for_node(did, i, nd, false)
			if st != null:
				dlg_ok += 1
	assert_true(dlg_total >= 895, "dialogues.json total nodes >= 895 (%d)" % dlg_total)
	assert_eq(dlg_ok, dlg_total, "DialogueBox resolves valid non-null AudioStream for 100%% dialogues.json (%d/%d)" % [dlg_ok, dlg_total])

	# 2. 100% of crew_side_quests.json (49/49)
	var csq_doc: Dictionary = _read_json("res://data/crew_side_quests.json")
	var csq_total: int = 0
	var csq_ok: int = 0
	for q_raw: Variant in (csq_doc.get("quests", []) as Array):
		var q: Dictionary = q_raw as Dictionary
		for st_raw: Variant in (q.get("stages", []) as Array):
			var st_d: Dictionary = st_raw as Dictionary
			var lines: Array = st_d.get("dialogue", []) as Array
			for idx: int in range(lines.size()):
				csq_total += 1
				var ln: Dictionary = lines[idx] as Dictionary
				if dlg_box.resolve_voice_stream_for_node(str(q.get("id", "")), idx, ln, false) != null:
					csq_ok += 1
	assert_eq(csq_total, 49, "crew_side_quests.json has 49 lines")
	assert_eq(csq_ok, csq_total, "DialogueBox resolves valid non-null AudioStream for 100%% crew_side_quests.json (%d/%d)" % [csq_ok, csq_total])

	# 3. 100% of chapter_deep_campaigns.json (168 campaign lines + 28 barks)
	var camp_doc: Dictionary = _read_json("res://data/chapter_deep_campaigns.json")
	var camp_total: int = 0
	var camp_ok: int = 0
	for ch_raw: Variant in (camp_doc.get("chapters", []) as Array):
		var ch: Dictionary = ch_raw as Dictionary
		for pair: Array in [["stage_a", "briefing"], ["stage_a", "debrief"], ["stage_b", "pre_battle"], ["stage_b", "post_battle"]]:
			var arr: Array = (ch.get(str(pair[0]), {}) as Dictionary).get(str(pair[1]), []) as Array
			for idx: int in range(arr.size()):
				camp_total += 1
				if dlg_box.resolve_voice_stream_for_node("", idx, arr[idx] as Dictionary, false) != null:
					camp_ok += 1
		for ev_raw: Variant in (ch.get("dilemma_events", []) as Array):
			var intro: Array = (ev_raw as Dictionary).get("intro", []) as Array
			for idx: int in range(intro.size()):
				camp_total += 1
				if dlg_box.resolve_voice_stream_for_node("", idx, intro[idx] as Dictionary, false) != null:
					camp_ok += 1
	assert_true(camp_total >= 168, "chapter_deep_campaigns.json has >= 168 lines (%d)" % camp_total)
	assert_eq(camp_ok, camp_total, "DialogueBox resolves valid non-null AudioStream for 100%% chapter_deep_campaigns.json (%d/%d)" % [camp_ok, camp_total])

	var barks_arr: Array = camp_doc.get("barks", []) as Array
	var barks_ok: int = 0
	for bk_raw: Variant in barks_arr:
		var bk: Dictionary = bk_raw as Dictionary
		if PrologueDialogueBox.load_audio_stream_from_path(str(bk.get("voice", ""))) != null:
			barks_ok += 1
	assert_eq(barks_ok, barks_arr.size(), "100%% barks resolve non-null AudioStream (%d/%d)" % [barks_ok, barks_arr.size()])

	# 4. Live playback trigger & clean stop on finish
	var sample_nodes: Array = [
		{ "speaker": "老陈", "text": "水手谷测试语音。", "voice": "res://assets/audio/voices_v3/campaign/camp_ch01_stage_a_briefing_0.wav" },
		{ "speaker": "417", "text": "第二句语音。", "voice": "res://assets/audio/voices_v3/campaign/camp_ch01_stage_a_briefing_1.wav" },
	]
	dlg_box.start_dialogue("test_live_voice", sample_nodes, [])
	assert_true(dlg_box.last_resolved_voice_stream != null, "start_dialogue resolves live voice stream immediately")
	assert_true(dlg_box._voice_player.stream != null, "AudioStreamPlayer has active stream attached")
	dlg_box.advance_or_skip()
	assert_true(dlg_box.last_resolved_voice_path.contains("briefing_1"), "advancing dialogue switches voice clip to node 1")
	dlg_box.advance_or_skip()
	assert_eq(dlg_box.is_dialogue_open(), false, "dialogue closes cleanly after final line")
	assert_eq(dlg_box._voice_player.playing, false, "voice playback stops cleanly when dialogue finishes")
	dlg_box.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# TEST 2: All 78 Maps (36 base + 14 wild + 28 Deep-Sector) 100% A* Reachability
# ---------------------------------------------------------------------------

func _test_02_all_78_maps_astar_reachability() -> void:
	print("[2/4] 78-Map A* NavMesh Reachability & Anti-Void Proof...")
	assert_true(NavMeshPathfinder.ensure_masks_loaded(true), "data/nav_masks.json loads cleanly")
	var cal_ids: Array[String] = NavMeshPathfinder.get_all_calibrated_area_ids()
	assert_eq(cal_ids.size(), 78, "data/nav_masks.json calibrates ALL 78 maps (50 base/wild + 28 deep)")

	var main_areas: Array[String] = [
		"p1_pipe", "p2_homes", "p3_bridge", "p4_market", "p5_dock", "p6_launch",
		"m1_utopia", "m2_valles", "m3_polar",
		"venus_cloud", "venus_anchor",
		"proxima_term", "proxima_base",
		"tauceti_ring", "tauceti_surface",
		"teegarden_hot", "teegarden_station",
		"trappist_plain", "trappist_relay",
		"lhs_canyon", "lhs_mine",
		"toi700_night", "toi700_tower",
		"k218b_sea", "k218b_lab",
		"k186_coast", "k186_station",
		"k442_plateau", "k442_observatory",
		"k452_plain", "k452_well",
		"earth_return", "earth_tower", "earth_receiver",
		"home_coast", "home_tower",
	]

	var maps_audited: int = 0
	var total_hs: int = 0
	var reach_hs: int = 0

	# 36 Base Mainline Areas
	for aid: String in main_areas:
		var packed: PackedScene = load("res://src/prologue/scenes/areas/%s.tscn" % aid) as PackedScene
		assert_true(packed != null, "Base scene exists: " + aid)
		var inst: PrologueAreaBase = packed.instantiate() as PrologueAreaBase
		root.add_child(inst)
		inst.build_area()
		# Verify CH00 Prologue remains untouched tutorial (0 deep-sector portals!)
		if aid in ["p1_pipe", "p2_homes", "p3_bridge", "p4_market", "p5_dock", "p6_launch"]:
			var has_deep_p: bool = false
			for p: Dictionary in inst.portals:
				if bool((p.get("meta", {}) as Dictionary).get("deep_portal", false)):
					has_deep_p = true
			assert_eq(has_deep_p, false, "CH00 Prologue map %s stays untouched (no deep portal)" % aid)
		var st: Dictionary = _audit_area_navmesh(inst)
		maps_audited += 1
		total_hs += int(st["total"])
		reach_hs += int(st["reachable"])
		inst.queue_free()

	# 14 Wild Expedition Areas
	for sec: Dictionary in WorldExpansionRegistry.get_all_sectors():
		var wid: String = str(sec.get("id", ""))
		var winst: AreaWildExpedition = AreaWildExpedition.create_by_id(wid)
		root.add_child(winst)
		winst.build_area()
		assert_eq(winst.get_roaming_actors().size(), 3, "Wild sector %s spawns 3 visible RoamingWildActors" % wid)
		var st_w: Dictionary = _audit_area_navmesh(winst)
		maps_audited += 1
		total_hs += int(st_w["total"])
		reach_hs += int(st_w["reachable"])
		winst.queue_free()

	# 28 New Deep-Sector Areas (CH01..CH14 Stage A & Stage B)
	var deep_ids: Array[String] = DeepCampaignSectorArea.get_all_deep_sector_ids()
	assert_eq(deep_ids.size(), 28, "exact 28 Deep-Sector maps across CH01-CH14")
	for did: String in deep_ids:
		var dinst: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(did)
		root.add_child(dinst)
		dinst.build_area()
		var st_d: Dictionary = _audit_area_navmesh(dinst)
		maps_audited += 1
		total_hs += int(st_d["total"])
		reach_hs += int(st_d["reachable"])
		dinst.queue_free()

	await process_frame
	assert_eq(maps_audited, 78, "Audited ALL 78 maps (36 base + 14 wild + 28 deep)")
	assert_eq(reach_hs, total_hs, "100.0%% of all %d hotspots across all 78 maps A* reachable" % total_hs)


func _audit_area_navmesh(area: PrologueAreaBase) -> Dictionary:
	var aid: String = area.area_id
	var pf: NavMeshPathfinder = area.get_nav_pathfinder()
	assert_true(pf != null and pf.is_loaded(), "%s: NavMesh loaded" % aid)
	var sp: Vector2 = area.get_spawn_position("start")
	assert_true(pf.is_point_walkable(sp), "%s: spawn %s is walkable" % [aid, str(sp)])
	assert_eq(pf.get_sky_walkable_cell_count(), 0, "%s: 0 walkable sky cells" % aid)
	var tot: int = 0
	var ok: int = 0
	for item: Dictionary in area.interactables:
		tot += 1
		var hid: String = str(item.get("id", ""))
		var hpos: Vector2 = item["pos"] as Vector2
		var hrad: float = float(item.get("radius", 90.0))
		var can_r: bool = pf.has_path(sp, hpos, hrad, true)
		assert_true(can_r, "%s: hotspot %s at %s A* reachable" % [aid, hid, str(hpos)])
		if can_r:
			ok += 1
	return { "total": tot, "reachable": ok }


# ---------------------------------------------------------------------------
# TEST 3: Roaming Wild Monsters Patrol/Respawn + Mature 6-Head Seinen Actors
# ---------------------------------------------------------------------------

func _test_03_roaming_wild_monsters_and_mature_seinen_actors() -> void:
	print("[3/4] Roaming Wild Monsters & Mature 6-Head Seinen Actors Audit...")
	var wild: AreaWildExpedition = AreaWildExpedition.create_by_id("mars_wild")
	root.add_child(wild)
	wild.build_area()
	await process_frame
	var actors_arr: Array[RoamingWildActor] = wild.get_roaming_actors()
	assert_eq(actors_arr.size(), 3, "mars_wild has 3 RoamingWildActors")
	var ra0: RoamingWildActor = actors_arr[0]
	var pf: NavMeshPathfinder = wild.get_nav_pathfinder()
	var p_start: Vector2 = ra0.position
	assert_true(pf.is_point_walkable(p_start), "RoamingWildActor starts on walkable floor")
	var total_moved: float = 0.0
	for _f: int in range(10):
		var np: Vector2 = ra0.step_patrol(0.15)
		assert_true(pf.is_point_walkable(np), "RoamingWildActor stays on walkable floor during patrol")
		total_moved += ra0.get_last_step_distance()
	assert_true(total_moved > 20.0, "RoamingWildActor visibly patrols along NavMesh path (moved %.1fpx)" % total_moved)

	# Simulate defeat -> respawn countdown -> respawn -> 3rd clear Apex Mutated Alpha!
	var spawner: PeriodicWildSpawner = PeriodicWildSpawner.new()
	spawner.ensure_loaded(true)
	var v1: Dictionary = spawner.record_slot_victory("mars_wild", 0, [])
	assert_true(bool(v1.get("ok", false)), "slot 0 victory recorded")
	wild.sync_roaming_from_spawner(spawner)
	assert_eq(ra0.is_active, false, "defeated RoamingWildActor enters Respawn Beacon countdown")
	assert_true(ra0.cooldown_remaining_sec > 80.0, "cooldown timer active (~90s)")
	spawner.tick(90.0, "mars_wild")
	wild.sync_roaming_from_spawner(spawner)
	assert_eq(ra0.is_active, true, "RoamingWildActor respawns cleanly after 90s timer")

	# 2nd & 3rd clears -> trigger Apex on cycle!
	spawner.record_slot_victory("mars_wild", 1, [])
	var v3: Dictionary = spawner.record_slot_victory("mars_wild", 2, [])
	assert_eq(bool(v3.get("apex_triggered_for_next_respawn", false)), true, "3rd clear triggers Apex Mutated Alpha")
	spawner.on_zone_transition("mars_wild")
	wild.sync_roaming_from_spawner(spawner)
	var any_apex: bool = false
	for r: RoamingWildActor in wild.get_roaming_actors():
		if r.is_apex:
			any_apex = true
	assert_true(any_apex, "RoamingWildActor displays crimson-aura Apex Mutated Alpha after 3rd clear")
	wild.queue_free()

	# Mature 6-Head-Tall Seinen Character Proportions (0 Chibi dolls!)
	var hero: ProloguePlayerController = ProloguePlayerController.new()
	root.add_child(hero)
	await process_frame
	assert_true(hero.get_visual_height_px() >= 108.0 and hero.get_visual_height_px() <= 126.0, "417 scaled to mature 108-126px height")
	assert_true(hero.get_head_height_ratio() <= 0.16, "417 uses 6-head-tall adult proportions (head <= 16%% height)")
	assert_eq(hero.sprite.visible, false, "legacy Chibi sprite hidden in favor of mature Seinen visual")
	hero.queue_free()

	for pair: Array in [
		["npc_418", "npc_418_sheet.png", "418"],
		["npc_chen", "npc_chen.png", "老陈"],
		["npc_ines", "npc_ines.png", "伊内斯"],
		["npc_miao", "npc_miao.png", "苗岚"],
		["npc_seven", "npc_seven.png", "7 号"],
	]:
		var npc: PrologueMapActor = PrologueMapActor.new()
		root.add_child(npc)
		npc.setup_npc_sheet(str(pair[0]), str(pair[1]), 2, 1, 96, 128, 118, "npc", str(pair[2]))
		assert_true(npc.is_using_mature_seinen_visual(), "NPC %s uses mature 6-head Seinen rendering" % str(pair[2]))
		assert_eq(npc._anim_sprite.visible, false, "NPC %s hides Chibi sheet" % str(pair[2]))
		npc.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# TEST 4: End-to-End Retreat -> Weakness -> Merchant Cure + 224 Armory + Settings + 3-Slot Saves
# ---------------------------------------------------------------------------

func _test_04_e2e_retreat_weakness_merchant_armory_settings_saves() -> void:
	print("[4/4] E2E Retreat -> Merchant Cure, 224-Card Armory, Dilemma Modal, Settings & 3-Slot Saves...")
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	main_node.p_state.new_game(3022026)
	main_node.p_state.set_flag("m1_intro_shown", true)
	main_node.p_state.set_flag("deep_intro_deep_ch01_a", true)
	main_node.p_state.ensure_v2_presets_initialized(main_node.gd)
	main_node.p_state.add_shards(500)
	main_node.p_state.entropy_dust = 300
	main_node.p_state.add_planet_material("mat_mars_hematite_core", 3)

	# Enter Deep-Sector CH01 Stage A directly and verify zero freeze
	assert_true(main_node._enter_gameplay_area("deep_ch01_a", "from_hub"), "Enter Deep-Sector CH01 Stage A")
	await process_frame
	assert_eq(main_node.is_world_movement_blocked(), false, "Movement unlocked inside Deep-Sector CH01 Stage A")

	# Test ExpeditionDilemmaModal live voice + resolution + zero freeze!
	var ev_eng: ExpeditionEventEngine = main_node.p_state.get_expedition_event_engine()
	assert_true(main_node.dilemma_modal.open_dilemma("evt_ch01_rail_lock_gamble", ev_eng, main_node.p_state, main_node.gd), "ExpeditionDilemmaModal opens CH01 dilemma")
	assert_true(main_node.dilemma_modal.last_voice_stream != null, "ExpeditionDilemmaModal plays live intro voice stream")
	assert_eq(main_node.is_world_movement_blocked(), true, "World movement blocked while DilemmaModal is open")
	var dres: Dictionary = main_node.dilemma_modal.select_choice("cut_outer_crate")
	assert_true(bool(dres.get("ok", false)), "ExpeditionDilemmaModal resolves choice cleanly")
	main_node.dilemma_modal.close_modal()
	await process_frame
	assert_eq(main_node.is_world_movement_blocked(), false, "Zero movement freeze after closing DilemmaModal")

	# 1. Tactical Retreat -> Entropic Weakness -> HUD Pill -> Zero Freeze
	var hp_before: Dictionary = main_node.p_state.get_effective_battle_hp_params(6500)
	assert_eq(int(hp_before["player_max_hp"]), 6500, "Healthy Max HP starts at 6500")
	main_node.on_battle_retreated({ "encounter_id": "v3_ch01_vanguard" })
	await process_frame
	assert_eq(main_node.p_state.weakness_stacks, 1, "on_battle_retreated() sets weakness_stacks == 1")
	var hp_weak: Dictionary = main_node.p_state.get_effective_battle_hp_params(6500)
	assert_eq(int(hp_weak["player_max_hp"]), 5200, "Weakness stack 1 reduces battle Max HP to 5200 (-20%%)")
	assert_eq(main_node.hud.is_weakness_pill_visible(), true, "HUD shows pulsing Entropic Weakness pill")
	assert_eq(main_node.is_world_movement_blocked(), false, "0 post-retreat movement freeze (!is_world_movement_blocked())")

	# 2. InterstellarMerchantUI -> Medical & Tactical Supplies Tab -> Cure Weakness!
	main_node.open_merchant_ui("mars", "medical")
	await process_frame
	assert_eq(main_node.merchant_ui.get_active_section(), "medical", "Merchant opens directly to 医疗与战术补给 tab")
	assert_eq(main_node.merchant_ui.get_medical_listing_count(), 4, "All 4 recovery & stimulant items listed in Merchant")
	var cure_res: Dictionary = main_node.merchant_ui.purchase_medical_item("med_negentropy_restorer", true, "mars")
	assert_true(bool(cure_res.get("ok", false)), "Purchased & immediately used 逆熵活性修复剂")
	assert_eq(main_node.p_state.weakness_stacks, 0, "逆熵活性修复剂 cures weakness_stacks -> 0")
	var hp_cured: Dictionary = main_node.p_state.get_effective_battle_hp_params(6500)
	assert_eq(int(hp_cured["player_max_hp"]), 6500, "Battle Max HP 100%% restored to 6500 after potion cure")
	assert_eq(main_node.hud.is_weakness_pill_visible(), false, "HUD hides Weakness pill once cured")

	# Also purchase pre-battle stimulant to Armory inventory & use from ArmoryBackpackUI!
	var stim_buy: Dictionary = main_node.merchant_ui.purchase_medical_item("stim_overcap_cell", false, "mars")
	assert_true(bool(stim_buy.get("ok", false)), "Purchased 战前超容蓄能针 into Armory backpack")
	main_node.merchant_ui.close_merchant()
	await process_frame
	assert_eq(main_node.is_world_movement_blocked(), false, "Zero freeze after closing InterstellarMerchantUI")

	# 3. ArmoryBackpackUI: 224-Card Codex & Stored Consumable Usage
	main_node.open_armory_ui("codex")
	await process_frame
	assert_eq(main_node.armory_ui.get_filtered_codex_card_ids().size(), 224, "ArmoryBackpackUI Codex displays all 224 cards")
	var stim_use: Dictionary = main_node.armory_ui.use_stored_consumable("stim_overcap_cell")
	assert_true(bool(stim_use.get("ok", false)), "ArmoryBackpackUI uses stored 战前超容蓄能针")
	assert_eq(int(main_node.p_state.active_prebattle_stimulants.get("stored_ep", 0)), 2, "Pre-battle stimulant grants +2 stored EP")
	main_node.armory_ui.close_armory()
	await process_frame
	assert_eq(main_node.is_world_movement_blocked(), false, "Zero freeze after closing ArmoryBackpackUI")

	# 4. PauseSettingsUI GameSettingsV3 Round-Trip + 3 Manual Save Slots + Title Slot Picker
	main_node._on_hud_pause_requested()
	await process_frame
	assert_true(main_node.pause_settings.visible, "PauseSettingsModal opens")
	assert_eq(main_node.pause_settings.settings_content.get_tab_count(), 5, "PauseSettings exposes all 5 GameSettingsV3 tabs")
	GameSettingsV3.render_clarity_scale = 1.25
	GameSettingsV3.battle_anim_speed = 1.5
	var kb_r: Dictionary = GameSettingsV3.rebind_key("interact", KEY_G, false)
	assert_true(bool(kb_r.get("ok", false)), "GameSettingsV3 custom keybind interact -> G succeeds")
	assert_eq(GameSettingsV3.save_settings(TEST_V3_SETTINGS_PATH), OK, "GameSettingsV3 saves atomically")
	GameSettingsV3.reset_defaults()
	assert_true(GameSettingsV3.load_settings(TEST_V3_SETTINGS_PATH), "GameSettingsV3 reloads atomically")
	assert_true(is_equal_approx(GameSettingsV3.render_clarity_scale, 1.25), "Clarity 125%% persisted")
	assert_true(is_equal_approx(GameSettingsV3.battle_anim_speed, 1.5), "Battle speed 1.5x persisted")
	assert_eq(GameSettingsV3.get_keybind("interact"), KEY_G, "Custom interact keybind persisted")

	# 3 Manual Save Slots round-trip via PauseSettings signals
	main_node.p_state.shards = 777
	main_node.pause_settings.save_slot_requested.emit(1)
	main_node.p_state.shards = 888
	main_node.pause_settings.save_slot_requested.emit(2)
	main_node.p_state.shards = 999
	main_node.pause_settings.save_slot_requested.emit(3)
	main_node.pause_settings._close()
	await process_frame
	assert_eq(main_node.is_world_movement_blocked(), false, "Zero freeze after closing PauseSettingsModal")

	var sums: Array[Dictionary] = main_node.p_state.get_all_slot_summaries()
	assert_eq(sums.size(), 4, "Autosave + 3 Manual Save Slots = 4 summaries")
	assert_eq(int(sums[1].get("shards", 0)), 777, "Slot 1 summary preserves shards=777")
	assert_eq(int(sums[2].get("shards", 0)), 888, "Slot 2 summary preserves shards=888")
	assert_eq(int(sums[3].get("shards", 0)), 999, "Slot 3 summary preserves shards=999")

	main_node._on_load_save_slot_requested(2)
	await process_frame
	assert_eq(main_node.p_state.shards, 888, "Loading Slot 2 restores exact game state (shards=888)")
	assert_eq(main_node.p_state.current_area, "deep_ch01_a", "Loading Slot 2 restores Deep-Sector map")
	assert_eq(main_node.is_world_movement_blocked(), false, "Zero freeze after loading Save Slot 2")

	main_node.show_title()
	await process_frame
	assert_true(main_node.title_overlay.visible, "TitleOverlay displays cleanly with populated 3-slot save picker")
	main_node.queue_free()
	await process_frame
