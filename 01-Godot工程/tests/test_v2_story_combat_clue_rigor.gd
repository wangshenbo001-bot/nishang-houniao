extends SceneTree
## Wave 4D Forensic Audit Regression Suite:
##   Pillar 1: Clue reachability, semantic CAUSAL_EDGES triangles, 5-tier epistemic gate (CH00-CH14)
##   Pillar 2: Crew chronology (Lin Yan >= CH03), Star Map backtracking monotonicity, TOI-700d vs Kepler-442b harmony, zero draft leaks
##   Pillar 3: 6x3 displacement invariants (2-tile bosses, gravity_well, anchor_self, multi-enemy gather),
##             boss_fann custom-30-card anti-softlock (both inverse_entropy & 3000 shield-break across all ops),
##             dual-temp thermal_shock (both orders), corrode vs mechanical (bio + rad), EM chain_count,
##             turn_reserve_bonus reset, fission_double overflow cap, 192-card execution sanity sweep
##   Add-on A: Commercial licensing & legacy BGM SHA-256 ban
##   Add-on B: R2 GPU pixel polish (PreBattleLoadoutUI L-bracket non-intersection, FannedHand 8-card span, SkillTree hex label clearance)

var passed: int = 0
var failed: int = 0

const LEGACY_TRIAL_BGM_SHA256: Dictionary = {
	"res://assets/audio/bgm/main_bgm.ogg": "bc55920f0f89756c269cbcefdff23ca3b7fdfc4448bb42ce2ce51a0929a99554",
	"res://assets/audio/bgm/planet_ambient.ogg": "185b4ed337eabd029283f975fc46755672083079ee67315904d5fb64d23e9058",
	"res://assets/audio/bgm/intro_bgm.wav": "8d11a031bd81f5503b9b9693004959171ede9fdb6a2302395430dd40721611d1",
}


func _initialize() -> void:
	await _run_all()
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


func _sha256_file(res_path: String) -> String:
	var f: FileAccess = FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return ""
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	while f.get_position() < f.get_length():
		var chunk: PackedByteArray = f.get_buffer(65536)
		if chunk.is_empty():
			break
		ctx.update(chunk)
	f.close()
	return ctx.finish().hex_encode()


func _make_card_inst(card_id: String, inst_id: int) -> CardInstance:
	return CardInstance.new(inst_id, card_id)


func _make_battle(gd: GameData, enc_id: String, elems: Array[String], seed_val: int, deck_ov: Array = []) -> BattleEngine:
	var core_id: String = str(gd.starter_cores.keys()[0]) if not gd.starter_cores.is_empty() else "core_kinetic"
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, enc_id, core_id, seed_val, deck_ov, [],
		{ "equipped_elements": elems, "ep_max_override": 12 }
	)
	return eng


func _run_all() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader loads all v2 data")
	if not bool(loaded.get("ok", false)):
		return
	var gd: GameData = loaded["data"] as GameData
	var p_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(p_res.get("ok", false)), "PrologueData loads all prologue data")
	var p_data: PrologueData = p_res.get("data") as PrologueData
	var ont_res: Dictionary = OntologyRegistry.load_all()
	assert_true(bool(ont_res.get("ok", false)), "OntologyRegistry loads cleanly")
	var ont: OntologyRegistry = ont_res.get("registry") as OntologyRegistry

	# Pillar 1
	_test_pillar1_clues_and_epistemic(p_data, ont)

	# Pillar 2
	await _test_pillar2_story_chronology_backtracking_and_lore(gd, p_data)

	# Pillar 3
	_test_pillar3_displacement_invariants(gd)
	_test_pillar3_boss_fann_anti_softlock(gd)
	_test_pillar3_mechanics_and_192_card_sweep(gd)

	# Commercial Compliance & Legacy BGM Ban
	await _test_commercial_compliance_and_bgm_ban()

	# R2 GPU Pixel Polish
	await _test_r2_gpu_pixel_polish(gd, p_data)

	ArtRegistry.clear_cache()
	CommercialUiTheme.clear_v2_cache()
	UnitToken.clear_shared_mesh()


