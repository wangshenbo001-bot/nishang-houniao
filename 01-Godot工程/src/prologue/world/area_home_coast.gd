class_name AreaHomeCoast
extends PrologueAreaBase

## 第十四章《候鸟》· S1 归巢海岸 · 白色森林与旧城遗迹（home_coast）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：晴空蓝海与白色古树林（0 杂兵战斗，让人类第一次慢下来）→ 巡视伊内斯白树黑土、无字几何石碑（给出三环耦合约束）、
## 林砚 100% 宜居测绘点、老陈与托马海岸平地、苗岚监测 417 核心波动归零 → 领取终章支援卡 all_hands + homecoming →
## 跨过古石桥进入守巢者塔与迁徙门广场（home_tower）。


func _configure_area_meta() -> void:
	area_id = "home_coast"
	bg_path = "map/home_coast/background.png"
	primary_light_pos = Vector2(1180.0, 300.0)
	primary_light_color = Color(0.96, 0.92, 0.68, 0.28)
	primary_light_radius = 840.0
	particle_mode = "warm_dust"

	register_spawn("start", Vector2(340.0, 620.0))
	register_spawn("from_tower", Vector2(1585.0, 690.0))


func _build_area_collisions() -> void:
	# 北侧白色古树林边缘、无字石碑基座（留前方广场可走近）与右上浅海湾护岸（严禁踏入桥北水面）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 755.0),
		Vector2(1805.0, 745.0), Vector2(1695.0, 695.0), Vector2(1580.0, 585.0),
		Vector2(1450.0, 495.0), Vector2(1300.0, 445.0), Vector2(1160.0, 415.0),
		Vector2(1135.0, 425.0), Vector2(1035.0, 425.0), Vector2(990.0, 405.0),
		Vector2(760.0, 380.0), Vector2(540.0, 345.0), Vector2(240.0, 385.0),
		Vector2(0.0, 455.0),
	]))
	# 左侧石台东侧矮石墙（保留北侧 >=115px 宽阔林道通往石碑广场）
	add_wall_polygon(PackedVector2Array([
		Vector2(600.0, 470.0), Vector2(635.0, 460.0), Vector2(760.0, 565.0),
		Vector2(755.0, 610.0), Vector2(655.0, 695.0), Vector2(630.0, 670.0),
		Vector2(710.0, 595.0), Vector2(705.0, 570.0),
	]))
	# 南侧石台护墙、蓝海湾水岸线与古石桥南栏杆（计入 r=15px 碰撞贴边，零踩水浮空，桥面留 115px 宽道）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 770.0), Vector2(215.0, 815.0), Vector2(555.0, 815.0),
		Vector2(665.0, 750.0), Vector2(780.0, 610.0), Vector2(885.0, 545.0),
		Vector2(980.0, 590.0), Vector2(1130.0, 580.0), Vector2(1210.0, 560.0),
		Vector2(1345.0, 590.0), Vector2(1485.0, 685.0), Vector2(1595.0, 795.0),
		Vector2(1745.0, 880.0), Vector2(1920.0, 860.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 左右封壁
	add_wall_rect(Rect2(0.0, 450.0, 195.0, 330.0))
	add_wall_rect(Rect2(1815.0, 745.0, 105.0, 130.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# K-7 海岸停泊坪（视觉地标）
	var k7: PrologueMapActor = PrologueMapActor.new()
	k7.setup_prop("H14C-K7", "k7_shuttle.png", "K-7 海岸着陆点", 240.0)
	add_actor("H14C-K7", Vector2(290.0, 510.0), k7)

	# 1. 伊内斯 · 白色古树林与温热黑土
	register_npc_hotspot(
		"H14C-01",
		Vector2(495.0, 565.0),
		"npc_ines.png",
		"伊内斯 · 白色古树林",
		"与伊内斯察看白树林下温热湿润的真正黑土",
		{ "hotspot_id": "H14C-01", "type": "h14_log", "dialogue_id": "d_h14_forest", "sets_flag": "ch14_p1_forest" },
		2,
		1,
		98.0
	)
	# 2. 无字几何石碑（给出三环耦合规律，0 字面剧透）
	register_marker_hotspot(
		"H14C-02",
		Vector2(1060.0, 480.0),
		"main",
		"无字几何石碑",
		"与 7 辨识石碑上刻着的三环信标物理约束",
		{ "hotspot_id": "H14C-02", "type": "h14_log", "dialogue_id": "d_h14_stele", "sets_flag": "ch14_p1_stele" },
		100.0
	)
	# 3. 林砚 · 终局全合格地质测绘点（与 CH04-CH13 一致使用测绘标尺标记热点，避免引用不存在的 npc_linyan.png 留下孤影）
	register_marker_hotspot(
		"H14C-03",
		Vector2(885.0, 495.0),
		"npc",
		"林砚 · 归巢测绘标尺",
		"听取林砚对归巢大气、辐射与淡水的最终实测报告",
		{ "hotspot_id": "H14C-03", "type": "h14_log", "dialogue_id": "d_h14_linyan", "sets_flag": "ch14_p1_linyan" },
		98.0
	)
	# 4. 老陈与托马 · 海岸平地与净水塔选址
	register_npc_hotspot(
		"H14C-04",
		Vector2(495.0, 730.0),
		"npc_chen.png",
		"老陈与托马 · 海岸平地",
		"与老陈、托马查看新海岸的第一片安家地基",
		{ "hotspot_id": "H14C-04", "type": "h14_log", "dialogue_id": "d_h14_chen_toma", "sets_flag": "ch14_p1_chen" },
		2,
		1,
		98.0
	)
	# 5. 苗岚 · 逆熵静区核心监测点（完成后赠予 all_hands + homecoming）
	register_npc_hotspot(
		"H14C-05",
		Vector2(1255.0, 505.0),
		"npc_miao.png",
		"苗岚 · 静区核心监测",
		"让苗岚复核右臂第七号核心在归巢静区的最终平稳曲线",
		{ "hotspot_id": "H14C-05", "type": "h14_miao_check", "dialogue_id": "d_h14_miao", "sets_flag": "ch14_p1_miao" },
		2,
		1,
		100.0
	)

	# 6. 通往守巢者塔与迁徙门广场的古石桥东口
	var exit_mark: PrologueMapActor = PrologueMapActor.new()
	exit_mark.setup_marker_only("H14C-06", "exit", "前往：守巢者塔 · 迁徙门广场")
	add_actor("H14C-06", Vector2(1690.0, 780.0), exit_mark)
	add_portal(
		"H14C-06",
		Vector2(1690.0, 780.0),
		"home_tower",
		"from_coast",
		"前往：守巢者塔 · 迁徙门广场",
		"right",
		"ch14_bridge_open",
		52.0,
		102.0,
		exit_mark
	)
	mount_hub_wild_portal("guichao", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var f_done: bool = p_state.is_flag_true("ch14_p1_forest")
	var s_done: bool = p_state.is_flag_true("ch14_p1_stele")
	var l_done: bool = p_state.is_flag_true("ch14_p1_linyan")
	var c_done: bool = p_state.is_flag_true("ch14_p1_chen")
	var m_done: bool = p_state.is_flag_true("ch14_p1_miao")
	var bridge_open: bool = p_state.is_flag_true("ch14_bridge_open")

	sync_hotspot_state("H14C-01", true, not f_done, true, "npc")
	sync_hotspot_state("H14C-02", true, not s_done, true, "main")
	sync_hotspot_state("H14C-03", true, not l_done, true, "npc")
	sync_hotspot_state("H14C-04", true, not c_done, true, "npc")
	sync_hotspot_state("H14C-05", true, not m_done, true, "npc")
	set_portal_state("H14C-06", bridge_open)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(495.0, 565.0)
	if not p_state.is_flag_true("ch14_p1_forest"):
		return Vector2(495.0, 565.0)
	if not p_state.is_flag_true("ch14_p1_stele"):
		return Vector2(1060.0, 480.0)
	if not p_state.is_flag_true("ch14_p1_linyan"):
		return Vector2(885.0, 495.0)
	if not p_state.is_flag_true("ch14_p1_miao"):
		return Vector2(1255.0, 505.0)
	return Vector2(1690.0, 780.0)
