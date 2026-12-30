extends SceneTree
## 七元素地基（第 2 章开工前）：元素 / 状态 / 天气 / EP 模块 / 气压 8 卡 的无头回归测试。

const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1536, 720), Vector2i(1280, 960)]
const SEVEN: Array[String] = ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]
const NEW_ELEMS: Array[String] = ["pressure", "radiation", "biochemical"]
const PRESSURE_CARDS: Array[String] = [
	"pressure_bullet", "gale_wall", "compressed_chamber", "high_pressure_tank",
	"vacuum_cavity", "pressure_valve", "sonic_cannon", "asphyxia_field",
]
const NEW_MODULES: Array[String] = [
	"phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink",
	"high_g_reflex", "solar_furnace", "bio_loop", "phase_anchor_kit",
]
const EP_MODULES: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"]
const TEST_SAVE_PATH: String = "user://test_seven_elements_slot.json"

var passed: int = 0
var failed: int = 0
var gd: GameData = null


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


func _run_all() -> void:
	await process_frame
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader loads 7-element data bundle: %s" % str(loaded.get("errors", [])))
	if not bool(loaded.get("ok", false)):
		return
	gd = loaded["data"] as GameData
	var sync_tests: Array[String] = [
		"test_seven_elements_data",
		"test_new_data_tables",
		"test_default_locks_and_unlock",
		"test_pollution_status",
		"test_fission_phase_shift",
		"test_lifesteal_and_proliferate",
		"test_pressure_cards_basic",
		"test_pressure_boost_tank_and_pressurize",
		"test_pressure_valve_and_vent_compat",
		"test_high_pressure_weather_and_venus_pool",
		"test_end_turn_shield_crush",
		"test_new_modules_effects",
		"test_ep_max_bonus_and_save_load",
		"test_bridge_element_locks",
		"test_zero_snake_case_leaks",
		"test_determinism_with_new_elements",
	]
	for t: String in sync_tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
	if await test_element_console_ui() != true:
		failed += 1
		push_error("FAIL test_element_console_ui: did not finish")
	_cleanup_save()


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _engine(unlocked: Array = [], opts_extra: Dictionary = {}, modules: Array[String] = [], seed_val: int = 7001) -> BattleEngine:
	var opts: Dictionary = { "unlocked_elements": unlocked }
	for k: Variant in opts_extra.keys():
		opts[k] = opts_extra[k]
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", seed_val, [], modules, opts)
	var st: BattleState = eng.state
	st.current_weather_id = "calm"
	st.weather_overclock_id = ""
	st.weather_overclock_turns = 0
	for ti: int in range(st.grid_size):
		st.tile_effects[ti] = {}
	for o: Dictionary in st.obstacles:
		o["alive"] = false
	# 两个敌人：A 在 (3,1)=9，B 在 (3,2)=15；清空护盾/状态，HP 6000
	for e: Dictionary in st.enemies:
		e["hp"] = 6000
		e["max_hp"] = 6000
		e["shield"] = 0
		e["statuses"] = {}
		e["displaced_this_turn"] = false
	st.player_tile = 7
	st.player_hp = 4000
	st.player_shield = 0
	st.overload = 0
	st.ep = 10
	_clear_hand(eng)
	eng.drain_visual_events()
	return eng


func _clear_hand(eng: BattleEngine) -> void:
	while not eng.state.hand.is_empty():
		eng.state.discard_pile.append(eng.state.hand.pop_back() as CardInstance)


func _add(eng: BattleEngine, card_id: String) -> CardInstance:
	return eng._create_card_instance(card_id, [] as Array[String], eng.state.hand)


func _enemy(eng: BattleEngine, idx: int) -> Dictionary:
	return eng.state.enemies[idx] as Dictionary


func _uid(eng: BattleEngine, idx: int) -> int:
	return int(_enemy(eng, idx).get("uid", -1))


func _ctx(eng: BattleEngine, elem: String, target_uid: int) -> Dictionary:
	return {
		"source_card": null,
		"card_def": {},
		"scope": "element",
		"element": elem,
		"target_enemy_uid": target_uid,
		"target_tile": -1,
		"player_prev_tile": eng.state.player_tile,
		"card_dmg_mult_pct": 100,
		"attack_consumed_buffs": false,
	}


func _has_ascii_word(s: String) -> bool:
	var re: RegEx = RegEx.new()
	re.compile("[a-z]+_[a-z_]+|[a-z]{3,}")
	return re.search(s) != null


