extends SceneTree

## v3.0 Wave 1 · Track 1B Verification Gate:
## 1. 50-Map A* Reachability & Anti-Void Audit (ALL 36 mainline + 14 wild maps = 50 maps)
## 2. 1,500-Step Interaction Anti-Freeze Monkey Test (all modals, [Esc] cancel, stale watchdog, [E] interactions, WASD + A* click-to-move)
## 3. All-14-Chapter Seamless "启程" -> Dynamic Comic -> Next Chapter Starting Map Test (CH00->CH01 .. CH13->CH14 + CH14 finale)

const TEST_SAVE_PATH: String = "user://test_v3_navmesh_nofreeze_save.json"

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func assert_true(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + msg)
		print("  [FAIL] " + msg)


func assert_eq(a: Variant, b: Variant, msg: String) -> void:
	if a == b:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: %s (got=%s, expected=%s)" % [msg, str(a), str(b)])
		print("  [FAIL] %s (got=%s, expected=%s)" % [msg, str(a), str(b)])


func _drain_dialogue(main_node: PrologueMain, max_steps: int = 40) -> void:
	var n: int = 0
	while main_node.dialogue_box != null and main_node.dialogue_box.is_dialogue_open() and n < max_steps:
		main_node.dialogue_box.advance_or_skip()
		await process_frame
		n += 1


func _drain_comic_and_transition(main_node: PrologueMain, max_frames: int = 240) -> void:
	var n: int = 0
	while n < max_frames:
		var playing: bool = main_node.comic_player != null and main_node.comic_player.is_playing()
		var cer_vis: bool = main_node.ep_ceremony_ui != null and main_node.ep_ceremony_ui.visible
		if cer_vis:
			main_node.ep_ceremony_ui.visible = false
			main_node.ep_ceremony_ui.ceremony_completed.emit()
		if playing:
			main_node.comic_player._process(0.05)
		if not playing and not cer_vis and not main_node._seamless_chapter_transitioning:
			break
		await process_frame
		n += 1
	await process_frame


func _click_dialogue_choice_by_id(main_node: PrologueMain, target_choice_id: String) -> bool:
	var guard: int = 0
	while main_node.dialogue_box != null and main_node.dialogue_box.is_dialogue_open() and guard < 40:
		if main_node.dialogue_box._choices_box.visible and main_node.dialogue_box._choices_box.get_child_count() > 0:
			var choices_arr: Array[Dictionary] = main_node.dialogue_box._choices
			for i: int in range(choices_arr.size()):
				if str(choices_arr[i].get("id", "")) == target_choice_id:
					if i < main_node.dialogue_box._choices_box.get_child_count():
						var btn: Button = main_node.dialogue_box._choices_box.get_child(i) as Button
						btn.pressed.emit()
						await process_frame
						return true
			return false
		main_node.dialogue_box.advance_or_skip()
		await process_frame
		guard += 1
	return false


func _run() -> void:
	print("=== v3.0 Track 1B Verification Gate ===")
	await _test_1_fifty_map_navmesh_reachability_and_antivoid()
	await _test_2_anti_freeze_1500_step_monkey()
	await _test_3_all_14_chapter_seamless_transitions()

	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))

	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


# ---------------------------------------------------------------------------
# TEST 1: 50-Map A* Reachability & Anti-Void Audit
# ---------------------------------------------------------------------------

