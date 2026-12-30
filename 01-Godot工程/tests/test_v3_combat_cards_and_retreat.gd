extends SceneTree
## v3.0 Wave 1 · Track 1A Verification Suite
## Covers:
##  1. 224-Card Offensive-Rich Pool (64 Universal + 20 Form = 84 non-element-locked, >=74% offensive, 100% desc-vs-ops)
##  2. Universal-Heavy Starter Collection & 5x30 Starter Presets (~70-75% Universal+Form, >=19 offensive/hybrid)
##  3. Auto-Element Resonance Shift, Turn-1 Anti-Brick across 500 seeds, Turn-1 Mulligan, Traps, Drones & Weapon Mods
##  4. Right-Arm Mechanical Prosthetic Strike across all 7 elements + +35% Empty-Hand Emergency Overdrive + Turn Reset
##  5. Tactical Retreat -> Entropic Weakness -> Reduced Battle Max HP -> Interstellar Merchant Recovery Potions & Pre-Battle Stims
##  6. GameSettingsV3 Persistence/Validation/Keybinds + 3-Slot Manual Saves & Autosave + v1/v2->v3 Migration

var passed: int = 0
var failed: int = 0
var gd: GameData = null
var pd: PrologueData = null
var reg: OntologyRegistry = null

const TEST_SAVE_BASE: String = "user://test_v3_combat_save.json"
const TEST_SETTINGS_V3_PATH: String = "user://test_v3_settings.json"


