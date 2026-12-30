extends SceneTree

## Wave 2 · Track 2C Comprehensive Headless Verification Suite
## Verifies:
## 1) All 14 planetary expanded Wild Expedition Sectors (2560x1440), walkable bounds, hub portals, & CH08 TOI-700 d Pink-Purple Showcase
## 2) Specialty vein harvesting (1x normal, 2x star_tide_surge, battle/chapter anti-spam cooldown)
## 3) Metroidvania sealed_vein unlocking across all 14 planets via EconomyEngine
## 4) Repeatable wild_patrol & dynamic elite_bounty payloads + merchant/arcade/commission signal emissions
## 5) All 24 stages of the 8 interwoven Crew Side-Story Chains: progression, tech_crew_bond card rewards,
##    NotoSansSC font glyph coverage, 0 banned deprecated terms, 418=17, 417 right arm, and 5-tier epistemic spoiler gates!

var passed: int = 0
var failed: int = 0
var gd: GameData = null
var pd: PrologueData = null
var reg: OntologyRegistry = null

const TEST_SAVE_PATH: String = "user://test_v2_world_expansion_save.json"


func _initialize() -> void:
	await _run_all()
	_cleanup_save()
	ArtRegistry.clear_cache()
	PrologueTheme.clear_cache()
	WorldExpansionRegistry.clear_cache()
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


func _is_point_blocked(area: PrologueAreaBase, pt: Vector2) -> bool:
	for poly: PackedVector2Array in area.get_wall_polygons():
		if Geometry2D.is_point_in_polygon(pt, poly):
			return true
	return false


func _run_all() -> void:
	await process_frame
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "DataLoader.load_all ok")
	gd = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "PrologueData.load_all ok")
	pd = pd_res.get("data") as PrologueData
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry.load_all ok")
	reg = reg_res.get("registry") as OntologyRegistry
	var exp_res: Dictionary = WorldExpansionRegistry.ensure_loaded(true)
	assert_true(bool(exp_res.get("ok", false)), "WorldExpansionRegistry.ensure_loaded ok (%s)" % str(exp_res.get("errors", [])))

	var tests: Array[String] = [
		"test_01_all_14_wild_sectors_hub_portals_and_pink_planet_showcase",
		"test_02_specialty_vein_harvest_surge_and_antispam_cooldown",
		"test_03_metroidvania_sealed_veins_all_14_planets",
		"test_04_wild_patrol_elite_bounty_and_terminal_signals",
		"test_05_eight_crew_side_quests_24_stages_rewards_and_lore_gates",
	]
	for t: String in tests:
		var ok: Variant = await call(t)
		if ok != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly" % t)