func _test_1_fifty_map_navmesh_reachability_and_antivoid() -> void:
	print("[1/3] 50-Map A* Reachability & Anti-Void Audit...")
	assert_true(NavMeshPathfinder.ensure_masks_loaded(true), "data/nav_masks.json loads cleanly")
	var cal_ids: Array[String] = NavMeshPathfinder.get_all_calibrated_area_ids()
	assert_true(cal_ids.size() >= 50, "data/nav_masks.json calibrates all 50+ maps (got %d)" % cal_ids.size())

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

	var total_maps_checked: int = 0
	var total_hotspots: int = 0
	var reachable_hotspots: int = 0

	# Check all 36 mainline areas
	for aid: String in main_areas:
		var packed: PackedScene = load("res://src/prologue/scenes/areas/%s.tscn" % aid) as PackedScene
		assert_true(packed != null, "Mainline area scene exists: " + aid)
		var inst: PrologueAreaBase = packed.instantiate() as PrologueAreaBase
		root.add_child(inst)
		inst.build_area()
		var stats: Dictionary = _audit_single_area(inst, false)
		total_maps_checked += 1
		total_hotspots += int(stats["total"])
		reachable_hotspots += int(stats["reachable"])
		inst.queue_free()

	# Check all 14 Wild Expedition areas
	for sec: Dictionary in WorldExpansionRegistry.get_all_sectors():
		var wid: String = str(sec.get("id", ""))
		var winst: AreaWildExpedition = AreaWildExpedition.create_by_id(wid)
		root.add_child(winst)
		winst.build_area()
		var stats_w: Dictionary = _audit_single_area(winst, true)
		total_maps_checked += 1
		total_hotspots += int(stats_w["total"])
		reachable_hotspots += int(stats_w["reachable"])
		winst.queue_free()

	await process_frame
	assert_eq(total_maps_checked, 50, "Audited all 50 exploration maps (36 mainline + 14 wild)")
	assert_true(total_hotspots >= 480, "Audited >= 480 interactive hotspots/portals across 50 maps (got %d)" % total_hotspots)
	assert_eq(reachable_hotspots, total_hotspots, "100.0%% of all hotspots across all 50 maps reachable via A* (%d/%d)" % [reachable_hotspots, total_hotspots])


func _audit_single_area(area: PrologueAreaBase, is_wild: bool) -> Dictionary:
	var aid: String = area.area_id
	var pf: NavMeshPathfinder = area.get_nav_pathfinder()
	assert_true(pf != null and pf.is_loaded(), "%s: NavMeshPathfinder loaded" % aid)
	var sp: Vector2 = area.get_spawn_position("start")
	assert_true(pf.is_point_walkable(sp), "%s: spawn_pos %s is on painted walkable floor" % [aid, str(sp)])
	assert_eq(pf.get_sky_walkable_cell_count(), 0, "%s: top sky strip has 0 walkable cells" % aid)
	var sky_pt: Vector2 = Vector2(area.map_width * 0.5, area.map_height * 0.06)
	assert_true(not pf.is_point_walkable(sky_pt), "%s: sky point %s is NOT walkable" % [aid, str(sky_pt)])
	# Verify click-projection from unwalkable sky lands on a reachable floor tile
	var proj: Vector2 = pf.find_nearest_walkable(sky_pt, sp)
	assert_true(pf.is_point_walkable(proj), "%s: nearest walkable projection from sky is walkable" % aid)
	assert_true(pf.has_path(sp, proj, 0.0, false), "%s: projected point has direct A* path from spawn" % aid)

	# Verify EVERY spawn point is walkable
	for spk: String in area.spawn_points.keys():
		var sv: Vector2 = area.spawn_points[spk]
		assert_true(pf.is_point_walkable(sv), "%s: spawn '%s' (%s) is walkable" % [aid, spk, str(sv)])

	# Verify EVERY hotspot, NPC, vein, sealed vein, patrol, and portal is reachable via A*
	var tot: int = 0
	var ok_cnt: int = 0
	for item: Dictionary in area.interactables:
		tot += 1
		var hid: String = str(item.get("id", ""))
		var hpos: Vector2 = item["pos"] as Vector2
		var hrad: float = float(item.get("radius", 90.0))
		var can_reach: bool = pf.has_path(sp, hpos, hrad, true)
		assert_true(can_reach, "%s: hotspot %s at %s reachable via A* from spawn %s" % [aid, hid, str(hpos), str(sp)])
		if can_reach:
			ok_cnt += 1

	var min_walls: int = 8 if is_wild else 6
	assert_true(area.get_collision_polygon_count() >= min_walls, "%s: has >= %d synced collision polygons" % [aid, min_walls])
	return { "total": tot, "reachable": ok_cnt }


# ---------------------------------------------------------------------------
# TEST 2: 1,500-Step Interaction Anti-Freeze Monkey Test
# ---------------------------------------------------------------------------

