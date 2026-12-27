class_name AreaTeegardenStation
extends PrologueAreaBase

## 第五章《灼缘》· S2/S3/S4 蒂加登星 b 旧热力站 T-1 与冷却塔（teegarden_station）
## 旧操作手册终端（4-2-1）→ 主谜题：热交换回路控制台 → 控制室冷却管网（领聚光镜 solar_mirror）→
## 312 第 4 段录音终端（「同一张单子上的下一行」）→ 苗岚 417 热耐受复核 / 7 底层指令 / 林砚地质结论 / 418 捡灯 →
## Boss 灼缘热站 T-1（两阶段：蓄热升温 / 强制排热）→ S4 抉择台（宜居度 14% / 解锁 CH06 TRAPPIST-1e）。


func _configure_area_meta() -> void:
	area_id = "teegarden_station"
	bg_path = "map/teegarden_station/background.png"
	primary_light_pos = Vector2(1140.0, 510.0)
	primary_light_color = Color(1.0, 0.54, 0.24, 0.26)
	primary_light_radius = 650.0
	particle_mode = "steam"

	register_spawn("from_hot", Vector2(255.0, 885.0))
	register_spawn("start", Vector2(255.0, 885.0))


func _build_area_collisions() -> void:
	# 北侧气闸墙、烤蓝换热管与三联手轮底座、控制室凹间护栏及八角主炉台背墙
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 470.0),
		Vector2(1710.0, 470.0), Vector2(1560.0, 460.0), Vector2(1340.0, 465.0),
		Vector2(1220.0, 515.0), Vector2(1120.0, 465.0), Vector2(940.0, 470.0),
		Vector2(650.0, 610.0), Vector2(515.0, 665.0), Vector2(420.0, 615.0),
		Vector2(180.0, 735.0), Vector2(0.0, 760.0),
	]))
	# 左侧热力站气闸外墙
	add_wall_rect(Rect2(0.0, 760.0, 65.0, 320.0))
	# 中央熔岩地热沟槽与栈桥下管井（严格阻断落入熔岩槽，保留上方楼梯通往八角主炉台）
	add_wall_polygon(PackedVector2Array([
		Vector2(695.0, 795.0), Vector2(910.0, 675.0), Vector2(1055.0, 575.0),
		Vector2(1125.0, 635.0), Vector2(1135.0, 815.0), Vector2(1250.0, 915.0),
		Vector2(1290.0, 1035.0), Vector2(960.0, 1035.0),
	]))
	# 右侧与右下炉膛隔热护壁
	add_wall_polygon(PackedVector2Array([
		Vector2(1780.0, 470.0), Vector2(1920.0, 470.0),
		Vector2(1920.0, 1080.0), Vector2(1520.0, 1080.0),
		Vector2(1765.0, 915.0), Vector2(1800.0, 640.0),
	]))
	# 底部钢格栅护栏
	add_wall_rect(Rect2(65.0, 1030.0, 1455.0, 50.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# T5S-00 返回热边荒原
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("T5S-00", "exit", "返回：热边荒原")
	add_actor("T5S-00", Vector2(120.0, 900.0), back_mark)
	add_portal("T5S-00", Vector2(120.0, 900.0), "teegarden_hot", "from_station", "返回：热边荒原", "left", "", 52.0, 96.0, back_mark)

	# T5S-01 旧操作手册终端（气闸墙控制台前格栅栈桥，给出解法 4-2-1）
	var manual: PrologueMapActor = PrologueMapActor.new()
	manual.setup_marker_only("T5S-01", "main", "旧操作手册终端")
	add_actor("T5S-01", Vector2(425.0, 725.0), manual)
	add_interactable("T5S-01", Vector2(425.0, 725.0), 100.0, "interact", "读取热站旧操作手册", { "hotspot_id": "T5S-01", "type": "teegarden_log", "dialogue_id": "d_t5_manual", "sets_flag": "ch5_s2_manual" }, manual)

	# T5S-02 主谜题：热交换回路控制台（正对三联冷却手轮的格栅栈桥）
	var heat_puz: PrologueMapActor = PrologueMapActor.new()
	heat_puz.setup_marker_only("T5S-02", "main", "热交换回路控制台")
	add_actor("T5S-02", Vector2(785.0, 595.0), heat_puz)
	add_interactable("T5S-02", Vector2(785.0, 595.0), 105.0, "interact", "操作热交换回路三联阀", { "hotspot_id": "T5S-02", "type": "teegarden_heat_puzzle", "dialogue_id": "d_t5_puzzle_intro" }, heat_puz)

	# T5S-03 控制室冷却管网（楼梯上方控制室前平台，解开热交换后开放，领聚光镜 solar_mirror）
	var cooling: PrologueMapActor = PrologueMapActor.new()
	cooling.setup_marker_only("T5S-03", "main", "控制室冷却管网")
	cooling.visible = false
	add_actor("T5S-03", Vector2(995.0, 525.0), cooling)
	add_interactable("T5S-03", Vector2(995.0, 525.0), 100.0, "interact", "检查冷却管网与聚光镜模块", { "hotspot_id": "T5S-03", "type": "teegarden_cooling_reward", "dialogue_id": "d_t5_cooling_room" }, cooling)

	# T5S-04 312 第 4 段录音终端（楼梯下八角主炉台入口）
	var term_312: PrologueMapActor = PrologueMapActor.new()
	term_312.setup_marker_only("T5S-04", "main", "热站主控记录仪")
	term_312.visible = false
	add_actor("T5S-04", Vector2(1215.0, 610.0), term_312)
	add_interactable("T5S-04", Vector2(1215.0, 610.0), 105.0, "interact", "读取终端（312 第 4 段）", { "hotspot_id": "T5S-04", "type": "teegarden_log", "dialogue_id": "d_t5_312_seg4", "sets_flag": "ch5_312_seg4" }, term_312)

	# T5S-06 强制 Boss T5-BOSS：灼缘热站 T-1（八角防爆钢主炉台中央偏东）
	var boss_dais: PrologueMapActor = PrologueMapActor.new()
	boss_dais.setup_marker_only("T5S-06", "enemy", "灼缘热站 T-1")
	boss_dais.visible = false
	add_actor("T5S-06", Vector2(1595.0, 665.0), boss_dais)
	add_interactable("T5S-06", Vector2(1595.0, 665.0), 120.0, "proximity", "灼缘热站 T-1", { "hotspot_id": "T5S-06", "type": "teegarden_battle", "battle_id": "T5-BOSS", "dialogue_id": "d_t5_boss_pre" }, boss_dais)

	# T5S-07 S4 抉择台（八角主炉台西侧，宜居度 14% / 留下短结局或启程解锁 CH06 TRAPPIST-1e）
	var console_s4: PrologueMapActor = PrologueMapActor.new()
	console_s4.setup_marker_only("T5S-07", "main", "热站航线结算台")
	console_s4.visible = false
	add_actor("T5S-07", Vector2(1385.0, 615.0), console_s4)
	add_interactable("T5S-07", Vector2(1385.0, 615.0), 105.0, "interact", "航线结算台 · 离站抉择", { "hotspot_id": "T5S-07", "type": "teegarden_decide", "dialogue_id": "d_t5_s4_decide" }, console_s4)

	# 船员互动节点：苗岚 / 7 / 林砚 / 418
	var miao: PrologueMapActor = PrologueMapActor.new()
	miao.setup_npc_sheet("T5S-05", "npc_miao.png", 2, 1, 96, 128, 118, "npc", "苗岚")
	add_actor("T5S-05", Vector2(365.0, 825.0), miao)
	add_interactable("T5S-05", Vector2(365.0, 825.0), 90.0, "interact", "与苗岚交谈（热耐受复核）", { "hotspot_id": "T5S-05", "type": "teegarden_crew", "dialogue_id": "d_t5_miao", "sets_flag": "ch5_crew_miao" }, miao)

	var seven: PrologueMapActor = PrologueMapActor.new()
	seven.setup_npc_sheet("T5S-10", "npc_seven.png", 2, 1, 96, 128, 118, "npc", "7")
	add_actor("T5S-10", Vector2(615.0, 745.0), seven)
	add_interactable("T5S-10", Vector2(615.0, 745.0), 90.0, "interact", "与 7 交谈（底层返航授权记录）", { "hotspot_id": "T5S-10", "type": "teegarden_crew", "dialogue_id": "d_t5_seven", "sets_flag": "ch5_crew_seven" }, seven)

	var linyan_mark: PrologueMapActor = PrologueMapActor.new()
	linyan_mark.setup_marker_only("T5S-11", "npc", "林砚 · 地质测温台")
	add_actor("T5S-11", Vector2(695.0, 935.0), linyan_mark)
	add_interactable("T5S-11", Vector2(695.0, 935.0), 95.0, "interact", "与林砚核对 14% 宜居度地质数据", { "hotspot_id": "T5S-11", "type": "teegarden_crew", "dialogue_id": "d_t5_linyan", "sets_flag": "ch5_crew_linyan" }, linyan_mark)

	var n418: PrologueMapActor = PrologueMapActor.new()
	n418.setup_npc_sheet("T5S-12", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
	n418.visible = false
	add_actor("T5S-12", Vector2(1320.0, 815.0), n418)
	add_interactable("T5S-12", Vector2(1320.0, 815.0), 95.0, "interact", "与 418 交谈（捡灯）", { "hotspot_id": "T5S-12", "type": "teegarden_crew", "dialogue_id": "d_t5_418", "sets_flag": "ch5_crew_418" }, n418)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var manual_done: bool = p_state.is_flag_true("ch5_s2_manual")
	var heat_solved: bool = p_state.is_flag_true("ch5_heat_loop_solved")
	var cool_done: bool = p_state.is_flag_true("ch5_s2_cooling_claimed")
	var seg4_done: bool = p_state.is_flag_true("ch5_312_seg4")
	var boss_won: bool = p_state.is_battle_won("T5-BOSS")
	var ch5_done: bool = p_state.is_flag_true("ch5_teegarden_complete")

	set_portal_state("T5S-00", true)

	var a_man: PrologueMapActor = get_actor("T5S-01")
	if a_man != null:
		a_man.set_marker_state(not manual_done, "main")
	set_interactable_active("T5S-01", true)

	var a_puz: PrologueMapActor = get_actor("T5S-02")
	if a_puz != null:
		a_puz.set_marker_state(manual_done and not heat_solved, "main")
	set_interactable_active("T5S-02", true)

	# 控制室冷却管网：解开热交换回路后开启
	var a_cool: PrologueMapActor = get_actor("T5S-03")
	if a_cool != null:
		a_cool.visible = heat_solved
		a_cool.set_marker_state(heat_solved and not cool_done, "main")
	set_interactable_active("T5S-03", heat_solved)

	# 312 第 4 段录音终端：解开热交换回路后进入控制室可见
	var a_term: PrologueMapActor = get_actor("T5S-04")
	if a_term != null:
		a_term.visible = heat_solved
		a_term.set_marker_state(heat_solved and cool_done and not seg4_done, "main")
	set_interactable_active("T5S-04", heat_solved)

	# Boss 灼缘热站 T-1：听完 312 第 4 段录音后现身
	var show_boss: bool = seg4_done and not boss_won
	var a_boss: PrologueMapActor = get_actor("T5S-06")
	if a_boss != null:
		a_boss.visible = show_boss
		a_boss.set_marker_state(show_boss, "enemy")
	set_interactable_active("T5S-06", show_boss)

	# S4 结算台
	var a_s4: PrologueMapActor = get_actor("T5S-07")
	if a_s4 != null:
		a_s4.visible = boss_won
		a_s4.set_marker_state(boss_won and not ch5_done, "main")
	set_interactable_active("T5S-07", boss_won)

	for cs in [
		["T5S-05", true, "ch5_crew_miao"],
		["T5S-10", heat_solved, "ch5_crew_seven"],
		["T5S-11", true, "ch5_crew_linyan"],
		["T5S-12", seg4_done, "ch5_crew_418"],
	]:
		var cid: String = str(cs[0])
		var vis: bool = bool(cs[1])
		var done: bool = p_state.is_flag_true(str(cs[2]))
		var ca: PrologueMapActor = get_actor(cid)
		if ca != null:
			ca.visible = vis
			ca.set_marker_state(vis and not done, "npc")
		set_interactable_active(cid, vis)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(425.0, 725.0)
	if not p_state.is_flag_true("ch5_s2_manual"):
		return Vector2(425.0, 725.0)
	if not p_state.is_flag_true("ch5_heat_loop_solved"):
		return Vector2(785.0, 595.0)
	if not p_state.is_flag_true("ch5_s2_cooling_claimed"):
		return Vector2(995.0, 525.0)
	if not p_state.is_flag_true("ch5_312_seg4"):
		return Vector2(1215.0, 610.0)
	if not p_state.is_battle_won("T5-BOSS"):
		return Vector2(1595.0, 665.0)
	return Vector2(1385.0, 615.0)