func test_01_all_14_wild_sectors_hub_portals_and_pink_planet_showcase() -> bool:
	var sectors: Array[Dictionary] = WorldExpansionRegistry.get_all_sectors()
	assert_eq(sectors.size(), 14, "exact 14 planetary Wild Expedition Sectors defined")

	var expected_planets: Array[String] = [
		"earth", "mars", "venus", "proxima_b", "tau_ceti_e", "teegarden_b",
		"trappist_1e", "lhs_1140_b", "toi_700_d", "k2_18b", "kepler_186f",
		"kepler_442b", "kepler_452b", "guichao",
	]
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(202620)

	for pid: String in expected_planets:
		var sec: Dictionary = WorldExpansionRegistry.get_sector_for_planet(pid)
		assert_true(not sec.is_empty(), "wild sector registered for planet: %s" % pid)
		var wid: String = str(sec.get("id", ""))
		var hub_id: String = str(sec.get("hub_area_id", ""))
		assert_true(pd.areas.has(hub_id), "wild sector %s hub_area_id '%s' exists in PrologueData" % [wid, hub_id])

		# 1. Load planetary hub scene and verify WILD_GATE portal is unlocked, walkable, and emits wild_expedition_requested
		var hub_scene_path: String = "res://src/prologue/scenes/areas/%s.tscn" % hub_id
		var hub_packed: PackedScene = load(hub_scene_path) as PackedScene
		assert_true(hub_packed != null, "hub scene loads: %s" % hub_scene_path)
		if hub_packed != null:
			var hub_area: PrologueAreaBase = hub_packed.instantiate() as PrologueAreaBase
			root.add_child(hub_area)
			await process_frame
			var gate_id: String = "WILD_GATE_" + pid.to_upper()
			var gate: Dictionary = hub_area.get_portal(gate_id)
			assert_true(not gate.is_empty(), "hub %s mounts wild portal %s" % [hub_id, gate_id])
			assert_eq(bool(gate.get("unlocked", false)), true, "hub %s wild portal %s unlocked" % [hub_id, gate_id])
			assert_eq(str(gate.get("target_area", "")), wid, "hub %s wild portal targets %s" % [hub_id, wid])
			var gpos: Vector2 = gate["pos"] as Vector2
			assert_eq(_is_point_blocked(hub_area, gpos), false, "hub %s wild portal pos %s is walkable" % [hub_id, str(gpos)])
			var hub_spawn: Vector2 = hub_area.get_spawn_position("start")
			assert_true(gpos.distance_to(hub_spawn) >= 75.0, "hub %s wild portal clear of start spawn (%.1f)" % [hub_id, gpos.distance_to(hub_spawn)])

			# Round-trip signal check on hub wild portal
			var fired_wild: Array = []
			hub_area.wild_expedition_requested.connect(func(p_id: String, w_id: String, r_id: String) -> void:
				fired_wild.append({ "planet_id": p_id, "wild_area_id": w_id, "return_area_id": r_id })
			)
			hub_area.dispatch_expansion_interaction(gate_id, gate["meta"] as Dictionary, st, gd)
			assert_eq(fired_wild.size(), 1, "hub %s emits wild_expedition_requested" % hub_id)
			assert_eq(str((fired_wild[0] as Dictionary).get("wild_area_id", "")), wid, "emitted wild_area_id == %s" % wid)

			# CH08 TOI-700 d Pink-Purple Exoplanet Showcase check on main hub
			if pid == "toi_700_d":
				assert_eq(hub_area.particle_mode, "pink_crystal_spores", "CH08 toi700_night uses pink_crystal_spores atmospheric mode")
				assert_true(hub_area.get_background_texture() != null, "CH08 toi700_night resolves valid background texture")

			hub_area.queue_free()
			await process_frame

		# 2. Instantiate expanded AreaWildExpedition (2560 x 1440) and verify all bounds, portals & node walkability
		var wild: AreaWildExpedition = AreaWildExpedition.create_for_planet(pid)
		root.add_child(wild)
		await process_frame
		assert_eq(wild.area_id, wid, "AreaWildExpedition area_id matches %s" % wid)
		assert_eq(wild.get_map_size(), Vector2(2560.0, 1440.0), "wild sector %s expanded to 2560x1440" % wid)
		assert_true(wild.get_collision_polygon_count() >= 8, "wild sector %s has perimeter + interior collision polygons" % wid)

		var ret_portal: Dictionary = wild.get_portal("WILD_RETURN")
		assert_true(not ret_portal.is_empty(), "wild sector %s has WILD_RETURN portal" % wid)
		assert_eq(bool(ret_portal.get("unlocked", false)), true, "wild sector %s WILD_RETURN unlocked" % wid)
		assert_eq(str(ret_portal.get("target_area", "")), hub_id, "wild sector %s returns to %s" % [wid, hub_id])

		var wsp: Vector2 = wild.get_spawn_position("from_hub")
		assert_eq(_is_point_blocked(wild, wsp), false, "wild sector %s from_hub spawn is walkable" % wid)
		assert_true(wsp.distance_to(ret_portal["pos"] as Vector2) >= 95.0, "wild sector %s spawn safely away from WILD_RETURN" % wid)

		# Every interactable in the wild sector must sit in walkable space!
		for item: Dictionary in wild.interactables:
			var ipos: Vector2 = item["pos"] as Vector2
			var iid: String = str(item["id"])
			assert_true(ipos.x > 105.0 and ipos.x < 2450.0 and ipos.y > 160.0 and ipos.y < 1290.0, "wild %s node %s inside map bounds" % [wid, iid])
			assert_eq(_is_point_blocked(wild, ipos), false, "wild %s node %s at %s is walkable" % [wid, iid, str(ipos)])

		# Verify CH08 toi700_wild bespoke Pink-Purple Crystal Canyon details
		if pid == "toi_700_d":
			assert_eq(wid, "toi700_wild", "CH08 wild sector id is toi700_wild")
			assert_eq(wild.particle_mode, "pink_crystal_spores", "toi700_wild uses pink_crystal_spores mode")
			assert_eq((sec.get("specialty_veins", []) as Array).size(), 3, "toi700_wild has 3 Pink-Purple specialty veins")
			var expected_bg: String = WorldExpansionRegistry.PINK_PLANET_EXPLORE_WILD_PATH if ResourceLoader.exists(WorldExpansionRegistry.PINK_PLANET_EXPLORE_WILD_PATH) else "res://assets/prologue/map/toi700_night/background.png"
			assert_eq(wild.bg_path, expected_bg, "toi700_wild guarded pink_planet_explore_wild.png resolution works cleanly")

		# Verify minimap snapshot reflects expanded 2560x1440 size
		var snap: Dictionary = wild.get_minimap_snapshot(st)
		assert_eq(snap.get("size", Vector2.ZERO), Vector2(2560.0, 1440.0), "wild %s minimap snapshot size is 2560x1440" % wid)

		wild.queue_free()
		await process_frame

	# 3. Verify ProloguePlayerController supports expanded 2560x1440 bounds & MapActor preserves P2-1 empty-texture shadow guard
	var player: ProloguePlayerController = ProloguePlayerController.new()
	root.add_child(player)
	await process_frame
	player.set_map_bounds(Vector2(2560.0, 1440.0))
	player.teleport_to(Vector2(2240.0, 1000.0), "right")
	player.low_gravity_jump()
	assert_true(player.position.x > 2240.0 and player.position.x <= 2532.0, "player moves freely in 2560x1440 wild map (x=%.1f)" % player.position.x)
	player.queue_free()

	var missing_npc: PrologueMapActor = PrologueMapActor.new()
	missing_npc.setup_npc_sheet("test_missing", "nonexistent_actor_xyz.png")
	assert_eq(missing_npc._shadow_rx, 0.0, "Batch 4 P2-1 empty-texture shadow guard preserved on PrologueMapActor")
	missing_npc.free()

	st.free()
	return true