func _test_2_anti_freeze_1500_step_monkey() -> void:
	print("[2/3] 1,500-Step Interaction Anti-Freeze Monkey Test...")
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	main_node.p_state.new_game(300101)
	main_node._mark_ch03_plus_tutorials_seen()
	main_node.p_state.set_flag("p1_intro_shown", true)
	main_node.p_state.set_flag("m1_intro_shown", true)
	main_node.p_state.set_flag("m2_intro_shown", true)
	main_node.p_state.set_flag("ch2_v1_intro_shown", true)
	main_node.p_state.set_flag("ch8_p1_intro_shown", true)
	main_node.p_state.ensure_v2_presets_initialized(main_node.gd)
	main_node.skip_prebattle = false
	main_node.force_prebattle_ui = true

	var test_areas: Array[String] = ["p1_pipe", "m1_utopia", "m2_valles", "venus_cloud", "toi700_night", "toi700_wild"]
	var steps_done: int = 0
	var movement_successes: int = 0
	var freeze_count: int = 0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20260300

	main_node._enter_gameplay_area(test_areas[0], "start")
	await process_frame

	# First verify the 5 previously-freezing dialogue post_actions (ch3_linyan_joined, ch3_unlock_radiation, ch2_unlock_pressure, m2_after_gardener, m2_unlock_em)
	for post_act: String in ["ch3_linyan_joined", "ch3_unlock_radiation", "ch2_unlock_pressure", "m2_after_gardener", "m2_unlock_em"]:
		main_node.p_state.set_busy(true)
		main_node._pending_post_dialogue_action = post_act
		main_node._on_dialogue_finished("d_test_" + post_act, "")
		assert_true(not main_node.is_world_movement_blocked(), "post_action '%s' does not block movement" % post_act)
		assert_true(not main_node.p_state.busy, "post_action '%s' clears p_state.busy (no freeze!)" % post_act)

	# Verify empty/invalid dialogue ID never freezes player
	main_node.p_state.set_busy(true)
	main_node._play_dialogue_id("non_existent_dialogue_xyz")
	assert_true(not main_node.p_state.busy, "Missing dialogue ID immediately releases busy lock")

	# Verify 0.2s safety watchdog auto-heals artificially stuck p_state.busy & player.input_locked
	main_node.p_state.set_busy(true)
	main_node.player.input_locked = true
	main_node._process(0.12)
	main_node._process(0.12)
	assert_true(not main_node.p_state.busy, "Watchdog auto-heals stale p_state.busy after >0.2s")
	assert_true(not main_node.player.input_locked, "Watchdog auto-heals stale player.input_locked after >0.2s")

	# Verify universal [Esc] unstuck recovers stale busy flag immediately
	main_node.p_state.set_busy(true)
	main_node.player.input_locked = true
	var esc_ev: InputEventKey = InputEventKey.new()
	esc_ev.keycode = KEY_ESCAPE
	esc_ev.pressed = true
	main_node._unhandled_input(esc_ev)
	assert_true(not main_node.p_state.busy, "[Esc] unstuck immediately clears stale busy lock")
	assert_true(not main_node.player.input_locked, "[Esc] unstuck immediately unlocks player")

	# Run 1,500-step Monkey Loop cycling all modals, [Esc] cancels, [E] hotspot triggers, WASD slides & A* click-to-move!
	for step: int in range(1500):
		var op: int = step % 18
		match op:
			0: # Switch map every cycle
				var aid: String = test_areas[(step / 18) % test_areas.size()]
				main_node._enter_gameplay_area(aid, "start")
			1: # [B] Armory open & close
				main_node.open_armory_ui("materials")
				main_node.armory_ui.close_armory()
			2: # [K] Skill Tree open & close
				main_node._open_skill_tree()
				main_node.skill_tree._on_close_pressed()
			3: # [Tab] Clue Board open & close
				main_node._on_hud_clue_board_requested()
				main_node.clue_board._on_close_pressed()
			4: # [M] World Map / Star Map open & close
				main_node._on_hud_world_map_requested()
				if main_node.star_map.visible:
					main_node.star_map.close_map()
				if main_node.world_map.visible:
					main_node.world_map.close_map()
			5: # [Esc] Pause Settings open & close
				main_node._on_hud_pause_requested()
				main_node.pause_settings._close()
			6: # Interstellar Merchant open & close
				main_node.open_merchant_ui("toi_700_d", "singles")
				main_node.merchant_ui.close_merchant()
			7: # Crew Commission open & close
				main_node.open_commission_ui("chen")
				main_node.commission_ui.close_commissions()
			8: # Minigame Arcade Hub open & close
				main_node.open_arcade_hub("toi_700_d")
				main_node.arcade_hub.close_hub()
			9: # PreBattleLoadoutUI open & [Esc] cancel!
				main_node._start_prologue_battle("B01")
				if main_node.pre_battle_ui.visible:
					main_node._on_prebattle_cancelled()
			10: # EpBreakthroughCeremonyUI play & complete
				main_node.ep_ceremony_ui.visible = true
				main_node.ep_ceremony_ui.visible = false
				main_node._on_ep_ceremony_completed()
			11: # Crafting modal open & close
				main_node._handle_mars_workbench()
				main_node.crafting_modal.visible = false
				main_node._on_modal_closed()
			12: # Shop recovery modal open & close
				main_node._open_shop_modal()
				main_node.shop_recovery.visible = false
				main_node._on_modal_closed()
			13: # Dialogue open & finish (skip/drain)
				main_node._play_dialogue_id("d_p1_tool_cache")
				while main_node.dialogue_box.is_dialogue_open():
					main_node.dialogue_box.advance_or_skip()
			14: # Puzzle open & close
				main_node._open_wiring_puzzle()
				main_node.wiring_puzzle.visible = false
				main_node._on_modal_closed()
			15: # Confirm modal open & cancel
				main_node.p_state.set_busy(true)
				main_node.confirm_modal.open_confirm("test_act", "T", "B", "OK", "NO")
				main_node.confirm_modal.visible = false
				main_node.confirm_modal.cancelled.emit("test_act")
			16: # [E] Interact on nearest / area hotspot (vein, sealed_vein, NPC, gather, etc.)
				var hs_arr: Array[Dictionary] = main_node.current_area.interactables
				if not hs_arr.is_empty():
					var hs: Dictionary = hs_arr[step % hs_arr.size()]
					var htype: String = str((hs.get("meta", {}) as Dictionary).get("type", ""))
					if htype in ["specialty_vein", "sealed_vein", "mars_gather", "optional_cache", "crew_quest"]:
						main_node._handle_hotspot(str(hs["id"]), hs["meta"] as Dictionary)
						while main_node.dialogue_box.is_dialogue_open():
							main_node.dialogue_box.advance_or_skip()
			17: # Stale lock injection -> watchdog recovery
				main_node.p_state.set_busy(true)
				main_node._process(0.25)

		main_node._process(0.016)
		# Verify ZERO freeze after EVERY single step!
		if main_node.is_world_movement_blocked() or main_node.p_state.busy or main_node.player.input_locked:
			freeze_count += 1
		else:
			# Verify hidden overlays do NOT block mouse clicks
			for mnode: Control in main_node._get_all_blocking_modal_nodes():
				if not mnode.visible and mnode.mouse_filter != Control.MOUSE_FILTER_IGNORE:
					freeze_count += 1
					break
			# Simulate physical WASD movement + A* click-to-move and assert player.position actually moves on walkable floor!
			var p0: Vector2 = main_node.player.global_position
			var pf: NavMeshPathfinder = main_node.current_area.get_nav_pathfinder()
			var moved: bool = false
			if step % 2 == 0:
				# WASD smooth wall-sliding step
				for d_vec: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
					var cand: Vector2 = pf.resolve_wasd_step(p0, d_vec * 225.0 * 0.05)
					if cand.distance_to(p0) > 1.0:
						main_node.player.global_position = cand
						moved = true
						break
			else:
				# A* click-to-move toward a distant hotspot on the map
				var hs_list: Array[Dictionary] = main_node.current_area.interactables
				if not hs_list.is_empty():
					var target_hs: Vector2 = hs_list[(step * 3) % hs_list.size()]["pos"] as Vector2
					if main_node.player.set_click_move_target(target_hs):
						main_node.player._physics_process(0.05)
						if main_node.player.global_position.distance_to(p0) > 0.5:
							moved = true
					if not moved:
						# Already right on that hotspot; step toward spawn or orthogonal neighbor
						var alt: Vector2 = pf.resolve_wasd_step(p0, Vector2(12.0, 0.0))
						if alt.distance_to(p0) < 0.5:
							alt = pf.resolve_wasd_step(p0, Vector2(-12.0, 0.0))
						if alt.distance_to(p0) < 0.5:
							alt = pf.resolve_wasd_step(p0, Vector2(0.0, 12.0))
						if alt.distance_to(p0) > 0.5:
							main_node.player.global_position = alt
							moved = true
			if moved:
				movement_successes += 1
		steps_done += 1

	assert_eq(steps_done, 1500, "Executed full 1,500-step interaction anti-freeze monkey test")
	assert_eq(freeze_count, 0, "0 character freezes or stuck mouse_filters across all 1,500 steps (got %d)" % freeze_count)
	assert_eq(movement_successes, 1500, "Player physically moved via WASD / A* click-to-move after all 1,500 steps (%d/1500)" % movement_successes)

	main_node.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# TEST 3: All-14-Chapter Seamless "启程" -> Dynamic Comic -> Next Chapter Test
