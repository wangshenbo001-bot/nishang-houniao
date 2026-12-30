class_name PrologueBattleBridge
extends CanvasLayer

signal battle_started(battle_id: String, request: Dictionary)
signal battle_finished(battle_id: String, outcome: String, final_state: BattleState)
signal battle_retreated(battle_id: String, payload: Dictionary)
signal return_to_menu_requested(battle_id: String)

const BATTLE_SCREEN_SCENE: String = "res://src/ui/battle_screen.tscn"
const ELEMENTS_JSON: String = "res://data/elements.json"

static var _element_unlock_flags_cache: Dictionary = {}
static var _element_unlock_flags_loaded: bool = false

var _screen: BattleScreen = null
var _active_battle_id: String = ""
var _active_request: Dictionary = {}
var _active_state: PrologueStateManager = null


func build_battle_request(
	battle_id: String,
	p_state: PrologueStateManager,
	p_data: PrologueData,
	loadout_override: Dictionary = {}
) -> Dictionary:
	if p_state == null or p_data == null:
		return {}
	var bdef: Dictionary = p_data.get_battle(battle_id)
	if bdef.is_empty():
		return {}

	var deck_copy: Array[Dictionary] = p_state.get_deck_copy()
	if loadout_override.has("deck_cards") and typeof(loadout_override["deck_cards"]) == TYPE_ARRAY:
		var custom_cards: Array = loadout_override["deck_cards"] as Array
		if not custom_cards.is_empty():
			deck_copy = []
			for cv: Variant in custom_cards:
				if typeof(cv) == TYPE_DICTIONARY:
					deck_copy.append((cv as Dictionary).duplicate(true))
				else:
					deck_copy.append({ "card_id": str(cv), "mutations": [] as Array[String] })
	var mod_copy: Array[String] = p_state.modules.duplicate()
	var bopts_src: Dictionary = bdef.get("battle_opts", {}) as Dictionary
	var bopts: Dictionary = bopts_src.duplicate(true)
	if not bopts.has("weather_pool_override"):
		var default_wp: String = str(p_data.config.get("weather_pool_override", "prologue_calm"))
		if default_wp != "":
			bopts["weather_pool_override"] = default_wp
	# 第一章元素树：已学技能传给战斗核
	var skill_copy: Array = []
	for sk_var: Variant in p_state.skills:
		skill_copy.append(str(sk_var))
	bopts["skills"] = skill_copy
	# 第一章：电磁在 S2 磁选机房解锁之前不可切
	if not p_state.is_flag_true("m2_em_unlocked"):
		var locked: Array = bopts.get("locked_elements", []) as Array
		if not locked.has("electromagnetic"):
			locked.append("electromagnetic")
		bopts["locked_elements"] = locked
	# 后续章节元素（气压/辐射/生化）默认由战斗核灰锁；只有对应章节 unlock_flag 为真时才解锁
	var unlocked: Array = bopts.get("unlocked_elements", []) as Array
	var flag_map: Dictionary = element_unlock_flags()
	for el_var: Variant in flag_map.keys():
		var el_id: String = str(el_var)
		if p_state.is_flag_true(str(flag_map[el_var])) and not unlocked.has(el_id):
			unlocked.append(el_id)
	if not unlocked.is_empty():
		bopts["unlocked_elements"] = unlocked
	if loadout_override.has("equipped_elements") and typeof(loadout_override["equipped_elements"]) == TYPE_ARRAY:
		var eq_raw: Array = loadout_override["equipped_elements"] as Array
		var eq_typed: Array[String] = []
		for ev: Variant in eq_raw:
			var es: String = str(ev)
			if es != "" and not eq_typed.has(es):
				eq_typed.append(es)
		if eq_typed.size() == DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			bopts["equipped_elements"] = eq_typed
			bopts["overcap_enabled"] = true
			bopts["ep_flags"] = p_state.flags.duplicate(true)
	if p_state.is_flag_true("ch13_receiver_solved"):
		bopts["receiver_disabled"] = true
	if not p_state.ep_milestones_claimed.is_empty():
		bopts["ep_flags"] = p_state.flags.duplicate(true)
		bopts["overcap_enabled"] = true
	# v3.0 撤退【熵蚀虚弱】生命上限折减、战前补给针剂与自动元素切换 + v3.0.1 主角命名同步
	bopts["weakness_stacks"] = p_state.weakness_stacks
	bopts["hp_ratio_permille"] = p_state.current_hp_ratio_permille
	bopts["auto_element_shift"] = GameSettingsV3.auto_element_shift
	bopts["equipped_prosthetic_cores"] = p_state.get_equipped_prosthetic_cores()
	bopts["hero_display_name"] = p_state.get_hero_display_name()
	var stims: Dictionary = p_state.active_prebattle_stimulants
	if int(stims.get("stored_ep", 0)) > 0:
		bopts["prebattle_stored_ep"] = int(stims.get("stored_ep", 0))
	if int(stims.get("starting_shield", 0)) > 0:
		bopts["prebattle_shield"] = int(stims.get("starting_shield", 0))

	var seeds_map: Dictionary = p_data.config.get("battle_seeds", {}) as Dictionary
	var fixed_seed: int = int(roundf(float(bdef.get("seed", seeds_map.get(battle_id, 39801)))))
	var obj_label: String = str(bdef.get("objective_label", str(bdef.get("name", battle_id))))
	var chosen_core: String = p_state.core_id if p_state.core_id != "" else str(bdef.get("core_id", "furnace"))

	var hints_copy: Array[Dictionary] = []
	for h_raw: Variant in (bdef.get("teaching_hints", []) as Array):
		if typeof(h_raw) == TYPE_DICTIONARY:
			hints_copy.append((h_raw as Dictionary).duplicate(true))

	return {
		"battle_id": battle_id,
		"encounter_id": str(bdef.get("encounter_id", "")),
		"core_id": chosen_core,
		"seed": fixed_seed,
		"deck_overrides": deck_copy,
		"module_ids": mod_copy,
		"battle_opts": bopts,
		"objective_label": obj_label,
		"reward_key": str(bdef.get("reward_key", battle_id)),
		"teaching_hints": hints_copy,
		"meta_info": {
			"run_mode": false,
			"external_result": true,
			"node_label": obj_label,
			"deck_entries": deck_copy,
		},
	}