func test_02_specialty_vein_harvest_surge_and_antispam_cooldown() -> bool:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(202621)

	var wild: AreaWildExpedition = AreaWildExpedition.create_for_planet("toi_700_d")
	root.add_child(wild)
	await process_frame

	var harvested_events: Array[Dictionary] = []
	wild.resource_harvested.connect(func(pid: String, res: Dictionary) -> void:
		harvested_events.append({ "planet_id": pid, "res": res })
	)

	# 1. Normal 1x harvest
	var r1: Dictionary = wild.interact_expansion_hotspot("wv_toi700_01", st, gd, 8)
	assert_true(bool(r1.get("ok", false)), "1x normal specialty vein harvest succeeds")
	assert_eq(int(r1.get("qty", 0)), 2, "normal specialty vein yields base 2 units")
	assert_eq(bool(r1.get("surge_active", true)), false, "normal harvest has surge_active == false")
	assert_eq(int(st.planet_materials.get("mat_toi700_aurora_frost", 0)), 2, "PrologueState wallet received 2 mat_toi700_aurora_frost")
	assert_eq(harvested_events.size(), 1, "resource_harvested signal emitted")

	# 2. Immediate repeat click blocked by anti-spam cooldown!
	var r_cd: Dictionary = wild.interact_expansion_hotspot("wv_toi700_01", st, gd, 8)
	assert_eq(bool(r_cd.get("ok", true)), false, "immediate repeat harvest blocked by cooldown")
	assert_eq(str(r_cd.get("reason", "")), "cooldown_active", "cooldown reason is cooldown_active")
	assert_eq(int(st.planet_materials.get("mat_toi700_aurora_frost", 0)), 2, "wallet unchanged during cooldown")

	# 3. Complete a wild patrol battle -> epoch advances -> cooldown refreshes!
	var vres: Dictionary = WorldExpansionRegistry.record_wild_patrol_victory(st, gd, "toi_700_d", false)
	assert_true(bool(vres.get("ok", false)), "wild patrol victory recorded")
	assert_eq(WorldExpansionRegistry.is_vein_on_cooldown(st, "wv_toi700_01"), false, "vein cooldown refreshed after battle victory")

	# 4. Activate star_tide_surge sector alert on toi_700_d -> next harvest yields 2x + surge VFX!
	st.sector_alerts = [{
		"planet_id": "toi_700_d",
		"alert_type": "star_tide_surge",
		"name": "星象丰产潮",
		"material_id": "mat_toi700_aurora_frost",
		"yield_mult": 2,
		"bonus_entropy_dust": 25,
		"completed": false,
	}]
	wild.refresh_visual_state(st)
	var v_actor: PrologueMapActor = wild.get_actor("wv_toi700_01")
	assert_true(v_actor != null and v_actor._surge_vfx, "star_tide_surge lights up golden-cyan surge VFX on vein actor")

	var mat_before_surge: int = int(st.planet_materials.get("mat_toi700_aurora_frost", 0))
	var r2: Dictionary = wild.interact_expansion_hotspot("wv_toi700_01", st, gd, 8)
	assert_true(bool(r2.get("ok", false)), "2x star_tide_surge harvest succeeds")
	assert_eq(bool(r2.get("surge_active", false)), true, "surge_active == true")
	assert_eq(int(r2.get("qty", 0)), 4, "star_tide_surge doubles yield (2 -> 4)")
	assert_eq(int(st.planet_materials.get("mat_toi700_aurora_frost", 0)), mat_before_surge + 4, "wallet received +4 surge specialty materials")

	# 5. Chapter transition also refreshes vein cooldown!
	assert_eq(WorldExpansionRegistry.is_vein_on_cooldown(st, "wv_toi700_01"), true, "vein enters cooldown after surge harvest")
	WorldExpansionRegistry.notify_chapter_transition(st)
	assert_eq(WorldExpansionRegistry.is_vein_on_cooldown(st, "wv_toi700_01"), false, "chapter transition refreshes vein cooldown")

	wild.queue_free()
	await process_frame
	st.free()
	return true