func _cleanup_save() -> void:
	for p: String in [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


# ---------------------------------------------------------------------------
# 1. Data
# ---------------------------------------------------------------------------

func test_seven_elements_data() -> bool:
	assert_eq(gd.element_order, SEVEN, "7 elements load in exact order")
	var colors: Dictionary = { "pressure": "#E0B04A", "radiation": "#B7E34A", "biochemical": "#C05A8B" }
	var names: Dictionary = { "pressure": "气压", "radiation": "辐射", "biochemical": "生化" }
	var phase_names: Dictionary = {
		"kinetic": "冲量", "thermal": "燃跃", "gravity": "塌缩", "electromagnetic": "放电",
		"pressure": "增压", "radiation": "裂变", "biochemical": "增殖",
	}
	var phase_ids: Dictionary = { "pressure": "pressurize", "radiation": "fission", "biochemical": "proliferate" }
	for el: String in SEVEN:
		var ed: Dictionary = gd.get_element(el)
		assert_eq(str((ed.get("phase_shift", {}) as Dictionary).get("name", "")), phase_names[el], "%s phase shift name" % el)
		assert_true(int(ed.get("power_coef_pct", 0)) == 100, "%s power_coef_pct 100" % el)
		assert_true(str(ed.get("identity", "")) != "", "%s identity filled" % el)
	for el2: String in NEW_ELEMS:
		var ed2: Dictionary = gd.get_element(el2)
		assert_eq(str(ed2.get("color", "")), colors[el2], "%s colour" % el2)
		assert_eq(str(ed2.get("name", "")), names[el2], "%s Chinese name" % el2)
		assert_eq(str((ed2.get("phase_shift", {}) as Dictionary).get("id", "")), phase_ids[el2], "%s phase shift id" % el2)
		assert_true(not (ed2.get("trait", {}) as Dictionary).is_empty(), "%s trait filled" % el2)
		assert_eq(bool(ed2.get("default_locked", false)), true, "%s default_locked" % el2)
		assert_true(str(ed2.get("unlock_flag", "")) != "", "%s unlock_flag" % el2)
		assert_eq(UiTheme.element_color(el2), Color(str(colors[el2])), "%s UiTheme colour matches data" % el2)
		assert_eq(UiTheme.element_cn(el2), names[el2], "%s UiTheme Chinese name" % el2)
	assert_eq(int(gd.get_element("pressure").get("unlock_chapter", 0)), 2, "pressure unlocks chapter 2")
	assert_eq(int(gd.get_element("radiation").get("unlock_chapter", 0)), 3, "radiation unlocks chapter 3")
	assert_eq(int(gd.get_element("biochemical").get("unlock_chapter", 0)), 9, "biochemical unlocks chapter 9")
	for old_el: String in ["kinetic", "thermal", "gravity", "electromagnetic"]:
		assert_eq(bool(gd.get_element(old_el).get("default_locked", false)), false, "%s stays unlocked by default" % old_el)
	return true


func test_new_data_tables() -> bool:
	assert_eq(gd.cards.size(), 224, "224 cards (v3.0: 64 universal + 20 form + 7x20 element)")
	assert_eq(gd.modules.size(), 25, "25 modules")
	assert_eq(gd.weathers.size(), 26, "26 weathers")
	assert_eq(gd.overclocks.size(), 26, "26 overclocks")
	var costs: Array[int] = [1, 1, 2, 1, 2, 1, 2, 3]
	for i: int in range(PRESSURE_CARDS.size()):
		var cid: String = PRESSURE_CARDS[i]
		var c: Dictionary = gd.get_card(cid)
		assert_true(not c.is_empty(), "card %s exists" % cid)
		assert_eq(str(c.get("element", "")), "pressure", "%s element pressure" % cid)
		assert_eq(str(c.get("scope", "")), "element", "%s scope element" % cid)
		assert_eq(int(c.get("cost", -1)), costs[i], "%s cost" % cid)
		for op_var: Variant in (c.get("ops", []) as Array):
			var od: Dictionary = op_var as Dictionary
			if ["damage", "shield"].has(str(od.get("op", ""))):
				assert_eq(int(od.get("value", 1)) % 50, 0, "%s %s value multiple of 50" % [cid, str(od.get("op", ""))])
	assert_eq(bool(gd.get_card("pressure_bullet").get("needs_target", false)), true, "pressure_bullet targets an enemy")
	assert_eq(bool(gd.get_card("vacuum_cavity").get("needs_target", false)), true, "vacuum_cavity targets an enemy")
	for nt: String in ["gale_wall", "compressed_chamber", "high_pressure_tank", "pressure_valve", "sonic_cannon", "asphyxia_field"]:
		assert_eq(bool(gd.get_card(nt).get("needs_target", true)), false, "%s needs no target" % nt)
	# Every form card has pressure / radiation / biochemical branches
	var form_n: int = 0
	for cid2: String in gd.card_order:
		var c2: Dictionary = gd.get_card(cid2)
		if str(c2.get("scope", "")) != "form":
			continue
		form_n += 1
		var be: Dictionary = c2.get("by_element", {}) as Dictionary
		for el: String in NEW_ELEMS:
			assert_true(be.has(el) and not ((be[el] as Dictionary).get("ops", []) as Array).is_empty(), "form %s has %s branch" % [cid2, el])
	assert_eq(form_n, 20, "20 form cards checked (v2.0)")
	# Starter decks & prologue/Mars reward data do not reference the new cards (no balance drift)
	for core_id: Variant in gd.starter_cores.keys():
		for cid3: Variant in (gd.starter_cores[core_id].get("starter_deck", []) as Array):
			assert_true(not PRESSURE_CARDS.has(str(cid3)), "starter %s deck excludes pressure cards" % str(core_id))
	# Prologue / Mars JSONs (before Chapter 2 Venus) do not grant the new pressure cards or new modules
	var pre_ch2_blob: String = ""
	var cfg_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/config.json")) as Dictionary
	for ck_var: Variant in cfg_doc.keys():
		var ck: String = str(ck_var)
		if not ck.begins_with("ch2_"):
			pre_ch2_blob += JSON.stringify({ ck: cfg_doc[ck_var] })
	for fname: String in ["shop.json", "clues.json", "events.json", "synth.json", "skills.json", "crafting.json"]:
		var fp: String = "res://data/prologue/" + fname
		if FileAccess.file_exists(fp):
			pre_ch2_blob += FileAccess.get_file_as_string(fp)
	var b_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/battles.json")) as Dictionary
	for b_raw: Variant in (b_doc.get("battles", []) as Array):
		var bd: Dictionary = b_raw as Dictionary
		var b_id: String = str(bd.get("id", ""))
		if not (b_id.begins_with("V") or b_id.begins_with("P3-") or b_id.begins_with("C4-") or b_id.begins_with("T5-") or b_id.begins_with("E6-") or b_id.begins_with("L7-") or b_id.begins_with("N8-") or b_id.begins_with("D9-") or b_id.begins_with("K10-") or b_id.begins_with("K11-") or b_id.begins_with("K12-") or b_id.begins_with("E13-")):
			pre_ch2_blob += JSON.stringify(bd)
	for cid4: String in PRESSURE_CARDS:
		assert_true(not pre_ch2_blob.contains("\"%s\"" % cid4), "prologue/Mars data does not grant %s yet" % cid4)
	for mid: String in NEW_MODULES:
		assert_true(gd.modules.has(mid), "module %s exists" % mid)
		assert_true(not pre_ch2_blob.contains("\"%s\"" % mid), "prologue/Mars data does not grant module %s yet" % mid)
	return true


# ---------------------------------------------------------------------------
# 2. Locks
# ---------------------------------------------------------------------------

func test_default_locks_and_unlock() -> bool:
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 4242)
	var st: BattleState = eng.state
	for el: String in NEW_ELEMS:
		assert_true(st.locked_elements.has(el), "%s locked by default" % el)
		assert_true(eng.is_element_unreleased(el), "%s unreleased by default" % el)
		assert_eq(str(eng.can_shift_element(el).get("reason", "")), "element_unavailable", "%s shift refused" % el)
	assert_true(not st.locked_elements.has("electromagnetic"), "electromagnetic not locked in standard battle")
	# shift_element "next" skips unreleased elements: electromagnetic -> kinetic
	st.current_element = "electromagnetic"
	st.ep = 5
	var ctx: Dictionary = _ctx(eng, "universal", -1)
	ctx["scope"] = "universal"
	eng.run_op_queue([{ "op": "shift_element", "element": "next", "free": true }] as Array[Dictionary], ctx)
	assert_eq(st.current_element, "kinetic", "next-element cycle wraps electromagnetic -> kinetic (skips locked future elements)")
	# Explicit unlock
	var eng2: BattleEngine = _engine(["pressure"])
	assert_true(not eng2.state.locked_elements.has("pressure"), "pressure unlocked via unlocked_elements")
	assert_true(eng2.state.locked_elements.has("radiation"), "radiation still locked")
	var sh: Dictionary = eng2.shift_element("pressure")
	assert_eq(bool(sh.get("ok", false)), true, "shift to unlocked pressure ok")
	assert_eq(eng2.state.active_phase_bonus, "pressurize", "pressure phase bonus pressurize")
	return true


# ---------------------------------------------------------------------------
# 3. Pollution / fission
# ---------------------------------------------------------------------------

func test_pollution_status() -> bool:
	# Use z1_alley_ambush: enemy 0 = organic raider_unit, enemy 1 = mechanical hound_unit
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_alley_ambush", "furnace", 7001, [], [] as Array[String], { "unlocked_elements": [] })
	eng.state.current_weather_id = "calm"
	eng.state.weather_overclock_id = ""
	eng.state.weather_overclock_turns = 0
	for ti: int in range(eng.state.grid_size):
		eng.state.tile_effects[ti] = {}
	for o: Dictionary in eng.state.obstacles:
		o["alive"] = false
	for e: Dictionary in eng.state.enemies:
		e["hp"] = 6000
		e["max_hp"] = 6000
		e["shield"] = 0
		e["statuses"] = {}
		e["displaced_this_turn"] = false
	eng.state.player_tile = 7
	eng.state.player_hp = 4000
	eng.state.player_shield = 0
	eng.state.overload = 0
	eng.state.ep = 10
	_clear_hand(eng)
	eng.drain_visual_events()

	var a: Dictionary = _enemy(eng, 0)
	eng._apply_pollution(a, 200, 2)
	assert_eq(eng.pollution_stacks(a), 2, "pollution 2 stacks")
	eng._apply_pollution(a, 150, 4)
	assert_eq(eng.pollution_stacks(a), 5, "pollution stacks capped at 5")
	assert_eq(int(((a["statuses"] as Dictionary)["pollution"] as Dictionary).get("value", 0)), 200, "pollution keeps stronger per-turn damage")
	# apply_status op routes to additive pollution stacking
	var b: Dictionary = _enemy(eng, 1)
	eng.run_op_queue([{ "op": "apply_status", "status": "pollution", "value": 200, "turns": 2, "target": "enemy" }] as Array[Dictionary], _ctx(eng, "radiation", int(b.get("uid", -1))))
	eng.run_op_queue([{ "op": "apply_status", "status": "pollution", "value": 200, "turns": 1, "target": "enemy" }] as Array[Dictionary], _ctx(eng, "radiation", int(b.get("uid", -1))))
	assert_eq(eng.pollution_stacks(b), 3, "apply_status pollution stacks additively (2+1)")
	# End-of-turn damage ignores shield
	a["shield"] = 1000
	a["hp"] = 6000
	b["hp"] = 6000
	assert_true(eng.state.enemy_is_mechanical(b), "hound_unit is data-tagged mechanical")
	assert_true(not eng.state.enemy_is_mechanical(a), "raider_unit stays organic (non-mechanical)")
	eng._settle_end_of_turn()
	assert_eq(int(a.get("hp", 0)), 5800, "pollution tick 200 ignores shield")
	assert_eq(int(a.get("shield", 0)), 1000, "shield untouched by pollution")
	assert_eq(eng.pollution_stacks(a), 4, "pollution decays 1 stack per turn")
	assert_eq(int(b.get("hp", 0)), 5900, "mechanical enemy takes 50% pollution damage")
	assert_eq(eng.pollution_tick_damage(b), 100, "pollution_tick_damage helper halves for mechanical")
	# Instance flag override also marks an organic copy as mechanical
	var a_override: Dictionary = a.duplicate(true)
	a_override["is_mechanical"] = true
	assert_true(eng.state.enemy_is_mechanical(a_override), "is_mechanical instance flag override detected")
	# Decays away completely
	for _i: int in range(4):
		eng._settle_end_of_turn()
	assert_eq(eng.pollution_stacks(a), 0, "pollution fully decays")
	assert_true(not (a["statuses"] as Dictionary).has("pollution"), "pollution status removed after decay")
	return true


