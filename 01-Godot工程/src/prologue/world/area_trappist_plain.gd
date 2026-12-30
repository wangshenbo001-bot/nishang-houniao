class_name AreaTrappistPlain
extends PrologueAreaBase

## 第六章《磁暴》· S1 TRAPPIST-1e 黑岩原野与磁层天线塔群（trappist_plain）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：K-7 绝缘停泊坪 → 地磁测绘桩（林砚实测 0.82g / 0.1 bar 与 Z 线圈相位依据）→
## 旧 K 系列船残骸（418 登记编号）→ 老陈 / 伊内斯 / 托马船员节点 →
## 强制战 E6-01 磁暴守卫×2（奖励起电 charge_primer）→ 可选战 E6-O1 磁暴回收机（奖励离子风暴 ion_storm）→
## 地下防磁闸门（通往 trappist_relay）。


func _configure_area_meta() -> void:
	area_id = "trappist_plain"
	bg_path = "map/trappist_plain/background.png"
	primary_light_pos = Vector2(1080.0, 390.0)
	primary_light_color = Color(0.46, 0.72, 1.0, 0.28)
	primary_light_radius = 680.0
	particle_mode = "sparks"

	register_spawn("start", Vector2(320.0, 525.0))
	register_spawn("from_relay", Vector2(1425.0, 750.0))


