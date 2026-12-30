class_name AreaK218bSea
extends PrologueAreaBase

## 第九章《深蓝》· S1 K2-18b 全海洋漂浮前哨外环甲板（k218b_sea）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 硬科幻约束：100% 全海洋零陆地、1.27 g、富氢还原大气（CH4/CO2/DMS 线索）、纯漂浮环甲板构造。
## 流程：K-7 浮环系泊坪 → 林砚 Hycean 大气采样桅 → 伊内斯 / 托马 / 老陈船员节点 →
## 强制战 D9-01 深海潜航机×2（奖励 spore_cloud + regrow）→ 可选战 D9-O1 深海有机物群（奖励 bio_loop + parasite）→
## 水密升降闸口（通往 k218b_lab）。


func _configure_area_meta() -> void:
	area_id = "k218b_sea"
	bg_path = "map/k218b_sea/background.png"
	primary_light_pos = Vector2(960.0, 420.0)
	primary_light_color = Color(0.32, 0.78, 0.96, 0.24)
	primary_light_radius = 700.0
	particle_mode = "mist"

	register_spawn("start", Vector2(300.0, 645.0))
	register_spawn("from_lab", Vector2(1415.0, 480.0))


func _build_area_collisions() -> void:
	# 北侧海面与中央涌浪海湾（沿左浮台护栏、木栈桥北沿、钢格栅桥北护栏、采样桅浮台与东侧升降塔闸台边缘严格贴合，零悬空涉水）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 415.0),
		Vector2(1555.0, 415.0), Vector2(1455.0, 392.0), Vector2(1345.0, 448.0),
		Vector2(1115.0, 595.0), Vector2(1040.0, 582.0), Vector2(905.0, 648.0),
		Vector2(955.0, 695.0), Vector2(780.0, 795.0), Vector2(582.0, 628.0),
		Vector2(648.0, 588.0), Vector2(648.0, 505.0), Vector2(510.0, 428.0),
		Vector2(385.0, 405.0), Vector2(145.0, 455.0), Vector2(0.0, 465.0),
	]))
	# 南侧深蓝海面（紧贴左浮台底沿、西南木栈桥南沿、南侧钢格栅桥南护栏、采样桅浮台东南沿与东侧栈桥南护栏）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 750.0), Vector2(185.0, 775.0), Vector2(435.0, 775.0),
		Vector2(465.0, 725.0), Vector2(745.0, 895.0), Vector2(835.0, 890.0),
		Vector2(1055.0, 758.0), Vector2(1120.0, 775.0), Vector2(1252.0, 695.0),
		Vector2(1215.0, 665.0), Vector2(1435.0, 522.0), Vector2(1555.0, 565.0),
		Vector2(1590.0, 535.0), Vector2(1920.0, 535.0), Vector2(1920.0, 1080.0),
		Vector2(0.0, 1080.0),
	]))
	# 左侧浮环护栏与木箱区
	add_wall_rect(Rect2(0.0, 465.0, 145.0, 285.0))
	# 右侧水密升降塔外壁挡墙（封死闸门右侧溅水沿）
	add_wall_polygon(PackedVector2Array([
		Vector2(1555.0, 415.0), Vector2(1920.0, 415.0),
		Vector2(1920.0, 540.0), Vector2(1585.0, 540.0),
		Vector2(1592.0, 470.0),
	]))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"D9-01H",
		Vector2(420.0, 575.0),
		"main",
		"K-7 浮环系泊坪",
		"检查浮环系泊索与右臂核心耐压读数",
		{ "hotspot_id": "D9-01H", "type": "k218b_log", "dialogue_id": "d_k9_landing", "sets_flag": "ch9_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"D9-02H",
		Vector2(975.0, 655.0),
		"main",
		"Hycean 大气采样桅",
		"与林砚读取富氢大气光谱与培养槽约束",
		{ "hotspot_id": "D9-02H", "type": "k218b_log", "dialogue_id": "d_k9_atmo", "sets_flag": "ch9_p1_atmo" },
		100.0
	)
	register_marker_hotspot(
		"D9-03H",
		Vector2(1320.0, 535.0),
		"enemy",
		"深海潜航机×2",
		"深海潜航机×2",
		{ "hotspot_id": "D9-03H", "type": "k218b_battle", "battle_id": "D9-01", "dialogue_id": "d_k9_divers_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"D9-04H",
		Vector2(485.0, 495.0),
		"enemy",
		"深海有机物群（可选）",
		"清理：北侧浮环水线下深海有机物群（可选）",
		{ "hotspot_id": "D9-04H", "type": "k218b_battle", "battle_id": "D9-O1", "dialogue_id": "d_k9_biomass_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"D9-10H",
		Vector2(235.0, 565.0),
		"npc_ines.png",
		"伊内斯",
		"与伊内斯交谈（全海洋零陆地与高盐海风）",
		{ "hotspot_id": "D9-10H", "type": "k218b_crew", "dialogue_id": "d_k9_ines", "sets_flag": "ch9_crew_ines" }
	)
	register_npc_hotspot(
		"D9-11H",
		Vector2(545.0, 565.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（旧队封存印记与深海有机物群）",
		{ "hotspot_id": "D9-11H", "type": "k218b_crew", "dialogue_id": "d_k9_toma", "sets_flag": "ch9_crew_toma" }
	)
	register_npc_hotspot(
		"D9-12H",
		Vector2(1135.0, 710.0),
		"npc_chen.png",
		"老陈",
		"与老陈交谈（旧补丁焊缝与底舱生物反应堆）",
		{ "hotspot_id": "D9-12H", "type": "k218b_crew", "dialogue_id": "d_k9_chen", "sets_flag": "ch9_crew_chen" }
	)

	var to_lab: PrologueMapActor = PrologueMapActor.new()
	to_lab.setup_marker_only("D9-14H", "exit", "下潜：水下耐压培养舱")
	add_actor("D9-14H", Vector2(1525.0, 465.0), to_lab)
	add_portal(
		"D9-14H",
		Vector2(1525.0, 465.0),
		"k218b_lab",
		"from_sea",
		"下潜：水下耐压培养舱",
		"right",
		"先核对浮环系泊读数与大气采样桅，并击退外环深海潜航机解锁水密闸口",
		52.0,
		96.0,
		to_lab
	)
	mount_hub_wild_portal("k2_18b", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch9_p1_landing")
	var atmo_done: bool = p_state.is_flag_true("ch9_p1_atmo")
	var toma_done: bool = p_state.is_flag_true("ch9_crew_toma")
	var d_won: bool = p_state.is_battle_won("D9-01")
	var o_won: bool = p_state.is_battle_won("D9-O1")

	sync_hotspot_state("D9-01H", true, not land_done, true, "main")
	sync_hotspot_state("D9-02H", true, land_done and not atmo_done, land_done, "main")

	var show_divers: bool = land_done and atmo_done and not d_won
	sync_hotspot_state("D9-03H", show_divers, show_divers, show_divers, "enemy")

	var show_biomass: bool = land_done and toma_done and not o_won
	sync_hotspot_state("D9-04H", show_biomass, show_biomass, show_biomass, "enemy")

	sync_hotspot_state("D9-10H", true, not p_state.is_flag_true("ch9_crew_ines"), true, "npc")
	sync_hotspot_state("D9-11H", land_done, land_done and not toma_done, land_done, "npc")
	sync_hotspot_state("D9-12H", land_done, land_done and not p_state.is_flag_true("ch9_crew_chen"), land_done, "npc")

	var gate_ready: bool = d_won or p_state.is_flag_true("ch9_p1_gate_open")
	set_portal_state("D9-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(420.0, 575.0)
	if not p_state.is_flag_true("ch9_p1_landing"):
		return Vector2(420.0, 575.0)
	if not p_state.is_flag_true("ch9_p1_atmo"):
		return Vector2(975.0, 655.0)
	if not p_state.is_battle_won("D9-01"):
		return Vector2(1320.0, 535.0)
	return Vector2(1525.0, 465.0)