func test_fission_phase_shift() -> bool:
	# Detonation: primary target polluted -> all polluted enemies take 150 x stacks (ignore shield), pollution cleared
	var eng: BattleEngine = _engine(["radiation"])
	var a: Dictionary = _enemy(eng, 0)
	var b: Dictionary = _enemy(eng, 1)
	eng._apply_pollution(a, 200, 3)
	eng._apply_pollution(b, 200, 2)
	b["shield"] = 500
	var sh: Dictionary = eng.shift_element("radiation")
	assert_eq(bool(sh.get("ok", false)), true, "shift to radiation ok")
	assert_eq(eng.state.active_phase_bonus, "fission", "radiation phase bonus is fission")
	var card_dmg: int = eng.compute_damage(a, 500, "form", "radiation", 100, 100, 100)
	var ci: CardInstance = _add(eng, "pulse")
	var res: Dictionary = eng.play_card(ci.instance_id, { "enemy_uid": int(a.get("uid", -1)) })
	assert_eq(bool(res.get("ok", false)), true, "radiation pulse played")
	assert_eq(int(a.get("hp", 0)), 6000 - card_dmg - 3 * 150, "primary takes card damage + 3 x 150 fission")
	assert_eq(int(b.get("hp", 0)), 6000 - 2 * 150, "other polluted enemy takes 2 x 150 ignoring shield")
	assert_eq(int(b.get("shield", 0)), 500, "fission ignores shield")
	assert_eq(eng.pollution_stacks(b), 0, "fission clears pollution on others")
	assert_eq(eng.pollution_stacks(a), 1, "primary re-polluted by pulse radiation branch after detonation (1 stack)")
	assert_eq(eng.state.active_phase_bonus, "", "fission consumed")
	# Fallback: primary has no pollution -> apply 1 stack instead of detonating
	var eng2: BattleEngine = _engine(["radiation"])
	var a2: Dictionary = _enemy(eng2, 0)
	var b2: Dictionary = _enemy(eng2, 1)
	eng2._apply_pollution(b2, 200, 2)
	eng2.shift_element("radiation")
	var ci2: CardInstance = _add(eng2, "pulse")
	eng2.play_card(ci2.instance_id, { "enemy_uid": int(a2.get("uid", -1)) })
	assert_eq(eng2.pollution_stacks(a2), 2, "fallback seeds 1 stack + pulse branch 1 stack on unpolluted primary")
	assert_eq(int(b2.get("hp", 0)), 6000, "no detonation on others during fallback")
	assert_eq(eng2.pollution_stacks(b2), 2, "others keep pollution during fallback")
	# Non-radiation card does not consume fission
	var eng3: BattleEngine = _engine(["radiation"])
	eng3.shift_element("radiation")
	var ci3: CardInstance = _add(eng3, "hard_shell")
	eng3.play_card(ci3.instance_id, {})
	assert_eq(eng3.state.active_phase_bonus, "fission", "universal card does not consume fission")
	return true


# ---------------------------------------------------------------------------
# 4. Lifesteal / proliferate
# ---------------------------------------------------------------------------

func test_lifesteal_and_proliferate() -> bool:
	var eng: BattleEngine = _engine(["biochemical"])
	var st: BattleState = eng.state
	var a: Dictionary = _enemy(eng, 0)
	a["shield"] = 400
	st.player_max_hp = 6500
	st.player_hp = 3000
	var final_dmg: int = eng.compute_damage(a, 1000, "element", "biochemical", 100, 100, 100)
	eng.run_op_queue([{ "op": "damage", "value": 1000, "target": "enemy", "lifesteal_pct": 50 }] as Array[Dictionary], _ctx(eng, "biochemical", int(a.get("uid", -1))))
	var hp_dealt: int = final_dmg - 400
	assert_eq(int(a.get("hp", 0)), 6000 - hp_dealt, "damage after shield")
	assert_eq(st.player_hp, 3000 + int(floor(float(hp_dealt * 50) / 100.0)), "lifesteal heals 50% of actual HP damage (shield-absorbed part excluded)")
	# Capped at max HP
	st.player_hp = st.player_max_hp - 100
	eng.run_op_queue([{ "op": "damage", "value": 1000, "target": "enemy", "lifesteal_pct": 50 }] as Array[Dictionary], _ctx(eng, "biochemical", int(a.get("uid", -1))))
	assert_eq(st.player_hp, st.player_max_hp, "lifesteal capped at max_hp")
	# Overkill: only actual HP lost counts
	var b: Dictionary = _enemy(eng, 1)
	b["hp"] = 200
	st.player_hp = 3000
	eng.run_op_queue([{ "op": "damage", "value": 1000, "target": "enemy", "lifesteal_pct": 50 }] as Array[Dictionary], _ctx(eng, "biochemical", int(b.get("uid", -1))))
	assert_eq(st.player_hp, 3100, "overkill lifesteal uses actual HP lost (200 -> heal 100)")
	# bio_loop module: +15% for biochemical lifesteal
	var eng_bl: BattleEngine = _engine(["biochemical"], {}, ["bio_loop"] as Array[String])
	var abl: Dictionary = _enemy(eng_bl, 0)
	eng_bl.state.player_max_hp = 6500
	eng_bl.state.player_hp = 3000
	var fd_bl: int = eng_bl.compute_damage(abl, 1000, "element", "biochemical", 100, 100, 100)
	eng_bl.run_op_queue([{ "op": "damage", "value": 1000, "target": "enemy", "lifesteal_pct": 50 }] as Array[Dictionary], _ctx(eng_bl, "biochemical", int(abl.get("uid", -1))))
	assert_eq(eng_bl.state.player_hp, 3000 + int(floor(float(fd_bl * 65) / 100.0)), "bio_loop raises biochemical lifesteal to 65%")
	# Proliferate: next biochemical card heals 30% of HP damage (overflow -> shield) + corrosion (vulnerable)
	var eng2: BattleEngine = _engine(["biochemical"])
	var st2: BattleState = eng2.state
	st2.player_max_hp = 6500
	st2.player_hp = 3000
	var sh: Dictionary = eng2.shift_element("biochemical")
	assert_eq(bool(sh.get("ok", false)), true, "shift to biochemical ok")
	assert_eq(st2.active_phase_bonus, "proliferate", "biochemical phase bonus is proliferate")
	var a2: Dictionary = _enemy(eng2, 0)
	var pd: int = eng2.compute_damage(a2, 500, "form", "biochemical", 100, 100, 100)
	var ci: CardInstance = _add(eng2, "pulse")
	eng2.play_card(ci.instance_id, { "enemy_uid": int(a2.get("uid", -1)) })
	assert_eq(st2.player_hp, 3000 + int(floor(float(pd * 30) / 100.0)), "proliferate heals 30% of damage dealt")
	assert_true((a2["statuses"] as Dictionary).has("vulnerable"), "proliferate applies corrosion (vulnerable)")
	assert_eq(int(((a2["statuses"] as Dictionary)["vulnerable"] as Dictionary).get("value", 0)), 20, "corrosion = vulnerable +20%")
	assert_eq(st2.active_phase_bonus, "", "proliferate consumed")
	# Overflow -> shield when already at max HP
	var eng3: BattleEngine = _engine(["biochemical"])
	eng3.state.player_max_hp = 6500
	eng3.state.player_hp = 6500
	eng3.state.player_shield = 0
	eng3.shift_element("biochemical")
	var a3: Dictionary = _enemy(eng3, 0)
	var pd3: int = eng3.compute_damage(a3, 500, "form", "biochemical", 100, 100, 100)
	var ci3: CardInstance = _add(eng3, "pulse")
	eng3.play_card(ci3.instance_id, { "enemy_uid": int(a3.get("uid", -1)) })
	assert_eq(eng3.state.player_hp, 6500, "hp stays at max")
	assert_eq(eng3.state.player_shield, int(floor(float(pd3 * 30) / 100.0)), "proliferate overflow converts to shield")
	return true


