class_name AreaK186Station
extends PrologueAreaBase

## 第十章《寒岸》· S2/S3/S4 Kepler-186f 旧热力站与地热泉回路室（k186_station）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：旧工人防冻记录（四阀耦合约束，零字面序列）→ 主谜题：热泉四阀回路控制台（重启供暖 + 老陈炉壁刻字高光）→
## 7 号冷备份铁柜终端（发现第十三颗文件头哈希被手工覆零）→ 312 第 9 段录音终端（零 CH11+ 井剧透）→
## 强制 Boss K10-BOSS 寒岸守炉者（奖励 frostburn）→ S4 抉择台（22% / 解锁 kepler_442b）。


func _configure_area_meta() -> void:
	area_id = "k186_station"
	bg_path = "map/k186_station/background.png"
	primary_light_pos = Vector2(1060.0, 480.0)
	primary_light_color = Color(0.98, 0.52, 0.24, 0.28)
	primary_light_radius = 680.0
	particle_mode = "mist"

	register_spawn("from_coast", Vector2(405.0, 615.0))
	register_spawn("start", Vector2(405.0, 615.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧四组铸铁阀门、中央冷备份台座与红热主炉基座（严格贴合台座底沿与楼梯东护栏）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 480.0),
		Vector2(1745.0, 480.0), Vector2(1265.0, 480.0), Vector2(1215.0, 595.0),
		Vector2(1055.0, 635.0), Vector2(955.0, 718.0), Vector2(885.0, 718.0),
		Vector2(775.0, 685.0), Vector2(725.0, 615.0), Vector2(575.0, 555.0),
		Vector2(265.0, 555.0), Vector2(0.0, 585.0),
	]))
	# 左下防寒双闸与主楼梯西侧护栏（紧贴内侧护栏底座，零跨栏杆）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 585.0), Vector2(235.0, 615.0), Vector2(355.0, 665.0),
		Vector2(435.0, 650.0), Vector2(645.0, 815.0), Vector2(710.0, 815.0),
		Vector2(895.0, 845.0), Vector2(960.0, 965.0), Vector2(1060.0, 1015.0),
		Vector2(1060.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧锅炉室围墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1745.0, 480.0), Vector2(1920.0, 480.0),
		Vector2(1920.0, 1080.0), Vector2(1555.0, 1080.0),
		Vector2(1755.0, 920.0), Vector2(1785.0, 655.0),
	]))
	# 底部钢甲板护栏与左侧气闸封壁
	add_wall_rect(Rect2(1060.0, 1015.0, 500.0, 65.0))
	add_wall_rect(Rect2(0.0, 550.0, 245.0, 75.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("K10S-00", "exit", "返回：寒岸冰原与黑海")
	add_actor("K10S-00", Vector2(295.0, 595.0), back_mark)
	add_portal("K10S-00", Vector2(295.0, 595.0), "k186_coast", "from_station", "返回：寒岸冰原与黑海", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"K10S-01",
		Vector2(760.0, 775.0),
		"main",
		"旧工人防冻记录",
		"让 7 读取旧热力站的防冻调阀日志",
		{ "hotspot_id": "K10S-01", "type": "k186_log", "dialogue_id": "d_k10_worker_log", "sets_flag": "ch10_s2_worker_log" },
		100.0
	)
	register_marker_hotspot(
		"K10S-02",
		Vector2(895.0, 765.0),
		"main",
		"热泉四阀回路控制台",
		"调平 H/C/R/E 四组铸铁阀重启全站供暖",
		{ "hotspot_id": "K10S-02", "type": "k186_thermal_puzzle", "dialogue_id": "d_k10_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"K10S-03",
		Vector2(1075.0, 685.0),
		"main",
		"冷备份铁柜终端",
		"与 7 和林砚破译解冻后的冷备份星表哈希",
		{ "hotspot_id": "K10S-03", "type": "k186_hash_cabinet", "dialogue_id": "d_k10_hash_log" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K10S-04",
		Vector2(1245.0, 610.0),
		"main",
		"312 第 9 段录音终端",
		"播放 312 留在热力站的第九段旧录音",
		{ "hotspot_id": "K10S-04", "type": "k186_seg9", "dialogue_id": "d_k10_312_seg9" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K10S-06",
		Vector2(1595.0, 685.0),
		"enemy",
		"寒岸守炉者",
		"寒岸守炉者",
		{ "hotspot_id": "K10S-06", "type": "k186_battle", "battle_id": "K10-BOSS", "dialogue_id": "d_k10_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K10S-07",
		Vector2(1385.0, 615.0),
		"main",
		"寒岸航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "K10S-07", "type": "k186_decide", "dialogue_id": "d_k10_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K10S-05",
		Vector2(1275.0, 885.0),
		"npc_chen.png",
		"老陈 · 旧地热炉前",
		"与老陈查看炉壁刻字「炉火不断，就还有人」",
		{ "hotspot_id": "K10S-05", "type": "k186_crew", "dialogue_id": "d_k10_puzzle_done", "sets_flag": "ch10_crew_chen_furnace" },
		2,
		1,
		90.0,
		false
	)
	register_npc_hotspot(
		"K10S-11",
		Vector2(1065.0, 875.0),
		"npc_miao.png",
		"苗岚 · 恒温监护台",
		"与苗岚核对低温耗能曲线与抗失温滤芯",
		{ "hotspot_id": "K10S-11", "type": "k186_crew", "dialogue_id": "d_k10_landing", "sets_flag": "ch10_crew_miao" },
		2,
		1,
		90.0,
		true
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch10_s2_worker_log")
	var loop_solved: bool = p_state.is_flag_true("ch10_thermal_loop_solved")
	var hash_done: bool = p_state.is_flag_true("ch10_s2_hash_log")
	var seg9_done: bool = p_state.is_flag_true("ch10_312_seg9")
	var boss_won: bool = p_state.is_battle_won("K10-BOSS")
	var ch10_done: bool = p_state.is_flag_true("ch10_kepler186_complete")

	set_portal_state("K10S-00", true)
	sync_hotspot_state("K10S-01", true, not log_done, true, "main")
	sync_hotspot_state("K10S-02", true, log_done and not loop_solved, true, "main")
	sync_hotspot_state("K10S-03", loop_solved, loop_solved and not hash_done, loop_solved, "main")
	sync_hotspot_state("K10S-04", hash_done, hash_done and not seg9_done, hash_done, "main")

	var show_boss: bool = seg9_done and not boss_won
	sync_hotspot_state("K10S-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("K10S-07", boss_won, boss_won and not ch10_done, boss_won, "main")

	sync_hotspot_state("K10S-05", loop_solved, false, loop_solved, "npc")
	sync_hotspot_state("K10S-11", true, not p_state.is_flag_true("ch10_crew_miao"), true, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(760.0, 775.0)
	if not p_state.is_flag_true("ch10_s2_worker_log"):
		return Vector2(760.0, 775.0)
	if not p_state.is_flag_true("ch10_thermal_loop_solved"):
		return Vector2(895.0, 765.0)
	if not p_state.is_flag_true("ch10_s2_hash_log"):
		return Vector2(1075.0, 685.0)
	if not p_state.is_flag_true("ch10_312_seg9"):
		return Vector2(1245.0, 610.0)
	if not p_state.is_battle_won("K10-BOSS"):
		return Vector2(1595.0, 685.0)
	return Vector2(1385.0, 615.0)
