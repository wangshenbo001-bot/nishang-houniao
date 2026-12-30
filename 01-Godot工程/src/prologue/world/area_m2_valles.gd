class_name AreaM2Valles
extends PrologueAreaBase

## 第一章《赤沙》· S2 水手谷 · 阿瑞斯-1
## 气闸 → 园丁 → 日志/温室/简报 → 磁选机房解锁电磁 → 维护机战斗 → S2 收尾


func _configure_area_meta() -> void:
	area_id = "m2_valles"
	bg_path = "map/m2_valles/background.png"
	primary_light_pos = Vector2(1100.0, 700.0)
	primary_light_color = Color(0.45, 0.80, 0.95, 0.22)
	primary_light_radius = 560.0
	particle_mode = "wind"

	register_spawn("from_m1", Vector2(315.0, 835.0))
	register_spawn("start", Vector2(315.0, 835.0))
	register_spawn("from_s3", Vector2(365.0, 910.0))


func _build_area_collisions() -> void:
	# 远景：岩壁 / 天空
	add_wall_rect(Rect2(0.0, 0.0, 1920.0, 520.0))
	# 前哨岩壁与设备
	add_wall_rect(Rect2(760.0, 520.0, 460.0, 100.0))
	add_wall_rect(Rect2(1240.0, 520.0, 380.0, 100.0))
	# 左边界墙
	add_wall_rect(Rect2(0.0, 520.0, 200.0, 400.0))
	# 右下岩块
	add_wall_rect(Rect2(1620.0, 760.0, 300.0, 320.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# M2-00 返回乌托邦平原
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("M2-00", "exit", "返回：乌托邦平原")
	add_actor("M2-00", Vector2(140.0, 860.0), back_mark)
	add_portal("M2-00", Vector2(140.0, 860.0), "m1_utopia", "from_s2", "返回：乌托邦平原", "left", "", 52.0, 96.0, back_mark)

	# M2-01 气闸门
	var airlock: PrologueMapActor = PrologueMapActor.new()
	airlock.setup_prop("M2-01", "mars_airlock.png", "main", 0.62, 0.86, "气闸门")
	add_actor("M2-01", Vector2(460.0, 740.0), airlock)
	add_interactable("M2-01", Vector2(460.0, 760.0), 100.0, "interact", "检查气闸门", { "hotspot_id": "M2-01", "type": "mars_airlock", "dialogue_id": "d_m2_airlock" }, airlock)

	# M2-02 园丁（主控室屏幕）
	var garden: PrologueMapActor = PrologueMapActor.new()
	garden.setup_prop("M2-02", "mars_gardener_terminal.png", "main", 0.56, 0.86, "园丁")
	add_actor("M2-02", Vector2(960.0, 755.0), garden)
	add_interactable("M2-02", Vector2(960.0, 755.0), 110.0, "proximity", "与园丁交谈", { "hotspot_id": "M2-02", "type": "mars_gardener", "dialogue_id": "d_m2_gardener" }, garden)

	# M2-03 日志
	var log: PrologueMapActor = PrologueMapActor.new()
	log.setup_prop("M2-03", "mars_gardener_terminal.png", "clue", 0.38, 0.86, "园丁的日志")
	add_actor("M2-03", Vector2(1100.0, 755.0), log)
	add_interactable("M2-03", Vector2(1100.0, 755.0), 95.0, "interact", "读取前哨日志", { "hotspot_id": "M2-03", "type": "mars_log", "dialogue_id": "d_m2_logs", "sets_flag": "m2_logs_read" }, log)

	# M2-04 温室
	var gh: PrologueMapActor = PrologueMapActor.new()
	gh.setup_prop("M2-04", "mars_greenhouse.png", "main", 0.56, 0.84, "温室")
	add_actor("M2-04", Vector2(1335.0, 785.0), gh)
	add_interactable("M2-04", Vector2(1335.0, 785.0), 100.0, "interact", "查看荒废的温室", { "hotspot_id": "M2-04", "type": "mars_log", "dialogue_id": "d_m2_greenhouse", "sets_flag": "m2_greenhouse_seen" }, gh)

	# M2-07 主控室终端（深空勘探简报）
	var term: PrologueMapActor = PrologueMapActor.new()
	term.setup_prop("M2-07", "old_terminal.png", "clue", 0.62, 0.88, "主控室终端")
	add_actor("M2-07", Vector2(900.0, 850.0), term)
	add_interactable("M2-07", Vector2(900.0, 860.0), 95.0, "interact", "读取主控室终端", { "hotspot_id": "M2-07", "type": "mars_log", "dialogue_id": "d_m2_briefing", "sets_flag": "m2_briefing_read" }, term)

	# M2-05 电磁线圈（磁选机房）
	var coil: PrologueMapActor = PrologueMapActor.new()
	coil.setup_prop("M2-05", "mars_coil.png", "main", 0.52, 0.84, "电磁线圈")
	add_actor("M2-05", Vector2(1180.0, 820.0), coil)
	add_interactable("M2-05", Vector2(1180.0, 840.0), 95.0, "interact", "接入电磁线圈", { "hotspot_id": "M2-05", "type": "mars_unlock_em", "dialogue_id": "d_m2_coil" }, coil)

	# M2-06 维护机（战斗中出现的敌人）
	var maint: PrologueMapActor = PrologueMapActor.new()
	maint.setup_marker_only("M2-06", "enemy", "维护机")
	maint.visible = false
	add_actor("M2-06", Vector2(1480.0, 840.0), maint)
	add_interactable("M2-06", Vector2(1480.0, 840.0), 115.0, "proximity", "维护机", { "hotspot_id": "M2-06", "type": "mars_battle", "battle_id": "M2-01", "dialogue_id": "d_m2_gardener_2" }, maint)

	# M2-08 前哨出口 / S2 收尾
	var finish_mark: PrologueMapActor = PrologueMapActor.new()
	finish_mark.setup_marker_only("M2-08", "main", "前哨出口")
	add_actor("M2-08", Vector2(640.0, 880.0), finish_mark)
	add_interactable("M2-08", Vector2(640.0, 880.0), 95.0, "interact", "回到前哨出口", { "hotspot_id": "M2-08", "type": "mars_s2_finish", "dialogue_id": "d_m2_s2_end" }, finish_mark)

	# M2-12 前哨工作台（电磁解锁后可用）
	var bench_mark: PrologueMapActor = PrologueMapActor.new()
	bench_mark.setup_marker_only("M2-12", "main", "前哨工作台")
	bench_mark.visible = false
	add_actor("M2-12", Vector2(1180.0, 980.0), bench_mark)
	add_interactable("M2-12", Vector2(1180.0, 980.0), 95.0, "interact", "前哨工作台（制作）", { "hotspot_id": "M2-12", "type": "mars_workbench" }, bench_mark)

	# 采集点：氧化铁粉尘 ×2、线圈 ×1、旧电池 ×1
	for g in [
		["M2-13", "氧化铁粉尘", Vector2(355.0, 805.0), "iron_dust"],
		["M2-14", "氧化铁粉尘", Vector2(1500.0, 820.0), "iron_dust"],
		["M2-15", "线圈", Vector2(1300.0, 965.0), "coil"],
		["M2-16", "旧电池", Vector2(545.0, 965.0), "old_battery"],
	]:
		var g_mark: PrologueMapActor = PrologueMapActor.new()
		g_mark.setup_marker_only(str(g[0]), "clue", str(g[1]))
		add_actor(str(g[0]), g[2], g_mark)
		add_interactable(str(g[0]), g[2], 80.0, "interact", "拾取：%s" % str(g[1]), { "hotspot_id": str(g[0]), "type": "mars_gather", "resource_id": str(g[3]), "amount": 1 }, g_mark)

	# M2-10 前哨结算台（S3 完成后，做 S4 决定）
	var decide_mark: PrologueMapActor = PrologueMapActor.new()
	decide_mark.setup_marker_only("M2-10", "main", "前哨结算台")
	decide_mark.visible = false
	add_actor("M2-10", Vector2(1000.0, 720.0), decide_mark)
	add_interactable("M2-10", Vector2(1000.0, 720.0), 100.0, "interact", "前哨主控 · 结算", { "hotspot_id": "M2-10", "type": "mars_decide", "dialogue_id": "d_m4_decide" }, decide_mark)

	# M2-11 登舰（S4 完成后）
	var launch_mark: PrologueMapActor = PrologueMapActor.new()
	launch_mark.setup_marker_only("M2-11", "main", "登舰 · K-7 驾驶舱")
	launch_mark.visible = false
	add_actor("M2-11", Vector2(1400.0, 950.0), launch_mark)
	add_interactable("M2-11", Vector2(1400.0, 950.0), 100.0, "interact", "登舰", { "hotspot_id": "M2-11", "type": "mars_launch", "dialogue_id": "d_m5_k7" }, launch_mark)

	# M2-09 前往北极冰盖（S2 完成后解锁）
	var to_m3: PrologueMapActor = PrologueMapActor.new()
	to_m3.setup_marker_only("M2-09", "exit", "前往：北极冰盖")
	add_actor("M2-09", Vector2(330.0, 940.0), to_m3)
	add_portal(
		"M2-09",
		Vector2(330.0, 940.0),
		"m3_polar",
		"from_m2",
		"前往：北极冰盖",
		"down",
		"先完成 S2：气闸、园丁、维护机，再接入电磁线圈",
		52.0,
		96.0,
		to_m3
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var airlock_open: bool = p_state.is_flag_true("m2_airlock_open")
	var em_unlocked: bool = p_state.is_flag_true("m2_em_unlocked")
	var battle_won: bool = p_state.is_battle_won("M2-01")
	var s2_done: bool = p_state.is_flag_true("m2_s2_complete")

	set_portal_state("M2-00", true)

	var a_air: PrologueMapActor = get_actor("M2-01")
	if a_air != null:
		a_air.set_marker_state(not airlock_open, "main")
	set_interactable_active("M2-01", not airlock_open)

	# 园丁 / 日志 / 温室：气闸打开后才出现
	var show_interior: bool = airlock_open
	var a_garden: PrologueMapActor = get_actor("M2-02")
	if a_garden != null:
		a_garden.visible = show_interior
		a_garden.set_marker_state(not p_state.is_flag_true("m2_gardener_met"), "main")
	set_interactable_active("M2-02", show_interior and not p_state.is_flag_true("m2_gardener_met"))
	var a_log: PrologueMapActor = get_actor("M2-03")
	if a_log != null:
		a_log.visible = show_interior
		a_log.set_marker_state(show_interior and not p_state.is_flag_true("m2_logs_read"), "clue")
	set_interactable_active("M2-03", show_interior)
	var a_gh: PrologueMapActor = get_actor("M2-04")
	if a_gh != null:
		a_gh.visible = show_interior
		a_gh.set_marker_state(show_interior and not p_state.is_flag_true("m2_greenhouse_seen"), "main")
	set_interactable_active("M2-04", show_interior)
	var a_term: PrologueMapActor = get_actor("M2-07")
	if a_term != null:
		a_term.visible = show_interior
		a_term.set_marker_state(show_interior and not p_state.is_flag_true("m2_briefing_read"), "clue")
	set_interactable_active("M2-07", show_interior)

	# 电磁线圈：室内 + 读过简报/日志后可见
	var a_coil: PrologueMapActor = get_actor("M2-05")
	if a_coil != null:
		a_coil.visible = show_interior
		a_coil.set_marker_state(show_interior and not em_unlocked, "main")
	set_interactable_active("M2-05", show_interior and not em_unlocked)

	# 维护机：气闸打开 + 读过日志和温室 + 未打赢时出现
	var ready: bool = show_interior and p_state.is_flag_true("m2_logs_read") and p_state.is_flag_true("m2_greenhouse_seen") and not battle_won
	var a_m: PrologueMapActor = get_actor("M2-06")
	if a_m != null:
		a_m.visible = ready
		a_m.set_marker_state(ready, "main")
	set_interactable_active("M2-06", ready)

	# 出口收尾：打赢维护机后
	var a_fin: PrologueMapActor = get_actor("M2-08")
	if a_fin != null:
		a_fin.set_marker_state(battle_won and not s2_done, "main")
	set_interactable_active("M2-08", battle_won and not s2_done)

	# 去北极冰盖：S2 收尾完成后解锁
	set_portal_state("M2-09", p_state.is_flag_true("m2_s2_complete"))

	# 工作台：电磁解锁后出现
	var bench_ok: bool = p_state.is_flag_true("m2_em_unlocked")
	var a_bench: PrologueMapActor = get_actor("M2-12")
	if a_bench != null:
		a_bench.visible = bench_ok
		a_bench.set_marker_state(bench_ok, "main")
	set_interactable_active("M2-12", bench_ok)

	# 采集点
	for gid: String in ["M2-13", "M2-14", "M2-15", "M2-16"]:
		var gathered: bool = p_state.is_flag_true("gathered_%s" % gid)
		set_interactable_active(gid, not gathered)
		var g_actor: PrologueMapActor = get_actor(gid)
		if g_actor != null:
			g_actor.set_marker_state(not gathered, "clue")

	# S3 完成后：前哨结算台（S4）
	var s3_done: bool = p_state.is_flag_true("m3_s3_complete")
	var s4_done: bool = p_state.is_flag_true("m4_s4_complete")
	var m5_done: bool = p_state.is_flag_true("m5_complete")
	var a_decide: PrologueMapActor = get_actor("M2-10")
	if a_decide != null:
		a_decide.visible = s3_done
		a_decide.set_marker_state(s3_done and not s4_done, "main")
	set_interactable_active("M2-10", s3_done and not s4_done)

	# S4 完成后：登舰（S5）
	var a_launch: PrologueMapActor = get_actor("M2-11")
	if a_launch != null:
		a_launch.visible = s4_done
		a_launch.set_marker_state(s4_done and not m5_done, "main")
	set_interactable_active("M2-11", s4_done and not m5_done)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(460.0, 760.0)
	if not p_state.is_flag_true("m2_airlock_open"):
		return Vector2(460.0, 760.0)
	if not p_state.is_flag_true("m2_gardener_met"):
		return Vector2(820.0, 600.0)
	if not p_state.is_flag_true("m2_logs_read"):
		return Vector2(1040.0, 620.0)
	if not p_state.is_flag_true("m2_greenhouse_seen"):
		return Vector2(1320.0, 600.0)
	if not p_state.is_battle_won("M2-01"):
		return Vector2(1480.0, 840.0)
	if not p_state.is_flag_true("m2_em_unlocked"):
		return Vector2(1180.0, 840.0)
	if not p_state.is_flag_true("m2_s2_complete"):
		return Vector2(640.0, 880.0)
	if p_state.is_flag_true("m3_s3_complete") and not p_state.is_flag_true("m4_s4_complete"):
		return Vector2(1000.0, 720.0)
	if p_state.is_flag_true("m4_s4_complete") and not p_state.is_flag_true("m5_complete"):
		return Vector2(1400.0, 950.0)
	return Vector2(140.0, 860.0)
