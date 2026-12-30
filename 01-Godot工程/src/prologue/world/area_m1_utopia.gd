class_name AreaM1Utopia
extends PrologueAreaBase

## 第一章《赤沙》· S1 乌托邦平原（K-7 迫降点）
## 三个元素修复（起落架=重力 / 进气口=动能 / 冰层=热能）+ 7 的旧天线 + 两台清扫机。
## 交互与剧情在 prologue_main.gd 的 mars_* 热点分支处理。


func _configure_area_meta() -> void:
	area_id = "m1_utopia"
	bg_path = "map/m1_utopia/background.png"
	primary_light_pos = Vector2(1200.0, 560.0)
	primary_light_color = Color(1.0, 0.72, 0.42, 0.24)
	primary_light_radius = 520.0
	particle_mode = "warm_dust"

	register_spawn("start", Vector2(1180.0, 700.0))
	register_spawn("from_s2", Vector2(1300.0, 735.0))


func _build_area_collisions() -> void:
	# 远景：天空 / 沙丘 / 钻井塔（不可走）
	add_wall_rect(Rect2(0.0, 0.0, 1920.0, 540.0))
	# K-7 船身（斜插在沙丘里）
	add_wall_rect(Rect2(800.0, 540.0, 900.0, 120.0))
	# 左侧旧太阳能板残骸
	add_wall_rect(Rect2(0.0, 540.0, 560.0, 360.0))
	# 右侧岩壁 / 岩架
	add_wall_rect(Rect2(1680.0, 540.0, 240.0, 300.0))
	# 右下角岩石
	add_wall_rect(Rect2(1400.0, 900.0, 520.0, 180.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# M1-02 起落架（陷沙）
	var gear: PrologueMapActor = PrologueMapActor.new()
	gear.setup_prop("M1-02", "mars_gear.png", "main", 0.52, 0.86, "起落架")
	add_actor("M1-02", Vector2(700.0, 640.0), gear)
	add_interactable("M1-02", Vector2(700.0, 660.0), 95.0, "interact", "处理陷沙的起落架", { "hotspot_id": "M1-02", "type": "mars_repair", "repair_kind": "gear", "requires_element": "gravity", "label": "起落架", "dialogue_id": "d_m1_gear" }, gear)

	# M1-03 进气口（堵沙）
	var intake: PrologueMapActor = PrologueMapActor.new()
	intake.setup_prop("M1-03", "mars_intake.png", "main", 0.50, 0.84, "进气口")
	add_actor("M1-03", Vector2(1000.0, 680.0), intake)
	add_interactable("M1-03", Vector2(1000.0, 700.0), 95.0, "interact", "清理被沙堵死的进气口", { "hotspot_id": "M1-03", "type": "mars_repair", "repair_kind": "intake", "requires_element": "kinetic", "label": "进气口", "dialogue_id": "d_m1_intake" }, intake)

	# M1-04 冰层
	var ice: PrologueMapActor = PrologueMapActor.new()
	ice.setup_prop("M1-04", "mars_ice.png", "main", 0.62, 0.82, "冰层")
	add_actor("M1-04", Vector2(1485.0, 780.0), ice)
	add_interactable("M1-04", Vector2(1485.0, 800.0), 100.0, "interact", "处理岩架下的冰层", { "hotspot_id": "M1-04", "type": "mars_repair", "repair_kind": "ice", "requires_element": "thermal", "label": "冰层", "dialogue_id": "d_m1_ice" }, ice)

	# M1-05 7 号 + 旧天线（旧太阳能板残骸旁）
	var seven: PrologueMapActor = PrologueMapActor.new()
	seven.setup_npc_sheet("M1-05", "npc_seven.png", 2, 1, 96, 128, 118, "main", "7 号")
	add_actor("M1-05", Vector2(650.0, 790.0), seven)
	add_interactable("M1-05", Vector2(650.0, 800.0), 95.0, "interact", "与 7 号交谈（旧天线）", { "hotspot_id": "M1-05", "type": "npc", "dialogue_id": "d_m1_antenna", "sets_flag": "m1_antenna_found" }, seven)

	# M1-06 两台清扫机（从沙里站起；战斗前隐藏，修完三处后出现）
	var sw1: PrologueMapActor = PrologueMapActor.new()
	sw1.setup_prop("M1-06A", "mars_sweeper.png", "main", 0.46, 0.84, "清扫机 C-1")
	sw1.visible = false
	add_actor("M1-06A", Vector2(900.0, 830.0), sw1)
	var sw2: PrologueMapActor = PrologueMapActor.new()
	sw2.setup_prop("M1-06B", "mars_sweeper.png", "main", 0.46, 0.84, "清扫机 C-2")
	sw2.visible = false
	add_actor("M1-06B", Vector2(1040.0, 860.0), sw2)
	var sw_mark: PrologueMapActor = PrologueMapActor.new()
	sw_mark.setup_marker_only("M1-06", "main", "两台清扫机")
	add_actor("M1-06", Vector2(960.0, 840.0), sw_mark)
	add_interactable("M1-06", Vector2(960.0, 840.0), 105.0, "proximity", "清扫机（沙暴逼近）", { "hotspot_id": "M1-06", "type": "mars_battle", "battle_id": "M1-01", "dialogue_id": "d_m1_sweeper" }, sw_mark)

	# M1-07 K-7 舱门（战后回船听老陈结论）
	var finish_mark: PrologueMapActor = PrologueMapActor.new()
	finish_mark.setup_marker_only("M1-07", "main", "K-7 舱门")
	add_actor("M1-07", Vector2(1180.0, 700.0), finish_mark)
	add_interactable("M1-07", Vector2(1180.0, 700.0), 95.0, "interact", "回到 K-7 舱门前", { "hotspot_id": "M1-07", "type": "mars_finish", "dialogue_id": "d_m1_s1_end" }, finish_mark)

	# K-7 舱门旁常驻同伴（老陈与 418 火星野外防风姿态，视觉陪伴无额外热点干扰）
	var crew_chen: PrologueMapActor = PrologueMapActor.new()
	crew_chen.setup_npc_sheet("M1_CHEN", "npc_chen.png", 2, 1, 96, 128, 118, "none", "老陈")
	add_actor("M1_CHEN", Vector2(1105.0, 708.0), crew_chen)

	var crew_418: PrologueMapActor = PrologueMapActor.new()
	crew_418.setup_npc_sheet("M1_418", "npc_418_sheet.png", 4, 4, 96, 128, 118, "none", "418")
	crew_418.set_npc_facing_left(true)
	add_actor("M1_418", Vector2(1258.0, 705.0), crew_418)

	# 采集点：氧化铁粉尘 ×2、旧电池 ×1
	for g in [
		["M1-09", "氧化铁粉尘", Vector2(640.0, 995.0), "iron_dust"],
		["M1-10", "氧化铁粉尘", Vector2(1390.0, 885.0), "iron_dust"],
		["M1-11", "旧电池", Vector2(605.0, 760.0), "old_battery"],
	]:
		var g_mark: PrologueMapActor = PrologueMapActor.new()
		g_mark.setup_marker_only(str(g[0]), "clue", str(g[1]))
		add_actor(str(g[0]), g[2], g_mark)
		add_interactable(str(g[0]), g[2], 80.0, "interact", "拾取：%s" % str(g[1]), { "hotspot_id": str(g[0]), "type": "mars_gather", "resource_id": str(g[3]), "amount": 1 }, g_mark)

	# M1-08 前往水手谷 · 阿瑞斯-1（S1 完成后解锁）
	var to_m2: PrologueMapActor = PrologueMapActor.new()
	to_m2.setup_marker_only("M1-08", "exit", "前往：水手谷 · 阿瑞斯-1")
	add_actor("M1-08", Vector2(1300.0, 700.0), to_m2)
	add_portal(
		"M1-08",
		Vector2(1300.0, 700.0),
		"m2_valles",
		"from_m1",
		"前往：水手谷 · 阿瑞斯-1",
		"right",
		"先完成 S1：三处修复、7 的天线、击退清扫机，并回到 K-7 舱门",
		52.0,
		96.0,
		to_m2
	)
	mount_hub_wild_portal("mars", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var gear_fixed: bool = p_state.is_flag_true("m1_gear_fixed")
	var intake_fixed: bool = p_state.is_flag_true("m1_intake_fixed")
	var ice_fixed: bool = p_state.is_flag_true("m1_ice_fixed")
	var antenna_found: bool = p_state.is_flag_true("m1_antenna_found")
	var battle_won: bool = p_state.is_battle_won("M1-01")
	var all_fixed: bool = gear_fixed and intake_fixed and ice_fixed

	var a_gear: PrologueMapActor = get_actor("M1-02")
	if a_gear != null:
		a_gear.set_marker_state(not gear_fixed, "main")
	set_interactable_active("M1-02", not gear_fixed)

	var a_intake: PrologueMapActor = get_actor("M1-03")
	if a_intake != null:
		a_intake.set_marker_state(not intake_fixed, "main")
	set_interactable_active("M1-03", not intake_fixed)

	var a_ice: PrologueMapActor = get_actor("M1-04")
	if a_ice != null:
		a_ice.set_marker_state(not ice_fixed, "main")
	set_interactable_active("M1-04", not ice_fixed)

	var a_seven: PrologueMapActor = get_actor("M1-05")
	if a_seven != null:
		a_seven.set_marker_state(not antenna_found, "main")

	# 清扫机：三处修完 + 拿到天线信号后才出现；打赢后消失
	var show_sweepers: bool = all_fixed and antenna_found and not battle_won
	var sw1: PrologueMapActor = get_actor("M1-06A")
	if sw1 != null:
		sw1.visible = show_sweepers
	var sw2: PrologueMapActor = get_actor("M1-06B")
	if sw2 != null:
		sw2.visible = show_sweepers
	var a_battle: PrologueMapActor = get_actor("M1-06")
	if a_battle != null:
		a_battle.set_marker_state(show_sweepers, "main")
	set_interactable_active("M1-06", show_sweepers)

	var a_finish: PrologueMapActor = get_actor("M1-07")
	if a_finish != null:
		a_finish.set_marker_state(battle_won and not p_state.is_flag_true("m1_s1_complete"), "main")
	set_interactable_active("M1-07", battle_won)

	# 去水手谷：S1 收尾对话完成后解锁
	set_portal_state("M1-08", p_state.is_flag_true("m1_s1_complete"))

	# 采集点：采过一次就暗掉
	for gid: String in ["M1-09", "M1-10", "M1-11"]:
		var gathered: bool = p_state.is_flag_true("gathered_%s" % gid)
		set_interactable_active(gid, not gathered)
		var g_actor: PrologueMapActor = get_actor(gid)
		if g_actor != null:
			g_actor.set_marker_state(not gathered, "clue")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(700.0, 660.0)
	if not p_state.is_flag_true("m1_gear_fixed"):
		return Vector2(700.0, 660.0)
	if not p_state.is_flag_true("m1_intake_fixed"):
		return Vector2(1000.0, 700.0)
	if not p_state.is_flag_true("m1_ice_fixed"):
		return Vector2(1485.0, 800.0)
	if not p_state.is_flag_true("m1_antenna_found"):
		return Vector2(650.0, 800.0)
	if not p_state.is_battle_won("M1-01"):
		return Vector2(960.0, 840.0)
	return Vector2(1180.0, 700.0)