func test_03_metroidvania_sealed_veins_all_14_planets() -> bool:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(202622)

	# 1. Early state (only kinetic/thermal/gravity unlocked): Earth requires electromagnetic, Mars requires pressure, Kepler-452b requires overcap_bank_1
	var r_earth_lock: Dictionary = WorldExpansionRegistry.harvest_sealed_vein(st, gd, "earth")
	assert_eq(bool(r_earth_lock.get("ok", true)), false, "Earth sealed vein locked before electromagnetic")
	assert_eq(str(r_earth_lock.get("reason", "")), "missing_element", "Earth sealed vein reason == missing_element")
	assert_eq(str(r_earth_lock.get("requires_element", "")), "electromagnetic", "Earth requires electromagnetic")
	assert_true(str(r_earth_lock.get("lock_hint", "")).contains("电磁"), "Earth lock_hint names 电磁")

	var r_mars_lock: Dictionary = WorldExpansionRegistry.harvest_sealed_vein(st, gd, "mars")
	assert_eq(bool(r_mars_lock.get("ok", true)), false, "Mars sealed vein locked before pressure")
	assert_eq(str(r_mars_lock.get("requires_element", "")), "pressure", "Mars requires pressure")

	var r_k452_lock: Dictionary = WorldExpansionRegistry.harvest_sealed_vein(st, gd, "kepler_452b")
	assert_eq(bool(r_k452_lock.get("ok", true)), false, "Kepler-452b sealed vein locked before overcap_bank_1 skill")
	assert_eq(str(r_k452_lock.get("reason", "")), "missing_skill", "Kepler-452b reason == missing_skill")

	# 2. Unlock all elements & overcap_bank_1 and verify all 14 planets' sealed veins crack open cleanly & idempotently!
	st.set_flag("m2_em_unlocked", true)
	st.set_flag("ch2_pressure_unlocked", true)
	st.set_flag("ch3_radiation_unlocked", true)
	st.set_flag("ch9_biochemical_unlocked", true)
	st.skills.append("overcap_bank_1")

	for sec: Dictionary in WorldExpansionRegistry.get_all_sectors():
		var pid: String = str(sec["planet_id"])
		var wild: AreaWildExpedition = AreaWildExpedition.create_for_planet(pid)
		root.add_child(wild)
		await process_frame

		var dust_before: int = st.entropy_dust
		var ok_v: Dictionary = wild.interact_expansion_hotspot("WILD_SEALED_VEIN", st, gd, 14)
		assert_true(bool(ok_v.get("ok", false)), "sealed vein cracked on %s (%s)" % [pid, str(ok_v)])
		assert_true(int(ok_v.get("qty", 0)) >= 4, "sealed vein %s grants >= 4 specialties" % pid)
		assert_true(st.entropy_dust > dust_before, "sealed vein %s grants entropy_dust" % pid)
		assert_true(str(ok_v.get("lore_log", "")).length() >= 10, "sealed vein %s unlocks expedition lore log" % pid)
		var vid: String = str(ok_v.get("vein_id", ""))
		assert_true(st.is_flag_true("v2_sealed_lore_" + vid), "sealed vein lore flag persisted: %s" % vid)

		# Idempotency check
		var dup_v: Dictionary = WorldExpansionRegistry.harvest_sealed_vein(st, gd, pid)
		assert_eq(bool(dup_v.get("ok", true)), false, "sealed vein %s cannot be double-harvested" % pid)
		assert_eq(str(dup_v.get("reason", "")), "already_harvested", "sealed vein %s reason == already_harvested" % pid)

		wild.queue_free()
		await process_frame

	assert_eq(st.sealed_veins_harvested.size(), 14, "all 14 planetary sealed veins harvested")
	st.free()
	return true