func create_headless_engine(battle_id: String, p_state: PrologueStateManager, p_data: PrologueData, gd: GameData) -> BattleEngine:
	if gd == null:
		return null
	var req: Dictionary = build_battle_request(battle_id, p_state, p_data)
	if req.is_empty():
		return null
	var deck_arr: Array = req.get("deck_overrides", []) as Array
	var mod_arr: Array[String] = []
	for mv: Variant in (req.get("module_ids", []) as Array):
		mod_arr.append(str(mv))
	return BattleEngine.create_battle(
		gd,
		str(req.get("encounter_id", "")),
		str(req.get("core_id", "furnace")),
		int(req.get("seed", 39801)),
		deck_arr,
		mod_arr,
		req.get("battle_opts", {}) as Dictionary
	)


func start_battle(
	battle_id: String,
	p_state: PrologueStateManager,
	p_data: PrologueData,
	shared_gd: GameData = null,
	shared_sfx: SfxSynth = null,
	loadout_override: Dictionary = {}
) -> Dictionary:
	close_battle()
	var req: Dictionary = build_battle_request(battle_id, p_state, p_data, loadout_override)
	if req.is_empty():
		push_error("PrologueBattleBridge: invalid battle_id '%s'" % battle_id)
		return {}

	_active_battle_id = battle_id
	_active_request = req
	_active_state = p_state
	p_state.pending_battle = battle_id
	p_state.set_busy(true)

	var packed: PackedScene = load(BATTLE_SCREEN_SCENE) as PackedScene
	if packed == null:
		push_error("PrologueBattleBridge: failed to load %s" % BATTLE_SCREEN_SCENE)
		p_state.set_busy(false)
		return {}

	_screen = packed.instantiate() as BattleScreen
	_screen.prepare_external_mode(true)
	if shared_gd != null or shared_sfx != null:
		_screen.configure_shared(shared_gd, shared_sfx)
	add_child(_screen)
	if not _screen.is_node_ready():
		await _screen.ready

	var engine_gd: GameData = _screen.gd if _screen.gd != null else shared_gd
	var deck_arr: Array = req.get("deck_overrides", []) as Array
	var mod_arr: Array[String] = []
	for mv: Variant in (req.get("module_ids", []) as Array):
		mod_arr.append(str(mv))
	p_state.consume_prebattle_stimulants()
	var eng: BattleEngine = BattleEngine.create_battle(
		engine_gd,
		str(req.get("encounter_id", "")),
		str(req.get("core_id", "furnace")),
		int(req.get("seed", 39801)),
		deck_arr,
		mod_arr,
		req.get("battle_opts", {}) as Dictionary
	)

	_screen.external_battle_finished.connect(_on_screen_battle_finished)
	if _screen.has_signal("battle_retreated"):
		_screen.battle_retreated.connect(_on_screen_battle_retreated)
	_screen.return_to_menu_requested.connect(_on_screen_return_requested)
	_screen.start_external_battle(eng, req.get("meta_info", {}) as Dictionary)
	battle_started.emit(battle_id, req)
	return req


