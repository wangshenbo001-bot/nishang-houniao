extends SceneTree

var passed: int = 0
var failed: int = 0
var gd: GameData = null
var reg: OntologyRegistry = null

const TEST_SAVE_PATH: String = "user://test_v2_core_save.json"


func _initialize() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader.load_all ok (%s)" % str(loaded.get("errors", [])))
	gd = loaded.get("data") as GameData
	var oload: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(oload.get("ok", false)), "OntologyRegistry.load_all ok")
	reg = oload.get("registry") as OntologyRegistry

	var tests: Array[String] = [
		"test_01_192_cards_matrix_cost_curve_vfx_and_art",
		"test_02_three_element_loadout_and_5x30_presets",
		"test_03_ep_5_to_12_story_milestones_and_overcap_play",
		"test_04_seven_element_signature_mechanics",
		"test_05_economy_three_tier_veins_alerts_and_dual_profile_sim",
		"test_06_v1_to_v2_save_migration_and_roundtrip",
		"test_07_ten_thousand_random_bot_turns_zone_invariant",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly" % t)
	_cleanup_save()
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


func test_01_192_cards_matrix_cost_curve_vfx_and_art() -> bool:
	assert_eq(gd.cards.size(), 224, "exact 224 cards in data/cards.json")
	var by_scope: Dictionary = { "universal": 0, "form": 0, "element": 0 }
	var by_elem: Dictionary = {}
	var by_cost: Dictionary = { "0-1": 0, "2-3": 0, "4-6": 0, "7-10": 0, "11-14": 0 }
	var vfx_ids: Dictionary = {}
	var vfx_styles: Dictionary = {}
	var mythic_count: int = 0
	var vocab: Dictionary = reg.get_tag_vocab()

	for cid: String in gd.card_order:
		var c: Dictionary = gd.get_card(cid)
		var sc: String = str(c.get("scope", ""))
		by_scope[sc] = int(by_scope.get(sc, 0)) + 1
		if sc == "element":
			var el: String = str(c.get("element", ""))
			by_elem[el] = int(by_elem.get(el, 0)) + 1
		var cost: int = int(roundf(float(c.get("cost", 0))))
		if cost <= 1:
			by_cost["0-1"] = int(by_cost["0-1"]) + 1
		elif cost <= 3:
			by_cost["2-3"] = int(by_cost["2-3"]) + 1
		elif cost <= 6:
			by_cost["4-6"] = int(by_cost["4-6"]) + 1
		elif cost <= 10:
			by_cost["7-10"] = int(by_cost["7-10"]) + 1
		else:
			by_cost["11-14"] = int(by_cost["11-14"]) + 1
		if str(c.get("rarity", "")) == "mythic":
			mythic_count += 1
		# Art path & real texture resolution
		var ap: String = str(c.get("art_path", ""))
		assert_true(ap != "" and FileAccess.file_exists(ap), "card %s art_path exists: %s" % [cid, ap])
		assert_true(ArtRegistry.get_card_texture(cid) != null, "card %s ArtRegistry texture non-null" % cid)
		# Unique VFX profile
		var vp: Dictionary = c.get("vfx_profile", {}) as Dictionary
		var vid: String = str(vp.get("vfx_id", ""))
		assert_true(vid != "" and not vfx_ids.has(vid), "card %s has unique vfx_id: %s" % [cid, vid])
		vfx_ids[vid] = true
		vfx_styles[str(vp.get("style", ""))] = true
		assert_true(str(vp.get("trajectory", "")) != "", "card %s vfx trajectory non-empty" % cid)
		assert_true(str(vp.get("impact_pattern", "")) != "", "card %s vfx impact_pattern non-empty" % cid)
		assert_true((vp.get("palette", []) as Array).size() >= 2, "card %s vfx palette has >= 2 colors" % cid)
		# Acquisition metadata & tags
		assert_true(not (c.get("acquire_ways", []) as Array).is_empty(), "card %s has acquire_ways" % cid)
		assert_true(c.has("unlock_chapter"), "card %s has unlock_chapter" % cid)
		for t_raw: Variant in (c.get("tags", []) as Array):
			assert_true(vocab.has(str(t_raw)), "card %s tag '%s' in ontology" % [cid, str(t_raw)])

	assert_eq(int(by_scope["universal"]), 64, "64 universal cards")
	assert_eq(int(by_scope["form"]), 20, "20 form cards")
	assert_eq(int(by_scope["element"]), 140, "140 element-exclusive cards")
	for el: String in ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]:
		assert_eq(int(by_elem.get(el, 0)), 20, "element %s has exact 20 cards" % el)
	assert_eq(int(by_cost["11-14"]), 9, "exact 9 Overcap 11-14 EP Ultimates")
	assert_eq(mythic_count, 9, "exact 9 Mythic rarity cards")
	assert_true(int(by_cost["0-1"]) >= 40, "0-1 EP band populated (%d)" % int(by_cost["0-1"]))
	assert_true(int(by_cost["2-3"]) >= 55, "2-3 EP band populated (%d)" % int(by_cost["2-3"]))
	assert_true(int(by_cost["4-6"]) >= 30, "4-6 EP band populated (%d)" % int(by_cost["4-6"]))
	assert_true(int(by_cost["7-10"]) >= 14, "7-10 EP band populated (%d)" % int(by_cost["7-10"]))
	assert_eq(vfx_ids.size(), 224, "224 unique card VFX IDs")
	assert_true(vfx_styles.size() >= 18, "rich VFX style diversity (%d styles)" % vfx_styles.size())
	return true


