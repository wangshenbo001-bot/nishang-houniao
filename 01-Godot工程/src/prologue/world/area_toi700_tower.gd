class_name AreaToi700Tower
extends PrologueAreaBase

## 第八章《长夜》· S2/S3/S4 TOI-700 d 风带发电站与旧控制室（toi700_tower）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：涡轮维护志（三段叶片攻角物理约束，零字面序列）→ 主谜题：风带叶片三段攻角调平 →
## 冷存导航主柜（重启后显出 12 星表 + 被抹零的第 13 槽位）→ 312 第 7 段录音终端（首次合法揭示「第十三颗被删掉了」）→
## 苗岚 / 林砚 / 418 船员节点 → 强制 Boss N8-BOSS 夜航守卫 N-1 → S4 航线结算台（宜居度 20% / 解锁 k2_18b）。


func _configure_area_meta() -> void:
	area_id = "toi700_tower"
	bg_path = "map/toi700_tower/background.png"
	primary_light_pos = Vector2(1140.0, 490.0)
	primary_light_color = Color(0.84, 0.46, 0.94, 0.24)
	primary_light_radius = 660.0
	particle_mode = "pink_crystal_spores"

	register_spawn("from_night", Vector2(390.0, 690.0))
	register_spawn("start", Vector2(390.0, 690.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧结霜涡轮机架、冷存导航主柜实体与全景冰窗背墙（楼梯拐角内缩 15-18px 远离护栏，开放左气闸入口→双阶梯→主控钢甲板）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 470.0),
		Vector2(1680.0, 475.0), Vector2(1235.0, 475.0), Vector2(1210.0, 645.0),
		Vector2(870.0, 665.0), Vector2(735.0, 650.0), Vector2(605.0, 608.0),
		Vector2(476.0, 572.0), Vector2(230.0, 572.0), Vector2(0.0, 612.0),
	]))
	# 阶梯中隔护栏立柱实体（防止脚部贴靠或穿透楼梯转角护栏，上下口均保留宽阔通行通道）
	add_wall_polygon(PackedVector2Array([
		Vector2(442.0, 662.0), Vector2(464.0, 650.0),
		Vector2(692.0, 862.0), Vector2(672.0, 876.0),
	]))
	# 左下护栏下方低坑（内缩 15px 脱离金属护栏，防止脚部重叠护栏与管井）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 612.0), Vector2(230.0, 612.0), Vector2(325.0, 715.0),
		Vector2(675.0, 1020.0), Vector2(675.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧与右下交战甲板挡墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1775.0, 470.0), Vector2(1920.0, 470.0),
		Vector2(1920.0, 1080.0), Vector2(1540.0, 1080.0),
		Vector2(1765.0, 915.0), Vector2(1795.0, 645.0),
	]))
	# 底部铆接钢甲板护栏
	add_wall_rect(Rect2(660.0, 1020.0, 880.0, 60.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("N8R-00", "exit", "返回：永夜冰海")
	add_actor("N8R-00", Vector2(300.0, 615.0), back_mark)
	add_portal("N8R-00", Vector2(300.0, 615.0), "toi700_night", "from_tower", "返回：永夜冰海", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"N8R-01",
		Vector2(470.0, 755.0),
		"main",
		"涡轮维护志",
		"读取老陈与林砚核对的涡轮维护志",
		{ "hotspot_id": "N8R-01", "type": "toi700_log", "dialogue_id": "d_n8_blade_log", "sets_flag": "ch8_s2_blade_log" },
		100.0
	)
	register_marker_hotspot(
		"N8R-02",
		Vector2(825.0, 725.0),
		"main",
		"风带叶片调角台",
		"调节三组涡轮叶片攻角恢复风电",
		{ "hotspot_id": "N8R-02", "type": "toi700_blade_puzzle", "dialogue_id": "d_n8_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"N8R-03",
		Vector2(1065.0, 690.0),
		"main",
		"冷存导航主柜",
		"读取冷存导航台与被抹零的第 13 槽位",
		{ "hotspot_id": "N8R-03", "type": "toi700_nav_cabinet", "dialogue_id": "d_n8_nav_cabinet" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"N8R-04",
		Vector2(1235.0, 620.0),
		"main",
		"312 第 7 段录音终端",
		"播放 312 留在第八站的旧录音",
		{ "hotspot_id": "N8R-04", "type": "toi700_log", "dialogue_id": "d_n8_312_seg7", "sets_flag": "ch8_312_seg7" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"N8R-06",
		Vector2(1595.0, 665.0),
		"enemy",
		"夜航守卫 N-1",
		"夜航守卫 N-1",
		{ "hotspot_id": "N8R-06", "type": "toi700_battle", "battle_id": "N8-BOSS", "dialogue_id": "d_n8_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"N8R-07",
		Vector2(1385.0, 615.0),
		"main",
		"风塔航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "N8R-07", "type": "toi700_decide", "dialogue_id": "d_n8_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"N8R-05",
		Vector2(550.0, 835.0),
		"npc_miao.png",
		"苗岚",
		"与苗岚交谈（极夜节律与深海减压剂）",
		{ "hotspot_id": "N8R-05", "type": "toi700_crew", "dialogue_id": "d_n8_miao", "sets_flag": "ch8_crew_miao" },
		2,
		1,
		90.0,
		true
	)
	register_marker_hotspot(
		"N8R-11",
		Vector2(830.0, 855.0),
		"npc",
		"林砚 · 环流统计台",
		"与林砚核对前八站致命短板统计",
		{ "hotspot_id": "N8R-11", "type": "toi700_crew", "dialogue_id": "d_n8_linyan", "sets_flag": "ch8_crew_linyan" },
		95.0,
		"interact",
		false
	)
	register_npc_hotspot(
		"N8R-12",
		Vector2(1320.0, 815.0),
		"npc_418_sheet.png",
		"418",
		"与 418 交谈（名字簿空白页）",
		{ "hotspot_id": "N8R-12", "type": "toi700_crew", "dialogue_id": "d_n8_418", "sets_flag": "ch8_crew_418" },
		4,
		4,
		95.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch8_s2_blade_log")
	var blades_solved: bool = p_state.is_flag_true("ch8_blades_solved")
	var nav_done: bool = p_state.is_flag_true("ch8_s2_nav_cabinet")
	var seg7_done: bool = p_state.is_flag_true("ch8_312_seg7")
	var boss_won: bool = p_state.is_battle_won("N8-BOSS")
	var ch8_done: bool = p_state.is_flag_true("ch8_toi700_complete")

	set_portal_state("N8R-00", true)
	sync_hotspot_state("N8R-01", true, not log_done, true, "main")
	sync_hotspot_state("N8R-02", true, log_done and not blades_solved, true, "main")
	sync_hotspot_state("N8R-03", blades_solved, blades_solved and not nav_done, blades_solved, "main")
	sync_hotspot_state("N8R-04", nav_done, nav_done and not seg7_done, nav_done, "main")

	var show_boss: bool = seg7_done and not boss_won
	sync_hotspot_state("N8R-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("N8R-07", boss_won, boss_won and not ch8_done, boss_won, "main")

	sync_hotspot_state("N8R-05", true, not p_state.is_flag_true("ch8_crew_miao"), true, "npc")
	sync_hotspot_state("N8R-11", seg7_done, seg7_done and not p_state.is_flag_true("ch8_crew_linyan"), seg7_done, "npc")
	sync_hotspot_state("N8R-12", seg7_done, seg7_done and not p_state.is_flag_true("ch8_crew_418"), seg7_done, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(470.0, 755.0)
	if not p_state.is_flag_true("ch8_s2_blade_log"):
		return Vector2(470.0, 755.0)
	if not p_state.is_flag_true("ch8_blades_solved"):
		return Vector2(825.0, 725.0)
	if not p_state.is_flag_true("ch8_s2_nav_cabinet"):
		return Vector2(1065.0, 690.0)
	if not p_state.is_flag_true("ch8_312_seg7"):
		return Vector2(1235.0, 620.0)
	if not p_state.is_battle_won("N8-BOSS"):
		return Vector2(1595.0, 665.0)
	return Vector2(1385.0, 615.0)
