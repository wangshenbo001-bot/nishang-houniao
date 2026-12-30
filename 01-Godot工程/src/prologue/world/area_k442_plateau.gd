class_name AreaK442Plateau
extends PrologueAreaBase

## 第十一章《长庚》· S1 Kepler-442b 长庚高原与观测台外垣（k442_plateau）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 硬科幻约束：K1V 长寿橙矮星低悬紫暮光（~1,196 ly、1.28g、233 K 岩石超级地球、周期固体潮），零天然卫星。
## 流程：K-7 高原着陆坪 → 林砚固体潮切变测绘点（三环透镜耦合规律线索，零字面序列）→
## 老陈 / 伊内斯 / 托马船员节点 → 强制战 K11-01 长庚守卫×2（奖励 tidal_lash）→
## 可选战 K11-O1 观测台回收机（奖励 gravity_crush）→ 观测台穹顶主闸（通往 k442_observatory）。


func _configure_area_meta() -> void:
	area_id = "k442_plateau"
	bg_path = "map/k442_plateau/background.png"
	primary_light_pos = Vector2(1460.0, 440.0)
	primary_light_color = Color(0.86, 0.56, 0.92, 0.26)
	primary_light_radius = 680.0
	particle_mode = "dust"

	register_spawn("start", Vector2(300.0, 650.0))
	register_spawn("from_observatory", Vector2(1475.0, 495.0))


