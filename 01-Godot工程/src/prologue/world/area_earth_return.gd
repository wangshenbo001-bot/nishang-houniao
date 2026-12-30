class_name AreaEarthReturn
extends PrologueAreaBase

## 第十三章《逆潮》· S1 地球夜城下层回廊与归航暗街（earth_return）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：312 第九层旧门残骸 → 暗市旧广播塔（7 截断洗脑播报）→ 名单核对终端（托马砸开封锁链）→
## 林砚穹顶光谱勘测 / 老陈 / 伊内斯船员弧光 → 强制战 E13-01 夜城禁卫机兵×2（必奖 inverse_entropy 逆熵脉冲！）→
## 可选战 E13-O1 中央塔回收机 → 通往中央塔王座厅（earth_tower）的高压电梯。


func _configure_area_meta() -> void:
	area_id = "earth_return"
	bg_path = "map/earth_return/background.png"
	primary_light_pos = Vector2(1460.0, 440.0)
	primary_light_color = Color(0.42, 0.78, 0.96, 0.28)
	primary_light_radius = 700.0
	particle_mode = "dust"

	register_spawn("start", Vector2(250.0, 650.0))
	register_spawn("from_tower", Vector2(1430.0, 695.0))


func _build_area_collisions() -> void:
	# 北侧夜城管廊混凝土墙基、广播操控台本体（贴边包绕不踩控制台）与右侧防爆大门门槛
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 695.0),
		Vector2(1665.0, 695.0), Vector2(1410.0, 600.0), Vector2(1345.0, 625.0),
		Vector2(1215.0, 585.0), Vector2(1000.0, 575.0), Vector2(975.0, 415.0),
		Vector2(695.0, 410.0), Vector2(440.0, 440.0), Vector2(240.0, 495.0),
		Vector2(0.0, 555.0),
	]))
	# 左侧钢平台北侧系泊桩柱（小尺寸贴边）
	add_wall_rect(Rect2(305.0, 515.0, 45.0, 42.0))
	# 南侧金属平台护栏、下沉竖井铁栏与暗街边缘（严格贴合扶手，绝不越栏浮空）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 765.0), Vector2(420.0, 845.0), Vector2(755.0, 815.0),
		Vector2(825.0, 770.0), Vector2(1035.0, 880.0), Vector2(1280.0, 855.0),
		Vector2(1655.0, 760.0), Vector2(1920.0, 755.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 左右封壁
	add_wall_rect(Rect2(0.0, 545.0, 115.0, 230.0))
	add_wall_rect(Rect2(1625.0, 675.0, 295.0, 95.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"E13R-01",
		Vector2(770.0, 465.0),
		"main",
		"被拆除的 312 旧门残骸",
		"停在第九层那扇曾挂着门牌的空门框前",
		{ "hotspot_id": "E13R-01", "type": "e13_log", "dialogue_id": "d_e13_old_door", "sets_flag": "ch13_p1_door" },
		105.0
	)
	register_marker_hotspot(
		"E13R-02",
		Vector2(935.0, 540.0),
		"main",
		"暗市旧广播塔",
		"协助 7 截断夜城洗脑播报并向全城广播回航信号",
		{ "hotspot_id": "E13R-02", "type": "e13_log", "dialogue_id": "d_e13_broadcast", "sets_flag": "ch13_p1_broadcast" },
		105.0
	)
	register_marker_hotspot(
		"E13R-03",
		Vector2(1115.0, 645.0),
		"main",
		"名单核对终端",
		"与托马砸开中央塔前厅的旧名单封锁链",
		{ "hotspot_id": "E13R-03", "type": "e13_log", "dialogue_id": "d_e13_list_term", "sets_flag": "ch13_p1_list" },
		105.0
	)
	register_marker_hotspot(
		"E13R-04",
		Vector2(1365.0, 685.0),
		"enemy",
		"夜城禁卫机兵×2",
		"夜城禁卫机兵×2",
		{ "hotspot_id": "E13R-04", "type": "e13_battle", "battle_id": "E13-01", "dialogue_id": "d_e13_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"E13R-05",
		Vector2(1255.0, 785.0),
		"enemy",
		"中央塔回收机（可选）",
		"拦截：回廊侧巷的中央塔回收机（可选）",
		{ "hotspot_id": "E13R-05", "type": "e13_battle", "battle_id": "E13-O1", "dialogue_id": "d_e13_reclaimer_pre" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"E13R-06",
		Vector2(965.0, 755.0),
		"main",
		"林砚 · 穹顶大气光谱仪",
		"与林砚、苗岚核验寂光穹顶 12 节点光谱与地表生态账",
		{ "hotspot_id": "E13R-06", "type": "e13_crew", "dialogue_id": "d_e13_linyan_dome", "sets_flag": "ch13_crew_linyan" },
		95.0
	)

	register_npc_hotspot(
		"E13R-10",
		Vector2(360.0, 745.0),
		"npc_chen.png",
		"老陈 · 暗街管廊",
		"与老陈检视当年第三车间老管线",
		{ "hotspot_id": "E13R-10", "type": "e13_crew", "dialogue_id": "d_e13_chen", "sets_flag": "ch13_crew_chen" }
	)
	register_npc_hotspot(
		"E13R-11",
		Vector2(625.0, 730.0),
		"npc_ines.png",
		"伊内斯 · 旧食堂门前",
		"与伊内斯看一眼暗街仍在等热汤的人",
		{ "hotspot_id": "E13R-11", "type": "e13_crew", "dialogue_id": "d_e13_ines", "sets_flag": "ch13_crew_ines" }
	)

	var to_tower: PrologueMapActor = PrologueMapActor.new()
	to_tower.setup_marker_only("E13R-14", "exit", "进入：中央塔 · 王座厅")
	add_actor("E13R-14", Vector2(1535.0, 695.0), to_tower)
	add_portal(
		"E13R-14",
		Vector2(1535.0, 695.0),
		"earth_tower",
		"from_return",
		"进入：中央塔 · 王座厅",
		"right",
		"先检视 312 旧门、截断暗市广播并击破电梯前的夜城禁卫机兵",
		52.0,
		96.0,
		to_tower
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var door_done: bool = p_state.is_flag_true("ch13_p1_door")
	var bc_done: bool = p_state.is_flag_true("ch13_p1_broadcast")
	var list_done: bool = p_state.is_flag_true("ch13_p1_list")
	var g_won: bool = p_state.is_battle_won("E13-01")
	var o_won: bool = p_state.is_battle_won("E13-O1")

	sync_hotspot_state("E13R-01", true, not door_done, true, "main")
	sync_hotspot_state("E13R-02", true, door_done and not bc_done, door_done, "main")
	sync_hotspot_state("E13R-03", true, bc_done and not list_done, bc_done, "main")

	var show_guards: bool = door_done and bc_done and list_done and not g_won
	sync_hotspot_state("E13R-04", show_guards, show_guards, show_guards, "enemy")

	var show_rec: bool = list_done and not o_won
	sync_hotspot_state("E13R-05", show_rec, show_rec, show_rec, "enemy")

	sync_hotspot_state("E13R-06", door_done, door_done and not p_state.is_flag_true("ch13_crew_linyan"), door_done, "main")
	sync_hotspot_state("E13R-10", true, not p_state.is_flag_true("ch13_crew_chen"), true, "npc")
	sync_hotspot_state("E13R-11", door_done, door_done and not p_state.is_flag_true("ch13_crew_ines"), door_done, "npc")

	var lift_ready: bool = g_won or p_state.is_flag_true("ch13_p1_lift_open")
	set_portal_state("E13R-14", lift_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(770.0, 465.0)
	if not p_state.is_flag_true("ch13_p1_door"):
		return Vector2(770.0, 465.0)
	if not p_state.is_flag_true("ch13_p1_broadcast"):
		return Vector2(935.0, 540.0)
	if not p_state.is_flag_true("ch13_p1_list"):
		return Vector2(1115.0, 645.0)
	if not p_state.is_battle_won("E13-01"):
		return Vector2(1365.0, 685.0)
	return Vector2(1535.0, 695.0)
