class_name PrologueBattleBridge
extends CanvasLayer

signal battle_started(battle_id: String, request: Dictionary)
signal battle_finished(battle_id: String, outcome: String, final_state: BattleState)
signal return_to_menu_requested(battle_id: String)

const BATTLE_SCREEN_SCENE: String = "res://src/ui/battle_screen.tscn"
const ELEMENTS_JSON: String = "res://data/elements.json"

static var _element_unlock_flags_cache: Dictionary = {}
static var _element_unlock_flags_loaded: bool = false

var _screen: BattleScreen = null
var _active_battle_id: String = ""
var _active_request: Dictionary = {}
var _active_state: PrologueStateManager = null


func build_battle_request(battle_id: String, p_state: PrologueStateManager, p_data: PrologueData) -> Dictionary:
	if p_state == null or p_data == null:
		return {}
	var bdef: Dictionary = p_data.get_battle(battle_id)
	if bdef.is_empty():
		return {}

	var deck_copy: Array[Dictionary] = p_state.get_deck_copy()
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
	shared_sfx: SfxSynth = null
) -> Dictionary:
	close_battle()
	var req: Dictionary = build_battle_request(battle_id, p_state, p_data)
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
		rec = p_state.record_battle_result(battle_id, outcome)
		p_state.set_busy(false)
	battle_finished.emit(battle_id, outcome, final_state)
	return rec


func get_active_screen() -> BattleScreen:
	return _screen


func get_active_request() -> Dictionary:
	return _active_request


func close_battle() -> void:
	if _screen != null and is_instance_valid(_screen):
		if _screen.external_battle_finished.is_connected(_on_screen_battle_finished):
			_screen.external_battle_finished.disconnect(_on_screen_battle_finished)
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
