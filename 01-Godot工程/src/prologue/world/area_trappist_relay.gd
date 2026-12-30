class_name AreaTrappistRelay
extends PrologueAreaBase

## 第六章《磁暴》· S2/S3/S4 TRAPPIST-1e 磁层中继控制室（trappist_relay）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：线圈维护日志（极向/环向互补与接地流约束，零字面序列）→ 主谜题：磁层天线三线圈同相阵列 →
## 电容缓冲柜（领余熵电容 entropy_capacitor）→ 312 第 5 段录音终端 → 苗岚 / 7 / 林砚 / 418 船员节点 →
## 强制 Boss E6-BOSS 磁暴中继 E-1 → S4 航线结算台（宜居度 18% / 发放 resonance_capacitor EP 5→6 / 解锁 lhs_1140_b）。


func _configure_area_meta() -> void:
	area_id = "trappist_relay"
	bg_path = "map/trappist_relay/background.png"
	primary_light_pos = Vector2(1120.0, 500.0)
	primary_light_color = Color(0.42, 0.76, 1.0, 0.26)
	primary_light_radius = 650.0
	particle_mode = "sparks"

	register_spawn("from_plain", Vector2(390.0, 645.0))
	register_spawn("start", Vector2(390.0, 645.0))
	register_s4_spawn(Vector2(1335.0, 650.0))