func _build_area_collisions() -> void:
	# 北侧黑岩峭壁、旧 K 船残骸与磁层天线塔基座（完整开放左侧八角绝缘停泊坪与东侧防磁闸前岩原）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 560.0),
		Vector2(1620.0, 565.0), Vector2(1420.0, 540.0), Vector2(1110.0, 515.0),
		Vector2(905.0, 505.0), Vector2(615.0, 495.0), Vector2(495.0, 395.0),
		Vector2(245.0, 395.0), Vector2(120.0, 485.0), Vector2(0.0, 510.0),
	]))
	# 中央紫电裂缝（北段，保留下方宽阔钢格栅桥通道）
	add_wall_polygon(PackedVector2Array([
		Vector2(920.0, 505.0), Vector2(1105.0, 515.0), Vector2(1045.0, 675.0),
		Vector2(980.0, 755.0), Vector2(870.0, 685.0), Vector2(900.0, 585.0),
	]))
	# 中央紫电裂缝（南段，位于下桥下方）
	add_wall_polygon(PackedVector2Array([
		Vector2(620.0, 865.0), Vector2(735.0, 895.0), Vector2(885.0, 975.0),
		Vector2(860.0, 1020.0), Vector2(560.0, 1020.0),
	]))
	# 左侧原野断崖
	add_wall_rect(Rect2(0.0, 510.0, 115.0, 570.0))
	# 右侧地下防磁闸护墙
	add_wall_rect(Rect2(1680.0, 560.0, 240.0, 520.0))
	# 底部岩脊边界
	add_wall_rect(Rect2(115.0, 1015.0, 1565.0, 65.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"E6-01H",
		Vector2(445.0, 505.0),
		"main",
		"K-7 绝缘停泊坪",
		"核查 K-7 稀薄大气与接地感应流读数",
		{ "hotspot_id": "E6-01H", "type": "trappist_log", "dialogue_id": "d_tp6_landing", "sets_flag": "ch6_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"E6-02H",
		Vector2(650.0, 635.0),
		"main",
		"地磁测绘桩",
		"与林砚测绘 0.82g 黑岩与稀薄大气地磁相位",
		{ "hotspot_id": "E6-02H", "type": "trappist_log", "dialogue_id": "d_tp6_geology", "sets_flag": "ch6_p1_geology" },
		100.0
	)
	register_marker_hotspot(
		"E6-03H",
		Vector2(805.0, 550.0),
		"main",
		"旧 K 系列船残骸",
		"核对斜插岩原的旧探索船残骸编号",
		{ "hotspot_id": "E6-03H", "type": "trappist_log", "dialogue_id": "d_tp6_wreck", "sets_flag": "ch6_p1_wreck" },
		100.0
	)
	register_marker_hotspot(
		"E6-04H",
		Vector2(1265.0, 715.0),
		"enemy",
		"磁暴守卫×2",
		"磁暴守卫×2",
		{ "hotspot_id": "E6-04H", "type": "trappist_battle", "battle_id": "E6-01", "dialogue_id": "d_tp6_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"E6-05H",
		Vector2(1385.0, 915.0),
		"enemy",
		"磁暴回收机（可选）",
		"拦截：黑岩原野磁暴回收机（可选）",
		{ "hotspot_id": "E6-05H", "type": "trappist_battle", "battle_id": "E6-O1", "dialogue_id": "d_tp6_reclaimer_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"E6-10H",
		Vector2(540.0, 725.0),
		"npc_chen.png",
		"老陈",
		"与老陈交谈（绝缘套管与稀薄空气）",
		{ "hotspot_id": "E6-10H", "type": "trappist_crew", "dialogue_id": "d_tp6_chen", "sets_flag": "ch6_crew_chen" }
	)
	register_npc_hotspot(
		"E6-11H",
		Vector2(235.0, 555.0),
		"npc_ines.png",
		"伊内斯",
		"与伊内斯交谈（低气压沸点与接地垫）",
		{ "hotspot_id": "E6-11H", "type": "trappist_crew", "dialogue_id": "d_tp6_ines", "sets_flag": "ch6_crew_ines" }
	)
	register_npc_hotspot(
		"E6-12H",
		Vector2(1095.0, 815.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（法拉第护甲与回收机踪迹）",
		{ "hotspot_id": "E6-12H", "type": "trappist_crew", "dialogue_id": "d_tp6_toma", "sets_flag": "ch6_crew_toma" }
	)
	register_marker_hotspot(
		"E6-13H",
		Vector2(1150.0, 920.0),
		"clue",
		"超导铜缆残段",
		"拾取：电磁线圈",
		{ "hotspot_id": "E6-13H", "type": "trappist_gather", "resource_id": "coil", "amount": 1 },
		85.0
	)

	var to_relay: PrologueMapActor = PrologueMapActor.new()
	to_relay.setup_marker_only("E6-14H", "exit", "进入：磁层中继控制室")
	add_actor("E6-14H", Vector2(1535.0, 705.0), to_relay)
	add_portal(
		"E6-14H",
		Vector2(1535.0, 705.0),
		"trappist_relay",
		"from_plain",
		"进入：磁层中继控制室",
		"right",
		"先完成停泊坪与地磁测绘并击退磁暴守卫，解除地下防磁闸门封锁",
		52.0,
		96.0,
		to_relay
	)
	mount_hub_wild_portal("trappist_1e", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch6_p1_landing")
	var geo_done: bool = p_state.is_flag_true("ch6_p1_geology")
	var wreck_done: bool = p_state.is_flag_true("ch6_p1_wreck")
	var g_won: bool = p_state.is_battle_won("E6-01")
	var o_won: bool = p_state.is_battle_won("E6-O1")
	var toma_done: bool = p_state.is_flag_true("ch6_crew_toma")

	sync_hotspot_state("E6-01H", true, not land_done, true, "main")
	sync_hotspot_state("E6-02H", true, land_done and not geo_done, land_done, "main")
	sync_hotspot_state("E6-03H", true, geo_done and not wreck_done, land_done, "main")

	var show_guards: bool = land_done and geo_done and not g_won
	sync_hotspot_state("E6-04H", show_guards, show_guards, show_guards, "enemy")

	var show_rec: bool = land_done and toma_done and not o_won
	sync_hotspot_state("E6-05H", show_rec, show_rec, show_rec, "enemy")

	sync_hotspot_state("E6-10H", true, not p_state.is_flag_true("ch6_crew_chen"), true, "npc")
	sync_hotspot_state("E6-11H", true, not p_state.is_flag_true("ch6_crew_ines"), true, "npc")
	sync_hotspot_state("E6-12H", land_done, land_done and not toma_done, land_done, "npc")

	var gathered: bool = p_state.is_flag_true("gathered_E6-13H")
	sync_hotspot_state("E6-13H", true, not gathered, not gathered, "clue")

	var gate_ready: bool = g_won or p_state.is_flag_true("ch6_p1_gate_open")
	set_portal_state("E6-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(445.0, 505.0)
	if not p_state.is_flag_true("ch6_p1_landing"):
		return Vector2(445.0, 505.0)
	if not p_state.is_flag_true("ch6_p1_geology"):
		return Vector2(650.0, 635.0)
	if not p_state.is_battle_won("E6-01"):
		return Vector2(1265.0, 715.0)
	return Vector2(1535.0, 705.0)