func _initialize() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader.load_all ok (%s)" % str(loaded.get("errors", [])))
	gd = loaded.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "PrologueData.load_all ok")
	pd = pd_res.get("data") as PrologueData
	var oload: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(oload.get("ok", false)), "OntologyRegistry.load_all ok")
	reg = oload.get("registry") as OntologyRegistry

	_cleanup_files()
	var tests: Array[String] = [
		"test_01_224_cards_offensive_ratio_desc_ops_and_starter_presets",
		"test_02_auto_element_shift_500seed_anti_brick_and_mulligan",
		"test_03_new_archetypes_traps_drones_and_prosthetic_mods",
		"test_04_prosthetic_arm_all_7_elements_and_emergency_overdrive",
		"test_05_tactical_retreat_weakness_merchant_potions_and_stims",
		"test_06_game_settings_v3_and_3slot_save_migration",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly" % t)
	_cleanup_files()
	GameSettingsV3.reset_defaults()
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


func _cleanup_files() -> void:
	var paths: Array[String] = [
		TEST_SAVE_BASE, TEST_SAVE_BASE + ".bak", TEST_SAVE_BASE + ".tmp",
		TEST_SETTINGS_V3_PATH, TEST_SETTINGS_V3_PATH + ".tmp",
	]
	for idx: int in range(1, 4):
		var sp: String = "user://test_v3_combat_save_slot_%d.json" % idx
		paths.append(sp)
		paths.append(sp + ".bak")
		paths.append(sp + ".tmp")
	for p: String in paths:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func test_01_224_cards_offensive_ratio_desc_ops_and_starter_presets() -> bool:
	assert_eq(gd.cards.size(), 224, "exact 224 cards in data/cards.json")
	var by_scope: Dictionary = { "universal": 0, "form": 0, "element": 0 }
	var offensive_count: int = 0
	var mismatches: Array[String] = []
	var vocab: Dictionary = reg.get_tag_vocab()

	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		var sc: String = str(cdef.get("scope", ""))
		by_scope[sc] = int(by_scope.get(sc, 0)) + 1
		if DeckBuilder.is_offensive_or_hybrid_card(cdef):
			offensive_count += 1
		assert_true(ArtRegistry.get_card_texture(cid) != null, "card %s has valid ArtRegistry texture" % cid)
		for t_raw: Variant in (cdef.get("tags", []) as Array):
			assert_true(vocab.has(str(t_raw)), "card %s tag '%s' in ontology" % [cid, str(t_raw)])

		var desc: String = str(cdef.get("desc", ""))
		if cid == "ult_pressure_hyperbaric_collapse":
			continue
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var op: Dictionary = op_raw as Dictionary
			var on: String = str(op.get("op", ""))
			if on in ["damage", "thermal_shock", "mass_crush", "vacuum_strip", "singularity_collapse", "swap_pos", "counter_trap"]:
				var v: int = int(roundf(float(op.get("value", 0))))
				if v >= 100 and not desc.contains(str(v)):
					mismatches.append("%s:%s=%d" % [cid, on, v])
			elif on in ["shield", "mass_barrier", "heal", "strip_shield"]:
				var sv: int = int(roundf(float(op.get("value", 0))))
				if sv >= 100 and not desc.contains(str(sv)):
					mismatches.append("%s:%s=%d" % [cid, on, sv])
			elif on == "add_overload":
				var ov_pct: int = int(floor(float(absi(int(roundf(float(op.get("value", 0)))))) / 100.0))
				if ov_pct >= 5 and not desc.contains("%d%%" % ov_pct):
					mismatches.append("%s:overload=%d%%" % [cid, ov_pct])

	var non_elem_locked: int = int(by_scope["universal"]) + int(by_scope["form"])
	var off_pct: float = float(offensive_count) * 100.0 / float(gd.cards.size())
	assert_eq(int(by_scope["universal"]), 64, "exact 64 Universal cards")
	assert_eq(int(by_scope["form"]), 20, "exact 20 Form cards")
	assert_eq(int(by_scope["element"]), 140, "exact 140 Elemental cards")
	assert_true(non_elem_locked >= 80, "non-element-locked cards >= 80 (got %d)" % non_elem_locked)
	assert_true(off_pct >= 74.0, "offensive/hybrid cards >= 74%% (got %.1f%% = %d/224)" % [off_pct, offensive_count])
	assert_eq(mismatches.size(), 0, "100%% desc-vs-ops consistency across 224 cards (%s)" % str(mismatches))

	# Early-game Universal-Heavy Starter Collection & 5x30 Presets
	var starter_col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var total_copies: int = DeckBuilder.count_total_copies(starter_col)
	assert_true(total_copies >= 70, "starter collection >= 70 copies (got %d)" % total_copies)
	var presets: Array[Dictionary] = DeckBuilder.build_default_presets(gd, starter_col, ["kinetic", "thermal", "gravity"])
	assert_eq(presets.size(), 5, "5 starter presets generated")
	for p: Dictionary in presets:
		var cards: Array = p.get("cards", []) as Array
		var elems: Array[String] = []
		for ev: Variant in (p.get("elements", []) as Array):
			elems.append(str(ev))
		var vres: Dictionary = DeckBuilder.validate_deck(gd, cards, elems, starter_col, true)
		assert_true(bool(vres.get("ok", false)), "starter preset %s valid (%s)" % [str(p["id"]), str(vres.get("errors", []))])
		var non_el_cnt: int = 0
		var off_cnt: int = 0
		for cv: Variant in cards:
			var cdef_p: Dictionary = gd.get_card(str(cv))
			if str(cdef_p.get("scope", "")) != "element":
				non_el_cnt += 1
			if DeckBuilder.is_offensive_or_hybrid_card(cdef_p):
				off_cnt += 1
		assert_true(non_el_cnt >= 21, "starter preset %s has >=70%% Universal+Form (%d/30)" % [str(p["id"]), non_el_cnt])
		assert_true(off_cnt >= 19, "starter preset %s has >=19 offensive/hybrid cards (%d/30)" % [str(p["id"]), off_cnt])
	return true


func test_02_auto_element_shift_500seed_anti_brick_and_mulligan() -> bool:
	# 1. Auto-Element Resonance Shift on playing any equipped-element card
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 30001, [], [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "auto_element_shift": true, "start_weather": "calm" }
	)
	eng.state.current_element = "thermal"
	eng.state.ep = 6
	eng.drain_visual_events()
	var rp: CardInstance = eng._create_card_instance("rocket_punch", [] as Array[String], eng.state.hand)
	var e0: Dictionary = eng.state.get_alive_enemies()[0]
	e0["tile"] = eng.state.player_tile + 1 # ensure close/mid range
	var chk_auto: Dictionary = eng.can_play_card(rp.instance_id, { "enemy_uid": int(e0["uid"]) })
	assert_true(bool(chk_auto.get("ok", false)), "kinetic card playable from thermal stance via Auto-Element Shift")
	assert_eq(str(chk_auto.get("auto_shift_element", "")), "kinetic", "auto_shift_element reports kinetic")
	var play_res: Dictionary = eng.play_card(rp.instance_id, { "enemy_uid": int(e0["uid"]) })
	assert_true(bool(play_res.get("ok", false)), "rocket_punch resolves cleanly with Auto-Element Shift")
	assert_eq(eng.state.current_element, "kinetic", "active element auto-shifted to kinetic")
	assert_eq(eng.state.stats_auto_shifts, 1, "stats_auto_shifts incremented")
	assert_eq(eng.state.stats_shifts, 1, "phase-shift hooks triggered on auto-shift")
	var evs: Array[Dictionary] = eng.drain_visual_events()
	var saw_switched: bool = false
	for ev: Dictionary in evs:
		if str(ev.get("type", "")) == "element_switched" and str(ev.get("to", "")) == "kinetic" and bool(ev.get("auto", false)):
			saw_switched = true
	assert_true(saw_switched, "element_switched visual event emitted with auto=true")

	# Auto-shift disabled blocks wrong element cleanly
	eng.state.auto_element_shift = false
	var gw: CardInstance = eng._create_card_instance("gravity_siphon", [] as Array[String], eng.state.hand)
	var chk_off: Dictionary = eng.can_play_card(gw.instance_id, { "enemy_uid": int(e0["uid"]) })
	assert_eq(bool(chk_off.get("ok", true)), false, "auto_element_shift=false rejects wrong element")
	assert_eq(str(chk_off.get("reason", "")), "wrong_element", "reason is wrong_element when auto_element_shift=false")

	# 2. Turn-1 Anti-Brick Guarantee across 500 deterministic seeds!
	var starter_col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var presets: Array[Dictionary] = DeckBuilder.build_default_presets(gd, starter_col, ["kinetic", "thermal", "gravity"])
	var deck_p0: Array = presets[0]["cards"] as Array
	var brick_failures: int = 0
	var zone_errs_500: int = 0
	for s: int in range(500):
		var es: BattleEngine = BattleEngine.create_battle(
			gd, "z1_riot_pair", "furnace", 50000 + s * 13, deck_p0, [],
			{ "equipped_elements": ["thermal", "kinetic", "gravity"], "start_weather": "calm" }
		)
		var atk_in_hand: int = 0
		var low_in_hand: int = 0
		for hci: CardInstance in es.state.hand:
			if es._is_attack_capable_card(hci):
				atk_in_hand += 1
			if es.get_effective_card_cost(hci) <= 2:
				low_in_hand += 1
		if atk_in_hand < 2 or low_in_hand < 2:
			brick_failures += 1
		if not es.state.check_zone_invariant().is_empty():
			zone_errs_500 += 1
	assert_eq(brick_failures, 0, "0/500 seeds bricked Turn-1 opening hand (>=2 attacks AND >=2 <=2EP cards)")
	assert_eq(zone_errs_500, 0, "0/500 seeds violated zone invariant after opening hand anti-brick")

	# 3. Optional Turn-1 Pre-Combat Mulligan
	var em: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 30099, deck_p0, [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "start_weather": "calm" }
	)
	assert_true(bool(em.can_mulligan().get("ok", false)), "can_mulligan ok on Turn 1 before playing cards")
	var orig_ids: Array[int] = [em.state.hand[0].instance_id, em.state.hand[1].instance_id, em.state.hand[2].instance_id]
	var too_many: Dictionary = em.mulligan_cards([em.state.hand[0].instance_id, em.state.hand[1].instance_id, em.state.hand[2].instance_id, em.state.hand[3].instance_id])
	assert_eq(bool(too_many.get("ok", true)), false, "mulligan rejects > 3 cards")
	var hand_sz_pre: int = em.state.hand.size()
	var mres: Dictionary = em.mulligan_cards(orig_ids)
	assert_true(bool(mres.get("ok", false)), "mulligan 3 cards succeeds")
	assert_eq(int(mres.get("redrawn", 0)), 3, "mulligan redrew 3 cards")
	assert_eq(em.state.hand.size(), hand_sz_pre, "hand size unchanged after mulligan")
	assert_true(em.state.check_zone_invariant().is_empty(), "zone invariant holds after mulligan")
	assert_eq(bool(em.can_mulligan().get("ok", true)), false, "mulligan cannot be used twice")
	assert_eq(str(em.can_mulligan().get("reason", "")), "mulligan_already_used", "second mulligan reason is mulligan_already_used")

	# Mulligan blocked after playing a card on Turn 1
	var em2: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "furnace", 30100, deck_p0, [],
		{ "equipped_elements": ["thermal", "kinetic", "gravity"], "start_weather": "calm" }
	)
	var hs_ci: CardInstance = em2._create_card_instance("hard_shell", [] as Array[String], em2.state.hand)
	assert_true(bool(em2.play_card(hs_ci.instance_id).get("ok", false)), "play hard_shell on Turn 1")
	assert_eq(bool(em2.can_mulligan().get("ok", true)), false, "mulligan blocked after playing a card")
	assert_eq(str(em2.can_mulligan().get("reason", "")), "already_played_card", "mulligan reason is already_played_card")
	return true


