class_name AreaLhsCanyon
extends PrologueAreaBase

## 第七章《高重》· S1 LHS 1140 b 高重玄武岩峡谷与矿站外壁（lhs_canyon）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：K-7 沉重着陆坪（1.87g / 20.1 km/s / 稠密大气慢尘）→ 压弯的旧钢桁架（老陈）→
## 致密岩层测绘点（林砚 5.9 g/cm³ 与配重缆力臂比例）→ 伊内斯 / 托马船员节点 →
## 强制战 L7-01 高重矿机×2（奖励配重坠落 ballast_drop）→ 可选战 L7-O1 旧矿站守卫（奖励模块高重反射 high_g_reflex）→
## 矿站配重井闸口（通往 lhs_mine）。


func _configure_area_meta() -> void:
	area_id = "lhs_canyon"
	bg_path = "map/lhs_canyon/background.png"
	primary_light_pos = Vector2(1080.0, 400.0)
	primary_light_color = Color(0.70, 0.52, 1.0, 0.24)
	primary_light_radius = 660.0
	particle_mode = "slow_dust"

	register_spawn("start", Vector2(380.0, 710.0))
	register_spawn("from_mine", Vector2(1515.0, 635.0))


func _build_area_collisions() -> void:
	# 北侧玄武岩峭壁、断裂钢桁架与中央深谷裂口（封闭上方峡谷，引导经停泊坪阶梯→下桥→矿站闸口）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 535.0),
		Vector2(1635.0, 540.0), Vector2(1310.0, 555.0), Vector2(1245.0, 630.0),
		Vector2(980.0, 775.0), Vector2(880.0, 815.0), Vector2(780.0, 735.0),
		Vector2(745.0, 600.0), Vector2(615.0, 545.0), Vector2(320.0, 550.0),
		Vector2(130.0, 645.0), Vector2(0.0, 645.0),
	]))
	# 东南部桥下深渊（防止坠入裂谷）
	add_wall_polygon(PackedVector2Array([
		Vector2(1045.0, 910.0), Vector2(1345.0, 745.0), Vector2(1675.0, 755.0),
		Vector2(1725.0, 1080.0), Vector2(1020.0, 1080.0),
	]))
	# 左侧峡谷断崖
	add_wall_rect(Rect2(0.0, 645.0, 115.0, 435.0))
	# 右侧矿站外壁护墙
	add_wall_rect(Rect2(1675.0, 535.0, 245.0, 545.0))
	# 底部玄武岩脊边界
	add_wall_rect(Rect2(115.0, 1005.0, 910.0, 75.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"L7-01H",
		Vector2(490.0, 665.0),
		"main",
		"K-7 沉重着陆坪",
		"核查 K-7 在 1.87g 下的着陆姿态与大气读数",
		{ "hotspot_id": "L7-01H", "type": "lhs_log", "dialogue_id": "d_l7_landing", "sets_flag": "ch7_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"L7-02H",
		Vector2(620.0, 625.0),
		"main",
		"压弯的旧钢桁架",
		"查看被自重压弯的旧钢桁架",
		{ "hotspot_id": "L7-02H", "type": "lhs_log", "dialogue_id": "d_l7_truss", "sets_flag": "ch7_p1_truss" },
		100.0
	)
	register_marker_hotspot(
		"L7-03H",
		Vector2(1290.0, 665.0),
		"main",
		"致密岩层测绘点",
		"与林砚测绘致密玄武岩与配重缆力臂",
		{ "hotspot_id": "L7-03H", "type": "lhs_log", "dialogue_id": "d_l7_geology", "sets_flag": "ch7_p1_geology" },
		100.0
	)
	register_marker_hotspot(
		"L7-04H",
		Vector2(1425.0, 665.0),
		"enemy",
		"高重矿机×2",
		"高重矿机×2",
		{ "hotspot_id": "L7-04H", "type": "lhs_battle", "battle_id": "L7-01", "dialogue_id": "d_l7_haulers_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"L7-05H",
		Vector2(795.0, 905.0),
		"enemy",
		"旧矿站守卫（可选）",
		"拦截：峡谷南侧旧矿站守卫（可选）",
		{ "hotspot_id": "L7-05H", "type": "lhs_battle", "battle_id": "L7-O1", "dialogue_id": "d_l7_guard_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"L7-10H",
		Vector2(905.0, 880.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（负重护卫与旧矿站守卫）",
		{ "hotspot_id": "L7-10H", "type": "lhs_crew", "dialogue_id": "d_l7_toma", "sets_flag": "ch7_crew_toma" }
	)
	register_npc_hotspot(
		"L7-11H",
		Vector2(290.0, 790.0),
		"npc_ines.png",
		"伊内斯",
		"与伊内斯交谈（高蛋白热肉汤）",
		{ "hotspot_id": "L7-11H", "type": "lhs_crew", "dialogue_id": "d_l7_ines", "sets_flag": "ch7_crew_ines" }
	)
	register_marker_hotspot(
		"L7-13H",
		Vector2(695.0, 955.0),
		"clue",
		"玄武岩铁屑",
		"拾取：铁屑",
		{ "hotspot_id": "L7-13H", "type": "lhs_gather", "resource_id": "iron_dust", "amount": 1 },
		85.0
	)

	var to_mine: PrologueMapActor = PrologueMapActor.new()
	to_mine.setup_marker_only("L7-14H", "exit", "进入：矿站配重层")
	add_actor("L7-14H", Vector2(1560.0, 595.0), to_mine)
	add_portal(
		"L7-14H",
		Vector2(1560.0, 595.0),
		"lhs_mine",
		"from_canyon",
		"进入：矿站配重层",
		"right",
		"先核查着陆坪与岩层测绘并击退高重矿机，解除配重井闸口封锁",
		52.0,
		96.0,
		to_mine
	)
	mount_hub_wild_portal("lhs_1140_b", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch7_p1_landing")
	var truss_done: bool = p_state.is_flag_true("ch7_p1_truss")
	var geo_done: bool = p_state.is_flag_true("ch7_p1_geology")
	var h_won: bool = p_state.is_battle_won("L7-01")
	var o_won: bool = p_state.is_battle_won("L7-O1")
	var toma_done: bool = p_state.is_flag_true("ch7_crew_toma")

	sync_hotspot_state("L7-01H", true, not land_done, true, "main")
	sync_hotspot_state("L7-02H", true, land_done and not truss_done, land_done, "main")
	sync_hotspot_state("L7-03H", true, land_done and not geo_done, land_done, "main")

	var show_haulers: bool = land_done and geo_done and not h_won
	sync_hotspot_state("L7-04H", show_haulers, show_haulers, show_haulers, "enemy")

	var show_guard: bool = land_done and toma_done and not o_won
	sync_hotspot_state("L7-05H", show_guard, show_guard, show_guard, "enemy")

	sync_hotspot_state("L7-10H", land_done, land_done and not toma_done, land_done, "npc")
	sync_hotspot_state("L7-11H", true, not p_state.is_flag_true("ch7_crew_ines"), true, "npc")

	var gathered: bool = p_state.is_flag_true("gathered_L7-13H")
	sync_hotspot_state("L7-13H", true, not gathered, not gathered, "clue")

	var gate_ready: bool = h_won or p_state.is_flag_true("ch7_p1_gate_open")
	set_portal_state("L7-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(490.0, 665.0)
	if not p_state.is_flag_true("ch7_p1_landing"):
		return Vector2(490.0, 665.0)
	if not p_state.is_flag_true("ch7_p1_geology"):
		return Vector2(1290.0, 665.0)
	if not p_state.is_battle_won("L7-01"):
		return Vector2(1425.0, 665.0)
	return Vector2(1560.0, 595.0)
