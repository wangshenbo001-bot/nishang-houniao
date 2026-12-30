extends SceneTree

## 第二章《熔压》· 金星 无头综合回归测试
## 覆盖：数据/星图/禁用词/剧透红线、两区域场景与门洞距离、三阀配平数学解与重置、
## 312 第 1 段录音/E-04/7 名船员、气压解锁与奖励牌、Boss A-1 二阶段与压碎护盾、
## venus_arrival 动态漫与 49 条语音台账、venus_ambient 与气压 SFX、S4 留下/启程、
## 7 个 CARD_ROGUE_PROLOGUE_STAGE 预设、存档持久化与 new_game 重置。

const TEST_SAVE_PATH: String = "user://test_prologue_venus_save.json"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
	_cleanup_save()
	ArtRegistry.clear_cache()
	PrologueTheme.clear_cache()
	UnitToken.clear_shared_mesh()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func assert_true(cond: bool, label: String) -> void:
	assert_eq(cond, true, label)


func _cleanup_save() -> void:
	for p: String in [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _collect_strings(v: Variant, out: Array[String]) -> void:
	var t: int = typeof(v)
	if t == TYPE_STRING:
		out.append(str(v))
	elif t == TYPE_ARRAY:
		for item: Variant in (v as Array):
			_collect_strings(item, out)
	elif t == TYPE_DICTIONARY:
		var d: Dictionary = v as Dictionary
		for k_var: Variant in d.keys():
			_collect_strings(d[k_var], out)


func _drain_dialogue(main_node: PrologueMain, max_steps: int = 80) -> void:
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			break
		main_node.dialogue_box.advance_or_skip()
		await process_frame


func _click_choice(main_node: PrologueMain, idx: int, max_steps: int = 60) -> bool:
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			return false
		if main_node.dialogue_box._choices_box.visible and main_node.dialogue_box._choices_box.get_child_count() > idx:
			var btn: Button = main_node.dialogue_box._choices_box.get_child(idx) as Button
			if btn != null:
				btn.pressed.emit()
			await process_frame
			return true
		main_node.dialogue_box.advance_or_skip()
		await process_frame
	return false


func _find_portal(area: PrologueAreaBase, pid: String) -> Dictionary:
	for p: Dictionary in area.portals:
		if str(p.get("id", "")) == pid:
			return p
	return {}


func _set_v2_boss_ready(st: PrologueStateManager) -> void:
	st.new_game(399001)
	st.set_flag("prologue_complete", true)
	st.set_flag("mars_chapter_started", true)
	st.set_flag("m2_em_unlocked", true)
	st.set_flag("m5_complete", true)
	st.set_flag("chapter1_done", true)
	st.set_flag("ch2_venus_started", true)
	st.set_flag("ch2_v1_intro_shown", true)
	st.set_flag("ch2_v1_door_open", true)
	st.set_flag("ch2_v2_intro_shown", true)
	st.solve_venus_valves({ "A": 3, "B": 1, "C": 2 })
	st.set_flag("ch2_312_seg1", true)
	st.set_flag("ch2_v2_logs", true)
	st.record_battle_result("V1-01", "victory")
	st.claim_ch2_pressure_unlock()


func _run_all() -> void:
	await process_frame
	_cleanup_save()

	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "core data loads")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "prologue data loads (%s)" % str(pd_res.get("errors", [])))
	var pd: PrologueData = pd_res.get("data") as PrologueData
	if gd == null or pd == null:
		return

	# ------------------------------------------------------------------
	# 1. 核心数据、敌人、遭遇、星图与禁词红线
	# ------------------------------------------------------------------
	assert_eq(gd.venus_encounters.size(), 4, "4 venus encounters")
	for enc_id: String in ["v1_valve_pair", "v1_furnace", "v1_recyclers", "v2_boss_a1"]:
		assert_true(gd.has_encounter(enc_id), "venus encounter accessible: %s" % enc_id)
	for eid: String in ["venus_pressure_valve", "venus_furnace_unit", "venus_recycler", "boss_a1"]:
		var ed: Dictionary = gd.enemies.get(eid, {}) as Dictionary
		assert_true(not ed.is_empty(), "venus enemy exists: %s" % eid)
		assert_eq(bool(ed.get("is_mechanical", false)), true, "venus enemy %s is_mechanical" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and ResourceLoader.exists(upath), "real venus unit png exists: %s" % upath)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(utex != null and utex.resource_path == upath, "ArtRegistry loads real unit texture (no fallback): %s" % eid)
		var umeta: Dictionary = ArtRegistry.get_unit_meta("enemy", eid)
		assert_eq(str(umeta.get("file", "")), "%s.png" % eid, "unit_layout.json has real entry for %s" % eid)
		assert_true(int(umeta.get("width", 0)) > 100 and int(umeta.get("height", 0)) > 100, "unit_layout.json dimensions valid for %s" % eid)
	var bg_path_v: String = "res://assets/art/backgrounds/bg_venus_anchor_2d.png"
	assert_true(FileAccess.file_exists(bg_path_v) and ResourceLoader.exists(bg_path_v), "real venus battle bg exists")
	var bg_tex_v: Texture2D = ArtRegistry.get_backdrop_for_encounter(gd, "v2_boss_a1", bg_path_v)
	assert_true(bg_tex_v != null and bg_tex_v.resource_path == bg_path_v, "ArtRegistry loads real venus battle bg (no fallback)")
	# 8 张金星气压卡牌真实卡图（ZERO CARD_ART_ALIASES 回退）
	for cid: String in ["pressure_bullet", "gale_wall", "compressed_chamber", "high_pressure_tank", "vacuum_cavity", "pressure_valve", "sonic_cannon", "asphyxia_field"]:
		assert_true(not ArtRegistry.CARD_ART_ALIASES.has(cid), "no CARD_ART_ALIASES fallback for %s" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and ResourceLoader.exists(cpath), "real venus card art exists: %s" % cpath)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path == cpath, "ArtRegistry loads real card art: %s" % cid)
	# 3 枚新元素徽章真实图标
	for elem_id: String in ["pressure", "radiation", "biochemical"]:
		var ipath: String = "res://assets/icons/elem_%s.png" % elem_id
		assert_true(FileAccess.file_exists(ipath) and ResourceLoader.exists(ipath), "real element icon exists: %s" % ipath)
		var itex: Texture2D = ArtRegistry.get_element_icon(elem_id)
		assert_true(itex != null and itex.resource_path == ipath, "ArtRegistry loads real element icon: %s" % elem_id)
	# 6 格金星抵达动态漫真实分镜图
	for pi: int in range(1, 7):
		var ppath: String = "res://assets/prologue/comic/venus_arrival/panel_%02d.png" % pi
		assert_true(FileAccess.file_exists(ppath) and ResourceLoader.exists(ppath), "real venus comic panel exists: %s" % ppath)
		var ptex: Texture2D = ResourceLoader.load(ppath) as Texture2D
		assert_true(ptex != null and ptex.get_width() >= 1280 and ptex.get_height() >= 720, "real venus comic panel loads: %s" % ppath)

	var bi_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/battle_intro.json")) as Dictionary
	var bi_battles: Dictionary = bi_doc.get("battles", {}) as Dictionary
	for bid: String in ["V1-01", "V1-O1", "V1-O2", "V2-BOSS"]:
		assert_true(not pd.get_battle(bid).is_empty(), "battle exists: %s" % bid)
		assert_true(bi_battles.has(bid), "battle_intro exists: %s" % bid)
	assert_eq((pd.get_battle("V1-01").get("reward_cards", []) as Array), ["vacuum_cavity"], "V1-01 rewards vacuum_cavity")
	assert_eq((pd.get_battle("V1-O1").get("reward_cards", []) as Array), ["pressure_valve"], "V1-O1 rewards pressure_valve")
	assert_eq((pd.get_battle("V2-BOSS").get("reward_cards", []) as Array), ["sonic_cannon", "asphyxia_field"], "V2-BOSS rewards sonic_cannon + asphyxia_field")

	var sw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var venus_w: Dictionary = {}
	var prox_w: Dictionary = {}
	for w_raw: Variant in (sw.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "venus":
			venus_w = w
		elif str(w.get("id", "")) == "proxima_b":
			prox_w = w
	assert_true(not venus_w.is_empty(), "star_worlds has venus")
	assert_eq((venus_w.get("landing_sites", []) as Array).size(), 2, "venus has 2 landing sites")
	assert_true(not prox_w.is_empty(), "star_worlds has proxima_b")
	assert_eq(str(prox_w.get("unlocked_by", "")), "ch2_venus_complete", "proxima_b unlocked_by ch2_venus_complete")

	# 禁词、剧透词、木卫二/海卫一、硬编码姓名、旧年龄全面扫描
	var ch2_strings: Array[String] = []
	for did: String in pd.dialogue_order:
		if did.begins_with("d_v") or did == "tut_pressure_5":
			_collect_strings(pd.get_dialogue(did), ch2_strings)
	for aid: String in ["venus_cloud", "venus_anchor"]:
		_collect_strings(pd.get_area(aid), ch2_strings)
	for bid2: String in ["V1-01", "V1-O1", "V1-O2", "V2-BOSS"]:
		_collect_strings(pd.get_battle(bid2), ch2_strings)
		_collect_strings(bi_battles.get(bid2, {}), ch2_strings)
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/comics/venus_arrival.json")) as Dictionary
	_collect_strings(comic_doc, ch2_strings)
	_collect_strings(venus_w, ch2_strings)
	_collect_strings(prox_w, ch2_strings)
	assert_true(ch2_strings.size() > 80, "collected CH02 strings for spoiler scan")
	var banned: Array[String] = [
		"先遣队", "第一批", "哈尔登", "沃斯", "名单受害者", "外星人", "外星文明", "圈养",
		"牧者", "外方", "保留地",
		"第13颗", "第 13 颗", "井主", "交易", "换体", "木卫二", "海卫一",
		"江渡", "苏未晞", "顾晚", "26岁", "26 岁", "二十六",
	]
	for term: String in banned:
		var found: String = ""
		for s: String in ch2_strings:
			if s.contains(term):
				found = s
				break
		assert_eq(found, "", "CH02 text forbids '%s'" % term)

	# 312 第 1 段录音逐字核对 + E-04 非剧透工牌 + 7 名船员台词齐全
	var seg1_found: bool = false
	for n_raw: Variant in (pd.get_dialogue("d_v2_control").get("nodes", []) as Array):
		if str((n_raw as Dictionary).get("text", "")).contains("名单上写着十二个名字。没人告诉我们，这十二个名字，是换十二个名字。"):
			seg1_found = true
	assert_true(seg1_found, "312 1st voice segment matches canon verbatim")
	var e04_found: bool = false
	for n_raw: Variant in (pd.get_dialogue("d_v2_logs").get("nodes", []) as Array):
		if str((n_raw as Dictionary).get("text", "")).contains("E-04 / 林砚"):
			e04_found = true
	assert_true(e04_found, "E-04 / 林砚 non-spoiler tag present")
	for crew_did: String in ["d_v1_fuel", "d_v1_toma_confession", "d_v1_ines", "d_v1_miao", "d_v1_seven", "d_v2_chen_tag", "d_v2_name_book", "d_v2_seven_names", "d_v4_leave"]:
		assert_true(not pd.get_dialogue(crew_did).is_empty(), "crew dialogue exists: %s" % crew_did)
	var toma_blob: String = JSON.stringify(pd.get_dialogue("d_v1_toma_confession"))
	assert_true(toma_blob.contains("上过油"), "Toma half-confession line present")

	# ------------------------------------------------------------------
	# 2. 两张金星区域场景、回退纹理、碰撞墙与门洞安全距离
	# ------------------------------------------------------------------
	var s_cloud: PackedScene = load("res://src/prologue/scenes/areas/venus_cloud.tscn") as PackedScene
	var a_cloud: PrologueAreaBase = s_cloud.instantiate() as PrologueAreaBase
	root.add_child(a_cloud)
	await process_frame
	assert_eq(a_cloud.area_id, "venus_cloud", "venus_cloud area_id")
	var cloud_bg_path: String = "res://assets/prologue/map/venus_cloud/background.png"
	assert_true(FileAccess.file_exists(cloud_bg_path) and ResourceLoader.exists(cloud_bg_path), "real venus_cloud map bg exists")
	assert_true(a_cloud.bg_sprite != null and a_cloud.bg_sprite.texture != null and a_cloud.bg_sprite.texture.resource_path == cloud_bg_path, "venus_cloud uses real background texture (no fallback)")
	assert_eq(a_cloud.bg_sprite.modulate, Color.WHITE, "venus_cloud uses real texture with neutral modulate")
	assert_true(a_cloud.wall_body.get_child_count() >= 3, "venus_cloud has collision walls")
	var spawn_from_anchor: Vector2 = a_cloud.get_spawn_position("from_anchor")
	var p_v16: Dictionary = _find_portal(a_cloud, "V1-16")
	assert_true(not p_v16.is_empty(), "venus_cloud has exit portal V1-16")
	assert_true(spawn_from_anchor.distance_to(p_v16.get("pos", Vector2.ZERO)) >= 95.0, "venus_cloud from_anchor spawn >= 95px from V1-16")
	for hid: String in ["V1-01", "V1-02", "V1-03", "V1-04", "V1-05", "V1-06", "V1-07", "V1-08", "V1-09", "V1-10", "V1-11", "V1-12", "V1-13"]:
		assert_true(a_cloud.get_actor(hid) != null, "venus_cloud actor exists: %s" % hid)
	a_cloud.queue_free()
	await process_frame

	var s_anchor: PackedScene = load("res://src/prologue/scenes/areas/venus_anchor.tscn") as PackedScene
	var a_anchor: PrologueAreaBase = s_anchor.instantiate() as PrologueAreaBase
	root.add_child(a_anchor)
	await process_frame
	assert_eq(a_anchor.area_id, "venus_anchor", "venus_anchor area_id")
	var anchor_bg_path: String = "res://assets/prologue/map/venus_anchor/background.png"
	assert_true(FileAccess.file_exists(anchor_bg_path) and ResourceLoader.exists(anchor_bg_path), "real venus_anchor map bg exists")
	assert_true(a_anchor.bg_sprite != null and a_anchor.bg_sprite.texture != null and a_anchor.bg_sprite.texture.resource_path == anchor_bg_path, "venus_anchor uses real background texture (no fallback)")
	assert_eq(a_anchor.bg_sprite.modulate, Color.WHITE, "venus_anchor uses real texture with neutral modulate")
	assert_true(a_anchor.wall_body.get_child_count() >= 3, "venus_anchor has collision walls")
	var spawn_from_cloud: Vector2 = a_anchor.get_spawn_position("from_cloud")
	var p_v20: Dictionary = _find_portal(a_anchor, "V2-00")
	assert_true(not p_v20.is_empty(), "venus_anchor has return portal V2-00")
	assert_true(spawn_from_cloud.distance_to(p_v20.get("pos", Vector2.ZERO)) >= 95.0, "venus_anchor from_cloud spawn >= 95px from V2-00")
	for hid2: String in ["V2-01", "V2-02", "V2-03", "V2-04", "V2-05", "V2-06", "V2-07", "V2-10", "V2-11", "V2-12"]:
		assert_true(a_anchor.get_actor(hid2) != null, "venus_anchor actor exists: %s" % hid2)
	a_anchor.queue_free()
	await process_frame

	# ------------------------------------------------------------------
	# 3. 三阀配平谜题：唯一解数学校验 + 错按喷汽复位 + 正确解锁
	# ------------------------------------------------------------------
	var ps: PrologueStateManager = PrologueStateManager.new()
	ps.set_prologue_data(pd)
	ps.set_save_path_for_test(TEST_SAVE_PATH)
	ps.new_game(399001)
	assert_eq(PrologueStateManager.compute_venus_valve_gauges(0, 3, 0), [22, 69, 67], "start valves (0,3,0) -> [22,69,67]")
	assert_eq(PrologueStateManager.compute_venus_valve_gauges(0, 0, 0), [46, 33, 46], "all-zero (0,0,0) -> [46,33,46]")
	assert_eq(PrologueStateManager.compute_venus_valve_gauges(3, 1, 2), [50, 50, 50], "deduced (3,1,2) -> [50,50,50]")
	var bal_states: int = 0
	for va: int in range(4):
		for vb: int in range(4):
			for vc: int in range(4):
				var gs: Array[int] = PrologueStateManager.compute_venus_valve_gauges(va, vb, vc)
				if gs[0] >= 48 and gs[0] <= 52 and gs[1] >= 48 and gs[1] <= 52 and gs[2] >= 48 and gs[2] <= 52:
					bal_states += 1
	assert_eq(bal_states, 1, "unique balanced valve state in 50 +/- 2 across all 64 combos")

	var vp: VenusValvePuzzleUI = VenusValvePuzzleUI.new()
	root.add_child(vp)
	await process_frame
	var hiss_cnt: Array[int] = [0]
	var solved_cnt: Array[int] = [0]
	vp.steam_hiss_sfx.connect(func() -> void: hiss_cnt[0] += 1)
	vp.puzzle_solved.connect(func(_r: Dictionary) -> void: solved_cnt[0] += 1)
	vp.open_puzzle(ps)
	var bad_res: Dictionary = vp.confirm_vent()
	assert_eq(bool(bad_res.get("ok", true)), false, "wrong confirm rejected")
	assert_eq(hiss_cnt[0], 1, "wrong confirm emits steam_hiss_sfx")
	assert_true(vp.visible, "puzzle remains open without softlock after wrong confirm")
	vp.set_valve("A", 3)
	vp.set_valve("B", 1)
	vp.set_valve("C", 2)
	var ok_res: Dictionary = vp.confirm_vent()
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced sequence (3,1,2) succeeds")
	assert_eq(solved_cnt[0], 1, "puzzle_solved emitted once")
	assert_true(ps.is_flag_true("ch2_valves_balanced"), "ch2_valves_balanced flag set")
	assert_true(bool(ps.puzzles_solved.get("venus_valves", false)), "puzzles_solved.venus_valves set")
	vp.queue_free()
	await process_frame

	# ------------------------------------------------------------------
	# 4. 气压解锁幂等、桥接 gating、Boss A-1 二阶段与压碎护盾、bank_fallback=false
	# ------------------------------------------------------------------
	var deck_before: int = ps.deck_entries.size()
	var u1: Dictionary = ps.claim_ch2_pressure_unlock()
	assert_true(bool(u1.get("claimed", false)), "first claim_ch2_pressure_unlock claims cards")
	assert_true(ps.is_flag_true("ch2_pressure_unlocked"), "ch2_pressure_unlocked set")
	assert_eq(ps.deck_entries.size(), deck_before + 4, "4 core pressure cards added")
	var u2: Dictionary = ps.claim_ch2_pressure_unlock()
	assert_eq(bool(u2.get("claimed", true)), false, "second claim_ch2_pressure_unlock idempotent")
	assert_eq(ps.deck_entries.size(), deck_before + 4, "idempotent claim does not duplicate cards")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var ps_locked: PrologueStateManager = PrologueStateManager.new()
	ps_locked.set_prologue_data(pd)
	ps_locked.new_game(399002)
	var req_locked: Dictionary = bridge.build_battle_request("V1-01", ps_locked, pd)
	var ul_locked: Array = (req_locked.get("battle_opts", {}) as Dictionary).get("unlocked_elements", []) as Array
	assert_true(not ul_locked.has("pressure"), "pressure locked in bridge before ch2_pressure_unlocked")
	var req_open: Dictionary = bridge.build_battle_request("V2-BOSS", ps, pd)
	var ul_open: Array = (req_open.get("battle_opts", {}) as Dictionary).get("unlocked_elements", []) as Array
	assert_true(ul_open.has("pressure"), "pressure unlocked in bridge after ch2_pressure_unlocked")
	var eng_boss: BattleEngine = bridge.create_headless_engine("V2-BOSS", ps, pd, gd)
	assert_true(eng_boss != null, "V2-BOSS headless engine created")
	if eng_boss != null:
		assert_eq(eng_boss.state.current_weather_id, "high_pressure", "V2-BOSS starts in fixed high_pressure weather")
		var boss: Dictionary = eng_boss.state.enemies[0] as Dictionary
		assert_eq(int(boss.get("hp", 0)), 22000, "boss_a1 HP 22000")
		assert_eq(int(boss.get("shield", 0)), 4000, "boss_a1 shield 4000")
		assert_true(eng_boss.state.enemy_is_mechanical(boss), "boss_a1 is_mechanical")
		# Trigger P2 (<=50% HP) via real phase transition check
		boss["hp"] = 10000
		eng_boss._check_enemy_phase_transition(boss)
		assert_eq(int(boss.get("phase", 1)), 2, "boss_a1 transitions to phase 2 at <=50% HP")
		var p2_acts: Array = eng_boss.state.get_enemy_actions(boss)
		assert_eq(str((p2_acts[0] as Dictionary).get("name", "")), "蒸汽冲击", "boss_a1 P2 turn 1 is 蒸汽冲击")
		assert_eq(bool((p2_acts[0] as Dictionary).get("ignore_shield", false)), true, "蒸汽冲击 ignores shield")
		eng_boss.state.player_shield = 1000
		eng_boss._settle_end_of_turn()
		assert_eq(eng_boss.state.player_shield, 750, "boss_a1 P2 crushes 25% player shield (1000 -> 750)")
	ps_locked.free()
	bridge.free()

	# dialogue_box_ui bank_fallback=false skips NPC bank fallback
	var dbox: PrologueDialogueBox = PrologueDialogueBox.new()
	root.add_child(dbox)
	await process_frame
	assert_true(dbox._voice_for_node("老陈", "chen", true) != null, "bank_fallback=true resolves bank voice for 老陈")
	assert_eq(dbox._voice_for_node("老陈", "chen", false), null, "bank_fallback=false skips bank voice")
	dbox.queue_free()
	await process_frame

	# ------------------------------------------------------------------
	# 5. venus_arrival 动态漫（6 幕 8 句 + 回退图）与 49 条语音台账校验
	# ------------------------------------------------------------------
	assert_eq((comic_doc.get("scenes", []) as Array).size(), 6, "venus_arrival has 6 scenes")
	assert_eq(str(comic_doc.get("bm", "")), "res://assets/audio/bgm/main_bgm.ogg", "venus_arrival uses main_bgm.ogg")
	var comic_lines: int = 0
	for sc_raw: Variant in (comic_doc.get("scenes", []) as Array):
		comic_lines += ((sc_raw as Dictionary).get("lines", []) as Array).size()
	assert_eq(comic_lines, 8, "venus_arrival has 8 lines")

	var cp: PrologueComicPlayer = PrologueComicPlayer.new()
	root.add_child(cp)
	await process_frame
	var cp_done: Array[bool] = [false]
	cp.finished.connect(func() -> void: cp_done[0] = true)
	cp.play_data("res://data/prologue/comics/venus_arrival.json")
	assert_true(cp.is_playing(), "venus_arrival started playing")
	for _i: int in range(30):
		if cp_done[0]:
			break
		cp.skip_current()
		await process_frame
	assert_true(cp_done[0], "venus_arrival plays cleanly to finished with fallback bg")
	cp.queue_free()
	await process_frame

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch2_voices: Array[Dictionary] = []
	for sec: String in ["dialogues", "comics", "battle", "banks"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) == "ch02_venus":
				ch2_voices.append(e)
	assert_eq(ch2_voices.size(), 49, "voice_manifest has 49 CH02 entries")
	var exclusive_ids: Array[String] = [
		"voc_548ttgz4v6pd", "voc_rw3gy8k6ea72", "voc_dbcqe5r7ua5a",
		"voc_mvhtw9vnmsz8", "voc_fknycf4tmgsc", "voc_gfnujayzu94r",
		"voc_vbgpgayg9rmb", "voc_dmygncacknrm", "voc_37rfhedn863n",
		"voc_z62npu3sytxz",
	]
	var expected_speaker_voice: Dictionary = {
		"417": "voc_548ttgz4v6pd",
		"418": "voc_rw3gy8k6ea72",
		"旁白": "voc_dbcqe5r7ua5a",
		"系统": "voc_dbcqe5r7ua5a",
		"旧锚 A-1": "voc_dbcqe5r7ua5a",
		"老陈": "voc_mvhtw9vnmsz8",
		"托马": "voc_fknycf4tmgsc",
		"伊内斯": "voc_gfnujayzu94r",
		"苗岚": "voc_vbgpgayg9rmb",
		"7": "voc_dmygncacknrm",
		"312（旧录音）": "voc_37rfhedn863n",
	}
	var minor_npcs: Array[String] = ["回收机兵（通讯）"]
	var breeze_genuine: int = 0
	var fallback_left: int = 0
	for ve: Dictionary in ch2_voices:
		var vp_path: String = str(ve.get("path", ""))
		assert_true(FileAccess.file_exists(vp_path), "voice mp3 exists: %s" % vp_path)
		var vf: FileAccess = FileAccess.open(vp_path, FileAccess.READ)
		var flen: int = vf.get_length() if vf != null else 0
		if vf != null:
			vf.close()
		assert_true(flen > 1024, "voice mp3 > 1KB: %s (%d)" % [ve.get("id", ""), flen])
		assert_true(float(ve.get("duration_s", 0.0)) > 0.3, "voice duration_s > 0.3: %s" % ve.get("id", ""))
		var prov: String = str(ve.get("provider", ""))
		var vid: String = str(ve.get("breeze_voice_id", ""))
		var spk: String = str(ve.get("speaker", ""))
		if prov == "breeze":
			assert_true(vid != "", "breeze_voice_id recorded on %s" % ve.get("id", ""))
			breeze_genuine += 1
		elif prov.find("fallback") != -1:
			fallback_left += 1
		if expected_speaker_voice.has(spk):
			assert_eq(vid, str(expected_speaker_voice[spk]), "exclusive voice id for %s (%s)" % [spk, ve.get("id", "")])
		if minor_npcs.has(spk):
			assert_true(not exclusive_ids.has(vid), "no exclusive voice leaked to minor NPC %s" % spk)
	assert_eq(breeze_genuine, 49, "all 49 CH02 lines use genuine BreezeBlue provider")
	assert_eq(fallback_left, 0, "zero fallback entries remaining in CH02")

	# ------------------------------------------------------------------
	# 6. venus_ambient.ogg 与气压 SFX
	# ------------------------------------------------------------------
	var pa: PrologueAudio = PrologueAudio.new()
	root.add_child(pa)
	await process_frame
	var info: Dictionary = pa.get_bgm_track_info()
	var tr: Dictionary = (info.get("tracks", {}) as Dictionary).get("venus_ambient", {}) as Dictionary
	assert_true(bool(tr.get("loaded", false)), "venus_ambient loaded in PrologueAudio")
	assert_eq(bool(tr.get("loop", false)), true, "venus_ambient loops")
	var vlen: float = float(tr.get("length_sec", 0.0))
	assert_true(vlen >= 24.0 and vlen <= 28.0, "venus_ambient length in [24, 28]s (got %.2f)" % vlen)
	pa.set_area_ambience("venus_cloud")
	assert_eq(pa.current_bgm_track, "venus_ambient", "venus_cloud plays venus_ambient")
	pa.set_area_ambience("venus_anchor")
	assert_eq(pa.current_bgm_track, "venus_ambient", "venus_anchor plays venus_ambient")
	pa.set_battle_ducked(true)
	assert_eq(pa.current_bgm_track, "main_bgm", "battle uses main_bgm")
	pa.set_battle_ducked(false)
	assert_eq(pa.current_bgm_track, "venus_ambient", "battle exit restores venus_ambient")
	pa.set_star_map_active(true)
	assert_eq(pa.current_bgm_track, "main_bgm", "star_map uses main_bgm")
	pa.set_star_map_active(false)
	assert_eq(pa.current_bgm_track, "venus_ambient", "star_map exit restores venus_ambient")
	pa.set_ending_music()
	assert_eq(pa.current_bgm_track, "main_bgm", "ending uses main_bgm")
	for sk: String in ["pressure_hiss", "pressure_thump", "sonic_shock"]:
		assert_true(pa._sfx_streams.has(sk), "PrologueAudio has SFX: %s" % sk)
	pa.queue_free()
	await process_frame

	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sk2: String in ["shift_pressure", "pressure_hiss", "pressure_thump", "sonic_shock"]:
		assert_true(sfx._streams.has(sk2), "SfxSynth has SFX: %s" % sk2)
	sfx.queue_free()
	await process_frame

	# ------------------------------------------------------------------
	# 7. 主场景：S4 留下（非阻塞） / 启程（解锁 proxima_b）、7 个预设、存读档与重置
	# ------------------------------------------------------------------
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var main_packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = main_packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	_set_v2_boss_ready(main_node.p_state)
	main_node._enter_gameplay_area("venus_anchor", "from_cloud")
	await process_frame
	# V1-O2 战后自动触发托马半坦白（这里用直接回调模拟）
	main_node._on_battle_finished("V1-O2", "victory", null)
	await process_frame
	assert_eq(main_node.dialogue_box._dialogue_id, "d_v1_toma_confession", "V1-O2 victory opens d_v1_toma_confession")
	await _drain_dialogue(main_node)

	# 模拟击败 Boss A-1
	main_node.p_state.record_battle_result("V2-BOSS", "victory")
	main_node._refresh_area_and_hud()

	# S4 留下：非阻塞，仍可再点主控台选启程
	main_node._handle_hotspot("V2-07", { "type": "venus_decide", "dialogue_id": "d_v4_decide" })
	await process_frame
	assert_true(await _click_choice(main_node, 0), "S4 stay choice clickable")
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("ch2_stay_seen"), "S4 stay sets ch2_stay_seen")
	assert_eq(main_node.p_state.is_flag_true("ch2_venus_complete"), false, "S4 stay does not end chapter")
	assert_eq(main_node.chapter_end_overlay.visible, false, "S4 stay is non-blocking")

	# S4 启程：完成第二章、解锁 proxima_b、v3.0 无缝播比邻星开场动态漫直达 proxima_term
	main_node._handle_hotspot("V2-07", { "type": "venus_decide", "dialogue_id": "d_v4_decide" })
	await process_frame
	assert_true(await _click_choice(main_node, 1), "S4 leave choice clickable")
	await _drain_dialogue(main_node)
	var guard_v: int = 0
	while (main_node.comic_player.is_playing() or main_node._seamless_chapter_transitioning) and guard_v < 180:
		main_node.comic_player._process(0.05)
		await process_frame
		guard_v += 1
	await process_frame
	assert_true(main_node.p_state.is_flag_true("ch2_venus_complete"), "S4 leave sets ch2_venus_complete")
	assert_eq(main_node.chapter_end_overlay.visible, false, "v3.0 seamless transition skips intermediate Chapter 2 end overlay")
	assert_true(main_node.last_transition_comic_path.contains("proxima_arrival"), "CH02 departure plays Proxima arrival dynamic comic")
	assert_eq(main_node.p_state.current_area, "proxima_term", "CH02 departure lands directly in proxima_term")
	await _drain_dialogue(main_node)

	main_node._on_star_map_requested()
	await process_frame
	var pm: Dictionary = main_node.star_map._world_by_id("proxima_b")
	assert_true(main_node.star_map._world_unlocked(pm), "proxima_b unlocked in star map after ch2_venus_complete")
	# P1-4: Star Map dynamic unlocked worlds + Chinese eyebrow
	assert_true(main_node.star_map._status_lbl.text.contains("地球") and main_node.star_map._status_lbl.text.contains("火星") and main_node.star_map._status_lbl.text.contains("金星") and main_node.star_map._status_lbl.text.contains("比邻星 b"), "star map lists all 4 unlocked worlds dynamically")
	var sm_blob: String = ""
	for ch_sm: Node in main_node.star_map._info_panel.find_children("*", "Label", true, false):
		sm_blob += (ch_sm as Label).text + " | "
	assert_true(sm_blob.contains("逆熵 · 星域航线总图"), "star map uses Chinese eyebrow")
	assert_true(not sm_blob.contains("NIGHT CITY // ORBITAL CHARTS"), "star map removed English eyebrow")
	main_node.star_map.close_map()
	await process_frame

	# 存读档持久化与 new_game 重置
	assert_eq(main_node.p_state.save_game(), OK, "CH02 state saves cleanly")
	var loaded_ps: PrologueStateManager = PrologueStateManager.new()
	loaded_ps.set_prologue_data(pd)
	loaded_ps.set_save_path_for_test(TEST_SAVE_PATH)
	assert_true(loaded_ps.load_game(), "CH02 state loads cleanly")
	assert_true(loaded_ps.is_flag_true("ch2_venus_complete"), "ch2_venus_complete persists across save/load")
	assert_true(loaded_ps.is_flag_true("ch2_pressure_unlocked"), "ch2_pressure_unlocked persists across save/load")
	assert_true(loaded_ps.is_flag_true("ch2_valves_balanced"), "ch2_valves_balanced persists across save/load")
	assert_true(bool(loaded_ps.puzzles_solved.get("venus_valves", false)), "venus_valves puzzle persists")
	loaded_ps.new_game(399009)
	assert_eq(loaded_ps.is_flag_true("ch2_venus_complete"), false, "new_game clears ch2_venus_complete")
	assert_eq(loaded_ps.is_flag_true("ch2_pressure_unlocked"), false, "new_game clears ch2_pressure_unlocked")
	assert_eq(loaded_ps.is_flag_true("ch2_valves_balanced"), false, "new_game clears ch2_valves_balanced")
	assert_eq(bool(loaded_ps.puzzles_solved.get("venus_valves", false)), false, "new_game clears venus_valves puzzle")
	loaded_ps.free()

	# P0-1: V1-01 deterministic Turn 1 high_pressure + accurate S1 pre-unlock hint
	var ps_v1_chk: PrologueStateManager = PrologueStateManager.new()
	ps_v1_chk.set_prologue_data(pd)
	ps_v1_chk.set_save_path_for_test(TEST_SAVE_PATH)
	ps_v1_chk.new_game(399001)
	ps_v1_chk.set_flag("m2_em_unlocked", true)
	var eng_v1: BattleEngine = main_node.battle_bridge.create_headless_engine("V1-01", ps_v1_chk, pd, gd)
	assert_true(eng_v1 != null, "V1-01 headless engine created")
	if eng_v1 != null:
		assert_eq(eng_v1.state.current_weather_id, "high_pressure", "P0-1: V1-01 Turn 1 deterministically starts in high_pressure")
		# P1-1: Two venus_pressure_valve enemies staggered across distinct cols and rows
		assert_eq(eng_v1.state.enemies.size(), 2, "P1-1: V1-01 has 2 pressure valves")
		if eng_v1.state.enemies.size() == 2:
			var t0: int = int(eng_v1.state.enemies[0].get("tile", -1))
			var t1: int = int(eng_v1.state.enemies[1].get("tile", -1))
			assert_true((t0 % 6) != (t1 % 6), "P1-1: V1-01 enemies on distinct columns (%d vs %d)" % [t0, t1])
			assert_true(int(t0 / 6) != int(t1 / 6), "P1-1: V1-01 enemies on distinct rows (%d vs %d)" % [t0, t1])
	var v1_hints: Array = pd.get_battle("V1-01").get("teaching_hints", []) as Array
	assert_true(not v1_hints.is_empty(), "V1-01 has teaching hints")
	var v1_tip0: String = str((v1_hints[0] as Dictionary).get("text", ""))
	assert_true(v1_tip0.contains("高压") and not v1_tip0.contains("气压 ×200%"), "P0-1: V1-01 tip matches S1 pre-unlock state")
	ps_v1_chk.free()

	# 7 个 CARD_ROGUE_PROLOGUE_STAGE 预设均可确定性执行
	for preset: String in ["venus_comic", "venus_cloud", "venus_anchor", "venus_puzzle", "venus_battle_valve", "venus_boss_a1", "venus_s4"]:
		if main_node._in_battle:
			main_node.battle_bridge.close_battle()
			main_node._in_battle = false
		main_node.apply_stage_preset(preset)
		await process_frame
		if preset == "venus_comic":
			assert_true(main_node.comic_player.visible, "preset venus_comic opens comic_player")
			main_node.comic_player.stop()
			main_node.comic_player.visible = false
		elif preset == "venus_cloud":
			assert_eq(main_node.p_state.current_area, "venus_cloud", "preset venus_cloud loads area")
		elif preset == "venus_anchor":
			assert_eq(main_node.p_state.current_area, "venus_anchor", "preset venus_anchor loads area")
			# P1-2: V2-02 sits cleanly on the catwalk inside north handrail (strictly outside all collision walls)
			var v202_act: PrologueMapActor = main_node.current_area.get_actor("V2-02")
			assert_true(v202_act != null and v202_act.position.y >= 780.0, "P1-2: V2-02 positioned on walkable catwalk (y >= 780)")
			for wpoly: PackedVector2Array in main_node.current_area.get_wall_polygons():
				assert_true(not Geometry2D.is_point_in_polygon(v202_act.position, wpoly), "P1-2: V2-02 outside wall polygon")
			# P0-3: Offset Camera2D screen-to-world click-to-move walks EAST, NOT north-west
			await process_frame
			var vp_canvas: Transform2D = main_node.player.get_canvas_transform()
			var click_right_screen: Vector2 = vp_canvas * (main_node.player.global_position + Vector2(260.0, -30.0))
			main_node.player.set_mouse_walk_screen_pos_for_test(true, click_right_screen)
			var walk_dir_e: Vector2 = main_node.player.compute_move_direction(Vector2.ZERO)
			assert_true(walk_dir_e.x > 0.85, "P0-3: scrolled-camera screen click right of 417 walks EAST (dir=%s)" % str(walk_dir_e))
			var click_se_screen: Vector2 = vp_canvas * (main_node.player.global_position + Vector2(200.0, 50.0))
			main_node.player.set_mouse_walk_screen_pos_for_test(true, click_se_screen)
			var walk_dir_se: Vector2 = main_node.player.compute_move_direction(Vector2.ZERO)
			assert_true(walk_dir_se.x > 0.8 and walk_dir_se.y > 0.1, "P0-3: scrolled-camera screen click SE of 417 walks SE (dir=%s)" % str(walk_dir_se))
			main_node.player.set_mouse_walk_screen_pos_for_test(false)
		elif preset == "venus_puzzle":
			assert_true(main_node.venus_valve_puzzle.visible, "preset venus_puzzle opens valve modal")
			# P2-1: World interaction markers hidden behind modal; balanced status updates immediately; uniform brass style across A/B/C
			assert_eq(main_node.current_area.portal_floor_layer.visible, false, "P2-1: portal mats hidden while puzzle modal is open")
			main_node.venus_valve_puzzle.set_valve("A", 3)
			main_node.venus_valve_puzzle.set_valve("B", 1)
			main_node.venus_valve_puzzle.set_valve("C", 2)
			assert_true(main_node.venus_valve_puzzle.is_balanced(), "P2-1: valves balanced at (3,1,2)")
			assert_true(main_node.venus_valve_puzzle._status_lbl.text.contains("三管气压已配平"), "P2-1: balanced status text updates immediately")
			var sb_a: StyleBoxFlat = (main_node.venus_valve_puzzle._valve_btns["A"][3] as Button).get_theme_stylebox("focus") as StyleBoxFlat
			var sb_c: StyleBoxFlat = (main_node.venus_valve_puzzle._valve_btns["C"][2] as Button).get_theme_stylebox("focus") as StyleBoxFlat
			assert_true(sb_a != null and sb_c != null and sb_a.bg_color == sb_c.bg_color, "P2-1: row A and row C active focus style unified warm brass")
		elif preset == "venus_battle_valve":
			assert_true(main_node._in_battle and main_node._active_battle_id == "V1-01", "preset venus_battle_valve starts V1-01")
		elif preset == "venus_boss_a1":
			assert_true(main_node._in_battle and main_node._active_battle_id == "V2-BOSS", "preset venus_boss_a1 starts V2-BOSS")
		elif preset == "venus_s4":
			assert_eq(main_node.p_state.current_area, "venus_anchor", "preset venus_s4 loads venus_anchor")
			assert_true(main_node.p_state.is_battle_won("V2-BOSS"), "preset venus_s4 has V2-BOSS won")
			# P0-2: spawns right beside S4 Anchor Console dais & triggers d_v4_decide immediately
			var s4_console_pos: Vector2 = main_node.current_area.get_actor("V2-07").position
			assert_true(main_node.player.position.distance_to(s4_console_pos) < 120.0, "P0-2: venus_s4 spawns beside V2-07 S4 dais (dist=%.1f)" % main_node.player.position.distance_to(s4_console_pos))
			assert_true(main_node.dialogue_box.visible and main_node.dialogue_box._dialogue_id == "d_v4_decide", "P0-2: venus_s4 triggers d_v4_decide settlement dialogue")
			# P1-4: Star map under venus_s4 unlocks earth, mars, venus
			main_node._on_star_map_requested()
			await process_frame
			assert_true(main_node.star_map._status_lbl.text.contains("地球 / 火星 / 金星"), "P1-4: venus_s4 star map shows earth/mars/venus unlocked")
			main_node.star_map.close_map()

	main_node.queue_free()
	ps.free()
	await process_frame
	await process_frame