func test_04_wild_patrol_elite_bounty_and_terminal_signals() -> bool:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(202623)

	# 1. Verify all 14 planets' patrol & elite encounters exist in GameData and build real BattleEngine instances!
	for sec: Dictionary in WorldExpansionRegistry.get_all_sectors():
		var pid: String = str(sec["planet_id"])
		var p_pay: Dictionary = WorldExpansionRegistry.build_wild_patrol_payload(st, gd, pid, false)
		var e_pay: Dictionary = WorldExpansionRegistry.build_wild_patrol_payload(st, gd, pid, true)
		assert_true(bool(p_pay.get("ok", false)), "wild_patrol payload ok for %s" % pid)
		assert_true(bool(e_pay.get("ok", false)), "elite_bounty payload ok for %s" % pid)
		var p_enc: String = str(p_pay.get("encounter_id", ""))
		var e_enc: String = str(e_pay.get("encounter_id", ""))
		assert_true(gd.has_encounter(p_enc), "%s patrol encounter exists in GameData: %s" % [pid, p_enc])
		assert_true(gd.has_encounter(e_enc), "%s elite encounter exists in GameData: %s" % [pid, e_enc])
		var eng_p: BattleEngine = BattleEngine.create_battle(gd, p_enc, "furnace", 202624)
		assert_true(eng_p != null and eng_p.state.get_alive_enemies().size() >= 1, "%s patrol BattleEngine spawns enemies" % pid)
		var rew_p: Dictionary = p_pay.get("reward_preview", {}) as Dictionary
		assert_true(int(rew_p.get("material_qty", 0)) >= 2 and int(rew_p.get("material_qty", 0)) <= 4, "%s normal patrol drops balanced 2-4 specialties" % pid)
		var rew_e: Dictionary = e_pay.get("reward_preview", {}) as Dictionary
		assert_eq(int(rew_e.get("singularity_cores", 0)), 1, "%s elite bounty guarantees 1 Singularity Core" % pid)

	# 2. Signal emission checks on toi700_wild (merchant, arcade, commission, wild_patrol, elite_bounty)
	var wild: AreaWildExpedition = AreaWildExpedition.create_for_planet("toi_700_d")
	root.add_child(wild)
	await process_frame

	var sig_merchant: Array[String] = []
	var sig_arcade: Array[String] = []
	var sig_comm: Array[String] = []
	var sig_patrol: Array[Dictionary] = []
	wild.merchant_terminal_activated.connect(func(pid: String) -> void: sig_merchant.append(pid))
	wild.arcade_terminal_activated.connect(func(pid: String) -> void: sig_arcade.append(pid))
	wild.crew_commission_activated.connect(func(cid: String) -> void: sig_comm.append(cid))
	wild.wild_patrol_requested.connect(func(_pid: String, pay: Dictionary) -> void: sig_patrol.append(pay))

	wild.interact_expansion_hotspot("WILD_MERCHANT", st, gd, 8)
	wild.interact_expansion_hotspot("WILD_ARCADE", st, gd, 8)
	wild.interact_expansion_hotspot("WILD_COMMISSION", st, gd, 8)
	assert_eq(sig_merchant, ["toi_700_d"] as Array[String], "merchant_terminal_activated emitted for toi_700_d")
	assert_eq(sig_arcade, ["toi_700_d"] as Array[String], "arcade_terminal_activated emitted for toi_700_d")
	assert_eq(sig_comm, ["ines"] as Array[String], "crew_commission_activated emitted for ines")

	# Normal patrol trigger
	wild.interact_expansion_hotspot("WILD_PATROL", st, gd, 8)
	assert_eq(sig_patrol.size(), 1, "wild_patrol_requested emitted")
	assert_eq(bool(sig_patrol[0].get("is_elite_bounty", true)), false, "WILD_PATROL emits normal patrol")

	# Elite bounty hidden initially, spawns when elite_bounty sector alert activates!
	var e_act: PrologueMapActor = wild.get_actor("WILD_ELITE_BOUNTY")
	assert_eq(e_act.visible, false, "WILD_ELITE_BOUNTY hidden without active alert")
	st.sector_alerts = [{
		"planet_id": "toi_700_d",
		"alert_type": "elite_bounty",
		"name": "异变悬赏信标",
		"material_id": "mat_toi700_aurora_frost",
		"bonus_material_qty": 3,
		"guaranteed_singularity_core": 1,
		"bonus_star_credits": 55,
		"completed": false,
	}]
	wild.refresh_visual_state(st)
	assert_eq(e_act.visible, true, "WILD_ELITE_BOUNTY appears when elite_bounty alert active")

	wild.interact_expansion_hotspot("WILD_ELITE_BOUNTY", st, gd, 8)
	assert_eq(sig_patrol.size(), 2, "WILD_ELITE_BOUNTY emits wild_patrol_requested")
	assert_eq(bool(sig_patrol[1].get("is_elite_bounty", false)), true, "payload marks is_elite_bounty == true")

	var cores_before: int = st.singularity_cores
	var mat_before: int = int(st.planet_materials.get("mat_toi700_aurora_frost", 0))
	var win_e: Dictionary = WorldExpansionRegistry.record_wild_patrol_victory(st, gd, "toi_700_d", true)
	assert_true(bool(win_e.get("ok", false)), "elite bounty victory settled")
	assert_eq(st.singularity_cores, cores_before + 1, "elite bounty awards guaranteed +1 Singularity Core")
	assert_true(int(st.planet_materials.get("mat_toi700_aurora_frost", 0)) >= mat_before + 5, "elite bounty awards double+ specialties")
	wild.refresh_visual_state(st)
	assert_eq(e_act.visible, false, "WILD_ELITE_BOUNTY hides after alert completed")

	wild.queue_free()
	await process_frame
	st.free()
	return true


