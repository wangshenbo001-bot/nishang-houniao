class_name PrologueStateManager
extends Node

signal state_reset
signal area_changed(area_id: String, spawn_id: String)
signal flag_changed(flag_name: String, value: Variant)
signal deck_changed
signal shards_changed(new_total: int)
signal supplies_changed(supplies: Dictionary)
signal clue_added(clue_id: String, recovered: bool)
signal synth_completed(synth_id: String)
signal event_resolved(anchor_id: String, variant_id: String)
signal battle_recorded(battle_id: String, outcome: String)
signal skills_changed()
signal weakness_changed(weakness_stacks: int, hp_ratio_permille: int)
signal consumables_changed()
signal prosthetic_cores_changed()
signal save_completed(ok: bool, path: String)
signal busy_changed(is_busy: bool)

const DEFAULT_SAVE_PATH: String = "user://prologue_save.json"
const SAVE_VERSION: int = 3
const MANUAL_SAVE_SLOTS: int = 3
const DEFAULT_VARIATION_SEED: int = 398202612

var save_path: String = DEFAULT_SAVE_PATH
var data: PrologueData = null
var busy: bool = false

var started: bool = false
var prologue_complete: bool = false
var hero_name: String = "江渡"
var guide_name: String = "苏未晞"
var current_area: String = "p1_pipe"
var spawn_id: String = "start"
var player_pos: Vector2 = Vector2.ZERO

var core_id: String = "furnace"
var modules: Array[String] = []
var deck_entries: Array[Dictionary] = []
# v2.0 构筑收藏与 5 套 30 张卡组预设 + 三阶星球经济状态
var card_collection: Dictionary = {}
var deck_presets: Array[Dictionary] = []
var active_preset_index: int = 0
var ep_milestones_claimed: Array[String] = []
var last_ceremony_ep_max: int = 4
var entropy_dust: int = 0
var singularity_cores: int = 0
var planet_materials: Dictionary = {}
var merchant_bought: Dictionary = {}
var commissions_done: Array[String] = []
var sealed_veins_harvested: Array[String] = []
var sector_alerts: Array[Dictionary] = []
var shards: int = 0
var supplies: Dictionary = { "oxygen": 0, "fuel": 0, "biomaterial": 0 }
# 第一章觉醒：科技点（元素树加点）与已学技能（元素树节点）
var skill_points: int = 0
var skills: Array[String] = []
# 第一章《赤沙》· 火星资源（采集）与已制作的一次性配方
var resources: Dictionary = { "iron_dust": 0, "coil": 0, "old_battery": 0, "water_ice": 0, "dry_ice": 0 }
var crafted_once: Array[String] = []

var clues_found: Array[String] = []
var clues_recovered: Array[String] = []
var synth_done: Array[String] = []
var battles_won: Dictionary = {}
var rewards_claimed: Dictionary = {}
var shop_bought: Array[String] = []
var event_anchors: Dictionary = {}
var event_done: Array[String] = []
var puzzles_solved: Dictionary = {}
var seven_recovery_used: bool = false

var flags: Dictionary = {}
var seen_hints: Array[String] = []
var pending_battle: String = ""
var variation_seed: int = DEFAULT_VARIATION_SEED
var playtime_seconds: float = 0.0

# v3.0 撤退【熵蚀虚弱】惩罚、持久化生命比例与医疗/战前补给消耗品
var weakness_stacks: int = 0
var current_hp_ratio_permille: int = 1000
var total_retreats: int = 0
var consumable_inventory: Dictionary = {}
var active_prebattle_stimulants: Dictionary = { "stored_ep": 0, "starting_shield": 0, "items": [] }
var unlocked_prosthetic_cores: Array[String] = []
var equipped_prosthetic_cores: Array[String] = []
var last_saved_slot_label: String = ""
var last_saved_timestamp: String = ""
var _campaign_director: ChapterCampaignDirector = null
var _expedition_events: ExpeditionEventEngine = null
var _wild_spawner: PeriodicWildSpawner = null


func get_campaign_director() -> ChapterCampaignDirector:
	if _campaign_director == null:
		_campaign_director = ChapterCampaignDirector.new()
		ChapterCampaignDirector.ensure_loaded()
	return _campaign_director


func get_expedition_event_engine() -> ExpeditionEventEngine:
	if _expedition_events == null:
		_expedition_events = ExpeditionEventEngine.new()
		_expedition_events.ensure_loaded()
	return _expedition_events


func get_wild_spawner() -> PeriodicWildSpawner:
	if _wild_spawner == null:
		_wild_spawner = PeriodicWildSpawner.new()
		_wild_spawner.ensure_loaded()
	return _wild_spawner


func _ready() -> void:
	ensure_data_loaded()


func ensure_data_loaded(gd: GameData = null) -> bool:
	if data != null:
		return true
	var res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	if not bool(res.get("ok", false)):
		push_error("PrologueData load failed: %s" % str(res.get("errors", [])))
		return false
	data = res.get("data") as PrologueData
	var cfg_save: String = str(data.config.get("save_path", DEFAULT_SAVE_PATH))
	if save_path == DEFAULT_SAVE_PATH and cfg_save != "":
		save_path = cfg_save
	return true


func set_prologue_data(pdata: PrologueData) -> void:
	data = pdata


func set_save_path_for_test(custom_path: String) -> void:
	save_path = custom_path


func set_busy(is_busy: bool) -> void:
	if busy == is_busy:
		return
	busy = is_busy
	busy_changed.emit(busy)


func new_game(seed_override: int = 0) -> void:
	ensure_data_loaded()
	var cfg: Dictionary = data.config if data != null else {}
	started = true
	prologue_complete = false
	hero_name = str(cfg.get("default_hero_name", "江渡"))
	guide_name = str(cfg.get("default_guide_name", "苏未晞"))
	current_area = str(cfg.get("start_area", "p1_pipe"))
	spawn_id = str(cfg.get("start_spawn", "start"))
	player_pos = _resolve_spawn_pos(current_area, spawn_id)

	core_id = str(cfg.get("start_core", "furnace"))
	modules = []
	for m_var: Variant in (cfg.get("start_modules", []) as Array):
		modules.append(str(m_var))

	deck_entries = []
	for d_raw: Variant in (cfg.get("start_deck", []) as Array):
		if typeof(d_raw) == TYPE_DICTIONARY:
			var d: Dictionary = d_raw as Dictionary
			var muts: Array[String] = []
			for mv: Variant in (d.get("mutations", []) as Array):
				muts.append(str(mv))
			deck_entries.append({
				"card_id": str(d.get("card_id", "")),
				"mutations": muts,
			})

	shards = int(roundf(float(cfg.get("start_shards", 0))))
	entropy_dust = 0
	singularity_cores = 0
	planet_materials = {}
	merchant_bought = {}
	commissions_done = []
	sealed_veins_harvested = []
	sector_alerts = []
	ep_milestones_claimed = []
	last_ceremony_ep_max = 4
	card_collection = DeckBuilder.build_starter_collection(null)
	for de_init: Dictionary in deck_entries:
		var cid_i: String = str(de_init.get("card_id", ""))
		if cid_i != "":
			card_collection[cid_i] = maxi(int(card_collection.get(cid_i, 0)), 1)
	deck_presets = []
	active_preset_index = 0
	skill_points = int(roundf(float(cfg.get("start_skill_points", 0))))
	skills = []
	resources = { "iron_dust": 0, "coil": 0, "old_battery": 0, "water_ice": 0, "dry_ice": 0 }
	crafted_once = []
	supplies = { "oxygen": 0, "fuel": 0, "biomaterial": 0 }
	clues_found = []
	clues_recovered = []
	synth_done = []
	battles_won = {}
	rewards_claimed = {}
	shop_bought = []
	event_anchors = {}
	event_done = []
	puzzles_solved = {}
	seven_recovery_used = false
	flags = {}
	seen_hints = []
	pending_battle = ""
	playtime_seconds = 0.0
	weakness_stacks = 0
	current_hp_ratio_permille = 1000
	total_retreats = 0
	consumable_inventory = {}
	active_prebattle_stimulants = { "stored_ep": 0, "starting_shield": 0, "items": [] }
	unlocked_prosthetic_cores = []
	equipped_prosthetic_cores = []
	last_saved_slot_label = ""
	last_saved_timestamp = ""
	_campaign_director = ChapterCampaignDirector.new()
	_expedition_events = ExpeditionEventEngine.new()
	_wild_spawner = PeriodicWildSpawner.new()
	busy = false

	variation_seed = seed_override if seed_override > 0 else DEFAULT_VARIATION_SEED
	_roll_all_event_anchors_deterministic()
	state_reset.emit()


func _roll_all_event_anchors_deterministic() -> void:
	if data == null:
		return
	var rng: BattleRng = BattleRng.new()
	rng.init_seed(variation_seed)
	for anchor_id: String in data.event_anchor_order:
		var an: Dictionary = data.get_event_anchor(anchor_id)
		var variant_id: String = _pick_weighted_variant(an, rng)
		event_anchors[anchor_id] = {
			"variant": variant_id,
			"resolved": false,
			"rewarded": false,
			"choice_id": "",
		}


func _pick_weighted_variant(anchor_def: Dictionary, rng: BattleRng) -> String:
	var variants: Array = anchor_def.get("variants", []) as Array
	if variants.is_empty():
		return ""
	var weights: Dictionary = {}
	for v_raw: Variant in variants:
		if typeof(v_raw) == TYPE_DICTIONARY:
			var v: Dictionary = v_raw as Dictionary
			var vid: String = str(v.get("id", ""))
			var w: int = maxi(1, int(roundf(float(v.get("weight", 1)))))
			weights[vid] = w
	var picked: String = rng.pick_weighted(weights)
	if picked != "":
		return picked
	return str((variants[0] as Dictionary).get("id", ""))


func _resolve_spawn_pos(area_id: String, sp_id: String) -> Vector2:
	if data == null:
		return Vector2.ZERO
	var area_def: Dictionary = data.get_area(area_id)
	var spawns: Dictionary = area_def.get("spawns", {}) as Dictionary
	var coords: Variant = spawns.get(sp_id, spawns.get(str(area_def.get("default_spawn", "start")), [0, 0]))
	if typeof(coords) == TYPE_ARRAY and (coords as Array).size() >= 2:
		var arr: Array = coords as Array
		return Vector2(float(arr[0]), float(arr[1]))
	return Vector2.ZERO


static var _rx_417_standalone: RegEx = null
static var _rx_418_standalone: RegEx = null
static var _rx_417_titled: RegEx = null
static var _rx_418_titled: RegEx = null


func set_hero_name(raw_name: String) -> String:
	var cleaned: String = raw_name.strip_edges()
	var fallback: String = str(data.config.get("default_hero_name", "江渡")) if data != null else "江渡"
	hero_name = cleaned if cleaned != "" else fallback
	set_flag("hero_named", true)
	return hero_name


func set_guide_name(raw_name: String) -> String:
	var cleaned: String = raw_name.strip_edges()
	var fallback: String = str(data.config.get("default_guide_name", "苏未晞")) if data != null else "苏未晞"
	guide_name = cleaned if cleaned != "" else fallback
	set_flag("guide_named", true)
	return guide_name


func has_named_hero() -> bool:
	return is_flag_true("hero_named")


func has_named_companion() -> bool:
	return is_flag_true("guide_named")


func has_named_characters() -> bool:
	return is_flag_true("hero_named") or is_flag_true("guide_named")


func get_hero_display_name() -> String:
	return hero_name if is_flag_true("hero_named") else "417"


func get_companion_display_name() -> String:
	return guide_name if is_flag_true("guide_named") else "418"


static func _ensure_name_regexes() -> void:
	if _rx_417_standalone == null:
		_rx_417_standalone = RegEx.new()
		_rx_417_standalone.compile("(?<![0-9A-Za-z_.])(?:编号\\s*)?417(?:\\s*号)?(?![0-9A-Za-z_.])")
	if _rx_418_standalone == null:
		_rx_418_standalone = RegEx.new()
		_rx_418_standalone.compile("(?<![0-9A-Za-z_.])(?:编号\\s*)?418(?:\\s*号)?(?![0-9A-Za-z_.])")
	if _rx_417_titled == null:
		_rx_417_titled = RegEx.new()
		_rx_417_titled.compile("417\\s*[（(][^）)]*[）)]")
	if _rx_418_titled == null:
		_rx_418_titled = RegEx.new()
		_rx_418_titled.compile("418\\s*[（(][^）)]*[）)]")


## Returns true ONLY when the active speaker is a Villain / Hostile Enforcement Entity
## who coldly refuses to acknowledge human names and still addresses them as 417 / 418.
static func is_villain_or_hostile_speaker(speaker_raw: String, _dialogue_id: String = "") -> bool:
	var s: String = speaker_raw.strip_edges()
	if s == "":
		return false
	var sl: String = s.to_lower()
	# Explicit friendly whitelist (protagonists, crew, friendly narrator/UI/system)
	for friendly: String in [
		"417", "418", "江渡", "苏未晞", "苏昧晞", "老陈", "陈守义", "托马", "伊内斯", "苗岚",
		"7", "7 号", "七", "林砚", "312", "系统", "旁白", "逆熵核心", "老板", "情报商",
		"孩子", "维修工", "船工", "门房老李", "老李", "园丁",
	]:
		if s == friendly or s.begins_with(friendly + "（") or s.begins_with(friendly + "(") or s.begins_with(friendly + " ·") or s.begins_with(friendly + "·"):
			return false
	# Villain & hostile enforcement/warden speakers
	for vk: String in [
		"凡恩", "范恩", "fann", "井主", "shepherd", "天幕·牧者", "牧者", "守巢者", "keeper",
		"副首领", "warden", "守卫", "肃清", "处刑", "执政体", "禁卫", "劫掠", "母体", "泰坦",
		"仲裁", "敌方", "警报", "封锁终端", "回收队", "治安队", "监管", "审讯", "巡检官", "收割者", "boss_",
	]:
		if sl.contains(vk):
			return true
	return false