func _build_area_collisions() -> void:
	# 北侧防磁气闸门框、三组巨型超导线圈基座与高压铁栅背墙
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 470.0),
		Vector2(1680.0, 475.0), Vector2(1360.0, 470.0), Vector2(960.0, 480.0),
		Vector2(620.0, 520.0), Vector2(380.0, 540.0), Vector2(210.0, 555.0),
		Vector2(0.0, 575.0),
	]))
	# 左下管沟与护栏下方低坑（限制玩家停留在格栅栈桥与主地板上）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 575.0), Vector2(210.0, 575.0), Vector2(250.0, 665.0),
		Vector2(610.0, 995.0), Vector2(610.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 中央弧形控制台实体（留出北侧宽阔走廊通往右侧八角平台）
	add_wall_polygon(PackedVector2Array([
		Vector2(785.0, 695.0), Vector2(1090.0, 695.0), Vector2(1235.0, 800.0),
		Vector2(1235.0, 975.0), Vector2(1065.0, 975.0), Vector2(1065.0, 825.0),
		Vector2(860.0, 825.0), Vector2(785.0, 855.0),
	]))
	# 右侧与右下高压母线护墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1775.0, 470.0), Vector2(1920.0, 470.0),
		Vector2(1920.0, 1080.0), Vector2(1505.0, 1080.0),
		Vector2(1745.0, 865.0), Vector2(1795.0, 645.0),
	]))
	# 底部钢格栅护栏
	add_wall_rect(Rect2(610.0, 1015.0, 900.0, 65.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("E6R-00", "exit", "返回：黑岩原野")
	add_actor("E6R-00", Vector2(260.0, 595.0), back_mark)
	add_portal("E6R-00", Vector2(260.0, 595.0), "trappist_plain", "from_relay", "返回：黑岩原野", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"E6R-01",
		Vector2(640.0, 585.0),
		"main",
		"线圈维护日志",
		"读取旧磁层天线相位维护日志",
		{ "hotspot_id": "E6R-01", "type": "trappist_log", "dialogue_id": "d_tp6_coil_log", "sets_flag": "ch6_s2_coil_log" },
		100.0
	)
	register_marker_hotspot(
		"E6R-02",
		Vector2(785.0, 595.0),
		"main",
		"磁层天线控制台",
		"校准三组超导线圈相位",
		{ "hotspot_id": "E6R-02", "type": "trappist_antenna_puzzle", "dialogue_id": "d_tp6_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"E6R-03",
		Vector2(1010.0, 540.0),
		"main",
		"余熵电容缓存柜",
		"接入电容缓存柜（领余熵电容）",
		{ "hotspot_id": "E6R-03", "type": "trappist_capacitor_reward", "dialogue_id": "d_tp6_capacitor_room" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"E6R-04",
		Vector2(1235.0, 620.0),
		"main",
		"中继主控记录仪",
		"读取终端（312 第 5 段）",
		{ "hotspot_id": "E6R-04", "type": "trappist_log", "dialogue_id": "d_tp6_312_seg5", "sets_flag": "ch6_312_seg5" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"E6R-06",
		Vector2(1595.0, 665.0),
		"enemy",
		"磁暴中继 E-1",
		"磁暴中继 E-1",
		{ "hotspot_id": "E6R-06", "type": "trappist_battle", "battle_id": "E6-BOSS", "dialogue_id": "d_tp6_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"E6R-07",
		Vector2(1385.0, 615.0),
		"main",
		"磁层航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "E6R-07", "type": "trappist_decide", "dialogue_id": "d_tp6_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"E6R-05",
		Vector2(520.0, 735.0),
		"npc_miao.png",
		"苗岚",
		"与苗岚交谈（核心电磁感应监测）",
		{ "hotspot_id": "E6R-05", "type": "trappist_crew", "dialogue_id": "d_tp6_miao", "sets_flag": "ch6_crew_miao" }
	)
	register_npc_hotspot(
		"E6R-10",
		Vector2(675.0, 665.0),
		"npc_seven.png",
		"7",
		"与 7 交谈（回收队加密校验包）",
		{ "hotspot_id": "E6R-10", "type": "trappist_crew", "dialogue_id": "d_tp6_seven", "sets_flag": "ch6_crew_seven" },
		2,
		1,
		90.0,
		false
	)
	register_marker_hotspot(
		"E6R-11",
		Vector2(685.0, 865.0),
		"npc",
		"林砚 · 大气谱仪台",
		"与林砚核对 18% 宜居度与磁暴剥蚀数据",
		{ "hotspot_id": "E6R-11", "type": "trappist_crew", "dialogue_id": "d_tp6_linyan", "sets_flag": "ch6_crew_linyan" },
		95.0
	)
	register_npc_hotspot(
		"E6R-12",
		Vector2(1385.0, 735.0),
		"npc_418_sheet.png",
		"418",
		"与 418 交谈（稀薄空气与电脉冲）",
		{ "hotspot_id": "E6R-12", "type": "trappist_crew", "dialogue_id": "d_tp6_418", "sets_flag": "ch6_crew_418" },
		4,
		4,
		95.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch6_s2_coil_log")
	var ant_solved: bool = p_state.is_flag_true("ch6_antenna_solved")
	var cap_done: bool = p_state.is_flag_true("ch6_s2_capacitor_claimed")
	var seg5_done: bool = p_state.is_flag_true("ch6_312_seg5")
	var boss_won: bool = p_state.is_battle_won("E6-BOSS")
	var ch6_done: bool = p_state.is_flag_true("ch6_trappist_complete")

	set_portal_state("E6R-00", true)
	sync_hotspot_state("E6R-01", true, not log_done, true, "main")
	sync_hotspot_state("E6R-02", true, log_done and not ant_solved, true, "main")
	sync_hotspot_state("E6R-03", ant_solved, ant_solved and not cap_done, ant_solved, "main")
	sync_hotspot_state("E6R-04", ant_solved, ant_solved and cap_done and not seg5_done, ant_solved, "main")

	var show_boss: bool = seg5_done and not boss_won
	sync_hotspot_state("E6R-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("E6R-07", boss_won, boss_won and not ch6_done, boss_won, "main")

	sync_hotspot_state("E6R-05", true, not p_state.is_flag_true("ch6_crew_miao"), true, "npc")
	sync_hotspot_state("E6R-10", ant_solved, ant_solved and not p_state.is_flag_true("ch6_crew_seven"), ant_solved, "npc")
	sync_hotspot_state("E6R-11", true, not p_state.is_flag_true("ch6_crew_linyan"), true, "npc")
	sync_hotspot_state("E6R-12", seg5_done, seg5_done and not p_state.is_flag_true("ch6_crew_418"), seg5_done, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(640.0, 585.0)
	if not p_state.is_flag_true("ch6_s2_coil_log"):
		return Vector2(640.0, 585.0)
	if not p_state.is_flag_true("ch6_antenna_solved"):
		return Vector2(785.0, 595.0)
	if not p_state.is_flag_true("ch6_s2_capacitor_claimed"):
		return Vector2(1010.0, 540.0)
	if not p_state.is_flag_true("ch6_312_seg5"):
		return Vector2(1235.0, 620.0)
	if not p_state.is_battle_won("E6-BOSS"):
		return Vector2(1595.0, 665.0)
	return Vector2(1385.0, 615.0)