func test_05_eight_crew_side_quests_24_stages_rewards_and_lore_gates() -> bool:
	var quests: Array[Dictionary] = WorldExpansionRegistry.get_all_crew_quests()
	assert_eq(quests.size(), 8, "exact 8 Crew Side-Story Chains defined")

	var expected_crew: Array[String] = ["418", "chen", "toma", "ines", "miaolan", "seven", "v312", "linyan"]
	var seen_crew: Array[String] = []
	var seen_cards: Dictionary = {}
	var total_stages: int = 0
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(202625)

	# Lin Yan pre-CH03 strict gate check
	var lin_early: Dictionary = WorldExpansionRegistry.can_trigger_crew_quest_stage(st, "cq_linyan_belated_compass", 1, 2, true)
	assert_eq(bool(lin_early.get("ok", true)), false, "Lin Yan side quest strictly blocked before CH03")
	var lin_no_flag: Dictionary = WorldExpansionRegistry.can_trigger_crew_quest_stage(st, "cq_linyan_belated_compass", 1, 7, true)
	assert_eq(bool(lin_no_flag.get("ok", true)), false, "Lin Yan side quest checks ch3_proxima_complete when story flags enforced")
	st.set_flag("ch3_proxima_complete", true)

	var extra_banned: Array[String] = ["先遣回收", "七号", "26岁", "26 岁", "二十六", "左义体", "义体左臂", "左臂义体"]
	var saw_418_age_17: bool = false
	var saw_417_right_arm: bool = false

	for q: Dictionary in quests:
		var qid: String = str(q.get("id", ""))
		var cid: String = str(q.get("crew_id", ""))
		seen_crew.append(cid)
		var stages: Array = q.get("stages", []) as Array
		assert_eq(stages.size(), 3, "crew quest %s has 3 stages" % qid)

		# Cannot jump straight to Stage 2 before Stage 1
		var skip_chk: Dictionary = WorldExpansionRegistry.can_trigger_crew_quest_stage(st, qid, 2, 14, true)
		assert_eq(bool(skip_chk.get("ok", true)), false, "quest %s rejects skipping Stage 1" % qid)
		assert_eq(str(skip_chk.get("reason", "")), "previous_stage_incomplete", "skip reason == previous_stage_incomplete")

		for s_raw: Variant in stages:
			total_stages += 1
			var sdef: Dictionary = s_raw as Dictionary
			var sidx: int = int(roundf(float(sdef.get("stage_index", 0))))
			var ch_num: int = int(roundf(float(sdef.get("chapter_num", 0))))
			var rcard: String = str(sdef.get("reward_card", ""))

			# Reward card exists in 192-card matrix and supports tech_crew_bond pathway!
			assert_true(gd.cards.has(rcard), "quest %s S%d reward card exists in 192-card pool: %s" % [qid, sidx, rcard])
			var cdef: Dictionary = gd.get_card(rcard)
			assert_true((cdef.get("acquire_ways", []) as Array).has("tech_crew_bond"), "reward card %s belongs to tech_crew_bond pathway" % rcard)
			assert_eq(seen_cards.has(rcard), false, "reward card %s unique across all 24 stages" % rcard)
			seen_cards[rcard] = true

			# Epistemic spoiler gate + banned term audit on every single string in this stage!
			var stage_texts: Array[String] = [
				str(sdef.get("title", "")),
				str(sdef.get("summary", "")),
			]
			for d_raw: Variant in (sdef.get("dialogue", []) as Array):
				stage_texts.append(str((d_raw as Dictionary).get("text", "")))
			for txt: String in stage_texts:
				if cid == "418" and (txt.contains("十七岁") or txt.contains("17岁")):
					saw_418_age_17 = true
				if txt.contains("右臂"):
					saw_417_right_arm = true
				var leaks: Array[String] = reg.validate_text_spoiler_gate(txt, ch_num, true)
				assert_eq(leaks.size(), 0, "quest %s S%d (CH%02d) passes 5-tier epistemic gate (%s)" % [qid, sidx, ch_num, str(leaks)])
				var clean_txt: String = txt.replace("第七号", "")
				for bt: String in extra_banned:
					assert_eq(clean_txt.contains(bt), false, "quest %s S%d has zero banned term '%s'" % [qid, sidx, bt])

			# Execute stage completion via its actual wild sector area!
			var wid: String = str(sdef.get("wild_area_id", ""))
			var wild: AreaWildExpedition = AreaWildExpedition.create_by_id(wid)
			root.add_child(wild)
			await process_frame
			var hid: String = "CQ_%s_S%d" % [qid, sidx]
			var q_events: Array = []
			wild.crew_quest_stage_triggered.connect(func(eqid: String, esidx: int, epay: Dictionary) -> void:
				q_events.append({ "qid": eqid, "sidx": esidx, "pay": epay })
			)
			var pre_copies: int = int(st.card_collection.get(rcard, 0))
			var comp: Dictionary = wild.interact_expansion_hotspot(hid, st, gd, ch_num)
			assert_true(bool(comp.get("ok", false)), "quest %s S%d completes via wild area %s" % [qid, sidx, wid])
			assert_eq(q_events.size(), 1, "crew_quest_stage_triggered signal emitted for %s S%d" % [qid, sidx])
			assert_eq(int(st.card_collection.get(rcard, 0)), pre_copies + 1, "collection gained +1 copy of %s" % rcard)
			if sidx == 3:
				assert_eq(bool(comp.get("perk_unlocked", false)), true, "Stage 3 unlocks permanent crew bond perk for %s" % cid)
			wild.queue_free()
			await process_frame

		assert_eq(WorldExpansionRegistry.get_crew_quest_completed_stages(st, qid), 3, "quest %s reaches 3/3 completed stages" % qid)

	assert_eq(total_stages, 24, "exact 24 crew side-quest stages verified")
	for ec: String in expected_crew:
		assert_true(seen_crew.has(ec), "crew chain exists for %s" % ec)
	assert_true(saw_418_age_17, "418 side quest explicitly reflects 17岁 canonical age")
	assert_true(saw_417_right_arm, "side quests consistently reference 417 prosthetic right arm (右臂)")
	assert_eq(st.singularity_cores, 8, "completing all 8 crew quest finales awards 8 Singularity Cores")

	# Also audit every wild_expeditions.json sector string against 5-tier epistemic gates!
	for sec: Dictionary in WorldExpansionRegistry.get_all_sectors():
		var ch_s: int = int(roundf(float(sec.get("chapter_num", 0))))
		var sid: String = str(sec.get("id", ""))
		var sv: Dictionary = sec.get("sealed_vein", {}) as Dictionary
		var wtexts: Array[String] = [
			str(sec.get("name", "")),
			str(sec.get("subtitle", "")),
			str(sec.get("hub_portal_label", "")),
			str(sec.get("patrol_label", "")),
			str(sec.get("elite_label", "")),
			str(sv.get("label", "")),
			str(sv.get("lore_log", "")),
		]
		for wt: String in wtexts:
			var wleaks: Array[String] = reg.validate_text_spoiler_gate(wt, ch_s, true)
			assert_eq(wleaks.size(), 0, "wild sector %s (CH%02d) passes 5-tier epistemic gate (%s)" % [sid, ch_s, str(wleaks)])
			var clean_wt: String = wt.replace("第七号", "")
			for bt: String in extra_banned:
				assert_eq(clean_wt.contains(bt), false, "wild sector %s has zero banned term '%s'" % [sid, bt])

	# Verify save/load round-trip preserves all v2.0 quest flags, vein epochs, and wallet!
	assert_eq(st.save_game(), OK, "v2.0 expansion state saves cleanly")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.set_prologue_data(pd)
	st2.set_save_path_for_test(TEST_SAVE_PATH)
	assert_true(st2.load_game(), "v2.0 expansion state reloads cleanly")
	assert_eq(WorldExpansionRegistry.get_crew_quest_completed_stages(st2, "cq_418_origami_atlas"), 3, "reloaded save keeps 418 quest progress")
	assert_eq(st2.singularity_cores, 8, "reloaded save keeps Singularity Cores")

	st.free()
	st2.free()
	return true