func start_deep_campaign_battle(
	payload: Dictionary,
	p_state: PrologueStateManager,
	shared_gd: GameData = null,
	shared_sfx: SfxSynth = null,
	loadout_override: Dictionary = {}
) -> Dictionary:
	close_battle()
	if payload.is_empty() or p_state == null:
		return {}
	var enc_id: String = str(payload.get("encounter_id", ""))
	if enc_id == "":
		return {}
	var ch_num: int = int(payload.get("chapter_num", 1))
	var battle_id: String = "DEEP_CH%02d_%s" % [ch_num, enc_id.to_upper()]
	var deck_copy: Array[Dictionary] = p_state.get_deck_copy()
	if loadout_override.has("deck_cards") and typeof(loadout_override["deck_cards"]) == TYPE_ARRAY:
		var custom_cards: Array = loadout_override["deck_cards"] as Array
		if not custom_cards.is_empty():
			deck_copy = []
			for cv: Variant in custom_cards:
				deck_copy.append({ "card_id": str(cv), "mutations": [] as Array[String] })
	var stims_d: Dictionary = p_state.active_prebattle_stimulants
	var bopts: Dictionary = {
		"start_weather": str(payload.get("start_weather", "calm")),
		"backdrop_override": str(payload.get("backdrop_override", payload.get("battle_bg", ""))),
		"skills": p_state.skills.duplicate(),
		"unlocked_elements": p_state.get_unlocked_elements(),
		"ep_flags": p_state.flags.duplicate(true),
		"overcap_enabled": true,
		"weakness_stacks": p_state.weakness_stacks,
		"hp_ratio_permille": p_state.current_hp_ratio_permille,
		"auto_element_shift": GameSettingsV3.auto_element_shift,
		"equipped_prosthetic_cores": p_state.get_equipped_prosthetic_cores(),
		"prebattle_stored_ep": int(stims_d.get("stored_ep", 0)),
		"prebattle_shield": int(stims_d.get("starting_shield", 0)),
	}
	if payload.has("enemy_hp_mult_pct"):
		bopts["enemy_hp_mult_pct"] = int(payload.get("enemy_hp_mult_pct", 100))
	if payload.has("enemy_dmg_mult_pct"):
		bopts["enemy_dmg_mult_pct"] = int(payload.get("enemy_dmg_mult_pct", 100))
	if loadout_override.has("equipped_elements") and typeof(loadout_override["equipped_elements"]) == TYPE_ARRAY:
		var eq_typed: Array[String] = []
		for ev: Variant in (loadout_override["equipped_elements"] as Array):
			var es: String = str(ev)
			if es != "" and not eq_typed.has(es):
				eq_typed.append(es)
		if eq_typed.size() == DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			bopts["equipped_elements"] = eq_typed
	var seed_val: int = abs((battle_id + "_" + str(p_state.variation_seed)).hash()) % 900000 + 10000
	var obj_label: String = str(payload.get("title", "纵深战区遭遇战"))
	var req: Dictionary = {
		"battle_id": battle_id,
		"encounter_id": enc_id,
		"core_id": p_state.core_id if p_state.core_id != "" else "furnace",
		"seed": seed_val,
		"deck_overrides": deck_copy,
		"module_ids": p_state.modules.duplicate(),
		"battle_opts": bopts,
		"objective_label": obj_label,
		"is_deep_battle": true,
		"deep_payload": payload.duplicate(true),
		"meta_info": {
			"run_mode": false,
			"external_result": true,
			"node_label": obj_label,
			"deck_entries": deck_copy,
		},
	}

	_active_battle_id = battle_id
	_active_request = req
	_active_state = p_state
	p_state.pending_battle = battle_id
	p_state.set_busy(true)

	var packed: PackedScene = load(BATTLE_SCREEN_SCENE) as PackedScene
	if packed == null:
		p_state.set_busy(false)
		return {}
	_screen = packed.instantiate() as BattleScreen
	_screen.prepare_external_mode(true)
	if shared_gd != null or shared_sfx != null:
		_screen.configure_shared(shared_gd, shared_sfx)
	add_child(_screen)
	if not _screen.is_node_ready():
		await _screen.ready

	var engine_gd: GameData = _screen.gd if _screen.gd != null else shared_gd
	if engine_gd != null:
		ChapterCampaignDirector.inject_v3_content_into_game_data(engine_gd)
	var mod_arr: Array[String] = p_state.modules.duplicate()
	p_state.consume_prebattle_stimulants()
	bopts["hero_display_name"] = p_state.get_hero_display_name()
	var eng: BattleEngine = BattleEngine.create_battle(
		engine_gd,
		enc_id,
		str(req.get("core_id", "furnace")),
		seed_val,
		deck_copy,
		mod_arr,
		bopts
	)
	_screen.external_battle_finished.connect(_on_screen_battle_finished)
	if _screen.has_signal("battle_retreated"):
		_screen.battle_retreated.connect(_on_screen_battle_retreated)
	_screen.return_to_menu_requested.connect(_on_screen_return_requested)
	_screen.start_external_battle(eng, req.get("meta_info", {}) as Dictionary)
	battle_started.emit(battle_id, req)
	return req