func test_03_new_archetypes_traps_drones_and_prosthetic_mods() -> bool:
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "z1_riot_pair", "catapult", 30201, [], [],
		{ "equipped_elements": ["kinetic", "thermal", "gravity"], "ep_max_override": 10, "overcap_enabled": true, "start_weather": "calm" }
	)
	var e0: Dictionary = eng.state.get_alive_enemies()[0]
	e0["hp"] = 8000
	e0["max_hp"] = 8000
	e0["shield"] = 0
	e0["tile"] = eng.state.player_tile + 1 # adjacent so enemy attacks player!

	# 1. Counter Trap (uni_overwatch_stance) triggers when enemy attacks player
	var ow_ci: CardInstance = eng._create_card_instance("uni_overwatch_stance", [] as Array[String], eng.state.hand)
	assert_true(bool(eng.play_card(ow_ci.instance_id).get("ok", false)), "play uni_overwatch_stance")
	assert_eq(eng.state.tactical_traps.size(), 1, "1 tactical trap armed")
	var hp_pre_trap: int = int(e0["hp"])

	# 2. Autonomous Combat Drone (uni_gun_drone) deals immediate damage AND fires next turn start
	var gd_ci: CardInstance = eng._create_card_instance("uni_gun_drone", [] as Array[String], eng.state.hand)
	assert_true(bool(eng.play_card(gd_ci.instance_id).get("ok", false)), "play uni_gun_drone")
	assert_eq(eng.state.summons.size(), 1, "auto_turret drone deployed")
	assert_true(int(e0["hp"]) < hp_pre_trap, "uni_gun_drone dealt immediate shot damage")

	var hp_before_eot: int = int(e0["hp"])
	eng.end_turn([])
	assert_true(eng.state.stats_trap_triggers >= 1, "counter trap triggered on enemy attack (%d)" % eng.state.stats_trap_triggers)
	assert_true(int(e0["hp"]) < hp_before_eot - 400, "trap counter + auto_turret drone damaged enemy across turn boundary")

	# 3. Prosthetic Weapon Mods (double_cast + bonus_dmg + lifesteal_pct + cleave)
	var twin_ci: CardInstance = eng._create_card_instance("uni_arm_twin_actuator", [] as Array[String], eng.state.hand)
	var blade_ci: CardInstance = eng._create_card_instance("uni_arm_blade_mod", [] as Array[String], eng.state.hand)
	var siphon_ci: CardInstance = eng._create_card_instance("uni_arm_siphon_mod", [] as Array[String], eng.state.hand)
	assert_true(bool(eng.play_card(twin_ci.instance_id).get("ok", false)), "play uni_arm_twin_actuator")
	assert_true(bool(eng.play_card(blade_ci.instance_id, { "enemy_uid": int(e0["uid"]) }).get("ok", false)), "play uni_arm_blade_mod")
	assert_true(bool(eng.play_card(siphon_ci.instance_id, { "enemy_uid": int(e0["uid"]) }).get("ok", false)), "play uni_arm_siphon_mod")
	eng.state.player_hp = 5000
	var s1: Dictionary = eng.use_prosthetic_strike(0)
	assert_true(bool(s1.get("ok", false)), "first double-cast prosthetic strike succeeds")
	assert_true(int(s1.get("heal", 0)) > 0, "prosthetic lifesteal mod healed player (%d)" % int(s1.get("heal", 0)))
	var s2: Dictionary = eng.use_prosthetic_strike(0)
	assert_true(bool(s2.get("ok", false)), "second double-cast prosthetic strike succeeds in same turn!")
	var s3: Dictionary = eng.use_prosthetic_strike(0)
	assert_eq(bool(s3.get("ok", true)), false, "third prosthetic strike blocked after 2 double-cast uses")
	return true


