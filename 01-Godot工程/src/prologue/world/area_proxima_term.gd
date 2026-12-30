class_name AreaProximaTerm
extends PrologueAreaBase

## 第三章《永昼》· S1 比邻星 b 晨昏线 / 旧基地外沿（proxima_term）
## 左永夜蓝黑冰原（K-7 停泊 / 暗区通风井 / 可选战 P3-O1 暗区潜伏者 / 7 号截频）→
## 中旧基地 B-1 外闸与辐射监测桩 → 右永昼赤红荒原（废弃勘测营地 / 永昼采光镜 / 强制战 P3-01 永昼守卫×2）。


func _configure_area_meta() -> void:
	area_id = "proxima_term"
	bg_path = "map/proxima_term/background.png"
	primary_light_pos = Vector2(1380.0, 420.0)
	primary_light_color = Color(0.95, 0.42, 0.34, 0.28)
	primary_light_radius = 680.0
	particle_mode = "dust"

	register_spawn("start", Vector2(360.0, 690.0))
	register_spawn("from_base", Vector2(1490.0, 635.0))


func _build_area_collisions() -> void:
	# 北侧 K-7 气闸筒、通信塔、掩体前墙、废弃勘测营地与永昼断崖（保留右侧闸口钢栅台 1480..1690, 460..660）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 390.0),
		Vector2(1620.0, 390.0), Vector2(1480.0, 430.0), Vector2(1080.0, 420.0),
		Vector2(650.0, 455.0), Vector2(420.0, 515.0), Vector2(310.0, 585.0),
		Vector2(220.0, 720.0), Vector2(0.0, 720.0),
	]))
	# 左侧永夜冰渊边界
	add_wall_rect(Rect2(0.0, 720.0, 120.0, 360.0))
	# 右侧基地外墙与破损帐篷/断崖
	add_wall_polygon(PackedVector2Array([
		Vector2(1700.0, 390.0), Vector2(1920.0, 390.0),
		Vector2(1920.0, 1080.0), Vector2(1590.0, 1080.0),
		Vector2(1650.0, 720.0), Vector2(1695.0, 610.0),
	]))
	# 底部边界
	add_wall_rect(Rect2(120.0, 1030.0, 1470.0, 50.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# P3-01 K-7 晨昏线着陆点（检查辐射护盾读数）
	var lander: PrologueMapActor = PrologueMapActor.new()
	lander.setup_marker_only("P3-01", "main", "K-7 停泊点")
	add_actor("P3-01", Vector2(390.0, 645.0), lander)
	add_interactable("P3-01", Vector2(390.0, 645.0), 100.0, "interact", "检查 K-7 外壳剂量读数", { "hotspot_id": "P3-01", "type": "proxima_log", "dialogue_id": "d_p3_lander", "sets_flag": "ch3_p1_lander" }, lander)

	# P3-02 辐射监测桩（晨昏线中轴，教永昼/永夜辐射差异）
	var monitor: PrologueMapActor = PrologueMapActor.new()
	monitor.setup_marker_only("P3-02", "main", "辐射监测桩")
	add_actor("P3-02", Vector2(780.0, 540.0), monitor)
	add_interactable("P3-02", Vector2(780.0, 540.0), 95.0, "interact", "读取辐射监测桩", { "hotspot_id": "P3-02", "type": "proxima_log", "dialogue_id": "d_p3_monitor", "sets_flag": "ch3_p1_monitor" }, monitor)

	# P3-03 暗区通风井（永夜侧，截获 E-04 低功耗休眠回波与夜城回收队残频）
	var vent: PrologueMapActor = PrologueMapActor.new()
	vent.setup_marker_only("P3-03", "clue", "暗区通风井")
	add_actor("P3-03", Vector2(415.0, 910.0), vent)
	add_interactable("P3-03", Vector2(415.0, 910.0), 95.0, "interact", "监听暗区通风井信号", { "hotspot_id": "P3-03", "type": "proxima_log", "dialogue_id": "d_p3_vent", "sets_flag": "ch3_p1_vent" }, vent)

	# P3-04 废弃勘测营地（永昼边缘，确认旧探索队遗留物资）
	var camp: PrologueMapActor = PrologueMapActor.new()
	camp.setup_marker_only("P3-04", "clue", "废弃勘测营地")
	add_actor("P3-04", Vector2(1260.0, 475.0), camp)
	add_interactable("P3-04", Vector2(1260.0, 475.0), 95.0, "interact", "检查废弃勘测营地", { "hotspot_id": "P3-04", "type": "proxima_log", "dialogue_id": "d_p3_camp", "sets_flag": "ch3_p1_camp" }, camp)

	# P3-05 永昼采光镜基座（旧基地外闸拒识 K-7 旧码）
	var mirror_ext: PrologueMapActor = PrologueMapActor.new()
	mirror_ext.setup_marker_only("P3-05", "main", "旧基地外闸")
	add_actor("P3-05", Vector2(1485.0, 520.0), mirror_ext)
	add_interactable("P3-05", Vector2(1485.0, 520.0), 95.0, "interact", "检查旧基地 B-1 外闸", { "hotspot_id": "P3-05", "type": "proxima_log", "dialogue_id": "d_p3_gate", "sets_flag": "ch3_p1_gate" }, mirror_ext)

	# P3-06 强制战斗 P3-01：永昼守卫 ×2
	var guards: PrologueMapActor = PrologueMapActor.new()
	guards.setup_marker_only("P3-06", "enemy", "永昼守卫×2")
	guards.visible = false
	add_actor("P3-06", Vector2(1350.0, 720.0), guards)
	add_interactable("P3-06", Vector2(1350.0, 720.0), 115.0, "proximity", "永昼守卫×2", { "hotspot_id": "P3-06", "type": "proxima_battle", "battle_id": "P3-01", "dialogue_id": "d_p3_guards_pre" }, guards)

	# P3-07 可选战斗 P3-O1：暗区潜伏者（永夜侧）
	var stalker: PrologueMapActor = PrologueMapActor.new()
	stalker.setup_marker_only("P3-07", "enemy", "暗区潜伏者（可选）")
	stalker.visible = false
	add_actor("P3-07", Vector2(690.0, 930.0), stalker)
	add_interactable("P3-07", Vector2(690.0, 930.0), 100.0, "interact", "拦截：暗区潜伏者（可选）", { "hotspot_id": "P3-07", "type": "proxima_battle", "battle_id": "P3-O1", "dialogue_id": "d_p3_stalker_pre" }, stalker)

	# 船员晨昏线互动（托马 / 7 / 伊内斯）
	var toma: PrologueMapActor = PrologueMapActor.new()
	toma.setup_npc_sheet("P3-10", "npc_toma.png", 2, 1, 96, 128, 118, "npc", "托马")
	add_actor("P3-10", Vector2(1060.0, 620.0), toma)
	add_interactable("P3-10", Vector2(1060.0, 620.0), 90.0, "interact", "与托马交谈", { "hotspot_id": "P3-10", "type": "proxima_crew", "dialogue_id": "d_p3_toma", "sets_flag": "ch3_crew_toma" }, toma)

	var seven: PrologueMapActor = PrologueMapActor.new()
	seven.setup_npc_sheet("P3-11", "npc_seven.png", 2, 1, 96, 128, 118, "npc", "7")
	add_actor("P3-11", Vector2(485.0, 775.0), seven)
	add_interactable("P3-11", Vector2(485.0, 775.0), 90.0, "interact", "与 7 交谈（截频）", { "hotspot_id": "P3-11", "type": "proxima_crew", "dialogue_id": "d_p3_seven", "sets_flag": "ch3_crew_seven" }, seven)

	var ines: PrologueMapActor = PrologueMapActor.new()
	ines.setup_npc_sheet("P3-12", "npc_ines.png", 2, 1, 96, 128, 118, "npc", "伊内斯")
	add_actor("P3-12", Vector2(295.0, 765.0), ines)
	add_interactable("P3-12", Vector2(295.0, 765.0), 90.0, "interact", "与伊内斯交谈", { "hotspot_id": "P3-12", "type": "proxima_crew", "dialogue_id": "d_p3_ines", "sets_flag": "ch3_crew_ines" }, ines)

	# 可选补给采集点
	var g_mark: PrologueMapActor = PrologueMapActor.new()
	g_mark.setup_marker_only("P3-13", "clue", "铅屏蔽电池")
	add_actor("P3-13", Vector2(960.0, 885.0), g_mark)
	add_interactable("P3-13", Vector2(960.0, 885.0), 85.0, "interact", "拾取：旧电池", { "hotspot_id": "P3-13", "type": "proxima_gather", "resource_id": "old_battery", "amount": 1 }, g_mark)

	# P3-14 右侧旧基地 B-1 闸门 → proxima_base
	var to_base: PrologueMapActor = PrologueMapActor.new()
	to_base.setup_marker_only("P3-14", "exit", "进入：旧基地 B-1")
	add_actor("P3-14", Vector2(1625.0, 585.0), to_base)
	add_portal(
		"P3-14",
		Vector2(1625.0, 585.0),
		"proxima_base",
		"from_term",
		"进入：旧基地 B-1",
		"right",
		"先击退外沿的永昼守卫，解除 B-1 外闸封锁",
		52.0,
		96.0,
		to_base
	)
	mount_hub_wild_portal("proxima_b", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var lander_done: bool = p_state.is_flag_true("ch3_p1_lander")
	var mon_done: bool = p_state.is_flag_true("ch3_p1_monitor")
	var vent_done: bool = p_state.is_flag_true("ch3_p1_vent")
	var camp_done: bool = p_state.is_flag_true("ch3_p1_camp")
	var gate_done: bool = p_state.is_flag_true("ch3_p1_gate")
	var p1_won: bool = p_state.is_battle_won("P3-01")
	var o1_won: bool = p_state.is_battle_won("P3-O1")

	var a_l: PrologueMapActor = get_actor("P3-01")
	if a_l != null:
		a_l.set_marker_state(not lander_done, "main")
	set_interactable_active("P3-01", true)

	for pair in [
		["P3-02", not mon_done, "main"],
		["P3-03", not vent_done, "clue"],
		["P3-04", not camp_done, "clue"],
		["P3-05", not gate_done, "main"],
	]:
		var act: PrologueMapActor = get_actor(str(pair[0]))
		if act != null:
			act.set_marker_state(lander_done and bool(pair[1]), str(pair[2]))
		set_interactable_active(str(pair[0]), lander_done)

	# 强制战 P3-01：着陆点 + 监测桩 + 外闸完成后出现
	var show_guards: bool = lander_done and mon_done and gate_done and not p1_won
	var a_g: PrologueMapActor = get_actor("P3-06")
	if a_g != null:
		a_g.visible = show_guards
		a_g.set_marker_state(show_guards, "enemy")
	set_interactable_active("P3-06", show_guards)

	# 可选战 P3-O1：通风井查探后出现
	var show_o1: bool = vent_done and not o1_won
	var a_o1: PrologueMapActor = get_actor("P3-07")
	if a_o1 != null:
		a_o1.visible = show_o1
		a_o1.set_marker_state(show_o1, "enemy")
	set_interactable_active("P3-07", show_o1)

	# 船员互动
	for cs in [
		["P3-10", camp_done, "ch3_crew_toma"],
		["P3-11", vent_done, "ch3_crew_seven"],
		["P3-12", true, "ch3_crew_ines"],
	]:
		var cid: String = str(cs[0])
		var vis: bool = bool(cs[1])
		var done: bool = p_state.is_flag_true(str(cs[2]))
		var ca: PrologueMapActor = get_actor(cid)
		if ca != null:
			ca.visible = vis
			ca.set_marker_state(vis and not done, "npc")
		set_interactable_active(cid, vis)

	# 采集点
	var gathered: bool = p_state.is_flag_true("gathered_P3-13")
	set_interactable_active("P3-13", not gathered)
	var g_act: PrologueMapActor = get_actor("P3-13")
	if g_act != null:
		g_act.set_marker_state(not gathered, "clue")

	set_portal_state("P3-14", p_state.is_flag_true("ch3_p1_gate_open") or p1_won)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(390.0, 645.0)
	if not p_state.is_flag_true("ch3_p1_lander"):
		return Vector2(390.0, 645.0)
	if not p_state.is_flag_true("ch3_p1_monitor"):
		return Vector2(780.0, 540.0)
	if not p_state.is_flag_true("ch3_p1_gate"):
		return Vector2(1485.0, 520.0)
	if not p_state.is_battle_won("P3-01"):
		return Vector2(1350.0, 720.0)
	return Vector2(1625.0, 585.0)