func start_wild_battle(
	payload: Dictionary,
	p_state: PrologueStateManager,
	p_data: PrologueData,
	shared_gd: GameData = null,
	shared_sfx: SfxSynth = null,
	loadout_override: Dictionary = {}
) -> Dictionary:
	close_battle()
	if payload.is_empty() or p_state == null:
		return {}
	var planet_id: String = str(payload.get("planet_id", "toi_700_d"))
	var enc_id: String = str(payload.get("encounter_id", "z1_riot_pair"))
	var is_elite: bool = bool(payload.get("is_elite_bounty", false))
	var battle_id: String = "WILD_%s_%s" % [planet_id.to_upper(), "ELITE" if is_elite else "PATROL"]
	var deck_copy: Array[Dictionary] = p_state.get_deck_copy()
	if loadout_override.has("deck_cards") and typeof(loadout_override["deck_cards"]) == TYPE_ARRAY:
		var custom_cards: Array = loadout_override["deck_cards"] as Array
		if not custom_cards.is_empty():
			deck_copy = []
			for cv: Variant in custom_cards:
				deck_copy.append({ "card_id": str(cv), "mutations": [] as Array[String] })
	var stims_w: Dictionary = p_state.active_prebattle_stimulants
	var bopts: Dictionary = {
		"start_weather": str(payload.get("start_weather", "calm")),
		"backdrop_override": str(payload.get("battle_bg", "")),
		"skills": p_state.skills.duplicate(),
		"unlocked_elements": p_state.get_unlocked_elements(),
		"ep_flags": p_state.flags.duplicate(true),
		"overcap_enabled": true,
		"weakness_stacks": p_state.weakness_stacks,
		"hp_ratio_permille": p_state.current_hp_ratio_permille,
		"auto_element_shift": GameSettingsV3.auto_element_shift,
		"equipped_prosthetic_cores": p_state.get_equipped_prosthetic_cores(),
		"prebattle_stored_ep": int(stims_w.get("stored_ep", 0)),
		"prebattle_shield": int(stims_w.get("starting_shield", 0)),
	}
	if loadout_override.has("equipped_elements") and typeof(loadout_override["equipped_elements"]) == TYPE_ARRAY:
		var eq_typed: Array[String] = []
		for ev: Variant in (loadout_override["equipped_elements"] as Array):
			var es: String = str(ev)
			if es != "" and not eq_typed.has(es):
				eq_typed.append(es)
		if eq_typed.size() == DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			bopts["equipped_elements"] = eq_typed
	var seed_val: int = abs((battle_id + "_" + str(p_state.get_flag("v2_wild_battle_epoch", 0))).hash()) % 900000 + 10000
	var obj_label: String = str(payload.get("title", "野外巡猎战"))
	var req: Dictionary = {
		"battle_id": battle_id,
		"encounter_id": enc_id,
		"core_id": p_state.core_id if p_state.core_id != "" else "furnace",
		"seed": seed_val,
		"deck_overrides": deck_copy,
		"module_ids": p_state.modules.duplicate(),
		"battle_opts": bopts,
		"objective_label": obj_label,
		"is_wild_battle": true,
		"wild_payload": payload.duplicate(true),
		"meta_info": {
			"run_mode": false,
			"external_result": true,
			"node_label": obj_label,
			"deck_entries": deck_copy,
		},
	}

	_active_battle_id = battle_id
	_active_request = req
	_active_state = p_state
	p_state.pending_battle = battle_id
	p_state.set_busy(true)

	var packed: PackedScene = load(BATTLE_SCREEN_SCENE) as PackedScene
	if packed == null:
		p_state.set_busy(false)
		return {}
	_screen = packed.instantiate() as BattleScreen
	_screen.prepare_external_mode(true)
	if shared_gd != null or shared_sfx != null:
		_screen.configure_shared(shared_gd, shared_sfx)
	add_child(_screen)
	if not _screen.is_node_ready():
		await _screen.ready

	var engine_gd: GameData = _screen.gd if _screen.gd != null else shared_gd
	if engine_gd != null:
		ChapterCampaignDirector.inject_v3_content_into_game_data(engine_gd)
	var mod_arr: Array[String] = p_state.modules.duplicate()
	p_state.consume_prebattle_stimulants()
	bopts["hero_display_name"] = p_state.get_hero_display_name()
	var eng: BattleEngine = BattleEngine.create_battle(
		engine_gd,
		enc_id,
		str(req.get("core_id", "furnace")),
		seed_val,
		deck_copy,
		mod_arr,
		bopts
	)
	_screen.external_battle_finished.connect(_on_screen_battle_finished)
	if _screen.has_signal("battle_retreated"):
		_screen.battle_retreated.connect(_on_screen_battle_retreated)
	_screen.return_to_menu_requested.connect(_on_screen_return_requested)
	_screen.start_external_battle(eng, req.get("meta_info", {}) as Dictionary)
	battle_started.emit(battle_id, req)
	return req


