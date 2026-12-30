class_name AreaEarthReceiver
extends PrologueAreaBase

## 第十三章《逆潮》· S3/S4 天幕之上 · 接收层甲板（earth_receiver）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：接收层三节点勘测仪（林砚物理耦合约束，零字面序列）→ 主谜题：接收层三节点释放台（关闭天幕吸取、暴露井主投影）→
## 312 最终留言终端（417 念完 8 人全队名字）→ 强制 Boss 2 E13-BOSS-SHEPHERD 天幕·牧者（奖励 sunrise + 触发 6 格动态漫《逆潮日出》）→
## S4 天幕破晓抉择台（凡恩命运抉择 ch13_fann_fate + 解锁星图第 14 节点第 13 颗静区坐标！）。


func _configure_area_meta() -> void:
	area_id = "earth_receiver"
	bg_path = "map/earth_receiver/background.png"
	primary_light_pos = Vector2(1380.0, 380.0)
	primary_light_color = Color(0.98, 0.80, 0.46, 0.30)
	primary_light_radius = 760.0
	particle_mode = "warm_dust"

	register_spawn("from_tower", Vector2(535.0, 525.0))
	register_spawn("start", Vector2(535.0, 525.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧气闸舱壁、三座接收节点塔底座与圆形钢格栅平台东北云海临空沿（严格贴边，零越栏浮空）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 615.0),
		Vector2(1785.0, 595.0), Vector2(1700.0, 515.0), Vector2(1545.0, 465.0),
		Vector2(1320.0, 445.0), Vector2(1140.0, 455.0), Vector2(930.0, 475.0),
		Vector2(875.0, 525.0), Vector2(730.0, 535.0), Vector2(615.0, 480.0),
		Vector2(555.0, 445.0), Vector2(380.0, 425.0), Vector2(0.0, 425.0),
	]))
	# 楼梯东北扶手隔离栏（引导玩家沿 115px 宽阔铁梯下行至下层甲板再转入主台）
	add_wall_polygon(PackedVector2Array([
		Vector2(575.0, 480.0), Vector2(620.0, 470.0), Vector2(790.0, 620.0),
		Vector2(760.0, 650.0),
	]))
	# 西南楼梯外沿深渊、下层甲板栏杆与圆形格栅平台南缘云海落差（严格贴合钢沿）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 425.0), Vector2(375.0, 425.0), Vector2(375.0, 525.0),
		Vector2(455.0, 540.0), Vector2(710.0, 795.0), Vector2(945.0, 810.0),
		Vector2(1075.0, 755.0), Vector2(1210.0, 795.0), Vector2(1410.0, 810.0),
		Vector2(1595.0, 790.0), Vector2(1730.0, 730.0), Vector2(1795.0, 650.0),
		Vector2(1785.0, 595.0), Vector2(1920.0, 615.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("E13V-00", "exit", "返回：中央塔 · 王座厅")
	add_actor("E13V-00", Vector2(430.0, 470.0), back_mark)
	add_portal("E13V-00", Vector2(430.0, 470.0), "earth_tower", "from_receiver", "返回：中央塔 · 王座厅", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"E13V-01",
		Vector2(835.0, 685.0),
		"main",
		"接收层三节点勘测仪",
		"与林砚读取天幕、名单与光通三节点的物理耦合约束",
		{ "hotspot_id": "E13V-01", "type": "e13_log", "dialogue_id": "d_e13_receiver_log", "sets_flag": "ch13_s3_log" },
		100.0
	)
	register_marker_hotspot(
		"E13V-02",
		Vector2(995.0, 565.0),
		"main",
		"接收层三节点释放台",
		"配平天幕、名单与光通三节点，关闭接收层吸取并暴露井主投影",
		{ "hotspot_id": "E13V-02", "type": "e13_receiver_puzzle", "dialogue_id": "d_e13_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"E13V-03",
		Vector2(1170.0, 575.0),
		"main",
		"312 最终留言终端",
		"播放父亲顾长明留在天幕外壳的最后一段录音",
		{ "hotspot_id": "E13V-03", "type": "e13_seg_final", "dialogue_id": "d_e13_312_final" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"E13V-04",
		Vector2(1605.0, 635.0),
		"enemy",
		"天幕·牧者（井主投影）",
		"天幕·牧者（井主投影）",
		{ "hotspot_id": "E13V-04", "type": "e13_battle", "battle_id": "E13-BOSS-SHEPHERD", "dialogue_id": "d_e13_shepherd_pre" },
		125.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"E13V-05",
		Vector2(1420.0, 615.0),
		"main",
		"天幕破晓抉择台",
		"日出抉择台 · 凡恩命运与启程第 13 颗静区坐标",
		{ "hotspot_id": "E13V-05", "type": "e13_decide", "dialogue_id": "d_e13_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"E13V-10",
		Vector2(1225.0, 725.0),
		"npc_seven.png",
		"7 · 静区坐标冷库",
		"查看 7 从崩解接收层抢出的第 13 颗完整坐标",
		{ "hotspot_id": "E13V-10", "type": "e13_log", "dialogue_id": "d_e13_seven_coord", "sets_flag": "ch13_crew_seven" },
		2,
		1,
		90.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch13_s3_log")
	var recv_solved: bool = p_state.is_flag_true("ch13_receiver_solved")
	var final_done: bool = p_state.is_flag_true("ch13_312_final")
	var boss_won: bool = p_state.is_battle_won("E13-BOSS-SHEPHERD")
	var ch13_done: bool = p_state.is_flag_true("ch13_earth_complete")

	set_portal_state("E13V-00", true)
	sync_hotspot_state("E13V-01", true, not log_done, true, "main")
	sync_hotspot_state("E13V-02", true, log_done and not recv_solved, true, "main")
	sync_hotspot_state("E13V-03", recv_solved, recv_solved and not final_done, recv_solved, "main")

	var show_boss: bool = final_done and not boss_won
	sync_hotspot_state("E13V-04", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("E13V-05", boss_won, boss_won and not ch13_done, boss_won, "main")
	sync_hotspot_state("E13V-10", boss_won, false, boss_won, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(835.0, 685.0)
	if not p_state.is_flag_true("ch13_s3_log"):
		return Vector2(835.0, 685.0)
	if not p_state.is_flag_true("ch13_receiver_solved"):
		return Vector2(995.0, 565.0)
	if not p_state.is_flag_true("ch13_312_final"):
		return Vector2(1170.0, 575.0)
	if not p_state.is_battle_won("E13-BOSS-SHEPHERD"):
		return Vector2(1605.0, 635.0)
	return Vector2(1420.0, 615.0)