func format_display_text(raw_text: String, speaker_raw: String = "", force_non_villain: bool = false) -> String:
	if raw_text == "":
		return ""
	_ensure_name_regexes()
	var h_named: bool = is_flag_true("hero_named")
	var g_named: bool = is_flag_true("guide_named")
	var h_disp: String = hero_name if h_named else "417"
	var g_disp: String = guide_name if g_named else "418"
	var villain_mode: bool = (not force_non_villain) and is_villain_or_hostile_speaker(speaker_raw)

	var out: String = raw_text
	# Support explicit {hero} / {guide} placeholders (preserve existing pre-naming unit test compatibility when hero_name was explicitly set)
	if villain_mode:
		out = out.replace("{hero}", "417").replace("{guide}", "418")
		# Even if a villain line had a hardcoded default name, normalize to cold serial 417 / 418
		out = out.replace("江渡", "417").replace("苏未晞", "418").replace("苏昧晞", "418")
		return out

	out = out.replace("{hero}", hero_name if h_named else hero_name).replace("{guide}", guide_name if g_named else guide_name)

	# Before naming: prevent premature leakage of hardcoded default names ("江渡"/"苏未晞"/"苏昧晞")
	if not h_named:
		if not raw_text.contains("{hero}"):
			out = out.replace("江渡", "417")
	else:
		out = out.replace("417 · %s" % hero_name, hero_name).replace("417·%s" % hero_name, hero_name)
		out = out.replace("417（%s）" % hero_name, hero_name).replace("417(%s)" % hero_name, hero_name)
		out = out.replace("江渡", hero_name)
		out = _rx_417_standalone.sub(out, hero_name, true)

	if not g_named:
		if not raw_text.contains("{guide}"):
			out = out.replace("苏未晞", "418").replace("苏昧晞", "418")
	else:
		out = out.replace("418 · %s" % guide_name, guide_name).replace("418·%s" % guide_name, guide_name)
		out = out.replace("418（%s）" % guide_name, guide_name).replace("418(%s)" % guide_name, guide_name)
		out = out.replace("苏未晞", guide_name).replace("苏昧晞", guide_name)
		out = _rx_418_standalone.sub(out, guide_name, true)

	return out


func format_text(raw: String, speaker_raw: String = "", force_non_villain: bool = false) -> String:
	return format_display_text(raw, speaker_raw, force_non_villain)


## 对话框/通讯器里显示的说话人名字：命名后不再显示编号或默认旧名。
## 未命名时仍显示 417 / 418（与序章前半段的“只有编号”主题一致）。
func resolve_speaker_title(raw_speaker: String) -> String:
	var s: String = str(raw_speaker).strip_edges()
	var h_named: bool = is_flag_true("hero_named")
	var g_named: bool = is_flag_true("guide_named")
	if h_named:
		if s == "417" or s == "江渡" or s == "{hero}" or s == "417（江渡）" or s == "417 · 江渡" or s == ("417 · %s" % hero_name) or s == ("417（%s）" % hero_name):
			return hero_name
		if s.begins_with("417（") or s.begins_with("417(") or s.begins_with("417 ·") or s.begins_with("417·"):
			return format_display_text(s, "417", true)
	else:
		if s == "江渡":
			return "417"
	if g_named:
		if s == "418" or s == "苏未晞" or s == "苏昧晞" or s == "{guide}" or s == "418（苏未晞）" or s == "418 · 苏未晞" or s == ("418 · %s" % guide_name) or s == ("418（%s）" % guide_name):
			return guide_name
		if s == "418（通讯器）":
			return "%s（通讯器）" % guide_name
		if s.begins_with("418（") or s.begins_with("418(") or s.begins_with("418 ·") or s.begins_with("418·"):
			return format_display_text(s, "418", true)
	else:
		if s == "苏未晞" or s == "苏昧晞":
			return "418"
	return format_display_text(s, s, true)


func display_speaker_name(raw_speaker: String) -> String:
	return resolve_speaker_title(raw_speaker)


static func resolve_active_hero_name_from_tree(node: Node) -> String:
	if node == null or not node.is_inside_tree():
		return "417"
	var ps: PrologueStateManager = node.get_node_or_null("/root/PrologueState") as PrologueStateManager
	if ps != null:
		return ps.get_hero_display_name()
	return "417"


static func format_from_tree(node: Node, raw_text: String, speaker_raw: String = "", force_non_villain: bool = false) -> String:
	if node == null or not node.is_inside_tree():
		return raw_text
	var ps: PrologueStateManager = node.get_node_or_null("/root/PrologueState") as PrologueStateManager
	if ps != null:
		return ps.format_display_text(raw_text, speaker_raw, force_non_villain)
	return raw_text


func set_flag(flag_name: String, value: Variant) -> void:
	flags[flag_name] = value
	if flag_name == "prologue_complete" and bool(value):
		prologue_complete = true
	flag_changed.emit(flag_name, value)


func get_flag(flag_name: String, default_val: Variant = null) -> Variant:
	return flags.get(flag_name, default_val)


func is_flag_true(flag_name: String) -> bool:
	return bool(flags.get(flag_name, false))


func can_transition(from_area: String, to_area: String) -> bool:
	ensure_data_loaded()
	if data == null or not data.areas.has(from_area) or not data.areas.has(to_area):
		return false
	var area_def: Dictionary = data.get_area(from_area)
	for ex_raw: Variant in (area_def.get("exits", []) as Array):
		if typeof(ex_raw) != TYPE_DICTIONARY:
			continue
		var ex: Dictionary = ex_raw as Dictionary
		if str(ex.get("target_area", "")) != to_area:
			continue
		var blocked_flag: String = str(ex.get("blocked_by_flag", ""))
		if blocked_flag != "" and is_flag_true(blocked_flag):
			return false
		var req_flag: String = str(ex.get("requires_flag", ""))
		if req_flag == "" or is_flag_true(req_flag):
			return true
	return false


func get_transition_lock_reason(from_area: String, to_area: String) -> String:
	ensure_data_loaded()
	if data == null or not data.areas.has(from_area):
		return "通道尚未解锁。"
	var area_def: Dictionary = data.get_area(from_area)
	for ex_raw: Variant in (area_def.get("exits", []) as Array):
		if typeof(ex_raw) != TYPE_DICTIONARY:
			continue
		var ex: Dictionary = ex_raw as Dictionary
		if str(ex.get("target_area", "")) != to_area:
			continue
		var hint: String = str(ex.get("unlock_hint", ""))
		if hint != "":
			return hint
	return "通道尚未解锁，请先完成本区主线目标。"


func enter_area(area_id: String, sp_id: String = "", pos_override: Vector2 = Vector2(-1.0, -1.0)) -> bool:
	ensure_data_loaded()
	var is_wild: bool = not WorldExpansionRegistry.get_sector_by_id(area_id).is_empty()
	var is_deep: bool = DeepCampaignSectorArea.is_deep_sector_id(area_id)
	if data != null and not data.areas.has(area_id) and not is_wild and not is_deep:
		return false
	var chosen_spawn: String = sp_id
	if chosen_spawn == "" and data != null and data.areas.has(area_id):
		chosen_spawn = str(data.get_area(area_id).get("default_spawn", "start"))
	if chosen_spawn == "":
		chosen_spawn = "start"
	current_area = area_id
	spawn_id = chosen_spawn
	if pos_override.x >= 0.0 and pos_override.y >= 0.0:
		player_pos = pos_override
	elif is_wild:
		player_pos = Vector2(340.0, 740.0)
	elif is_deep:
		player_pos = Vector2(240.0, 640.0)
	else:
		player_pos = _resolve_spawn_pos(area_id, chosen_spawn)
	area_changed.emit(current_area, spawn_id)
	return true


func add_card(card_id: String, mutations: Array[String] = []) -> bool:
	if card_id == "":
		return false
	var mut_copy: Array[String] = []
	for m: String in mutations:
		mut_copy.append(m)
	deck_entries.append({
		"card_id": card_id,
		"mutations": mut_copy,
	})
	card_collection[card_id] = int(card_collection.get(card_id, 0)) + 1
	deck_changed.emit()
	return true


func grant_collection_card(card_id: String, count: int = 1) -> bool:
	if card_id == "" or count <= 0:
		return false
	card_collection[card_id] = int(card_collection.get(card_id, 0)) + count
	deck_changed.emit()
	return true


func ensure_v2_presets_initialized(gd: GameData) -> void:
	if gd == null:
		return
	if card_collection.is_empty():
		card_collection = DeckBuilder.build_starter_collection(gd)
	if deck_presets.size() != DeckBuilder.PRESET_SLOTS:
		deck_presets = DeckBuilder.build_default_presets(gd, card_collection, get_unlocked_elements())
		active_preset_index = clampi(active_preset_index, 0, DeckBuilder.PRESET_SLOTS - 1)


func get_unlocked_elements() -> Array[String]:
	var out: Array[String] = ["kinetic", "thermal", "gravity"]
	if is_flag_true("m2_em_unlocked"):
		out.append("electromagnetic")
	if is_flag_true("ch2_pressure_unlocked"):
		out.append("pressure")
	if is_flag_true("ch3_radiation_unlocked"):
		out.append("radiation")
	if is_flag_true("ch9_biochemical_unlocked"):
		out.append("biochemical")
	return out


func set_deck_preset(slot_idx: int, preset_name: String, elements: Array[String], cards: Array, gd: GameData) -> Dictionary:
	ensure_v2_presets_initialized(gd)
	if slot_idx < 0 or slot_idx >= DeckBuilder.PRESET_SLOTS:
		return { "ok": false, "reason": "invalid_slot" }
	var vres: Dictionary = DeckBuilder.validate_deck(gd, cards, elements, card_collection, false)
	if not bool(vres.get("ok", false)):
		return vres
	var clean_cards: Array[String] = []
	for c_var: Variant in cards:
		clean_cards.append(str(c_var) if typeof(c_var) == TYPE_STRING else str((c_var as Dictionary).get("card_id", "")))
	deck_presets[slot_idx] = {
		"id": "preset_%d" % (slot_idx + 1),
		"name": preset_name.strip_edges() if preset_name.strip_edges() != "" else ("预设 %d" % (slot_idx + 1)),
		"elements": (vres.get("elements", []) as Array).duplicate(),
		"cards": clean_cards,
	}
	deck_changed.emit()
	return { "ok": true, "slot": slot_idx, "preset": deck_presets[slot_idx] }


func get_active_preset(gd: GameData = null) -> Dictionary:
	if gd != null:
		ensure_v2_presets_initialized(gd)
	if active_preset_index >= 0 and active_preset_index < deck_presets.size():
		return deck_presets[active_preset_index]
	return {}


func get_visited_planet_ids() -> Array[String]:
	var visited: Array[String] = ["earth"]
	var checks: Array[Array] = [
		["mars", ["mars_chapter_started", "chapter1_done", "m5_complete", "prologue_complete"]],
		["venus", ["ch2_venus_started", "ch2_venus_complete", "m5_complete"]],
		["proxima_b", ["ch3_proxima_started", "ch3_proxima_complete", "ch2_venus_complete"]],
		["tau_ceti_e", ["ch4_tauceti_started", "ch4_tauceti_complete", "ch3_proxima_complete"]],
		["teegarden_b", ["ch5_teegarden_started", "ch5_teegarden_complete", "ch4_tauceti_complete"]],
		["trappist_1e", ["ch6_trappist_started", "ch6_trappist_complete", "ch5_teegarden_complete"]],
		["lhs_1140_b", ["ch7_lhs1140_started", "ch7_lhs1140_complete", "ch6_trappist_complete"]],
		["toi_700_d", ["ch8_toi700_started", "ch8_toi700_complete", "ch7_lhs1140_complete"]],
		["k2_18b", ["ch9_k218b_started", "ch9_k218b_complete", "ch8_toi700_complete"]],
		["kepler_186f", ["ch10_kepler186_started", "ch10_kepler186_complete", "ch9_k218b_complete"]],
		["kepler_442b", ["ch11_kepler442_started", "ch11_kepler442_complete", "ch10_kepler186_complete"]],
		["kepler_452b", ["ch12_kepler452_started", "ch12_kepler452_complete", "ch11_kepler442_complete"]],
		["guichao", ["ch14_homecoming_started", "ch13_earth_complete", "homecoming_unlocked"]],
	]
	for entry: Array in checks:
		var pid: String = str(entry[0])
		for f_var: Variant in (entry[1] as Array):
			if is_flag_true(str(f_var)):
				if not visited.has(pid):
					visited.append(pid)
				break
	return visited


func refresh_sector_alerts_for_progress(gd: GameData, seed_val: int = 0) -> Array[Dictionary]:
	if gd == null:
		return sector_alerts
	var visited: Array[String] = get_visited_planet_ids()
	var s: int = seed_val if seed_val > 0 else (variation_seed + battles_won.size() * 31 + int(get_flag("v2_chapter_transition_epoch", 0)) * 97 + 17)
	sector_alerts = EconomyEngine.refresh_sector_alerts(gd, visited, s)
	return sector_alerts


func claim_ep_milestone(chapter_id: String) -> Dictionary:
	var cer: Dictionary = EpProgression.get_milestone_ceremony(chapter_id)
	if cer.is_empty():
		return { "ok": false, "claimed": false, "reason": "no_milestone_for_chapter" }
	var mid: String = str(cer.get("id", chapter_id))
	var already: bool = ep_milestones_claimed.has(mid)
	if not already:
		ep_milestones_claimed.append(mid)
		set_flag(str(cer.get("flag", "")), true)
	return {
		"ok": true,
		"claimed": not already,
		"already_claimed": already,
		"ceremony": cer,
	}


func get_v2_wallet() -> Dictionary:
	return {
		"star_credits": shards,
		"entropy_dust": entropy_dust,
		"singularity_cores": singularity_cores,
		"materials": planet_materials.duplicate(true),
	}


func apply_v2_wallet(wallet: Dictionary) -> void:
	shards = maxi(0, int(wallet.get("star_credits", shards)))
	entropy_dust = maxi(0, int(wallet.get("entropy_dust", entropy_dust)))
	singularity_cores = maxi(0, int(wallet.get("singularity_cores", singularity_cores)))
	var mats: Variant = wallet.get("materials", {})
	if typeof(mats) == TYPE_DICTIONARY:
		planet_materials = (mats as Dictionary).duplicate(true)
	shards_changed.emit(shards)


func add_planet_material(mat_id: String, qty: int = 1) -> void:
	if mat_id == "" or qty <= 0:
		return
	planet_materials[mat_id] = int(planet_materials.get(mat_id, 0)) + qty


func get_deck_copy() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in deck_entries:
		var muts: Array[String] = []
		for mv: Variant in (entry.get("mutations", []) as Array):
			muts.append(str(mv))
		out.append({
			"card_id": str(entry.get("card_id", "")),
			"mutations": muts,
		})
	return out


func add_module(module_id: String) -> bool:
	if module_id == "" or modules.has(module_id):
		return false
	modules.append(module_id)
	deck_changed.emit()
	return true


func add_shards(delta: int) -> void:
	if delta <= 0:
		return
	shards += delta
	shards_changed.emit(shards)


