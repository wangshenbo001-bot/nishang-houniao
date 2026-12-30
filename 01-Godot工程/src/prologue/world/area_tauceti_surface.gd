class_name AreaTaucetiSurface
extends PrologueAreaBase

## 第四章《碎环》· S2/S3/S4 Tau Ceti e 撞击平原与旧营地（tauceti_surface）
## 击穿穹顶残骸 → 林砚碎屑撞击层勘测 → 两层旧着陆架（初航队 vs 后期探索队）→
## 312 第 3 段录音终端（「名单不是地图，是交货单」）→ 旧营地补给残骸 →
## Boss 清道夫 C-1（两阶段，碎环合围）→ S4 导航结算台（宜居度 8% / 解锁 Teegarden b）。


func _configure_area_meta() -> void:
	area_id = "tauceti_surface"
	bg_path = "map/tauceti_surface/background.png"
	primary_light_pos = Vector2(1140.0, 520.0)
	primary_light_color = Color(0.88, 0.78, 0.62, 0.24)
	primary_light_radius = 650.0
	particle_mode = "dust"

	register_spawn("from_ring", Vector2(240.0, 865.0))
	register_spawn("start", Vector2(240.0, 865.0))


func _build_area_collisions() -> void:
	# 北侧撞击坑崖壁、两层旧着陆架远景、被洞穿的穹顶上半拱架与通讯控制台基座
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 445.0),
		Vector2(1680.0, 455.0), Vector2(1340.0, 465.0), Vector2(1080.0, 505.0),
		Vector2(760.0, 505.0), Vector2(655.0, 595.0), Vector2(540.0, 615.0),
		Vector2(455.0, 650.0), Vector2(360.0, 730.0), Vector2(210.0, 760.0),
		Vector2(110.0, 795.0), Vector2(0.0, 810.0),
	]))
	# 左侧降落区外缘
	add_wall_rect(Rect2(0.0, 810.0, 58.0, 270.0))
	# 右侧集装箱堆与碎石撞击脊
	add_wall_polygon(PackedVector2Array([
		Vector2(1745.0, 445.0), Vector2(1920.0, 445.0),
		Vector2(1920.0, 1080.0), Vector2(1540.0, 1080.0),
		Vector2(1630.0, 815.0), Vector2(1730.0, 675.0),
	]))
	# 底部边界
	add_wall_rect(Rect2(58.0, 1025.0, 1482.0, 55.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# C4S-00 返回轨道弹射站
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("C4S-00", "exit", "返回：轨道弹射站")
	add_actor("C4S-00", Vector2(120.0, 885.0), back_mark)
	add_portal("C4S-00", Vector2(120.0, 885.0), "tauceti_ring", "from_surface", "返回：轨道弹射站", "left", "", 52.0, 96.0, back_mark)

	# C4S-01 击穿穹顶残骸（穹顶开口正前方可行走地面）
	var dome: PrologueMapActor = PrologueMapActor.new()
	dome.setup_marker_only("C4S-01", "main", "击穿穹顶残骸")
	add_actor("C4S-01", Vector2(455.0, 685.0), dome)
	add_interactable("C4S-01", Vector2(455.0, 685.0), 100.0, "interact", "勘察被陨石洞穿的旧穹顶", { "hotspot_id": "C4S-01", "type": "tauceti_log", "dialogue_id": "d_c4_dome", "sets_flag": "ch4_s2_dome" }, dome)

	# C4S-02 林砚碎屑撞击层勘测点（康复期顾问通过观测链路解算）
	var survey: PrologueMapActor = PrologueMapActor.new()
	survey.setup_marker_only("C4S-02", "clue", "撞击层勘测点")
	add_actor("C4S-02", Vector2(685.0, 795.0), survey)
	add_interactable("C4S-02", Vector2(685.0, 795.0), 95.0, "interact", "连线林砚分析碎屑撞击层", { "hotspot_id": "C4S-02", "type": "tauceti_log", "dialogue_id": "d_c4_linyan_survey", "sets_flag": "ch4_s2_linyan" }, survey)

	# C4S-03 两层旧着陆架（初航队 vs 后期探索队）
	var layers: PrologueMapActor = PrologueMapActor.new()
	layers.setup_marker_only("C4S-03", "main", "两层旧着陆架")
	add_actor("C4S-03", Vector2(835.0, 565.0), layers)
	add_interactable("C4S-03", Vector2(835.0, 565.0), 100.0, "interact", "比对两层旧着陆架痕迹", { "hotspot_id": "C4S-03", "type": "tauceti_log", "dialogue_id": "d_c4_two_layers", "sets_flag": "ch4_s2_layers" }, layers)

	# C4S-04 312 第 3 段录音终端
	var term_312: PrologueMapActor = PrologueMapActor.new()
	term_312.setup_marker_only("C4S-04", "main", "旧营地导航终端")
	term_312.visible = false
	add_actor("C4S-04", Vector2(1160.0, 605.0), term_312)
	add_interactable("C4S-04", Vector2(1160.0, 605.0), 105.0, "interact", "读取终端（312 第 3 段）", { "hotspot_id": "C4S-04", "type": "tauceti_log", "dialogue_id": "d_c4_312_seg3", "sets_flag": "ch4_312_seg3" }, term_312)

	# C4S-05 旧营地补给残骸点（可选补给，若尚未获得则补发 debris_sling + 光铸点）
	var supply: PrologueMapActor = PrologueMapActor.new()
	supply.setup_marker_only("C4S-05", "clue", "旧营地补给残骸")
	add_actor("C4S-05", Vector2(960.0, 885.0), supply)
	add_interactable("C4S-05", Vector2(960.0, 885.0), 95.0, "interact", "搜检旧营地补给箱", { "hotspot_id": "C4S-05", "type": "tauceti_supply", "dialogue_id": "d_c4_supply" }, supply)

	# C4S-06 强制 Boss C4-BOSS：清道夫 C-1
	var boss_dais: PrologueMapActor = PrologueMapActor.new()
	boss_dais.setup_marker_only("C4S-06", "enemy", "清道夫 C-1")
	boss_dais.visible = false
	add_actor("C4S-06", Vector2(1585.0, 645.0), boss_dais)
	add_interactable("C4S-06", Vector2(1585.0, 645.0), 120.0, "proximity", "清道夫 C-1", { "hotspot_id": "C4S-06", "type": "tauceti_battle", "battle_id": "C4-BOSS", "dialogue_id": "d_c4_boss_pre" }, boss_dais)

	# C4S-07 S4 抉择台（宜居度 8% / 留下短结局或启程解锁 Teegarden b）
	var console_s4: PrologueMapActor = PrologueMapActor.new()
	console_s4.setup_marker_only("C4S-07", "main", "营地航线结算台")
	console_s4.visible = false
	add_actor("C4S-07", Vector2(1380.0, 615.0), console_s4)
	add_interactable("C4S-07", Vector2(1380.0, 615.0), 105.0, "interact", "航线结算台 · 离站抉择", { "hotspot_id": "C4S-07", "type": "tauceti_decide", "dialogue_id": "d_c4_s4_decide" }, console_s4)

	# 船员互动节点（7 破解时间戳 / 苗岚监督林砚复健 / 418 区分回收队频谱）
	var seven: PrologueMapActor = PrologueMapActor.new()
	seven.setup_npc_sheet("C4S-10", "npc_seven.png", 2, 1, 96, 128, 118, "npc", "7")
	add_actor("C4S-10", Vector2(560.0, 735.0), seven)
	add_interactable("C4S-10", Vector2(560.0, 735.0), 90.0, "interact", "与 7 交谈（时间戳破解）", { "hotspot_id": "C4S-10", "type": "tauceti_crew", "dialogue_id": "d_c4_seven", "sets_flag": "ch4_crew_seven" }, seven)

	var miao: PrologueMapActor = PrologueMapActor.new()
	miao.setup_npc_sheet("C4S-11", "npc_miao.png", 2, 1, 96, 128, 118, "npc", "苗岚")
	add_actor("C4S-11", Vector2(360.0, 780.0), miao)
	add_interactable("C4S-11", Vector2(360.0, 780.0), 90.0, "interact", "与苗岚交谈（林砚复健）", { "hotspot_id": "C4S-11", "type": "tauceti_crew", "dialogue_id": "d_c4_miao", "sets_flag": "ch4_crew_miao" }, miao)

	var n418: PrologueMapActor = PrologueMapActor.new()
	n418.setup_npc_sheet("C4S-12", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
	n418.visible = false
	add_actor("C4S-12", Vector2(1245.0, 835.0), n418)
	add_interactable("C4S-12", Vector2(1245.0, 835.0), 95.0, "interact", "与 418 交谈（频谱区分）", { "hotspot_id": "C4S-12", "type": "tauceti_crew", "dialogue_id": "d_c4_418", "sets_flag": "ch4_crew_418" }, n418)
	mount_hub_wild_portal("tau_ceti_e", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var dome_done: bool = p_state.is_flag_true("ch4_s2_dome")
	var survey_done: bool = p_state.is_flag_true("ch4_s2_linyan")
	var layers_done: bool = p_state.is_flag_true("ch4_s2_layers")
	var seg3_done: bool = p_state.is_flag_true("ch4_312_seg3")
	var supply_done: bool = p_state.is_flag_true("ch4_s2_supply")
	var boss_won: bool = p_state.is_battle_won("C4-BOSS")
	var ch4_done: bool = p_state.is_flag_true("ch4_tauceti_complete")

	set_portal_state("C4S-00", true)

	var a_dome: PrologueMapActor = get_actor("C4S-01")
	if a_dome != null:
		a_dome.set_marker_state(not dome_done, "main")
	set_interactable_active("C4S-01", true)

	var a_sur: PrologueMapActor = get_actor("C4S-02")
	if a_sur != null:
		a_sur.set_marker_state(dome_done and not survey_done, "clue")
	set_interactable_active("C4S-02", true)

	var a_lay: PrologueMapActor = get_actor("C4S-03")
	if a_lay != null:
		a_lay.set_marker_state(dome_done and not layers_done, "main")
	set_interactable_active("C4S-03", true)

	# 312 第 3 段终端：勘察过穹顶与两层旧着陆架后高亮显现
	var show_term: bool = dome_done and layers_done
	var a_term: PrologueMapActor = get_actor("C4S-04")
	if a_term != null:
		a_term.visible = show_term
		a_term.set_marker_state(show_term and not seg3_done, "main")
	set_interactable_active("C4S-04", show_term)

	var a_sup: PrologueMapActor = get_actor("C4S-05")
	if a_sup != null:
		a_sup.set_marker_state(not supply_done, "clue")
	set_interactable_active("C4S-05", not supply_done)

	# Boss 清道夫 C-1：听完 312 第 3 段录音后出现
	var show_boss: bool = seg3_done and not boss_won
	var a_boss: PrologueMapActor = get_actor("C4S-06")
	if a_boss != null:
		a_boss.visible = show_boss
		a_boss.set_marker_state(show_boss, "enemy")
	set_interactable_active("C4S-06", show_boss)

	# S4 结算台
	var a_s4: PrologueMapActor = get_actor("C4S-07")
	if a_s4 != null:
		a_s4.visible = boss_won
		a_s4.set_marker_state(boss_won and not ch4_done, "main")
	set_interactable_active("C4S-07", boss_won)

	for cs in [
		["C4S-10", layers_done, "ch4_crew_seven"],
		["C4S-11", true, "ch4_crew_miao"],
		["C4S-12", seg3_done, "ch4_crew_418"],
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
		return Vector2(455.0, 685.0)
	if not p_state.is_flag_true("ch4_s2_dome"):
		return Vector2(455.0, 685.0)
	if not p_state.is_flag_true("ch4_s2_layers"):
		return Vector2(835.0, 565.0)
	if not p_state.is_flag_true("ch4_312_seg3"):
		return Vector2(1160.0, 605.0)
	if not p_state.is_battle_won("C4-BOSS"):
		return Vector2(1585.0, 645.0)
	return Vector2(1380.0, 615.0)