# ---------------------------------------------------------------------------
# 5. Pressure cards
# ---------------------------------------------------------------------------

func test_pressure_cards_basic() -> bool:
	# Wrong element -> unplayable
	var eng0: BattleEngine = _engine(["pressure"])
	eng0.state.current_element = "kinetic"
	for cid: String in PRESSURE_CARDS:
		var ci0: CardInstance = _add(eng0, cid)
		var tinfo: Dictionary = { "enemy_uid": _uid(eng0, 0) } if bool(gd.get_card(cid).get("needs_target", false)) else {}
		assert_eq(str(eng0.can_play_card(ci0.instance_id, tinfo).get("reason", "")), "wrong_element", "%s requires pressure element" % cid)
	# All 8 playable while pressure is the main element
	for cid2: String in PRESSURE_CARDS:
		var e_any: BattleEngine = _engine(["pressure"])
		e_any.state.current_element = "pressure"
		var ci_any: CardInstance = _add(e_any, cid2)
		var tinfo2: Dictionary = { "enemy_uid": _uid(e_any, 0) } if bool(gd.get_card(cid2).get("needs_target", false)) else {}
		assert_eq(bool(e_any.can_play_card(ci_any.instance_id, tinfo2).get("ok", false)), true, "%s can be played in pressure" % cid2)
		var r_any: Dictionary = e_any.play_card(ci_any.instance_id, tinfo2)
		assert_eq(bool(r_any.get("ok", false)), true, "%s resolves" % cid2)
		assert_true(e_any.state.check_zone_invariant().is_empty(), "%s keeps zone invariant" % cid2)
	# pressure_bullet: 350 + push 1
	var eng: BattleEngine = _engine(["pressure"])
	eng.state.current_element = "pressure"
	var a: Dictionary = _enemy(eng, 0)
	var exp_dmg: int = eng.compute_damage(a, 350, "element", "pressure", 100, 100, 100)
	var ci: CardInstance = _add(eng, "pressure_bullet")
	eng.play_card(ci.instance_id, { "enemy_uid": int(a.get("uid", -1)) })
	assert_eq(int(a.get("hp", 0)), 6000 - exp_dmg, "pressure_bullet 350 damage")
	assert_eq(int(a.get("tile", 0)), 10, "pressure_bullet pushes 1 tile (9 -> 10)")
	assert_true(bool(a.get("displaced_this_turn", false)), "target marked displaced this turn")
	# gale_wall: shield 550, adjacent enemy pushed 1; non-adjacent untouched
	var eng2: BattleEngine = _engine(["pressure"])
	eng2.state.current_element = "pressure"
	var a2: Dictionary = _enemy(eng2, 0)
	a2["tile"] = 8
	var b2: Dictionary = _enemy(eng2, 1)
	var ci2: CardInstance = _add(eng2, "gale_wall")
	eng2.play_card(ci2.instance_id, {})
	assert_eq(eng2.state.player_shield, 550, "gale_wall shield 550")
	assert_eq(int(a2.get("tile", 0)), 9, "gale_wall pushes adjacent enemy 1 tile (8 -> 9)")
	assert_eq(int(b2.get("tile", 0)), 15, "gale_wall leaves non-adjacent enemy in place")
	# vacuum_cavity: 450, weaken 2T, push 2
	var eng3: BattleEngine = _engine(["pressure"])
	eng3.state.current_element = "pressure"
	var a3: Dictionary = _enemy(eng3, 0)
	var vd: int = eng3.compute_damage(a3, 450, "element", "pressure", 100, 100, 100)
	var ci3: CardInstance = _add(eng3, "vacuum_cavity")
	eng3.play_card(ci3.instance_id, { "enemy_uid": int(a3.get("uid", -1)) })
	assert_eq(int(a3.get("hp", 0)), 6000 - vd, "vacuum_cavity 450 damage")
	assert_eq(int(((a3["statuses"] as Dictionary).get("weaken", {}) as Dictionary).get("turns", 0)), 2, "vacuum_cavity weaken (suffocation) 2 turns")
	assert_eq(int(a3.get("tile", 0)), 11, "vacuum_cavity pushes 2 tiles (9 -> 11)")
	# sonic_cannon: 400 to all + push all 1
	var eng4: BattleEngine = _engine(["pressure"])
	eng4.state.current_element = "pressure"
	var sa: Dictionary = _enemy(eng4, 0)
	var sb: Dictionary = _enemy(eng4, 1)
	var sd: int = eng4.compute_damage(sa, 400, "element", "pressure", 100, 100, 100)
	var ci4: CardInstance = _add(eng4, "sonic_cannon")
	eng4.play_card(ci4.instance_id, {})
	assert_eq(int(sa.get("hp", 0)), 6000 - sd, "sonic_cannon hits A for 400")
	assert_eq(int(sb.get("hp", 0)), 6000 - sd, "sonic_cannon hits B for 400")
	assert_eq(int(sa.get("tile", 0)), 10, "sonic_cannon pushes A")
	assert_eq(int(sb.get("tile", 0)), 16, "sonic_cannon pushes B")
	# asphyxia_field: 500 to all + weaken 2T + draw 1
	var eng5: BattleEngine = _engine(["pressure"])
	eng5.state.current_element = "pressure"
	var ci5: CardInstance = _add(eng5, "asphyxia_field")
	var hand_before: int = eng5.state.hand.size()
	var ad: int = eng5.compute_damage(_enemy(eng5, 0), 500, "element", "pressure", 100, 100, 100)
	eng5.play_card(ci5.instance_id, {})
	assert_eq(int(_enemy(eng5, 0).get("hp", 0)), 6000 - ad, "asphyxia_field 500 to A")
	assert_eq(int(_enemy(eng5, 1).get("hp", 0)), 6000 - ad, "asphyxia_field 500 to B")
	for ei: int in range(2):
		assert_true(((_enemy(eng5, ei)["statuses"] as Dictionary)).has("weaken"), "asphyxia_field suffocates enemy %d" % ei)
	assert_eq(eng5.state.hand.size(), hand_before - 1 + 1, "asphyxia_field draws 1")
	# Suffocation = weaken (data-driven trait)
	var p_trait: Dictionary = gd.get_element("pressure").get("trait", {}) as Dictionary
	assert_eq(str(p_trait.get("suffocate_status", "")), "weaken", "suffocation reuses weaken")
	return true


