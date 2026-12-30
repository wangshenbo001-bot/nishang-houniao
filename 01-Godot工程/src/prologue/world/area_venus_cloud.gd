class_name AreaVenusCloud
extends PrologueAreaBase

## 第二章《熔压》· S1 浮空锚站甲板 / 云海（venus_cloud）
## 6 个核心热点 + 压力阀机强制战 V1-01 + 可选熔炉机 V1-O1 / 回收机兵 V1-O2 + 4 名船员 + 2 个采集点。


func _configure_area_meta() -> void:
	area_id = "venus_cloud"
	bg_path = "map/venus_cloud/background.png"
	bg_fallback_path = "map/m1_utopia/background.png"
	bg_fallback_tint = Color(1.0, 0.84, 0.56, 1.0)
	primary_light_pos = Vector2(960.0, 560.0)
	primary_light_color = Color(1.0, 0.74, 0.34, 0.28)
	primary_light_radius = 620.0
	particle_mode = "steam"

	register_spawn("start", Vector2(460.0, 680.0))
	register_spawn("from_anchor", Vector2(1520.0, 660.0))


func _build_area_collisions() -> void:
	# 远景：硫酸云海 / K-7 气闸筒体 / 通信塔与压力表控制台后墙 / 上层观景护栏
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 320.0),
		Vector2(1320.0, 320.0), Vector2(1040.0, 385.0), Vector2(920.0, 445.0),
		Vector2(590.0, 470.0), Vector2(350.0, 550.0), Vector2(260.0, 680.0),
		Vector2(0.0, 680.0),
	]))
	# 左下护栏外云海虚空
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 680.0), Vector2(275.0, 680.0), Vector2(435.0, 1045.0),
		Vector2(435.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧耐压隔舱壁（保留 V1-16 重型隔舱门洞 1560..1700, 540..690）
	add_wall_polygon(PackedVector2Array([
		Vector2(1320.0, 320.0), Vector2(1920.0, 320.0), Vector2(1920.0, 710.0),
		Vector2(1710.0, 695.0), Vector2(1685.0, 560.0), Vector2(1490.0, 470.0),
		Vector2(1345.0, 400.0),
	]))
	# 右下护栏外云海虚空
	add_wall_polygon(PackedVector2Array([
		Vector2(1285.0, 845.0), Vector2(1710.0, 695.0), Vector2(1920.0, 695.0),
		Vector2(1920.0, 1080.0), Vector2(1285.0, 1080.0),
	]))
	# 底部边界
	add_wall_rect(Rect2(435.0, 1045.0, 850.0, 35.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# 6 个核心甲板热点（底图已实绘气闸环、压力表台、通信塔、观景栏、补给舱、铜阀管路，使用无遮挡地标标记）
	var airlock: PrologueMapActor = PrologueMapActor.new()
	airlock.setup_marker_only("V1-01", "main", "气闸对接")
	airlock.enable_steam(true)
	add_actor("V1-01", Vector2(400.0, 620.0), airlock)
	add_interactable("V1-01", Vector2(400.0, 620.0), 100.0, "interact", "检查气闸对接环", { "hotspot_id": "V1-01", "type": "venus_log", "dialogue_id": "d_v1_airlock", "sets_flag": "ch2_v1_airlock" }, airlock)

	var gauge: PrologueMapActor = PrologueMapActor.new()
	gauge.setup_marker_only("V1-02", "main", "压力表")
	gauge.enable_steam(true)
	add_actor("V1-02", Vector2(820.0, 505.0), gauge)
	add_interactable("V1-02", Vector2(820.0, 505.0), 95.0, "interact", "查看主压力表", { "hotspot_id": "V1-02", "type": "venus_log", "dialogue_id": "d_v1_gauge", "sets_flag": "ch2_v1_gauge" }, gauge)

	var comms: PrologueMapActor = PrologueMapActor.new()
	comms.setup_marker_only("V1-03", "clue", "旧通信机")
	add_actor("V1-03", Vector2(650.0, 520.0), comms)
	add_interactable("V1-03", Vector2(650.0, 520.0), 95.0, "interact", "监听旧通信机", { "hotspot_id": "V1-03", "type": "venus_log", "dialogue_id": "d_v1_comms", "sets_flag": "ch2_v1_comms" }, comms)

	var observe: PrologueMapActor = PrologueMapActor.new()
	observe.setup_marker_only("V1-04", "clue", "云海观测窗")
	add_actor("V1-04", Vector2(1125.0, 425.0), observe)
	add_interactable("V1-04", Vector2(1125.0, 425.0), 95.0, "interact", "查看云海观测窗", { "hotspot_id": "V1-04", "type": "venus_log", "dialogue_id": "d_v1_observe", "sets_flag": "ch2_v1_observe" }, observe)

	var supply: PrologueMapActor = PrologueMapActor.new()
	supply.setup_marker_only("V1-05", "clue", "废弃补给舱")
	add_actor("V1-05", Vector2(700.0, 845.0), supply)
	add_interactable("V1-05", Vector2(700.0, 845.0), 95.0, "interact", "检查废弃补给舱", { "hotspot_id": "V1-05", "type": "venus_log", "dialogue_id": "d_v1_supply", "sets_flag": "ch2_v1_supply" }, supply)

	var fuel: PrologueMapActor = PrologueMapActor.new()
	fuel.setup_marker_only("V1-06", "main", "加油口")
	fuel.enable_steam(true)
	add_actor("V1-06", Vector2(1325.0, 520.0), fuel)
	add_interactable("V1-06", Vector2(1325.0, 520.0), 95.0, "interact", "检查加油口管路", { "hotspot_id": "V1-06", "type": "venus_log", "dialogue_id": "d_v1_fuel", "sets_flag": "ch2_v1_fuel" }, fuel)

	# 强制战斗 V1-01：压力阀机 ×2
	var valves: PrologueMapActor = PrologueMapActor.new()
	valves.setup_marker_only("V1-07", "enemy", "压力阀机×2")
	valves.enable_steam(true)
	valves.visible = false
	add_actor("V1-07", Vector2(1330.0, 675.0), valves)
	add_interactable("V1-07", Vector2(1330.0, 675.0), 110.0, "proximity", "压力阀机×2", { "hotspot_id": "V1-07", "type": "venus_battle", "battle_id": "V1-01", "dialogue_id": "d_v1_valves_pre" }, valves)

	# 可选战斗 V1-O1：熔炉机（废弃补给舱后）
	var furnace: PrologueMapActor = PrologueMapActor.new()
	furnace.setup_marker_only("V1-08", "enemy", "熔炉机（可选）")
	furnace.visible = false
	add_actor("V1-08", Vector2(830.0, 945.0), furnace)
	add_interactable("V1-08", Vector2(830.0, 945.0), 95.0, "interact", "挑战：熔炉机（可选）", { "hotspot_id": "V1-08", "type": "venus_battle", "battle_id": "V1-O1", "dialogue_id": "d_v1_furnace_pre" }, furnace)

	# 可选战斗 V1-O2：夜城回收机兵（旧锚外沿）
	var recycler: PrologueMapActor = PrologueMapActor.new()
	recycler.setup_enemy_sprite("V1-09", "enemy_o2_patrol.png", 80.0, "回收机兵（可选）")
	recycler.visible = false
	add_actor("V1-09", Vector2(1110.0, 540.0), recycler)
	add_interactable("V1-09", Vector2(1110.0, 540.0), 100.0, "interact", "拦截：回收机兵（可选）", { "hotspot_id": "V1-09", "type": "venus_battle", "battle_id": "V1-O2", "dialogue_id": "d_v1_recycler_pre" }, recycler)

	# 船员甲板互动（苗岚 / 伊内斯 / 托马 / 7）
	var miao: PrologueMapActor = PrologueMapActor.new()
	miao.setup_npc_sheet("V1-10", "npc_miao.png", 2, 1, 96, 128, 118, "npc", "苗岚")
	add_actor("V1-10", Vector2(545.0, 745.0), miao)
	add_interactable("V1-10", Vector2(545.0, 745.0), 90.0, "interact", "与苗岚交谈", { "hotspot_id": "V1-10", "type": "venus_crew", "dialogue_id": "d_v1_miao", "sets_flag": "ch2_crew_miao" }, miao)

	var ines: PrologueMapActor = PrologueMapActor.new()
	ines.setup_npc_sheet("V1-11", "npc_ines.png", 2, 1, 96, 128, 118, "npc", "伊内斯")
	add_actor("V1-11", Vector2(980.0, 930.0), ines)
	add_interactable("V1-11", Vector2(980.0, 930.0), 90.0, "interact", "与伊内斯交谈", { "hotspot_id": "V1-11", "type": "venus_crew", "dialogue_id": "d_v1_ines", "sets_flag": "ch2_crew_ines" }, ines)

	var toma: PrologueMapActor = PrologueMapActor.new()
	toma.setup_npc_sheet("V1-12", "npc_toma.png", 2, 1, 96, 128, 118, "npc", "托马")
	add_actor("V1-12", Vector2(430.0, 775.0), toma)
	add_interactable("V1-12", Vector2(430.0, 775.0), 90.0, "interact", "与托马交谈", { "hotspot_id": "V1-12", "type": "venus_crew", "dialogue_id": "d_v1_toma_deck", "sets_flag": "ch2_crew_toma_deck" }, toma)

	var seven: PrologueMapActor = PrologueMapActor.new()
	seven.setup_npc_sheet("V1-13", "npc_seven.png", 2, 1, 96, 128, 118, "npc", "7")
	add_actor("V1-13", Vector2(930.0, 560.0), seven)
	add_interactable("V1-13", Vector2(930.0, 560.0), 90.0, "interact", "与 7 交谈", { "hotspot_id": "V1-13", "type": "venus_crew", "dialogue_id": "d_v1_seven", "sets_flag": "ch2_crew_seven" }, seven)

	# 可选采集点
	for g in [
		["V1-14", "旧电池", Vector2(1150.0, 900.0), "old_battery"],
		["V1-15", "线圈", Vector2(1420.0, 740.0), "coil"],
	]:
		var g_mark: PrologueMapActor = PrologueMapActor.new()
		g_mark.setup_marker_only(str(g[0]), "clue", str(g[1]))
		add_actor(str(g[0]), g[2], g_mark)
		add_interactable(str(g[0]), g[2], 80.0, "interact", "拾取：%s" % str(g[1]), { "hotspot_id": str(g[0]), "type": "venus_gather", "resource_id": str(g[3]), "amount": 1 }, g_mark)

	# V1-16 右侧重型耐压隔舱门 → venus_anchor
	var to_anchor: PrologueMapActor = PrologueMapActor.new()
	to_anchor.setup_marker_only("V1-16", "exit", "前往：压力阀廊")
	add_actor("V1-16", Vector2(1625.0, 610.0), to_anchor)
	add_portal(
		"V1-16",
		Vector2(1625.0, 610.0),
		"venus_anchor",
		"from_cloud",
		"前往：压力阀廊",
		"right",
		"先击退甲板上的压力阀机，打开耐压隔舱门",
		52.0,
		96.0,
		to_anchor
	)
	mount_hub_wild_portal("venus", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var airlock_done: bool = p_state.is_flag_true("ch2_v1_airlock")
	var gauge_done: bool = p_state.is_flag_true("ch2_v1_gauge")
	var comms_done: bool = p_state.is_flag_true("ch2_v1_comms")
	var observe_done: bool = p_state.is_flag_true("ch2_v1_observe")
	var supply_done: bool = p_state.is_flag_true("ch2_v1_supply")
	var fuel_done: bool = p_state.is_flag_true("ch2_v1_fuel")
	var v1_won: bool = p_state.is_battle_won("V1-01")
	var o1_won: bool = p_state.is_battle_won("V1-O1")
	var o2_won: bool = p_state.is_battle_won("V1-O2")

	var a_air: PrologueMapActor = get_actor("V1-01")
	if a_air != null:
		a_air.set_marker_state(not airlock_done, "main")
	set_interactable_active("V1-01", true)

	for pair in [
		["V1-02", not gauge_done, "main"],
		["V1-03", not comms_done, "clue"],
		["V1-04", not observe_done, "clue"],
		["V1-05", not supply_done, "clue"],
		["V1-06", not fuel_done, "main"],
	]:
		var act: PrologueMapActor = get_actor(str(pair[0]))
		if act != null:
			act.set_marker_state(airlock_done and bool(pair[1]), str(pair[2]))
		set_interactable_active(str(pair[0]), airlock_done)

	# 强制战 V1-01：气闸 + 压力表 + 加油口完成后出现
	var show_valves: bool = airlock_done and gauge_done and fuel_done and not v1_won
	var a_v1: PrologueMapActor = get_actor("V1-07")
	if a_v1 != null:
		a_v1.visible = show_valves
		a_v1.set_marker_state(show_valves, "enemy")
	set_interactable_active("V1-07", show_valves)

	# 可选战 V1-O1（补给舱后）
	var show_o1: bool = supply_done and not o1_won
	var a_o1: PrologueMapActor = get_actor("V1-08")
	if a_o1 != null:
		a_o1.visible = show_o1
		a_o1.set_marker_state(show_o1, "enemy")
	set_interactable_active("V1-08", show_o1)

	# 可选战 V1-O2（通信机后）
	var show_o2: bool = comms_done and not o2_won
	var a_o2: PrologueMapActor = get_actor("V1-09")
	if a_o2 != null:
		a_o2.visible = show_o2
		a_o2.set_marker_state(show_o2, "enemy")
	set_interactable_active("V1-09", show_o2)

	# 船员甲板点
	var crew_specs: Array = [
		["V1-10", airlock_done, "ch2_crew_miao"],
		["V1-11", supply_done, "ch2_crew_ines"],
		["V1-12", true, "ch2_crew_toma_deck"],
		["V1-13", comms_done, "ch2_crew_seven"],
	]
	for cs in crew_specs:
		var cid: String = str(cs[0])
		var vis: bool = bool(cs[1])
		var done: bool = p_state.is_flag_true(str(cs[2]))
		var ca: PrologueMapActor = get_actor(cid)
		if ca != null:
			ca.visible = vis
			ca.set_marker_state(vis and not done, "npc")
		set_interactable_active(cid, vis)

	# 采集点
	for gid: String in ["V1-14", "V1-15"]:
		var gathered: bool = p_state.is_flag_true("gathered_%s" % gid)
		set_interactable_active(gid, not gathered)
		var g_act: PrologueMapActor = get_actor(gid)
		if g_act != null:
			g_act.set_marker_state(not gathered, "clue")

	# 右侧门洞
	set_portal_state("V1-16", p_state.is_flag_true("ch2_v1_door_open") or v1_won)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(400.0, 620.0)
	if not p_state.is_flag_true("ch2_v1_airlock"):
		return Vector2(400.0, 620.0)
	if not p_state.is_flag_true("ch2_v1_gauge"):
		return Vector2(820.0, 505.0)
	if not p_state.is_flag_true("ch2_v1_fuel"):
		return Vector2(1325.0, 520.0)
	if not p_state.is_battle_won("V1-01"):
		return Vector2(1330.0, 675.0)
	return Vector2(1625.0, 610.0)
