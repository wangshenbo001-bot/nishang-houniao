class_name AreaK452Plain
extends PrologueAreaBase

## 第十二章《古表》· S1 Kepler-452b 古表平原与初航营地（k452_plain）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 硬科幻约束：G2V 老年类太阳恒星（~1,400 ly、1.63 R⊕、~1.88g 高重、1.10 S⊕ 湿温室厚云、265 K），零天然卫星。
## 流程：十二把空铁椅 → 初航旧登陆舱与磨损合照 → 林砚 1.88g 古日湿温室测绘桩（四通道耦合约束线索，零字面序列）→
## 老陈 / 托马 / 伊内斯船员节点 → 强制战 K12-01 初航守卫×2（奖励 quiet_star）→
## 可选战 K12-O1 深空回收机（奖励 phase_anchor_kit）→ 古道石闸（通往 k452_well）。


func _configure_area_meta() -> void:
	area_id = "k452_plain"
	bg_path = "map/k452_plain/background.png"
	primary_light_pos = Vector2(1420.0, 420.0)
	primary_light_color = Color(0.96, 0.82, 0.54, 0.28)
	primary_light_radius = 700.0
	particle_mode = "warm_dust"

	register_spawn("start", Vector2(295.0, 625.0))
	register_spawn("from_well", Vector2(1490.0, 575.0))


