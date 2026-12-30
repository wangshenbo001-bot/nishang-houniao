class_name AreaEarthTower
extends PrologueAreaBase

## 第十三章《逆潮》· S2 中央塔 · 王座厅（earth_tower）
## 流程：苗岚勘验旧王座后侧换体医疗舱 → 凡恩王座前长辩论（20 句高潮对峙，418 首呼「顾长明」，凡恩承认隐藏之王与四百年换体）→
## 强制 Boss 1 E13-BOSS-FANN 凡恩·王（双轨打断换体零软锁！）→ 战后凡恩倒退指天 → 通往天幕之上接收层甲板（earth_receiver）升降井。


func _configure_area_meta() -> void:
	area_id = "earth_tower"
	bg_path = "map/earth_tower/background.png"
	primary_light_pos = Vector2(1080.0, 410.0)
	primary_light_color = Color(0.82, 0.88, 0.98, 0.30)
	primary_light_radius = 740.0
	particle_mode = "dust"

	register_spawn("from_return", Vector2(350.0, 645.0))
	register_spawn("start", Vector2(350.0, 645.0))
	register_spawn("from_receiver", Vector2(1505.0, 640.0))


func _build_area_collisions() -> void:
	# 北侧圆形大厅墙基、高耸铆接铁架旧王座基座与倒塌钢梁（严禁穿入王座台座）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 535.0),
		Vector2(1700.0, 535.0), Vector2(1655.0, 515.0), Vector2(1555.0, 550.0),
		Vector2(1465.0, 600.0), Vector2(1365.0, 580.0), Vector2(1210.0, 595.0),
		Vector2(1035.0, 570.0), Vector2(950.0, 515.0), Vector2(820.0, 435.0),
		Vector2(540.0, 460.0), Vector2(265.0, 540.0), Vector2(175.0, 575.0),
		Vector2(0.0, 580.0),
	]))
	# 南侧圆形石砖大厅护壁
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 770.0), Vector2(260.0, 825.0), Vector2(650.0, 880.0),
		Vector2(1120.0, 895.0), Vector2(1520.0, 845.0), Vector2(1715.0, 720.0),
		Vector2(1920.0, 675.0), Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 左右封壁
	add_wall_rect(Rect2(0.0, 575.0, 175.0, 200.0))
	add_wall_rect(Rect2(1690.0, 530.0, 230.0, 200.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("E13T-00", "exit", "返回：夜城下层回廊")
	add_actor("E13T-00", Vector2(235.0, 645.0), back_mark)
	add_portal("E13T-00", Vector2(235.0, 645.0), "earth_return", "from_tower", "返回：夜城下层回廊", "left", "", 52.0, 96.0, back_mark)

	register_npc_hotspot(
		"E13T-01",
		Vector2(625.0, 720.0),
		"npc_miao.png",
		"苗岚 · 换体医疗舱",
		"与苗岚核对王座侧翼的相位换体医疗舱记录",
		{ "hotspot_id": "E13T-01", "type": "e13_log", "dialogue_id": "d_e13_miao_throne", "sets_flag": "ch13_s2_miao" }
	)
	register_npc_hotspot(
		"E13T-02",
		Vector2(1155.0, 645.0),
		"npc_fann.png",
		"凡恩 · 旧王座前",
		"走上王座阶前与凡恩正面清算四百年账本",
		{ "hotspot_id": "E13T-02", "type": "e13_fann_confront", "dialogue_id": "d_e13_fann_confront" },
		2,
		1,
		110.0,
		true
	)
	register_marker_hotspot(
		"E13T-03",
		Vector2(1305.0, 675.0),
		"enemy",
		"凡恩·王",
		"凡恩·王",
		{ "hotspot_id": "E13T-03", "type": "e13_battle", "battle_id": "E13-BOSS-FANN", "dialogue_id": "d_e13_fann_battle_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"E13T-04",
		Vector2(1155.0, 735.0),
		"main",
		"崩裂的铁架王座",
		"听凡恩指向穹顶的最后一句话",
		{ "hotspot_id": "E13T-04", "type": "e13_log", "dialogue_id": "d_e13_after_fann" },
		95.0,
		"interact",
		false
	)

	var to_recv: PrologueMapActor = PrologueMapActor.new()
	to_recv.setup_marker_only("E13T-05", "exit", "登上：天幕之上 · 接收层甲板")
	add_actor("E13T-05", Vector2(1615.0, 595.0), to_recv)
	add_portal(
		"E13T-05",
		Vector2(1615.0, 595.0),
		"earth_receiver",
		"from_tower",
		"登上：天幕之上 · 接收层甲板",
		"right",
		"先在王座厅正面对峙并击败凡恩·王，才能开启直通天幕外壳的升降井",
		52.0,
		96.0,
		to_recv
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var miao_done: bool = p_state.is_flag_true("ch13_s2_miao")
	var confronted: bool = p_state.is_flag_true("ch13_fann_confronted")
	var fann_won: bool = p_state.is_battle_won("E13-BOSS-FANN")

	set_portal_state("E13T-00", true)
	sync_hotspot_state("E13T-01", true, not miao_done, true, "npc")
	sync_hotspot_state("E13T-02", not fann_won, miao_done and not confronted, not fann_won, "npc")

	var show_boss: bool = confronted and not fann_won
	sync_hotspot_state("E13T-03", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("E13T-04", fann_won, false, fann_won, "main")

	set_portal_state("E13T-05", fann_won)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(625.0, 720.0)
	if not p_state.is_flag_true("ch13_s2_miao"):
		return Vector2(625.0, 720.0)
	if not p_state.is_flag_true("ch13_fann_confronted"):
		return Vector2(1155.0, 645.0)
	if not p_state.is_battle_won("E13-BOSS-FANN"):
		return Vector2(1305.0, 675.0)
	return Vector2(1615.0, 595.0)