func test_pressure_boost_tank_and_pressurize() -> bool:
	# compressed_chamber: pressure_boost 2 turns -> +30% pressure damage, +1 push
	var eng: BattleEngine = _engine(["pressure"])
	eng.state.current_element = "pressure"
	var cc: CardInstance = _add(eng, "compressed_chamber")
	eng.play_card(cc.instance_id, {})
	var pb: Dictionary = eng.state.player_statuses.get("pressure_boost", {}) as Dictionary
	assert_eq(int(pb.get("turns", 0)), 2, "pressure_boost lasts 2 turns")
	assert_eq(int(pb.get("value", 0)), 30, "pressure_boost +30%")
	var a: Dictionary = _enemy(eng, 0)
	var boosted: int = eng.compute_damage(a, 350, "element", "pressure", 100, 130, 100)
	var pbul: CardInstance = _add(eng, "pressure_bullet")
	eng.play_card(pbul.instance_id, { "enemy_uid": int(a.get("uid", -1)) })
	assert_eq(int(a.get("hp", 0)), 6000 - boosted, "pressure_boost raises pressure damage by 30%")
	assert_eq(int(a.get("tile", 0)), 11, "pressure_boost adds +1 push (9 -> 11)")
	# Non-pressure form card is not boosted
	eng.state.current_element = "kinetic"
	var b: Dictionary = _enemy(eng, 1)
	var pul: CardInstance = _add(eng, "pulse")
	var plain: int = eng.compute_damage(b, 500, "form", "kinetic", 100, 100 + _close_bonus(eng, b), 100)
	eng.play_card(pul.instance_id, { "enemy_uid": int(b.get("uid", -1)) })
	assert_eq(int(b.get("hp", 0)), 6000 - plain, "pressure_boost does not affect kinetic cards")
	# high_pressure_tank: next 2 damaging pressure cards +40%, draw 1; non-damage pressure card does not consume
	var eng2: BattleEngine = _engine(["pressure"])
	eng2.state.current_element = "pressure"
	var tank: CardInstance = _add(eng2, "high_pressure_tank")
	var hand_before: int = eng2.state.hand.size()
	eng2.play_card(tank.instance_id, {})
	assert_eq(eng2.state.hand.size(), hand_before - 1 + 1, "high_pressure_tank draws 1")
	assert_eq(eng2.state.next_element_dmg_charges, 2, "tank grants 2 charges")
	var gw: CardInstance = _add(eng2, "gale_wall")
	eng2.play_card(gw.instance_id, {})
	assert_eq(eng2.state.next_element_dmg_charges, 2, "non-damage pressure card keeps charges")
	var a2: Dictionary = _enemy(eng2, 0)
	var hp0: int = int(a2.get("hp", 0))
	var d40: int = eng2.compute_damage(a2, 350, "element", "pressure", 100, 140, 100)
	var b1: CardInstance = _add(eng2, "pressure_bullet")
	eng2.play_card(b1.instance_id, { "enemy_uid": int(a2.get("uid", -1)) })
	assert_eq(hp0 - int(a2.get("hp", 0)), d40, "1st pressure card +40%")
	a2["tile"] = 9
	hp0 = int(a2.get("hp", 0))
	var b2: CardInstance = _add(eng2, "pressure_bullet")
	eng2.play_card(b2.instance_id, { "enemy_uid": int(a2.get("uid", -1)) })
	assert_eq(hp0 - int(a2.get("hp", 0)), d40, "2nd pressure card +40%")
	assert_eq(eng2.state.next_element_dmg_charges, 0, "charges spent after 2 cards")
	a2["tile"] = 9
	hp0 = int(a2.get("hp", 0))
	var d100: int = eng2.compute_damage(a2, 350, "element", "pressure", 100, 100, 100)
	var b3: CardInstance = _add(eng2, "pressure_bullet")
	eng2.play_card(b3.instance_id, { "enemy_uid": int(a2.get("uid", -1)) })
	assert_eq(hp0 - int(a2.get("hp", 0)), d100, "3rd pressure card unbuffed")
	# Charges reset at turn start
	var eng2b: BattleEngine = _engine(["pressure"])
	eng2b.state.current_element = "pressure"
	var tank2: CardInstance = _add(eng2b, "high_pressure_tank")
	eng2b.play_card(tank2.instance_id, {})
	eng2b.end_turn()
	assert_eq(eng2b.state.next_element_dmg_charges, 0, "tank buff expires at next turn start")
	# 增压: shift into pressure -> +1 push for pressure cards & +30% vs displaced targets this turn
	var eng3: BattleEngine = _engine(["pressure"])
	eng3.state.current_element = "kinetic"
	var sh: Dictionary = eng3.shift_element("pressure")
	assert_eq(bool(sh.get("ok", false)), true, "shift into pressure ok")
	assert_true(eng3.state.pressurize_active, "pressurize active this turn")
	var a3: Dictionary = _enemy(eng3, 0)
	var first: int = eng3.compute_damage(a3, 350, "element", "pressure", 100, 100, 100)
	var p1: CardInstance = _add(eng3, "pressure_bullet")
	eng3.play_card(p1.instance_id, { "enemy_uid": int(a3.get("uid", -1)) })
	assert_eq(int(a3.get("hp", 0)), 6000 - first, "first hit vs undisplaced target: no +30%")
	assert_eq(int(a3.get("tile", 0)), 11, "pressurize push 1+1 = 2 (9 -> 11)")
	var hp_before: int = int(a3.get("hp", 0))
	var second: int = eng3.compute_damage(a3, 350, "element", "pressure", 100, 130, 100)
	# 单独结算一次气压伤害（不再击退，避免撞墙碰撞伤害干扰）
	eng3.run_op_queue([{ "op": "damage", "value": 350, "target": "enemy" }] as Array[Dictionary], _ctx(eng3, "pressure", int(a3.get("uid", -1))))
	assert_eq(hp_before - int(a3.get("hp", 0)), second, "pressurize: +30% vs target displaced this turn")
	var b3e: Dictionary = _enemy(eng3, 1)
	var hp_b: int = int(b3e.get("hp", 0))
	eng3.run_op_queue([{ "op": "damage", "value": 350, "target": "enemy" }] as Array[Dictionary], _ctx(eng3, "pressure", int(b3e.get("uid", -1))))
	assert_eq(hp_b - int(b3e.get("hp", 0)), eng3.compute_damage(b3e, 350, "element", "pressure", 100, 100, 100), "pressurize: no bonus vs undisplaced target")
	assert_true(eng3.state.pressurize_active, "pressurize lasts the whole turn")
	eng3.end_turn()
	assert_true(not eng3.state.pressurize_active, "pressurize resets next turn")
	# Kinetic momentum is unaffected by the pressure rules
	var eng4: BattleEngine = _engine(["pressure"])
	eng4.state.current_element = "thermal"
	eng4.shift_element("kinetic")
	assert_eq(eng4.state.active_phase_bonus, "momentum", "kinetic still uses momentum")
	assert_true(not eng4.state.pressurize_active, "kinetic shift does not enable pressurize")
	return true


func _close_bonus(eng: BattleEngine, e: Dictionary) -> int:
	var tr: Dictionary = gd.get_element("kinetic").get("trait", {}) as Dictionary
	var bonus: int = int(tr.get("close_bonus_pct", 0))
	var decay: int = int(tr.get("close_bonus_decay_pct", bonus))
	var dist: int = GridSystem.enemy_distance_to_tile(eng.state, e, eng.state.player_tile)
	return maxi(0, bonus - maxi(0, dist - 1) * decay)


func test_pressure_valve_and_vent_compat() -> bool:
	var eng: BattleEngine = _engine(["pressure"])
	eng.state.current_element = "pressure"
	eng.state.overload = 5000
	var ci: CardInstance = _add(eng, "pressure_valve")
	eng.play_card(ci.instance_id, {})
	assert_eq(eng.state.overload, 3500, "pressure_valve clears 30% of current overload (5000 -> 3500)")
	assert_eq(eng.state.player_shield, 1500, "pressure_valve grants shield equal to vented overload")
	# Legacy vent_overload (no clear_pct) still clears all overload
	var eng2: BattleEngine = _engine()
	eng2.state.overload = 4000
	eng2.run_op_queue([{ "op": "vent_overload", "mode": "shield", "ratio_pct": 25 }] as Array[Dictionary], _ctx(eng2, "universal", -1))
	assert_eq(eng2.state.overload, 0, "legacy vent_overload clears all overload")
	assert_eq(eng2.state.player_shield, 1000, "legacy vent_overload 25% -> shield")
	return true