func finalize_battle_result(
	battle_id: String,
	outcome: String,
	final_state: BattleState,
	p_state: PrologueStateManager
) -> Dictionary:
	var rec: Dictionary = {}
	if p_state != null:
		if outcome == "retreat":
			rec = p_state.apply_tactical_retreat_penalty()
		else:
			rec = p_state.record_battle_result(battle_id, outcome)
		p_state.set_busy(false)
	battle_finished.emit(battle_id, outcome, final_state)
	return rec


func retreat_from_active_battle(p_state: PrologueStateManager = null) -> Dictionary:
	var st_ref: PrologueStateManager = p_state if p_state != null else _active_state
	var bid: String = _active_battle_id
	var final_st: BattleState = _screen.engine.state if (_screen != null and is_instance_valid(_screen) and _screen.engine != null) else null
	var res: Dictionary = finalize_battle_result(bid, "retreat", final_st, st_ref)
	close_battle()
	return res


func get_active_screen() -> BattleScreen:
	return _screen


func get_active_request() -> Dictionary:
	return _active_request


func close_battle() -> void:
	if _screen != null and is_instance_valid(_screen):
		if _screen.external_battle_finished.is_connected(_on_screen_battle_finished):
			_screen.external_battle_finished.disconnect(_on_screen_battle_finished)
		if _screen.has_signal("battle_retreated") and _screen.battle_retreated.is_connected(_on_screen_battle_retreated):
			_screen.battle_retreated.disconnect(_on_screen_battle_retreated)
		if _screen.return_to_menu_requested.is_connected(_on_screen_return_requested):
			_screen.return_to_menu_requested.disconnect(_on_screen_return_requested)
		_screen.queue_free()
	_screen = null
	_active_battle_id = ""
	_active_request = {}
	if _active_state != null:
		_active_state.set_busy(false)
	_active_state = null


func _on_screen_battle_finished(outcome: String, final_state: BattleState) -> void:
	var bid: String = _active_battle_id
	var st_ref: PrologueStateManager = _active_state
	finalize_battle_result(bid, outcome, final_state, st_ref)


func _on_screen_battle_retreated(payload: Dictionary) -> void:
	var bid: String = _active_battle_id
	battle_retreated.emit(bid, payload)


func _on_screen_return_requested() -> void:
	return_to_menu_requested.emit(_active_battle_id)


## elements.json 中 default_locked 元素的 { element_id: unlock_flag }（数据驱动，缓存一次）。
static func element_unlock_flags() -> Dictionary:
	if _element_unlock_flags_loaded:
		return _element_unlock_flags_cache
	_element_unlock_flags_loaded = true
	if not FileAccess.file_exists(ELEMENTS_JSON):
		return _element_unlock_flags_cache
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ELEMENTS_JSON))
	if typeof(parsed) != TYPE_DICTIONARY:
		return _element_unlock_flags_cache
	for e_var: Variant in ((parsed as Dictionary).get("elements", []) as Array):
		if typeof(e_var) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = e_var as Dictionary
		var flag: String = str(ed.get("unlock_flag", ""))
		if bool(ed.get("default_locked", false)) and flag != "":
			_element_unlock_flags_cache[str(ed.get("id", ""))] = flag
	return _element_unlock_flags_cache