func test_02_three_element_loadout_and_5x30_presets() -> bool:
	var starter_col: Dictionary = DeckBuilder.build_starter_collection(gd)
	assert_true(DeckBuilder.count_total_copies(starter_col) >= 48, "starter collection >= 48 copies (%d)" % DeckBuilder.count_total_copies(starter_col))

	var presets: Array[Dictionary] = DeckBuilder.build_default_presets(gd, starter_col, ["kinetic", "thermal", "gravity"])
	assert_eq(presets.size(), 5, "5 named deck preset slots generated")
	for p: Dictionary in presets:
		var elems: Array[String] = []
		for ev: Variant in (p.get("elements", []) as Array):
			elems.append(str(ev))
		var vres: Dictionary = DeckBuilder.validate_deck(gd, p.get("cards", []) as Array, elems, starter_col, true)
		assert_true(bool(vres.get("ok", false)), "preset %s valid 30-card deck (%s)" % [str(p.get("id", "")), str(vres.get("errors", []))])

	# Negative validation checks: wrong size, >3 elements, unequipped element card, copy limit
	var bad_elems: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic"]
	var v_too_many_el: Dictionary = DeckBuilder.validate_deck(gd, presets[0]["cards"] as Array, bad_elems)
	assert_eq(bool(v_too_many_el.get("ok", true)), false, "reject > 3 equipped elements")

	var bad_cards: Array = (presets[0]["cards"] as Array).duplicate()
	bad_cards[0] = "ult_bio_apex_bloom"
	var v_wrong_el: Dictionary = DeckBuilder.validate_deck(gd, bad_cards, ["kinetic", "thermal", "gravity"])
	assert_eq(bool(v_wrong_el.get("ok", true)), false, "reject card whose element is not equipped")

	var dup_mythic: Array = (presets[0]["cards"] as Array).duplicate()
	dup_mythic[0] = "ult_uni_entropy_reversal"
	dup_mythic[1] = "ult_uni_entropy_reversal"
	var v_mythic_lim: Dictionary = DeckBuilder.validate_deck(gd, dup_mythic, ["kinetic", "thermal", "gravity"])
	assert_eq(bool(v_mythic_lim.get("ok", true)), false, "reject > 1 copy of mythic card")

	var short_deck: Array = (presets[0]["cards"] as Array).slice(0, 29)
	var v_short: Dictionary = DeckBuilder.validate_deck(gd, short_deck, ["kinetic", "thermal", "gravity"])
	assert_eq(bool(v_short.get("ok", true)), false, "reject 29-card deck")

	# Smart recommender + Enemy Briefing
	var rec: Dictionary = DeckBuilder.build_recommended_loadout(
		gd, "p3_boss_b1", ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation"], starter_col,
		{ "start_weather": "eternal_day" }
	)
	assert_true(bool(rec.get("ok", false)), "recommended loadout valid 30-card deck")
	assert_eq((rec.get("elements", []) as Array).size(), 3, "recommended loadout picks 3 elements")
	assert_true((rec.get("elements", []) as Array).has("radiation"), "recommended loadout picks boss weakness radiation")

	var brief: Dictionary = DeckBuilder.build_enemy_briefing(gd, "p3_boss_b1", reg, { "start_weather": "eternal_day" })
	assert_true((brief.get("enemies", []) as Array).size() >= 1, "enemy briefing lists enemies")
	assert_true((brief.get("weak_elements", []) as Array).has("radiation"), "enemy briefing exposes weakness")

	# BattleEngine strictly enforces equipped_elements (max 3)
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 20001, presets[0]["cards"] as Array, [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	assert_eq(eng.state.equipped_elements.size(), 3, "battle carries 3 equipped elements")
	var ok_shift: Dictionary = eng.can_shift_element("kinetic")
	assert_true(bool(ok_shift.get("ok", false)), "can shift to equipped element kinetic")
	var bad_shift: Dictionary = eng.can_shift_element("radiation")
	assert_eq(bool(bad_shift.get("ok", true)), false, "cannot shift to unequipped element radiation")
	assert_eq(str(bad_shift.get("reason", "")), "not_in_equipped_elements", "reject reason is not_in_equipped_elements")
	return true


func test_03_ep_5_to_12_story_milestones_and_overcap_play() -> bool:
	var table: Array[Dictionary] = EpProgression.get_milestone_table()
	assert_eq(table.size(), 8, "8 story-linked EP breakthrough milestones (4->5..12)")
	var expected_map: Dictionary = {
		"ch00": 5, "ch02": 6, "ch04": 7, "ch06": 8,
		"ch08": 9, "ch10": 10, "ch12": 11, "ch13": 12,
	}
	for ch_k: Variant in expected_map.keys():
		var ch_s: String = str(ch_k)
		var cer: Dictionary = EpProgression.get_milestone_ceremony(ch_s)
		assert_eq(int(cer.get("new_ep", 0)), int(expected_map[ch_k]), "ceremony %s reaches EP %d" % [ch_s, int(expected_map[ch_k])])
		assert_true(str(cer.get("ceremony_title", "")) != "", "ceremony %s has title" % ch_s)
		assert_true(str(cer.get("ceremony_text", "")) != "", "ceremony %s has narrative text" % ch_s)
		var leaks: Array[String] = reg.validate_text_spoiler_gate(str(cer.get("ceremony_text", "")), int(cer.get("chapter_num", 0)), true)
		assert_eq(leaks.size(), 0, "ceremony %s passes epistemic spoiler gate (%s)" % [ch_s, str(leaks)])

	# Verify progressive EP computation 5 -> 12
	var flags: Dictionary = {}
	for ch_k2: String in ["ch00", "ch02", "ch04", "ch06", "ch08", "ch10", "ch12", "ch13"]:
		var cer2: Dictionary = EpProgression.get_milestone_ceremony(ch_k2)
		flags[str(cer2["flag"])] = true
		var computed: int = EpProgression.compute_ep_max("", flags, [], [], gd)
		assert_eq(computed, int(expected_map[ch_k2]), "EpProgression.compute_ep_max after %s == %d" % [ch_k2, int(expected_map[ch_k2])])

	# Verify Overcap banking & playing a 12 EP Mythic Ultimate at 8 EP max!
	var deck_oc: Array = ["capacitor_array_v2", "overcap_surge_cell", "ult_thermal_supernova", "hard_shell", "pulse", "pulse", "pulse", "pulse", "pulse", "pulse"]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_boss_sweeper", "furnace", 20002, deck_oc, ["resonance_capacitor"],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "ep_max_override": 8, "overcap_enabled": true, "start_weather": "calm" }
	)
	assert_eq(eng.state.ep_max, 8, "Overcap battle starts at 8 EP max")
	assert_eq(eng.state.overcap_max_ep, 14, "8 EP max has 14 EP overcap ceiling")
	# Put ult_thermal_supernova + capacitor_array_v2 in hand deterministically
	eng.state.hand.clear()
	var cap_ci: CardInstance = eng._create_card_instance("capacitor_array_v2", [] as Array[String], eng.state.hand)
	var ult_ci: CardInstance = eng._create_card_instance("ult_thermal_supernova", [] as Array[String], eng.state.hand)
	var r_cap: Dictionary = eng.play_card(cap_ci.instance_id)
	assert_true(bool(r_cap.get("ok", false)), "play capacitor_array_v2 ok")
	assert_eq(eng.state.stored_ep, 2, "capacitor_array_v2 deposits 2 stored_ep")
	# End turn with leftover EP -> banks up to reserve cap!
	eng.end_turn([])
	assert_true(eng.state.ep >= 12, "Turn 2 releases Overcap EP >= 12 (got %d/%d)" % [eng.state.ep, eng.state.ep_max])
	assert_true(eng.state.ep > eng.state.ep_max, "Overcap EP exceeds ep_max (%d > %d)" % [eng.state.ep, eng.state.ep_max])
	var r_ult: Dictionary = eng.play_card(ult_ci.instance_id)
	assert_true(bool(r_ult.get("ok", false)), "12 EP Mythic Overcap Ultimate legally played! (%s)" % str(r_ult))
	assert_eq(eng.state.stats_overcap_plays, 1, "stats_overcap_plays incremented")
	assert_true(eng.state.stats_thermal_shocks >= 1, "ult_thermal_supernova triggered thermal_shock!")
	var vevs: Array[Dictionary] = eng.drain_visual_events()
	var saw_vfx: bool = false
	for ev: Dictionary in vevs:
		if str(ev.get("type", "")) == "card_vfx" and str((ev.get("vfx_profile", {}) as Dictionary).get("vfx_id", "")) == "vfx_ult_thermal_supernova":
			saw_vfx = true
	assert_true(saw_vfx, "card_vfx visual event emitted with unique vfx_ult_thermal_supernova")
	return true