# ---------------------------------------------------------------------------
# 6. Weather / shield crush
# ---------------------------------------------------------------------------

func test_high_pressure_weather_and_venus_pool() -> bool:
	var w: Dictionary = gd.get_weather("high_pressure")
	assert_eq(str(w.get("name", "")), "高压", "high_pressure Chinese name")
	var m: Dictionary = w.get("element_mult_pct", {}) as Dictionary
	assert_eq(int(m.get("pressure", 0)), 200, "high_pressure pressure x200%")
	assert_eq(int(m.get("thermal", 0)), 150, "high_pressure thermal x150%")
	assert_eq(int(w.get("overload_per_play", 0)), 500, "high_pressure overload_per_play 500")
	assert_eq(str(w.get("overclock_id", "")), "hyper_pressure", "high_pressure overclock id")
	var oc: Dictionary = gd.get_overclock("hyper_pressure")
	assert_eq(str(oc.get("base_id", "")), "high_pressure", "hyper_pressure base_id")
	var eng: BattleEngine = _engine(["pressure"])
	eng.state.current_weather_id = "high_pressure"
	var a: Dictionary = _enemy(eng, 0)
	assert_eq(eng.compute_damage(a, 1000, "element", "pressure", 100, 100, 100), 2000, "pressure x2 under high_pressure")
	assert_eq(eng.compute_damage(a, 1000, "element", "thermal", 100, 100, 100), 2250, "thermal x1.5 under high_pressure (riot weak to thermal x1.5)")
	assert_eq(eng.compute_damage(a, 1000, "element", "gravity", 100, 100, 100), 1000, "gravity unchanged")
	eng.state.overload = 0
	var hs: CardInstance = _add(eng, "hard_shell")
	eng.play_card(hs.instance_id, {})
	assert_eq(eng.state.overload, 500, "each card play adds 500 overload")
	eng.rewrite_weather("high_pressure", 0, 2, true)
	assert_eq(eng.state.weather_overclock_id, "hyper_pressure", "same-weather rewrite triggers hyper_pressure overclock")
	var eff: Dictionary = eng.state.get_effective_weather_dict()
	assert_eq(int((eff.get("element_mult_pct", {}) as Dictionary).get("pressure", 0)), 300, "hyper_pressure pressure x300%")
	assert_eq(int(eff.get("overload_per_play", 0)), 1000, "hyper_pressure overload_per_play 1000")
	# venus_pool
	assert_true(gd.zone_pools.has("venus_pool"), "venus_pool exists")
	var pool: Dictionary = gd.zone_pools["venus_pool"]
	var keys: Array = pool.keys()
	keys.sort()
	assert_eq(keys, ["aurora", "calm", "heatwave", "high_pressure"], "venus_pool = calm/high_pressure/heatwave/aurora")
	var eng2: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 9090, [], [] as Array[String], { "weather_pool_override": "venus_pool" })
	for _i: int in range(4):
		eng2._refill_weather_bag()
	var saw_hp: bool = eng2.state.current_weather_id == "high_pressure"
	for wid: String in eng2.state.weather_queue:
		assert_true(pool.has(wid), "venus queue weather %s in pool" % wid)
		if wid == "high_pressure":
			saw_hp = true
	assert_true(saw_hp, "venus_pool rolls high_pressure")
	return true


func test_end_turn_shield_crush() -> bool:
	var eng0: BattleEngine = _engine()
	eng0.state.player_shield = 1000
	eng0._settle_end_of_turn()
	assert_eq(eng0.state.player_shield, 1000, "default battles never crush shield")
	assert_eq(eng0.get_end_turn_shield_crush_pct(), 0, "default crush pct 0")
	var eng: BattleEngine = _engine([], { "end_turn_shield_crush_pct": 25 })
	eng.state.player_shield = 1000
	eng._settle_end_of_turn()
	assert_eq(eng.state.player_shield, 750, "battle rule crushes 25% shield at end of turn")
	# Boss phase-2 rule (data field on enemy.phase2) — injected on a duplicated GameData entry and restored
	var edef: Dictionary = gd.enemies["riot_unit"]
	var backup: Dictionary = edef.duplicate(true)
	edef["phase2"] = { "hp_pct": 60, "end_turn_shield_crush_pct": 40 }
	var eng2: BattleEngine = _engine()
	assert_eq(eng2.get_end_turn_shield_crush_pct(), 0, "phase-1 boss: no crush")
	_enemy(eng2, 0)["phase"] = 2
	assert_eq(eng2.get_end_turn_shield_crush_pct(), 40, "phase-2 boss rule crush pct 40")
	eng2.state.player_shield = 1000
	eng2._settle_end_of_turn()
	assert_eq(eng2.state.player_shield, 600, "phase-2 crush 40%")
	gd.enemies["riot_unit"] = backup
	assert_eq(int(gd.get_weather("high_pressure").get("end_turn_shield_crush_pct", -1)), 0, "high_pressure weather crush field defaults to 0")
	return true


# ---------------------------------------------------------------------------
# 7. Modules / EP
# ---------------------------------------------------------------------------

func test_new_modules_effects() -> bool:
	# solar_furnace: +1 burn turn
	var eng: BattleEngine = _engine([], {}, ["solar_furnace"] as Array[String])
	var a: Dictionary = _enemy(eng, 0)
	eng._apply_burn(a, 300, 2)
	assert_eq(int(((a["statuses"] as Dictionary)["burn"] as Dictionary).get("turns", 0)), 3, "solar_furnace burn +1 turn")
	var eng_n: BattleEngine = _engine()
	var an: Dictionary = _enemy(eng_n, 0)
	eng_n._apply_burn(an, 300, 2)
	assert_eq(int(((an["statuses"] as Dictionary)["burn"] as Dictionary).get("turns", 0)), 2, "no module: burn unchanged")
	# high_g_reflex: first hit per turn -30% under gravity >= 200%
	var eng2: BattleEngine = _engine([], {}, ["high_g_reflex"] as Array[String])
	eng2.state.current_weather_id = "heavy_gravity"
	assert_eq(eng2._apply_defensive_modules(1000, [7] as Array[int]), 700, "high_g_reflex first hit -30%")
	assert_eq(eng2._apply_defensive_modules(1000, [7] as Array[int]), 1000, "high_g_reflex only first hit per turn")
	eng2.state.current_weather_id = "calm"
	eng2.state.high_g_reflex_used = false
	assert_eq(eng2._apply_defensive_modules(1000, [7] as Array[int]), 1000, "high_g_reflex inactive in normal gravity")
	# phase_anchor_kit: first AOE hit per battle -20%
	var eng3: BattleEngine = _engine([], {}, ["phase_anchor_kit"] as Array[String])
	assert_eq(eng3._apply_defensive_modules(1000, [7] as Array[int]), 1000, "single-tile hit not AOE")
	assert_eq(eng3._apply_defensive_modules(1000, [6, 7, 8] as Array[int]), 800, "phase_anchor_kit first AOE hit -20%")
	assert_eq(eng3._apply_defensive_modules(1000, [6, 7, 8] as Array[int]), 1000, "phase_anchor_kit once per battle")
	return true


