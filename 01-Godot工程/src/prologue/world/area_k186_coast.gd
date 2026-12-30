class_name AreaK186Coast
extends PrologueAreaBase

## 第十章《寒岸》· S1 Kepler-186f 寒岸冰原与黑海旧栈道（k186_coast）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 硬科幻约束：M1V 红矮星 HZ 外缘（~0.32 倍地球日照、猩红低辐照、~188 K 平衡温 + 高 CO2 温室与地热泉维持局部黑海），零天然卫星。
## 流程：K-7 冻岩停泊坪 → 林砚红光与温室测绘桩（四阀耦合规律线索，零字面序列）→ 黑海冰崖观测点（418/伊内斯）→
## 托马 / 老陈船员节点 → 强制战 K10-01 寒岸守卫×2（奖励 warm_core）→ 可选战 K10-O1 冰原回收机（奖励 steam_burst）→
## 保温巨闸（通往 k186_station）。


func _configure_area_meta() -> void:
	area_id = "k186_coast"
	bg_path = "map/k186_coast/background.png"
	primary_light_pos = Vector2(1460.0, 440.0)
	primary_light_color = Color(0.95, 0.48, 0.24, 0.26)
	primary_light_radius = 680.0
	particle_mode = "mist"

	register_spawn("start", Vector2(275.0, 745.0))
	register_spawn("from_station", Vector2(1415.0, 462.0))