# ---------------------------------------------------------------------------
# 第一章《赤沙》：科技点与元素树
# ---------------------------------------------------------------------------

func add_skill_points(delta: int) -> void:
	if delta <= 0:
		return
	skill_points += delta
	skills_changed.emit()


func has_skill(skill_id: String) -> bool:
	return skills.has(skill_id)


## 返回 { ok, reason }：already_learned / no_points / missing_requires / unknown_skill
func can_learn_skill(skill_id: String) -> Dictionary:
	if data == null or not data.skills.has(skill_id):
		return { "ok": false, "reason": "unknown_skill" }
	if skills.has(skill_id):
		return { "ok": false, "reason": "already_learned" }
	var sk: Dictionary = data.get_skill(skill_id)
	for req_var: Variant in (sk.get("requires", []) as Array):
		if not skills.has(str(req_var)):
			return { "ok": false, "reason": "missing_requires", "requires": str(req_var) }
	var cost: int = int(roundf(float(sk.get("cost", 0))))
	if skill_points < cost:
		return { "ok": false, "reason": "no_points", "cost": cost }
	return { "ok": true, "cost": cost }


func add_resource(resource_id: String, delta: int = 1) -> bool:
	if delta <= 0 or not resources.has(resource_id):
		return false
	resources[resource_id] = int(resources.get(resource_id, 0)) + delta
	return true


func get_resource(resource_id: String) -> int:
	return int(resources.get(resource_id, 0))


## 返回 { ok, reason }：unknown_recipe / already_crafted / missing_resources
func can_craft(recipe_id: String) -> Dictionary:
	if data == null or not data.crafting_recipes.has(recipe_id):
		return { "ok": false, "reason": "unknown_recipe" }
	var recipe: Dictionary = data.get_crafting_recipe(recipe_id)
	if bool(recipe.get("once", false)) and crafted_once.has(recipe_id):
		return { "ok": false, "reason": "already_crafted" }
	var cost: Dictionary = recipe.get("cost", {}) as Dictionary
	var missing: Dictionary = {}
	for res_var: Variant in cost.keys():
		var rid: String = str(res_var)
		var need: int = int(roundf(float(cost[res_var])))
		if int(resources.get(rid, 0)) < need:
			missing[rid] = need - int(resources.get(rid, 0))
	if not missing.is_empty():
		return { "ok": false, "reason": "missing_resources", "missing": missing }
	return { "ok": true }


func craft(recipe_id: String) -> Dictionary:
	var chk: Dictionary = can_craft(recipe_id)
	if not bool(chk.get("ok", false)):
		return chk
	var recipe: Dictionary = data.get_crafting_recipe(recipe_id)
	var cost: Dictionary = recipe.get("cost", {}) as Dictionary
	for res_var: Variant in cost.keys():
		var rid: String = str(res_var)
		resources[rid] = maxi(0, int(resources.get(rid, 0)) - int(roundf(float(cost[res_var]))))
	if bool(recipe.get("once", false)):
		crafted_once.append(recipe_id)
	var out: Dictionary = recipe.get("output", {}) as Dictionary
	var out_kind: String = str(out.get("kind", ""))
	if out_kind == "module":
		add_module(str(out.get("id", "")))
	elif out_kind == "card":
		add_card(str(out.get("id", "")))
	elif out_kind == "supplies":
		var val: Dictionary = out.get("value", {}) as Dictionary
		for sk_var: Variant in val.keys():
			add_supply(str(sk_var), int(roundf(float(val[sk_var]))))
	skills_changed.emit()
	return { "ok": true, "recipe_id": recipe_id, "output": out }


func learn_skill(skill_id: String) -> Dictionary:
	var chk: Dictionary = can_learn_skill(skill_id)
	if not bool(chk.get("ok", false)):
		return chk
	var cost: int = int(chk.get("cost", 0))
	skill_points -= cost
	skills.append(skill_id)
	skills_changed.emit()
	return { "ok": true, "skill_id": skill_id, "cost": cost, "skill_points": skill_points }


func spend_shards(cost: int) -> bool:
	if cost < 0 or shards < cost:
		return false
	shards -= cost
	shards_changed.emit(shards)
	return true


func add_supply(kind: String, delta: int) -> bool:
	if delta <= 0 or not supplies.has(kind):
		return false
	supplies[kind] = int(supplies.get(kind, 0)) + delta
	supplies_changed.emit(supplies.duplicate(true))
	return true


func has_required_supplies() -> bool:
	ensure_data_loaded()
	var req: Dictionary = data.config.get("required_supplies", { "oxygen": 2, "fuel": 4, "biomaterial": 1 }) as Dictionary if data != null else { "oxygen": 2, "fuel": 4, "biomaterial": 1 }
	for k_var: Variant in req.keys():
		var k: String = str(k_var)
		var need: int = int(roundf(float(req[k_var])))
		if int(supplies.get(k, 0)) < need:
			return false
	return true


func is_reward_claimed(reward_key: String) -> bool:
	return bool(rewards_claimed.get(reward_key, false))


func claim_reward_once(reward_key: String, payload: Dictionary) -> Dictionary:
	if reward_key == "":
		return { "ok": false, "claimed": false, "reason": "empty_reward_key" }
	if is_reward_claimed(reward_key):
		return { "ok": true, "claimed": false, "reason": "already_claimed" }

	rewards_claimed[reward_key] = true
	var added_cards: Array[String] = []
	for cid_var: Variant in (payload.get("cards", []) as Array):
		var cid: String = str(cid_var)
		if add_card(cid):
			added_cards.append(cid)

	var added_modules: Array[String] = []
	for mid_var: Variant in (payload.get("modules", []) as Array):
		var mid: String = str(mid_var)
		if add_module(mid):
			added_modules.append(mid)

	var added_shards: int = int(roundf(float(payload.get("shards", 0))))
	if added_shards > 0:
		add_shards(added_shards)

	var added_skill_points: int = int(roundf(float(payload.get("skill_points", 0))))
	if added_skill_points > 0:
		add_skill_points(added_skill_points)

	var added_supplies: Dictionary = {}
	var sup_raw: Variant = payload.get("supplies", {})
	if typeof(sup_raw) == TYPE_DICTIONARY:
		var sup_dict: Dictionary = sup_raw as Dictionary
		for sk_var: Variant in sup_dict.keys():
			var sk: String = str(sk_var)
			var sv: int = int(roundf(float(sup_dict[sk_var])))
			if sv > 0 and add_supply(sk, sv):
				added_supplies[sk] = sv

	var added_clues: Array[String] = []
	for cl_var: Variant in (payload.get("clues", []) as Array):
		var clid: String = str(cl_var)
		if add_clue(clid, false):
			added_clues.append(clid)

	return {
		"ok": true,
		"claimed": true,
		"cards": added_cards,
		"modules": added_modules,
		"shards": added_shards,
		"skill_points": added_skill_points,
		"supplies": added_supplies,
		"clues": added_clues,
	}


func claim_b04_pre_supply() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("b04_pre_supply_reward_key", "P6_PRE_SUPPLY"))
	var cards: Array = data.config.get("b04_pre_supply_cards", []) as Array
	var res: Dictionary = claim_reward_once(key, { "cards": cards })
	if bool(res.get("claimed", false)):
		set_flag("p6_pre_supply_claimed", true)
	return res


func claim_p5_upgrade() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("p5_upgrade_reward_key", "P5_UPGRADE"))
	var mod_id: String = str(data.config.get("p5_upgrade_module", "entropy_expander"))
	var res: Dictionary = claim_reward_once(key, { "modules": [mod_id] })
	if bool(res.get("claimed", false)):
		set_flag("p5_upgrade_installed", true)
	return res


func buy_shop_card(card_id: String) -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "reason": "no_data" }
	var item: Dictionary = data.get_shop_item(card_id)
	if item.is_empty():
		return { "ok": false, "reason": "invalid_shop_item" }
	if shop_bought.has(card_id):
		return { "ok": false, "reason": "already_bought" }
	var price: int = int(roundf(float(item.get("price", 0))))
	if shards < price:
		return { "ok": false, "reason": "not_enough_shards" }
	if not spend_shards(price):
		return { "ok": false, "reason": "not_enough_shards" }
	shop_bought.append(card_id)
	add_card(card_id)
	return {
		"ok": true,
		"card_id": card_id,
		"price": price,
		"shards_left": shards,
	}


func has_clue(clue_id: String) -> bool:
	return clues_found.has(clue_id)


func add_clue(clue_id: String, recovered: bool = false) -> bool:
	ensure_data_loaded()
	if data != null and not data.clues.has(clue_id):
		return false
	if clues_found.has(clue_id):
		return false
	clues_found.append(clue_id)
	if recovered and not clues_recovered.has(clue_id):
		clues_recovered.append(clue_id)
	clue_added.emit(clue_id, recovered)
	return true


func get_missing_recoverable_clues() -> Array[String]:
	ensure_data_loaded()
	var missing: Array[String] = []
	if data == null:
		return missing
	for cid: String in data.get_recoverable_clue_ids():
		if not clues_found.has(cid):
			missing.append(cid)
	return missing


func recover_missing_optional_clues() -> Array[String]:
	var missing: Array[String] = get_missing_recoverable_clues()
	var recovered_now: Array[String] = []
	for cid: String in missing:
		if add_clue(cid, true):
			recovered_now.append(cid)
	if not recovered_now.is_empty():
		seven_recovery_used = true
		set_flag("seven_recovery_done", true)
	return recovered_now


func get_clue_progress() -> Dictionary:
	ensure_data_loaded()
	var req_total: int = 0
	var req_got: int = 0
	var opt_total: int = 0
	var opt_got: int = 0
	if data != null:
		for cid: String in data.get_required_clue_ids():
			req_total += 1
			if clues_found.has(cid):
				req_got += 1
		for cid2: String in data.get_optional_clue_ids():
			opt_total += 1
			if clues_found.has(cid2):
				opt_got += 1
	return {
		"required_found": req_got,
		"required_total": req_total,
		"optional_found": opt_got,
		"optional_total": opt_total,
		"total_found": clues_found.size(),
		"total": req_total + opt_total,
	}


func can_synth(synth_id: String) -> bool:
	ensure_data_loaded()
	if data == null:
		return false
	var recipe: Dictionary = data.get_synth(synth_id)
	if recipe.is_empty():
		return false
	for req_var: Variant in (recipe.get("requires", []) as Array):
		if not clues_found.has(str(req_var)):
			return false
	return true


func attempt_synth(clue_ids: Array[String]) -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "reason": "no_data" }
	var normalized: Array[String] = []
	for cid: String in clue_ids:
		if not clues_found.has(cid):
			return { "ok": false, "reason": "clue_not_owned", "missing_clue": cid }
		if not normalized.has(cid):
			normalized.append(cid)
	normalized.sort()
	if normalized.size() != clue_ids.size():
		return { "ok": false, "reason": "duplicate_clue_input" }

	for sid: String in data.synth_order:
		var recipe: Dictionary = data.get_synth(sid)
		var req_sorted: Array[String] = []
		for r_var: Variant in (recipe.get("requires", []) as Array):
			req_sorted.append(str(r_var))
		req_sorted.sort()
		if req_sorted == normalized:
			var already: bool = synth_done.has(sid)
			if not already:
				synth_done.append(sid)
				if bool(recipe.get("tutorial", false)):
					set_flag("clue_tutorial_done", true)
				set_flag("synth_" + sid.to_lower(), true)
				synth_completed.emit(sid)
			return {
				"ok": true,
				"synth_id": sid,
				"already_done": already,
				"result_text": str(recipe.get("result_text", "")),
				"question": str(recipe.get("question", "")),
				"reason": "already_done" if already else "",
			}
	return {
		"ok": false,
		"synth_id": "",
		"already_done": false,
		"result_text": "",
		"question": "",
		"reason": "no_matching_recipe",
	}


func get_or_roll_event_variant(anchor_id: String) -> String:
	ensure_data_loaded()
	if data == null or not data.event_anchors.has(anchor_id):
		return ""
	if event_anchors.has(anchor_id):
		var cur: Dictionary = event_anchors[anchor_id] as Dictionary
		var existing: String = str(cur.get("variant", ""))
		if existing != "":
			return existing
	var rng: BattleRng = BattleRng.new()
	var idx: int = data.event_anchor_order.find(anchor_id)
	rng.init_seed(variation_seed + (idx + 1) * 7919)
	var picked: String = _pick_weighted_variant(data.get_event_anchor(anchor_id), rng)
	event_anchors[anchor_id] = {
		"variant": picked,
		"resolved": false,
		"rewarded": false,
		"choice_id": "",
	}
	return picked


func is_event_resolved(anchor_id: String) -> bool:
	if not event_anchors.has(anchor_id):
		return false
	return bool((event_anchors[anchor_id] as Dictionary).get("resolved", false))


func trigger_event_anchor(anchor_id: String, choice_id: String = "") -> Dictionary:
	ensure_data_loaded()
	if data == null or not data.event_anchors.has(anchor_id):
		return { "ok": false, "reason": "unknown_anchor" }
	var variant_id: String = get_or_roll_event_variant(anchor_id)
	var st_entry: Dictionary = event_anchors[anchor_id] as Dictionary
	if bool(st_entry.get("resolved", false)):
		return {
			"ok": false,
			"reason": "already_resolved",
			"anchor_id": anchor_id,
			"variant_id": variant_id,
		}
	var vdef: Dictionary = data.get_event_variant(anchor_id, variant_id)
	if vdef.is_empty():
		return { "ok": false, "reason": "unknown_variant" }

	var effects: Array = vdef.get("effects", []) as Array
	var used_choice: String = choice_id
	var choices: Array = vdef.get("choices", []) as Array
	if choice_id != "" and not choices.is_empty():
		for ch_raw: Variant in choices:
			if typeof(ch_raw) == TYPE_DICTIONARY:
				var ch: Dictionary = ch_raw as Dictionary
				if str(ch.get("id", "")) == choice_id:
					effects = ch.get("effects", effects) as Array
					break
	elif used_choice == "" and not choices.is_empty() and typeof(choices[0]) == TYPE_DICTIONARY:
		used_choice = str((choices[0] as Dictionary).get("id", ""))

	var applied: Array[Dictionary] = []
	if not bool(st_entry.get("rewarded", false)):
		for eff_raw: Variant in effects:
			if typeof(eff_raw) == TYPE_DICTIONARY:
				applied.append(_apply_event_effect(eff_raw as Dictionary))
		st_entry["rewarded"] = true

	st_entry["resolved"] = true
	st_entry["choice_id"] = used_choice
	event_anchors[anchor_id] = st_entry
	if not event_done.has(anchor_id):
		event_done.append(anchor_id)
	set_flag("event_%s_resolved" % anchor_id, true)
	event_resolved.emit(anchor_id, variant_id)
	return {
		"ok": true,
		"anchor_id": anchor_id,
		"variant_id": variant_id,
		"dialog_id": str(vdef.get("dialog_id", "")),
		"choice_id": used_choice,
		"applied_effects": applied,
	}