func test_ep_max_bonus_and_save_load() -> bool:
	for mid: String in EP_MODULES + ["entropy_expander"]:
		assert_eq(int(gd.get_module(mid).get("ep_max_bonus", 0)), 1, "%s ep_max_bonus 1" % mid)
	for mid2: Variant in gd.modules.keys():
		if not (EP_MODULES + ["entropy_expander"]).has(str(mid2)):
			assert_eq(int(gd.get_module(str(mid2)).get("ep_max_bonus", 0)), 0, "%s has no EP bonus" % str(mid2))
	var base: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 1)
	assert_eq(base.state.ep_max, 4, "base EP max 4")
	var four: Array[String] = []
	four.append_array(EP_MODULES)
	var e8: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 1, [], four)
	assert_eq(e8.state.ep_max, 8, "4 chapter EP modules -> EP max 8")
	assert_eq(e8.state.ep, 8, "EP refilled to 8 at turn 1")
	var five: Array[String] = four.duplicate()
	five.append("entropy_expander")
	var e9: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 1, [], five)
	assert_eq(e9.state.ep_max, 9, "+ entropy_expander -> EP max 9")
	assert_eq(BattleEngine.sum_module_ep_max_bonus(gd, five), 5, "sum_module_ep_max_bonus = 5")
	var ee: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 1, [], ["entropy_expander"] as Array[String])
	assert_eq(ee.state.ep_max, 5, "entropy_expander alone still -> 5 (migrated to ep_max_bonus)")
	e9.state.weather_lock_turns = 0
	e9.state.weather_queue[0] = "calm"
	e9.end_turn()
	assert_eq(e9.state.ep, 9, "EP restores to 9 next turn")
	# Save / load persistence through PrologueStateManager + bridge
	_cleanup_save()
	var pres: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	var pd: PrologueData = pres.get("data") as PrologueData
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.new_game(39800)
	for mid3: String in five:
		st.add_module(mid3)
	assert_eq(st.save_game(), OK, "save with 5 EP modules OK")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.set_prologue_data(pd)
	st2.set_save_path_for_test(TEST_SAVE_PATH)
	assert_true(st2.load_game(), "reload save")
	for mid4: String in five:
		assert_true(st2.modules.has(mid4), "module %s persists across save/load" % mid4)
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng: BattleEngine = bridge.create_headless_engine("B01", st2, pd, gd)
	assert_true(eng != null, "bridge engine built from loaded save")
	if eng != null:
		assert_eq(eng.state.ep_max, 9, "loaded save battle EP max 9")
	bridge.free()
	st.free()
	st2.free()
	_cleanup_save()
	return true


func test_bridge_element_locks() -> bool:
	var pres: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	var pd: PrologueData = pres.get("data") as PrologueData
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_prologue_data(pd)
	st.new_game(39800)
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var flags: Dictionary = PrologueBattleBridge.element_unlock_flags()
	assert_eq(flags.size(), 3, "3 data-driven element unlock flags")
	for bid: String in ["B01", "B04", "M1-01", "M2-01", "M3-01"]:
		var eng: BattleEngine = bridge.create_headless_engine(bid, st, pd, gd)
		for el: String in NEW_ELEMS:
			assert_true(eng.state.locked_elements.has(el), "%s: %s locked in Prologue/Mars" % [bid, el])
	st.set_flag("m2_em_unlocked", true)
	var eng_m: BattleEngine = bridge.create_headless_engine("M3-01", st, pd, gd)
	assert_true(not eng_m.state.locked_elements.has("electromagnetic"), "Mars EM unlock still works")
	assert_true(eng_m.state.locked_elements.has("pressure"), "pressure still locked on Mars after EM unlock")
	st.set_flag(str(flags.get("pressure", "")), true)
	var req: Dictionary = bridge.build_battle_request("M3-01", st, pd)
	assert_true(((req.get("battle_opts", {}) as Dictionary).get("unlocked_elements", []) as Array).has("pressure"), "pressure unlock flag -> unlocked_elements")
	var eng_p: BattleEngine = bridge.create_headless_engine("M3-01", st, pd, gd)
	assert_true(not eng_p.state.locked_elements.has("pressure"), "pressure shiftable once its chapter flag is set")
	assert_true(eng_p.state.locked_elements.has("radiation"), "radiation still locked")
	bridge.free()
	st.free()
	return true


# ---------------------------------------------------------------------------
# 8. Text / determinism
# ---------------------------------------------------------------------------

func test_zero_snake_case_leaks() -> bool:
	var texts: Dictionary = {}
	texts["status pollution"] = UiTheme.status_cn("pollution", { "value": 200, "turns": 3 })
	texts["status pollution no val"] = UiTheme.status_cn("pollution", { "turns": 1 })
	texts["status pressure_boost"] = UiTheme.status_cn("pressure_boost", { "value": 30, "turns": 2 })
	for pb: String in ["pressurize", "fission", "proliferate"]:
		texts["phase %s" % pb] = UiTheme.phase_bonus_cn(pb)
		assert_true(UiTheme.phase_bonus_cn(pb) != "无", "phase bonus %s has a label" % pb)
	for el: String in SEVEN:
		var ed: Dictionary = gd.get_element(el)
		texts["elem %s cn" % el] = UiTheme.element_cn(el)
		texts["elem %s name" % el] = str(ed.get("name", ""))
		if not (ed.get("trait", {}) as Dictionary).is_empty():
			texts["elem %s trait" % el] = str((ed.get("trait", {}) as Dictionary).get("name", "")) + str((ed.get("trait", {}) as Dictionary).get("desc", ""))
		texts["elem %s phase" % el] = str((ed.get("phase_shift", {}) as Dictionary).get("desc", ""))
	for wid: String in ["high_pressure", "hyper_pressure"]:
		var wd: Dictionary = gd.get_weather(wid)
		texts["weather %s name" % wid] = str(wd.get("name", ""))
		texts["weather %s desc" % wid] = str(wd.get("desc", ""))
		texts["weather %s tag" % wid] = UiTheme.weather_short_tag(wd)
	assert_eq(UiTheme.weather_short_tag(gd.get_weather("high_pressure")), "压×2.0 热×1.5", "high_pressure astrolabe tag")
	assert_eq(UiTheme.weather_badge_color("high_pressure"), UiTheme.COL_PRESSURE, "high_pressure brass badge colour")
	for mid: String in NEW_MODULES:
		texts["module %s" % mid] = str(gd.get_module(mid).get("name", "")) + str(gd.get_module(mid).get("desc", ""))
	for cid: String in PRESSURE_CARDS:
		var c: Dictionary = gd.get_card(cid)
		texts["card %s" % cid] = str(c.get("name", "")) + str(c.get("desc", "")) + UiTheme.format_card_compact_desc(c)
	for cid2: String in gd.card_order:
		var c2: Dictionary = gd.get_card(cid2)
		if str(c2.get("scope", "")) == "form":
			for el2: String in NEW_ELEMS:
				texts["form %s %s" % [cid2, el2]] = str(((c2.get("by_element", {}) as Dictionary).get(el2, {}) as Dictionary).get("note", ""))
	var kws: Array[Dictionary] = UiTheme.extract_keywords({ "desc": "污染 压缩腔 吸血", "ops": [] }, [] as Array[String], gd)
	for kw: Dictionary in kws:
		texts["kw %s" % str(kw.get("title", ""))] = str(kw.get("title", "")) + str(kw.get("desc", ""))
	assert_true(kws.size() >= 3, "keyword glossary covers pollution / pressure_boost / lifesteal")
	for k: Variant in texts.keys():
		var s: String = str(texts[k])
		assert_true(s != "", "%s non-empty" % str(k))
		assert_true(not _has_ascii_word(s), "%s has no English snake_case leak: %s" % [str(k), s])
	return true


func test_determinism_with_new_elements() -> bool:
	var hashes: Array[String] = []
	for _run: int in range(2):
		var deck: Array = ["pressure_bullet", "pressure_bullet", "gale_wall", "compressed_chamber", "high_pressure_tank", "vacuum_cavity", "pressure_valve", "sonic_cannon", "asphyxia_field", "pulse"]
		var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 31337, deck, [] as Array[String], { "unlocked_elements": ["pressure", "radiation", "biochemical"], "weather_pool_override": "venus_pool" })
		var bot: StrategyBot = StrategyBot.new()
		for _t: int in range(4):
			if eng.state.result != "ongoing":
				break
			bot.play_turn(eng)
		assert_true(eng.state.check_zone_invariant().is_empty(), "zone invariant holds with pressure deck")
		hashes.append(eng.state.compute_state_hash())
	assert_eq(hashes[0], hashes[1], "same seed + pressure deck -> identical state hash")
	return true


# ---------------------------------------------------------------------------
# 9. Element console UI (async)
# ---------------------------------------------------------------------------

func _rects_overlap(a: Rect2, b: Rect2) -> bool:
	return a.grow(-0.5).intersects(b.grow(-0.5))


