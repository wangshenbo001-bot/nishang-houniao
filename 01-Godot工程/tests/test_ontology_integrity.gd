extends SceneTree

var passed: int = 0
var failed: int = 0

const CH00_P3_DIALOGUES: Array[String] = [
	"d_p3_bridge_meet",
	"d_p3_sky_observation",
	"d_p3_clue_tutorial",
	"d_p3_scope",
]

## v1.0.0: All 48 CH12-CH14 art assets & 8 enemies integrated — zero pending placeholders!
const PENDING_STAGE3_ART: Array[String] = []
const PENDING_STAGE3_ENEMIES: Array[String] = []


func _initialize() -> void:
	var tests: Array[String] = [
		"test_01_crew_voice_ids_and_invariants",
		"test_02_linyan_zero_lines_before_ch03",
		"test_03_epistemic_spoiler_gates_and_banned_terms",
		"test_04_foreshadowing_ledger_ids_exist",
		"test_05_combat_tags_coverage_and_vocabulary",
		"test_06_chapter_boss_counter_synergy_cards",
		"test_07_chapter_templates_and_real_art_resolution",
		"test_08_area_base_reusable_helpers",
		"test_09_bundled_font_glyph_coverage_and_cjk_wrap",
		"test_10_all_enemies_render_and_ctex_gate",
		"test_11_puzzle_anti_triviality_gate",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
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


func _load_core_and_registry() -> Dictionary:
	var core_res: Dictionary = DataLoader.load_all("res://data")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	var pd: PrologueData = pd_res.get("data") as PrologueData
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	return {
		"core_ok": bool(core_res.get("ok", false)),
		"pd_ok": bool(pd_res.get("ok", false)),
		"reg_ok": bool(reg_res.get("ok", false)),
		"reg_errors": reg_res.get("errors", []),
		"gd": gd,
		"pd": pd,
		"reg": reg,
	}


func _parse_breeze_voices_py() -> Dictionary[String, String]:
	var out: Dictionary[String, String] = {}
	var py_path: String = "res://tools/voice/generate_voice_breeze.py"
	if not FileAccess.file_exists(py_path):
		return out
	var text: String = FileAccess.get_file_as_string(py_path)
	var start_idx: int = text.find("VOICES = {")
	if start_idx == -1:
		return out
	var end_idx: int = text.find("}", start_idx)
	if end_idx == -1:
		return out
	var block: String = text.substr(start_idx, end_idx - start_idx + 1)
	var rx: RegEx = RegEx.new()
	rx.compile("\"([a-z0-9_]+)\"\\s*:\\s*\"(voc_[a-z0-9_]+)\"")
	for m: RegExMatch in rx.search_all(block):
		out[m.get_string(1)] = m.get_string(2)
	return out


func _chapter_num_for_dialogue_id(did: String) -> int:
	if CH00_P3_DIALOGUES.has(did):
		return 0
	if did.begins_with("d_p1_") or did.begins_with("d_p2_") or did.begins_with("d_p4_") \
		or did.begins_with("d_p5_") or did.begins_with("d_p6_") \
		or did.begins_with("d_b1_") or did.begins_with("d_c1_") \
		or did.begins_with("d_d1_") or did.begins_with("d_e1_") \
		or did.begins_with("d_retry_"):
		return 0
	if did.begins_with("d_m1_") or did.begins_with("d_m2_") or did.begins_with("d_m3_") \
		or did.begins_with("d_m4_") or did.begins_with("d_m5_"):
		return 1
	if did.begins_with("d_v1_") or did.begins_with("d_v2_") or did.begins_with("d_v4_") \
		or did.begins_with("tut_pressure"):
		return 2
	if did.begins_with("d_p3_"):
		return 3
	if did.begins_with("d_c4_"):
		return 4
	if did.begins_with("d_t5_"):
		return 5
	if did.begins_with("d_tp6_"):
		return 6
	if did.begins_with("d_l7_"):
		return 7
	if did.begins_with("d_n8_"):
		return 8
	if did.begins_with("d_k9_"):
		return 9
	if did.begins_with("d_k10_"):
		return 10
	if did.begins_with("d_k11_"):
		return 11
	if did.begins_with("d_k12_"):
		return 12
	if did.begins_with("d_e13_"):
		return 13
	if did.begins_with("d_h14_"):
		return 14
	return -1


func test_01_crew_voice_ids_and_invariants() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	assert_true(bool(ctx["reg_ok"]), "OntologyRegistry.load_all ok (errors=%s)" % str(ctx["reg_errors"]))
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	if reg == null:
		return true

	var expected_ids: Array[String] = [
		"417", "418", "chen", "toma", "ines", "miaolan", "seven", "v312", "linyan", "vane",
	]
	assert_eq(reg.get_crew_ids().size(), expected_ids.size(), "crew_lore_graph has 10 canonical actors")
	for cid: String in expected_ids:
		assert_true(not reg.get_crew_entry(cid).is_empty(), "crew entry exists: %s" % cid)

	# Age and survival invariants
	assert_eq(int(reg.get_crew_entry("417").get("age", -1)), 17, "417 baseline age is 17")
	assert_eq(int(reg.get_crew_entry("418").get("age", -1)), 17, "418 baseline age is 17")

	var linyan: Dictionary = reg.get_crew_entry("linyan")
	assert_eq(int(linyan.get("join_chapter", -1)), 3, "linyan join_chapter == 3")
	var lin_inv: Dictionary = linyan.get("survival_invariants", {}) as Dictionary
	assert_eq(int(lin_inv.get("cryo_calendar_years", 0)), 7, "linyan cryo_calendar_years == 7")
	assert_eq(int(lin_inv.get("cryo_temp_c", 0)), -196, "linyan cryo_temp_c == -196")
	assert_true(int(lin_inv.get("max_awake_hours", 999)) <= 48, "linyan max_awake_hours <= 48")
	assert_true(absf(float(lin_inv.get("rtg_remaining_pct", 0.0)) - 1.7) < 0.01, "linyan RTG remaining 1.7%")
	assert_true(int(lin_inv.get("remaining_o2_hours_max", 999)) <= 42, "linyan remaining O2 <= 42h")
	assert_eq(int(lin_inv.get("proxima_b_open_surface_habitability_pct", -1)), 0, "Proxima b open surface habitability 0%")
	assert_eq(int(lin_inv.get("venus_living_humans", -1)), 0, "Venus living humans == 0")

	var world_inv: Dictionary = reg.get_world_invariants()
	var venus_inv: Dictionary = world_inv.get("venus", {}) as Dictionary
	assert_eq(int(venus_inv.get("living_humans", -1)), 0, "world_survival_invariants.venus.living_humans == 0")

	# Verify exact match against generate_voice_breeze.py VOICES + voice_manifest.json
	var py_voices: Dictionary[String, String] = _parse_breeze_voices_py()
	assert_true(py_voices.size() >= 11, "parsed VOICES from generate_voice_breeze.py (%d)" % py_voices.size())

	var vm_text: String = FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")
	var vm_parsed: Variant = JSON.parse_string(vm_text)
	assert_true(typeof(vm_parsed) == TYPE_DICTIONARY, "voice_manifest.json parses as Dictionary")
	var vm: Dictionary = vm_parsed as Dictionary
	var engine_note: String = str(vm.get("engine_note", ""))

	# Collect all recorded breeze_voice_ids by speaker in voice_manifest.json
	var speaker_breeze_ids: Dictionary = {}
	for sec: String in ["dialogues", "comics", "battle", "banks"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			if typeof(e_raw) != TYPE_DICTIONARY:
				continue
			var e: Dictionary = e_raw as Dictionary
			var sp: String = str(e.get("speaker", ""))
			var bvid: String = str(e.get("breeze_voice_id", ""))
			if sp != "" and bvid != "":
				if not speaker_breeze_ids.has(sp):
					speaker_breeze_ids[sp] = []
				var lst: Array = speaker_breeze_ids[sp] as Array
				if not lst.has(bvid):
					lst.append(bvid)

	for cid: String in expected_ids:
		var entry: Dictionary = reg.get_crew_entry(cid)
		var vkey: String = str(entry.get("voice_key", ""))
		var vid: String = str(entry.get("voice_id", ""))
		assert_true(py_voices.has(vkey), "generate_voice_breeze.py VOICES contains key '%s' for %s" % [vkey, cid])
		assert_eq(vid, py_voices.get(vkey, ""), "crew %s voice_id matches generate_voice_breeze.py VOICES[%s]" % [cid, vkey])

		var allowed: Array[String] = [vid]
		for leg: Variant in (entry.get("legacy_voice_ids", []) as Array):
			allowed.append(str(leg))

		var seen_canonical: bool = engine_note.contains(vid)
		for sp_raw: Variant in (entry.get("speaker_names", []) as Array):
			var sp: String = str(sp_raw)
			if not speaker_breeze_ids.has(sp):
				continue
			for rec_vid_raw: Variant in (speaker_breeze_ids[sp] as Array):
				var rec_vid: String = str(rec_vid_raw)
				if rec_vid == vid:
					seen_canonical = true
				assert_true(allowed.has(rec_vid), "voice_manifest speaker '%s' breeze_voice_id '%s' is registered for %s" % [sp, rec_vid, cid])
		assert_true(seen_canonical, "crew %s voice_id '%s' confirmed in voice_manifest.json entries or engine_note" % [cid, vid])

		var ppath: String = str(entry.get("portrait_path", ""))
		if ppath != "":
			assert_true(FileAccess.file_exists(ppath), "crew %s portrait exists: %s" % [cid, ppath])

	# Verify CH13 Well Master antagonist entity voice_id matches generate_voice_breeze.py & voice_manifest.json
	var clg_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ontology/crew_lore_graph.json")) as Dictionary
	var wm_ent: Dictionary = {}
	for ae_raw: Variant in (clg_doc.get("antagonist_entities", []) as Array):
		var ae_d: Dictionary = ae_raw as Dictionary
		if str(ae_d.get("id", "")) == "well_master":
			wm_ent = ae_d
			break
	assert_true(not wm_ent.is_empty(), "crew_lore_graph registers antagonist_entities.well_master")
	var wm_vid: String = str(wm_ent.get("voice_id", ""))
	assert_eq(wm_vid, "voc_hbnv799kc7bz", "well_master voice_id is voc_hbnv799kc7bz")
	assert_eq(py_voices.get("well_master", ""), wm_vid, "generate_voice_breeze.py VOICES[well_master] matches crew_lore_graph")
	assert_true((speaker_breeze_ids.get("井主", []) as Array).has(wm_vid), "voice_manifest.json records voc_hbnv799kc7bz for 井主")

	return true


func test_02_linyan_zero_lines_before_ch03() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(pd != null and reg != null, "PrologueData & OntologyRegistry loaded for linyan check")
	if pd == null or reg == null:
		return true

	var linyan: Dictionary = reg.get_crew_entry("linyan")
	var join_ch: int = int(linyan.get("join_chapter", 3))
	var lin_speakers: Array[String] = []
	for sp: Variant in (linyan.get("speaker_names", []) as Array):
		lin_speakers.append(str(sp))

	var early_linyan_lines: int = 0
	var post_join_linyan_lines: int = 0
	var unmapped_dlgs: Array[String] = []

	for did: String in pd.dialogue_order:
		var ch_num: int = _chapter_num_for_dialogue_id(did)
		if ch_num < 0:
			unmapped_dlgs.append(did)
			continue
		var dlg: Dictionary = pd.get_dialogue(did)
		for n_raw: Variant in (dlg.get("nodes", []) as Array):
			var sp: String = str((n_raw as Dictionary).get("speaker", ""))
			if lin_speakers.has(sp):
				if ch_num < join_ch:
					early_linyan_lines += 1
				else:
					post_join_linyan_lines += 1

	assert_eq(unmapped_dlgs.size(), 0, "all dialogues mapped to chapter 0..11 (unmapped=%s)" % str(unmapped_dlgs))
	assert_eq(early_linyan_lines, 0, "linyan has 0 spoken lines in CH00-CH02 (join_chapter=%d)" % join_ch)
	assert_true(post_join_linyan_lines >= 10, "linyan has spoken lines in CH03-CH05 (%d)" % post_join_linyan_lines)
	return true


func test_03_epistemic_spoiler_gates_and_banned_terms() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(pd != null and reg != null, "loaded for spoiler gate verification")
	if pd == null or reg == null:
		return true

	# 1. Scan ALL CH00-CH05 dialogues
	var dlg_violations: Array[String] = []
	for did: String in pd.dialogue_order:
		var ch_num: int = _chapter_num_for_dialogue_id(did)
		if ch_num < 0:
			ch_num = 5
		var dlg: Dictionary = pd.get_dialogue(did)
		var is_main: bool = (str(dlg.get("category", "")) == "main")
		for n_raw: Variant in (dlg.get("nodes", []) as Array):
			var txt: String = str((n_raw as Dictionary).get("text", ""))
			var v: Array[String] = reg.validate_text_spoiler_gate(txt, ch_num, is_main)
			for item: String in v:
				dlg_violations.append("%s(ch%02d):%s" % [did, ch_num, item])
	assert_eq(dlg_violations.size(), 0, "CH00-CH05 dialogues pass spoiler gates & banned terms (%s)" % str(dlg_violations))

	# 2. Scan ALL clues (optional clues are non-mainline so '保留地' in C09/C11 stays valid)
	var clue_violations: Array[String] = []
	for cid: String in pd.clue_order:
		var clue: Dictionary = pd.get_clue(cid)
		var combined: String = "%s %s %s" % [str(clue.get("title", "")), str(clue.get("summary", "")), str(clue.get("text", ""))]
		var v: Array[String] = reg.validate_text_spoiler_gate(combined, 0, false)
		for item: String in v:
			clue_violations.append("%s:%s" % [cid, item])
	assert_eq(clue_violations.size(), 0, "CH00 clues pass spoiler gates & banned terms (%s)" % str(clue_violations))

	# 3. Scan ALL CH00-CH05 comics
	var comic_map: Dictionary = {
		"opening": 0,
		"departure": 0,
		"mars_prelude": 1,
		"venus_arrival": 2,
		"proxima_arrival": 3,
		"tauceti_arrival": 4,
		"teegarden_arrival": 5,
		"trappist_arrival": 6,
		"lhs1140_six_failures": 7,
		"toi700_arrival": 8,
		"k218b_split": 9,
		"kepler186_arrival": 10,
		"kepler442_arrival": 11,
		"k452_truth": 12,
		"earth_tide": 13,
		"homecoming_migrant": 14,
	}
	var comic_violations: Array[String] = []
	for cname_var: Variant in comic_map.keys():
		var cname: String = str(cname_var)
		var ch_num: int = int(comic_map[cname_var])
		var cpath: String = "res://data/prologue/comics/%s.json" % cname
		assert_true(FileAccess.file_exists(cpath), "comic JSON exists: %s" % cpath)
		var cdoc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(cpath)) as Dictionary
		for sc_raw: Variant in (cdoc.get("scenes", []) as Array):
			var sc: Dictionary = sc_raw as Dictionary
			for ln_raw: Variant in (sc.get("lines", []) as Array):
				var txt: String = str((ln_raw as Dictionary).get("text", "")) if typeof(ln_raw) == TYPE_DICTIONARY else str(ln_raw)
				var v: Array[String] = reg.validate_text_spoiler_gate(txt, ch_num, true)
				for item: String in v:
					comic_violations.append("%s:%s" % [cname, item])
	assert_eq(comic_violations.size(), 0, "CH00-CH05 comics pass spoiler gates & banned terms (%s)" % str(comic_violations))

	# 4. Negative checks: verify spoiler gate catches real leaks and allows non-spoiler compounds
	assert_true(reg.validate_text_spoiler_gate("先遣队在这里留了标记", 6, true).size() > 0, "gate catches banned term '先遣队'")
	assert_true(reg.validate_text_spoiler_gate("被删掉的第13颗星球", 6, true).size() > 0, "gate catches ch08 spoiler in ch06")
	assert_eq(reg.validate_text_spoiler_gate("档案里原来有十三颗，第十三颗被删掉了", 8, true).size(), 0, "gate allows ch08 deleted-13th term at ch08")
	assert_true(reg.validate_text_spoiler_gate("第十三颗叫归巢", 8, true).size() > 0, "gate keeps '归巢' locked at ch08 until ch14")
	assert_true(reg.validate_text_spoiler_gate("第十三颗叫归巢", 12, true).size() > 0, "gate keeps '归巢' locked at ch12 until ch14")
	assert_true(reg.validate_text_spoiler_gate("第十三颗叫归巢", 13, true).size() > 0, "5-tier gate keeps '归巢' locked at ch13 until ch14")
	assert_true(reg.validate_text_spoiler_gate("守巢者守护着归巢", 13, true).size() > 0, "5-tier gate keeps '守巢者' locked at ch13 until ch14")
	assert_eq(reg.validate_text_spoiler_gate("守巢者守护着归巢", 14, true).size(), 0, "5-tier gate unlocks '归巢' and '守巢者' at ch14")
	assert_true(reg.validate_text_spoiler_gate("他们把所有人都送进了那口相位井", 6, true).size() > 0, "gate catches ch11 '井' spoiler in ch06")
	assert_eq(reg.validate_text_spoiler_gate("通风井下面的井水与重力井，矿井竖井配重井和深井", 7, true).size(), 0, "gate allowlists non-spoiler compounds (通风井/井水/重力井/矿井/竖井/配重井/深井)")
	assert_true(reg.validate_text_spoiler_gate("井主与永生换体交易", 11, true).size() > 0, "gate catches ch12 spoiler in ch11")
	assert_eq(reg.validate_text_spoiler_gate("井主与永生换体与相位迁移和第13颗坐标，外方与牧者", 12, true).size(), 0, "5-tier gate unlocks ch12 terms at ch12")
	assert_true(reg.validate_text_spoiler_gate("凡恩永生且每任王都是凡恩", 12, true).size() > 0, "5-tier gate catches ch13 spoiler in ch12")
	assert_true(reg.validate_text_spoiler_gate("隐藏之王", 12, true).size() > 0, "5-tier gate keeps '隐藏之王' locked at ch12")
	assert_eq(reg.validate_text_spoiler_gate("隐藏之王凡恩永生且每任王都是凡恩", 13, true).size(), 0, "5-tier gate unlocks ch13 terms at ch13")
	assert_true(reg.validate_text_spoiler_gate("外星文明与先遣队", 14, true).size() > 0, "5-tier gate permanently bans old draft terms even at ch14")
	assert_true(reg.validate_text_spoiler_gate("外方与牧者的保留地", 6, true).size() > 0, "gate catches pre-ch12 mainline restricted terms")
	# CH07 LHS 1140 b: physical mining compounds allowlisted, lore 井 / 13th planet / 归巢 still locked
	assert_true(reg.validate_text_spoiler_gate("档案里原来有第十三颗", 7, true).size() > 0, "gate catches ch08 '第十三颗' in ch07")
	assert_eq(reg.validate_text_spoiler_gate("矿井、竖井、配重井、深井与深重力井", 7, true).size(), 0, "gate allowlists CH07 mining compounds (矿井/竖井/配重井/深井)")
	assert_true(reg.validate_text_spoiler_gate("那口相位井", 7, true).size() > 0, "gate still catches '相位井/那口井' in ch07")
	assert_true(reg.validate_text_spoiler_gate("井", 7, true).size() > 0, "gate still catches bare lore '井' in ch07")
	assert_true(reg.validate_text_spoiler_gate("归巢", 7, true).size() > 0, "gate keeps '归巢' locked in ch07")
	# CH09 K2-18b epistemic gate: 13th planet legal, lore 井 / CH12 / CH13 strictly locked
	assert_eq(reg.validate_text_spoiler_gate("被删掉的第十三颗", 9, true).size(), 0, "gate allows deleted 13th planet at ch09")
	assert_true(reg.validate_text_spoiler_gate("多了一口井", 9, true).size() > 0, "gate keeps lore '井' locked at ch09")
	assert_true(reg.validate_text_spoiler_gate("井主与永生换体与第13颗坐标", 9, true).size() > 0, "gate keeps CH12 spoilers locked at ch09")
	assert_true(reg.validate_text_spoiler_gate("归巢", 9, true).size() > 0, "gate keeps CH13 '归巢' locked at ch09")
	# CH10 Kepler-186f epistemic gate: 13th planet & 地热钻井 legal, lore 井 / CH12 / CH13 strictly locked
	assert_eq(reg.validate_text_spoiler_gate("被删掉的第十三颗与地热钻井", 10, true).size(), 0, "gate allows deleted 13th planet and allowlisted 地热钻井 at ch10")
	assert_true(reg.validate_text_spoiler_gate("多了一口井", 10, true).size() > 0, "gate keeps lore '井' locked at ch10")
	assert_true(reg.validate_text_spoiler_gate("井主与永生换体与第13颗坐标", 10, true).size() > 0, "gate keeps CH12 spoilers locked at ch10")
	assert_true(reg.validate_text_spoiler_gate("归巢", 10, true).size() > 0, "gate keeps CH13 '归巢' locked at ch10")
	# CH11 Kepler-442b epistemic gate flip: FIRST legal reveal of lore '井', while CH12 & CH13 & pre-CH12 mainline terms stay strictly locked
	assert_eq(reg.validate_text_spoiler_gate("不是他们找到了家，是家和你们之间，多了一口井。", 11, true).size(), 0, "gate flips open for first legal lore '井' reveal at ch11")
	assert_true(reg.validate_text_spoiler_gate("井主", 11, true).size() > 0, "gate keeps '井主' locked at ch11")
	assert_true(reg.validate_text_spoiler_gate("永生换体与相位迁移", 11, true).size() > 0, "gate keeps '永生换体/相位迁移' locked at ch11")
	assert_true(reg.validate_text_spoiler_gate("第13颗坐标与守巢者", 11, true).size() > 0, "gate keeps '第13颗坐标/守巢者' locked at ch11")
	assert_true(reg.validate_text_spoiler_gate("归巢与隐藏之王", 11, true).size() > 0, "gate keeps CH13 '归巢/隐藏之王' locked at ch11")
	assert_true(reg.validate_text_spoiler_gate("牧者、外方与保留地", 11, true).size() > 0, "gate keeps pre-CH12 mainline terms locked at ch11")
	return true


func test_04_foreshadowing_ledger_ids_exist() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(pd != null and reg != null, "loaded for foreshadowing ledger check")
	if pd == null or reg == null:
		return true

	var ledger: Array[Dictionary] = reg.get_foreshadowing_ledger()
	assert_true(ledger.size() >= 6, "foreshadowing ledger has >= 6 tracked threads (%d)" % ledger.size())

	var total_refs: int = 0
	var saw_e04_beat: bool = false
	for item: Dictionary in ledger:
		var fid: String = str(item.get("id", ""))
		assert_true(fid != "", "foreshadowing entry has id")
		assert_eq(str(item.get("status", "")), "paid_off", "foreshadowing %s is paid_off in v1.0 finale" % fid)
		for cid_raw: Variant in (item.get("character_ids", []) as Array):
			assert_true(not reg.get_crew_entry(str(cid_raw)).is_empty(), "foreshadowing %s character exists: %s" % [fid, str(cid_raw)])

		var all_refs: Array = []
		all_refs.append_array(item.get("planted_refs", []) as Array)
		all_refs.append_array(item.get("payoff_refs", []) as Array)
		assert_true(not all_refs.is_empty(), "foreshadowing %s has at least 1 reference" % fid)

		for ref_raw: Variant in all_refs:
			var ref: Dictionary = ref_raw as Dictionary
			var kind: String = str(ref.get("kind", ""))
			var rid: String = str(ref.get("id", ""))
			total_refs += 1
			if kind == "dialogue":
				assert_true(pd.dialogues.has(rid), "foreshadowing %s dialogue exists: %s" % [fid, rid])
			elif kind == "clue":
				assert_true(pd.clues.has(rid), "foreshadowing %s clue exists: %s" % [fid, rid])
			else:
				assert_true(false, "foreshadowing %s unknown ref kind: %s" % [fid, kind])

		if fid == "fs_e04_outbound_tag":
			saw_e04_beat = true
			var planted_ids: Array[String] = []
			for pr: Variant in (item.get("planted_refs", []) as Array):
				planted_ids.append(str((pr as Dictionary).get("id", "")))
			var payoff_ids: Array[String] = []
			for po: Variant in (item.get("payoff_refs", []) as Array):
				payoff_ids.append(str((po as Dictionary).get("id", "")))
			assert_true(planted_ids.has("d_v2_logs"), "E-04 thread planted in d_v2_logs")
			assert_true(payoff_ids.has("d_p3_linyan_rescue"), "E-04 thread paid off in d_p3_linyan_rescue")

	assert_true(saw_e04_beat, "E-04 outbound tag -> Lin Yan rescue thread present")
	assert_true(total_refs >= 25, "verified >= 25 real dialogue/clue refs (%d)" % total_refs)
	return true


func test_05_combat_tags_coverage_and_vocabulary() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(bool(ctx["core_ok"]) and gd != null and reg != null, "GameData & OntologyRegistry loaded")
	if gd == null or reg == null:
		return true

	var vocab: Dictionary = reg.get_tag_vocab()
	assert_true(vocab.size() >= 30, "tag vocabulary has >= 30 canonical tags (%d)" % vocab.size())
	for tid_var: Variant in vocab.keys():
		var tdef: Dictionary = vocab[tid_var] as Dictionary
		assert_true(str(tdef.get("category", "")) != "", "tag %s has category" % str(tid_var))
		assert_true(str(tdef.get("label_zh", "")) != "", "tag %s has label_zh" % str(tid_var))
		assert_true(str(tdef.get("desc_zh", "")) != "", "tag %s has desc_zh" % str(tid_var))

	var missing_tags: Array[String] = []
	var unknown_tags: Array[String] = []

	# 1. Cards (100%)
	for cid: String in gd.card_order:
		_check_entry_tags("card:%s" % cid, gd.get_card(cid), vocab, missing_tags, unknown_tags)
	# 2. Modules (100%)
	for mid: String in gd.modules.keys():
		_check_entry_tags("module:%s" % mid, gd.get_module(mid), vocab, missing_tags, unknown_tags)
	# 3. Weathers & Overclocks (100%)
	for wid: String in gd.weathers.keys():
		_check_entry_tags("weather:%s" % wid, gd.get_weather(wid), vocab, missing_tags, unknown_tags)
	for ocid: String in gd.overclocks.keys():
		_check_entry_tags("overclock:%s" % ocid, gd.get_overclock(ocid), vocab, missing_tags, unknown_tags)
	# 4. Enemies (100%)
	for eid: String in gd.enemies.keys():
		_check_entry_tags("enemy:%s" % eid, gd.get_enemy(eid), vocab, missing_tags, unknown_tags)

	assert_eq(missing_tags.size(), 0, "100%% of cards/modules/weathers/enemies have non-empty tags (missing=%s)" % str(missing_tags))
	assert_eq(unknown_tags.size(), 0, "100%% of used tags exist in combat_synergy_tags.json (unknown=%s)" % str(unknown_tags))

	# 5. Weather synergies cover all 14 base weathers + overclocks resolve cleanly
	for wid: String in gd.weathers.keys():
		var syn: Dictionary = reg.get_weather_synergies(wid, gd)
		assert_true(not syn.is_empty(), "weather synergy defined for %s" % wid)
		for tk: String in ["boosted_tags", "counter_tags", "anti_tags"]:
			for t_raw: Variant in (syn.get(tk, []) as Array):
				assert_true(vocab.has(str(t_raw)), "weather %s %s tag '%s' in vocab" % [wid, tk, str(t_raw)])
	assert_true(not reg.get_weather_synergies("hyper_pressure", gd).is_empty(), "overclock weather resolves via base_id")

	# 6. Chapter deck prep for ch02..ch14
	for chid: String in ["ch02", "ch03", "ch04", "ch05", "ch06", "ch07", "ch08", "ch09", "ch10", "ch11", "ch12", "ch13", "ch14"]:
		var prep: Dictionary = reg.get_chapter_deck_prep(chid)
		assert_true(not prep.is_empty(), "chapter_deck_prep exists for %s" % chid)
		var wp: String = str(prep.get("weather_pool", ""))
		assert_true(gd.zone_pools.has(wp), "chapter_deck_prep %s weather_pool exists: %s" % [chid, wp])
		for t_raw: Variant in (prep.get("recommended_tags", []) as Array):
			assert_true(vocab.has(str(t_raw)), "chapter_deck_prep %s recommended tag '%s' in vocab" % [chid, str(t_raw)])

	return true


func _check_entry_tags(
	label: String,
	entry: Dictionary,
	vocab: Dictionary,
	missing_out: Array[String],
	unknown_out: Array[String]
) -> void:
	var tags: Array = entry.get("tags", []) as Array
	if tags.is_empty():
		missing_out.append(label)
		return
	for t_raw: Variant in tags:
		var t: String = str(t_raw)
		if not vocab.has(t):
			unknown_out.append("%s:%s" % [label, t])


func test_06_chapter_boss_counter_synergy_cards() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(gd != null and reg != null, "loaded for boss counter checks")
	if gd == null or reg == null:
		return true

	var boss_unlock_scenarios: Array[Dictionary] = [
		{ "id": "boss_a1", "flags": ["ch2_pressure_unlocked"] as Array[String] },
		{ "id": "boss_b1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_c1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_t1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_e1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_l1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_n1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_d1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
		{ "id": "boss_furnace", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
		{ "id": "boss_k11", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
		{ "id": "boss_p12", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
		{ "id": "boss_fann", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
		{ "id": "boss_shepherd", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
		{ "id": "boss_keeper", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked", "ch9_biochemical_unlocked"] as Array[String] },
	]
	for sc: Dictionary in boss_unlock_scenarios:
		var bid: String = str(sc["id"])
		var flags: Array[String] = sc["flags"] as Array[String]
		var counters: Dictionary = reg.get_enemy_counters(bid, gd, flags)
		assert_true(not counters.is_empty(), "get_enemy_counters non-empty for %s" % bid)
		var cards: Array = counters.get("counter_cards", []) as Array
		assert_true(cards.size() >= 2, "Boss %s has >= 2 unlocked counter-synergy cards (got %d: %s)" % [bid, cards.size(), str(cards.slice(0, 6))])
		var resist_elem: String = str(counters.get("resist", ""))
		for cid_raw: Variant in cards:
			var cid: String = str(cid_raw)
			var cdef: Dictionary = gd.get_card(cid)
			assert_true(not cdef.is_empty(), "counter card exists: %s" % cid)
			assert_true(not bool(cdef.get("uncollectible", false)), "counter card collectible: %s" % cid)
			if resist_elem != "":
				assert_true(str(cdef.get("element", "")) != resist_elem, "counter card %s does not use %s resisted element %s" % [cid, bid, resist_elem])
	return true


func test_07_chapter_templates_and_real_art_resolution() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(gd != null and pd != null and reg != null, "loaded for chapter template checks")
	if gd == null or pd == null or reg == null:
		return true

	# Load star_worlds.json, voice_manifest.json, and prologue_main.gd (for QA preset verification)
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var worlds_by_id: Dictionary = {}
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		worlds_by_id[str(w.get("id", ""))] = w

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var all_voice_ids: Array[String] = []
	for sec: String in ["dialogues", "comics", "battle", "banks"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			all_voice_ids.append(str((e_raw as Dictionary).get("id", "")))

	var pm_text: String = FileAccess.get_file_as_string("res://src/prologue/scenes/prologue_main.gd")

	var expected_chapters: Array[String] = ["ch00", "ch01", "ch02", "ch03", "ch04", "ch05", "ch06", "ch07", "ch08", "ch09", "ch10", "ch11", "ch12", "ch13", "ch14"]
	assert_eq(reg.get_chapter_ids().size(), expected_chapters.size(), "chapter_templates covers CH00-CH14 (15 chapters)")

	var total_art_checked: int = 0
	for chid: String in expected_chapters:
		var tpl: Dictionary = reg.get_chapter_template(chid)
		assert_true(not tpl.is_empty(), "chapter template exists: %s" % chid)

		# Planet in star_worlds.json
		var pid: String = str(tpl.get("planet_id", ""))
		assert_true(worlds_by_id.has(pid), "%s planet_id exists in star_worlds.json: %s" % [chid, pid])

		# Areas in PrologueData
		var areas: Array = tpl.get("areas", []) as Array
		assert_true(areas.size() >= 2, "%s has >= 2 areas" % chid)
		for aid_raw: Variant in areas:
			assert_true(pd.areas.has(str(aid_raw)), "%s area exists in PrologueData: %s" % [chid, str(aid_raw)])

		# Comic JSON + all comic scene bg images on disk
		var comic_id: String = str(tpl.get("comic_id", ""))
		var comic_path: String = "res://data/prologue/comics/%s.json" % comic_id
		assert_true(FileAccess.file_exists(comic_path), "%s comic JSON exists: %s" % [chid, comic_path])
		if FileAccess.file_exists(comic_path):
			var cdoc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
			var scenes: Array = cdoc.get("scenes", []) as Array
			assert_true(scenes.size() >= 6, "%s comic %s has >= 6 scenes" % [chid, comic_id])
			for sc_raw: Variant in scenes:
				var bg: String = str((sc_raw as Dictionary).get("bg", ""))
				if PENDING_STAGE3_ART.has(bg):
					continue
				assert_true(bg != "" and FileAccess.file_exists(bg), "%s comic panel exists on disk: %s" % [chid, bg])

		# BGM in PrologueAudio.BGM_PATHS and OGG file exists on disk
		var bgm_id: String = str(tpl.get("bgm_id", ""))
		assert_true(PrologueAudio.BGM_PATHS.has(bgm_id), "%s bgm_id in PrologueAudio.BGM_PATHS: %s" % [chid, bgm_id])
		var bgm_path: String = str(PrologueAudio.BGM_PATHS.get(bgm_id, ""))
		assert_true(bgm_path.ends_with(".ogg") and FileAccess.file_exists(bgm_path), "%s BGM OGG exists on disk: %s" % [chid, bgm_path])

		# Boss battle + encounter + enemy
		var bbid: String = str(tpl.get("boss_battle_id", ""))
		var beid: String = str(tpl.get("boss_encounter_id", ""))
		var benid: String = str(tpl.get("boss_enemy_id", ""))
		assert_true(pd.battles.has(bbid), "%s boss_battle_id exists: %s" % [chid, bbid])
		assert_true(gd.has_encounter(beid), "%s boss_encounter_id exists: %s" % [chid, beid])
		assert_true(gd.enemies.has(benid), "%s boss_enemy_id exists: %s" % [chid, benid])

		# S4 decision dialogue
		var s4_dlg: String = str(tpl.get("s4_decision_dialogue", ""))
		assert_true(pd.dialogues.has(s4_dlg), "%s s4_decision_dialogue exists: %s" % [chid, s4_dlg])

		# Next planet Star Map unlock matches star_worlds.json
		var nxt: Dictionary = tpl.get("next_planet_unlock", {}) as Dictionary
		var nxt_pid: String = str(nxt.get("planet_id", ""))
		var nxt_flag: String = str(nxt.get("flag", ""))
		assert_true(worlds_by_id.has(nxt_pid), "%s next_planet_unlock planet exists: %s" % [chid, nxt_pid])
		if worlds_by_id.has(nxt_pid):
			var sw_entry: Dictionary = worlds_by_id[nxt_pid] as Dictionary
			var unlock_field: String = "revealed_by" if bool(nxt.get("is_finale", false)) else ("return_unlocked_by" if bool(nxt.get("return_route", false)) else "unlocked_by")
			assert_eq(str(sw_entry.get(unlock_field, "")), nxt_flag, "%s next_planet_unlock flag matches star_worlds.json (%s)" % [chid, unlock_field])

		# QA presets exist in prologue_main.gd
		var presets: Array = tpl.get("qa_presets", []) as Array
		assert_true(presets.size() >= 7, "%s has >= 7 QA presets" % chid)
		for pr_raw: Variant in presets:
			var pr: String = str(pr_raw)
			assert_true(pm_text.contains("\"%s\":" % pr), "%s QA preset '%s' exists in prologue_main.gd" % [chid, pr])

		# Voice prefix matches at least 1 entry in voice_manifest.json
		var vpfx: String = str(tpl.get("voice_prefix", ""))
		var vhit: bool = false
		for vid: String in all_voice_ids:
			if vid.begins_with(vpfx):
				vhit = true
				break
		assert_true(vhit, "%s voice_prefix '%s' matches entries in voice_manifest.json" % [chid, vpfx])

		# 100% real art files on disk (0 missing, 0 fallbacks)
		var art_paths: Array = tpl.get("required_art_paths", []) as Array
		assert_true(art_paths.size() >= 8, "%s lists >= 8 required_art_paths" % chid)
		for ap_raw: Variant in art_paths:
			var ap: String = str(ap_raw)
			total_art_checked += 1
			if PENDING_STAGE3_ART.has(ap):
				continue
			assert_true(FileAccess.file_exists(ap), "%s required art exists on disk: %s" % [chid, ap])

	assert_true(total_art_checked >= 80, "verified >= 80 required art paths on disk (%d)" % total_art_checked)

	# All 14 Star Map worlds (earth .. guichao) registered; 0 pending art or enemies in v1.0.0!
	assert_eq(PENDING_STAGE3_ART.size(), 0, "PENDING_STAGE3_ART is empty (all 48 CH12-CH14 real art assets integrated)")
	assert_eq(PENDING_STAGE3_ENEMIES.size(), 0, "PENDING_STAGE3_ENEMIES is empty (all 8 CH12-CH14 real enemy sprites integrated)")
	for wid: String in ["earth", "mars", "venus", "proxima_b", "tau_ceti_e", "teegarden_b", "trappist_1e", "lhs_1140_b", "toi_700_d", "k2_18b", "kepler_186f", "kepler_442b", "kepler_452b", "guichao"]:
		assert_true(worlds_by_id.has(wid), "star_worlds.json contains %s" % wid)
		if worlds_by_id.has(wid):
			var sp_path: String = str((worlds_by_id[wid] as Dictionary).get("sprite", ""))
			assert_true(sp_path.ends_with(".png"), "star world %s has PNG sprite path: %s" % [wid, sp_path])
			if PENDING_STAGE3_ART.has(sp_path):
				continue
			assert_true(FileAccess.file_exists(sp_path), "star world %s sphere PNG exists on disk: %s" % [wid, sp_path])
			assert_true(FileAccess.file_exists(sp_path + ".import"), "star world %s sphere .import exists: %s.import" % [wid, sp_path])
			assert_true(ResourceLoader.exists(sp_path), "star world %s sphere loadable via ResourceLoader: %s" % [wid, sp_path])
	return true


func test_08_area_base_reusable_helpers() -> bool:
	var area: PrologueAreaBase = PrologueAreaBase.new()
	root.add_child(area)
	area.build_area()
	area.register_s4_spawn(Vector2(1340.0, 645.0))
	assert_eq(area.get_s4_spawn_position(), Vector2(1340.0, 645.0), "AreaBase register_s4_spawn stores S4 position")

	var dummy_player: Node2D = Node2D.new()
	var cam: Camera2D = Camera2D.new()
	cam.position_smoothing_enabled = true
	dummy_player.add_child(cam)
	area.y_sort_layer.add_child(dummy_player)
	var placed: Vector2 = area.place_player_at_spawn(dummy_player, "s4_decision", "right", cam)
	assert_eq(placed, Vector2(1340.0, 645.0), "place_player_at_spawn returns S4 spawn pos")
	assert_eq(dummy_player.position, Vector2(1340.0, 645.0), "place_player_at_spawn moves player node")

	# Modal-safe marker hiding
	area.sync_modal_visibility(true)
	assert_true(area.is_world_markers_hidden(), "sync_modal_visibility(true) hides world markers")
	assert_eq(area.portal_floor_layer.visible, false, "portal_floor_layer hidden while modal open")
	assert_eq(area.portal_label_layer.visible, false, "portal_label_layer hidden while modal open")
	area.sync_modal_visibility(false)
	assert_eq(area.is_world_markers_hidden(), false, "sync_modal_visibility(false) restores world markers")
	assert_eq(area.portal_floor_layer.visible, true, "portal_floor_layer visible when modal closes")

	# Standardized marker & NPC hotspot helpers
	var m_act: PrologueMapActor = area.register_marker_hotspot("T_H1", Vector2(500.0, 600.0), "main", "测试节点", "交互测试", { "type": "test" }, 100.0, "interact", false)
	assert_true(m_act != null, "register_marker_hotspot returns actor")
	assert_eq(m_act.visible, false, "initially_visible=false respected")
	assert_eq(area.is_interactable_active("T_H1"), false, "interactable inactive when initially hidden")
	area.sync_hotspot_state("T_H1", true, true, true, "main")
	assert_eq(m_act.visible, true, "sync_hotspot_state makes actor visible")
	assert_eq(area.is_interactable_active("T_H1"), true, "sync_hotspot_state activates interactable")

	var n_act: PrologueMapActor = area.register_npc_hotspot("T_NPC1", Vector2(620.0, 610.0), "npc_seven.png", "7", "与 7 交谈", { "dialogue_id": "d_p3_seven" })
	assert_true(n_act != null and area.get_actor("T_NPC1") == n_act, "register_npc_hotspot registers actor cleanly")

	root.remove_child(area)
	area.free()
	return true


func _read_u16_be(buf: PackedByteArray, off: int) -> int:
	return (int(buf[off]) << 8) | int(buf[off + 1])


func _read_i16_be(buf: PackedByteArray, off: int) -> int:
	var v: int = _read_u16_be(buf, off)
	return v - 65536 if v >= 32768 else v


func _read_u32_be(buf: PackedByteArray, off: int) -> int:
	return (int(buf[off]) << 24) | (int(buf[off + 1]) << 16) | (int(buf[off + 2]) << 8) | int(buf[off + 3])


func _parse_otf_cmap(font_res_path: String) -> Dictionary:
	var cps: Dictionary = {}
	var buf: PackedByteArray = FileAccess.get_file_as_bytes(font_res_path)
	if buf.size() < 12:
		return cps
	var num_tables: int = _read_u16_be(buf, 4)
	var cmap_off: int = -1
	for i: int in range(num_tables):
		var rec_off: int = 12 + i * 16
		if rec_off + 16 > buf.size():
			break
		if buf[rec_off] == 99 and buf[rec_off + 1] == 109 and buf[rec_off + 2] == 97 and buf[rec_off + 3] == 112: # 'cmap'
			cmap_off = _read_u32_be(buf, rec_off + 8)
			break
	if cmap_off < 0 or cmap_off + 4 > buf.size():
		return cps
	var num_sub: int = _read_u16_be(buf, cmap_off + 2)
	for i: int in range(num_sub):
		var so: int = cmap_off + 4 + i * 8
		if so + 8 > buf.size():
			break
		var sub_rel: int = _read_u32_be(buf, so + 4)
		var sub_off: int = cmap_off + sub_rel
		if sub_off + 2 > buf.size():
			continue
		var fmt: int = _read_u16_be(buf, sub_off)
		if fmt == 4 and sub_off + 14 <= buf.size():
			var seg_count: int = _read_u16_be(buf, sub_off + 6) >> 1
			var end_off: int = sub_off + 14
			var start_off: int = end_off + seg_count * 2 + 2
			var delta_off: int = start_off + seg_count * 2
			var ro_off: int = delta_off + seg_count * 2
			for s: int in range(seg_count):
				var ec: int = _read_u16_be(buf, end_off + s * 2)
				var sc: int = _read_u16_be(buf, start_off + s * 2)
				if sc == 0xFFFF and ec == 0xFFFF:
					continue
				var id_delta: int = _read_i16_be(buf, delta_off + s * 2)
				var id_ro: int = _read_u16_be(buf, ro_off + s * 2)
				for cp: int in range(sc, ec + 1):
					var gid: int = 0
					if id_ro == 0:
						gid = (cp + id_delta) & 0xFFFF
					else:
						var g_off: int = ro_off + s * 2 + id_ro + (cp - sc) * 2
						if g_off + 2 <= buf.size():
							gid = _read_u16_be(buf, g_off)
							if gid != 0:
								gid = (gid + id_delta) & 0xFFFF
					if gid != 0:
						cps[cp] = true
		elif fmt == 12 and sub_off + 16 <= buf.size():
			var n_groups: int = _read_u32_be(buf, sub_off + 12)
			for g: int in range(n_groups):
				var go: int = sub_off + 16 + g * 12
				if go + 12 > buf.size():
					break
				var sc: int = _read_u32_be(buf, go)
				var ec: int = _read_u32_be(buf, go + 4)
				for cp: int in range(sc, ec + 1):
					cps[cp] = true
	return cps


func _collect_files_recursive(dir_path: String, exts: Array[String], out_paths: Array[String]) -> void:
	var d: DirAccess = DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var name: String = d.get_next()
	while name != "":
		if name.begins_with("."):
			name = d.get_next()
			continue
		var full: String = dir_path.path_join(name)
		if d.current_is_dir():
			_collect_files_recursive(full, exts, out_paths)
		else:
			for ext: String in exts:
				if name.ends_with(ext):
					out_paths.append(full)
					break
		name = d.get_next()
	d.list_dir_end()


func _scan_string_missing_glyphs(text: String, src: String, cmap: Dictionary, missing: Dictionary) -> void:
	var n: int = text.length()
	for i: int in range(n):
		var cp: int = text.unicode_at(i)
		if cp < 0x20 or cp == 0x7F:
			continue
		if not cmap.has(cp):
			if not missing.has(cp):
				missing[cp] = []
			var lst: Array = missing[cp] as Array
			if lst.size() < 5:
				lst.append("%s (%s)" % [src, text.substr(maxi(0, i - 10), 24).replace("\n", "\\n")])


func _walk_json_glyphs(val: Variant, src: String, cmap: Dictionary, missing: Dictionary) -> void:
	match typeof(val):
		TYPE_STRING:
			_scan_string_missing_glyphs(str(val), src, cmap, missing)
		TYPE_ARRAY:
			for item: Variant in (val as Array):
				_walk_json_glyphs(item, src, cmap, missing)
		TYPE_DICTIONARY:
			var d: Dictionary = val as Dictionary
			for k: Variant in d.keys():
				_walk_json_glyphs(k, src, cmap, missing)
				_walk_json_glyphs(d[k], src, cmap, missing)


func _scan_gd_string_literals(src_path: String, cmap: Dictionary, missing: Dictionary) -> void:
	var txt: String = FileAccess.get_file_as_string(src_path)
	var i: int = 0
	var n: int = txt.length()
	var ln: int = 1
	while i < n:
		var c: String = txt[i]
		if c == "\n":
			ln += 1
			i += 1
		elif c == "#":
			while i < n and txt[i] != "\n":
				i += 1
		elif c == "\"" or c == "'":
			var q: String = c
			var start_ln: int = ln
			var is_triple: bool = (i + 2 < n and txt[i + 1] == q and txt[i + 2] == q)
			if is_triple:
				i += 3
				var start_i: int = i
				while i < n and not (i + 2 < n and txt[i] == q and txt[i + 1] == q and txt[i + 2] == q):
					if txt[i] == "\n":
						ln += 1
					i += 1
				_scan_string_missing_glyphs(txt.substr(start_i, i - start_i), "%s:%d" % [src_path, start_ln], cmap, missing)
				i += 3
			else:
				i += 1
				var seg: String = ""
				while i < n and txt[i] != q and txt[i] != "\n":
					if txt[i] == "\\" and i + 1 < n:
						i += 2
						continue
					seg += txt[i]
					i += 1
				_scan_string_missing_glyphs(seg, "%s:%d" % [src_path, start_ln], cmap, missing)
				i += 1
		else:
			i += 1


func test_09_bundled_font_glyph_coverage_and_cjk_wrap() -> bool:
	var reg_cmap: Dictionary = _parse_otf_cmap(UiTheme.FONT_REGULAR_PATH)
	var bold_cmap: Dictionary = _parse_otf_cmap(UiTheme.FONT_BOLD_PATH)
	assert_true(reg_cmap.size() >= 20000, "NotoSansSC-Regular cmap parsed (%d glyphs)" % reg_cmap.size())
	assert_true(bold_cmap.size() >= 20000, "NotoSansSC-Bold cmap parsed (%d glyphs)" % bold_cmap.size())

	# Intersection of both bundled fonts guarantees zero tofu regardless of weight
	var shared_cmap: Dictionary = {}
	for cp: Variant in reg_cmap.keys():
		if bold_cmap.has(cp):
			shared_cmap[cp] = true

	var missing: Dictionary = {}
	var data_files: Array[String] = []
	_collect_files_recursive("res://data", [".json"], data_files)
	assert_true(data_files.size() >= 15, "scanned >= 15 JSON files in res://data (%d)" % data_files.size())
	for dp: String in data_files:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dp))
		_walk_json_glyphs(parsed, dp, shared_cmap, missing)

	var src_files: Array[String] = []
	_collect_files_recursive("res://src", [".gd", ".tscn"], src_files)
	assert_true(src_files.size() >= 50, "scanned >= 50 source files in res://src (%d)" % src_files.size())
	for sp: String in src_files:
		if sp.ends_with(".gd"):
			_scan_gd_string_literals(sp, shared_cmap, missing)
		else:
			_scan_string_missing_glyphs(FileAccess.get_file_as_string(sp), sp, shared_cmap, missing)

	var report: Array[String] = []
	for cp_var: Variant in missing.keys():
		var cp: int = int(cp_var)
		report.append("U+%04X:%s" % [cp, str(missing[cp_var])])
	assert_eq(missing.size(), 0, "0 missing bundled-font glyphs across all src/ and data/ strings (%s)" % str(report))

	# Verify CJK kinsoku wrapper prevents leading closing punctuation on wrapped lines
	var ui_font: Font = UiTheme.get_ui_font()
	assert_true(ui_font != null, "UiTheme.get_ui_font() loads cleanly")
	if ui_font != null:
		var linyan_line: String = "不是住，老哥。七个日历年，我加起来清醒不到四十八小时。靠的是一口地球造的低温铁棺材、三升液氧和一块快烧干的电池。走出这道铅门，红矮星一次耀斑就能把人烤穿。这颗星给活人的余地——是零。"
		for test_w: float in [600.0, 996.0, 1140.0, 1156.0]:
			var wrapped: String = UiTheme.wrap_cjk_kinsoku(linyan_line, ui_font, 21, test_w)
			var wlines: PackedStringArray = wrapped.split("\n")
			var bad_start: String = ""
			for li: int in range(1, wlines.size()):
				if wlines[li] != "" and UiTheme.CJK_NO_LINE_START.contains(wlines[li][0]):
					bad_start = wlines[li].left(8)
					break
			assert_eq(bad_start, "", "Lin Yan line wrapped at w=%.0f has zero orphan leading punctuation" % test_w)

		var comic_p2: String = "潮汐锁定把整颗行星劈成两半：\n一面赤红炙烤、耀斑横扫，一面蓝黑冰封、永不见日。"
		var wrapped_c: String = UiTheme.wrap_cjk_kinsoku(comic_p2, ui_font, 32, 1130.0)
		var clines: PackedStringArray = wrapped_c.split("\n")
		for li: int in range(clines.size()):
			assert_true(clines[li] == "" or not UiTheme.CJK_NO_LINE_START.contains(clines[li][0]), "CH03 comic panel 2 line %d has no leading closing punctuation" % li)

		# Verify [M] Star Map right-panel static overview has zero orphan leading '。'
		var sm: PrologueStarMapOverlay = PrologueStarMapOverlay.new()
		sm._load_worlds()
		sm._build_ui()
		sm.set_unlocked_flags({
			"m5_complete": true,
			"ch2_venus_complete": true,
			"ch3_proxima_complete": true,
			"ch4_tauceti_complete": true,
			"ch5_teegarden_complete": true,
			"ch6_trappist_complete": true,
			"ch7_lhs1140_complete": true,
			"ch8_toi700_complete": true,
			"ch9_k218b_complete": true,
			"ch10_kepler186_complete": true,
			"ch11_kepler442_complete": true,
			"ch12_kepler452_complete": true,
			"ch13_earth_complete": true,
			"ch14_guichao_named": true,
		})
		sm.open_map()
		for lbl_txt: String in [sm._desc_lbl.text, sm._status_lbl.text]:
			for sl: String in lbl_txt.split("\n"):
				assert_true(sl == "" or not UiTheme.CJK_NO_LINE_START.contains(sl[0]), "Star Map right panel line has zero leading closing punctuation: '%s'" % sl.left(8))
		sm.free()
	return true


func test_10_all_enemies_render_and_ctex_gate() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	assert_true(bool(ctx["core_ok"]) and gd != null, "GameData loaded for All-Enemies Render & .ctex Gate")
	if gd == null:
		return true

	# Load unit_layout.json
	var ul_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json"))
	assert_true(typeof(ul_raw) == TYPE_DICTIONARY, "unit_layout.json parses as Dictionary")
	var unit_layout: Dictionary = ul_raw as Dictionary

	# Collect all .ctex files in .godot/imported
	var imported_dir: DirAccess = DirAccess.open("res://.godot/imported")
	var ctex_files: Array[String] = []
	if imported_dir != null:
		imported_dir.list_dir_begin()
		var fn: String = imported_dir.get_next()
		while fn != "":
			if fn.ends_with(".ctex"):
				ctex_files.append(fn)
			fn = imported_dir.get_next()
		imported_dir.list_dir_end()
	assert_true(ctex_files.size() >= 20, ".godot/imported contains compiled .ctex assets (%d)" % ctex_files.size())

	# 1. Verify 100% of enemies across ALL chapters have ResourceLoader texture, .import, .ctex, and unit_layout bounds
	var enemy_ids: Array[String] = []
	for eid_var: Variant in gd.enemies.keys():
		enemy_ids.append(str(eid_var))
	enemy_ids.sort()
	assert_true(enemy_ids.size() >= 52, "enemies.json defines >= 52 enemies across CH00-CH14 (%d)" % enemy_ids.size())

	for eid: String in enemy_ids:
		var res_path: String = "res://assets/art/units/%s.png" % eid
		var tex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(tex != null and tex.get_size().x > 32.0 and tex.get_size().y > 32.0, "ArtRegistry resolves non-empty enemy texture: %s" % eid)
		if PENDING_STAGE3_ENEMIES.has(eid):
			continue
		assert_true(ResourceLoader.exists(res_path), "enemy texture ResourceLoader.exists: %s" % res_path)
		assert_true(FileAccess.file_exists(res_path + ".import"), "enemy .import sidecar exists: %s" % eid)
		var has_ctex: bool = false
		var ctex_prefix: String = "%s.png-" % eid
		for cf: String in ctex_files:
			if cf.begins_with(ctex_prefix):
				has_ctex = true
				break
		assert_true(has_ctex, "enemy compiled .ctex exists in .godot/imported: %s" % eid)
		assert_true(unit_layout.has(eid), "unit_layout.json contains entry for enemy: %s" % eid)
		if unit_layout.has(eid):
			var uentry: Dictionary = unit_layout[eid] as Dictionary
			assert_true(int(uentry.get("width", 0)) > 64 and int(uentry.get("height", 0)) > 64, "unit_layout valid non-zero bbox for %s" % eid)
			assert_true(float(uentry.get("aspect", 0.0)) > 0.2 and float(uentry.get("foot_row_norm", 0.0)) > 0.5, "unit_layout valid aspect/foot for %s" % eid)

	# 1b. Multi-enemy stagger gate: every >=2-enemy chapter encounter uses distinct columns AND distinct rows
	for pool_dict: Dictionary in [gd.mars_encounters, gd.venus_encounters, gd.proxima_encounters, gd.tauceti_encounters, gd.teegarden_encounters, gd.trappist_encounters, gd.lhs1140_encounters, gd.toi700_encounters, gd.k218b_encounters, gd.kepler186_encounters, gd.kepler442_encounters, gd.kepler452_encounters, gd.earth_final_encounters, gd.homecoming_encounters]:
		for enc_id_var: Variant in pool_dict.keys():
			var enc_d: Dictionary = pool_dict[enc_id_var] as Dictionary
			var elist: Array = enc_d.get("enemies", []) as Array
			if elist.size() < 2:
				continue
			var cols: Dictionary = {}
			var rows: Dictionary = {}
			for e_raw: Variant in elist:
				var et: int = int((e_raw as Dictionary).get("tile", -1))
				cols[et % 6] = true
				rows[int(et / 6)] = true
			assert_eq(cols.size(), elist.size(), "encounter %s multi-enemies occupy distinct columns" % str(enc_id_var))
			assert_eq(rows.size(), elist.size(), "encounter %s multi-enemies occupy distinct rows" % str(enc_id_var))

	# 2. Instantiate real BattleStage for encounters spanning Prologue + Mars S1-S3 + Venus + Proxima + Tau Ceti + Teegarden
	var stage: BattleStage = BattleStage.new()
	stage.size = Vector2(1280.0, 720.0)
	root.add_child(stage)

	var sample_encounters: Array[String] = [
		"z1_riot_pair",
		"m1_sweeper_pair",
		"m2_maintenance",
		"m3_seeder",
		"v1_valve_pair",
		"v2_boss_a1",
		"p3_day_guards",
		"p3_boss_b1",
		"c4_sweepers",
		"c4_boss_c1",
		"t5_patrols",
		"t5_boss_t1",
		"e6_mag_guards",
		"e6_boss_e1",
		"l7_ore_haulers",
		"l7_boss_l1",
		"n8_night_guards",
		"n8_boss_n1",
		"d9_divers",
		"d9_boss_d1",
		"k10_coast_guards",
		"k10_boss_furnace",
		"k11_long_guards",
		"k11_boss_k11",
		"k12_guards",
		"k12_boss_p12",
		"e13_guards",
		"e13_boss_fann",
		"e13_boss_shepherd",
		"h14_boss_keeper",
	]
	for enc_id: String in sample_encounters:
		var eng: BattleEngine = BattleEngine.create_battle(gd, enc_id, "furnace", 41701)
		assert_true(eng != null and eng.state != null, "BattleEngine created for %s" % enc_id)
		stage.sync_from_state(eng.state, false, [], -1, 0, false)
		var alive_enemies: Array[Dictionary] = eng.state.get_alive_enemies()
		assert_true(alive_enemies.size() >= 1, "encounter %s spawns >= 1 enemy" % enc_id)
		for e: Dictionary in alive_enemies:
			var etile: int = int(e.get("tile", -1))
			var tok: UnitToken = stage.get_token_for_tile(etile)
			var eid: String = str(e.get("enemy_id", ""))
			assert_true(tok != null, "BattleStage spawned UnitToken for %s/%s" % [enc_id, eid])
			if tok != null:
				assert_true(tok.visible, "UnitToken visible for %s/%s" % [enc_id, eid])
				assert_true(tok.get_sprite_texture() != null, "UnitToken has non-null sprite texture for %s/%s" % [enc_id, eid])
				assert_true(tok.size.x > 20.0 and tok.size.y > 20.0, "UnitToken has non-zero size for %s/%s" % [enc_id, eid])
				assert_true(tok.scale.x > 0.0 and tok.scale.y > 0.0, "UnitToken has positive scale for %s/%s" % [enc_id, eid])
				assert_true(tok.modulate.a > 0.5, "UnitToken modulate alpha > 0.5 for %s/%s" % [enc_id, eid])
				var mr: Rect2 = tok.get_mesh_global_rect()
				assert_true(mr.size.x > 16.0 and mr.size.y > 16.0, "UnitToken LivingMeshView non-zero rect for %s/%s" % [enc_id, eid])
	stage.free()
	return true


func test_11_puzzle_anti_triviality_gate() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var pd: PrologueData = ctx["pd"] as PrologueData
	assert_true(gd != null and pd != null, "GameData & PrologueData loaded for Puzzle Anti-Triviality Gate")
	if gd == null or pd == null:
		return true

	# (a) Puzzle UI scripts & dialogues must NOT leak literal answer sequences or spoon-feed formulas
	var banned_leaks: Array[String] = [
		"4-2-1",
		"4 - 2 - 1",
		"4-3-2",
		"2-1-3",
		"2 - 1 - 3",
		"3-2-4",
		"D-L-D",
		"先关 C，再开 A",
		"红的是灯",
		"红线→照明",
		"红线接照明",
		"417，你自己的编号",
		"提示：你的编号",
		"左直射 - 中折射 - 右直射",
		"左镜=直射",
		"得用重力来处理",
		"得用动能来处理",
		"得用热能来处理",
		"3-4-2",
		"3 - 4 - 2",
		"X=3",
		"Y=4",
		"Z=2",
		"4-2-3",
		"4 - 2 - 3",
		"A=4",
		"B=2",
		"C=3",
		"2-4-3",
		"2 - 4 - 3",
		"W1=2",
		"W2=4",
		"W3=3",
		"2-3-1",
		"A2/B1/C3",
		"4-1-3",
		"4 - 1 - 3",
		"V1=4",
		"V2=1",
		"V3=3",
		"3-1-2-0",
		"3-1-4-2",
		"3 - 1 - 4 - 2",
		"H=3",
		"C=1",
		"R=4",
		"E=2",
		"3-2-1",
		"3-1-4",
		"3 - 1 - 4",
		"R1=3",
		"R2=1",
		"R3=4",
		"2-4-1-3",
		"2 - 4 - 1 - 3",
		"A=2",
		"B=4",
		"C=1",
		"D=3",
		"2-3-4",
		"2 - 3 - 4",
		"DOME=2",
		"LIST=3",
		"SUN=4",
		"4-3-1",
		"4 - 3 - 1",
		"P=4,",
		" P=4",
		"N=3",
		"G=1",
	]
	var puzzle_scripts: Array[String] = [
		"res://src/prologue/ui/wiring_puzzle_ui.gd",
		"res://src/prologue/ui/terminal_puzzle_ui.gd",
		"res://src/prologue/ui/venus_valve_puzzle_ui.gd",
		"res://src/prologue/ui/proxima_mirror_puzzle_ui.gd",
		"res://src/prologue/ui/tauceti_ballistic_puzzle_ui.gd",
		"res://src/prologue/ui/teegarden_heat_puzzle_ui.gd",
		"res://src/prologue/ui/trappist_antenna_puzzle_ui.gd",
		"res://src/prologue/ui/lhs_counterweight_puzzle_ui.gd",
		"res://src/prologue/ui/toi700_blade_puzzle_ui.gd",
		"res://src/prologue/ui/k218b_biovat_puzzle_ui.gd",
		"res://src/prologue/ui/k186_thermal_puzzle_ui.gd",
		"res://src/prologue/ui/k442_lens_puzzle_ui.gd",
		"res://src/prologue/ui/k452_well_puzzle_ui.gd",
		"res://src/prologue/ui/earth_receiver_puzzle_ui.gd",
		"res://src/prologue/ui/home_beacon_puzzle_ui.gd",
		"res://src/prologue/scenes/prologue_main.gd",
	]
	for sp: String in puzzle_scripts:
		var src: String = FileAccess.get_file_as_string(sp)
		for leak: String in banned_leaks:
			assert_eq(src.contains(leak), false, "puzzle script %s has zero literal leak '%s'" % [sp.get_file(), leak])

	var puzzle_dlgs: Array[String] = [
		"d_p4_wiring_intro", "d_p5_terminal_intro",
		"d_m1_gear", "d_m1_intake", "d_m1_ice", "d_m3_bridge",
		"d_v2_corridor", "d_v2_valves_intro",
		"d_p3_mirror_clue", "d_p3_mirrors_intro",
		"d_c4_deflector_log", "d_c4_puzzle_intro",
		"d_t5_manual", "d_t5_puzzle_intro",
		"d_tp6_geology", "d_tp6_coil_log", "d_tp6_puzzle_intro",
		"d_l7_geology", "d_l7_manual", "d_l7_puzzle_intro",
		"d_n8_windvane", "d_n8_blade_log", "d_n8_puzzle_intro",
		"d_k9_atmo", "d_k9_miao_log", "d_k9_puzzle_intro",
		"d_k10_survey", "d_k10_worker_log", "d_k10_puzzle_intro",
		"d_k11_survey", "d_k11_lens_log", "d_k11_puzzle_intro",
		"d_k12_survey", "d_k12_well_log", "d_k12_puzzle_intro",
		"d_e13_receiver_log", "d_e13_puzzle_intro",
		"d_h14_stele", "d_h14_puzzle_intro",
	]
	for did: String in puzzle_dlgs:
		var dlg: Dictionary = pd.get_dialogue(did)
		for n_raw: Variant in (dlg.get("nodes", []) as Array):
			var txt: String = str((n_raw as Dictionary).get("text", ""))
			for leak: String in banned_leaks:
				assert_eq(txt.contains(leak), false, "dialogue %s has zero literal leak '%s'" % [did, leak])

	# (b) ALL 4 Mars choice puzzles: index 0 is NEVER the winning answer
	var mars_choice_checks: Array[Dictionary] = [
		{ "dlg": "d_m1_gear", "winner": "gravity" },
		{ "dlg": "d_m1_intake", "winner": "kinetic" },
		{ "dlg": "d_m1_ice", "winner": "thermal" },
		{ "dlg": "d_m3_bridge", "winner": "gravity" },
	]
	for mc: Dictionary in mars_choice_checks:
		var did: String = str(mc["dlg"])
		var winner: String = str(mc["winner"])
		var dlg: Dictionary = pd.get_dialogue(did)
		var choices: Array = dlg.get("choices", []) as Array
		assert_true(choices.size() >= 3, "Mars choice puzzle %s has >= 3 choices" % did)
		if not choices.is_empty():
			var idx0_id: String = str((choices[0] as Dictionary).get("id", ""))
			assert_true(idx0_id != winner, "Mars puzzle %s Option #0 ('%s') is NOT the winning answer ('%s')" % [did, idx0_id, winner])
		var found_winner: bool = false
		for ci: int in range(1, choices.size()):
			if str((choices[ci] as Dictionary).get("id", "")) == winner:
				found_winner = true
				break
		assert_true(found_winner, "Mars puzzle %s has winning answer '%s' at index >= 1" % [did, winner])

	# (c) Interactive puzzle UIs: immediate Confirm / spamming index 0 fails, true solution succeeds
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.new_game(41799)

	# 1. P4 Wiring
	var wp: PrologueWiringPuzzle = PrologueWiringPuzzle.new()
	wp._build_ui()
	wp.open_puzzle(st)
	assert_eq(bool(wp.verify_connections().get("ok", true)), false, "Wiring: immediate confirm fails")
	wp.connect_wire("lighting", "red")
	wp.connect_wire("power", "yellow")
	wp.connect_wire("access", "blue")
	assert_eq(bool(wp.verify_connections().get("ok", true)), false, "Wiring: straight top-to-top fails")
	wp.connect_wire("lighting", "yellow")
	wp.connect_wire("power", "blue")
	wp.connect_wire("access", "red")
	assert_true(bool(wp.verify_connections().get("ok", false)), "Wiring: voltage-matched cross-wire succeeds")
	wp.free()

	# 2. P5 Terminal
	var tp: PrologueTerminalPuzzle = PrologueTerminalPuzzle.new()
	tp._build_ui()
	tp.open_terminal(st)
	assert_eq(bool(tp.submit_password().get("ok", true)), false, "Terminal: empty confirm fails")
	assert_eq(bool(tp.submit_password("111").get("ok", true)), false, "Terminal: spamming '1' fails")
	assert_true(bool(tp.submit_password("417").get("ok", false)), "Terminal: deduced '417' succeeds")
	tp.free()

	# 3. CH02 Venus Three-Valve
	var vp: VenusValvePuzzleUI = VenusValvePuzzleUI.new()
	vp._build_ui()
	vp.open_puzzle(st)
	assert_eq(bool(vp.confirm_vent().get("ok", true)), false, "Venus: immediate confirm fails")
	vp.set_valve("A", 0); vp.set_valve("B", 0); vp.set_valve("C", 0)
	assert_eq(bool(vp.confirm_vent().get("ok", true)), false, "Venus: spamming index 0 fails")
	vp.set_valve("A", 3); vp.set_valve("B", 1); vp.set_valve("C", 2)
	assert_true(bool(vp.confirm_vent().get("ok", false)), "Venus: deduced (3,1,2) succeeds")
	vp.free()

	# 4. CH03 Proxima Mirror
	var mp: ProximaMirrorPuzzleUI = ProximaMirrorPuzzleUI.new()
	mp._build_ui()
	mp.open_puzzle(st)
	assert_eq(bool(mp.confirm_alignment().get("ok", true)), false, "Proxima: immediate confirm fails")
	mp.set_mirror("L", 0); mp.set_mirror("M", 0); mp.set_mirror("R", 0)
	assert_eq(bool(mp.confirm_alignment().get("ok", true)), false, "Proxima: spamming index 0 fails")
	mp.set_mirror("L", 3); mp.set_mirror("M", 2); mp.set_mirror("R", 1)
	assert_true(bool(mp.confirm_alignment().get("ok", false)), "Proxima: deduced (3,2,1) succeeds")
	mp.free()

	# 5. CH04 Tau Ceti Ballistic
	var bp: TaucetiBallisticPuzzleUI = TaucetiBallisticPuzzleUI.new()
	bp._build_ui()
	bp.open_puzzle(st)
	assert_eq(bool(bp.confirm_launch().get("ok", true)), false, "TauCeti: immediate launch fails")
	bp.set_deflector("D1", 1); bp.set_deflector("D2", 1); bp.set_deflector("D3", 1)
	assert_eq(bool(bp.confirm_launch().get("ok", true)), false, "TauCeti: spamming index 0 (1,1,1) fails")
	bp.set_deflector("D1", 3); bp.set_deflector("D2", 2); bp.set_deflector("D3", 4)
	assert_true(bool(bp.confirm_launch().get("ok", false)), "TauCeti: deduced (3,2,4) succeeds")
	bp.free()

	# 6. CH05 Teegarden Heat-Exchange
	var hp: TeegardenHeatPuzzleUI = TeegardenHeatPuzzleUI.new()
	hp._build_ui()
	hp.open_puzzle(st)
	assert_eq(bool(hp.confirm_loop().get("ok", true)), false, "Teegarden: immediate confirm fails")
	hp.set_valve("HF", 1); hp.set_valve("CL", 1); hp.set_valve("BP", 1)
	assert_eq(bool(hp.confirm_loop().get("ok", true)), false, "Teegarden: spamming index 0 (1,1,1) fails")
	hp.set_valve("HF", 4); hp.set_valve("CL", 3); hp.set_valve("BP", 2)
	assert_true(bool(hp.confirm_loop().get("ok", false)), "Teegarden: deduced (4,3,2) succeeds")
	hp.free()

	# 7. CH06 TRAPPIST-1e Magnetosphere Antenna
	var ap: TrappistAntennaPuzzleUI = TrappistAntennaPuzzleUI.new()
	ap._build_ui()
	ap.open_puzzle(st)
	assert_eq(bool(ap.confirm_alignment().get("ok", true)), false, "TRAPPIST-1e: immediate confirm fails")
	ap.set_coil("X", 1); ap.set_coil("Y", 1); ap.set_coil("Z", 1)
	assert_eq(bool(ap.confirm_alignment().get("ok", true)), false, "TRAPPIST-1e: spamming index 0 (1,1,1) fails")
	ap.set_coil("X", 4); ap.set_coil("Y", 3); ap.set_coil("Z", 2)
	assert_eq(bool(ap.confirm_alignment().get("ok", true)), false, "TRAPPIST-1e: decoy (4,3,2) fails")
	ap.set_coil("X", 3); ap.set_coil("Y", 4); ap.set_coil("Z", 2)
	assert_true(bool(ap.confirm_alignment().get("ok", false)), "TRAPPIST-1e: deduced (3,4,2) succeeds")
	ap.free()

	# 8. CH07 LHS 1140 b Counterweight Lift
	var cw: LhsCounterweightPuzzleUI = LhsCounterweightPuzzleUI.new()
	cw._build_ui()
	cw.open_puzzle(st)
	assert_eq(bool(cw.confirm_balance().get("ok", true)), false, "LHS 1140 b: immediate confirm fails")
	cw.set_weight("A", 1); cw.set_weight("B", 1); cw.set_weight("C", 1)
	assert_eq(bool(cw.confirm_balance().get("ok", true)), false, "LHS 1140 b: spamming index 0 (1,1,1) fails")
	cw.set_weight("A", 3); cw.set_weight("B", 3); cw.set_weight("C", 4)
	assert_eq(bool(cw.confirm_balance().get("ok", true)), false, "LHS 1140 b: static-load decoy (3,3,4) fails")
	cw.reset_weights()
	assert_eq(int(cw._weights.get("B", 0)), 4, "LHS 1140 b: Reset restores initial counterweights")
	cw.set_weight("A", 4); cw.set_weight("B", 2); cw.set_weight("C", 3)
	assert_true(bool(cw.confirm_balance().get("ok", false)), "LHS 1140 b: deduced (4,2,3) succeeds")
	cw.free()

	# 9. CH08 TOI-700 d Wind-Band Turbine Blades
	var tb: Toi700BladePuzzleUI = Toi700BladePuzzleUI.new()
	tb._build_ui()
	tb.open_puzzle(st)
	assert_eq(bool(tb.confirm_alignment().get("ok", true)), false, "TOI-700 d: immediate confirm fails")
	tb.set_blade("W1", 1); tb.set_blade("W2", 1); tb.set_blade("W3", 1)
	assert_eq(bool(tb.confirm_alignment().get("ok", true)), false, "TOI-700 d: spamming index 0 (1,1,1) fails")
	tb.set_blade("W1", 3); tb.set_blade("W2", 3); tb.set_blade("W3", 4)
	assert_eq(bool(tb.confirm_alignment().get("ok", true)), false, "TOI-700 d: pressure+rpm flutter decoy (3,3,4) fails")
	tb.reset_blades()
	assert_eq(int(tb._blades.get("W1", 0)), 4, "TOI-700 d: Reset restores initial blade pitch")
	tb.set_blade("W1", 2); tb.set_blade("W2", 4); tb.set_blade("W3", 3)
	assert_true(bool(tb.confirm_alignment().get("ok", false)), "TOI-700 d: deduced (2,4,3) succeeds")
	tb.free()

	# 10. CH09 K2-18b Three-Biovat Coupled Mix
	var bv: K218bBiovatPuzzleUI = K218bBiovatPuzzleUI.new()
	bv._build_ui()
	bv.open_puzzle(st)
	assert_eq(bool(bv.confirm_mix().get("ok", true)), false, "K2-18b: immediate confirm fails")
	bv.set_vat("V1", 1); bv.set_vat("V2", 1); bv.set_vat("V3", 1)
	assert_eq(bool(bv.confirm_mix().get("ok", true)), false, "K2-18b: spamming all-1s (1,1,1) fails")
	bv.set_vat("V1", 3); bv.set_vat("V2", 4); bv.set_vat("V3", 2)
	assert_eq(bool(bv.confirm_mix().get("ok", true)), false, "K2-18b: dual-green osmotic decoy (3,4,2) fails")
	bv.reset_vats()
	assert_eq(int(bv._vats.get("V2", 0)), 3, "K2-18b: Reset restores initial vat levels")
	bv.set_vat("V1", 4); bv.set_vat("V2", 1); bv.set_vat("V3", 3)
	assert_true(bool(bv.confirm_mix().get("ok", false)), "K2-18b: deduced (4,1,3) succeeds")
	bv.free()

	# 11. CH10 Kepler-186f Four-Valve Thermal Loop
	var tl: K186ThermalPuzzleUI = K186ThermalPuzzleUI.new()
	tl._build_ui()
	tl.open_puzzle(st)
	assert_eq(bool(tl.confirm_loop().get("ok", true)), false, "Kepler-186f: immediate confirm fails")
	tl.set_valve("H", 1); tl.set_valve("C", 1); tl.set_valve("R", 1); tl.set_valve("E", 1)
	assert_eq(bool(tl.confirm_loop().get("ok", true)), false, "Kepler-186f: spamming all-1s (1,1,1,1) fails")
	tl.set_valve("H", 4); tl.set_valve("C", 1); tl.set_valve("R", 3); tl.set_valve("E", 1)
	assert_eq(bool(tl.confirm_loop().get("ok", true)), false, "Kepler-186f: triple-green overflow decoy (4,1,3,1) fails")
	tl.reset_valves()
	assert_eq(int(tl._valves.get("C", 0)), 4, "Kepler-186f: Reset restores initial valve notches")
	tl.set_valve("H", 3); tl.set_valve("C", 1); tl.set_valve("R", 4); tl.set_valve("E", 2)
	assert_true(bool(tl.confirm_loop().get("ok", false)), "Kepler-186f: deduced (3,1,4,2) succeeds")
	tl.free()

	# 12. CH11 Kepler-442b Three-Ring Gravitational Lens Focus
	var gl: K442LensPuzzleUI = K442LensPuzzleUI.new()
	gl._build_ui()
	gl.open_puzzle(st)
	assert_eq(bool(gl.confirm_focus().get("ok", true)), false, "Kepler-442b: immediate confirm fails")
	gl.set_ring("R1", 1); gl.set_ring("R2", 1); gl.set_ring("R3", 1)
	assert_eq(bool(gl.confirm_focus().get("ok", true)), false, "Kepler-442b: spamming all-1s (1,1,1) fails")
	gl.set_ring("R1", 2); gl.set_ring("R2", 2); gl.set_ring("R3", 3)
	assert_eq(bool(gl.confirm_focus().get("ok", true)), false, "Kepler-442b: dual-green shear decoy (2,2,3) fails")
	gl.set_ring("R1", 1); gl.set_ring("R2", 3); gl.set_ring("R3", 2)
	assert_eq(bool(gl.confirm_focus().get("ok", true)), false, "Kepler-442b: dual-green shear decoy (1,3,2) fails")
	gl.reset_rings()
	assert_eq(int(gl._rings.get("R1", 0)), 4, "Kepler-442b: Reset restores initial lens ring positions")
	gl.set_ring("R1", 3); gl.set_ring("R2", 1); gl.set_ring("R3", 4)
	assert_true(bool(gl.confirm_focus().get("ok", false)), "Kepler-442b: deduced (3,1,4) succeeds")
	gl.free()

	# 13. CH12 Kepler-452b Phase Well Four-Channel Harmonic Analyzer
	var kw: K452WellPuzzleUI = K452WellPuzzleUI.new()
	kw._build_ui()
	kw.open_puzzle(st)
	assert_eq(bool(kw.confirm_harmonics().get("ok", true)), false, "Kepler-452b: immediate confirm fails")
	kw.set_channel("A", 1); kw.set_channel("B", 1); kw.set_channel("C", 1); kw.set_channel("D", 1)
	assert_eq(bool(kw.confirm_harmonics().get("ok", true)), false, "Kepler-452b: spamming all-1s (1,1,1,1) fails")
	kw.set_channel("A", 1); kw.set_channel("B", 4); kw.set_channel("C", 2); kw.set_channel("D", 4)
	assert_eq(bool(kw.confirm_harmonics().get("ok", true)), false, "Kepler-452b: triple-green recoil decoy (1,4,2,4) fails")
	kw.reset_channels()
	assert_eq(int(kw._channels.get("A", 0)), 4, "Kepler-452b: Reset restores initial channel notches")
	kw.set_channel("A", 2); kw.set_channel("B", 4); kw.set_channel("C", 1); kw.set_channel("D", 3)
	assert_true(bool(kw.confirm_harmonics().get("ok", false)), "Kepler-452b: deduced (2,4,1,3) succeeds")
	kw.free()

	# 14. CH13 Earth Return Receiver Anti-Phase 3-Node Override
	var er: EarthReceiverPuzzleUI = EarthReceiverPuzzleUI.new()
	er._build_ui()
	er.open_puzzle(st)
	assert_eq(bool(er.confirm_release().get("ok", true)), false, "Earth Return: immediate confirm fails")
	er.set_node("DOME", 1); er.set_node("LIST", 1); er.set_node("SUN", 1)
	assert_eq(bool(er.confirm_release().get("ok", true)), false, "Earth Return: spamming all-1s (1,1,1) fails")
	er.set_node("DOME", 3); er.set_node("LIST", 3); er.set_node("SUN", 3)
	assert_eq(bool(er.confirm_release().get("ok", true)), false, "Earth Return: dual-green decoy (3,3,3) fails")
	er.set_node("DOME", 4); er.set_node("LIST", 3); er.set_node("SUN", 2)
	assert_eq(bool(er.confirm_release().get("ok", true)), false, "Earth Return: dual-green decoy (4,3,2) fails")
	er.reset_nodes()
	assert_eq(int(er._nodes.get("DOME", 0)), 4, "Earth Return: Reset restores initial node notches")
	er.set_node("DOME", 2); er.set_node("LIST", 3); er.set_node("SUN", 4)
	assert_true(bool(er.confirm_release().get("ok", false)), "Earth Return: deduced (2,3,4) succeeds")
	er.free()

	# 15. CH14 Homecoming Migration Beacon Three-Ring Console
	var hb: HomeBeaconPuzzleUI = HomeBeaconPuzzleUI.new()
	hb._build_ui()
	hb.open_puzzle(st)
	assert_eq(bool(hb.confirm_beacon().get("ok", true)), false, "Homecoming: immediate confirm fails")
	hb.set_ring("P", 1); hb.set_ring("N", 1); hb.set_ring("G", 1)
	assert_eq(bool(hb.confirm_beacon().get("ok", true)), false, "Homecoming: spamming all-1s (1,1,1) fails")
	hb.set_ring("P", 2); hb.set_ring("N", 2); hb.set_ring("G", 4)
	assert_eq(bool(hb.confirm_beacon().get("ok", true)), false, "Homecoming: dual-green list-lock decoy (2,2,4) fails")
	hb.set_ring("P", 3); hb.set_ring("N", 4); hb.set_ring("G", 1)
	assert_eq(bool(hb.confirm_beacon().get("ok", true)), false, "Homecoming: dual-green decoy (3,4,1) fails")
	hb.reset_rings()
	assert_eq(int(hb._rings.get("G", 0)), 4, "Homecoming: Reset restores initial ring positions")
	hb.set_ring("P", 4); hb.set_ring("N", 3); hb.set_ring("G", 1)
	assert_true(bool(hb.confirm_beacon().get("ok", false)), "Homecoming: deduced (4,3,1) succeeds")
	hb.free()

	st.free()
	return true