func _apply_event_effect(eff: Dictionary) -> Dictionary:
	var etype: String = str(eff.get("type", ""))
	if etype == "clue_if_missing":
		var cid: String = str(eff.get("id", ""))
		if not has_clue(cid) and add_clue(cid, false):
			return { "type": "clue", "id": cid }
		var fallback: Variant = eff.get("else", null)
		if typeof(fallback) == TYPE_DICTIONARY:
			return _apply_event_effect(fallback as Dictionary)
		return { "type": "noop" }
	if etype == "shards":
		var amt: int = int(roundf(float(eff.get("value", 0))))
		add_shards(amt)
		return { "type": "shards", "value": amt }
	if etype == "supply":
		var kind: String = str(eff.get("kind", ""))
		var amt2: int = int(roundf(float(eff.get("value", 0))))
		add_supply(kind, amt2)
		return { "type": "supply", "kind": kind, "value": amt2 }
	if etype == "flag":
		var fname: String = str(eff.get("name", ""))
		var fval: Variant = eff.get("value", true)
		set_flag(fname, fval)
		return { "type": "flag", "name": fname, "value": fval }
	return { "type": "noop" }


func solve_p4_wiring(connections: Dictionary) -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "reason": "no_data" }
	var sol: Dictionary = data.config.get("p4_wiring_solution", { "lighting": "yellow", "power": "blue", "access": "red" }) as Dictionary
	for port_var: Variant in sol.keys():
		var port: String = str(port_var)
		var expected_wire: String = str(sol[port_var])
		if str(connections.get(port, "")) != expected_wire:
			return { "ok": false, "solved": false, "reason": "wrong_wiring" }
	var already: bool = bool(puzzles_solved.get("p4_wiring", false))
	puzzles_solved["p4_wiring"] = true
	set_flag("p4_lift_powered", true)
	var rkey: String = str(data.config.get("p4_wiring_reward_key", "P4_WIRING"))
	var rshards: int = int(roundf(float(data.config.get("p4_wiring_reward_shards", 20))))
	var reward_res: Dictionary = claim_reward_once(rkey, { "shards": rshards })
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"reward": reward_res,
	}


func solve_p5_terminal(password: String) -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "reason": "no_data" }
	var expected: String = str(data.config.get("p5_terminal_password", "417"))
	if password.strip_edges() != expected:
		return { "ok": false, "solved": false, "reason": "wrong_password" }
	var already: bool = bool(puzzles_solved.get("p5_terminal", false))
	puzzles_solved["p5_terminal"] = true
	set_flag("p5_terminal_unlocked", true)
	var rkey: String = str(data.config.get("p5_terminal_reward_key", "P5_TERMINAL"))
	var tclues: Array = data.config.get("p5_terminal_clues", ["C08", "C10"]) as Array
	var reward_res: Dictionary = claim_reward_once(rkey, { "clues": tclues })
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"reward": reward_res,
	}


## 第二章金星《熔压》三阀配平计算：返回三只表盘读数（0..100，目标 50±2）。
## 4 档耦合阀门（0=闭, 1=低流, 2=半开, 3=全开），唯一平衡解：A=3(全开), B=1(低流), C=2(半开) -> [50, 50, 50]。
static func compute_venus_valve_gauges(a: int, b: int, c: int) -> Array[int]:
	var da: int = clampi(a, 0, 3) - 3
	var db: int = clampi(b, 0, 3) - 1
	var dc: int = clampi(c, 0, 3) - 2
	var g1: int = clampi(50 + da * 10 - db * 8 - dc * 9, 0, 100)
	var g2: int = clampi(50 + da * 7 + db * 12 - dc * 8, 0, 100)
	var g3: int = clampi(50 - da * 9 + db * 7 + dc * 12, 0, 100)
	return [g1, g2, g3]