# ============================================================================
# PILLAR 1: CLUE REACHABILITY, CAUSAL GRAPH SEMANTIC RIGOR, 5-TIER EPISTEMIC GATE
# ============================================================================
func _test_pillar1_clues_and_epistemic(p_data: PrologueData, ont: OntologyRegistry) -> void:
	# 1.1 All 12 clues exist and have valid speaker memos
	assert_eq(p_data.clues.size(), 12, "P1: 12 clues defined in clues.json")
	var clue_ids: Dictionary = {}
	for cid: String in p_data.clues.keys():
		clue_ids[cid] = true
		assert_true(PrologueClueBoard.SPEAKER_MEMO_QUOTES.has(cid), "P1: memo quote exists for %s" % cid)
	assert_true(str(PrologueClueBoard.SPEAKER_MEMO_QUOTES.get("C03", "")).begins_with("418："), "P1: C03 memo attributed to 418 (present in p1_pipe)")

	# 1.2 Every clue C01..C12 is granted by at least one dialogue/hotspot/battle/config/event source
	var granted: Dictionary = {}
	var scan_paths: Array[String] = [
		"res://data/prologue/dialogues.json",
		"res://data/prologue/areas.json",
		"res://data/prologue/battles.json",
		"res://data/prologue/config.json",
		"res://data/prologue/events.json",
	]
	for sp: String in scan_paths:
		var txt: String = FileAccess.get_file_as_string(sp)
		for cid: String in clue_ids.keys():
			if txt.find("\"%s\"" % cid) >= 0:
				granted[cid] = true
	for cid: String in clue_ids.keys():
		assert_true(granted.has(cid), "P1: clue %s is reachable from prologue data sources" % cid)

	# 1.3 CAUSAL_EDGES semantic & graph integrity: valid endpoints, no self-loops/duplicates, every S01..S04 forms a closed triangle
	var edge_set: Dictionary = {}
	for e: Dictionary in PrologueClueBoard.CAUSAL_EDGES:
		var a: String = str(e.get("from", ""))
		var b: String = str(e.get("to", ""))
		var lbl: String = str(e.get("label", ""))
		assert_true(clue_ids.has(a) and clue_ids.has(b), "P1: causal edge %s->%s valid endpoints" % [a, b])
		assert_true(a != b, "P1: causal edge %s->%s non-self-loop" % [a, b])
		assert_true(lbl.length() >= 4, "P1: causal edge %s->%s has descriptive label" % [a, b])
		var key: String = ("%s|%s" % [a, b]) if a < b else ("%s|%s" % [b, a])
		assert_true(not edge_set.has(key), "P1: no duplicate causal edge %s" % key)
		edge_set[key] = lbl
	assert_eq(p_data.synth_recipes.size(), 4, "P1: 4 synthesis recipes S01..S04")
	for sid: String in p_data.synth_recipes.keys():
		var sdef: Dictionary = p_data.synth_recipes[sid] as Dictionary
		var req: Array = sdef.get("requires", []) as Array
		assert_eq(req.size(), 3, "P1: synth %s requires 3 clues" % sid)
		for i: int in range(req.size()):
			for j: int in range(i + 1, req.size()):
				var u: String = str(req[i])
				var v: String = str(req[j])
				var k: String = ("%s|%s" % [u, v]) if u < v else ("%s|%s" % [v, u])
				assert_true(edge_set.has(k), "P1: synth %s triangle edge %s exists in CAUSAL_EDGES" % [sid, k])

	# 1.4 5-tier Epistemic Gate across ALL 15 chapters (CH00..CH14) — zero future spoilers!
	for ch: int in range(0, 15):
		var clusters: Array[Dictionary] = PrologueClueBoard.get_epistemic_cluster_summaries(ch)
		assert_eq(clusters.size(), 4, "P1: CH%02d returns 4 epistemic clusters" % ch)
		var combined: String = PrologueClueBoard.get_current_epistemic_synthesis_text(ch, ["S01", "S02", "S03", "S04"])
		for cl: Dictionary in clusters:
			combined += "\n" + str(cl.get("title", "")) + " " + str(cl.get("summary", ""))
		var viols: Array[String] = ont.validate_text_spoiler_gate(combined, ch, true)
		assert_eq(viols.size(), 0, "P1: CH%02d ClueBoard epistemic text zero spoiler leaks (%s)" % [ch, str(viols)])
		if ch < 8:
			assert_true(combined.find("13颗") < 0 and combined.find("第13颗") < 0 and combined.find("第 13 颗") < 0, "P1: CH%02d does not leak 13th planet" % ch)
		if ch < 12:
			assert_true(combined.find("井主") < 0 and combined.find("永生") < 0, "P1: CH%02d does not leak well-master / immortality" % ch)
		if ch < 13:
			assert_true(combined.find("隐藏之王") < 0, "P1: CH%02d does not leak hidden king" % ch)