func _build_area_collisions() -> void:
	# 北侧冰崖、黑海浮冰、地热脊与旧热力站建筑外墙（严格贴合铁板停泊坪北沿、钢栈桥北护栏与热力站门前露台护栏，零涉水悬空）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 450.0),
		Vector2(1625.0, 450.0), Vector2(1545.0, 435.0), Vector2(1435.0, 388.0),
		Vector2(1335.0, 322.0), Vector2(1210.0, 362.0), Vector2(1295.0, 428.0),
		Vector2(655.0, 585.0), Vector2(565.0, 618.0), Vector2(495.0, 632.0),
		Vector2(425.0, 565.0), Vector2(165.0, 645.0), Vector2(110.0, 690.0),
		Vector2(0.0, 690.0),
	]))
	# 南侧零度黑海与玄武岩岸线（紧贴左铁板停泊坪底沿、钢栈桥南护栏、中央观测凸台与东桥头）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 775.0), Vector2(130.0, 775.0), Vector2(265.0, 862.0),
		Vector2(530.0, 775.0), Vector2(625.0, 735.0), Vector2(985.0, 612.0),
		Vector2(1055.0, 632.0), Vector2(1120.0, 608.0), Vector2(1138.0, 562.0),
		Vector2(1425.0, 498.0), Vector2(1530.0, 535.0), Vector2(1635.0, 495.0),
		Vector2(1920.0, 495.0), Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 左侧玄武岩防风墙
	add_wall_rect(Rect2(0.0, 690.0, 115.0, 95.0))
	# 右侧保温巨闸外壁与岩坡
	add_wall_rect(Rect2(1625.0, 450.0, 295.0, 55.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"K10-01H",
		Vector2(425.0, 685.0),
		"main",
		"K-7 冻岩停泊坪",
		"核查右臂核心低温损耗与苗岚抗失温滤芯",
		{ "hotspot_id": "K10-01H", "type": "k186_log", "dialogue_id": "d_k10_landing", "sets_flag": "ch10_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"K10-02H",
		Vector2(1035.0, 575.0),
		"main",
		"红光温室测绘桩",
		"与林砚读取低辐照测绘与四阀耦合规律",
		{ "hotspot_id": "K10-02H", "type": "k186_log", "dialogue_id": "d_k10_survey", "sets_flag": "ch10_p1_survey" },
		100.0
	)
	register_marker_hotspot(
		"K10-03H",
		Vector2(1260.0, 485.0),
		"enemy",
		"寒岸守卫×2",
		"寒岸守卫×2",
		{ "hotspot_id": "K10-03H", "type": "k186_battle", "battle_id": "K10-01", "dialogue_id": "d_k10_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K10-04H",
		Vector2(365.0, 618.0),
		"enemy",
		"冰原回收机（可选）",
		"伏击：北侧冰崖后的冰原回收机（可选）",
		{ "hotspot_id": "K10-04H", "type": "k186_battle", "battle_id": "K10-O1", "dialogue_id": "d_k10_reclaimer_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K10-10H",
		Vector2(230.0, 665.0),
		"npc_ines.png",
		"伊内斯 · 黑海冰崖",
		"与伊内斯观测黑海与低照度红光",
		{ "hotspot_id": "K10-10H", "type": "k186_crew", "dialogue_id": "d_k10_cliff", "sets_flag": "ch10_crew_cliff" }
	)
	register_npc_hotspot(
		"K10-11H",
		Vector2(715.0, 640.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（防风掩体与冰原回收机位置）",
		{ "hotspot_id": "K10-11H", "type": "k186_crew", "dialogue_id": "d_k10_toma", "sets_flag": "ch10_crew_toma" }
	)
	register_npc_hotspot(
		"K10-12H",
		Vector2(1295.0, 385.0),
		"npc_chen.png",
		"老陈",
		"与老陈检视保温地热外管",
		{ "hotspot_id": "K10-12H", "type": "k186_crew", "dialogue_id": "d_k10_chen_pipe", "sets_flag": "ch10_crew_chen_pipe" }
	)

	var to_station: PrologueMapActor = PrologueMapActor.new()
	to_station.setup_marker_only("K10-14H", "exit", "进入：旧热力站回路室")
	add_actor("K10-14H", Vector2(1530.0, 455.0), to_station)
	add_portal(
		"K10-14H",
		Vector2(1530.0, 455.0),
		"k186_station",
		"from_coast",
		"进入：旧热力站回路室",
		"right",
		"先核对冻岩停泊坪读数与红光测绘桩，并击退栈桥口的寒岸守卫解锁保温巨闸",
		52.0,
		96.0,
		to_station
	)
	mount_hub_wild_portal("kepler_186f", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch10_p1_landing")
	var surv_done: bool = p_state.is_flag_true("ch10_p1_survey")
	var toma_done: bool = p_state.is_flag_true("ch10_crew_toma")
	var g_won: bool = p_state.is_battle_won("K10-01")
	var o_won: bool = p_state.is_battle_won("K10-O1")

	sync_hotspot_state("K10-01H", true, not land_done, true, "main")
	sync_hotspot_state("K10-02H", true, land_done and not surv_done, land_done, "main")

	var show_guards: bool = land_done and surv_done and not g_won
	sync_hotspot_state("K10-03H", show_guards, show_guards, show_guards, "enemy")

	var show_reclaimer: bool = land_done and toma_done and not o_won
	sync_hotspot_state("K10-04H", show_reclaimer, show_reclaimer, show_reclaimer, "enemy")

	sync_hotspot_state("K10-10H", true, not p_state.is_flag_true("ch10_crew_cliff"), true, "npc")
	sync_hotspot_state("K10-11H", land_done, land_done and not toma_done, land_done, "npc")
	sync_hotspot_state("K10-12H", land_done, land_done and not p_state.is_flag_true("ch10_crew_chen_pipe"), land_done, "npc")

	var gate_ready: bool = g_won or p_state.is_flag_true("ch10_p1_gate_open")
	set_portal_state("K10-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(425.0, 685.0)
	if not p_state.is_flag_true("ch10_p1_landing"):
		return Vector2(425.0, 685.0)
	if not p_state.is_flag_true("ch10_p1_survey"):
		return Vector2(1035.0, 575.0)
	if not p_state.is_battle_won("K10-01"):
		return Vector2(1260.0, 485.0)
	return Vector2(1530.0, 455.0)
