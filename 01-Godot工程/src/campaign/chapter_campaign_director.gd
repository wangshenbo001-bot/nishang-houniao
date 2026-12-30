class_name ChapterCampaignDirector
extends RefCounted

## v3.0 14-Hour Mature Hard-Sci-Fi Campaign Expansion Director (CH01-CH14).
## - Loads res://data/chapter_deep_campaigns.json (28 deep stages, 14 Sub-Boss Wardens, 28 dilemma events, 28 barks)
## - Injects all 42 campaign_v3_enemies & 98 campaign_v3_encounters cleanly into GameData at runtime
##   without breaking legacy v1/v2 DataLoader count assertions
## - Resolves 100% character voice audio paths from voice_manifest.json (v3_index + voices_v3 + legacy)
## - Tracks per-chapter Stage A / Stage B progression and reward settlement (serializable)

const CAMPAIGN_DATA_PATH: String = "res://data/chapter_deep_campaigns.json"
const ENEMIES_DATA_PATH: String = "res://data/enemies.json"
const ENCOUNTERS_DATA_PATH: String = "res://data/encounters.json"
const VOICE_MANIFEST_PATH: String = "res://data/prologue/voice_manifest.json"

static var _loaded: bool = false
static var _campaign_doc: Dictionary = {}
static var _chapters_by_num: Dictionary = {}
static var _chapters_by_planet: Dictionary = {}
static var _barks_by_id: Dictionary = {}
static var _subboss_barks_by_enemy: Dictionary = {}
static var _v3_enemies: Array[Dictionary] = []
static var _v3_encounters: Array[Dictionary] = []
static var _voice_v3_index: Dictionary = {}
static var _voice_v3_loaded: bool = false

var cleared_encounters: Dictionary = {}
var stage_a_cleared: Dictionary = {}
var stage_b_cleared: Dictionary = {}


static func clear_cache() -> void:
	_loaded = false
	_campaign_doc = {}
	_chapters_by_num = {}
	_chapters_by_planet = {}
	_barks_by_id = {}
	_subboss_barks_by_enemy = {}
	_v3_enemies = []
	_v3_encounters = []
	_voice_v3_index = {}
	_voice_v3_loaded = false


static func ensure_loaded(force_reload: bool = false) -> Dictionary:
	if _loaded and not force_reload:
		return { "ok": true, "errors": [] as Array[String] }
	clear_cache()
	var errors: Array[String] = []

	var c_parsed: Variant = _read_json(CAMPAIGN_DATA_PATH, errors)
	if typeof(c_parsed) == TYPE_DICTIONARY:
		_campaign_doc = c_parsed as Dictionary
		for ch_raw: Variant in (_campaign_doc.get("chapters", []) as Array):
			if typeof(ch_raw) != TYPE_DICTIONARY:
				continue
			var ch: Dictionary = ch_raw as Dictionary
			var ch_num: int = int(roundf(float(ch.get("chapter_num", 0))))
			var pid: String = str(ch.get("planet_id", ""))
			if ch_num >= 1:
				_chapters_by_num[ch_num] = ch
			if pid != "":
				if not _chapters_by_planet.has(pid):
					_chapters_by_planet[pid] = ch
		for bk_raw: Variant in (_campaign_doc.get("barks", []) as Array):
			if typeof(bk_raw) != TYPE_DICTIONARY:
				continue
			var bk: Dictionary = bk_raw as Dictionary
			var bid: String = str(bk.get("id", ""))
			if bid != "":
				_barks_by_id[bid] = bk
			var eid: String = str(bk.get("enemy_id", ""))
			if eid != "":
				_subboss_barks_by_enemy[eid] = bk

	var en_parsed: Variant = _read_json(ENEMIES_DATA_PATH, errors)
	if typeof(en_parsed) == TYPE_DICTIONARY:
		for e_raw: Variant in ((en_parsed as Dictionary).get("campaign_v3_enemies", []) as Array):
			if typeof(e_raw) == TYPE_DICTIONARY:
				_v3_enemies.append((e_raw as Dictionary).duplicate(true))

	var enc_parsed: Variant = _read_json(ENCOUNTERS_DATA_PATH, errors)
	if typeof(enc_parsed) == TYPE_DICTIONARY:
		for enc_raw: Variant in ((enc_parsed as Dictionary).get("campaign_v3_encounters", []) as Array):
			if typeof(enc_raw) == TYPE_DICTIONARY:
				_v3_encounters.append((enc_raw as Dictionary).duplicate(true))

	_loaded = errors.is_empty()
	return { "ok": errors.is_empty(), "errors": errors }