# ============================================================================
# PILLAR 2: CREW CHRONOLOGY (LIN YAN >= CH03), BACKTRACKING, LORE HARMONY
# ============================================================================
func _test_pillar2_story_chronology_backtracking_and_lore(gd: GameData, _p_data: PrologueData) -> void:
	# 2.1 Crew Side Quests: every quest or stage referencing Lin Yan MUST require ch >= 3 or ch3_linyan_rescued
	var cq_all: Array[Dictionary] = WorldExpansionRegistry.get_all_crew_quests()
	assert_true(cq_all.size() >= 6, "P2: crew_side_quests loaded")
	for q: Dictionary in cq_all:
		var qid: String = str(q.get("id", ""))
		var q_flag: String = str(q.get("requires_flag", ""))
		var stages: Array = q.get("stages", []) as Array
		var min_stage_ch: int = 99
		for st_v: Variant in stages:
			min_stage_ch = mini(min_stage_ch, int(roundf(float((st_v as Dictionary).get("chapter_num", 0)))))
		if str(q.get("crew_id", "")) == "linyan" or str(q.get("crew_name", "")).find("林砚") >= 0:
			assert_true(min_stage_ch >= 3, "P2: Lin Yan quest %s gated >= CH03 (got %d)" % [qid, min_stage_ch])
		for s_idx: int in range(stages.size()):
			var st: Dictionary = stages[s_idx] as Dictionary
			var st_txt: String = JSON.stringify(st)
			var st_ch: int = int(roundf(float(st.get("chapter_num", 0))))
			if st_txt.find("林砚") >= 0:
				var s_flag: String = str(st.get("requires_flag", q_flag))
				assert_true(st_ch >= 4 or s_flag == "ch3_linyan_rescued" or q_flag == "ch3_linyan_rescued" or q_flag == "ch3_proxima_complete",
					"P2: quest %s stage %d mentions Lin Yan and is gated by >=CH04 or ch3_linyan_rescued" % [qid, s_idx])

	# 2.2 Runtime WorldExpansionRegistry gating blocks Lin Yan stages before ch3_linyan_rescued and allows after
	var ps_pre: PrologueStateManager = PrologueStateManager.new()
	ps_pre.current_area = "proxima_wild"
	ps_pre.set_flag("ch3_proxima_started", true)
	assert_true(not WorldExpansionRegistry.is_story_flag_satisfied(ps_pre, "ch3_linyan_rescued"), "P2: ch3_linyan_rescued false before rescue")
	var chk_blocked: Dictionary = WorldExpansionRegistry.can_trigger_crew_quest_stage(ps_pre, "cq_miao_cryo_heartbeat", 1, 3, true)
	assert_true(not bool(chk_blocked.get("ok", false)), "P2: Miao cryo heartbeat stage 1 blocked before Lin Yan rescue")
	ps_pre.set_flag("ch3_linyan_rescued", true)
	assert_true(WorldExpansionRegistry.is_story_flag_satisfied(ps_pre, "ch3_linyan_rescued"), "P2: ch3_linyan_rescued true after rescue")
	var chk_ok: Dictionary = WorldExpansionRegistry.can_trigger_crew_quest_stage(ps_pre, "cq_miao_cryo_heartbeat", 1, 3, true)
	assert_true(bool(chk_ok.get("ok", false)), "P2: Miao cryo heartbeat stage 1 unlocks after Lin Yan rescue")

	# 2.3 MatrixDuelView & MinigameArcadeHub strictly hide/block Lin Yan before CH03 rescue
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var hub: MinigameArcadeHub = MinigameArcadeHub.new()
	vp.add_child(hub)
	await process_frame
	hub.open_hub("mars", "", 1, false)
	await process_frame
	var avail_ch1: Array[String] = hub._matrix_view.get_available_opponent_ids()
	assert_true(not avail_ch1.has("linyan"), "P2: MatrixDuel hides Lin Yan in CH01 before rescue")
	hub._matrix_view.start_session("linyan", "standard", hub.sfx)
	assert_true(hub._matrix_view._opponent_id != "linyan", "P2: MatrixDuel blocks starting session vs locked Lin Yan")
	hub.open_hub("proxima_b", "", 3, true)
	await process_frame
	var avail_ch3: Array[String] = hub._matrix_view.get_available_opponent_ids()
	assert_true(avail_ch3.has("linyan"), "P2: MatrixDuel unlocks Lin Yan in CH03 after rescue")

	# 2.4 CrewCommissionUI masks Lin Yan commission details before CH03
	var cc_ui: CrewCommissionUI = CrewCommissionUI.new()
	vp.add_child(cc_ui)
	var ps_ch1: PrologueStateManager = PrologueStateManager.new()
	ps_ch1.current_area = "m1_sand"
	ps_ch1.set_flag("mars_chapter_started", true)
	cc_ui.open_commissions(ps_ch1, gd, 1)
	await process_frame
	var cc_texts: String = ""
	for n: Node in cc_ui.find_children("*", "Label", true, false):
		cc_texts += (n as Label).text + "\n"
	assert_true(cc_texts.find("林砚") < 0, "P2: CrewCommissionUI masks Lin Yan name in CH01")
	assert_true(cc_texts.find("待入队船员") >= 0, "P2: CrewCommissionUI shows redacted pending crew label in CH01")
	vp.queue_free()
	await process_frame

	# 2.5 Backtracking chapter-inference monotonicity
	var ps_bt: PrologueStateManager = PrologueStateManager.new()
	ps_bt.set_flag("ch10_kepler186_started", true)
	ps_bt.current_area = "m1_sand"
	assert_true(V2MetaUiChrome.infer_chapter_num(ps_bt) >= 10, "P2: CH10 player backtracking to Mars keeps inferred chapter >= 10")
	ps_bt.current_area = "p1_pipe"
	assert_true(V2MetaUiChrome.infer_chapter_num(ps_bt) >= 10, "P2: CH10 player backtracking to Earth keeps inferred chapter >= 10")
	ps_bt.current_area = "toi700_wild"
	assert_true(V2MetaUiChrome.infer_chapter_num(ps_bt) >= 10, "P2: CH10 player visiting wild sector keeps inferred chapter >= 10")
	ps_bt.set_flag("ch14_homecoming_started", true)
	ps_bt.current_area = "venus_cloud"
	assert_eq(V2MetaUiChrome.infer_chapter_num(ps_bt), 14, "P2: CH14 player backtracking to Venus keeps inferred chapter == 14")

	ps_pre.free()
	ps_ch1.free()
	ps_bt.free()
	# 2.6 Pink-Purple Planet (TOI-700 d) vs Kepler-442b distinct lore harmony
	var pm_raw: String = FileAccess.get_file_as_string("res://data/planet_materials.json")
	var pm_data: Dictionary = JSON.parse_string(pm_raw) as Dictionary
	var planets_list: Array = pm_data.get("materials", []) as Array
	var toi_str: String = ""
	var k442_str: String = ""
	for pl: Variant in planets_list:
		var pd: Dictionary = pl as Dictionary
		if str(pd.get("planet_id", "")) == "toi_700_d":
			toi_str = JSON.stringify(pd)
		elif str(pd.get("planet_id", "")) == "kepler_442b":
			k442_str = JSON.stringify(pd)
	assert_true(toi_str.find("极光") >= 0 or toi_str.find("粉紫") >= 0, "P2: TOI-700 d specialty material present")
	assert_true(k442_str.find("粉紫") < 0, "P2: Kepler-442b has zero conflicting Pink-Purple phrasing")
	var sw_raw: String = FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")
	assert_true(sw_raw.find("冷绿极光") < 0, "P2: star_worlds.json TOI-700 d aurora aligned (no 冷绿极光)")
	var we_raw: String = FileAccess.get_file_as_string("res://data/wild_expeditions.json")
	var we_data: Dictionary = JSON.parse_string(we_raw) as Dictionary
	for sec_v: Variant in (we_data.get("sectors", []) as Array):
		var sd: Dictionary = sec_v as Dictionary
		if str(sd.get("id", "")) == "k442_wild":
			assert_true(JSON.stringify(sd).find("粉紫") < 0, "P2: k442_wild sector has zero conflicting Pink-Purple phrasing")

	# 2.7 Zero banned draft terms / left-arm / 26yo leaks across core narrative JSONs
	var banned_terms: Array[String] = ["先遣队", "第一批", "哈尔登·沃斯", "外星文明", "先遣回收", "左臂义体", "左义臂"]
	var narrative_files: Array[String] = [
		"res://data/prologue/dialogues.json",
		"res://data/prologue/clues.json",
		"res://data/prologue/star_worlds.json",
		"res://data/crew_side_quests.json",
		"res://data/merchant_catalog.json",
		"res://data/planet_materials.json",
		"res://data/wild_expeditions.json",
	]
	for nf: String in narrative_files:
		var txt: String = FileAccess.get_file_as_string(nf)
		for term: String in banned_terms:
			assert_true(txt.find(term) < 0, "P2: %s contains zero banned term '%s'" % [nf, term])


