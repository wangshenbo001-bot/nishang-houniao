class_name AreaTaucetiRing
extends PrologueAreaBase

## 第四章《碎环》· S1 Tau Ceti e 碎屑带旧轨道弹射站（tauceti_ring）
## K-7 受损停靠坞 → 老陈检修受损船壳 → 偏转器观测甲板（旧弹射日志 + 林砚动力学解算）→
## 碎环弹道控制台（三台偏转器定向 2-1-3）→ 强制战 C4-01 碎屑清扫机×2 →
## 可选战 C4-O1 轨道回收机（托马识破夜城回收队独立频段）→ 弹射降落舱口（通往 tauceti_surface）。


func _configure_area_meta() -> void:
	area_id = "tauceti_ring"
	bg_path = "map/tauceti_ring/background.png"
	primary_light_pos = Vector2(980.0, 420.0)
	primary_light_color = Color(0.95, 0.78, 0.44, 0.26)
	primary_light_radius = 660.0
	particle_mode = "dust"

	register_spawn("start", Vector2(410.0, 685.0))
	register_spawn("from_surface", Vector2(1475.0, 650.0))


func _build_area_collisions() -> void:
	# 北侧宇宙虚空、K-7 气闸筒、弹道控制台与三台偏转器炮座（保留右侧八角降落舱口 1440..1745, 480..680）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 445.0),
		Vector2(1450.0, 460.0), Vector2(1260.0, 495.0), Vector2(940.0, 500.0),
		Vector2(670.0, 515.0), Vector2(480.0, 555.0), Vector2(350.0, 595.0),
		Vector2(290.0, 680.0), Vector2(0.0, 680.0),
	]))
	# 左下护栏外轨道宇宙虚空（严格阻断走出钢护栏）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 680.0), Vector2(315.0, 680.0), Vector2(445.0, 1030.0),
		Vector2(445.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧与右下护栏外轨道缺口
	add_wall_polygon(PackedVector2Array([
		Vector2(1760.0, 445.0), Vector2(1920.0, 445.0),
		Vector2(1920.0, 1080.0), Vector2(1340.0, 1080.0),
		Vector2(1325.0, 920.0), Vector2(1725.0, 720.0), Vector2(1765.0, 620.0),
	]))
	# 底部甲板护栏
	add_wall_rect(Rect2(445.0, 1030.0, 895.0, 50.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# C4-01 K-7 受损停靠坞
	var dock: PrologueMapActor = PrologueMapActor.new()
	dock.setup_marker_only("C4-01", "main", "K-7 受损停靠坞")
	add_actor("C4-01", Vector2(365.0, 630.0), dock)
	add_interactable("C4-01", Vector2(365.0, 630.0), 100.0, "interact", "检查 K-7 船壳撞击伤", { "hotspot_id": "C4-01", "type": "tauceti_log", "dialogue_id": "d_c4_dock", "sets_flag": "ch4_r1_dock" }, dock)

	# C4-02 偏转器甲板（旧弹射日志：碎环弹道线索 2-1-3 + 林砚动力学解算）
	var defl_log: PrologueMapActor = PrologueMapActor.new()
	defl_log.setup_marker_only("C4-02", "main", "偏转器观测台")
	add_actor("C4-02", Vector2(740.0, 540.0), defl_log)
	add_interactable("C4-02", Vector2(740.0, 540.0), 95.0, "interact", "读取旧弹射日志与轨道读数", { "hotspot_id": "C4-02", "type": "tauceti_log", "dialogue_id": "d_c4_deflector_log", "sets_flag": "ch4_ballistic_clue_read" }, defl_log)

	# C4-03 主谜题：碎环弹道控制台
	var ballistic: PrologueMapActor = PrologueMapActor.new()
	ballistic.setup_marker_only("C4-03", "main", "碎环弹道控制台")
	add_actor("C4-03", Vector2(1085.0, 555.0), ballistic)
	add_interactable("C4-03", Vector2(1085.0, 555.0), 105.0, "interact", "操作碎环弹道控制台", { "hotspot_id": "C4-03", "type": "tauceti_ballistic", "dialogue_id": "d_c4_puzzle_intro" }, ballistic)

	# C4-04 强制战斗 C4-01：碎屑清扫机 ×2
	var sweepers: PrologueMapActor = PrologueMapActor.new()
	sweepers.setup_marker_only("C4-04", "enemy", "碎屑清扫机×2")
	sweepers.visible = false
	add_actor("C4-04", Vector2(1325.0, 715.0), sweepers)
	add_interactable("C4-04", Vector2(1325.0, 715.0), 115.0, "proximity", "碎屑清扫机×2", { "hotspot_id": "C4-04", "type": "tauceti_battle", "battle_id": "C4-01", "dialogue_id": "d_c4_sweepers_pre" }, sweepers)

	# C4-05 可选战斗 C4-O1：轨道回收机
	var reclaimer: PrologueMapActor = PrologueMapActor.new()
	reclaimer.setup_marker_only("C4-05", "enemy", "轨道回收机（可选）")
	reclaimer.visible = false
	add_actor("C4-05", Vector2(710.0, 905.0), reclaimer)
	add_interactable("C4-05", Vector2(710.0, 905.0), 100.0, "interact", "拦截：轨道回收机（可选）", { "hotspot_id": "C4-05", "type": "tauceti_battle", "battle_id": "C4-O1", "dialogue_id": "d_c4_reclaimer_pre" }, reclaimer)

	# C4-10 老陈（抢修受损船壳 + 拆检旧弹射站焊缝）
	var chen: PrologueMapActor = PrologueMapActor.new()
	chen.setup_npc_sheet("C4-10", "npc_chen.png", 2, 1, 96, 128, 118, "npc", "老陈")
	add_actor("C4-10", Vector2(525.0, 655.0), chen)
	add_interactable("C4-10", Vector2(525.0, 655.0), 90.0, "interact", "与老陈交谈（检修船壳）", { "hotspot_id": "C4-10", "type": "tauceti_crew", "dialogue_id": "d_c4_chen", "sets_flag": "ch4_crew_chen" }, chen)

	# C4-11 托马（外舱守备 + 锁定回收机频段）
	var toma: PrologueMapActor = PrologueMapActor.new()
	toma.setup_npc_sheet("C4-11", "npc_toma.png", 2, 1, 96, 128, 118, "npc", "托马")
	add_actor("C4-11", Vector2(920.0, 810.0), toma)
	add_interactable("C4-11", Vector2(920.0, 810.0), 90.0, "interact", "与托马交谈（外舱警戒）", { "hotspot_id": "C4-11", "type": "tauceti_crew", "dialogue_id": "d_c4_toma", "sets_flag": "ch4_crew_toma" }, toma)

	# C4-12 伊内斯（固定厨舱锅具，位于甲板护栏内侧）
	var ines: PrologueMapActor = PrologueMapActor.new()
	ines.setup_npc_sheet("C4-12", "npc_ines.png", 2, 1, 96, 128, 118, "npc", "伊内斯")
	add_actor("C4-12", Vector2(500.0, 775.0), ines)
	add_interactable("C4-12", Vector2(500.0, 775.0), 90.0, "interact", "与伊内斯交谈", { "hotspot_id": "C4-12", "type": "tauceti_crew", "dialogue_id": "d_c4_ines", "sets_flag": "ch4_crew_ines" }, ines)

	# C4-13 可选采集点：旧弹射线圈
	var g_coil: PrologueMapActor = PrologueMapActor.new()
	g_coil.setup_marker_only("C4-13", "clue", "旧弹射线圈")
	add_actor("C4-13", Vector2(1145.0, 895.0), g_coil)
	add_interactable("C4-13", Vector2(1145.0, 895.0), 85.0, "interact", "拾取：电磁线圈", { "hotspot_id": "C4-13", "type": "tauceti_gather", "resource_id": "coil", "amount": 1 }, g_coil)

	# C4-14 右侧弹射降落舱口 → tauceti_surface
	var to_surface: PrologueMapActor = PrologueMapActor.new()
	to_surface.setup_marker_only("C4-14", "exit", "进入：撞击平原营地")
	add_actor("C4-14", Vector2(1625.0, 625.0), to_surface)
	add_portal(
		"C4-14",
		Vector2(1625.0, 625.0),
		"tauceti_surface",
		"from_ring",
		"进入：撞击平原营地",
		"right",
		"先完成碎环弹道校准并击退碎屑清扫机，清出下降航道",
		52.0,
		96.0,
		to_surface
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var dock_done: bool = p_state.is_flag_true("ch4_r1_dock")
	var clue_done: bool = p_state.is_flag_true("ch4_ballistic_clue_read")
	var puzzle_done: bool = p_state.is_flag_true("ch4_ballistic_solved")
	var c1_won: bool = p_state.is_battle_won("C4-01")
	var o1_won: bool = p_state.is_battle_won("C4-O1")
	var toma_done: bool = p_state.is_flag_true("ch4_crew_toma")

	var a_d: PrologueMapActor = get_actor("C4-01")
	if a_d != null:
		a_d.set_marker_state(not dock_done, "main")
	set_interactable_active("C4-01", true)

	var a_log: PrologueMapActor = get_actor("C4-02")
	if a_log != null:
		a_log.set_marker_state(dock_done and not clue_done, "main")
	set_interactable_active("C4-02", dock_done)

	var a_puz: PrologueMapActor = get_actor("C4-03")
	if a_puz != null:
		a_puz.set_marker_state(clue_done and not puzzle_done, "main")
	set_interactable_active("C4-03", dock_done)

	# 强制战 C4-01：读完偏转器日志或解完弹道后挡在降落通道前
	var show_sweepers: bool = dock_done and clue_done and not c1_won
	var a_sw: PrologueMapActor = get_actor("C4-04")
	if a_sw != null:
		a_sw.visible = show_sweepers
		a_sw.set_marker_state(show_sweepers, "enemy")
	set_interactable_active("C4-04", show_sweepers)

	# 可选战 C4-O1：和托马确认异常频段后出现
	var show_rec: bool = dock_done and toma_done and not o1_won
	var a_rc: PrologueMapActor = get_actor("C4-05")
	if a_rc != null:
		a_rc.visible = show_rec
		a_rc.set_marker_state(show_rec, "enemy")
	set_interactable_active("C4-05", show_rec)

	for cs in [
		["C4-10", true, "ch4_crew_chen"],
		["C4-11", dock_done, "ch4_crew_toma"],
		["C4-12", true, "ch4_crew_ines"],
	]:
		var cid: String = str(cs[0])
		var vis: bool = bool(cs[1])
		var done: bool = p_state.is_flag_true(str(cs[2]))
		var ca: PrologueMapActor = get_actor(cid)
		if ca != null:
			ca.visible = vis
			ca.set_marker_state(vis and not done, "npc")
		set_interactable_active(cid, vis)

	var gathered: bool = p_state.is_flag_true("gathered_C4-13")
	set_interactable_active("C4-13", not gathered)
	var g_act: PrologueMapActor = get_actor("C4-13")
	if g_act != null:
		g_act.set_marker_state(not gathered, "clue")

	var drop_ready: bool = (puzzle_done and c1_won) or p_state.is_flag_true("ch4_drop_corridor_open")
	set_portal_state("C4-14", drop_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(365.0, 630.0)
	if not p_state.is_flag_true("ch4_r1_dock"):
		return Vector2(365.0, 630.0)
	if not p_state.is_flag_true("ch4_ballistic_clue_read"):
		return Vector2(740.0, 540.0)
	if not p_state.is_flag_true("ch4_ballistic_solved"):
		return Vector2(1085.0, 555.0)
	if not p_state.is_battle_won("C4-01"):
		return Vector2(1325.0, 715.0)
	return Vector2(1625.0, 625.0)