static func _read_json(path: String, errors: Array[String]) -> Variant:
	if not FileAccess.file_exists(path):
		errors.append("Missing file: %s" % path)
		return null
	var raw: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if parsed == null:
		errors.append("Failed to parse JSON: %s" % path)
	return parsed


static func get_v3_enemies() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for e: Dictionary in _v3_enemies:
		out.append(e.duplicate(true))
	return out


static func get_v3_encounters() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for enc: Dictionary in _v3_encounters:
		out.append(enc.duplicate(true))
	return out


## Idempotently injects all v3.0 campaign enemies (42) and encounters (98) into a live GameData instance
## so BattleEngine.create_battle() can execute every Deep-Sector battle, Sub-Boss Warden, and Wild Alpha directly.
static func inject_v3_content_into_game_data(gd: GameData) -> Dictionary:
	ensure_loaded()
	if gd == null:
		return { "ok": false, "error": "null GameData" }
	var enemies_added: int = 0
	var encounters_added: int = 0
	for e: Dictionary in _v3_enemies:
		var eid: String = str(e.get("id", ""))
		if eid == "":
			continue
		if not gd.enemies.has(eid):
			enemies_added += 1
		gd.enemies[eid] = e.duplicate(true)
	for enc: Dictionary in _v3_encounters:
		var enc_id: String = str(enc.get("id", ""))
		if enc_id == "":
			continue
		if not gd.encounters.has(enc_id):
			encounters_added += 1
		gd.encounters[enc_id] = enc.duplicate(true)
	return {
		"ok": true,
		"enemies_injected": enemies_added,
		"encounters_injected": encounters_added,
		"total_v3_enemies": _v3_enemies.size(),
		"total_v3_encounters": _v3_encounters.size(),
		"gd_enemies_total": gd.enemies.size(),
		"gd_encounters_pool": gd.encounters.size(),
	}


static func get_all_chapters() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for ch_num: int in range(1, 15):
		if _chapters_by_num.has(ch_num):
			out.append((_chapters_by_num[ch_num] as Dictionary).duplicate(true))
	return out


static func get_chapter(chapter_num: int) -> Dictionary:
	ensure_loaded()
	if not _chapters_by_num.has(chapter_num):
		return {}
	return (_chapters_by_num[chapter_num] as Dictionary).duplicate(true)


static func get_chapter_by_planet(planet_id: String) -> Dictionary:
	ensure_loaded()
	if not _chapters_by_planet.has(planet_id):
		return {}
	return (_chapters_by_planet[planet_id] as Dictionary).duplicate(true)


static func get_all_barks() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for bid: Variant in _barks_by_id.keys():
		out.append((_barks_by_id[bid] as Dictionary).duplicate(true))
	return out


static func get_sub_boss_bark(enemy_id: String) -> Dictionary:
	ensure_loaded()
	if not _subboss_barks_by_enemy.has(enemy_id):
		return {}
	return (_subboss_barks_by_enemy[enemy_id] as Dictionary).duplicate(true)


static func get_estimated_total_hours() -> float:
	ensure_loaded()
	return float(_campaign_doc.get("estimated_total_pure_gameplay_hours", 14.0))


## Unified voice resolver covering 100% of dialogues.json, crew_side_quests.json, chapter_deep_campaigns.json, and barks.
static func resolve_voice_path(dialogue_id: String, node_index: int, explicit_voice: String = "") -> String:
	if explicit_voice != "" and FileAccess.file_exists(explicit_voice):
		return explicit_voice
	_ensure_voice_index()
	var key: String = "%s_%d" % [dialogue_id, node_index]
	if _voice_v3_index.has(key):
		var vpath: String = str(_voice_v3_index[key])
		if vpath != "" and FileAccess.file_exists(vpath):
			return vpath
	if _voice_v3_index.has(dialogue_id):
		var vpath2: String = str(_voice_v3_index[dialogue_id])
		if vpath2 != "" and FileAccess.file_exists(vpath2):
			return vpath2
	var legacy_mp3: String = "res://assets/prologue/voice/lines/%s_%d.mp3" % [dialogue_id, node_index]
	if FileAccess.file_exists(legacy_mp3):
		return legacy_mp3
	return ""