# ============================================================================
# PILLAR 3A: 6x3 DISPLACEMENT INVARIANTS (2-TILE BOSS, GRAVITY WELL, ANCHOR, MULTI-ENEMY)
# ============================================================================
func _assert_grid_invariants(st: BattleState, label: String) -> void:
	var occ: Dictionary = {}
	var grid_w: int = maxi(6, st.grid_width)
	var grid_sz: int = maxi(grid_w, st.grid_size)
	assert_true(st.player_tile >= 0 and st.player_tile < grid_sz, "%s: player in 0..%d" % [label, grid_sz - 1])
	occ[st.player_tile] = "player"
	for e: Dictionary in st.enemies:
		if not bool(e.get("alive", true)):
			continue
		var t: int = int(e.get("tile", 0))
		var sz: int = maxi(1, int(e.get("size_tiles", 1)))
		var row_x: int = posmod(t, grid_w)
		assert_true(t >= 0 and t < grid_sz and row_x + sz - 1 < grid_w, "%s: enemy %s footprint [%d..%d] in row bounds" % [label, str(e.get("id", "")), t, t + sz - 1])
		for k: int in range(sz):
			var cell: int = t + k
			assert_true(not occ.has(cell), "%s: zero stacking on tile %d (had %s vs %s)" % [label, cell, str(occ.get(cell, "")), str(e.get("id", ""))])
			occ[cell] = str(e.get("id", ""))


func _test_pillar3_displacement_invariants(gd: GameData) -> void:
	var eng: BattleEngine = _make_battle(gd, "e13_boss_fann", ["kinetic", "gravity", "electromagnetic"], 42)
	eng.start_turn()
	var st: BattleState = eng.state
	var boss: Dictionary = st.enemies[0]
	var dummy_card: CardInstance = _make_card_inst("kinetic_jab", 9010)
	boss["size_tiles"] = 2
	boss["tile"] = 4 # footprint [4, 5]
	st.player_tile = 1
	_assert_grid_invariants(st, "P3A: initial 2-tile boss")

	# swap_pos must NOT split or illegally swap with 2-tile boss
	eng._execute_swap_pos({ "op": "swap_pos" }, { "card": dummy_card }, int(boss["uid"]))
	assert_eq(int(boss["tile"]), 4, "P3A: swap_pos refuses 2-tile boss")
	assert_eq(st.player_tile, 1, "P3A: player stays at 1 when swap_pos targets 2-tile boss")
	_assert_grid_invariants(st, "P3A: after swap_pos vs 2-tile boss")

	# swap_pos must respect player anchor_self
	boss["size_tiles"] = 1
	boss["tile"] = 4
	st.player_statuses["anchor_self"] = { "turns": 1, "stacks": 1 }
	eng._execute_swap_pos({ "op": "swap_pos" }, { "card": dummy_card }, int(boss["uid"]))
	assert_eq(st.player_tile, 1, "P3A: swap_pos respects player anchor_self")
	assert_eq(int(boss["tile"]), 4, "P3A: enemy stays when player has anchor_self")

	# swap_pos must respect enemy gravity_well
	st.player_statuses.erase("anchor_self")
	st.tile_effects[4] = { "type": "gravity_well", "anchor": true, "turns": 2 }
	eng._execute_swap_pos({ "op": "swap_pos" }, { "card": dummy_card }, int(boss["uid"]))
	assert_eq(int(boss["tile"]), 4, "P3A: swap_pos respects enemy rooted in gravity_well")
	st.tile_effects[4] = {}

	# swap_pos succeeds cleanly for 1-tile unrooted enemy
	eng._execute_swap_pos({ "op": "swap_pos" }, { "card": dummy_card }, int(boss["uid"]))
	assert_eq(st.player_tile, 4, "P3A: swap_pos swaps player to 4")
	assert_eq(int(boss["tile"]), 1, "P3A: swap_pos swaps 1-tile enemy to 1")
	_assert_grid_invariants(st, "P3A: after valid swap_pos")

	# Multi-enemy gather_enemies with center occupied by player + one enemy in gravity_well
	var eng2: BattleEngine = _make_battle(gd, "z1_riot_pair", ["kinetic", "gravity", "thermal"], 99)
	eng2.start_turn()
	var st2: BattleState = eng2.state
	st2.player_tile = 2
	st2.enemies.clear()
	for i: int in range(3):
		var t_pos: int = [0, 4, 5][i]
		st2.enemies.append({
			"uid": 100 + i, "id": "dummy_%d" % i, "name": "Dummy%d" % i,
			"tile": t_pos, "size_tiles": 1, "hp": 5000, "max_hp": 5000, "shield": 0,
			"alive": true, "statuses": {}, "tags": [],
		})
	st2.tile_effects[4] = { "type": "gravity_well", "anchor": true, "turns": 2 }
	eng2._execute_gather_enemies({ "op": "gather_enemies", "target_tile": 2 }, { "tile": 2, "card": dummy_card }, dummy_card)
	_assert_grid_invariants(st2, "P3A: gather_enemies around player at 2 with gravity_well at 4")
	assert_eq(st2.player_tile, 2, "P3A: player at center tile 2 NOT displaced by gather_enemies")
	assert_eq(int(st2.enemies[0]["tile"]), 1, "P3A: enemy at 0 gathered to 1 (stops before player at 2)")
	assert_eq(int(st2.enemies[1]["tile"]), 4, "P3A: enemy at 4 stays rooted in gravity_well")
	assert_eq(int(st2.enemies[2]["tile"]), 5, "P3A: enemy at 5 cannot stack onto rooted enemy at 4")

	# scatter_enemies & singularity_collapse with 2-tile boss
	st2.tile_effects[4] = {}
	st2.enemies[1]["size_tiles"] = 2
	st2.enemies[1]["tile"] = 3 # occupies [3, 4]
	st2.enemies.remove_at(2)
	_assert_grid_invariants(st2, "P3A: before scatter with 2-tile boss")
	eng2._execute_scatter_enemies({ "op": "scatter_enemies", "steps": 2 }, { "card": dummy_card }, dummy_card)
	_assert_grid_invariants(st2, "P3A: after scatter_enemies with 2-tile boss")
	eng2._execute_singularity_collapse({ "op": "singularity_collapse", "target_tile": 3, "damage": 500 }, { "tile": 3, "card": dummy_card }, dummy_card)
	_assert_grid_invariants(st2, "P3A: after singularity_collapse with 2-tile boss")


