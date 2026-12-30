class_name AreaLhsMine
extends PrologueAreaBase

## 第七章《高重》· S2/S3/S4 LHS 1140 b 旧矿站配重层与核心层（lhs_mine）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：矿工配重手册（主副锚大小关系约束，零字面序列）→ 主谜题：配重升降三组静平衡 →
## 旧排异原型档案柜（7 破译六份烧毁档与 L-1 晶振密钥）→ L-1 晶振握手总线（417 右臂只读扇区本地解封 312 第 6 段，
## 触发 6 格动态漫《六次失败》并发放深重力井 deep_well）→ 苗岚 / 7 / 林砚 / 418 船员节点 →
## 强制 Boss L7-BOSS 沉锚 L-1 → S4 航线结算台（宜居度 6% / 解锁 toi_700_d）。


func _configure_area_meta() -> void:
	area_id = "lhs_mine"
	bg_path = "map/lhs_mine/background.png"
	primary_light_pos = Vector2(1120.0, 505.0)
	primary_light_color = Color(0.96, 0.70, 0.42, 0.22)
	primary_light_radius = 640.0
	particle_mode = "slow_dust"

	register_spawn("from_canyon", Vector2(255.0, 870.0))
	register_spawn("start", Vector2(255.0, 870.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧电梯配重架、三组铸铁配重基座与钻探大厅背墙（沿配重底座与北侧护栏基线贴合，完整释放上左格栅栈桥入口与转角宽度）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 520.0),
		Vector2(1660.0, 540.0), Vector2(1360.0, 540.0), Vector2(1120.0, 505.0),
		Vector2(920.0, 505.0), Vector2(865.0, 515.0), Vector2(740.0, 460.0),
		Vector2(695.0, 445.0), Vector2(540.0, 528.0), Vector2(355.0, 635.0),
		Vector2(215.0, 710.0), Vector2(110.0, 750.0), Vector2(0.0, 760.0),
	]))
	# 中央配重链井深渊（四边严格贴齐钢格栅地台边缘与护栏立柱底座，含东侧突出电气机柜平台，阻断 417 脚部越过护栏悬空）
	add_wall_polygon(PackedVector2Array([
		Vector2(262.0, 832.0), Vector2(695.0, 575.0), Vector2(810.0, 642.0),
		Vector2(822.0, 742.0), Vector2(812.0, 775.0), Vector2(502.0, 1006.0),
	]))
	# 中央下方深渊缺口（底缘延伸至 1080 与南界护栏无缝闭合）
	add_wall_polygon(PackedVector2Array([
		Vector2(710.0, 1080.0), Vector2(720.0, 1025.0), Vector2(950.0, 855.0),
		Vector2(1125.0, 920.0), Vector2(1175.0, 1080.0),
	]))
	# 左侧配重层闸墙与左下岩崖外缘（紧贴左下格栅栈桥外沿）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 760.0), Vector2(70.0, 760.0), Vector2(70.0, 865.0),
		Vector2(275.0, 1068.0), Vector2(275.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧与右下钻探大厅承重墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1775.0, 520.0), Vector2(1920.0, 520.0),
		Vector2(1920.0, 1080.0), Vector2(1540.0, 1080.0),
		Vector2(1765.0, 915.0), Vector2(1795.0, 645.0),
	]))
	# 底部承重钢板护栏（下移至 y=1068，为南角 V 形格栅通道保留 60px+ 实体通行宽度，配合角色 y<=1052 边界）
	add_wall_rect(Rect2(275.0, 1068.0, 1265.0, 12.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("L7R-00", "exit", "返回：高重峡谷")
	add_actor("L7R-00", Vector2(145.0, 815.0), back_mark)
	add_portal("L7R-00", Vector2(145.0, 815.0), "lhs_canyon", "from_mine", "返回：高重峡谷", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"L7R-01",
		Vector2(435.0, 675.0),
		"main",
		"矿工配重手册",
		"读取旧矿工的配重操作手册",
		{ "hotspot_id": "L7R-01", "type": "lhs_log", "dialogue_id": "d_l7_manual", "sets_flag": "ch7_s2_manual" },
		100.0
	)
	register_marker_hotspot(
		"L7R-02",
		Vector2(795.0, 575.0),
		"main",
		"配重升降控制台",
		"配平三组铸铁配重",
		{ "hotspot_id": "L7R-02", "type": "lhs_counterweight_puzzle", "dialogue_id": "d_l7_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"L7R-03",
		Vector2(1010.0, 535.0),
		"main",
		"旧排异原型档案柜",
		"破译核心层旧档案柜",
		{ "hotspot_id": "L7R-03", "type": "lhs_log", "dialogue_id": "d_l7_proto_log", "sets_flag": "ch7_s2_proto" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"L7R-04",
		Vector2(1215.0, 605.0),
		"main",
		"L-1 晶振握手总线",
		"将右臂接入 L-1 总线握手",
		{ "hotspot_id": "L7R-04", "type": "lhs_core_bus", "dialogue_id": "d_l7_bus" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"L7R-06",
		Vector2(1585.0, 700.0),
		"enemy",
		"沉锚 L-1",
		"沉锚 L-1",
		{ "hotspot_id": "L7R-06", "type": "lhs_battle", "battle_id": "L7-BOSS", "dialogue_id": "d_l7_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"L7R-07",
		Vector2(1385.0, 615.0),
		"main",
		"矿站航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "L7R-07", "type": "lhs_decide", "dialogue_id": "d_l7_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"L7R-05",
		Vector2(375.0, 935.0),
		"npc_miao.png",
		"苗岚",
		"与苗岚交谈（右臂核心排异读数）",
		{ "hotspot_id": "L7R-05", "type": "lhs_crew", "dialogue_id": "d_l7_miao_truth", "sets_flag": "ch7_crew_miao" },
		2,
		1,
		90.0,
		false
	)
	register_npc_hotspot(
		"L7R-10",
		Vector2(895.0, 695.0),
		"npc_seven.png",
		"7",
		"与 7 交谈（右臂只读扇区）",
		{ "hotspot_id": "L7R-10", "type": "lhs_crew", "dialogue_id": "d_l7_seven", "sets_flag": "ch7_crew_seven" },
		2,
		1,
		90.0,
		false
	)
	register_marker_hotspot(
		"L7R-11",
		Vector2(710.0, 880.0),
		"npc",
		"林砚 · 重力测绘台",
		"与林砚核对 6% 宜居度与高重生理数据",
		{ "hotspot_id": "L7R-11", "type": "lhs_crew", "dialogue_id": "d_l7_linyan", "sets_flag": "ch7_crew_linyan" },
		95.0
	)
	register_npc_hotspot(
		"L7R-12",
		Vector2(1320.0, 815.0),
		"npc_418_sheet.png",
		"418",
		"与 418 交谈",
		{ "hotspot_id": "L7R-12", "type": "lhs_crew", "dialogue_id": "d_l7_418", "sets_flag": "ch7_crew_418" },
		4,
		4,
		95.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var manual_done: bool = p_state.is_flag_true("ch7_s2_manual")
	var cw_solved: bool = p_state.is_flag_true("ch7_counterweight_solved")
	var proto_done: bool = p_state.is_flag_true("ch7_s2_proto")
	var seg6_done: bool = p_state.is_flag_true("ch7_312_seg6")
	var boss_won: bool = p_state.is_battle_won("L7-BOSS")
	var ch7_done: bool = p_state.is_flag_true("ch7_lhs1140_complete")

	set_portal_state("L7R-00", true)
	sync_hotspot_state("L7R-01", true, not manual_done, true, "main")
	sync_hotspot_state("L7R-02", true, manual_done and not cw_solved, true, "main")
	sync_hotspot_state("L7R-03", cw_solved, cw_solved and not proto_done, cw_solved, "main")
	sync_hotspot_state("L7R-04", proto_done, proto_done and not seg6_done, proto_done and not seg6_done, "main")

	var show_boss: bool = seg6_done and not boss_won
	sync_hotspot_state("L7R-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("L7R-07", boss_won, boss_won and not ch7_done, boss_won, "main")

	sync_hotspot_state("L7R-05", proto_done, seg6_done and not p_state.is_flag_true("ch7_crew_miao"), seg6_done, "npc")
	sync_hotspot_state("L7R-10", seg6_done, seg6_done and not p_state.is_flag_true("ch7_crew_seven"), seg6_done, "npc")
	sync_hotspot_state("L7R-11", true, not p_state.is_flag_true("ch7_crew_linyan"), true, "npc")
	sync_hotspot_state("L7R-12", seg6_done, seg6_done and not p_state.is_flag_true("ch7_crew_418"), seg6_done, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(435.0, 675.0)
	if not p_state.is_flag_true("ch7_s2_manual"):
		return Vector2(435.0, 675.0)
	if not p_state.is_flag_true("ch7_counterweight_solved"):
		return Vector2(795.0, 575.0)
	if not p_state.is_flag_true("ch7_s2_proto"):
		return Vector2(1010.0, 535.0)
	if not p_state.is_flag_true("ch7_312_seg6"):
		return Vector2(1215.0, 605.0)
	if not p_state.is_battle_won("L7-BOSS"):
		return Vector2(1585.0, 700.0)
	return Vector2(1385.0, 615.0)
