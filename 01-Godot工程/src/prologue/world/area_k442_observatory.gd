class_name AreaK442Observatory
extends PrologueAreaBase

## 第十一章《长庚》· S2/S3/S4 Kepler-442b 环形引力观测台与透镜大厅（k442_observatory）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：观测台三环校准志（零字面序列）→ 主谜题：引力透镜三环调焦台 →
## 初航队全员体检合影台（苗岚确认 12 人全员抵达第 11 站，零 CH12 献祭剧透）→
## 7 星表校验终端（发现第 12 颗旁被擦除的尾标）→ 312 第 10 段录音终端（全作首次合法提及「多了一口井」！）→
## 强制 Boss K11-BOSS 长庚台 K-11（奖励 long_gate）→ S4 抉择台（26% / 解锁 kepler_452b）。


func _configure_area_meta() -> void:
	area_id = "k442_observatory"
	bg_path = "map/k442_observatory/background.png"
	primary_light_pos = Vector2(1060.0, 480.0)
	primary_light_color = Color(0.76, 0.48, 0.98, 0.28)
	primary_light_radius = 680.0
	particle_mode = "dust"

	register_spawn("from_plateau", Vector2(465.0, 565.0))
	register_spawn("start", Vector2(465.0, 565.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧三座同心青铜引力透镜环基座与穹顶弧形窗墙（贴合透镜环护栏底沿与楼梯东护栏，释放圆台后方 >= 90px 环廊）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 455.0),
		Vector2(1745.0, 455.0), Vector2(1245.0, 420.0), Vector2(945.0, 425.0),
		Vector2(735.0, 585.0), Vector2(595.0, 525.0), Vector2(280.0, 525.0),
		Vector2(0.0, 545.0),
	]))
	# 中央全息投影圆台底座（贴合圆台内沿，玩家可绕行石阶四周且不踩上投影桌面）
	add_wall_polygon(PackedVector2Array([
		Vector2(1005.0, 560.0), Vector2(1055.0, 512.0), Vector2(1170.0, 512.0),
		Vector2(1222.0, 560.0), Vector2(1208.0, 618.0), Vector2(1135.0, 645.0),
		Vector2(1055.0, 642.0), Vector2(1005.0, 608.0),
	]))
	# 左下石阶与钢格栅楼梯西侧护栏（紧贴护栏底沿，避开支撑立柱与栏杆）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 545.0), Vector2(280.0, 585.0), Vector2(455.0, 610.0),
		Vector2(655.0, 785.0), Vector2(885.0, 795.0), Vector2(935.0, 865.0),
		Vector2(840.0, 1005.0), Vector2(840.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧观测台穹顶围墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1745.0, 455.0), Vector2(1920.0, 455.0),
		Vector2(1920.0, 1080.0), Vector2(1545.0, 1080.0),
		Vector2(1755.0, 915.0), Vector2(1785.0, 650.0),
	]))
	# 底部圆弧石钢护栏与左侧气闸封壁
	add_wall_rect(Rect2(840.0, 1005.0, 710.0, 75.0))
	add_wall_rect(Rect2(0.0, 520.0, 310.0, 75.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("K11O-00", "exit", "返回：长庚高原与观测台外垣")
	add_actor("K11O-00", Vector2(355.0, 555.0), back_mark)
	add_portal("K11O-00", Vector2(355.0, 555.0), "k442_plateau", "from_observatory", "返回：长庚高原与观测台外垣", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"K11O-01",
		Vector2(735.0, 745.0),
		"main",
		"观测台三环校准志",
		"与林砚读取三环引力透镜的偏焦校准志",
		{ "hotspot_id": "K11O-01", "type": "k442_log", "dialogue_id": "d_k11_lens_log", "sets_flag": "ch11_s2_lens_log" },
		100.0
	)
	register_marker_hotspot(
		"K11O-02",
		Vector2(875.0, 695.0),
		"main",
		"引力透镜三环调焦台",
		"配平内 / 中 / 外三环角位汇聚 K1V 暮光",
		{ "hotspot_id": "K11O-02", "type": "k442_lens_puzzle", "dialogue_id": "d_k11_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"K11O-03",
		Vector2(1035.0, 715.0),
		"main",
		"初航队全员体检合影台",
		"与苗岚核对初航队在第十一站的全员记录",
		{ "hotspot_id": "K11O-03", "type": "k442_photo_log", "dialogue_id": "d_k11_crew_photo" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K11O-04",
		Vector2(1195.0, 705.0),
		"main",
		"7 · 星表校验终端",
		"与 7 校验第十二颗旁被擦除的尾标扇区",
		{ "hotspot_id": "K11O-04", "type": "k442_seven_log", "dialogue_id": "d_k11_seven" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K11O-05",
		Vector2(1270.0, 600.0),
		"main",
		"312 第 10 段录音终端",
		"播放 312 留在长庚观测台的第十段旧录音",
		{ "hotspot_id": "K11O-05", "type": "k442_seg10", "dialogue_id": "d_k11_312_seg10" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K11O-06",
		Vector2(1600.0, 675.0),
		"enemy",
		"长庚台 K-11",
		"长庚台 K-11",
		{ "hotspot_id": "K11O-06", "type": "k442_battle", "battle_id": "K11-BOSS", "dialogue_id": "d_k11_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K11O-07",
		Vector2(1395.0, 615.0),
		"main",
		"长庚航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "K11O-07", "type": "k442_decide", "dialogue_id": "d_k11_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K11O-11",
		Vector2(1140.0, 865.0),
		"npc_miao.png",
		"苗岚 · 档案检视台",
		"与苗岚核对初航队全员档案",
		{ "hotspot_id": "K11O-11", "type": "k442_crew", "dialogue_id": "d_k11_crew_photo", "sets_flag": "ch11_crew_miao" },
		2,
		1,
		90.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch11_s2_lens_log")
	var lens_solved: bool = p_state.is_flag_true("ch11_lens_solved")
	var photo_done: bool = p_state.is_flag_true("ch11_s2_photo_log")
	var seven_done: bool = p_state.is_flag_true("ch11_s2_seven_log")
	var seg10_done: bool = p_state.is_flag_true("ch11_312_seg10")
	var boss_won: bool = p_state.is_battle_won("K11-BOSS")
	var ch11_done: bool = p_state.is_flag_true("ch11_kepler442_complete")

	set_portal_state("K11O-00", true)
	sync_hotspot_state("K11O-01", true, not log_done, true, "main")
	sync_hotspot_state("K11O-02", true, log_done and not lens_solved, true, "main")
	sync_hotspot_state("K11O-03", lens_solved, lens_solved and not photo_done, lens_solved, "main")
	sync_hotspot_state("K11O-04", photo_done, photo_done and not seven_done, photo_done, "main")
	sync_hotspot_state("K11O-05", seven_done, seven_done and not seg10_done, seven_done, "main")

	var show_boss: bool = seg10_done and not boss_won
	sync_hotspot_state("K11O-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("K11O-07", boss_won, boss_won and not ch11_done, boss_won, "main")

	sync_hotspot_state("K11O-11", lens_solved, false, lens_solved, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(735.0, 745.0)
	if not p_state.is_flag_true("ch11_s2_lens_log"):
		return Vector2(735.0, 745.0)
	if not p_state.is_flag_true("ch11_lens_solved"):
		return Vector2(875.0, 695.0)
	if not p_state.is_flag_true("ch11_s2_photo_log"):
		return Vector2(1035.0, 715.0)
	if not p_state.is_flag_true("ch11_s2_seven_log"):
		return Vector2(1195.0, 705.0)
	if not p_state.is_flag_true("ch11_312_seg10"):
		return Vector2(1270.0, 600.0)
	if not p_state.is_battle_won("K11-BOSS"):
		return Vector2(1600.0, 675.0)
	return Vector2(1395.0, 615.0)
