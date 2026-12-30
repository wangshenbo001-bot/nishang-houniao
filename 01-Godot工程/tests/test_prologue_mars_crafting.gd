extends SceneTree

## 第一章《赤沙》· 火星资源采集与前哨工作台（3 配方）无头测试
## 覆盖：crafting.json 数据、资源增减、can_craft/craft 三种输出、一次性配方、存档往返、
## 磁选护目镜进入战斗模块、采集热点（一次）、工作台模态。

const TEST_SAVE_PATH: String = "user://test_prologue_mars_crafting_save.json"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
	_cleanup_save()
	ArtRegistry.clear_cache()
	PrologueTheme.clear_cache()
	UnitToken.clear_shared_mesh()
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


func _run_all() -> void:
	await process_frame
	_cleanup_save()
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "core data loads")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "data loads without validation errors (%s)" % str(pd_res.get("errors", [])))
	var pd: PrologueData = pd_res.get("data") as PrologueData
	if pd == null:
		return

	# ---------------- 1. 数据 ----------------
	assert_eq(pd.crafting_resources.size(), 5, "5 mars resources")
	assert_eq(pd.crafting_recipes.size(), 3, "3 crafting recipes")
	assert_eq(pd.crafting_recipe_order, ["magnet_goggles", "magnet_sand_shield", "supply_pack"], "recipe order")
	var gg: Dictionary = pd.get_crafting_recipe("magnet_goggles")
	assert_eq(int((gg.get("cost", {}) as Dictionary).get("iron_dust", 0)), 2, "goggles need 2 iron dust")
	assert_eq(int((gg.get("cost", {}) as Dictionary).get("coil", 0)), 1, "goggles need 1 coil")
	assert_true(bool(gg.get("once", false)), "goggles are crafted once")
	assert_true(pd.crafting_resources.has("iron_dust") and pd.crafting_resources.has("coil") and pd.crafting_resources.has("old_battery") and pd.crafting_resources.has("water_ice") and pd.crafting_resources.has("dry_ice"), "5 resource defs exist")

	# ---------------- 2. 状态：资源 / 制作 ----------------
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.set_prologue_data(pd)
	st.new_game(398001)
	for rid: String in ["iron_dust", "coil", "old_battery", "water_ice", "dry_ice"]:
		assert_eq(st.get_resource(rid), 0, "new game %s = 0" % rid)
	assert_true(not st.add_resource("bogus_resource", 1), "unknown resource rejected")
	assert_true(st.add_resource("iron_dust", 2), "add iron_dust")
	assert_eq(st.get_resource("iron_dust"), 2, "iron_dust = 2")
	assert_eq(str(st.can_craft("magnet_goggles").get("reason", "")), "missing_resources", "goggles need coil too")
	assert_eq(str(st.craft("magnet_goggles").get("reason", "")), "missing_resources", "craft fails without coil")
	assert_eq(st.get_resource("iron_dust"), 2, "failed craft does not spend iron dust")

	st.add_resource("coil", 1)
	assert_eq(str(st.can_craft("magnet_goggles").get("ok", false)), "true", "goggles craftable")
	var cr1: Dictionary = st.craft("magnet_goggles")
	assert_true(bool(cr1.get("ok", false)), "craft goggles ok")
	assert_true(st.modules.has("magnet_goggles"), "goggles module added")
	assert_eq(st.get_resource("iron_dust"), 0, "goggles spend 2 iron dust")
	assert_eq(st.get_resource("coil"), 0, "goggles spend 1 coil")
	assert_eq(str(st.craft("magnet_goggles").get("reason", "")), "already_crafted", "goggles once only")

	st.add_resource("iron_dust", 2)
	st.add_resource("old_battery", 1)
	assert_true(bool(st.craft("magnet_sand_shield").get("ok", false)), "craft magnet_sand_shield ok")
	var has_shield_card: bool = false
	for d: Dictionary in st.get_deck_copy():
		if str(d.get("card_id", "")) == "magnet_sand_shield":
			has_shield_card = true
	assert_true(has_shield_card, "shield card added to deck")
	st.add_resource("iron_dust", 2)
	st.add_resource("old_battery", 1)
	assert_true(bool(st.craft("magnet_sand_shield").get("ok", false)), "shield recipe is repeatable")

	st.add_resource("water_ice", 2)
	st.add_resource("dry_ice", 1)
	assert_true(bool(st.craft("supply_pack").get("ok", false)), "craft supply_pack ok")
	assert_eq(int(st.supplies.get("oxygen", 0)), 1, "supply pack gives oxygen")
	assert_eq(int(st.supplies.get("fuel", 0)), 1, "supply pack gives fuel")
	assert_eq(st.get_resource("water_ice"), 0, "supply pack spends water ice")

	# 存档往返
	var saved: Dictionary = st.to_save_dict()
	assert_eq(int((saved.get("resources", {}) as Dictionary).get("iron_dust", -1)), 0, "save carries resources")
	st.add_resource("dry_ice", 3)
	assert_true(st.add_resource("water_ice", 0) == false, "zero delta rejected")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	st2.set_prologue_data(pd)
	assert_true(st2.apply_save_dict(st.to_save_dict()), "save round-trip applies")
	assert_eq(st2.get_resource("dry_ice"), 3, "round-trip keeps dry_ice")
	assert_true(st2.crafted_once.has("magnet_goggles"), "round-trip keeps crafted_once")
	st2.free()

	# ---------------- 3. 磁选护目镜进入战斗模块 ----------------
	st.free()
	st = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.set_prologue_data(pd)
	st.new_game(398001)
	st.set_flag("m2_em_unlocked", true)
	st.add_resource("iron_dust", 2)
	st.add_resource("coil", 1)
	st.craft("magnet_goggles")
	assert_true(st.modules.has("magnet_goggles"), "goggles in state modules")
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	# ---------------- 4. 采集 / 工作台 ----------------
	main_node.apply_stage_preset("mars_crafting")
	await process_frame
	assert_eq(main_node.p_state.get_resource("iron_dust"), 0, "preset starts with no resources")
	main_node._handle_hotspot("M2-13", { "type": "mars_gather", "resource_id": "iron_dust", "amount": 1 })
	await process_frame
	assert_eq(main_node.p_state.get_resource("iron_dust"), 1, "gather M2-13 gives iron_dust")
	assert_true(main_node.p_state.is_flag_true("gathered_M2-13"), "gather flag set")
	main_node._handle_hotspot("M2-13", { "type": "mars_gather", "resource_id": "iron_dust", "amount": 1 })
	await process_frame
	assert_eq(main_node.p_state.get_resource("iron_dust"), 1, "cannot gather the same node twice")
	main_node._handle_hotspot("M2-14", { "type": "mars_gather", "resource_id": "iron_dust", "amount": 1 })
	await process_frame
	assert_eq(main_node.p_state.get_resource("iron_dust"), 2, "gather M2-14 gives second iron_dust")
	main_node._handle_hotspot("M2-15", { "type": "mars_gather", "resource_id": "coil", "amount": 1 })
	await process_frame
	main_node._handle_hotspot("M2-16", { "type": "mars_gather", "resource_id": "old_battery", "amount": 1 })
	await process_frame
	assert_eq(main_node.p_state.get_resource("coil"), 1, "gather M2-15 gives coil")
	assert_eq(main_node.p_state.get_resource("old_battery"), 1, "gather M2-16 gives old_battery")

	main_node._handle_hotspot("M2-12", { "type": "mars_workbench" })
	await process_frame
	assert_true(main_node.crafting_modal.visible, "workbench modal opens")
	assert_true(main_node._is_any_modal_open(), "workbench counts as modal")
	assert_eq(main_node.crafting_modal._list.get_child_count(), 3, "3 recipes shown")
	main_node.crafting_modal._on_craft_pressed("magnet_goggles")
	await process_frame
	assert_true(main_node.p_state.modules.has("magnet_goggles"), "crafting goggles via modal adds module")
	assert_eq(main_node.p_state.get_resource("iron_dust"), 0, "crafting goggles via modal spends iron")
	assert_eq(main_node.p_state.get_resource("coil"), 0, "crafting goggles via modal spends coil")
	main_node.crafting_modal._on_close_pressed()
	await process_frame
	assert_eq(main_node.crafting_modal.visible, false, "workbench closes")

	# 采集点刷新：已采过的点不再可交互
	assert_eq(main_node.current_area.is_interactable_active("M2-13"), false, "gathered node deactivated")
	assert_eq(main_node.current_area.is_interactable_active("M2-14"), false, "gathered node 2 deactivated")

	# 磁选护目镜进入战斗模块（桥接）
	var req: Dictionary = main_node.battle_bridge.build_battle_request("M2-01", main_node.p_state, main_node.p_data)
	assert_true((req.get("module_ids", []) as Array).has("magnet_goggles"), "battle request carries goggles module")
	main_node.queue_free()
	await process_frame
	st.free()