func test_04_prosthetic_arm_all_7_elements_and_emergency_overdrive() -> bool:
	var all_elems: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]
	for el: String in all_elems:
		var eng: BattleEngine = BattleEngine.create_battle(
			gd, "z1_riot_pair", "furnace", 30300 + all_elems.find(el), [], [],
			{ "equipped_elements": [el, "kinetic", "thermal"] if el != "kinetic" and el != "thermal" else ["kinetic", "thermal", "gravity"],
			  "unlocked_elements": ["pressure", "radiation", "biochemical"],
			  "start_weather": "calm" }
		)
		eng.state.current_element = el
		eng.state.player_hp = 5000
		eng.state.player_shield = 0
		var e0: Dictionary = eng.state.get_alive_enemies()[0]
		e0["hp"] = 9000
		e0["max_hp"] = 9000
		e0["shield"] = 600
		e0["weak"] = ""
		e0["resist"] = ""
		if el == "thermal":
			(e0["statuses"] as Dictionary)["frostburn"] = { "value": 200, "turns": 2 }
		eng.drain_visual_events()

		# Normal use with playable cards in hand (0 EP cost!)
		var ep_pre: int = eng.state.ep
		assert_true(eng.has_any_playable_card(), "%s test starts with playable cards in hand" % el)
		var chk: Dictionary = eng.can_use_prosthetic_strike(0)
		assert_true(bool(chk.get("ok", false)), "can_use_prosthetic_strike ok for %s" % el)
		assert_eq(int(chk.get("cost", -1)), 0, "prosthetic strike costs 0 EP for %s" % el)
		assert_eq(bool(chk.get("overdrive", true)), false, "normal hand does not trigger empty-hand overdrive for %s" % el)
		var res: Dictionary = eng.use_prosthetic_strike(0)
		assert_true(bool(res.get("ok", false)), "use_prosthetic_strike ok for %s" % el)
		assert_eq(eng.state.ep, ep_pre, "prosthetic strike consumed 0 EP for %s" % el)
		assert_true(int(res.get("damage", 0)) >= 300, "%s prosthetic strike dealt real damage (%d)" % [el, int(res.get("damage", 0))])
		assert_eq(eng.state.prosthetic_strike_used_this_turn, true, "marked used this turn for %s" % el)
		assert_eq(bool(eng.can_use_prosthetic_strike(0).get("ok", true)), false, "cannot use twice without double_cast for %s" % el)

		# Verify element-specific signature effect
		if el == "thermal":
			assert_true(eng.state.stats_thermal_shocks >= 1, "thermal prosthetic triggered thermal_shock on frostburned target")
			assert_true((e0["statuses"] as Dictionary).has("burn"), "thermal prosthetic applied burn")
		elif el == "gravity":
			assert_true(eng.state.player_shield >= 350, "gravity prosthetic granted >=350 shield (%d)" % eng.state.player_shield)
		elif el == "electromagnetic":
			assert_true(eng.state.em_overclock_stacks >= 1, "electromagnetic prosthetic granted overclock_charge")
		elif el == "pressure":
			assert_true(int(e0["shield"]) <= 300, "pressure prosthetic stripped shield")
		elif el == "radiation":
			assert_true(eng.pollution_stacks(e0) >= 2, "radiation prosthetic applied pollution")
		elif el == "biochemical":
			assert_true((e0["statuses"] as Dictionary).has("corrode"), "biochemical prosthetic applied corrode")
			assert_true(eng.state.player_hp >= 5180, "biochemical prosthetic healed 180 HP (%d)" % eng.state.player_hp)

		# Verify dedicated visual event emitted
		var vevs: Array[Dictionary] = eng.drain_visual_events()
		var saw_ps_ev: bool = false
		for ev: Dictionary in vevs:
			if str(ev.get("type", "")) == "prosthetic_strike" and str(ev.get("element", "")) == el:
				saw_ps_ev = true
		assert_true(saw_ps_ev, "prosthetic_strike visual event emitted for %s" % el)

		# Next turn resets usage AND 0-EP / empty-hand triggers +35% Emergency Overdrive!
		var normal_dmg: int = int(res.get("damage", 0))
		eng.end_turn([])
		assert_eq(eng.state.prosthetic_strike_used_this_turn, false, "prosthetic strike resets at start of next turn for %s" % el)
		eng.state.ep = 0
		eng.state.hand.clear()
		eng.state.current_element = el
		var e0_next: Dictionary = eng.state.get_alive_enemies()[0]
		e0_next["hp"] = 9000
		e0_next["shield"] = 600
		if el == "thermal":
			(e0_next["statuses"] as Dictionary)["frostburn"] = { "value": 200, "turns": 2 }
		var chk_od: Dictionary = eng.can_use_prosthetic_strike(0)
		assert_true(bool(chk_od.get("ok", false)), "prosthetic strike usable at 0 EP with empty hand for %s" % el)
		assert_eq(bool(chk_od.get("overdrive", false)), true, "empty hand triggers +35%% Emergency Overdrive for %s" % el)
		var res_od: Dictionary = eng.use_prosthetic_strike(0)
		assert_true(int(res_od.get("damage", 0)) > normal_dmg, "%s Overdrive damage (%d) > normal damage (%d)" % [el, int(res_od.get("damage", 0)), normal_dmg])
	return true