static func _ensure_voice_index() -> void:
	if _voice_v3_loaded:
		return
	_voice_v3_loaded = true
	_voice_v3_index = {}
	if not FileAccess.file_exists(VOICE_MANIFEST_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(VOICE_MANIFEST_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var vm: Dictionary = parsed as Dictionary
	var idx_dict: Variant = vm.get("v3_index", {})
	if typeof(idx_dict) == TYPE_DICTIONARY:
		for k: Variant in (idx_dict as Dictionary).keys():
			_voice_v3_index[str(k)] = str((idx_dict as Dictionary)[k])
	for item_raw: Variant in (vm.get("voices_v3", []) as Array):
		if typeof(item_raw) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = item_raw as Dictionary
		var iid: String = str(item.get("id", ""))
		var ipath: String = str(item.get("path", ""))
		if iid != "" and ipath != "":
			_voice_v3_index[iid] = ipath


# ---------------------------------------------------------------------------
# Stateful Campaign Progression (Per-Save Instance)
# ---------------------------------------------------------------------------

func is_stage_a_cleared(chapter_num: int) -> bool:
	return bool(stage_a_cleared.get(str(chapter_num), false))


func is_stage_b_unlocked(chapter_num: int) -> bool:
	if chapter_num < 1 or chapter_num > 14:
		return false
	if is_stage_a_cleared(chapter_num):
		return true
	var ch: Dictionary = get_chapter(chapter_num)
	if ch.is_empty():
		return false
	var st_a: Dictionary = ch.get("stage_a", {}) as Dictionary
	var req_cleared: int = 0
	for eid_var: Variant in (st_a.get("encounter_ids", []) as Array):
		if bool(cleared_encounters.get(str(eid_var), false)):
			req_cleared += 1
	return req_cleared >= 3


func is_stage_b_cleared(chapter_num: int) -> bool:
	return bool(stage_b_cleared.get(str(chapter_num), false))


func record_encounter_victory(chapter_num: int, encounter_id: String) -> Dictionary:
	var ch: Dictionary = get_chapter(chapter_num)
	if ch.is_empty():
		return { "ok": false, "reason": "unknown_chapter" }
	var first_clear: bool = not bool(cleared_encounters.get(encounter_id, false))
	cleared_encounters[encounter_id] = true

	var st_a: Dictionary = ch.get("stage_a", {}) as Dictionary
	var st_b: Dictionary = ch.get("stage_b", {}) as Dictionary
	var stage_a_newly_cleared: bool = false
	var stage_b_newly_cleared: bool = false
	var granted_rewards: Dictionary = {}

	var a_ids: Array = st_a.get("encounter_ids", []) as Array
	var a_cleared_cnt: int = 0
	for eid_var: Variant in a_ids:
		if bool(cleared_encounters.get(str(eid_var), false)):
			a_cleared_cnt += 1
	if a_cleared_cnt >= 3 and not is_stage_a_cleared(chapter_num):
		stage_a_cleared[str(chapter_num)] = true
		stage_a_newly_cleared = true
		granted_rewards = (st_a.get("clear_rewards", {}) as Dictionary).duplicate(true)

	if encounter_id == str(st_b.get("encounter_id", "")) and not is_stage_b_cleared(chapter_num):
		stage_b_cleared[str(chapter_num)] = true
		stage_b_newly_cleared = true
		granted_rewards = (st_b.get("clear_rewards", {}) as Dictionary).duplicate(true)

	return {
		"ok": true,
		"chapter_num": chapter_num,
		"encounter_id": encounter_id,
		"first_clear": first_clear,
		"stage_a_cleared_count": a_cleared_cnt,
		"stage_a_newly_cleared": stage_a_newly_cleared,
		"stage_b_unlocked": is_stage_b_unlocked(chapter_num),
		"stage_b_newly_cleared": stage_b_newly_cleared,
		"rewards": granted_rewards,
	}


func get_progress_summary() -> Dictionary:
	ensure_loaded()
	var a_cnt: int = 0
	var b_cnt: int = 0
	for ch_num: int in range(1, 15):
		if is_stage_a_cleared(ch_num):
			a_cnt += 1
		if is_stage_b_cleared(ch_num):
			b_cnt += 1
	return {
		"total_chapters": 14,
		"stage_a_cleared": a_cnt,
		"stage_b_cleared": b_cnt,
		"encounters_cleared": cleared_encounters.size(),
		"estimated_total_hours": get_estimated_total_hours(),
	}


func to_dict() -> Dictionary:
	return {
		"cleared_encounters": cleared_encounters.duplicate(true),
		"stage_a_cleared": stage_a_cleared.duplicate(true),
		"stage_b_cleared": stage_b_cleared.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	cleared_encounters = (data.get("cleared_encounters", {}) as Dictionary).duplicate(true)
	stage_a_cleared = (data.get("stage_a_cleared", {}) as Dictionary).duplicate(true)
	stage_b_cleared = (data.get("stage_b_cleared", {}) as Dictionary).duplicate(true)