func _build_area_collisions() -> void:
	# 北侧高原断崖与观测台圆穹外壁（开放左停泊坪→北悬索桥→中央测绘桅台地→观测台正门广场完整环路，零悬空且全宽 >= 100px）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 455.0),
		Vector2(1625.0, 455.0), Vector2(1485.0, 425.0), Vector2(1320.0, 390.0),
		Vector2(1240.0, 285.0), Vector2(1020.0, 165.0), Vector2(840.0, 125.0),
		Vector2(505.0, 285.0), Vector2(385.0, 395.0), Vector2(125.0, 448.0),
		Vector2(0.0, 465.0),
	]))
	# 中央固体潮深渊裂谷 + 停泊坪东侧防爆护墙（四边严格贴合防爆墙基线、北桥南沿、测绘台地崖沿、南桥北沿，阻断坠崖悬空）
	add_wall_polygon(PackedVector2Array([
		Vector2(565.0, 435.0), Vector2(655.0, 345.0), Vector2(920.0, 215.0),
		Vector2(995.0, 295.0), Vector2(885.0, 470.0), Vector2(1065.0, 505.0),
		Vector2(1205.0, 505.0), Vector2(1195.0, 595.0), Vector2(905.0, 795.0),
		Vector2(825.0, 765.0), Vector2(775.0, 600.0), Vector2(650.0, 720.0),
		Vector2(620.0, 685.0), Vector2(705.0, 605.0), Vector2(565.0, 485.0),
	]))
	# 南侧高原岩壁与南悬索桥南护栏（紧贴停泊坪底沿、南桥南护栏与观测台东侧石阶护栏）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 775.0), Vector2(185.0, 800.0), Vector2(545.0, 815.0),
		Vector2(855.0, 865.0), Vector2(1015.0, 895.0), Vector2(1375.0, 685.0),
		Vector2(1500.0, 610.0), Vector2(1635.0, 575.0), Vector2(1920.0, 575.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 左侧玄武岩防风巨石与木箱
	add_wall_rect(Rect2(0.0, 465.0, 125.0, 315.0))
	# 右侧观测台穹顶外壁
	add_wall_rect(Rect2(1625.0, 455.0, 295.0, 125.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"K11-01H",
		Vector2(415.0, 575.0),
		"main",
		"K-7 高原着陆坪",
		"核查右臂核心潮汐感应与苗岚骨密度补剂",
		{ "hotspot_id": "K11-01H", "type": "k442_log", "dialogue_id": "d_k11_landing", "sets_flag": "ch11_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"K11-02H",
		Vector2(1035.0, 415.0),
		"main",
		"固体潮切变测绘点",
		"与林砚读取 K1V 光谱与三环透镜耦合规律",
		{ "hotspot_id": "K11-02H", "type": "k442_log", "dialogue_id": "d_k11_survey", "sets_flag": "ch11_p1_survey" },
		100.0
	)
	register_marker_hotspot(
		"K11-03H",
		Vector2(1395.0, 515.0),
		"enemy",
		"长庚守卫×2",
		"长庚守卫×2",
		{ "hotspot_id": "K11-03H", "type": "k442_battle", "battle_id": "K11-01", "dialogue_id": "d_k11_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K11-04H",
		Vector2(475.0, 470.0),
		"enemy",
		"观测台回收机（可选）",
		"伏击：西侧岩棚后的原始批次观测台回收机（可选）",
		{ "hotspot_id": "K11-04H", "type": "k442_battle", "battle_id": "K11-O1", "dialogue_id": "d_k11_reclaimer_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K11-10H",
		Vector2(240.0, 565.0),
		"npc_chen.png",
		"老陈 · 百年钢锚遗迹",
		"与老陈检视被固体潮扯裂的百年钢锚",
		{ "hotspot_id": "K11-10H", "type": "k442_crew", "dialogue_id": "d_k11_chen_anchor", "sets_flag": "ch11_crew_chen" }
	)
	register_npc_hotspot(
		"K11-11H",
		Vector2(1315.0, 565.0),
		"npc_ines.png",
		"伊内斯 · 高原外廊",
		"与伊内斯评估长庚高原气候与宜居度",
		{ "hotspot_id": "K11-11H", "type": "k442_crew", "dialogue_id": "d_k11_ines", "sets_flag": "ch11_crew_ines" }
	)
	register_npc_hotspot(
		"K11-12H",
		Vector2(665.0, 775.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（初航队原始批号警戒机位置）",
		{ "hotspot_id": "K11-12H", "type": "k442_crew", "dialogue_id": "d_k11_toma", "sets_flag": "ch11_crew_toma" }
	)

	var to_obs: PrologueMapActor = PrologueMapActor.new()
	to_obs.setup_marker_only("K11-14H", "exit", "进入：环形引力观测台")
	add_actor("K11-14H", Vector2(1580.0, 485.0), to_obs)
	add_portal(
		"K11-14H",
		Vector2(1580.0, 485.0),
		"k442_observatory",
		"from_plateau",
		"进入：环形引力观测台",
		"right",
		"先核对着陆坪与固体潮测绘点，并击退外垣的长庚守卫解锁穹顶主闸",
		52.0,
		96.0,
		to_obs
	)
	mount_hub_wild_portal("kepler_442b", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch11_p1_landing")
	var surv_done: bool = p_state.is_flag_true("ch11_p1_survey")
	var toma_done: bool = p_state.is_flag_true("ch11_crew_toma")
	var g_won: bool = p_state.is_battle_won("K11-01")
	var o_won: bool = p_state.is_battle_won("K11-O1")

	sync_hotspot_state("K11-01H", true, not land_done, true, "main")
	sync_hotspot_state("K11-02H", true, land_done and not surv_done, land_done, "main")

	var show_guards: bool = land_done and surv_done and not g_won
	sync_hotspot_state("K11-03H", show_guards, show_guards, show_guards, "enemy")

	var show_reclaimer: bool = land_done and toma_done and not o_won
	sync_hotspot_state("K11-04H", show_reclaimer, show_reclaimer, show_reclaimer, "enemy")

	sync_hotspot_state("K11-10H", true, not p_state.is_flag_true("ch11_crew_chen"), true, "npc")
	sync_hotspot_state("K11-11H", land_done, land_done and not p_state.is_flag_true("ch11_crew_ines"), land_done, "npc")
	sync_hotspot_state("K11-12H", land_done, land_done and not toma_done, land_done, "npc")

	var gate_ready: bool = g_won or p_state.is_flag_true("ch11_p1_gate_open")
	set_portal_state("K11-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(415.0, 575.0)
	if not p_state.is_flag_true("ch11_p1_landing"):
		return Vector2(415.0, 575.0)
	if not p_state.is_flag_true("ch11_p1_survey"):
		return Vector2(1035.0, 415.0)
	if not p_state.is_battle_won("K11-01"):
		return Vector2(1395.0, 515.0)
	return Vector2(1580.0, 485.0)
