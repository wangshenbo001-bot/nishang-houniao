class_name AreaVenusAnchor
extends PrologueAreaBase

## 第二章《熔压》· S2/S3/S4 压力阀廊 · 压力控制室 · 旧锚 A-1（venus_anchor）
## 三阀配平谜题 → 控制室（312 第 1 段录音 / 两层旧日志 & E-04 / 压力调节模块解锁气压）→ Boss 旧锚 A-1 → S4 结算。


func _configure_area_meta() -> void:
	area_id = "venus_anchor"
	bg_path = "map/venus_anchor/background.png"
	bg_fallback_path = "map/m2_valles/background.png"
	bg_fallback_tint = Color(1.0, 0.78, 0.44, 1.0)
	primary_light_pos = Vector2(1240.0, 620.0)
	primary_light_color = Color(0.95, 0.68, 0.28, 0.28)
	primary_light_radius = 600.0
	particle_mode = "steam"

	register_spawn("from_cloud", Vector2(260.0, 935.0))
	register_spawn("start", Vector2(260.0, 935.0))


func _build_area_collisions() -> void:
	# 上方阀廊拱壁 / 压力管幕 / 控制室北墙与左右立柱（严格贴合北侧护栏底座，保留控制室、格栅桥及圆形 Boss 台开口）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 470.0),
		Vector2(1380.0, 470.0), Vector2(1280.0, 530.0), Vector2(1280.0, 640.0),
		Vector2(655.0, 780.0), Vector2(565.0, 585.0), Vector2(590.0, 520.0),
		Vector2(540.0, 485.0), Vector2(275.0, 515.0), Vector2(265.0, 575.0),
		Vector2(360.0, 600.0), Vector2(470.0, 815.0), Vector2(0.0, 915.0),
	]))
	# 左侧门洞外缘
	add_wall_rect(Rect2(0.0, 915.0, 40.0, 165.0))
	# 主栈桥下方深井（右下支桥以左）
	add_wall_polygon(PackedVector2Array([
		Vector2(40.0, 1045.0), Vector2(340.0, 990.0), Vector2(960.0, 825.0),
		Vector2(1185.0, 1045.0), Vector2(1185.0, 1080.0), Vector2(40.0, 1080.0),
	]))
	# 右下支桥以右至 Boss 圆台下方深井
	add_wall_polygon(PackedVector2Array([
		Vector2(1185.0, 790.0), Vector2(1495.0, 1045.0), Vector2(1920.0, 1045.0),
		Vector2(1920.0, 720.0), Vector2(1745.0, 740.0), Vector2(1410.0, 710.0),
		Vector2(1320.0, 695.0),
	]))
	# 右侧圆顶内壁
	add_wall_polygon(PackedVector2Array([
		Vector2(1760.0, 470.0), Vector2(1920.0, 470.0),
		Vector2(1920.0, 720.0), Vector2(1760.0, 730.0),
	]))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# V2-00 返回甲板（左下主栈桥入口）
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("V2-00", "exit", "返回：浮空锚站甲板")
	add_actor("V2-00", Vector2(120.0, 975.0), back_mark)
	add_portal("V2-00", Vector2(120.0, 975.0), "venus_cloud", "from_anchor", "返回：浮空锚站甲板", "left", "", 52.0, 96.0, back_mark)

	# V2-01 旧维修牌（三阀线索，主栈桥与控制室桥岔口）
	var hint_sign: PrologueMapActor = PrologueMapActor.new()
	hint_sign.setup_marker_only("V2-01", "clue", "旧维修牌")
	add_actor("V2-01", Vector2(675.0, 845.0), hint_sign)
	add_interactable("V2-01", Vector2(675.0, 845.0), 95.0, "interact", "查看旧维修牌", { "hotspot_id": "V2-01", "type": "venus_log", "dialogue_id": "d_v2_corridor", "sets_flag": "ch2_v2_hint_read" }, hint_sign)

	# V2-02 三阀配平站（主栈桥护栏内侧铆接钢甲板中心，正对上方三只黄铜配平手轮）
	var valves_st: PrologueMapActor = PrologueMapActor.new()
	valves_st.setup_marker_only("V2-02", "main", "三阀配平站")
	valves_st.enable_steam(true)
	add_actor("V2-02", Vector2(945.0, 785.0), valves_st)
	add_interactable("V2-02", Vector2(945.0, 785.0), 105.0, "interact", "操作三阀配平站", { "hotspot_id": "V2-02", "type": "venus_valves", "dialogue_id": "d_v2_valves_intro" }, valves_st)

	# V2-03 压力控制室终端（左上控制室 CRT 控制台前，312 第 1 段录音）
	var term: PrologueMapActor = PrologueMapActor.new()
	term.setup_marker_only("V2-03", "main", "控制室终端")
	term.visible = false
	add_actor("V2-03", Vector2(385.0, 540.0), term)
	add_interactable("V2-03", Vector2(385.0, 540.0), 100.0, "interact", "读取控制室终端（312）", { "hotspot_id": "V2-03", "type": "venus_log", "dialogue_id": "d_v2_control", "sets_flag": "ch2_312_seg1" }, term)

	# V2-04 两层旧日志 & 工牌架（控制室右侧壁柜旁，含 E-04 / 林砚）
	var logs_prop: PrologueMapActor = PrologueMapActor.new()
	logs_prop.setup_marker_only("V2-04", "clue", "两层旧日志")
	logs_prop.visible = false
	add_actor("V2-04", Vector2(495.0, 555.0), logs_prop)
	add_interactable("V2-04", Vector2(495.0, 555.0), 95.0, "interact", "查看两层旧日志与工牌架", { "hotspot_id": "V2-04", "type": "venus_log", "dialogue_id": "d_v2_logs", "sets_flag": "ch2_v2_logs" }, logs_prop)

	# V2-05 压力调节模块（阀廊通往圆台入口钢甲板内侧，解锁气压元素 + 4 张核心牌）
	var regulator: PrologueMapActor = PrologueMapActor.new()
	regulator.setup_marker_only("V2-05", "main", "压力调节模块")
	regulator.visible = false
	add_actor("V2-05", Vector2(1145.0, 745.0), regulator)
	add_interactable("V2-05", Vector2(1145.0, 745.0), 100.0, "interact", "接入压力调节模块", { "hotspot_id": "V2-05", "type": "venus_unlock_pressure", "dialogue_id": "d_v2_regulator" }, regulator)

	# V2-06 旧锚 A-1 核心台（右侧圆顶中心主机前，强制 Boss V2-BOSS）
	var boss_dais: PrologueMapActor = PrologueMapActor.new()
	boss_dais.setup_marker_only("V2-06", "enemy", "旧锚 A-1 核心")
	boss_dais.enable_steam(true)
	boss_dais.visible = false
	add_actor("V2-06", Vector2(1560.0, 625.0), boss_dais)
	add_interactable("V2-06", Vector2(1560.0, 625.0), 120.0, "proximity", "旧锚 A-1 核心台", { "hotspot_id": "V2-06", "type": "venus_battle", "battle_id": "V2-BOSS", "dialogue_id": "d_v2_boss_pre" }, boss_dais)

	# V2-07 S4 锚站主控台（圆台西侧甲板，留下 / 启程）
	var console_s4: PrologueMapActor = PrologueMapActor.new()
	console_s4.setup_marker_only("V2-07", "main", "锚站主控台")
	console_s4.visible = false
	add_actor("V2-07", Vector2(1375.0, 610.0), console_s4)
	add_interactable("V2-07", Vector2(1375.0, 610.0), 105.0, "interact", "锚站主控台 · 离站结算", { "hotspot_id": "V2-07", "type": "venus_decide", "dialogue_id": "d_v4_decide" }, console_s4)

	# 船员情感节点（418 名字簿 / 7 抄名单 / 老陈铜牌）
	var n418: PrologueMapActor = PrologueMapActor.new()
	n418.setup_npc_sheet("V2-10", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
	n418.visible = false
	add_actor("V2-10", Vector2(1220.0, 875.0), n418)
	add_interactable("V2-10", Vector2(1220.0, 875.0), 95.0, "interact", "观测廊 · 与 418 交谈", { "hotspot_id": "V2-10", "type": "venus_crew", "dialogue_id": "d_v2_name_book", "sets_flag": "ch2_crew_418_book" }, n418)

	var n7: PrologueMapActor = PrologueMapActor.new()
	n7.setup_npc_sheet("V2-11", "npc_seven.png", 2, 1, 96, 128, 118, "npc", "7")
	n7.visible = false
	add_actor("V2-11", Vector2(485.0, 665.0), n7)
	add_interactable("V2-11", Vector2(485.0, 665.0), 95.0, "interact", "与 7 交谈（工牌架）", { "hotspot_id": "V2-11", "type": "venus_crew", "dialogue_id": "d_v2_seven_names", "sets_flag": "ch2_crew_seven_names" }, n7)

	var chen: PrologueMapActor = PrologueMapActor.new()
	chen.setup_npc_sheet("V2-12", "npc_chen.png", 2, 1, 96, 128, 118, "npc", "老陈")
	chen.visible = false
	add_actor("V2-12", Vector2(810.0, 815.0), chen)
	add_interactable("V2-12", Vector2(810.0, 815.0), 95.0, "interact", "与老陈交谈（焊缝）", { "hotspot_id": "V2-12", "type": "venus_crew", "dialogue_id": "d_v2_chen_tag", "sets_flag": "ch2_crew_chen_tag" }, chen)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var hint_read: bool = p_state.is_flag_true("ch2_v2_hint_read")
	var balanced: bool = p_state.is_flag_true("ch2_valves_balanced")
	var seg1_heard: bool = p_state.is_flag_true("ch2_312_seg1")
	var logs_read: bool = p_state.is_flag_true("ch2_v2_logs")
	var pressure_ok: bool = p_state.is_flag_true("ch2_pressure_unlocked")
	var boss_won: bool = p_state.is_battle_won("V2-BOSS")
	var ch2_done: bool = p_state.is_flag_true("ch2_venus_complete")

	set_portal_state("V2-00", true)

	var a_hint: PrologueMapActor = get_actor("V2-01")
	if a_hint != null:
		a_hint.set_marker_state(not hint_read, "clue")
	set_interactable_active("V2-01", true)

	var a_valves: PrologueMapActor = get_actor("V2-02")
	if a_valves != null:
		a_valves.set_marker_state(not balanced, "main")
	set_interactable_active("V2-02", true)

	# 压力控制室：三阀配平后开放
	var a_term: PrologueMapActor = get_actor("V2-03")
	if a_term != null:
		a_term.visible = balanced
		a_term.set_marker_state(balanced and not seg1_heard, "main")
	set_interactable_active("V2-03", balanced)

	var a_logs: PrologueMapActor = get_actor("V2-04")
	if a_logs != null:
		a_logs.visible = balanced
		a_logs.set_marker_state(balanced and not logs_read, "clue")
	set_interactable_active("V2-04", balanced)

	var a_reg: PrologueMapActor = get_actor("V2-05")
	if a_reg != null:
		a_reg.visible = balanced
		a_reg.set_marker_state(seg1_heard and not pressure_ok, "main")
	set_interactable_active("V2-05", balanced and not pressure_ok)

	# Boss 旧锚 A-1：解锁气压后出现，击败后隐藏
	var show_boss: bool = pressure_ok and not boss_won
	var a_boss: PrologueMapActor = get_actor("V2-06")
	if a_boss != null:
		a_boss.visible = show_boss
		a_boss.set_marker_state(show_boss, "enemy")
	set_interactable_active("V2-06", show_boss)

	# S4 结算台：击败 Boss 后出现，选择“留下”后保持可重复交互
	var a_s4: PrologueMapActor = get_actor("V2-07")
	if a_s4 != null:
		a_s4.visible = boss_won
		a_s4.set_marker_state(boss_won and not ch2_done, "main")
	set_interactable_active("V2-07", boss_won)

	# 船员情感点
	var crew_specs: Array = [
		["V2-10", seg1_heard, "ch2_crew_418_book"],
		["V2-11", logs_read, "ch2_crew_seven_names"],
		["V2-12", logs_read, "ch2_crew_chen_tag"],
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


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(675.0, 845.0)
	if not p_state.is_flag_true("ch2_valves_balanced"):
		return Vector2(945.0, 785.0)
	if not p_state.is_flag_true("ch2_312_seg1"):
		return Vector2(385.0, 540.0)
	if not p_state.is_flag_true("ch2_pressure_unlocked"):
		return Vector2(1145.0, 745.0)
	if not p_state.is_battle_won("V2-BOSS"):
		return Vector2(1560.0, 625.0)
	return Vector2(1375.0, 610.0)
