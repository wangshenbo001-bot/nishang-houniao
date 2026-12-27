class_name AreaProximaBase
extends PrologueAreaBase

## 第三章《永昼》· S2/S3/S4 旧基地 B-1 内部与地下医疗掩体（proxima_base）
## 晨昏镜谜题 → 地下医疗舱救出林砚 / E-04 → 耐辐射屏蔽接口解锁辐射 → 312 第 2 段录音 →
## Boss 旧基地 B-1（两阶段，昼夜翻转）→ S4 抉择台（宜居度 11% / 相位电池 EP 4→5 / 解锁 Tau Ceti e）。


func _configure_area_meta() -> void:
	area_id = "proxima_base"
	bg_path = "map/proxima_base/background.png"
	primary_light_pos = Vector2(1180.0, 580.0)
	primary_light_color = Color(0.54, 0.88, 0.62, 0.24)
	primary_light_radius = 640.0
	particle_mode = "dust"

	register_spawn("from_term", Vector2(208.0, 952.0))
	register_spawn("start", Vector2(208.0, 952.0))


func _build_area_collisions() -> void:
	# 北侧隔墙、晨昏镜通道管井、医疗舱北壁与圆形花瓣核心舱北弧壁（严格贴合栈桥与护栏内缘）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 545.0),
		Vector2(1790.0, 545.0), Vector2(1680.0, 495.0), Vector2(1380.0, 495.0),
		Vector2(1260.0, 540.0), Vector2(1260.0, 610.0), Vector2(685.0, 755.0),
		Vector2(575.0, 630.0), Vector2(575.0, 540.0), Vector2(240.0, 540.0),
		Vector2(240.0, 645.0), Vector2(355.0, 645.0), Vector2(465.0, 795.0),
		Vector2(380.0, 820.0), Vector2(55.0, 895.0), Vector2(0.0, 895.0),
	]))
	# 主栈桥左侧 CRT 控制台实心底座碰撞（与出生点 208,952 保留充足净距，前方通道净宽 ~70px）
	add_wall_polygon(PackedVector2Array([
		Vector2(292.0, 840.0), Vector2(392.0, 820.0),
		Vector2(402.0, 916.0), Vector2(314.0, 938.0),
	]))
	# 左侧门洞外缘
	add_wall_rect(Rect2(0.0, 895.0, 55.0, 185.0))
	# 主栈桥下方深井（右下格栅支桥以左，南侧护栏贴底缘以保证控制台前通道宽裕）
	add_wall_polygon(PackedVector2Array([
		Vector2(55.0, 1055.0), Vector2(260.0, 1022.0), Vector2(420.0, 982.0),
		Vector2(960.0, 825.0), Vector2(1170.0, 1050.0), Vector2(1170.0, 1080.0),
		Vector2(55.0, 1080.0),
	]))
	# 右下支桥以右至圆形花瓣核心台下方深井
	add_wall_polygon(PackedVector2Array([
		Vector2(1190.0, 760.0), Vector2(1480.0, 1050.0), Vector2(1920.0, 1050.0),
		Vector2(1920.0, 710.0), Vector2(1765.0, 735.0), Vector2(1450.0, 725.0),
		Vector2(1345.0, 695.0),
	]))
	# 右侧核心舱外弧壁
	add_wall_rect(Rect2(1790.0, 545.0, 130.0, 175.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# P3B-00 返回晨昏线外沿
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("P3B-00", "exit", "返回：晨昏线外沿")
	add_actor("P3B-00", Vector2(115.0, 950.0), back_mark)
	add_portal("P3B-00", Vector2(115.0, 950.0), "proxima_term", "from_base", "返回：晨昏线外沿", "left", "", 52.0, 96.0, back_mark)

	# P3B-01 旧医疗/测绘日志（晨昏镜线索提示，主栈桥 CRT 终端旁）
	var log_sign: PrologueMapActor = PrologueMapActor.new()
	log_sign.setup_marker_only("P3B-01", "clue", "旧测绘日志")
	add_actor("P3B-01", Vector2(420.0, 880.0), log_sign)
	add_interactable("P3B-01", Vector2(420.0, 880.0), 95.0, "interact", "读取旧测绘日志", { "hotspot_id": "P3B-01", "type": "proxima_log", "dialogue_id": "d_p3_mirror_clue", "sets_flag": "ch3_mirror_clue_read" }, log_sign)

	# P3B-02 主谜题：晨昏镜控制台（主钢栈桥正对三面晨昏反射镜）
	var mirror_st: PrologueMapActor = PrologueMapActor.new()
	mirror_st.setup_marker_only("P3B-02", "main", "晨昏镜控制台")
	add_actor("P3B-02", Vector2(920.0, 755.0), mirror_st)
	add_interactable("P3B-02", Vector2(920.0, 755.0), 105.0, "interact", "操作晨昏镜控制台", { "hotspot_id": "P3B-02", "type": "proxima_mirrors", "dialogue_id": "d_p3_mirrors_intro" }, mirror_st)

	# P3B-03 地下医疗隔离舱（冻结医疗室内低温舱前，救出林砚 / E-04）
	var cryo_pod: PrologueMapActor = PrologueMapActor.new()
	cryo_pod.setup_marker_only("P3B-03", "main", "地下医疗隔离舱")
	cryo_pod.visible = false
	add_actor("P3B-03", Vector2(415.0, 585.0), cryo_pod)
	add_interactable("P3B-03", Vector2(415.0, 585.0), 105.0, "interact", "开启地下医疗隔离舱（E-04）", { "hotspot_id": "P3B-03", "type": "proxima_linyan_rescue", "dialogue_id": "d_p3_linyan_rescue" }, cryo_pod)

	# P3B-04 312 第 2 段录音终端（医疗室右侧面板前）
	var term_312: PrologueMapActor = PrologueMapActor.new()
	term_312.setup_marker_only("P3B-04", "main", "医疗导航终端")
	term_312.visible = false
	add_actor("P3B-04", Vector2(505.0, 595.0), term_312)
	add_interactable("P3B-04", Vector2(505.0, 595.0), 100.0, "interact", "读取终端（312 第 2 段）", { "hotspot_id": "P3B-04", "type": "proxima_log", "dialogue_id": "d_p3_312_seg2", "sets_flag": "ch3_312_seg2" }, term_312)

	# P3B-05 耐辐射屏蔽模块（通往花瓣核心台的主栈桥东段）
	var rad_mod: PrologueMapActor = PrologueMapActor.new()
	rad_mod.setup_marker_only("P3B-05", "main", "耐辐射屏蔽模块")
	rad_mod.visible = false
	add_actor("P3B-05", Vector2(1140.0, 695.0), rad_mod)
	add_interactable("P3B-05", Vector2(1140.0, 695.0), 100.0, "interact", "接入耐辐射屏蔽模块", { "hotspot_id": "P3B-05", "type": "proxima_unlock_radiation", "dialogue_id": "d_p3_rad_module" }, rad_mod)

	# P3B-06 旧基地 B-1 核心台（强制 Boss P3-BOSS）
	var boss_dais: PrologueMapActor = PrologueMapActor.new()
	boss_dais.setup_marker_only("P3B-06", "enemy", "旧基地 B-1 核心")
	boss_dais.visible = false
	add_actor("P3B-06", Vector2(1580.0, 635.0), boss_dais)
	add_interactable("P3B-06", Vector2(1580.0, 635.0), 120.0, "proximity", "旧基地 B-1 核心", { "hotspot_id": "P3B-06", "type": "proxima_battle", "battle_id": "P3-BOSS", "dialogue_id": "d_p3_boss_pre" }, boss_dais)

	# P3B-07 S4 基地导航主控台（宜居度 11% / 留下或启程 / 发 phase_battery）
	var console_s4: PrologueMapActor = PrologueMapActor.new()
	console_s4.setup_marker_only("P3B-07", "main", "B-1 导航主控台")
	console_s4.visible = false
	add_actor("P3B-07", Vector2(1390.0, 610.0), console_s4)
	add_interactable("P3B-07", Vector2(1390.0, 610.0), 105.0, "interact", "导航主控台 · 离站结算", { "hotspot_id": "P3B-07", "type": "proxima_decide", "dialogue_id": "d_p3_s4_decide" }, console_s4)

	# 船员情感节点（老陈反应堆名单 / 苗岚隔离舱桥 / 418 观测支桥名字簿）
	var chen: PrologueMapActor = PrologueMapActor.new()
	chen.setup_npc_sheet("P3B-10", "npc_chen.png", 2, 1, 96, 128, 118, "npc", "老陈")
	chen.visible = false
	add_actor("P3B-10", Vector2(780.0, 795.0), chen)
	add_interactable("P3B-10", Vector2(780.0, 795.0), 95.0, "interact", "与老陈交谈（反应堆）", { "hotspot_id": "P3B-10", "type": "proxima_crew", "dialogue_id": "d_p3_chen", "sets_flag": "ch3_crew_chen" }, chen)

	var miao: PrologueMapActor = PrologueMapActor.new()
	miao.setup_npc_sheet("P3B-11", "npc_miao.png", 2, 1, 96, 128, 118, "npc", "苗岚")
	miao.visible = false
	add_actor("P3B-11", Vector2(535.0, 705.0), miao)
	add_interactable("P3B-11", Vector2(535.0, 705.0), 95.0, "interact", "与苗岚交谈（隔离舱）", { "hotspot_id": "P3B-11", "type": "proxima_crew", "dialogue_id": "d_p3_miao", "sets_flag": "ch3_crew_miao" }, miao)

	var n418: PrologueMapActor = PrologueMapActor.new()
	n418.setup_npc_sheet("P3B-12", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
	n418.visible = false
	add_actor("P3B-12", Vector2(1190.0, 885.0), n418)
	add_interactable("P3B-12", Vector2(1190.0, 885.0), 95.0, "interact", "与 418 交谈（名字簿）", { "hotspot_id": "P3B-12", "type": "proxima_crew", "dialogue_id": "d_p3_418_book", "sets_flag": "ch3_crew_418_book" }, n418)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var clue_read: bool = p_state.is_flag_true("ch3_mirror_clue_read")
	var mirrors_ok: bool = p_state.is_flag_true("ch3_mirrors_aligned")
	var linyan_ok: bool = p_state.is_flag_true("ch3_linyan_rescued")
	var seg2_ok: bool = p_state.is_flag_true("ch3_312_seg2")
	var rad_ok: bool = p_state.is_flag_true("ch3_radiation_unlocked")
	var boss_won: bool = p_state.is_battle_won("P3-BOSS")
	var ch3_done: bool = p_state.is_flag_true("ch3_proxima_complete")

	set_portal_state("P3B-00", true)

	var a_clue: PrologueMapActor = get_actor("P3B-01")
	if a_clue != null:
		a_clue.set_marker_state(not clue_read, "clue")
	set_interactable_active("P3B-01", true)

	var a_mir: PrologueMapActor = get_actor("P3B-02")
	if a_mir != null:
		a_mir.set_marker_state(not mirrors_ok, "main")
	set_interactable_active("P3B-02", true)

	# 晨昏镜对齐供电后开放地下医疗隔离舱与 312 终端
	var a_cryo: PrologueMapActor = get_actor("P3B-03")
	if a_cryo != null:
		a_cryo.visible = mirrors_ok
		a_cryo.set_marker_state(mirrors_ok and not linyan_ok, "main")
	set_interactable_active("P3B-03", mirrors_ok)

	var a_term: PrologueMapActor = get_actor("P3B-04")
	if a_term != null:
		a_term.visible = mirrors_ok
		a_term.set_marker_state(linyan_ok and not seg2_ok, "main")
	set_interactable_active("P3B-04", mirrors_ok)

	var a_rad: PrologueMapActor = get_actor("P3B-05")
	if a_rad != null:
		a_rad.visible = mirrors_ok
		a_rad.set_marker_state(seg2_ok and not rad_ok, "main")
	set_interactable_active("P3B-05", mirrors_ok and not rad_ok)

	# Boss B-1：解锁辐射后出现
	var show_boss: bool = rad_ok and not boss_won
	var a_boss: PrologueMapActor = get_actor("P3B-06")
	if a_boss != null:
		a_boss.visible = show_boss
		a_boss.set_marker_state(show_boss, "enemy")
	set_interactable_active("P3B-06", show_boss)

	# S4 结算台
	var a_s4: PrologueMapActor = get_actor("P3B-07")
	if a_s4 != null:
		a_s4.visible = boss_won
		a_s4.set_marker_state(boss_won and not ch3_done, "main")
	set_interactable_active("P3B-07", boss_won)

	for cs in [
		["P3B-10", mirrors_ok, "ch3_crew_chen"],
		["P3B-11", linyan_ok, "ch3_crew_miao"],
		["P3B-12", linyan_ok and seg2_ok, "ch3_crew_418_book"],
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
		return Vector2(420.0, 880.0)
	if not p_state.is_flag_true("ch3_mirrors_aligned"):
		return Vector2(920.0, 755.0)
	if not p_state.is_flag_true("ch3_linyan_rescued"):
		return Vector2(415.0, 585.0)
	if not p_state.is_flag_true("ch3_312_seg2"):
		return Vector2(505.0, 595.0)
	if not p_state.is_flag_true("ch3_radiation_unlocked"):
		return Vector2(1140.0, 695.0)
	if not p_state.is_battle_won("P3-BOSS"):
		return Vector2(1580.0, 635.0)
	return Vector2(1390.0, 610.0)