func test_element_console_ui() -> bool:
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	assert_true(packed != null, "battle_screen.tscn loads")
	if packed == null:
		return true
	for sz: Vector2i in SIZES:
		var vp: SubViewport = SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var bs: BattleScreen = packed.instantiate() as BattleScreen
		vp.add_child(bs)
		await process_frame
		await process_frame
		bs.start_new_battle("furnace", "z1_riot_pair", 42, false)
		await process_frame
		await process_frame
		var con: ElementShiftConsole = bs._shift_console
		assert_eq(con.get_order(), SEVEN, "console built from element_order (7 slots) at %s" % str(sz))
		assert_true(con.is_compact(), "compact 4+3 layout at %s" % str(sz))
		var screen: Rect2 = Rect2(Vector2.ZERO, Vector2(sz))
		var con_rect: Rect2 = con.get_global_rect()
		var row_y: Array[float] = []
		for i: int in range(SEVEN.size()):
			var el: String = SEVEN[i]
			var sw: Control = con.get_switch_control(el)
			assert_true(sw != null and sw.is_visible_in_tree(), "%s switch visible at %s" % [el, str(sz)])
			var r: Rect2 = sw.get_global_rect()
			assert_true(screen.encloses(r), "%s switch on-screen at %s" % [el, str(sz)])
			assert_true(con_rect.grow(0.5).encloses(r), "%s switch inside console at %s" % [el, str(sz)])
			assert_true(r.size.x >= 24.0 and r.size.y >= 40.0, "%s switch readable size %s" % [el, str(r.size)])
			assert_eq(con.get_keycap(el), str(i + 1), "%s keycap %d" % [el, i + 1])
			if i == 0 or i == 4:
				row_y.append(r.position.y)
			for j: int in range(i + 1, SEVEN.size()):
				var r2: Rect2 = con.get_switch_control(SEVEN[j]).get_global_rect()
				assert_true(not _rects_overlap(r, r2), "%s / %s switches do not overlap" % [el, SEVEN[j]])
		assert_true(row_y.size() == 2 and row_y[1] > row_y[0], "two rows (keys 1-4 above 5-7)")
		var others: Dictionary = {
			"ep_reactor": bs._ep_reactor,
			"draw_pile": bs._draw_pile,
			"overload_bar": bs._ov_boiler,
			"phase_label": bs._phase_lbl,
			"end_turn": bs._end_turn_btn,
		}
		for key: Variant in others.keys():
			var oc: Control = others[key] as Control
			if oc == null or not oc.is_visible_in_tree():
				continue
			assert_true(not _rects_overlap(con_rect, oc.get_global_rect()), "console does not overlap %s at %s" % [str(key), str(sz)])
		for cv: CardView in bs._hand.get_card_views():
			assert_true(not _rects_overlap(con_rect, cv.get_global_rect()), "console does not overlap hand card %d at %s" % [cv.instance_id, str(sz)])
		vp.queue_free()
		await process_frame

	# Behaviour at 1280x720
	var vp2: SubViewport = SubViewport.new()
	vp2.size = Vector2i(1280, 720)
	root.add_child(vp2)
	var bs2: BattleScreen = packed.instantiate() as BattleScreen
	vp2.add_child(bs2)
	await process_frame
	bs2.start_new_battle("furnace", "z1_riot_pair", 42, false)
	await process_frame
	var st: BattleState = bs2.engine.state
	st.ep = 6
	bs2.refresh_all(false)
	assert_eq(BattleScreen.element_hotkey_index(KEY_1), 0, "key 1 -> index 0")
	assert_eq(BattleScreen.element_hotkey_index(KEY_5), 4, "key 5 -> index 4")
	assert_eq(BattleScreen.element_hotkey_index(KEY_7), 6, "key 7 -> index 6")
	assert_eq(BattleScreen.element_hotkey_index(KEY_KP_6), 5, "numpad 6 -> index 5")
	assert_eq(BattleScreen.element_hotkey_index(KEY_8), -1, "key 8 unmapped")
	var con2: ElementShiftConsole = bs2._shift_console
	for el2: String in NEW_ELEMS:
		assert_true(con2.is_switch_locked(el2), "%s switch greyed/locked" % el2)
		assert_true(not con2.is_switch_clickable(el2), "%s switch not clickable" % el2)
	var before: String = st.current_element
	assert_eq(bs2.hotkey_shift(4), false, "hotkey 5 ignored while pressure locked")
	assert_eq(st.current_element, before, "locked hotkey does not change element")
	var kev: InputEventKey = InputEventKey.new()
	kev.keycode = KEY_6
	kev.pressed = true
	bs2._unhandled_input(kev)
	assert_eq(st.current_element, before, "key 6 (radiation, locked) ignored")
	assert_eq(st.ep, 6, "locked hotkey spends no EP")
	# Old elements still switch via keys 1-4
	var target_old: String = "gravity" if before != "gravity" else "thermal"
	var kev2: InputEventKey = InputEventKey.new()
	kev2.keycode = KEY_3 if target_old == "gravity" else KEY_2
	kev2.pressed = true
	bs2._unhandled_input(kev2)
	assert_eq(st.current_element, target_old, "key %s switches to %s" % [str(kev2.keycode), target_old])
	# Unlock pressure at runtime -> slot becomes clickable and key 5 shifts
	st.locked_elements.erase("pressure")
	st.unreleased_elements.erase("pressure")
	st.ep = 6
	bs2.refresh_all(false)
	assert_true(not con2.is_switch_locked("pressure"), "pressure slot unlocked")
	assert_true(con2.is_switch_clickable("pressure"), "pressure slot clickable once unlocked")
	var kev3: InputEventKey = InputEventKey.new()
	kev3.keycode = KEY_5
	kev3.pressed = true
	bs2._unhandled_input(kev3)
	assert_eq(st.current_element, "pressure", "key 5 shifts to pressure when unlocked")
	assert_eq(st.active_phase_bonus, "pressurize", "UI shift triggers pressurize")
	assert_true(UiTheme.phase_bonus_cn(st.active_phase_bonus).begins_with("增压"), "phase label Chinese")
	assert_true(bs2._phase_lbl.text.contains("增压"), "phase HUD label shows 增压")
	# Fallback rendering for not-yet-merged icons must not crash; icon availability is optional
	for el3: String in NEW_ELEMS:
		var has_png: bool = FileAccess.file_exists("res://assets/icons/elem_%s.png" % el3) or ResourceLoader.exists("res://assets/icons/elem_%s.png" % el3)
		assert_eq(ArtRegistry.has_element_icon(el3), has_png, "%s icon lookup matches file presence (fallback when missing)" % el3)
	for old_el: String in ["kinetic", "thermal", "gravity", "electromagnetic"]:
		assert_true(ArtRegistry.has_element_icon(old_el), "%s icon still loads" % old_el)
	# Weather astrolabe shows Chinese high-pressure label
	st.current_weather_id = "high_pressure"
	bs2.refresh_all(false)
	assert_eq(bs2._weather_slots[0]._name_short, "高压", "astrolabe shows 高压")
	assert_true(not _has_ascii_word(bs2._weather_slots[0]._mult_tag), "astrolabe tag Chinese")
	# Enemy pollution & player pressure_boost status display
	var e0: Dictionary = st.get_alive_enemies()[0]
	bs2.engine._apply_pollution(e0, 200, 2)
	st.player_statuses["pressure_boost"] = { "value": 30, "turns": 2 }
	bs2.refresh_all(false)
	await process_frame
	var tip: Dictionary = bs2._stage.get_tooltip_at_tile(int(e0.get("tile", 0)))
	assert_true(str(tip.get("body", "")).contains("污染×2"), "enemy tooltip shows 污染×2")
	assert_true(not str(tip.get("body", "")).contains("pollution"), "enemy tooltip has no 'pollution' key leak")
	assert_true(bs2._ui_player_status_lbl.text.contains("压缩增压"), "player status shows 压缩增压")
	assert_true(not bs2._ui_player_status_lbl.text.contains("pressure_boost"), "player status no snake_case leak")
	vp2.queue_free()
	await process_frame
	return true
