extends SceneTree
## v2.0 Championship Balance Regression Gate
## Verifies:
##  1) 100% card description number vs ops consistency across all 192 cards
##  2) Turn-1 Overcap Ultimate Warmup gate (all 9 11-14 EP Mythics blocked on Turn 1, legal on Turn 2+)
##  3) Anti-exploit mechanical gates: player_dodge cap=1 & turn expiry, Boss stun resilience,
##     boss_fann dual-track anti-softlock preserved against vacuum_strip, DeckBuilder balanced skeleton
##  4) Fast deterministic Smart vs Naive regression benchmarks across early/mid/climax/finale bosses
##     confirming skill separation, non-free boss_fann, healthy turn/HP envelopes, and zero zone errors.

var passed: int = 0
var failed: int = 0
var gd: GameData = null


func _initialize() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader.load_all ok")
	gd = loaded.get("data") as GameData

	var tests: Array[String] = [
		"test_01_all_192_cards_desc_vs_ops_consistency",
		"test_02_mythic_overcap_turn1_warmup_and_turn2_cast",
		"test_03_dodge_cap_expiry_and_boss_stun_resilience",
		"test_04_boss_fann_dual_track_preserved_against_vacuum_strip",
		"test_05_deck_builder_balanced_skeleton_and_mobility",
		"test_06_deterministic_smart_vs_naive_championship_benchmarks",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly" % t)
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


func test_01_all_192_cards_desc_vs_ops_consistency() -> bool:
	assert_eq(gd.cards.size(), 224, "exact 224 cards in data/cards.json")
	var mismatches: Array[String] = []
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		var desc: String = str(cdef.get("desc", ""))
		var ops: Array = cdef.get("ops", []) as Array
		assert_true(desc != "", "card %s has non-empty desc" % cid)
		if cid == "ult_pressure_hyperbaric_collapse":
			var tot_dmg: int = int(roundf(float((ops[0] as Dictionary).get("value", 0)))) + int(roundf(float((ops[2] as Dictionary).get("value", 0))))
			if not desc.contains(str(tot_dmg)):
				mismatches.append("%s:composite_dmg=%d" % [cid, tot_dmg])
			continue
		for op_raw: Variant in ops:
			var op: Dictionary = op_raw as Dictionary
			var on: String = str(op.get("op", ""))
			if on in ["damage", "thermal_shock", "mass_crush", "vacuum_strip", "singularity_collapse", "swap_pos"]:
				var v: int = int(roundf(float(op.get("value", 0))))
				if v >= 100 and not desc.contains(str(v)):
					mismatches.append("%s:%s=%d" % [cid, on, v])
				var ls: int = int(roundf(float(op.get("lifesteal_pct", 0))))
				if ls > 0 and not desc.contains("%d%%" % ls):
					mismatches.append("%s:lifesteal=%d%%" % [cid, ls])
			elif on in ["shield", "mass_barrier", "heal", "strip_shield"]:
				var sv: int = int(roundf(float(op.get("value", 0))))
				if sv >= 100 and not desc.contains(str(sv)):
					mismatches.append("%s:%s=%d" % [cid, on, sv])
			elif on == "add_overload":
				var ov_pct: int = int(floor(float(absi(int(roundf(float(op.get("value", 0)))))) / 100.0))
				if ov_pct >= 5 and not desc.contains("%d%%" % ov_pct):
					mismatches.append("%s:overload=%d%%" % [cid, ov_pct])
	assert_eq(mismatches.size(), 0, "100%% card desc-vs-ops consistency across 224 cards (mismatches=%s)" % str(mismatches))
	return true


func test_02_mythic_overcap_turn1_warmup_and_turn2_cast() -> bool:
	var mythics: Array[String] = []
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		if int(roundf(float(cdef.get("cost", 0)))) >= 11:
			mythics.append(cid)
	assert_eq(mythics.size(), 9, "exact 9 Mythic Overcap Ultimates")
	for mid: String in mythics:
		var cdef: Dictionary = gd.get_card(mid)
		var el: String = str(cdef.get("element", ""))
		var eq: Array[String] = ["kinetic", "thermal", "gravity"]
		if el != "" and not eq.has(el):
			eq[0] = el
		var eng: BattleEngine = BattleEngine.create_battle(
			gd, "z1_boss_sweeper", "furnace", 88001, ["pulse", "pulse", "hard_shell", "hard_shell", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse"], [],
			{ "equipped_elements": eq, "unlocked_elements": ["pressure", "radiation", "biochemical"], "ep_max_override": 12, "overcap_enabled": true, "start_weather": "calm" }
		)
		if el != "":
			eng.state.current_element = el
		eng.state.ep = 14
		var ci: CardInstance = eng._create_card_instance(mid, [] as Array[String], eng.state.hand)
		var tgt: Dictionary = { "tile": 9 } if bool(cdef.get("needs_target", false)) else {}
		var r_t1: Dictionary = eng.can_play_card(ci.instance_id, tgt)
		assert_eq(bool(r_t1.get("ok", true)), false, "Mythic %s blocked on Turn 1 even at 14 EP" % mid)
		assert_eq(str(r_t1.get("reason", "")), "overcap_warmup_turn1", "Mythic %s Turn-1 reason is overcap_warmup_turn1" % mid)
		# Advance to Turn 2 and verify legal cast
		eng.state.turn = 2
		var r_t2: Dictionary = eng.can_play_card(ci.instance_id, tgt)
		assert_eq(bool(r_t2.get("ok", false)), true, "Mythic %s legal on Turn 2+ (%s)" % [mid, str(r_t2)])
	return true


func test_03_dodge_cap_expiry_and_boss_stun_resilience() -> bool:
	# 1. Dodge cap=1 and turn-start expiry
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 88002, ["phase_blink", "phase_blink", "hard_shell", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse"], [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "ep_max_override": 6, "overcap_enabled": true, "start_weather": "calm" }
	)
	eng.state.hand.clear()
	var pb1: CardInstance = eng._create_card_instance("phase_blink", [] as Array[String], eng.state.hand)
	var pb2: CardInstance = eng._create_card_instance("phase_blink", [] as Array[String], eng.state.hand)
	assert_true(bool(eng.play_card(pb1.instance_id).get("ok", false)), "play first phase_blink")
	assert_eq(eng.state.player_dodge, 1, "first phase_blink grants 1 dodge")
	assert_true(bool(eng.play_card(pb2.instance_id).get("ok", false)), "play second phase_blink")
	assert_eq(eng.state.player_dodge, 1, "player_dodge capped at 1 (no infinite stacking)")
	# Move enemies far away or end turn -> unused dodge expires on Turn 2 start
	eng.end_turn([])
	assert_eq(eng.state.player_dodge, 0, "unused player_dodge expires at next player turn start")

	# 2. Boss stun resilience prevents consecutive turn perma-stun
	var eng_b: BattleEngine = BattleEngine.create_battle(
		gd, "e13_boss_fann", "phase_prism", 88003, ["em_emp_paralyzer", "em_emp_paralyzer", "hard_shell", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse"], [],
		{ "equipped_elements": ["electromagnetic", "radiation", "gravity"], "unlocked_elements": ["pressure", "radiation", "biochemical"], "ep_max_override": 11, "overcap_enabled": true, "start_weather": "receiver_veil" }
	)
	eng_b.state.current_element = "electromagnetic"
	var fann: Dictionary = eng_b.state.get_alive_enemies()[0]
	var emp1: CardInstance = eng_b._create_card_instance("em_emp_paralyzer", [] as Array[String], eng_b.state.hand)
	assert_true(bool(eng_b.play_card(emp1.instance_id, { "enemy_uid": int(fann["uid"]) }).get("ok", false)), "first em_emp_paralyzer stuns boss_fann")
	assert_true((fann["statuses"] as Dictionary).has("stun"), "boss_fann has stun on Turn 1")
	eng_b.end_turn([])
	assert_true((fann["statuses"] as Dictionary).has("stun_immune"), "boss_fann gains stun_immune after recovering from stun")
	var emp2: CardInstance = eng_b._create_card_instance("em_emp_paralyzer", [] as Array[String], eng_b.state.hand)
	assert_true(bool(eng_b.play_card(emp2.instance_id, { "enemy_uid": int(fann["uid"]) }).get("ok", false)), "second em_emp_paralyzer plays cleanly")
	assert_eq((fann["statuses"] as Dictionary).has("stun"), false, "boss_fann resists back-to-back stun while stun_immune")
	return true


func test_04_boss_fann_dual_track_preserved_against_vacuum_strip() -> bool:
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "e13_boss_fann", "furnace", 88004, ["pressure_vacuum_strip", "inverse_entropy", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse"], [],
		{ "equipped_elements": ["pressure", "thermal", "kinetic"], "unlocked_elements": ["pressure", "radiation", "biochemical"], "ep_max_override": 11, "overcap_enabled": true, "start_weather": "receiver_veil" }
	)
	eng.state.current_element = "pressure"
	var fann: Dictionary = eng.state.get_alive_enemies()[0]
	fann["shield"] = 3000
	(fann["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "turns": 2, "post_shield": 1000 }
	var vs: CardInstance = eng._create_card_instance("pressure_vacuum_strip", [] as Array[String], eng.state.hand)
	assert_true(bool(eng.play_card(vs.instance_id, { "enemy_uid": int(fann["uid"]) }).get("ok", false)), "pressure_vacuum_strip plays against boss_fann")
	# 1800 strip on 3000 shield leaves 1200 shield -> channel_transfer MUST remain intact until full 3000 shield is broken!
	assert_true(int(fann["shield"]) > 0, "3000 channel shield not fully broken by single 1800 strip (%d left)" % int(fann["shield"]))
	assert_true((fann["statuses"] as Dictionary).has("channel_transfer"), "vacuum_strip does NOT bypass boss_fann channel_transfer while shield remains")
	# Track A inverse_entropy still cleanly interrupts!
	var ie: CardInstance = eng._create_card_instance("inverse_entropy", [] as Array[String], eng.state.hand)
	assert_true(bool(eng.play_card(ie.instance_id, { "enemy_uid": int(fann["uid"]) }).get("ok", false)), "inverse_entropy plays")
	assert_eq((fann["statuses"] as Dictionary).has("channel_transfer"), false, "Track A inverse_entropy cleanly interrupts channel_transfer")
	return true


func test_05_deck_builder_balanced_skeleton_and_mobility() -> bool:
	var full_col: Dictionary = {}
	for cid: String in gd.card_order:
		var lim: int = DeckBuilder.copy_limit_for_card(gd.get_card(cid))
		if lim > 0:
			full_col[cid] = lim
	var all_el: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]
	for enc_id: String in ["p3_boss_b1", "n8_boss_n1", "k12_boss_p12", "e13_boss_fann", "e13_boss_shepherd", "h14_boss_keeper"]:
		var rec: Dictionary = DeckBuilder.build_recommended_loadout(gd, enc_id, all_el, full_col)
		assert_true(bool(rec.get("ok", false)), "recommended deck for %s is valid 30-card loadout" % enc_id)
		var cards: Array = rec.get("cards", []) as Array
		var def_cnt: int = 0
		var mob_cnt: int = 0
		var mythic_cnt: int = 0
		var atk_cnt: int = 0
		for cv: Variant in cards:
			var cid: String = str(cv)
			var cdef: Dictionary = gd.get_card(cid)
			if str(cdef.get("category", "")) == "defense":
				def_cnt += 1
			if cid == "tactical_dash" or cid == "phase_blink":
				mob_cnt += 1
			if str(cdef.get("rarity", "")) == "mythic":
				mythic_cnt += 1
			if str(cdef.get("category", "")) == "attack":
				atk_cnt += 1
		assert_true(def_cnt >= 5, "%s deck has >=5 defense cards (%d)" % [enc_id, def_cnt])
		assert_true(mob_cnt >= 2, "%s deck includes red-box mobility cards (%d)" % [enc_id, mob_cnt])
		assert_true(mythic_cnt <= 2, "%s deck caps mythics <= 2 (%d)" % [enc_id, mythic_cnt])
		assert_true(atk_cnt >= 14 and atk_cnt <= 21, "%s deck balanced attack count 14..21 (%d)" % [enc_id, atk_cnt])
	return true


func test_06_deterministic_smart_vs_naive_championship_benchmarks() -> bool:
	var bot: StrategyBot = StrategyBot.new()
	var full_col: Dictionary = {}
	for cid: String in gd.card_order:
		var lim: int = DeckBuilder.copy_limit_for_card(gd.get_card(cid))
		if lim > 0:
			full_col[cid] = lim
	var all_el: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]

	var cases: Array[Dictionary] = [
		{ "label": "CH02 v2_boss_a1", "enc": "v2_boss_a1", "ch_max": 2, "ul": ["kinetic", "thermal", "gravity", "electromagnetic", "pressure"], "ep": 6, "pool": "venus_boss_pool", "sw": "high_pressure", "core": "furnace", "opts": {}, "mods": ["entropy_expander"], "min_smart": 60.0, "max_naive": 40.0 },
		{ "label": "CH13a e13_boss_fann", "enc": "e13_boss_fann", "ep": 11, "pool": "earth_fann_pool", "sw": "receiver_veil", "core": "phase_prism", "opts": { "receiver_disabled": false }, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"], "min_smart": 55.0, "max_naive": 25.0 },
		{ "label": "CH13b e13_boss_shepherd", "enc": "e13_boss_shepherd", "ep": 12, "pool": "earth_shepherd_pool", "sw": "receiver_veil", "core": "catapult", "opts": { "receiver_disabled": true }, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit"], "min_smart": 55.0, "max_naive": 25.0 },
		{ "label": "CH14 h14_boss_keeper", "enc": "h14_boss_keeper", "ep": 12, "pool": "homecoming_boss_pool", "sw": "homecoming", "core": "catapult", "opts": {}, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit"], "min_smart": 55.0, "max_naive": 25.0 },
	]
	var trials: int = 20
	var total_zone_errs: int = 0
	for cfg: Dictionary in cases:
		var opts: Dictionary = (cfg["opts"] as Dictionary).duplicate(true)
		opts["weather_pool_override"] = str(cfg["pool"])
		opts["start_weather"] = str(cfg["sw"])
		opts["ep_max_override"] = int(cfg["ep"])
		opts["overcap_enabled"] = true
		var ul_case: Array[String] = []
		if cfg.has("ul"):
			for u_raw: Variant in (cfg["ul"] as Array):
				ul_case.append(str(u_raw))
		else:
			ul_case = all_el.duplicate()
		opts["unlocked_elements"] = ul_case.duplicate()
		var ch_max: int = int(cfg.get("ch_max", 14))
		var use_col: Dictionary = {}
		for cid_c: String in gd.card_order:
			var cd_c: Dictionary = gd.get_card(cid_c)
			if int(roundf(float(cd_c.get("unlock_chapter", 0)))) <= ch_max:
				var lim_c: int = DeckBuilder.copy_limit_for_card(cd_c)
				if lim_c > 0:
					use_col[cid_c] = lim_c
		var rec: Dictionary = DeckBuilder.build_recommended_loadout(gd, str(cfg["enc"]), ul_case, use_col, opts)
		var elems: Array[String] = []
		for ev: Variant in (rec.get("elements", []) as Array):
			elems.append(str(ev))
		opts["equipped_elements"] = elems
		var mods: Array[String] = []
		for mv: Variant in (cfg["mods"] as Array):
			mods.append(str(mv))
		var sw: int = 0
		var nw: int = 0
		var t_sum: float = 0.0
		for i: int in range(trials):
			var es: BattleEngine = BattleEngine.create_battle(gd, str(cfg["enc"]), str(cfg["core"]), 77000 + i * 37, rec["cards"] as Array, mods, opts)
			bot.play_battle(es)
			if not es.state.check_zone_invariant().is_empty():
				total_zone_errs += 1
			if es.state.result == "victory":
				sw += 1
				t_sum += float(es.state.turn)
			var en: BattleEngine = BattleEngine.create_battle(gd, str(cfg["enc"]), str(cfg["core"]), 77000 + i * 37, rec["cards"] as Array, mods, opts)
			bot.play_battle_naive(en, 88000 + i * 41)
			if not en.state.check_zone_invariant().is_empty():
				total_zone_errs += 1
			if en.state.result == "victory":
				nw += 1
		var spct: float = float(sw) * 100.0 / float(trials)
		var npct: float = float(nw) * 100.0 / float(trials)
		var avg_t: float = t_sum / float(maxi(1, sw)) if sw > 0 else 0.0
		print("  [Benchmark] %-24s | Smart=%5.1f%% | Naive=%5.1f%% | AvgT=%4.1f" % [str(cfg["label"]), spct, npct, avg_t])
		assert_true(spct >= float(cfg["min_smart"]), "%s Smart win %.1f%% >= %.1f%%" % [str(cfg["label"]), spct, float(cfg["min_smart"])])
		assert_true(npct <= float(cfg["max_naive"]), "%s Naive win %.1f%% <= %.1f%%" % [str(cfg["label"]), npct, float(cfg["max_naive"])])
		assert_true(spct > npct + 30.0, "%s Smart (%.1f%%) outperforms Naive (%.1f%%) by >30%%" % [str(cfg["label"]), spct, npct])
		assert_true(avg_t >= 7.0 and avg_t <= 18.0, "%s AvgT %.1f in healthy 7..18 turn envelope" % [str(cfg["label"]), avg_t])
	assert_eq(total_zone_errs, 0, "ZERO zone invariant errors across deterministic regression benchmarks")
	return true