func test_04_seven_element_signature_mechanics() -> bool:
	# 1. Kinetic: swap_pos, gather_enemies, scatter_enemies, momentum scaling
	var eng_k: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "catapult", 20010, [], [],
		{ "equipped_elements": ["kinetic", "thermal", "gravity"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var e0: Dictionary = eng_k.state.get_alive_enemies()[0]
	var orig_pt: int = eng_k.state.player_tile
	var orig_et: int = int(e0["tile"])
	var swap_ci: CardInstance = eng_k._create_card_instance("kinetic_swap_step", [] as Array[String], eng_k.state.hand)
	var r_sw: Dictionary = eng_k.play_card(swap_ci.instance_id, { "enemy_uid": int(e0["uid"]) })
	assert_true(bool(r_sw.get("ok", false)), "kinetic_swap_step played")
	assert_eq(eng_k.state.player_tile, orig_et, "swap_pos moved player to enemy tile")
	assert_eq(int(e0["tile"]), orig_pt, "swap_pos moved enemy to player tile")
	assert_true(eng_k.state.tiles_displaced_this_turn > 0, "tiles_displaced_this_turn tracked")

	var gather_ci: CardInstance = eng_k._create_card_instance("kinetic_gather_hook", [] as Array[String], eng_k.state.hand)
	assert_true(bool(eng_k.play_card(gather_ci.instance_id, { "tile": 9 }).get("ok", false)), "kinetic_gather_hook played")
	var scatter_ci: CardInstance = eng_k._create_card_instance("kinetic_scatter_blast", [] as Array[String], eng_k.state.hand)
	assert_true(bool(eng_k.play_card(scatter_ci.instance_id, { "tile": 9 }).get("ok", false)), "kinetic_scatter_blast played")

	# 2. Thermal Dual-Temperature: frostburn + chill + hot thermal_shock
	var eng_t: BattleEngine = BattleEngine.create_battle(
		gd, "z1_boss_sweeper", "furnace", 20011, [], [],
		{ "equipped_elements": ["thermal", "pressure", "gravity"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var tboss: Dictionary = eng_t.state.get_alive_enemies()[0]
	var cryo_ci: CardInstance = eng_t._create_card_instance("thermal_cryo_lance", [] as Array[String], eng_t.state.hand)
	assert_true(bool(eng_t.play_card(cryo_ci.instance_id, { "enemy_uid": int(tboss["uid"]) }).get("ok", false)), "thermal_cryo_lance played")
	assert_true((tboss["statuses"] as Dictionary).has("frostburn"), "frostburn applied")
	assert_true((tboss["statuses"] as Dictionary).has("chill"), "chill applied")
	var sh_before_ts: int = int(tboss["shield"])
	var hot_ci: CardInstance = eng_t._create_card_instance("thermal_shock_breaker", [] as Array[String], eng_t.state.hand)
	assert_true(bool(eng_t.play_card(hot_ci.instance_id, { "enemy_uid": int(tboss["uid"]) }).get("ok", false)), "thermal_shock_breaker played")
	assert_eq(eng_t.state.stats_thermal_shocks, 1, "thermal_shock triggered on frostburned boss")
	assert_true(int(tboss["shield"]) < sh_before_ts, "thermal_shock shattered boss shield")
	assert_true((tboss["statuses"] as Dictionary).has("vulnerable"), "thermal_shock applied vulnerable")

	# 3. Gravity: mass_barrier protects shield against crush + mass_crush
	var eng_g: BattleEngine = BattleEngine.create_battle(
		gd, "z1_boss_sweeper", "singularity", 20012, [], [],
		{ "equipped_elements": ["gravity", "kinetic", "pressure"], "ep_max_override": 10, "overcap_enabled": true, "end_turn_shield_crush_pct": 50, "start_weather": "calm" }
	)
	var mb_ci: CardInstance = eng_g._create_card_instance("gravity_mass_barrier", [] as Array[String], eng_g.state.hand)
	assert_true(bool(eng_g.play_card(mb_ci.instance_id, { "tile": 9 }).get("ok", false)), "gravity_mass_barrier played")
	assert_true(eng_g.state.player_statuses.has("mass_barrier"), "mass_barrier status active")
	var mc_ci: CardInstance = eng_g._create_card_instance("gravity_mass_crush", [] as Array[String], eng_g.state.hand)
	var gboss: Dictionary = eng_g.state.get_alive_enemies()[0]
	var ghp_pre: int = int(gboss["hp"])
	assert_true(bool(eng_g.play_card(mc_ci.instance_id, { "enemy_uid": int(gboss["uid"]) }).get("ok", false)), "gravity_mass_crush played")
	assert_true(int(gboss["hp"]) < ghp_pre - 2000, "mass_crush deals heavy shield+HP-scaled damage")

	# 4. Electromagnetic: overclock_charge + paralyze + EP conversion
	var eng_e: BattleEngine = BattleEngine.create_battle(
		gd, "z1_boss_sweeper", "phase_prism", 20013, [], [],
		{ "equipped_elements": ["electromagnetic", "radiation", "gravity"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var em_c1: CardInstance = eng_e._create_card_instance("em_arc_conductor", [] as Array[String], eng_e.state.hand)
	var eboss: Dictionary = eng_e.state.get_alive_enemies()[0]
	assert_true(bool(eng_e.play_card(em_c1.instance_id, { "enemy_uid": int(eboss["uid"]) }).get("ok", false)), "em_arc_conductor played")
	assert_eq(eng_e.state.em_overclock_stacks, 2, "em_overclock_stacks built to 2")
	var em_c2: CardInstance = eng_e._create_card_instance("em_overclock_discharge", [] as Array[String], eng_e.state.hand)
	var ep_pre_oc: int = eng_e.state.ep
	assert_true(bool(eng_e.play_card(em_c2.instance_id, { "enemy_uid": int(eboss["uid"]) }).get("ok", false)), "em_overclock_discharge played")
	assert_eq(eng_e.state.em_overclock_stacks, 0, "overclock stacks consumed")
	assert_true(eng_e.state.ep > ep_pre_oc - 4, "overclock refunded EP")

	# 5. Pressure: vacuum_strip strips shield & positive buffs
	var eng_p: BattleEngine = BattleEngine.create_battle(
		gd, "z1_boss_sweeper", "furnace", 20014, [], [],
		{ "equipped_elements": ["pressure", "thermal", "kinetic"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var pboss: Dictionary = eng_p.state.get_alive_enemies()[0]
	(pboss["statuses"] as Dictionary)["anchored"] = { "value": 1, "turns": 2 }
	assert_true(bool(eng_p.shift_element("pressure").get("ok", false)), "shift to equipped element pressure")
	var vac_ci: CardInstance = eng_p._create_card_instance("pressure_implosion_seal", [] as Array[String], eng_p.state.hand)
	assert_true(bool(eng_p.play_card(vac_ci.instance_id, { "enemy_uid": int(pboss["uid"]) }).get("ok", false)), "pressure_implosion_seal played")
	assert_eq(int(pboss["shield"]), 0, "vacuum_strip stripped all shield")
	assert_eq((pboss["statuses"] as Dictionary).has("anchored"), false, "vacuum_strip stripped anchored buff")

	# 6. Radiation: fission_double + pollution -> stored_ep conversion
	var eng_r: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 20015, [], [],
		{ "equipped_elements": ["radiation", "electromagnetic", "gravity"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var r0: Dictionary = eng_r.state.get_alive_enemies()[0]
	var r1: Dictionary = eng_r.state.get_alive_enemies()[1]
	eng_r._apply_pollution(r0, 200, 2)
	var fis_ci: CardInstance = eng_r._create_card_instance("rad_fission_spread", [] as Array[String], eng_r.state.hand)
	assert_true(bool(eng_r.play_card(fis_ci.instance_id, { "enemy_uid": int(r0["uid"]) }).get("ok", false)), "rad_fission_spread played")
	assert_eq(eng_r.pollution_stacks(r0), 4, "fission_double doubled pollution 2->4")
	assert_true(eng_r.pollution_stacks(r1) >= 1, "fission_double spread pollution to nearby enemy")
	var tap_ci: CardInstance = eng_r._create_card_instance("rad_reactor_tap", [] as Array[String], eng_r.state.hand)
	assert_true(bool(eng_r.play_card(tap_ci.instance_id).get("ok", false)), "rad_reactor_tap played")
	assert_true(eng_r.state.stored_ep >= 3, "rad_reactor_tap banked overcap EP from pollution (%d)" % eng_r.state.stored_ep)

	# 7. Biochemical: corrode melts shield at EOT AND negates mechanical -25% resistance!
	var eng_b: BattleEngine = BattleEngine.create_battle(
		gd, "z1_boss_sweeper", "furnace", 20016, [], [],
		{ "equipped_elements": ["biochemical", "gravity", "radiation"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var bboss: Dictionary = eng_b.state.get_alive_enemies()[0]
	assert_true(eng_b.state.enemy_is_mechanical(bboss), "boss_sweeper is mechanical")
	var dmg_uncorroded: int = eng_b.compute_damage(bboss, 1000, "element", "biochemical", 100, 100, 100)
	var acid_ci: CardInstance = eng_b._create_card_instance("bio_acid_spit", [] as Array[String], eng_b.state.hand)
	assert_true(bool(eng_b.play_card(acid_ci.instance_id, { "enemy_uid": int(bboss["uid"]) }).get("ok", false)), "bio_acid_spit played")
	var dmg_corroded: int = eng_b.compute_damage(bboss, 1000, "element", "biochemical", 100, 100, 100)
	assert_true(dmg_corroded > dmg_uncorroded, "corrode negates mechanical resistance (%d > %d)" % [dmg_corroded, dmg_uncorroded])
	var sh_pre_melt: int = int(bboss["shield"])
	eng_b.end_turn([])
	assert_true(int(bboss["shield"]) < sh_pre_melt or eng_b.state.stats_corrode_melts >= 1, "corrode melted enemy shield at EOT")
	return true


func test_05_economy_three_tier_veins_alerts_and_dual_profile_sim() -> bool:
	assert_eq(gd.planet_materials.size(), 14, "14 unique planet specialty materials loaded")
	assert_true(gd.planet_materials_by_planet.has("kepler_442b"), "Pink-Purple planet Kepler-442b material registered")
	assert_eq(str(gd.get_planet_material_for_planet("kepler_442b").get("id", "")), "mat_k442_violet_prism", "Kepler-442b specialty is mat_k442_violet_prism")
	assert_true(gd.merchant_catalog.size() >= 30, "merchant catalog has >= 30 listings (%d)" % gd.merchant_catalog.size())
	assert_eq(gd.crew_commissions.size(), 8, "8 Crew Quartermaster Commissions loaded")

	# Metroidvania Sealed Vein gating check (Mars requires pressure)
	var mars_locked: Dictionary = EconomyEngine.can_harvest_sealed_vein(gd, "mars", ["kinetic", "thermal", "gravity", "electromagnetic"], [])
	assert_eq(bool(mars_locked.get("ok", true)), false, "Mars sealed vein locked before pressure unlocked")
	var mars_open: Dictionary = EconomyEngine.can_harvest_sealed_vein(gd, "mars", ["kinetic", "thermal", "gravity", "electromagnetic", "pressure"], [])
	assert_true(bool(mars_open.get("ok", false)), "Mars sealed vein opens once pressure unlocked")

	# Dynamic Sector Alerts: deterministically selects 2 distinct visited planets
	var alerts: Array[Dictionary] = EconomyEngine.refresh_sector_alerts(gd, ["earth", "mars", "venus", "proxima_b"], 4, 202602)
	assert_eq(alerts.size(), 2, "refresh_sector_alerts spawns 2 sector alerts")
	assert_true(str(alerts[0]["planet_id"]) != str(alerts[1]["planet_id"]), "2 sector alerts target distinct planets")
	assert_eq(str(alerts[0]["alert_type"]), "star_tide_surge", "alert 0 is star_tide_surge (2x yield)")
	assert_eq(str(alerts[1]["alert_type"]), "elite_bounty", "alert 1 is elite_bounty (guaranteed Tier 3 core)")

	# Dual-profile CH00 -> CH14 economy progression simulation
	var sim_light: Dictionary = EconomyEngine.simulate_campaign_economy(gd, "mainline_light", 202602)
	var sim_comp: Dictionary = EconomyEngine.simulate_campaign_economy(gd, "completionist", 202602)
	print("  [Econ Mainline-Light] bought=%d unique=%d copies=%d earned=%d spent=%d end_cred=%d" % [
		int(sim_light["total_bought_cards"]), int(sim_light["unique_cards"]), int(sim_light["collection_copies"]),
		int(sim_light["total_credits_earned"]), int(sim_light["total_credits_spent"]),
		int((sim_light["final_wallet"] as Dictionary)["star_credits"]),
	])
	print("  [Econ Completionist]  bought=%d mythics=%d comms=%d veins=%d alerts=%d end_cred=%d" % [
		int(sim_comp["total_bought_cards"]), int(sim_comp["mythic_cards_crafted"]),
		int(sim_comp["commissions_completed"]), int(sim_comp["veins_opened"]),
		int(sim_comp["alerts_cleared"]), int((sim_comp["final_wallet"] as Dictionary)["star_credits"]),
	])
	assert_true(int(sim_light["total_bought_cards"]) >= 6, "mainline_light buys >= 6 upgrades cleanly without grinding")
	assert_true(int((sim_light["final_wallet"] as Dictionary)["star_credits"]) >= 0, "mainline_light zero negative balance / softlock")
	assert_true(int(sim_comp["mythic_cards_crafted"]) >= 4, "completionist crafts >= 4 Mythic Ultimates via cross-planet + Tier 3 cores")
	assert_eq(int(sim_comp["commissions_completed"]), 8, "completionist finishes all 8 crew commissions")
	assert_true(int(sim_comp["veins_opened"]) >= 12, "completionist opens >= 12 Metroidvania sealed veins")
	assert_true(int(sim_comp["alerts_cleared"]) >= 20, "completionist clears >= 20 dynamic sector alerts")
	assert_true(int((sim_comp["final_wallet"] as Dictionary)["star_credits"]) < int(sim_comp["total_credits_earned"]), "zero runaway inflation (completionist spends earned currency)")
	return true


func test_06_v1_to_v2_save_migration_and_roundtrip() -> bool:
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	var pd: PrologueData = pd_res["data"] as PrologueData
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)

	# Simulate loading a legacy v1 save dictionary without card_collection or deck_presets
	var legacy_v1: Dictionary = {
		"version": 1,
		"started": true,
		"hero_name": "江渡",
		"guide_name": "苏未晞",
		"current_area": "p5_dock",
		"core_id": "furnace",
		"modules": ["entropy_expander"],
		"deck_entries": [{ "card_id": "pulse", "mutations": [] }, { "card_id": "deflagration", "mutations": [] }],
		"shards": 120,
		"flags": { "m2_em_unlocked": true },
	}
	assert_true(st.apply_save_dict(legacy_v1), "legacy v1 save migrates cleanly into v2")
	assert_true(DeckBuilder.count_total_copies(st.card_collection) >= 48, "v1 migration seeds starter collection")
	assert_true(int(st.card_collection.get("deflagration", 0)) >= 1, "v1 deck cards preserved in collection")
	st.ensure_v2_presets_initialized(gd)
	assert_eq(st.deck_presets.size(), 5, "5 presets initialized after migration")
	var cer: Dictionary = st.claim_ep_milestone("ch02")
	assert_true(bool(cer.get("claimed", false)), "claim_ep_milestone ch02 succeeds once")
	st.add_planet_material("mat_k442_violet_prism", 5)
	st.entropy_dust = 77
	st.singularity_cores = 2
	assert_eq(st.save_game(), OK, "v2 save_game OK")

	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.set_prologue_data(pd)
	st2.set_save_path_for_test(TEST_SAVE_PATH)
	assert_true(st2.load_game(), "v2 load_game OK")
	assert_eq(st2.deck_presets.size(), 5, "5 presets persisted")
	assert_eq(int(st2.planet_materials.get("mat_k442_violet_prism", 0)), 5, "planet_materials persisted")
	assert_eq(st2.entropy_dust, 77, "entropy_dust persisted")
	assert_eq(st2.singularity_cores, 2, "singularity_cores persisted")
	assert_true(st2.ep_milestones_claimed.has("ch02"), "ep_milestones_claimed persisted")
	st.free()
	st2.free()
	return true


func test_07_ten_thousand_random_bot_turns_zone_invariant() -> bool:
	var bot: StrategyBot = StrategyBot.new()
	var rng: BattleRng = BattleRng.new()
	rng.init_seed(20261229)
	var elem_triples: Array[Array] = [
		["kinetic", "thermal", "gravity"],
		["electromagnetic", "radiation", "pressure"],
		["biochemical", "gravity", "thermal"],
		["kinetic", "pressure", "electromagnetic"],
		["radiation", "biochemical", "kinetic"],
	]
	var encs: Array[String] = ["z1_riot_pair", "z1_boss_sweeper", "c4_boss_c1", "n8_boss_n1", "k12_boss_p12", "e13_boss_shepherd"]
	var total_turns: int = 0
	var zone_errors: int = 0
	var battles: int = 0

	# Build a full collection once for stress testing all 192 cards
	var full_col: Dictionary = {}
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		var lim: int = DeckBuilder.copy_limit_for_card(cdef)
		if lim > 0:
			full_col[cid] = lim

	while total_turns < 10000:
		battles += 1
		var triple_raw: Array = elem_triples[battles % elem_triples.size()]
		var triple: Array[String] = []
		for el_v: Variant in triple_raw:
			triple.append(str(el_v))
		var enc_id: String = encs[battles % encs.size()]
		var deck: Array[String] = DeckBuilder._assemble_30_card_deck(gd, triple, full_col, triple, "")
		var ep_val: int = 5 + (battles % 8) # 5..12 EP
		var eng: BattleEngine = BattleEngine.create_battle(
			gd, enc_id, "phase_prism", 90000 + battles * 17, deck, ["entropy_expander"],
			{ "equipped_elements": triple, "ep_max_override": ep_val, "overcap_enabled": true }
		)
		var t_guard: int = 0
		while eng.state.result == "ongoing" and t_guard < 35 and total_turns < 10000:
			t_guard += 1
			total_turns += 1
			# Mix smart tactical turns with random legal plays to stress every branch
			if (total_turns % 3) == 0:
				var legal_acts: int = 0
				while eng.state.result == "ongoing" and eng.state.phase == "player" and legal_acts < 6:
					legal_acts += 1
					var played_any: bool = false
					for ci: CardInstance in eng.state.hand.duplicate():
						var cdef: Dictionary = gd.get_card(ci.card_id)
						var tgts: Array[Dictionary] = bot._candidate_targets(eng, cdef)
						if not tgts.is_empty():
							var pick_t: Dictionary = tgts[rng.randi_range(0, tgts.size() - 1)]
							if bool(eng.can_play_card(ci.instance_id, pick_t).get("ok", false)):
								eng.play_card(ci.instance_id, pick_t)
								played_any = true
								break
					if not played_any:
						break
				if eng.state.result == "ongoing" and eng.state.phase == "player":
					eng.end_turn([])
			else:
				bot.play_turn(eng)
			if not eng.state.check_zone_invariant().is_empty():
				zone_errors += 1
	print("  [Stress] completed %d random+tactical legal turns across %d v2.0 battles, zone_errors=%d" % [total_turns, battles, zone_errors])
	assert_true(total_turns >= 10000, "executed >= 10,000 legal turns (%d)" % total_turns)
	assert_eq(zone_errors, 0, "ZERO zone invariant errors across 10,000 legal turns")
	return true