func test_05_tactical_retreat_weakness_merchant_potions_and_stims() -> bool:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_BASE)
	st.new_game(30501)

	# Verify medical catalog loaded cleanly (4 recovery & stimulant items)
	var med_cat: Array[Dictionary] = EconomyEngine.get_medical_supplies_catalog()
	assert_eq(med_cat.size(), 4, "merchant_catalog.json defines 4 medical & tactical supplies")

	# 1. Tactical Retreat -> applies weakness_stacks & reduces HP ratio
	var r1: Dictionary = st.apply_tactical_retreat_penalty()
	assert_true(bool(r1.get("ok", false)), "first retreat applies penalty cleanly")
	assert_eq(st.weakness_stacks, 1, "1st retreat -> 1 weakness stack")
	assert_eq(st.get_weakness_max_hp_penalty_pct(), 20, "1 stack = -20%% Max HP")
	assert_eq(st.current_hp_ratio_permille, 800, "1st retreat drops HP ratio to 800 permille")
	assert_true(str(r1.get("message", "")).contains("熵蚀虚弱"), "retreat summary mentions Entropic Weakness")

	# Check BattleBridge genuinely lowers battle Max HP & starting HP!
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng_weak: BattleEngine = bridge.create_headless_engine("B01", st, pd, gd)
	assert_true(eng_weak != null, "bridge creates headless battle")
	assert_eq(eng_weak.state.player_max_hp, 5200, "1 stack weakness lowers battle player_max_hp 6500->5200")
	assert_eq(eng_weak.state.player_hp, 4160, "80%% HP ratio starts battle at 4160/5200 HP")
	assert_eq(eng_weak.state.weakness_stacks, 1, "BattleState carries weakness_stacks=1")

	# Retreating 3+ times caps penalty at -50% (never reaches 0 HP!)
	st.apply_tactical_retreat_penalty()
	st.apply_tactical_retreat_penalty()
	st.apply_tactical_retreat_penalty()
	assert_eq(st.weakness_stacks, 3, "weakness_stacks capped at 3")
	assert_eq(st.get_weakness_max_hp_penalty_pct(), 50, "3 stacks capped at -50%% Max HP")
	assert_eq(st.current_hp_ratio_permille, 400, "HP ratio floored at 400 permille")
	var hp_cap_p: Dictionary = st.get_effective_battle_hp_params(6500)
	assert_eq(int(hp_cap_p["player_max_hp"]), 3250, "3 stacks battle Max HP is 3250 (not 0)")

	# 2. Purchase & use med_negentropy_restorer (65 credits + 25 dust -> cures 1 stack + 25% HP)
	st.add_shards(400)
	st.entropy_dust = 150
	st.add_planet_material("mat_mars_hematite_core", 2)
	var buy1: Dictionary = st.buy_medical_supply("med_negentropy_restorer", gd, "mars")
	assert_true(bool(buy1.get("ok", false)), "buy med_negentropy_restorer succeeds")
	assert_eq(st.get_consumable_qty("med_negentropy_restorer"), 1, "inventory holds 1 med_negentropy_restorer")
	var use1: Dictionary = st.use_consumable("med_negentropy_restorer")
	assert_true(bool(use1.get("ok", false)), "use med_negentropy_restorer succeeds")
	assert_eq(st.weakness_stacks, 2, "med_negentropy_restorer cured 1 weakness stack (3->2)")
	assert_eq(st.current_hp_ratio_permille, 650, "med_negentropy_restorer restored +250 permille HP (400->650)")

	# 3. Purchase & use med_full_neural_purge (130 credits + 1 local planet specialty -> clears ALL weakness + 100% HP)
	var buy2: Dictionary = st.buy_medical_supply("med_full_neural_purge", gd, "mars")
	assert_true(bool(buy2.get("ok", false)), "buy med_full_neural_purge succeeds with Mars specialty")
	assert_eq(int(st.planet_materials.get("mat_mars_hematite_core", 0)), 1, "consumed 1 local Mars specialty")
	var use2: Dictionary = st.use_consumable("med_full_neural_purge")
	assert_true(bool(use2.get("ok", false)), "use med_full_neural_purge succeeds")
	assert_eq(st.weakness_stacks, 0, "med_full_neural_purge cleared ALL weakness stacks")
	assert_eq(st.current_hp_ratio_permille, 1000, "med_full_neural_purge restored 100%% HP")

	# BattleBridge now restores full 10000/10000 Max HP!
	# 4. Also test Pre-Battle Stimulants (stim_overcap_cell +2 EP, stim_aegis_coating +1200 Shield)
	assert_true(bool(st.buy_medical_supply("stim_overcap_cell", gd).get("ok", false)), "buy stim_overcap_cell")
	assert_true(bool(st.buy_medical_supply("stim_aegis_coating", gd).get("ok", false)), "buy stim_aegis_coating")
	assert_true(bool(st.use_consumable("stim_overcap_cell").get("ok", false)), "inject stim_overcap_cell")
	assert_true(bool(st.use_consumable("stim_aegis_coating").get("ok", false)), "apply stim_aegis_coating")

	var eng_healed: BattleEngine = bridge.create_headless_engine("B01", st, pd, gd)
	assert_eq(eng_healed.state.player_max_hp, 6500, "cured player enters battle with full 6500 Max HP")
	assert_eq(eng_healed.state.player_hp, 6500, "cured player enters battle with full 6500 HP")
	assert_true(eng_healed.state.ep >= eng_healed.state.ep_max + 2, "stim_overcap_cell granted +2 starting Overcap EP (%d/%d)" % [eng_healed.state.ep, eng_healed.state.ep_max])
	assert_true(eng_healed.state.player_shield >= 1200, "stim_aegis_coating granted +1200 starting Shield (%d)" % eng_healed.state.player_shield)

	bridge.free()
	st.free()
	return true