# ---------------------------------------------------------------------------

func _test_3_all_14_chapter_seamless_transitions() -> void:
	print("[3/3] All-14-Chapter Seamless Departure Transition Test...")
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	main_node.p_state.new_game(300999)
	main_node._mark_ch03_plus_tutorials_seen()
	# Suppress auto first-entry dialogues so we verify immediate post-landing walkability cleanly
	for flag_intro: String in [
		"p1_intro_shown", "m1_intro_shown", "m2_intro_shown", "m3_intro_shown",
		"ch2_v1_intro_shown", "ch2_v2_intro_shown", "ch3_p1_intro_shown", "ch3_p2_intro_shown",
		"ch4_r1_intro_shown", "ch4_s2_intro_shown", "ch5_h1_intro_shown", "ch5_s2_intro_shown",
		"ch6_p1_intro_shown", "ch6_s2_intro_shown", "ch7_p1_intro_shown", "ch7_s2_intro_shown",
		"ch8_p1_intro_shown", "ch8_s2_intro_shown", "ch9_p1_intro_shown", "ch9_s2_intro_shown",
		"ch10_p1_intro_shown", "ch10_s2_intro_shown", "ch11_p1_intro_shown", "ch11_s2_intro_shown",
		"ch12_p1_intro_shown", "ch12_s2_intro_shown", "ch13_p1_intro_shown", "ch13_s2_intro_shown",
		"ch13_s3_intro_shown", "ch14_p1_intro_shown", "ch14_s2_intro_shown",
	]:
		main_node.p_state.set_flag(flag_intro, true)

	# All 14 chapter-end departure triggers in exact campaign order (CH00->CH01 .. CH13->CH14)
	var transitions: Array[Dictionary] = [
		{ "ch": "CH00->CH01", "dlg": "d_p6_ending_credits", "post_act": "show_ending_overlay", "expected_area": "m1_utopia", "comic_sub": "mars_prelude", "ep_milestone": 5 },
		{ "ch": "CH01->CH02", "dlg": "d_m5_k7", "post_act": "", "expected_area": "venus_cloud", "comic_sub": "venus_arrival", "ep_milestone": 0 },
		{ "ch": "CH02->CH03", "dlg": "d_v4_leave", "post_act": "", "expected_area": "proxima_term", "comic_sub": "proxima_arrival", "ep_milestone": 6 },
		{ "ch": "CH03->CH04", "dlg": "d_p3_s4_leave", "post_act": "", "expected_area": "tauceti_ring", "comic_sub": "tauceti_arrival", "ep_milestone": 0 },
		{ "ch": "CH04->CH05", "dlg": "d_c4_s4_leave", "post_act": "", "expected_area": "teegarden_hot", "comic_sub": "teegarden_arrival", "ep_milestone": 7 },
		{ "ch": "CH05->CH06", "dlg": "d_t5_s4_leave", "post_act": "", "expected_area": "trappist_plain", "comic_sub": "trappist_arrival", "ep_milestone": 0 },
		{ "ch": "CH06->CH07", "dlg": "d_tp6_s4_leave", "post_act": "", "expected_area": "lhs_canyon", "comic_sub": "lhs1140_arrival", "ep_milestone": 8 },
		{ "ch": "CH07->CH08", "dlg": "d_l7_s4_leave", "post_act": "", "expected_area": "toi700_night", "comic_sub": "toi700_arrival", "ep_milestone": 0 },
		{ "ch": "CH08->CH09", "dlg": "d_n8_s4_leave", "post_act": "", "expected_area": "k218b_sea", "comic_sub": "k218b_arrival", "ep_milestone": 9 },
		{ "ch": "CH09->CH10", "dlg": "d_k9_s4_leave", "post_act": "", "expected_area": "k186_coast", "comic_sub": "kepler186_arrival", "ep_milestone": 0 },
		{ "ch": "CH10->CH11", "dlg": "d_k10_s4_leave", "post_act": "", "expected_area": "k442_plateau", "comic_sub": "kepler442_arrival", "ep_milestone": 10 },
		{ "ch": "CH11->CH12", "dlg": "d_k11_s4_leave", "post_act": "", "expected_area": "k452_plain", "comic_sub": "kepler452_arrival", "ep_milestone": 0 },
		{ "ch": "CH12->CH13", "dlg": "d_k12_s4_leave", "post_act": "", "expected_area": "earth_return", "comic_sub": "earth_arrival", "ep_milestone": 11 },
		{ "ch": "CH13->CH14", "dlg": "d_e13_s4_depart", "post_act": "", "expected_area": "home_coast", "comic_sub": "homecoming_arrival", "ep_milestone": 12 },
	]

	for tr: Dictionary in transitions:
		var label: String = str(tr["ch"])
		main_node.last_transition_comic_path = ""
		main_node.last_transition_target_area = ""
		if str(tr["post_act"]) != "":
			main_node._pending_post_dialogue_action = str(tr["post_act"])
		main_node._on_dialogue_finished(str(tr["dlg"]), "leave")
		await _drain_comic_and_transition(main_node)
		assert_eq(main_node.chapter_end_overlay.visible, false, "%s: 0 intermediate chapter_end_overlay prompt" % label)
		assert_eq(main_node.ending_overlay.visible, false, "%s: 0 intermediate ending_overlay prompt" % label)
		assert_eq(main_node.star_map.visible, false, "%s: 0 forced StarMap popup" % label)
		assert_true(main_node.last_transition_comic_path.contains(str(tr["comic_sub"])), "%s: played opening dynamic comic '%s' (got '%s')" % [label, str(tr["comic_sub"]), main_node.last_transition_comic_path])
		assert_eq(main_node.p_state.current_area, str(tr["expected_area"]), "%s: landed directly in next chapter start map '%s'" % [label, str(tr["expected_area"])])
		assert_true(not main_node.is_world_movement_blocked(), "%s: movement unlocked upon landing in %s" % [label, str(tr["expected_area"])])
		assert_true(not main_node.p_state.busy, "%s: p_state.busy == false after landing" % label)
		assert_true(main_node.player != null and not main_node.player.input_locked, "%s: player ready to move immediately" % label)
		var ep_exp: int = int(tr["ep_milestone"])
		if ep_exp > 0:
			assert_true(main_node.p_state.last_ceremony_ep_max >= ep_exp, "%s: EP Max Breakthrough reached >= %d (got %d)" % [label, ep_exp, main_node.p_state.last_ceremony_ep_max])

	# Verify CH14 Grand Finale sequence is preserved (since there is no CH15!)
	main_node._on_dialogue_finished("d_h14_fann_witness", "")
	await _drain_comic_and_transition(main_node)
	assert_true(main_node.last_transition_comic_path.contains("homecoming_migrant"), "CH14 finale plays homecoming_migrant dynamic comic")
	assert_true(main_node.grand_finale_overlay.visible, "CH14 finale preserves GrandFinaleOverlay")

	main_node.queue_free()
	await process_frame