func _build_area_collisions() -> void:
	# 北侧岩壁、十二空铁椅圆环（贴边包绕，可走近检视而不踩进椅圈）与石闸北缘
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 480.0),
		Vector2(1625.0, 475.0), Vector2(1460.0, 430.0), Vector2(1265.0, 405.0),
		Vector2(1070.0, 415.0), Vector2(970.0, 455.0), Vector2(745.0, 445.0),
		Vector2(640.0, 390.0), Vector2(400.0, 365.0), Vector2(215.0, 395.0),
		Vector2(0.0, 455.0),
	]))
	# 登陆坪东侧金属矮墙（保留北侧 >=110px 宽阔平路出坪）
	add_wall_polygon(PackedVector2Array([
		Vector2(570.0, 455.0), Vector2(610.0, 445.0), Vector2(775.0, 570.0),
		Vector2(780.0, 665.0), Vector2(655.0, 760.0), Vector2(615.0, 745.0),
		Vector2(725.0, 650.0), Vector2(720.0, 585.0),
	]))
	# 中央坠毁旧登陆舱舱体（留四周宽道绕行）
	add_wall_polygon(PackedVector2Array([
		Vector2(945.0, 515.0), Vector2(1065.0, 480.0), Vector2(1130.0, 520.0),
		Vector2(1090.0, 600.0), Vector2(970.0, 610.0), Vector2(935.0, 560.0),
	]))
	# 测绘天线桅杆底座
	add_wall_rect(Rect2(1165.0, 505.0, 62.0, 56.0))
	# 南侧着陆坪箱壁、岩坎与古石桥护栏（贴边防跌入桥下深沟）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 735.0), Vector2(180.0, 795.0), Vector2(475.0, 845.0),
		Vector2(730.0, 815.0), Vector2(920.0, 800.0), Vector2(1275.0, 700.0),
		Vector2(1410.0, 735.0), Vector2(1645.0, 645.0), Vector2(1920.0, 645.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 左右封壁
	add_wall_rect(Rect2(0.0, 450.0, 130.0, 295.0))
	add_wall_rect(Rect2(1655.0, 475.0, 265.0, 180.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"K12-01H",
		Vector2(790.0, 475.0),
		"main",
		"十二把空铁椅",
		"检视围成一圈的十二把初航队旧铁椅",
		{ "hotspot_id": "K12-01H", "type": "k452_log", "dialogue_id": "d_k12_chairs", "sets_flag": "ch12_p1_chairs" },
		105.0
	)
	register_marker_hotspot(
		"K12-02H",
		Vector2(890.0, 585.0),
		"main",
		"初航旧登陆舱与合照",
		"与苗岚、418 核查旧登陆舱与磨损合照",
		{ "hotspot_id": "K12-02H", "type": "k452_log", "dialogue_id": "d_k12_lander", "sets_flag": "ch12_p1_lander" },
		105.0
	)
	register_marker_hotspot(
		"K12-03H",
		Vector2(1265.0, 565.0),
		"main",
		"林砚 · 古日湿温室测绘桩",
		"与林砚读取 1.88g 测绘与井口四通道耦合规律",
		{ "hotspot_id": "K12-03H", "type": "k452_log", "dialogue_id": "d_k12_survey", "sets_flag": "ch12_p1_survey" },
		105.0
	)
	register_marker_hotspot(
		"K12-04H",
		Vector2(1395.0, 575.0),
		"enemy",
		"初航守卫×2",
		"初航守卫×2",
		{ "hotspot_id": "K12-04H", "type": "k452_battle", "battle_id": "K12-01", "dialogue_id": "d_k12_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K12-05H",
		Vector2(1285.0, 645.0),
		"enemy",
		"深空回收机（可选）",
		"拦截：岩棚后的夜城深空回收机（可选 · 奖励相位锚套件）",
		{ "hotspot_id": "K12-05H", "type": "k452_battle", "battle_id": "K12-O1", "dialogue_id": "d_k12_reclaimer_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K12-10H",
		Vector2(380.0, 710.0),
		"npc_chen.png",
		"老陈 · 椅脚焊缝",
		"与老陈检视十二把旧铁椅的防松焊工艺",
		{ "hotspot_id": "K12-10H", "type": "k452_crew", "dialogue_id": "d_k12_chen_chairs", "sets_flag": "ch12_crew_chen" }
	)
	register_npc_hotspot(
		"K12-11H",
		Vector2(925.0, 720.0),
		"npc_toma.png",
		"托马",
		"与托马核对东侧深空回收机与相位锚套件位置",
		{ "hotspot_id": "K12-11H", "type": "k452_crew", "dialogue_id": "d_k12_toma", "sets_flag": "ch12_crew_toma" }
	)
	register_npc_hotspot(
		"K12-12H",
		Vector2(545.0, 675.0),
		"npc_ines.png",
		"伊内斯 · 古表营地",
		"与伊内斯评估古表平原泥土与气候",
		{ "hotspot_id": "K12-12H", "type": "k452_crew", "dialogue_id": "d_k12_ines", "sets_flag": "ch12_crew_ines" }
	)

	var to_well: PrologueMapActor = PrologueMapActor.new()
	to_well.setup_marker_only("K12-14H", "exit", "进入：相位井外环 · 初航之锚")
	add_actor("K12-14H", Vector2(1605.0, 565.0), to_well)
	add_portal(
		"K12-14H",
		Vector2(1605.0, 565.0),
		"k452_well",
		"from_plain",
		"进入：相位井外环 · 初航之锚",
		"right",
		"先检视十二把空铁椅、旧登陆舱与测绘桩，并击破古道石闸前的初航守卫",
		52.0,
		96.0,
		to_well
	)
	mount_hub_wild_portal("kepler_452b", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var chairs_done: bool = p_state.is_flag_true("ch12_p1_chairs")
	var lander_done: bool = p_state.is_flag_true("ch12_p1_lander")
	var survey_done: bool = p_state.is_flag_true("ch12_p1_survey")
	var toma_done: bool = p_state.is_flag_true("ch12_crew_toma")
	var g_won: bool = p_state.is_battle_won("K12-01")
	var o_won: bool = p_state.is_battle_won("K12-O1")

	sync_hotspot_state("K12-01H", true, not chairs_done, true, "main")
	sync_hotspot_state("K12-02H", true, chairs_done and not lander_done, chairs_done, "main")
	sync_hotspot_state("K12-03H", true, lander_done and not survey_done, lander_done, "main")

	var show_guards: bool = chairs_done and lander_done and survey_done and not g_won
	sync_hotspot_state("K12-04H", show_guards, show_guards, show_guards, "enemy")

	var show_reclaimer: bool = chairs_done and toma_done and not o_won
	sync_hotspot_state("K12-05H", show_reclaimer, show_reclaimer, show_reclaimer, "enemy")

	sync_hotspot_state("K12-10H", true, not p_state.is_flag_true("ch12_crew_chen"), true, "npc")
	sync_hotspot_state("K12-11H", chairs_done, chairs_done and not toma_done, chairs_done, "npc")
	sync_hotspot_state("K12-12H", chairs_done, chairs_done and not p_state.is_flag_true("ch12_crew_ines"), chairs_done, "npc")

	var gate_ready: bool = g_won or p_state.is_flag_true("ch12_p1_gate_open")
	set_portal_state("K12-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(790.0, 475.0)
	if not p_state.is_flag_true("ch12_p1_chairs"):
		return Vector2(790.0, 475.0)
	if not p_state.is_flag_true("ch12_p1_lander"):
		return Vector2(890.0, 585.0)
	if not p_state.is_flag_true("ch12_p1_survey"):
		return Vector2(1265.0, 565.0)
	if not p_state.is_battle_won("K12-01"):
		return Vector2(1395.0, 575.0)
	return Vector2(1605.0, 565.0)