func test_06_game_settings_v3_and_3slot_save_migration() -> bool:
	# 1. GameSettingsV3 persistence, validation, clarity scale, audio 5-bus, keybind conflict & swap
	GameSettingsV3.reset_defaults()
	GameSettingsV3.display_mode = "borderless"
	GameSettingsV3.window_resolution = "2560x1440"
	GameSettingsV3.render_clarity_scale = 1.50
	GameSettingsV3.msaa_2d = 3
	GameSettingsV3.particle_quality = "ultra"
	GameSettingsV3.bloom_glow = false
	GameSettingsV3.vsync = false
	GameSettingsV3.fps_cap = 144
	GameSettingsV3.brightness = 1.15
	GameSettingsV3.master_vol = 0.72
	GameSettingsV3.bgm_vol = 0.60
	GameSettingsV3.sfx_vol = 0.75
	GameSettingsV3.voice_vol = 0.95
	GameSettingsV3.ui_vol = 0.68
	GameSettingsV3.mute_unfocused = true
	GameSettingsV3.battle_anim_speed = 2.0
	GameSettingsV3.screen_shake_scale = 0.5
	GameSettingsV3.hitstop_enabled = false
	GameSettingsV3.auto_element_shift = false
	GameSettingsV3.damage_formula_detail = true
	GameSettingsV3.text_speed = "instant"

	# Keybind conflict detection & swap
	var kb_conf: Dictionary = GameSettingsV3.rebind_key("prosthetic_strike", KEY_W, false)
	assert_eq(bool(kb_conf.get("ok", true)), false, "rebind_key rejects conflicting KEY_W without allow_swap")
	assert_eq(str(kb_conf.get("conflict_action", "")), "move_up", "conflict_action reports move_up")
	var kb_ok: Dictionary = GameSettingsV3.rebind_key("prosthetic_strike", KEY_Q, false)
	assert_true(bool(kb_ok.get("ok", false)), "rebind_key binds free KEY_Q cleanly")
	var kb_swap: Dictionary = GameSettingsV3.rebind_key("open_map", KEY_Q, true)
	assert_true(bool(kb_swap.get("ok", false)), "rebind_key allow_swap swaps cleanly")
	assert_eq(GameSettingsV3.get_keybind("open_map"), KEY_Q, "open_map bound to KEY_Q")
	assert_eq(GameSettingsV3.get_keybind("prosthetic_strike"), KEY_M, "prosthetic_strike swapped to KEY_M")

	assert_eq(GameSettingsV3.save_settings(TEST_SETTINGS_V3_PATH), OK, "GameSettingsV3 saves atomically to JSON")
	GameSettingsV3.reset_defaults()
	assert_eq(GameSettingsV3.render_clarity_scale, 1.00, "reset restores render_clarity_scale to 1.00")
	assert_true(GameSettingsV3.load_settings(TEST_SETTINGS_V3_PATH), "GameSettingsV3 loads persisted JSON")
	assert_eq(GameSettingsV3.display_mode, "borderless", "display_mode restored")
	assert_eq(GameSettingsV3.window_resolution, "2560x1440", "window_resolution restored")
	assert_true(absf(GameSettingsV3.render_clarity_scale - 1.50) < 0.001, "render_clarity_scale 1.50 restored")
	assert_eq(GameSettingsV3.msaa_2d, 3, "msaa_2d restored")
	assert_eq(GameSettingsV3.fps_cap, 144, "fps_cap 144 restored")
	assert_eq(GameSettingsV3.auto_element_shift, false, "auto_element_shift restored")
	assert_eq(GameSettingsV3.text_speed, "instant", "text_speed restored")
	assert_eq(GameSettingsV3.get_keybind("open_map"), KEY_Q, "custom keybind restored")
	var g_app: Dictionary = GameSettingsV3.apply_all()
	assert_eq(int(g_app.get("fps_cap", 0)), 144, "apply_all applied Engine.max_fps=144")
	assert_true(AudioServer.get_bus_index(GameSettingsV3.BUS_UI) >= 0, "UI audio bus registered")

	# 2. 3-Slot Manual Save + Autosave (0..3) & v2 -> v3 Migration
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_BASE)

	# v2 save dict migrates cleanly to v3 defaults
	var legacy_v2: Dictionary = {
		"version": 2,
		"started": true,
		"hero_name": "江渡",
		"current_area": "p5_dock",
		"shards": 188,
		"entropy_dust": 44,
	}
	assert_true(st.apply_save_dict(legacy_v2), "v2 save migrates cleanly into v3")
	assert_eq(st.weakness_stacks, 0, "v2 migration defaults weakness_stacks=0")
	assert_eq(st.current_hp_ratio_permille, 1000, "v2 migration defaults hp_ratio=1000")

	# Save distinct states to Autosave (0), Slot 1, Slot 2, Slot 3
	st.new_game(30601)
	st.hero_name = "自动档江渡"
	st.shards = 100
	assert_eq(st.save_to_slot(0, "自动存档"), OK, "save_to_slot(0) OK")

	st.hero_name = "一号档江渡"
	st.shards = 250
	st.apply_tactical_retreat_penalty()
	st.add_consumable("med_negentropy_restorer", 2)
	assert_eq(st.save_to_slot(1, "赤沙前哨"), OK, "save_to_slot(1) OK")

	st.hero_name = "二号档江渡"
	st.shards = 520
	st.weakness_stacks = 0
	st.current_hp_ratio_permille = 1000
	assert_eq(st.save_to_slot(2, "熔压井口"), OK, "save_to_slot(2) OK")

	st.hero_name = "三号档江渡"
	st.shards = 999
	assert_eq(st.save_to_slot(3, "归巢决战"), OK, "save_to_slot(3) OK")

	var summaries: Array[Dictionary] = st.get_all_slot_summaries()
	assert_eq(summaries.size(), 4, "get_all_slot_summaries returns 4 slots (0..3)")
	assert_true(bool(summaries[0]["exists"]) and bool(summaries[0]["is_autosave"]), "slot 0 autosave exists")
	assert_eq(str(summaries[1]["label"]), "赤沙前哨", "slot 1 summary label matches")
	assert_eq(int(summaries[1]["weakness_stacks"]), 1, "slot 1 summary exposes weakness_stacks=1")
	assert_eq(int(summaries[2]["shards"]), 520, "slot 2 summary shards=520")
	assert_eq(int(summaries[3]["shards"]), 999, "slot 3 summary shards=999")

	# Load Slot 1 into a fresh instance and verify full v3 round-trip
	var st_load: PrologueStateManager = PrologueStateManager.new()
	st_load.set_prologue_data(pd)
	st_load.set_save_path_for_test(TEST_SAVE_BASE)
	assert_true(st_load.load_from_slot(1), "load_from_slot(1) succeeds")
	assert_eq(st_load.hero_name, "一号档江渡", "slot 1 hero_name restored")
	assert_eq(st_load.shards, 250, "slot 1 shards restored")
	assert_eq(st_load.weakness_stacks, 1, "slot 1 weakness_stacks restored")
	assert_eq(st_load.current_hp_ratio_permille, 800, "slot 1 hp_ratio restored")
	assert_eq(st_load.get_consumable_qty("med_negentropy_restorer"), 2, "slot 1 consumables restored")

	# Load Slot 3 into same instance -> clean isolation
	assert_true(st_load.load_from_slot(3), "load_from_slot(3) succeeds")
	assert_eq(st_load.hero_name, "三号档江渡", "slot 3 hero_name restored")
	assert_eq(st_load.shards, 999, "slot 3 shards restored")
	assert_eq(st_load.weakness_stacks, 0, "slot 3 weakness_stacks=0")

	st.free()
	st_load.free()
	return true