func solve_venus_valves(valves: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var a: int = clampi(int(roundf(float(valves.get("A", 0)))), 0, 3)
	var b: int = clampi(int(roundf(float(valves.get("B", 3)))), 0, 3)
	var c: int = clampi(int(roundf(float(valves.get("C", 0)))), 0, 3)
	var gauges: Array[int] = compute_venus_valve_gauges(a, b, c)
	for g: int in gauges:
		if g < 48 or g > 52:
			return {
				"ok": false,
				"solved": false,
				"reason": "unbalanced",
				"gauges": gauges,
			}
	var already: bool = bool(puzzles_solved.get("venus_valves", false))
	puzzles_solved["venus_valves"] = true
	set_flag("ch2_valves_balanced", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"gauges": gauges,
	}


func claim_ch2_pressure_unlock() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch2_pressure_unlock_reward_key", "CH2_PRESSURE_UNLOCK"))
	var cards: Array = data.config.get(
		"ch2_pressure_unlock_cards",
		["pressure_bullet", "gale_wall", "compressed_chamber", "high_pressure_tank"]
	) as Array
	var res: Dictionary = claim_reward_once(key, { "cards": cards })
	set_flag("ch2_pressure_unlocked", true)
	return res


## 第三章比邻星 b《永昼》晨昏镜温度计算（0..100%，4 档光学角度 0..3，唯一安全稳态解 L=3, M=2, R=1 -> 32%）
static func compute_proxima_mirror_temp(l_ang: int, m_ang: int, r_ang: int) -> int:
	var dl: int = absi(clampi(l_ang, 0, 3) - 3)
	var dm: int = absi(clampi(m_ang, 0, 3) - 2)
	var dr: int = absi(clampi(r_ang, 0, 3) - 1)
	return clampi(32 + dl * 16 + dm * 18 + dr * 14, 20, 100)


func solve_proxima_mirrors(mirrors: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var l_ang: int = clampi(int(roundf(float(mirrors.get("L", 0)))), 0, 3)
	var m_ang: int = clampi(int(roundf(float(mirrors.get("M", 3)))), 0, 3)
	var r_ang: int = clampi(int(roundf(float(mirrors.get("R", 0)))), 0, 3)
	var temp_val: int = compute_proxima_mirror_temp(l_ang, m_ang, r_ang)
	if not (l_ang == 3 and m_ang == 2 and r_ang == 1):
		return {
			"ok": false,
			"solved": false,
			"reason": "misaligned",
			"temp": temp_val,
		}
	var already: bool = bool(puzzles_solved.get("proxima_mirrors", false))
	puzzles_solved["proxima_mirrors"] = true
	set_flag("ch3_mirrors_aligned", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"temp": temp_val,
	}


func claim_ch3_radiation_unlock() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch3_radiation_unlock_reward_key", "CH3_RADIATION_UNLOCK"))
	var cards: Array = data.config.get(
		"ch3_radiation_unlock_cards",
		["contaminate", "ray", "half_life", "rad_shield"]
	) as Array
	var res: Dictionary = claim_reward_once(key, { "cards": cards })
	set_flag("ch3_radiation_unlocked", true)
	return res


func claim_ch3_phase_battery() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch3_phase_battery_reward_key", "CH3_PHASE_BATTERY"))
	var res: Dictionary = claim_reward_once(key, { "modules": ["phase_battery"] })
	set_flag("ch3_phase_battery_claimed", true)
	return res


## 第四章 Tau Ceti e《碎环》碎环弹道命中堵塞点数（0..3，4 档偏角 1..4，唯一全贯通解 D1=3, D2=2, D3=4 -> 3）
static func compute_tauceti_ballistic_hits(d1: int, d2: int, d3: int) -> int:
	if clampi(d1, 1, 4) != 3:
		return 0
	if clampi(d2, 1, 4) != 2:
		return 1
	if clampi(d3, 1, 4) != 4:
		return 2
	return 3


func solve_tauceti_ballistic(deflectors: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var d1: int = clampi(int(roundf(float(deflectors.get("D1", 1)))), 1, 4)
	var d2: int = clampi(int(roundf(float(deflectors.get("D2", 4)))), 1, 4)
	var d3: int = clampi(int(roundf(float(deflectors.get("D3", 1)))), 1, 4)
	var hits: int = compute_tauceti_ballistic_hits(d1, d2, d3)
	if hits < 3:
		return {
			"ok": false,
			"solved": false,
			"reason": "ricochet",
			"hits": hits,
		}
	var already: bool = bool(puzzles_solved.get("tauceti_ballistic", false))
	puzzles_solved["tauceti_ballistic"] = true
	set_flag("ch4_ballistic_solved", true)
	if is_battle_won("C4-01"):
		set_flag("ch4_drop_corridor_open", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"hits": hits,
	}


func claim_ch4_supply_cache() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch4_supply_cache_reward_key", "CH4_SUPPLY_CACHE"))
	var has_sling: bool = false
	for d: Dictionary in deck_entries:
		if str(d.get("card_id", "")) == "debris_sling":
			has_sling = true
			break
	var payload: Dictionary = { "shards": 40 }
	if not has_sling:
		payload["cards"] = ["debris_sling"]
	var res: Dictionary = claim_reward_once(key, payload)
	set_flag("ch4_s2_supply", true)
	return res


## 第五章蒂加登星 b《灼缘》热交换回路三管温度计算（0..100，唯一稳态解 HF=4, CL=3, BP=2 -> [50, 50, 50]）
static func compute_teegarden_heat_temps(hf: int, cl: int, bp: int) -> Array[int]:
	var dh: int = clampi(hf, 1, 4) - 4
	var dc: int = clampi(cl, 1, 4) - 3
	var db: int = clampi(bp, 1, 4) - 2
	var t1: int = clampi(50 + dh * 10 - dc * 12 + db * 8, 0, 100)
	var t2: int = clampi(50 - dh * 8 + dc * 14 + db * 10, 0, 100)
	var t3: int = clampi(50 + dh * 12 + dc * 8 - db * 14, 0, 100)
	return [t1, t2, t3]


func solve_teegarden_heat_loop(valves: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var hf: int = clampi(int(roundf(float(valves.get("HF", 1)))), 1, 4)
	var cl: int = clampi(int(roundf(float(valves.get("CL", 1)))), 1, 4)
	var bp: int = clampi(int(roundf(float(valves.get("BP", 4)))), 1, 4)
	var temps: Array[int] = compute_teegarden_heat_temps(hf, cl, bp)
	for tv: int in temps:
		if tv < 48 or tv > 52:
			return {
				"ok": false,
				"solved": false,
				"reason": "overheat",
				"temps": temps,
			}
	var already: bool = bool(puzzles_solved.get("teegarden_heat", false))
	puzzles_solved["teegarden_heat"] = true
	set_flag("ch5_heat_loop_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"temps": temps,
	}


func claim_ch5_cooling_room_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch5_cooling_room_reward_key", "CH5_COOLING_ROOM"))
	var res: Dictionary = claim_reward_once(key, {
		"cards": ["solar_mirror"],
		"shards": 40,
	})
	set_flag("ch5_s2_cooling_claimed", true)
	return res


## 第六章 TRAPPIST-1e《磁暴》三线圈同相耦合解算（唯一稳态解 X=3, Y=4, Z=2 -> C=100%, G=4 kA, S=95%）
static func compute_trappist_antenna_metrics(x: int, y: int, z: int) -> Dictionary:
	var cx: int = clampi(x, 1, 4)
	var cy: int = clampi(y, 1, 4)
	var cz: int = clampi(z, 1, 4)
	var coherence: int = clampi(100 - 15 * absi(cx + cy - 7) - 10 * absi(cz - 2), 0, 100)
	var gic_ka: int = 2 * cx - cy + cz
	var suppression: int = clampi(40 + 15 * (cy - cx) + 20 * cz, 0, 100)
	var aligned: bool = (coherence == 100 and gic_ka == 4 and suppression >= 90)
	return {
		"coherence": coherence,
		"gic_ka": gic_ka,
		"suppression": suppression,
		"aligned": aligned,
	}


func solve_trappist_antenna(coils: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var cx: int = clampi(int(roundf(float(coils.get("X", 1)))), 1, 4)
	var cy: int = clampi(int(roundf(float(coils.get("Y", 1)))), 1, 4)
	var cz: int = clampi(int(roundf(float(coils.get("Z", 4)))), 1, 4)
	var m: Dictionary = compute_trappist_antenna_metrics(cx, cy, cz)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "fuse_blown",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("trappist_antenna", false))
	puzzles_solved["trappist_antenna"] = true
	set_flag("ch6_antenna_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


func claim_ch6_capacitor_room_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch6_capacitor_room_reward_key", "CH6_CAPACITOR_ROOM"))
	var res: Dictionary = claim_reward_once(key, {
		"cards": ["entropy_capacitor"],
		"shards": 40,
	})
	set_flag("ch6_s2_capacitor_claimed", true)
	return res


func claim_ch6_resonance_capacitor() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch6_resonance_capacitor_reward_key", "CH6_RESONANCE_CAPACITOR"))
	var res: Dictionary = claim_reward_once(key, { "modules": ["resonance_capacitor"] })
	set_flag("ch6_resonance_capacitor_claimed", true)
	return res


## 第七章 LHS 1140 b《高重》三组配重静平衡解算（主缆配重 A / 副缆阻尼 B / 底锚拉索 C，各 1–4 块）
## 主缆静载 T1 = 3A + 2B + C（目标 19）；偏矩 T2 = A − 2B + C（目标 3）；刹车阻尼 B3 = 2B + 2C − A（目标 6）。
## 系数矩阵行列式 det = −24 ≠ 0，64 种组合中仅一组同时满足三项。
const LHS_T1_TARGET: int = 19
const LHS_T2_TARGET: int = 3
const LHS_B3_TARGET: int = 6


static func compute_lhs_counterweight_metrics(a: int, b: int, c: int) -> Dictionary:
	var ca: int = clampi(a, 1, 4)
	var cb: int = clampi(b, 1, 4)
	var cc: int = clampi(c, 1, 4)
	var t1: int = 3 * ca + 2 * cb + cc
	var t2: int = ca - 2 * cb + cc
	var b3: int = 2 * cb + 2 * cc - ca
	return {
		"static_load": t1,
		"moment": t2,
		"brake": b3,
		"balanced": (t1 == LHS_T1_TARGET and t2 == LHS_T2_TARGET and b3 == LHS_B3_TARGET),
	}


func solve_lhs_counterweight(weights: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var ca: int = clampi(int(roundf(float(weights.get("A", 1)))), 1, 4)
	var cb: int = clampi(int(roundf(float(weights.get("B", 4)))), 1, 4)
	var cc: int = clampi(int(roundf(float(weights.get("C", 1)))), 1, 4)
	var m: Dictionary = compute_lhs_counterweight_metrics(ca, cb, cc)
	if not bool(m.get("balanced", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "cable_overload",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("lhs_counterweight", false))
	puzzles_solved["lhs_counterweight"] = true
	set_flag("ch7_counterweight_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


## L-1 晶振握手总线：417 右臂只读扇区本地解封（发放深重力井 + 光铸点，幂等）
func claim_ch7_core_bus_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch7_core_bus_reward_key", "CH7_CORE_BUS"))
	var res: Dictionary = claim_reward_once(key, {
		"cards": ["deep_well"],
		"shards": 40,
	})
	set_flag("ch7_core_bus_claimed", true)
	return res


## 第八章 TOI-700 d《长夜》三段涡轮叶片攻角解算（迎风导流翼 W1 / 涡轮增压翼 W2 / 尾流稳压翼 W3，各 1–4 档）
## 入流风压 P = 2W1 + W2 - W3（目标 5）；涡轮转速 R = W1 + 2W2 + W3（目标 13）；冰载抖振 V = W1 - W2 + 2W3（目标 4）。
## 系数矩阵行列式 det = 12 ≠ 0，64 种组合中仅唯一一组同时满足三项。
const TOI_P_TARGET: int = 5
const TOI_R_TARGET: int = 13
const TOI_V_TARGET: int = 4


static func compute_toi700_blade_metrics(w1: int, w2: int, w3: int) -> Dictionary:
	var c1: int = clampi(w1, 1, 4)
	var c2: int = clampi(w2, 1, 4)
	var c3: int = clampi(w3, 1, 4)
	var p_val: int = 2 * c1 + c2 - c3
	var r_val: int = c1 + 2 * c2 + c3
	var v_val: int = c1 - c2 + 2 * c3
	return {
		"pressure": p_val,
		"rpm": r_val,
		"vibration": v_val,
		"aligned": (p_val == TOI_P_TARGET and r_val == TOI_R_TARGET and v_val == TOI_V_TARGET),
	}


func solve_toi700_wind_blades(blades: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var c1: int = clampi(int(roundf(float(blades.get("W1", 4)))), 1, 4)
	var c2: int = clampi(int(roundf(float(blades.get("W2", 1)))), 1, 4)
	var c3: int = clampi(int(roundf(float(blades.get("W3", 1)))), 1, 4)
	var m: Dictionary = compute_toi700_blade_metrics(c1, c2, c3)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "blade_flutter",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("toi700_wind_blades", false))
	puzzles_solved["toi700_wind_blades"] = true
	set_flag("ch8_blades_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


## 风塔冷存导航主柜：重启供电后核查 13 槽位残表（发放 40 光铸点，幂等）
func claim_ch8_nav_cabinet_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch8_nav_cabinet_reward_key", "CH8_NAV_CABINET"))
	var res: Dictionary = claim_reward_once(key, { "shards": 40 })
	set_flag("ch8_s2_nav_cabinet", true)
	return res


## 第九章 K2-18b《深蓝》三培养槽配比耦合解算（V1 甲烷古菌主槽 / V2 碳酸盐缓冲槽 / V3 硫化物光养槽，各 1-4 档）
## 生物量平衡 B1 = 2V1 + V2 + V3（目标 12）；氧化还原比 B2 = V1 + V2 + 2V3（目标 11）；渗透压盐度 B3 = 4 + V1 - 2V2 + V3（目标 9）。
## 系数矩阵行列式 det = -12 != 0，64 种组合中仅唯一一组同时满足三项。
const K218_B1_TARGET: int = 12
const K218_B2_TARGET: int = 11
const K218_B3_TARGET: int = 9


static func compute_k218b_biovat_metrics(v1: int, v2: int, v3: int) -> Dictionary:
	var c1: int = clampi(v1, 1, 4)
	var c2: int = clampi(v2, 1, 4)
	var c3: int = clampi(v3, 1, 4)
	var b1: int = 2 * c1 + c2 + c3
	var b2: int = c1 + c2 + 2 * c3
	var b3: int = 4 + c1 - 2 * c2 + c3
	return {
		"biomass": b1,
		"redox": b2,
		"osmotic": b3,
		"aligned": (b1 == K218_B1_TARGET and b2 == K218_B2_TARGET and b3 == K218_B3_TARGET),
	}


func solve_k218b_biovats(vats: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var c1: int = clampi(int(roundf(float(vats.get("V1", 1)))), 1, 4)
	var c2: int = clampi(int(roundf(float(vats.get("V2", 3)))), 1, 4)
	var c3: int = clampi(int(roundf(float(vats.get("V3", 1)))), 1, 4)
	var m: Dictionary = compute_k218b_biovat_metrics(c1, c2, c3)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "vat_turbid",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("k218b_biovats", false))
	puzzles_solved["k218b_biovats"] = true
	set_flag("ch9_biovats_solved", true)
	var unlock_res: Dictionary = claim_ch9_biochemical_unlock()
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
		"unlock_reward": unlock_res,
	}


## 第九章三培养槽配平后正式解封第七元素「生化」（键 7），并赠予 4 张生化核心牌（幂等）
func claim_ch9_biochemical_unlock() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch9_biochemical_unlock_reward_key", "CH9_BIOCHEMICAL_UNLOCK"))
	var cards: Array = data.config.get(
		"ch9_biochemical_unlock_cards",
		["bite", "corrode", "blight", "spore_burst"]
	) as Array
	var res: Dictionary = claim_reward_once(key, { "cards": cards })
	set_flag("ch9_biochemical_unlocked", true)
	return res


## 第九章旧队分裂通讯终端：7 破译分裂记录（发放 40 光铸点，幂等）
func claim_ch9_split_comms_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch9_split_comms_reward_key", "CH9_SPLIT_COMMS"))
	var res: Dictionary = claim_reward_once(key, { "shards": 40 })
	set_flag("ch9_s2_split_comms", true)
	return res


## 第九章章末发放永久模块「生物反应堆」（EP 上限 6->7，幂等，跨存档继承）
func claim_ch9_bio_reactor() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch9_bio_reactor_reward_key", "CH9_BIO_REACTOR"))
	var res: Dictionary = claim_reward_once(key, { "modules": ["bio_reactor"] })
	set_flag("ch9_bio_reactor_claimed", true)
	return res


## 第十章 Kepler-186f《寒岸》热泉四阀回路耦合解算（H 地热进水阀 / C 冰海冷补阀 / R 主回流阀 / E 蒸汽排压阀，各 1-4 档）
## 回路压力 P = H + C + E（目标 6）；核芯温差 T = H - C + R（目标 6）；
## 热泉通量 F = 2H + R - E（目标 8）；露点防冻 D = 4 + C + 2R - 2E（目标 9）。
## 系数矩阵满秩，256 种组合中仅唯一一组同时满足四项。
const K186_P_TARGET: int = 6
const K186_T_TARGET: int = 6
const K186_F_TARGET: int = 8
const K186_D_TARGET: int = 9


static func compute_k186_thermal_metrics(h: int, c: int, r: int, e: int) -> Dictionary:
	var ch: int = clampi(h, 1, 4)
	var cc: int = clampi(c, 1, 4)
	var cr: int = clampi(r, 1, 4)
	var ce: int = clampi(e, 1, 4)
	var pv: int = ch + cc + ce
	var tv: int = ch - cc + cr
	var fv: int = 2 * ch + cr - ce
	var dv: int = 4 + cc + 2 * cr - 2 * ce
	return {
		"pressure": pv,
		"temp_diff": tv,
		"flux": fv,
		"dew_point": dv,
		"aligned": (pv == K186_P_TARGET and tv == K186_T_TARGET and fv == K186_F_TARGET and dv == K186_D_TARGET),
	}


func solve_k186_thermal_loop(valves: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var ch: int = clampi(int(roundf(float(valves.get("H", 1)))), 1, 4)
	var cc: int = clampi(int(roundf(float(valves.get("C", 4)))), 1, 4)
	var cr: int = clampi(int(roundf(float(valves.get("R", 1)))), 1, 4)
	var ce: int = clampi(int(roundf(float(valves.get("E", 4)))), 1, 4)
	var m: Dictionary = compute_k186_thermal_metrics(ch, cc, cr, ce)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "steam_blowout",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("k186_thermal_loop", false))
	puzzles_solved["k186_thermal_loop"] = true
	set_flag("ch10_thermal_loop_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


## 第十章冷备份铁柜终端：7 与林砚核验第十三颗文件头哈希（发放 45 光铸点，幂等）
func claim_ch10_hash_cabinet_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch10_hash_cabinet_reward_key", "CH10_HASH_CABINET"))
	var res: Dictionary = claim_reward_once(key, { "shards": 45 })
	set_flag("ch10_s2_hash_log", true)
	return res


## 第十一章 Kepler-442b《长庚》引力透镜三环调焦耦合解算（内配重环 R1 / 中折射环 R2 / 外准直环 R3，各 1-4 档）
## 焦距汇聚 F = R1 + 2*R2 + R3（目标 9）；潮汐切变 A = 2*R1 - R2 + R3（目标 9）；
## 谐波锁相 S = 4 - R1 + R2 + 2*R3（目标 10）。
## 系数矩阵满秩（det = -12），64 种组合中仅唯一一组同时满足三项。
const K442_F_TARGET: int = 9
const K442_A_TARGET: int = 9
const K442_S_TARGET: int = 10


static func compute_k442_lens_metrics(r1: int, r2: int, r3: int) -> Dictionary:
	var c1: int = clampi(r1, 1, 4)
	var c2: int = clampi(r2, 1, 4)
	var c3: int = clampi(r3, 1, 4)
	var fv: int = c1 + 2 * c2 + c3
	var av: int = 2 * c1 - c2 + c3
	var sv: int = 4 - c1 + c2 + 2 * c3
	return {
		"focus": fv,
		"shear": av,
		"harmonic": sv,
		"aligned": (fv == K442_F_TARGET and av == K442_A_TARGET and sv == K442_S_TARGET),
	}


func solve_k442_grav_lens(rings: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var c1: int = clampi(int(roundf(float(rings.get("R1", 4)))), 1, 4)
	var c2: int = clampi(int(roundf(float(rings.get("R2", 2)))), 1, 4)
	var c3: int = clampi(int(roundf(float(rings.get("R3", 1)))), 1, 4)
	var m: Dictionary = compute_k442_lens_metrics(c1, c2, c3)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "lens_defocus",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("k442_grav_lens", false))
	puzzles_solved["k442_grav_lens"] = true
	set_flag("ch11_lens_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


## 第十一章初航队全员体检与合影台：苗岚核对 12 人全员抵达记录（发放 45 光铸点，幂等）
func claim_ch11_photo_log_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch11_photo_log_reward_key", "CH11_PHOTO_LOG"))
	var res: Dictionary = claim_reward_once(key, { "shards": 45 })
	set_flag("ch11_s2_photo_log", true)
	return res


## 第十二章 Kepler-452b《古表》相位井四通道谐波解析（引力锚 A / 热寂滤波 B / 磁相位 C / 生化基线 D，各 1-4 档）
## 井口相位和 M1 = A + B + D（目标 9）；七系谱线差 M2 = B - C + D（目标 6）；
## 相位锚定矩 M3 = 2*A + C + D（目标 8）；逆熵残差 M4 = 4 + A + B - 2*C - D（目标 5）。
## 系数矩阵满秩，256 种组合中仅唯一一组同时满足四项；存在三绿反冲伪解 (1,4,2,4) 仅 M4=1!=5。
const K452_M1_TARGET: int = 9
const K452_M2_TARGET: int = 6
const K452_M3_TARGET: int = 8
const K452_M4_TARGET: int = 5


static func compute_k452_well_metrics(a: int, b: int, c: int, d: int) -> Dictionary:
	var ca: int = clampi(a, 1, 4)
	var cb: int = clampi(b, 1, 4)
	var cc: int = clampi(c, 1, 4)
	var cd: int = clampi(d, 1, 4)
	var m1: int = ca + cb + cd
	var m2: int = cb - cc + cd
	var m3: int = 2 * ca + cc + cd
	var m4: int = 4 + ca + cb - 2 * cc - cd
	return {
		"phase_sum": m1,
		"spectrum_diff": m2,
		"anchor_moment": m3,
		"negentropy_residual": m4,
		"aligned": (m1 == K452_M1_TARGET and m2 == K452_M2_TARGET and m3 == K452_M3_TARGET and m4 == K452_M4_TARGET),
	}


func solve_k452_phase_well(channels: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var ca: int = clampi(int(roundf(float(channels.get("A", 4)))), 1, 4)
	var cb: int = clampi(int(roundf(float(channels.get("B", 1)))), 1, 4)
	var cc: int = clampi(int(roundf(float(channels.get("C", 4)))), 1, 4)
	var cd: int = clampi(int(roundf(float(channels.get("D", 1)))), 1, 4)
	var m: Dictionary = compute_k452_well_metrics(ca, cb, cc, cd)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "well_harmonic_mismatch",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("k452_phase_well", false))
	puzzles_solved["k452_phase_well"] = true
	set_flag("ch12_well_solved", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


## 第十二章井心四百年换体账本核验奖励（发放 50 光铸点，幂等）
func claim_ch12_ledger_reward() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch12_ledger_reward_key", "CH12_LEDGER"))
	var res: Dictionary = claim_reward_once(key, { "shards": 50 })
	set_flag("ch12_s2_ledger_done", true)
	return res


## 第十二章 S4 永久模块：相位沉井（EP 上限 7 -> 8，含 entropy_expander 最高 9，幂等）
func claim_ch12_phase_sink() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch12_phase_sink_reward_key", "CH12_PHASE_SINK"))
	var res: Dictionary = claim_reward_once(key, { "modules": ["phase_sink"] })
	if not modules.has("phase_sink"):
		modules.append("phase_sink")
	set_flag("ch12_phase_sink_claimed", true)
	return res


## 第十三章地球《逆潮》接收层三节点释放（天幕遮光 DOME / 名单收割 LIST / 太阳光通 SUN，各 1-4 档）
## 穹顶谐振 R1 = DOME + LIST + SUN（目标 9）；光通反演 R2 = 2*SUN - DOME + LIST（目标 9）；
## 收割链路差 R3 = 4 + DOME - 2*LIST + SUN（目标 4）。
## 系数矩阵满秩，64 态中仅唯一解同时满足三项；双绿截光诱饵伪解 (3,3,3) 与 (4,3,2) 均使 R2 失配。
const E13_R1_TARGET: int = 9
const E13_R2_TARGET: int = 9
const E13_R3_TARGET: int = 4


static func compute_earth_receiver_metrics(dome: int, list_v: int, sun: int) -> Dictionary:
	var cd: int = clampi(dome, 1, 4)
	var cl: int = clampi(list_v, 1, 4)
	var cs: int = clampi(sun, 1, 4)
	var r1: int = cd + cl + cs
	var r2: int = 2 * cs - cd + cl
	var r3: int = 4 + cd - 2 * cl + cs
	return {
		"dome_resonance": r1,
		"flux_inversion": r2,
		"harvest_delta": r3,
		"aligned": (r1 == E13_R1_TARGET and r2 == E13_R2_TARGET and r3 == E13_R3_TARGET),
	}


func solve_earth_receiver_nodes(nodes: Dictionary) -> Dictionary:
	ensure_data_loaded()
	var cd: int = clampi(int(roundf(float(nodes.get("DOME", 4)))), 1, 4)
	var cl: int = clampi(int(roundf(float(nodes.get("LIST", 1)))), 1, 4)
	var cs: int = clampi(int(roundf(float(nodes.get("SUN", 1)))), 1, 4)
	var m: Dictionary = compute_earth_receiver_metrics(cd, cl, cs)
	if not bool(m.get("aligned", false)):
		return {
			"ok": false,
			"solved": false,
			"reason": "receiver_flux_mismatch",
			"metrics": m,
		}
	var already: bool = bool(puzzles_solved.get("earth_receiver_nodes", false))
	puzzles_solved["earth_receiver_nodes"] = true
	set_flag("ch13_receiver_solved", true)
	set_flag("receiver_off", true)
	return {
		"ok": true,
		"solved": true,
		"already_solved": already,
		"metrics": m,
	}


## 第十三章接收层冷库第 13 颗完整坐标抢救奖励（发放 60 光铸点，幂等）
func claim_ch13_receiver_coord() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch13_receiver_coord_reward_key", "CH13_RECEIVER_COORD"))
	var res: Dictionary = claim_reward_once(key, { "shards": 60 })
	set_flag("ch13_coord_recovered", true)
	return res


func claim_ch14_coast_support() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch14_coast_support_reward_key", "CH14_COAST_SUPPORT"))
	var cards_arr: Array = data.config.get("ch14_coast_support_cards", ["all_hands", "homecoming"]) as Array
	var res: Dictionary = claim_reward_once(key, { "cards": cards_arr })
	set_flag("ch14_bridge_open", true)
	return res


func claim_ch14_nest_card() -> Dictionary:
	ensure_data_loaded()
	if data == null:
		return { "ok": false, "claimed": false, "reason": "no_data" }
	var key: String = str(data.config.get("ch14_nest_card_reward_key", "CH14_NEST_CARD"))
	var res: Dictionary = claim_reward_once(key, { "cards": ["nest"] })
	set_flag("ch14_keeper_accepted", true)
	return res


func is_all_names_complete() -> bool:
	ensure_data_loaded()
	var total_clues: int = data.clue_order.size() if data != null else 12
	var found_all_clues: bool = (clues_found.size() >= total_clues)
	var opt_battles: Array[String] = ["O01", "O02", "K12-O1", "E13-O1"]
	var opt_all_won: bool = true
	for ob: String in opt_battles:
		if not is_battle_won(ob):
			opt_all_won = false
			break
	return found_all_clues and opt_all_won


func is_battle_won(battle_id: String) -> bool:
	return bool(battles_won.get(battle_id, false))


func record_battle_result(battle_id: String, outcome: String) -> Dictionary:
	ensure_data_loaded()
	if data == null or not data.battles.has(battle_id):
		return { "ok": false, "reason": "unknown_battle" }
	var bdef: Dictionary = data.get_battle(battle_id)
	pending_battle = ""
	if outcome != "victory":
		battle_recorded.emit(battle_id, outcome)
		return {
			"ok": true,
			"battle_id": battle_id,
			"outcome": outcome,
			"reward": { "ok": true, "claimed": false, "reason": "defeat" },
		}

	battles_won[battle_id] = true
	var win_flag: String = str(bdef.get("win_flag", ""))
	if win_flag != "":
		set_flag(win_flag, true)
	var rkey: String = str(bdef.get("reward_key", battle_id))
	var reward_res: Dictionary = claim_reward_once(rkey, {
		"cards": bdef.get("reward_cards", []) as Array,
		"modules": bdef.get("reward_modules", []) as Array,
		"clues": bdef.get("reward_clues", []) as Array,
		"shards": int(roundf(float(bdef.get("reward_shards", 0)))),
		"skill_points": int(roundf(float(bdef.get("reward_skill_points", 0)))),
		"supplies": bdef.get("reward_supplies", {}) as Dictionary,
	})
	battle_recorded.emit(battle_id, "victory")
	return {
		"ok": true,
		"battle_id": battle_id,
		"outcome": "victory",
		"reward": reward_res,
	}


func has_seen_hint(hint_id: String) -> bool:
	return seen_hints.has(hint_id)


func mark_hint_seen(hint_id: String) -> void:
	if hint_id != "" and not seen_hints.has(hint_id):
		seen_hints.append(hint_id)


# ---------------------------------------------------------------------------
# v3.0 Tactical Retreat Entropic Weakness, Recovery Potions & Pre-Battle Stims
# ---------------------------------------------------------------------------

func get_weakness_max_hp_penalty_pct() -> int:
	return mini(50, clampi(weakness_stacks, 0, 3) * 20)


func get_effective_battle_hp_params(base_max_hp: int = 6500) -> Dictionary:
	var penalty_pct: int = get_weakness_max_hp_penalty_pct()
	var eff_max_hp: int = maxi(1000, int(floor(float(base_max_hp * (100 - penalty_pct)) / 100.0)))
	var clamped_ratio: int = clampi(current_hp_ratio_permille, 200, 1000)
	var eff_start_hp: int = clampi(int(floor(float(eff_max_hp * clamped_ratio) / 1000.0)), 500, eff_max_hp)
	return {
		"player_max_hp": eff_max_hp,
		"player_hp": eff_start_hp,
		"weakness_stacks": weakness_stacks,
		"max_hp_penalty_pct": penalty_pct,
		"current_hp_ratio_permille": clamped_ratio,
	}


func apply_tactical_retreat_penalty() -> Dictionary:
	weakness_stacks = mini(3, weakness_stacks + 1)
	current_hp_ratio_permille = maxi(400, current_hp_ratio_permille - 200)
	total_retreats += 1
	pending_battle = ""
	set_busy(false)
	weakness_changed.emit(weakness_stacks, current_hp_ratio_permille)
	var pen_pct: int = get_weakness_max_hp_penalty_pct()
	return {
		"ok": true,
		"weakness_stacks": weakness_stacks,
		"max_hp_penalty_pct": pen_pct,
		"current_hp_ratio_permille": current_hp_ratio_permille,
		"total_retreats": total_retreats,
		"message": "紧急撤退成功：遭受 1 层【熵蚀虚弱】（出战生命上限 -%d%%），可前往星际商人购买【逆熵活性修复剂】解除。" % pen_pct,
	}


func add_consumable(item_id: String, qty: int = 1) -> void:
	if item_id == "" or qty <= 0:
		return
	consumable_inventory[item_id] = int(consumable_inventory.get(item_id, 0)) + qty
	consumables_changed.emit()


func get_consumable_qty(item_id: String) -> int:
	return maxi(0, int(consumable_inventory.get(item_id, 0)))


func buy_medical_supply(item_id: String, gd: GameData = null, planet_id: String = "") -> Dictionary:
	var wallet: Dictionary = get_v2_wallet()
	var res: Dictionary = EconomyEngine.execute_medical_purchase(gd, item_id, wallet, consumable_inventory, 0, planet_id)
	if not bool(res.get("ok", false)):
		return res
	apply_v2_wallet(wallet)
	consumables_changed.emit()
	return res


func use_consumable(item_id: String) -> Dictionary:
	var owned: int = get_consumable_qty(item_id)
	if owned <= 0:
		return { "ok": false, "reason": "not_owned" }
	var item: Dictionary = EconomyEngine.get_medical_supply_item(item_id)
	if item.is_empty():
		return { "ok": false, "reason": "unknown_consumable" }
	var eff: Dictionary = item.get("effect", {}) as Dictionary
	var kind: String = str(item.get("kind", ""))
	if kind == "consumable_medical":
		if weakness_stacks <= 0 and current_hp_ratio_permille >= 1000:
			return { "ok": false, "reason": "already_healthy" }
		var cure_w: int = int(roundf(float(eff.get("cure_weakness", 0))))
		var rest_hp: int = int(roundf(float(eff.get("restore_hp_permille", 0))))
		weakness_stacks = maxi(0, weakness_stacks - cure_w)
		current_hp_ratio_permille = mini(1000, current_hp_ratio_permille + rest_hp)
		consumable_inventory[item_id] = maxi(0, owned - 1)
		weakness_changed.emit(weakness_stacks, current_hp_ratio_permille)
		consumables_changed.emit()
		return {
			"ok": true,
			"item_id": item_id,
			"weakness_stacks": weakness_stacks,
			"current_hp_ratio_permille": current_hp_ratio_permille,
			"remaining_qty": int(consumable_inventory[item_id]),
		}
	elif kind == "consumable_stimulant":
		var add_ep: int = int(roundf(float(eff.get("battle_stored_ep", 0))))
		var add_sh: int = int(roundf(float(eff.get("battle_starting_shield", 0))))
		active_prebattle_stimulants["stored_ep"] = mini(6, int(active_prebattle_stimulants.get("stored_ep", 0)) + add_ep)
		active_prebattle_stimulants["starting_shield"] = mini(3600, int(active_prebattle_stimulants.get("starting_shield", 0)) + add_sh)
		var items_arr: Array = active_prebattle_stimulants.get("items", []) as Array
		items_arr.append(item_id)
		active_prebattle_stimulants["items"] = items_arr
		consumable_inventory[item_id] = maxi(0, owned - 1)
		consumables_changed.emit()
		return {
			"ok": true,
			"item_id": item_id,
			"active_prebattle_stimulants": active_prebattle_stimulants.duplicate(true),
			"remaining_qty": int(consumable_inventory[item_id]),
		}
	return { "ok": false, "reason": "unsupported_consumable_kind" }


func consume_prebattle_stimulants() -> Dictionary:
	var out: Dictionary = active_prebattle_stimulants.duplicate(true)
	active_prebattle_stimulants = { "stored_ep": 0, "starting_shield": 0, "items": [] }
	return out


# ---------------------------------------------------------------------------
# v3.0 14 Boss-Dropped Right-Arm Prosthetic Tactical Cores (3 Equippable Slots)
# ---------------------------------------------------------------------------

func get_unlocked_prosthetic_cores() -> Array[String]:
	return unlocked_prosthetic_cores.duplicate()


func get_equipped_prosthetic_cores() -> Array[String]:
	return equipped_prosthetic_cores.duplicate()


func is_prosthetic_core_unlocked(core_id: String) -> bool:
	return unlocked_prosthetic_cores.has(core_id)


func is_prosthetic_core_equipped(core_id: String) -> bool:
	return equipped_prosthetic_cores.has(core_id)


func unlock_prosthetic_core(core_id: String, auto_equip: bool = true) -> Dictionary:
	if not ProstheticArmSystem.is_valid_core_id(core_id):
		return { "ok": false, "reason": "unknown_core" }
	var newly_unlocked: bool = false
	if not unlocked_prosthetic_cores.has(core_id):
		unlocked_prosthetic_cores.append(core_id)
		newly_unlocked = true
	var auto_equipped: bool = false
	if auto_equip and not equipped_prosthetic_cores.has(core_id) and equipped_prosthetic_cores.size() < ProstheticArmSystem.MAX_EQUIPPED_CORES:
		equipped_prosthetic_cores.append(core_id)
		auto_equipped = true
	if newly_unlocked or auto_equipped:
		prosthetic_cores_changed.emit()
	return {
		"ok": true,
		"core_id": core_id,
		"core_def": ProstheticArmSystem.get_core_def(core_id),
		"newly_unlocked": newly_unlocked,
		"auto_equipped": auto_equipped,
		"equipped_count": equipped_prosthetic_cores.size(),
	}


func unlock_prosthetic_core_for_chapter(chapter_num: int, auto_equip: bool = true) -> Dictionary:
	var cid: String = ProstheticArmSystem.get_core_id_for_chapter(chapter_num)
	if cid == "":
		return { "ok": false, "reason": "invalid_chapter" }
	return unlock_prosthetic_core(cid, auto_equip)


func equip_prosthetic_core(core_id: String) -> Dictionary:
	if not ProstheticArmSystem.is_valid_core_id(core_id):
		return { "ok": false, "reason": "unknown_core" }
	if not unlocked_prosthetic_cores.has(core_id):
		return { "ok": false, "reason": "not_unlocked" }
	if equipped_prosthetic_cores.has(core_id):
		return { "ok": true, "already_equipped": true, "equipped": equipped_prosthetic_cores.duplicate() }
	if equipped_prosthetic_cores.size() >= ProstheticArmSystem.MAX_EQUIPPED_CORES:
		return { "ok": false, "reason": "slots_full", "max_slots": ProstheticArmSystem.MAX_EQUIPPED_CORES }
	equipped_prosthetic_cores.append(core_id)
	prosthetic_cores_changed.emit()
	return { "ok": true, "equipped": equipped_prosthetic_cores.duplicate() }


func unequip_prosthetic_core(core_id: String) -> Dictionary:
	if not equipped_prosthetic_cores.has(core_id):
		return { "ok": false, "reason": "not_equipped" }
	equipped_prosthetic_cores.erase(core_id)
	prosthetic_cores_changed.emit()
	return { "ok": true, "equipped": equipped_prosthetic_cores.duplicate() }


func toggle_prosthetic_core(core_id: String) -> Dictionary:
	if equipped_prosthetic_cores.has(core_id):
		return unequip_prosthetic_core(core_id)
	return equip_prosthetic_core(core_id)


func set_equipped_prosthetic_cores(core_ids: Array) -> Dictionary:
	var next_eq: Array[String] = []
	for cv: Variant in core_ids:
		var cid: String = str(cv)
		if ProstheticArmSystem.is_valid_core_id(cid) and unlocked_prosthetic_cores.has(cid) and not next_eq.has(cid):
			next_eq.append(cid)
			if next_eq.size() >= ProstheticArmSystem.MAX_EQUIPPED_CORES:
				break
	equipped_prosthetic_cores = next_eq
	prosthetic_cores_changed.emit()
	return { "ok": true, "equipped": equipped_prosthetic_cores.duplicate() }


func infer_current_chapter_num() -> int:
	var visited: Array[String] = get_visited_planet_ids()
	var planet_to_ch: Dictionary = {
		"mars": 1, "venus": 2, "proxima_b": 3, "tau_ceti_e": 4,
		"teegarden_b": 5, "trappist_1e": 6, "lhs_1140_b": 7, "toi_700_d": 8,
		"k2_18b": 9, "kepler_186f": 10, "kepler_442b": 11, "kepler_452b": 12,
		"guichao": 14,
	}
	var best_ch: int = 0
	for p: String in visited:
		best_ch = maxi(best_ch, int(planet_to_ch.get(p, 0)))
	if is_flag_true("ch13_earth_started") or is_flag_true("ch13_earth_complete") or is_flag_true("ch12_kepler452_complete"):
		best_ch = maxi(best_ch, 13)
	if is_flag_true("ch14_homecoming_started") or is_flag_true("homecoming_unlocked"):
		best_ch = maxi(best_ch, 14)
	var dir: ChapterCampaignDirector = get_campaign_director()
	if dir != null:
		for ch_i: int in range(1, 15):
			if dir.is_stage_b_cleared(ch_i):
				best_ch = maxi(best_ch, ch_i + 1)
	return best_ch


func backfill_prosthetic_cores_for_progress(current_chapter_override: int = -1) -> Array[String]:
	var cur_ch: int = current_chapter_override if current_chapter_override >= 0 else infer_current_chapter_num()
	var added: Array[String] = []
	var dir: ChapterCampaignDirector = get_campaign_director()
	for ch_i: int in range(1, 15):
		var should_unlock: bool = (ch_i < cur_ch) or (dir != null and dir.is_stage_b_cleared(ch_i))
		if not should_unlock:
			continue
		var cid: String = ProstheticArmSystem.get_core_id_for_chapter(ch_i)
		if cid != "" and not unlocked_prosthetic_cores.has(cid):
			var ures: Dictionary = unlock_prosthetic_core(cid, true)
			if bool(ures.get("newly_unlocked", false)):
				added.append(cid)
	return added


func to_save_dict() -> Dictionary:
	var deck_out: Array = []
	for entry: Dictionary in deck_entries:
		var muts: Array = []
		for mv: Variant in (entry.get("mutations", []) as Array):
			muts.append(str(mv))
		deck_out.append({
			"card_id": str(entry.get("card_id", "")),
			"mutations": muts,
		})
	return {
		"version": SAVE_VERSION,
		"started": started,
		"prologue_complete": prologue_complete,
		"hero_name": hero_name,
		"guide_name": guide_name,
		"current_area": current_area,
		"spawn_id": spawn_id,
		"player_pos": [player_pos.x, player_pos.y],
		"core_id": core_id,
		"modules": modules.duplicate(),
		"deck_entries": deck_out,
		"card_collection": card_collection.duplicate(true),
		"deck_presets": deck_presets.duplicate(true),
		"active_preset_index": active_preset_index,
		"ep_milestones_claimed": ep_milestones_claimed.duplicate(),
		"last_ceremony_ep_max": last_ceremony_ep_max,
		"entropy_dust": entropy_dust,
		"singularity_cores": singularity_cores,
		"planet_materials": planet_materials.duplicate(true),
		"merchant_bought": merchant_bought.duplicate(true),
		"commissions_done": commissions_done.duplicate(),
		"sealed_veins_harvested": sealed_veins_harvested.duplicate(),
		"sector_alerts": sector_alerts.duplicate(true),
		"shards": shards,
		"skill_points": skill_points,
		"skills": skills.duplicate(),
		"resources": resources.duplicate(true),
		"crafted_once": crafted_once.duplicate(),
		"supplies": {
			"oxygen": int(supplies.get("oxygen", 0)),
			"fuel": int(supplies.get("fuel", 0)),
			"biomaterial": int(supplies.get("biomaterial", 0)),
		},
		"clues_found": clues_found.duplicate(),
		"clues_recovered": clues_recovered.duplicate(),
		"synth_done": synth_done.duplicate(),
		"battles_won": battles_won.duplicate(true),
		"rewards_claimed": rewards_claimed.duplicate(true),
		"shop_bought": shop_bought.duplicate(),
		"event_anchors": event_anchors.duplicate(true),
		"event_done": event_done.duplicate(),
		"puzzles_solved": puzzles_solved.duplicate(true),
		"seven_recovery_used": seven_recovery_used,
		"flags": flags.duplicate(true),
		"seen_hints": seen_hints.duplicate(),
		"pending_battle": pending_battle,
		"variation_seed": variation_seed,
		"playtime_seconds": playtime_seconds,
		"weakness_stacks": weakness_stacks,
		"current_hp_ratio_permille": current_hp_ratio_permille,
		"total_retreats": total_retreats,
		"consumable_inventory": consumable_inventory.duplicate(true),
		"active_prebattle_stimulants": active_prebattle_stimulants.duplicate(true),
		"unlocked_prosthetic_cores": unlocked_prosthetic_cores.duplicate(),
		"equipped_prosthetic_cores": equipped_prosthetic_cores.duplicate(),
		"slot_label": last_saved_slot_label,
		"saved_at": last_saved_timestamp,
		"campaign_director": get_campaign_director().to_dict(),
		"expedition_events": get_expedition_event_engine().to_dict(),
		"wild_spawner": get_wild_spawner().to_dict(),
	}


func apply_save_dict(raw: Dictionary) -> bool:
	ensure_data_loaded()
	if not raw.has("version"):
		return false
	var ver: int = int(roundf(float(raw.get("version", 0))))
	if ver <= 0 or ver > SAVE_VERSION:
		return false
	var cfg: Dictionary = data.config if data != null else {}

	started = bool(raw.get("started", true))
	prologue_complete = bool(raw.get("prologue_complete", false))
	hero_name = str(raw.get("hero_name", cfg.get("default_hero_name", "江渡")))
	guide_name = str(raw.get("guide_name", cfg.get("default_guide_name", "苏未晞")))
	current_area = str(raw.get("current_area", cfg.get("start_area", "p1_pipe")))
	var area_is_wild: bool = not WorldExpansionRegistry.get_sector_by_id(current_area).is_empty()
	var area_is_deep: bool = DeepCampaignSectorArea.is_deep_sector_id(current_area)
	if data != null and not data.areas.has(current_area) and not area_is_wild and not area_is_deep:
		current_area = str(cfg.get("start_area", "p1_pipe"))
	spawn_id = str(raw.get("spawn_id", "start"))
	var pos_raw: Variant = raw.get("player_pos", null)
	if typeof(pos_raw) == TYPE_ARRAY and (pos_raw as Array).size() >= 2:
		var parr: Array = pos_raw as Array
		var loaded_pos: Vector2 = Vector2(float(parr[0]), float(parr[1]))
		var max_x: float = 2560.0 if area_is_wild else 1920.0
		var max_y: float = 1440.0 if area_is_wild else 1080.0
		if loaded_pos.x > 0.0 and loaded_pos.y > 0.0 and loaded_pos.x < max_x and loaded_pos.y < max_y:
			player_pos = loaded_pos
		else:
			player_pos = Vector2(340.0, 740.0) if area_is_wild else (Vector2(240.0, 640.0) if area_is_deep else _resolve_spawn_pos(current_area, spawn_id))
	else:
		player_pos = Vector2(340.0, 740.0) if area_is_wild else (Vector2(240.0, 640.0) if area_is_deep else _resolve_spawn_pos(current_area, spawn_id))

	core_id = str(raw.get("core_id", cfg.get("start_core", "furnace")))
	modules = _to_string_array(raw.get("modules", []))

	deck_entries = []
	var deck_raw: Variant = raw.get("deck_entries", raw.get("deck", []))
	if typeof(deck_raw) == TYPE_ARRAY:
		for d_item: Variant in (deck_raw as Array):
			if typeof(d_item) == TYPE_DICTIONARY:
				var dd: Dictionary = d_item as Dictionary
				deck_entries.append({
					"card_id": str(dd.get("card_id", "")),
					"mutations": _to_string_array(dd.get("mutations", [])),
				})
	if deck_entries.is_empty() and data != null:
		for sd_raw: Variant in (cfg.get("start_deck", []) as Array):
			if typeof(sd_raw) == TYPE_DICTIONARY:
				var sdd: Dictionary = sd_raw as Dictionary
				deck_entries.append({
					"card_id": str(sdd.get("card_id", "")),
					"mutations": _to_string_array(sdd.get("mutations", [])),
				})

	shards = maxi(0, int(roundf(float(raw.get("shards", 0)))))
	entropy_dust = maxi(0, int(roundf(float(raw.get("entropy_dust", 0)))))
	singularity_cores = maxi(0, int(roundf(float(raw.get("singularity_cores", 0)))))
	var col_in: Variant = raw.get("card_collection", {})
	if typeof(col_in) == TYPE_DICTIONARY and not (col_in as Dictionary).is_empty():
		card_collection = {}
		for ck_var: Variant in (col_in as Dictionary).keys():
			card_collection[str(ck_var)] = maxi(0, int(roundf(float((col_in as Dictionary)[ck_var]))))
	else:
		# Automatic v1 -> v2 save migration: seed starter collection + all owned deck_entries
		card_collection = DeckBuilder.build_starter_collection(null)
		for de_m: Dictionary in deck_entries:
			var cid_m: String = str(de_m.get("card_id", ""))
			if cid_m != "":
				card_collection[cid_m] = int(card_collection.get(cid_m, 0)) + 1
	deck_presets = []
	var dp_in: Variant = raw.get("deck_presets", [])
	if typeof(dp_in) == TYPE_ARRAY:
		for pr_raw: Variant in (dp_in as Array):
			if typeof(pr_raw) == TYPE_DICTIONARY:
				deck_presets.append((pr_raw as Dictionary).duplicate(true))
	active_preset_index = clampi(int(roundf(float(raw.get("active_preset_index", 0)))), 0, DeckBuilder.PRESET_SLOTS - 1)
	ep_milestones_claimed = _to_string_array(raw.get("ep_milestones_claimed", []))
	last_ceremony_ep_max = clampi(int(roundf(float(raw.get("last_ceremony_ep_max", 4)))), 4, EpProgression.MAX_PROGRESSION_EP)
	planet_materials = {}
	var pm_in: Variant = raw.get("planet_materials", {})
	if typeof(pm_in) == TYPE_DICTIONARY:
		for pmk: Variant in (pm_in as Dictionary).keys():
			planet_materials[str(pmk)] = maxi(0, int(roundf(float((pm_in as Dictionary)[pmk]))))
	merchant_bought = {}
	var mb_in: Variant = raw.get("merchant_bought", {})
	if typeof(mb_in) == TYPE_DICTIONARY:
		for mbk: Variant in (mb_in as Dictionary).keys():
			merchant_bought[str(mbk)] = maxi(0, int(roundf(float((mb_in as Dictionary)[mbk]))))
	commissions_done = _to_string_array(raw.get("commissions_done", []))
	sealed_veins_harvested = _to_string_array(raw.get("sealed_veins_harvested", []))
	sector_alerts = []
	var sa_in: Variant = raw.get("sector_alerts", [])
	if typeof(sa_in) == TYPE_ARRAY:
		for sa_raw: Variant in (sa_in as Array):
			if typeof(sa_raw) == TYPE_DICTIONARY:
				sector_alerts.append((sa_raw as Dictionary).duplicate(true))
	skill_points = maxi(0, int(roundf(float(raw.get("skill_points", 0)))))
	skills = _to_string_array(raw.get("skills", []))
	crafted_once = _to_string_array(raw.get("crafted_once", []))
	resources = { "iron_dust": 0, "coil": 0, "old_battery": 0, "water_ice": 0, "dry_ice": 0 }
	var res_in: Variant = raw.get("resources", {})
	if typeof(res_in) == TYPE_DICTIONARY:
		for rk_var: Variant in (res_in as Dictionary).keys():
			var rk: String = str(rk_var)
			resources[rk] = maxi(0, int(roundf(float((res_in as Dictionary)[rk_var]))))
	var sup_in: Dictionary = raw.get("supplies", {}) as Dictionary if typeof(raw.get("supplies", {})) == TYPE_DICTIONARY else {}
	supplies = {
		"oxygen": maxi(0, int(roundf(float(sup_in.get("oxygen", 0))))),
		"fuel": maxi(0, int(roundf(float(sup_in.get("fuel", 0))))),
		"biomaterial": maxi(0, int(roundf(float(sup_in.get("biomaterial", 0))))),
	}

	clues_found = _to_string_array(raw.get("clues_found", raw.get("clues", [])))
	clues_recovered = _to_string_array(raw.get("clues_recovered", []))
	synth_done = _to_string_array(raw.get("synth_done", []))
	battles_won = _to_bool_dict(raw.get("battles_won", {}))
	rewards_claimed = _to_bool_dict(raw.get("rewards_claimed", {}))
	shop_bought = _to_string_array(raw.get("shop_bought", raw.get("shop_purchased", [])))
	event_done = _to_string_array(raw.get("event_done", []))
	puzzles_solved = _to_bool_dict(raw.get("puzzles_solved", {}))
	seven_recovery_used = bool(raw.get("seven_recovery_used", false))
	flags = (raw.get("flags", {}) as Dictionary).duplicate(true) if typeof(raw.get("flags", {})) == TYPE_DICTIONARY else {}
	seen_hints = _to_string_array(raw.get("seen_hints", []))
	pending_battle = str(raw.get("pending_battle", ""))
	variation_seed = int(roundf(float(raw.get("variation_seed", DEFAULT_VARIATION_SEED))))
	if variation_seed <= 0:
		variation_seed = DEFAULT_VARIATION_SEED
	playtime_seconds = float(raw.get("playtime_seconds", 0.0))

	# v3.0 migration-safe fields (v1/v2 saves cleanly default to healthy state)
	weakness_stacks = clampi(int(roundf(float(raw.get("weakness_stacks", 0)))), 0, 3)
	current_hp_ratio_permille = clampi(int(roundf(float(raw.get("current_hp_ratio_permille", 1000)))), 200, 1000)
	total_retreats = maxi(0, int(roundf(float(raw.get("total_retreats", 0)))))
	consumable_inventory = {}
	var ci_in: Variant = raw.get("consumable_inventory", {})
	if typeof(ci_in) == TYPE_DICTIONARY:
		for cik_var: Variant in (ci_in as Dictionary).keys():
			var cik: String = str(cik_var)
			var qty_v: int = maxi(0, int(roundf(float((ci_in as Dictionary)[cik_var]))))
			if qty_v > 0:
				consumable_inventory[cik] = qty_v
	active_prebattle_stimulants = { "stored_ep": 0, "starting_shield": 0, "items": [] }
	var stim_in: Variant = raw.get("active_prebattle_stimulants", {})
	if typeof(stim_in) == TYPE_DICTIONARY:
		var sd: Dictionary = stim_in as Dictionary
		active_prebattle_stimulants["stored_ep"] = clampi(int(roundf(float(sd.get("stored_ep", 0)))), 0, 6)
		active_prebattle_stimulants["starting_shield"] = clampi(int(roundf(float(sd.get("starting_shield", 0)))), 0, 3600)
		active_prebattle_stimulants["items"] = _to_string_array(sd.get("items", []))
	last_saved_slot_label = str(raw.get("slot_label", ""))
	last_saved_timestamp = str(raw.get("saved_at", ""))
	_campaign_director = ChapterCampaignDirector.new()
	if typeof(raw.get("campaign_director", null)) == TYPE_DICTIONARY:
		_campaign_director.from_dict(raw.get("campaign_director") as Dictionary)
	_expedition_events = ExpeditionEventEngine.new()
	if typeof(raw.get("expedition_events", null)) == TYPE_DICTIONARY:
		_expedition_events.from_dict(raw.get("expedition_events") as Dictionary)
	_wild_spawner = PeriodicWildSpawner.new()
	if typeof(raw.get("wild_spawner", null)) == TYPE_DICTIONARY:
		_wild_spawner.from_dict(raw.get("wild_spawner") as Dictionary)

	unlocked_prosthetic_cores = []
	for uc_s: String in _to_string_array(raw.get("unlocked_prosthetic_cores", [])):
		if ProstheticArmSystem.is_valid_core_id(uc_s) and not unlocked_prosthetic_cores.has(uc_s):
			unlocked_prosthetic_cores.append(uc_s)
	equipped_prosthetic_cores = []
	for ec_s: String in _to_string_array(raw.get("equipped_prosthetic_cores", [])):
		if ProstheticArmSystem.is_valid_core_id(ec_s) and unlocked_prosthetic_cores.has(ec_s) and not equipped_prosthetic_cores.has(ec_s):
			equipped_prosthetic_cores.append(ec_s)
			if equipped_prosthetic_cores.size() >= ProstheticArmSystem.MAX_EQUIPPED_CORES:
				break
	# Backfill Prosthetic Tactical Cores for chapters < current_chapter (and any cleared Stage B Sub-Bosses)
	backfill_prosthetic_cores_for_progress(-1)

	event_anchors = {}
	var ea_raw: Variant = raw.get("event_anchors", {})
	if typeof(ea_raw) == TYPE_DICTIONARY:
		var ea_dict: Dictionary = ea_raw as Dictionary
		for ak_var: Variant in ea_dict.keys():
			var ak: String = str(ak_var)
			if typeof(ea_dict[ak_var]) == TYPE_DICTIONARY:
				var ev_st: Dictionary = ea_dict[ak_var] as Dictionary
				event_anchors[ak] = {
					"variant": str(ev_st.get("variant", "")),
					"resolved": bool(ev_st.get("resolved", false)),
					"rewarded": bool(ev_st.get("rewarded", false)),
					"choice_id": str(ev_st.get("choice_id", "")),
				}
	# Ensure any missing anchor gets a deterministic variant without re-rolling saved ones
	if data != null:
		for anchor_id: String in data.event_anchor_order:
			get_or_roll_event_variant(anchor_id)
	return true


static var _area_title_cache: Dictionary = {}


static func _ensure_area_title_cache() -> void:
	if not _area_title_cache.is_empty():
		return
	# 1. All 36 mainline areas from res://data/prologue/areas.json
	if FileAccess.file_exists("res://data/prologue/areas.json"):
		var raw_a: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/areas.json"))
		if typeof(raw_a) == TYPE_DICTIONARY:
			for a_var: Variant in ((raw_a as Dictionary).get("areas", []) as Array):
				if typeof(a_var) != TYPE_DICTIONARY:
					continue
				var ad: Dictionary = a_var as Dictionary
				var aid: String = str(ad.get("id", "")).strip_edges()
				var atitle: String = str(ad.get("title", ad.get("name", ""))).strip_edges()
				if aid != "" and atitle != "":
					_area_title_cache[aid] = atitle
	# 2. All 14 planetary wild hunting grounds from WorldExpansionRegistry
	for sec: Dictionary in WorldExpansionRegistry.get_all_sectors():
		var sid: String = str(sec.get("id", "")).strip_edges()
		var stitle: String = str(sec.get("title", sec.get("name", ""))).strip_edges()
		if sid != "" and stitle != "":
			_area_title_cache[sid] = stitle
	# 3. All 28 deep-sector maps (deep_ch01_a/b .. deep_ch14_a/b) from ChapterCampaignDirector
	ChapterCampaignDirector.ensure_loaded()
	for ch_i: int in range(1, 15):
		var ch_d: Dictionary = ChapterCampaignDirector.get_chapter(ch_i)
		var ch_title: String = str(ch_d.get("title", "第%d章纵深战区" % ch_i)).strip_edges()
		var planet_short: String = ch_title.split("·")[0].strip_edges() if ch_title.contains("·") else ch_title
		for sk: String in ["a", "b"]:
			var st_d: Dictionary = ch_d.get("stage_" + sk, {}) as Dictionary
			var st_full: String = str(st_d.get("title", "")).strip_edges()
			var st_short: String = st_full.split("·")[-1].strip_edges() if st_full.contains("·") else st_full
			var suffix: String = "深层禁区" if sk == "b" else "前线突破带"
			var pretty: String = "%s · %s" % [planet_short, st_short] if st_short != "" else "%s · %s" % [ch_title, suffix]
			_area_title_cache[DeepCampaignSectorArea.make_area_id(ch_i, sk)] = pretty


static func get_localized_area_title(area_id: String) -> String:
	var aid: String = area_id.strip_edges()
	if aid == "":
		return "未知星区"
	_ensure_area_title_cache()
	if _area_title_cache.has(aid):
		return str(_area_title_cache[aid])
	var parsed: Dictionary = DeepCampaignSectorArea.parse_deep_sector_id(aid)
	if bool(parsed.get("ok", false)):
		var ch_n: int = int(parsed.get("chapter_num", 1))
		var sk: String = str(parsed.get("stage_key", "a"))
		return "第%d章纵深战区 · %s" % [ch_n, "深层禁区" if sk == "b" else "前线突破带"]
	if aid.ends_with("_wild"):
		return "外围荒野狩猎区"
	# Never expose raw developer snake_case / deep_* / area_* IDs to the player UI
	if aid.contains("_") or aid.begins_with("deep") or aid.begins_with("area"):
		return "深空前哨战区"
	return aid


func save_game() -> Error:
	return _save_to_path(save_path, "自动存档 · %s" % get_localized_area_title(current_area))


func _save_to_path(target_path: String, slot_label_override: String = "") -> Error:
	var tmp_path: String = target_path + ".tmp"
	var bak_path: String = target_path + ".bak"
	var abs_save: String = ProjectSettings.globalize_path(target_path)
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
	var abs_bak: String = ProjectSettings.globalize_path(bak_path)
	var parent_dir: String = abs_save.get_base_dir()
	if parent_dir != "":
		DirAccess.make_dir_recursive_absolute(parent_dir)

	var prev_label: String = last_saved_slot_label
	var effective_label: String = slot_label_override.strip_edges()
	if effective_label != "":
		last_saved_slot_label = effective_label
	elif last_saved_slot_label.strip_edges() == "":
		last_saved_slot_label = "自动存档 · %s" % get_localized_area_title(current_area)
	last_saved_timestamp = Time.get_datetime_string_from_system()
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		last_saved_slot_label = prev_label
		var err: Error = FileAccess.get_open_error()
		save_completed.emit(false, target_path)
		return err
	var json_str: String = JSON.stringify(to_save_dict(), "  ")
	if not f.store_string(json_str):
		f.close()
		last_saved_slot_label = prev_label
		save_completed.emit(false, target_path)
		return ERR_FILE_CANT_WRITE
	f.flush()
	f.close()

	if FileAccess.file_exists(target_path):
		var bak_err: Error = DirAccess.rename_absolute(abs_save, abs_bak)
		if bak_err != OK:
			push_warning("PrologueState backup rename returned %d" % int(bak_err))
	var ren_err: Error = DirAccess.rename_absolute(abs_tmp, abs_save)
	if ren_err != OK:
		last_saved_slot_label = prev_label
	save_completed.emit(ren_err == OK, target_path)
	return ren_err


func load_game() -> bool:
	return _load_from_path(save_path)


func _load_from_path(target_path: String) -> bool:
	var candidates: Array[String] = [target_path, target_path + ".bak"]
	for cand: String in candidates:
		if not FileAccess.file_exists(cand):
			continue
		var txt: String = FileAccess.get_file_as_string(cand)
		var parser: JSON = JSON.new()
		if parser.parse(txt) != OK:
			continue
		var parsed: Variant = parser.data
		if typeof(parsed) != TYPE_DICTIONARY:
			continue
		if apply_save_dict(parsed as Dictionary):
			return true
	return false


func has_save() -> bool:
	return FileAccess.file_exists(save_path) or FileAccess.file_exists(save_path + ".bak")


func delete_save() -> void:
	_delete_path(save_path)


func _delete_path(target_path: String) -> void:
	for p: String in [target_path, target_path + ".bak", target_path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


## 3 Manual Save Slots (1..3) + Autosave (0) with atomic temp-file rename safety.
func get_slot_path(slot_idx: int) -> String:
	var clamped: int = clampi(slot_idx, 0, MANUAL_SAVE_SLOTS)
	if clamped == 0:
		return save_path
	var base: String = save_path
	if base.ends_with(".json"):
		return base.substr(0, base.length() - 5) + ("_slot_%d.json" % clamped)
	return "%s_slot_%d.json" % [base, clamped]


func save_to_slot(slot_idx: int, slot_label: String = "") -> Error:
	if slot_idx < 0 or slot_idx > MANUAL_SAVE_SLOTS:
		return ERR_INVALID_PARAMETER
	var prev_label: String = last_saved_slot_label
	var area_cn: String = get_localized_area_title(current_area)
	var clean_lbl: String = slot_label.strip_edges()
	var chosen_lbl: String = clean_lbl if clean_lbl != "" else (
		("自动存档 · %s" % area_cn) if slot_idx == 0 else ("存档槽 %d · %s" % [slot_idx, area_cn])
	)
	var err: Error = _save_to_path(get_slot_path(slot_idx), chosen_lbl)
	if slot_idx > 0 or err != OK:
		last_saved_slot_label = prev_label
	return err


func load_from_slot(slot_idx: int) -> bool:
	if slot_idx < 0 or slot_idx > MANUAL_SAVE_SLOTS:
		return false
	return _load_from_path(get_slot_path(slot_idx))


func delete_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx > MANUAL_SAVE_SLOTS:
		return
	_delete_path(get_slot_path(slot_idx))


func get_slot_summary(slot_idx: int) -> Dictionary:
	var clamped: int = clampi(slot_idx, 0, MANUAL_SAVE_SLOTS)
	var p: String = get_slot_path(clamped)
	var default_lbl: String = "自动存档" if clamped == 0 else ("存档槽 %d" % clamped)
	var empty_sum: Dictionary = {
		"slot_idx": clamped,
		"is_autosave": clamped == 0,
		"exists": false,
		"path": p,
		"label": default_lbl,
		"hero_name": "",
		"current_area": "",
		"area_title": "",
		"playtime_seconds": 0.0,
		"saved_at": "",
		"weakness_stacks": 0,
		"shards": 0,
		"battles_won_count": 0,
		"version": 0,
	}
	for cand: String in [p, p + ".bak"]:
		if not FileAccess.file_exists(cand):
			continue
		var txt: String = FileAccess.get_file_as_string(cand)
		var parser: JSON = JSON.new()
		if parser.parse(txt) != OK or typeof(parser.data) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = parser.data as Dictionary
		var bw: Dictionary = d.get("battles_won", {}) as Dictionary if typeof(d.get("battles_won", {})) == TYPE_DICTIONARY else {}
		var cur_area_id: String = str(d.get("current_area", ""))
		var area_cn: String = get_localized_area_title(cur_area_id)
		var raw_lbl: String = str(d.get("slot_label", "")).strip_edges()
		if raw_lbl == "" or raw_lbl == "自动存档":
			raw_lbl = ("自动存档 · %s" % area_cn) if clamped == 0 else ("存档槽 %d · %s" % [clamped, area_cn])
		elif clamped == 0 and not raw_lbl.begins_with("自动存档"):
			raw_lbl = "自动存档 · %s" % raw_lbl
		var flags_d: Dictionary = d.get("flags", {}) as Dictionary if typeof(d.get("flags", {})) == TYPE_DICTIONARY else {}
		var saved_hname: String = str(d.get("hero_name", ""))
		var h_was_named: bool = bool(flags_d.get("hero_named", false))
		var disp_hname: String = saved_hname
		if not h_was_named and (saved_hname == "" or saved_hname == "江渡"):
			disp_hname = "417"
		return {
			"slot_idx": clamped,
			"is_autosave": clamped == 0,
			"exists": true,
			"path": p,
			"label": raw_lbl,
			"hero_name": disp_hname,
			"current_area": cur_area_id,
			"area_title": area_cn,
			"playtime_seconds": float(d.get("playtime_seconds", 0.0)),
			"saved_at": str(d.get("saved_at", "")),
			"weakness_stacks": clampi(int(roundf(float(d.get("weakness_stacks", 0)))), 0, 3),
			"shards": maxi(0, int(roundf(float(d.get("shards", 0))))),
			"battles_won_count": bw.size(),
			"version": int(roundf(float(d.get("version", 0)))),
		}
	return empty_sum


func get_all_slot_summaries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in range(MANUAL_SAVE_SLOTS + 1):
		out.append(get_slot_summary(i))
	return out


static func _to_string_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(raw) == TYPE_ARRAY:
		for item: Variant in (raw as Array):
			out.append(str(item))
	return out


static func _to_bool_dict(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) == TYPE_DICTIONARY:
		var d: Dictionary = raw as Dictionary
		for k_var: Variant in d.keys():
			out[str(k_var)] = bool(d[k_var])
	return out