# ============================================================================
# PILLAR 3B: BOSS FANN CUSTOM 30-CARD DECK ANTI-SOFTLOCK (DUAL-TRACK)
# ============================================================================
func _test_pillar3_boss_fann_anti_softlock(gd: GameData) -> void:
	# 3B.1: DeckBuilder recommends inverse_entropy when player owns it vs boss_fann
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	col["inverse_entropy"] = 1
	var rec: Dictionary = DeckBuilder.build_recommended_loadout(
		gd, "e13_boss_fann",
		["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"],
		col
	)
	var rec_deck: Array = rec.get("cards", []) as Array
	assert_eq(rec_deck.size(), DeckBuilder.DECK_SIZE, "P3B: recommended boss_fann deck is 30 cards")
	assert_true(rec_deck.has("inverse_entropy"), "P3B: DeckBuilder automatically includes inverse_entropy vs boss_fann when owned")
	var brief: Dictionary = DeckBuilder.build_enemy_briefing(gd, "e13_boss_fann", null)
	var tips_joined: String = "\n".join(PackedStringArray(brief.get("tactical_hints", [])))
	assert_true(tips_joined.find("逆熵脉冲") >= 0 and tips_joined.find("3000") >= 0, "P3B: boss_fann briefing explains both inverse_entropy & 3000 shield-break tracks")

	# 3B.2: Track 1 (inverse_entropy) interrupts channel_transfer cleanly
	var eng1: BattleEngine = _make_battle(gd, "e13_boss_fann", ["kinetic", "electromagnetic", "gravity"], 77, ["inverse_entropy"])
	eng1.start_turn()
	var fann1: Dictionary = eng1.state.enemies[0]
	(fann1["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "post_shield": 1500, "turns": 2 }
	fann1["shield"] = 3000
	eng1.state.ep = 10
	var ie_inst: CardInstance = _make_card_inst("inverse_entropy", 9001)
	eng1.state.hand.append(ie_inst)
	var r1: Dictionary = eng1.play_card(9001, { "enemy_uid": int(fann1["uid"]) })
	assert_true(bool(r1.get("ok", false)), "P3B: inverse_entropy plays cleanly")
	assert_true(not (fann1["statuses"] as Dictionary).has("channel_transfer"), "P3B: Track 1 inverse_entropy interrupts boss_fann channel_transfer")
	assert_true(int(fann1.get("shield", 999)) == 0, "P3B: Track 1 strips boss_fann transfer shield")

	# 3B.3: Track 2 (custom 30-card deck WITHOUT inverse_entropy) — ALL shield-removal ops interrupt!
	var eng2: BattleEngine = _make_battle(gd, "e13_boss_fann", ["kinetic", "thermal", "pressure"], 78)
	eng2.start_turn()
	var fann2: Dictionary = eng2.state.enemies[0]
	var f_uid: int = int(fann2["uid"])
	var dummy_card: CardInstance = _make_card_inst("static_bolt", 9002)

	# (a) Normal card damage breaks 3000 shield
	(fann2["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "post_shield": 1500, "turns": 2 }
	fann2["shield"] = 3000
	eng2._deal_card_damage(f_uid, 3200, 0, 0, false, "kinetic")
	assert_true(not (fann2["statuses"] as Dictionary).has("channel_transfer"), "P3B: Track 2 normal damage >= 3000 breaks boss_fann channel_transfer")

	# (b) vacuum_strip op breaks shield -> interrupts channel_transfer
	(fann2["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "post_shield": 1500, "turns": 2 }
	fann2["shield"] = 3000
	eng2._execute_vacuum_strip({ "op": "vacuum_strip", "strip_shield": 3000, "value": 0 }, { "card": dummy_card }, f_uid)
	assert_true(not (fann2["statuses"] as Dictionary).has("channel_transfer"), "P3B: Track 2 vacuum_strip breaks boss_fann channel_transfer")

	# (c) strip_shield op breaks shield -> interrupts channel_transfer
	(fann2["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "post_shield": 1500, "turns": 2 }
	fann2["shield"] = 3000
	eng2.run_op_queue([{ "op": "strip_shield", "value": 3000 }], { "target_enemy_uid": f_uid, "source_card": dummy_card })
	assert_true(not (fann2["statuses"] as Dictionary).has("channel_transfer"), "P3B: Track 2 strip_shield breaks boss_fann channel_transfer")

	# (d) thermal_shock breaks shield -> interrupts channel_transfer
	fann2["statuses"] = {
		"channel_transfer": { "value": 2500, "post_shield": 1500, "turns": 2 },
		"frostburn": { "value": 2, "turns": 3 },
	}
	fann2["shield"] = 3000
	eng2._execute_thermal_shock({ "op": "thermal_shock", "temp_mode": "hot", "value": 500, "shatter_shield": 3000 }, { "card": dummy_card }, f_uid)
	assert_true(not (fann2["statuses"] as Dictionary).has("channel_transfer"), "P3B: Track 2 thermal_shock breaks boss_fann channel_transfer")

	# (e) end-of-turn corrode melt breaks shield -> interrupts channel_transfer
	fann2["statuses"] = {
		"channel_transfer": { "value": 2500, "post_shield": 1500, "turns": 2 },
		"corrode": { "value": 200, "turns": 2 },
	}
	fann2["shield"] = 150
	eng2._settle_end_of_turn()
	assert_true(not (fann2["statuses"] as Dictionary).has("channel_transfer"), "P3B: Track 2 corrode EOT melt breaks boss_fann channel_transfer")


# ============================================================================
# PILLAR 3C: DUAL-TEMP THERMAL, CORRODE VS MECHANICAL, EM CHAIN, RESERVE RESET,
#            FISSION OVERFLOW GUARD, AND 192-CARD EXECUTION SWEEP
# ============================================================================
func _test_pillar3_mechanics_and_192_card_sweep(gd: GameData) -> void:
	# 3C.1 Dual-Temp Thermal Shock: BOTH Fire-then-Ice (burn -> cold) AND Ice-then-Fire (frostburn -> hot)!
	var eng: BattleEngine = _make_battle(gd, "z1_riot_pair", ["thermal", "electromagnetic", "biochemical"], 101)
	eng.start_turn()
	var e: Dictionary = eng.state.enemies[0]
	e["max_hp"] = 50000
	e["hp"] = 50000
	e["shield"] = 0
	var uid: int = int(e["uid"])
	var dummy_card: CardInstance = _make_card_inst("flame_arc", 9100)

	# Fire -> Ice (burn + cold thermal_shock)
	e["statuses"] = { "burn": { "value": 300, "turns": 3 } }
	var hp_before_fi: int = int(e["hp"])
	var shocks_0: int = eng.state.stats_thermal_shocks
	eng._execute_thermal_shock({ "op": "thermal_shock", "temp_mode": "cold", "value": 800, "shock_mult_pct": 160, "shatter_shield": 500 }, { "card": dummy_card }, uid)
	assert_true(int(e["hp"]) < hp_before_fi, "P3C: Fire-then-Ice triggers dual-temp thermal_shock damage")
	assert_eq(eng.state.stats_thermal_shocks, shocks_0 + 1, "P3C: Fire-then-Ice increments stats_thermal_shocks")
	assert_true(not (e["statuses"] as Dictionary).has("burn"), "P3C: Fire-then-Ice consumes burn")

	# Ice -> Fire (frostburn + hot thermal_shock)
	e["statuses"] = { "frostburn": { "value": 2, "turns": 3 } }
	var hp_before_if: int = int(e["hp"])
	var shocks_1: int = eng.state.stats_thermal_shocks
	eng._execute_thermal_shock({ "op": "thermal_shock", "temp_mode": "hot", "value": 800, "shock_mult_pct": 160, "shatter_shield": 500 }, { "card": dummy_card }, uid)
	assert_true(int(e["hp"]) < hp_before_if, "P3C: Ice-then-Fire triggers dual-temp thermal_shock damage")
	assert_eq(eng.state.stats_thermal_shocks, shocks_1 + 1, "P3C: Ice-then-Fire increments stats_thermal_shocks")
	assert_true(not (e["statuses"] as Dictionary).has("frostburn"), "P3C: Ice-then-Fire consumes frostburn")

	# 3C.2 Corrode removes mechanical 0.5x resistance for BOTH biochemical AND radiation pollution!
	var eng_m: BattleEngine = _make_battle(gd, "z1_riot_pair", ["biochemical", "radiation", "electromagnetic"], 102)
	eng_m.start_turn()
	var em: Dictionary = eng_m.state.enemies[0]
	em["tags"] = ["mechanical"]
	em["statuses"] = { "pollution": { "value": 400, "turns": 3 } }
	var rad_no_corrode: int = eng_m.pollution_tick_damage(em)
	em["statuses"] = { "pollution": { "value": 400, "turns": 3 }, "corrode": { "value": 200, "turns": 3 } }
	var rad_with_corrode: int = eng_m.pollution_tick_damage(em)
	assert_true(rad_with_corrode > rad_no_corrode, "P3C: corrode removes mechanical 0.5x resistance on radiation pollution (%d > %d)" % [rad_with_corrode, rad_no_corrode])
	var bio_with_corrode: int = eng_m.compute_damage(em, 1000, "element", "biochemical", 100, 100, 100)
	em["statuses"] = {}
	var bio_mech_halved: int = eng_m.compute_damage(em, 1000, "element", "biochemical", 100, 100, 100)
	assert_true(bio_with_corrode > bio_mech_halved, "P3C: corrode removes mechanical 0.5x resistance on biochemical damage (%d > %d)" % [bio_with_corrode, bio_mech_halved])

	# 3C.3 v2.0 EM chain_count executes unconditionally (e.g. em_arc_conductor hits 2 enemies without pre-existing charge!)
	var eng_em: BattleEngine = _make_battle(gd, "z1_riot_pair", ["electromagnetic", "kinetic", "thermal"], 103)
	eng_em.start_turn()
	eng_em.state.enemies.clear()
	eng_em.state.player_tile = 0
	for k: int in range(2):
		eng_em.state.enemies.append({
			"uid": 300 + k, "id": "em_t%d" % k, "name": "EM%d" % k,
			"tile": 2 + k, "size_tiles": 1, "hp": 10000, "max_hp": 10000, "shield": 0,
			"alive": true, "statuses": {}, "tags": [],
		})
	eng_em.state.current_element = "electromagnetic"
	eng_em.state.ep = 10
	var arc_inst: CardInstance = _make_card_inst("em_arc_conductor", 9200)
	eng_em.state.hand.append(arc_inst)
	var r_arc: Dictionary = eng_em.play_card(9200, { "enemy_uid": 300 })
	assert_true(bool(r_arc.get("ok", false)), "P3C: em_arc_conductor plays cleanly")
	assert_true(int(eng_em.state.enemies[0]["hp"]) < 10000, "P3C: em_arc_conductor damages primary target")
	assert_true(int(eng_em.state.enemies[1]["hp"]) < 10000, "P3C: em_arc_conductor bounces to secondary target without pre-existing charge")

	# 3C.4 turn_reserve_bonus resets cleanly between turns + Overcap ceiling min(18, ep_max + 6)
	eng_em.state.ep_max = 12
	eng_em.state.turn_reserve_bonus = 4
	eng_em.state.ep = 10
	eng_em.end_turn()
	assert_eq(eng_em.state.turn_reserve_bonus, 0, "P3C: turn_reserve_bonus resets to 0 on end_turn")
	assert_true(eng_em.state.ep <= mini(18, eng_em.state.ep_max + 6), "P3C: Overcap EP obeys ceiling min(18, ep_max + 6)")
	eng_em.state.turn_reserve_bonus = 3
	eng_em.start_turn()
	assert_eq(eng_em.state.turn_reserve_bonus, 0, "P3C: turn_reserve_bonus resets to 0 on start_turn")

	# 3C.5 fission_double overflow cap safety across 25 consecutive casts
	var eng_f: BattleEngine = _make_battle(gd, "z1_riot_pair", ["radiation", "gravity", "thermal"], 104)
	eng_f.start_turn()
	var ef: Dictionary = eng_f.state.enemies[0]
	ef["max_hp"] = 500000
	ef["hp"] = 500000
	ef["statuses"] = { "pollution": { "value": 2, "turns": 3 } }
	var f_card: CardInstance = _make_card_inst("rad_fission_chain", 9300)
	for _i: int in range(25):
		eng_f.run_op_queue([{ "op": "fission_double", "max_stacks": 8 }], { "target_enemy_uid": int(ef["uid"]), "source_card": f_card })
	var pol_after: int = int(((ef["statuses"] as Dictionary).get("pollution", {}) as Dictionary).get("value", 0))
	assert_true(pol_after > 0 and pol_after <= 8, "P3C: fission_double safely capped at <= 8 across 25 casts (got %d)" % pol_after)

	# 3C.6 Full 224-card execution sanity sweep
	assert_eq(gd.cards.size(), 224, "P3C: 224 cards present for full sweep")
	var swept: int = 0
	var sweep_failed: int = 0
	for cid_v: Variant in gd.cards.keys():
		var cid: String = str(cid_v)
		var cdef: Dictionary = gd.get_card(cid)
		var elem: String = str(cdef.get("element", "kinetic"))
		var elems: Array[String] = [elem, "kinetic", "thermal"]
		if elem == "kinetic":
			elems = ["kinetic", "thermal", "gravity"]
		elif elem == "thermal":
			elems = ["thermal", "kinetic", "gravity"]
		var be: BattleEngine = _make_battle(gd, "z1_riot_pair", elems, 200 + swept)
		be.start_turn()
		be.state.turn = 2 # allow 11-14 EP Overcap mythics past turn-1 warmup
		be.state.current_element = elem
		be.state.ep = 18
		be.state.overload = 40
		be.state.player_tile = 2
		be.state.enemies.clear()
		for k: int in range(2):
			be.state.enemies.append({
				"uid": 500 + k, "id": "sw_%d" % k, "name": "SW%d" % k,
				"tile": 3 + k, "size_tiles": 1, "hp": 50000, "max_hp": 50000, "shield": 1500,
				"alive": true,
				"statuses": {
					"burn": { "value": 200, "turns": 3 },
					"frostburn": { "value": 2, "turns": 3 },
					"charge": { "value": 2, "turns": 3 },
					"pollution": { "value": 2, "turns": 3 },
					"corrode": { "value": 100, "turns": 3 },
					"spore": { "value": 2, "turns": 3 },
				},
				"tags": [],
			})
		for d_i: int in range(4):
			be.state.draw_pile.append(_make_card_inst("kinetic_jab", 8000 + d_i))
		var inst: CardInstance = _make_card_inst(cid, 7000 + swept)
		be.state.hand.append(inst)
		var tgt: Dictionary = { "enemy_uid": 500, "tile": 3 }
		var res: Dictionary = be.play_card(7000 + swept, tgt)
		if not bool(res.get("ok", false)) and str(res.get("reason", "")) == "tile_occupied":
			res = be.play_card(7000 + swept, { "enemy_uid": 500, "tile": 1 })
		if not bool(res.get("ok", false)):
			sweep_failed += 1
			push_error("192-card sweep failed on %s: %s" % [cid, str(res)])
		_assert_grid_invariants(be.state, "P3C sweep %s" % cid)
		swept += 1
	assert_eq(swept, 224, "P3C: swept all 224 cards")
	assert_eq(sweep_failed, 0, "P3C: 0/224 cards failed play_card execution")


# ============================================================================
# ADD-ON A: COMMERCIAL LICENSING & LEGACY TRIAL BGM SHA-256 BAN
# ============================================================================
func _test_commercial_compliance_and_bgm_ban() -> void:
	assert_true(FileAccess.file_exists("res://THIRD_PARTY_LICENSES.md"), "LIC: THIRD_PARTY_LICENSES.md exists")
	assert_true(FileAccess.file_exists("res://assets/fonts/OFL-NotoSansSC.txt"), "LIC: OFL-NotoSansSC.txt exists")
	var lic_txt: String = FileAccess.get_file_as_string("res://THIRD_PARTY_LICENSES.md")
	assert_true(lic_txt.find("Godot Engine") >= 0 and lic_txt.find("MIT License") >= 0, "LIC: Godot MIT attribution present")
	assert_true(lic_txt.find("FreeType") >= 0, "LIC: FreeType attribution present")
	assert_true(lic_txt.find("SIL Open Font License") >= 0 and lic_txt.find("Noto Sans") >= 0, "LIC: Noto Sans SC SIL OFL-1.1 attribution present")
	var ep_txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_true(ep_txt.find("THIRD_PARTY_LICENSES.md") >= 0, "LIC: export_presets.cfg bundles THIRD_PARTY_LICENSES.md")
	assert_true(ep_txt.find("OFL-NotoSansSC.txt") >= 0, "LIC: export_presets.cfg bundles OFL-NotoSansSC.txt")

	var gf_src: String = FileAccess.get_file_as_string("res://src/prologue/ui/grand_finale_overlay.gd")
	assert_true(gf_src.find("THIRD_PARTY_LICENSES.md") >= 0 and gf_src.find("SIL OFL-1.1") >= 0, "LIC: GrandFinaleOverlay credits display Open-Source License line")

	for path: String in LEGACY_TRIAL_BGM_SHA256.keys():
		assert_true(FileAccess.file_exists(path), "BGM: replacement audio exists: %s" % path)
		var actual_sha: String = _sha256_file(path)
		var banned_sha: String = str(LEGACY_TRIAL_BGM_SHA256[path])
		assert_true(actual_sha != "" and actual_sha != banned_sha, "BGM: %s SHA-256 (%s) != legacy trial hash (%s)" % [path, actual_sha.left(12), banned_sha.left(12)])


# ============================================================================
# ADD-ON B: R2 GPU PIXEL POLISH REGRESSION CHECKS (L-BRACKETS, 8-CARD FAN, SKILL TREE HEX)
# ============================================================================
func _test_r2_gpu_pixel_polish(gd: GameData, p_data: PrologueData) -> void:
	# B.1 PreBattleLoadoutUI: ZERO intersection between corner gold L-bracket boxes and ANY visible Label rect!
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	for sz: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var vp: SubViewport = SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var ui: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
		ui.theme = UiTheme.build_theme()
		vp.add_child(ui)
		ui.open_briefing(gd, "e13_boss_fann", ["kinetic", "thermal", "gravity", "electromagnetic"], col, [], 0, {})
		await process_frame
		await process_frame
		var overlaps: int = 0
		var checked_panels: int = 0
		for p_node: Node in ui.find_children("*", "PanelContainer", true, false):
			var pc: PanelContainer = p_node as PanelContainer
			if not pc.is_visible_in_tree() or not pc.has_meta("chrome_bound"):
				continue
			checked_panels += 1
			var p_gpos: Vector2 = pc.get_global_rect().position
			var corners: Array[Rect2] = CommercialUiTheme.get_beveled_chrome_corner_rects(pc)
			for l_node: Node in pc.find_children("*", "Label", true, false):
				var lbl: Label = l_node as Label
				if not lbl.is_visible_in_tree() or lbl.text.strip_edges() == "":
					continue
				var lr: Rect2 = lbl.get_global_rect()
				if lr.size.x <= 0.0 or lr.size.y <= 0.0:
					continue
				for cr: Rect2 in corners:
					var cr_global: Rect2 = Rect2(p_gpos + cr.position, cr.size)
					if cr_global.intersects(lr):
						overlaps += 1
						push_error("R2-1 L-BRACKET OVERLAP [%s] panel=%s corner=%s label='%s' rect=%s" % [str(sz), pc.name, str(cr_global), lbl.text, str(lr)])
		assert_true(checked_panels >= 4, "R2-1: checked >= 4 beveled panels in PreBattleLoadoutUI at %s" % str(sz))
		assert_eq(overlaps, 0, "R2-1: ZERO L-bracket vs Label intersections in PreBattleLoadoutUI at %s" % str(sz))
		vp.queue_free()
		await process_frame

	# B.2 FannedHand: 8-card hand span widened cleanly (+12% vs base width budget)
	var vp_f: SubViewport = SubViewport.new()
	vp_f.size = Vector2i(1280, 720)
	root.add_child(vp_f)
	var hand: FannedHand = FannedHand.new()
	hand.size = Vector2(900.0, 220.0)
	vp_f.add_child(hand)
	var eng_h: BattleEngine = _make_battle(gd, "z1_riot_pair", ["kinetic", "thermal", "electromagnetic"], 555)
	eng_h.start_turn()
	eng_h.state.hand.clear()
	var ids8: Array[String] = ["kinetic_jab", "flame_arc", "static_bolt", "grav_well_deploy", "kinetic_dash", "thermal_flare", "em_arc_conductor", "phase_swap"]
	for i: int in range(8):
		eng_h.state.hand.append(_make_card_inst(ids8[i], 6000 + i))
	hand.sync_hand(eng_h, "normal", -1, [], false)
	await process_frame
	var cvs: Array[CardView] = hand.get_card_views()
	assert_eq(cvs.size(), 8, "R2-2: FannedHand displays 8 cards")
	var span_8: float = cvs[7].position.x - cvs[0].position.x
	var step_8: float = span_8 / 7.0
	assert_true(step_8 >= 100.0, "R2-2: 8-card FannedHand horizontal step widened cleanly (>= 100px, got %.1fpx)" % step_8)
	vp_f.queue_free()
	await process_frame

	# B.3 PrologueSkillTreeModal: upper node label bottom clears lower hex top vertex dot by >= 6px at 1280x720!
	var vp_s: SubViewport = SubViewport.new()
	vp_s.size = Vector2i(1280, 720)
	root.add_child(vp_s)
	var st_ui: PrologueSkillTreeModal = PrologueSkillTreeModal.new()
	vp_s.add_child(st_ui)
	var ps_s: PrologueStateManager = PrologueStateManager.new()
	st_ui.open_tree(ps_s, p_data, gd)
	await process_frame
	await process_frame
	var npos: Dictionary = st_ui._canvas.node_screen_pos
	var pairs: Array[Array] = [
		["magnetic_deflection", "insulation"],
		["insulation", "static_chain"],
		["static_chain", "tri_resonance_link"],
		["pulse_cannon", "vein_breaker_resonator"],
		["overcap_bank_2", "overcap_efficiency"],
		["overcap_efficiency", "startide_radar"],
		["startide_radar", "merchant_charter"],
		["core_hull_plating", "static_sensitivity"],
		["overcap_bank_1", "survey_yield_boost"],
	]
	var min_clearance: float = 9999.0
	for pr: Array in pairs:
		var upper_id: String = str(pr[0])
		var lower_id: String = str(pr[1])
		var pu: Vector2 = npos[upper_id] as Vector2
		var pl: Vector2 = npos[lower_id] as Vector2
		var ru: float = st_ui._canvas.NODE_RADIUS + (4.0 if (upper_id == "ep_capstone_12" or upper_id == "pulse_cannon") else 0.0)
		var rl: float = st_ui._canvas.NODE_RADIUS + (4.0 if (lower_id == "ep_capstone_12" or lower_id == "pulse_cannon") else 0.0)
		var upper_label_bottom: float = pu.y + ru + 12.0 + 3.0
		var lower_top_vertex: float = pl.y - rl
		var clearance: float = lower_top_vertex - upper_label_bottom
		min_clearance = minf(min_clearance, clearance)
		assert_true(clearance >= 6.0, "R2-3: SkillTree %s label clears %s top hex vertex by >= 6px (got %.1fpx)" % [upper_id, lower_id, clearance])
	assert_true(min_clearance >= 6.0, "R2-3: SkillTree min vertical clearance %.1fpx >= 6.0px" % min_clearance)
	ps_s.free()
	vp_s.queue_free()
	await process_frame
