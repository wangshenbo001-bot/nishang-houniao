class_name AreaM3Polar
extends PrologueAreaBase

## 第一章《赤沙》· S3 北极冰盖
## 冰桥（重力）→ 钻井平台电梯（7 接线 / 托马旧电池 / 老陈修好）→ 冰下湖（苗岚取样）→ 播种机 A-7 BOSS → 收尾


func _configure_area_meta() -> void:
	area_id = "m3_polar"
	bg_path = "map/m3_polar/background.png"
	primary_light_pos = Vector2(1300.0, 620.0)
	primary_light_color = Color(0.50, 0.78, 1.0, 0.22)
	primary_light_radius = 620.0
	particle_mode = "wind"

	register_spawn("from_m2", Vector2(260.0, 885.0))
	register_spawn("start", Vector2(260.0, 885.0))


func _build_area_collisions() -> void:
	# 极夜天空 / 远处冰原
	add_wall_rect(Rect2(0.0, 0.0, 1920.0, 500.0))
	# 左侧冰崖
	add_wall_rect(Rect2(0.0, 500.0, 360.0, 420.0))
	# 钻井平台基座（中景偏右）
	add_wall_rect(Rect2(1120.0, 500.0, 800.0, 90.0))
	# 右下冰脊
	add_wall_rect(Rect2(1400.0, 880.0, 520.0, 200.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# M3-00 返回阿瑞斯-1
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("M3-00", "exit", "返回：阿瑞斯-1")
	add_actor("M3-00", Vector2(120.0, 900.0), back_mark)
	add_portal("M3-00", Vector2(120.0, 900.0), "m2_valles", "from_s3", "返回：阿瑞斯-1", "left", "", 52.0, 96.0, back_mark)

	# M3-01 冰桥（重力压塌）
	var bridge: PrologueMapActor = PrologueMapActor.new()
	bridge.setup_prop("M3-01", "mars_icebridge.png", "main", 0.58, 0.84, "冰桥")
	add_actor("M3-01", Vector2(640.0, 765.0), bridge)
	add_interactable("M3-01", Vector2(640.0, 765.0), 100.0, "interact", "处理冰桥", { "hotspot_id": "M3-01", "type": "mars_repair", "repair_kind": "bridge", "requires_element": "gravity", "label": "冰桥", "dialogue_id": "d_m3_bridge" }, bridge)

	# M3-02 钻井平台电梯
	var lift: PrologueMapActor = PrologueMapActor.new()
	lift.setup_prop("M3-02", "mars_elevator.png", "main", 0.56, 0.86, "钻井平台电梯")
	add_actor("M3-02", Vector2(900.0, 620.0), lift)
	add_interactable("M3-02", Vector2(900.0, 640.0), 100.0, "interact", "检查钻井平台电梯", { "hotspot_id": "M3-02", "type": "mars_elevator", "dialogue_id": "d_m3_elevator" }, lift)

	# M3-03 冰下湖
	var lake: PrologueMapActor = PrologueMapActor.new()
	lake.setup_prop("M3-03", "mars_subglacial.png", "clue", 0.60, 0.84, "冰下湖")
	add_actor("M3-03", Vector2(1180.0, 740.0), lake)
	add_interactable("M3-03", Vector2(1180.0, 760.0), 105.0, "interact", "查看冰下湖", { "hotspot_id": "M3-03", "type": "mars_log", "dialogue_id": "d_m3_subglacial", "sets_flag": "m3_subglacial_seen" }, lake)

	# M3-04 播种机 A-7（BOSS）
	var seeder: PrologueMapActor = PrologueMapActor.new()
	seeder.setup_prop("M3-04", "mars_seeder.png", "main", 0.62, 0.88, "播种机 A-7")
	seeder.visible = false
	add_actor("M3-04", Vector2(1520.0, 680.0), seeder)
	add_interactable("M3-04", Vector2(1520.0, 700.0), 130.0, "proximity", "播种机 A-7", { "hotspot_id": "M3-04", "type": "mars_battle", "battle_id": "M3-01", "dialogue_id": "d_m3_seeder" }, seeder)

	# 采集点：水冰 ×3、干冰 ×2
	for g in [
		["M3-06", "水冰", Vector2(345.0, 870.0), "water_ice"],
		["M3-07", "水冰", Vector2(975.0, 725.0), "water_ice"],
		["M3-08", "水冰", Vector2(1335.0, 910.0), "water_ice"],
		["M3-09", "干冰", Vector2(240.0, 950.0), "dry_ice"],
		["M3-10", "干冰", Vector2(1350.0, 700.0), "dry_ice"],
	]:
		var g_mark: PrologueMapActor = PrologueMapActor.new()
		g_mark.setup_marker_only(str(g[0]), "clue", str(g[1]))
		add_actor(str(g[0]), g[2], g_mark)
		add_interactable(str(g[0]), g[2], 80.0, "interact", "拾取：%s" % str(g[1]), { "hotspot_id": str(g[0]), "type": "mars_gather", "resource_id": str(g[3]), "amount": 1 }, g_mark)

	# M3-05 平台喇叭（S3 收尾）
	var finish_mark: PrologueMapActor = PrologueMapActor.new()
	finish_mark.setup_marker_only("M3-05", "main", "平台喇叭")
	add_actor("M3-05", Vector2(965.0, 585.0), finish_mark)
	add_interactable("M3-05", Vector2(965.0, 585.0), 95.0, "interact", "平台喇叭", { "hotspot_id": "M3-05", "type": "mars_s3_finish", "dialogue_id": "d_m3_s3_end" }, finish_mark)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var bridge_fixed: bool = p_state.is_flag_true("m3_bridge_fixed")
	var elevator_fixed: bool = p_state.is_flag_true("m3_elevator_fixed")
	var lake_seen: bool = p_state.is_flag_true("m3_subglacial_seen")
	var battle_won: bool = p_state.is_battle_won("M3-01")
	var s3_done: bool = p_state.is_flag_true("m3_s3_complete")

	set_portal_state("M3-00", true)

	var a_bridge: PrologueMapActor = get_actor("M3-01")
	if a_bridge != null:
		a_bridge.set_marker_state(not bridge_fixed, "main")
	set_interactable_active("M3-01", not bridge_fixed)

	# 电梯：冰桥之后
	var show_platform: bool = bridge_fixed
	var a_lift: PrologueMapActor = get_actor("M3-02")
	if a_lift != null:
		a_lift.visible = show_platform
		a_lift.set_marker_state(show_platform and not elevator_fixed, "main")
	set_interactable_active("M3-02", show_platform and not elevator_fixed)

	# 冰下湖：电梯修好之后
	var show_lake: bool = show_platform and elevator_fixed
	var a_lake: PrologueMapActor = get_actor("M3-03")
	if a_lake != null:
		a_lake.visible = show_lake
		a_lake.set_marker_state(show_lake and not lake_seen, "clue")
	set_interactable_active("M3-03", show_lake)

	# 播种机：冰下湖之后出现；打赢后消失
	var show_seeder: bool = show_lake and lake_seen and not battle_won
	var a_seeder: PrologueMapActor = get_actor("M3-04")
	if a_seeder != null:
		a_seeder.visible = show_seeder
	set_interactable_active("M3-04", show_seeder)

	# 采集点
	for gid: String in ["M3-06", "M3-07", "M3-08", "M3-09", "M3-10"]:
		var gathered: bool = p_state.is_flag_true("gathered_%s" % gid)
		set_interactable_active(gid, not gathered)
		var g_actor: PrologueMapActor = get_actor(gid)
		if g_actor != null:
			g_actor.set_marker_state(not gathered, "clue")

	# 平台喇叭 / 收尾：打赢播种机后
	var a_fin: PrologueMapActor = get_actor("M3-05")
	if a_fin != null:
		a_fin.set_marker_state(battle_won and not s3_done, "main")
	set_interactable_active("M3-05", battle_won and not s3_done)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(560.0, 800.0)
	if not p_state.is_flag_true("m3_bridge_fixed"):
		return Vector2(640.0, 765.0)
	if not p_state.is_flag_true("m3_elevator_fixed"):
		return Vector2(925.0, 650.0)
	if not p_state.is_flag_true("m3_subglacial_seen"):
		return Vector2(1180.0, 760.0)
	if not p_state.is_battle_won("M3-01"):
		return Vector2(1520.0, 705.0)
	if not p_state.is_flag_true("m3_s3_complete"):
		return Vector2(965.0, 585.0)
	return Vector2(130.0, 920.0)
