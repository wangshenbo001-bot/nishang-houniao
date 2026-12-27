class_name GameData
extends RefCounted

var elements_config: Dictionary = {}
var elements: Dictionary[String, Dictionary] = {}
var element_order: Array[String] = []

var weather_config: Dictionary = {}
var weathers: Dictionary[String, Dictionary] = {}
var overclocks: Dictionary[String, Dictionary] = {}
var zone_pools: Dictionary[String, Dictionary] = {}

var tile_config: Dictionary = {}
var tiles: Dictionary[String, Dictionary] = {}
var obstacles: Dictionary[String, Dictionary] = {}
var reactions: Dictionary[String, Dictionary] = {}

var official_ops: Array[String] = []
var cards: Dictionary[String, Dictionary] = {}
var card_order: Array[String] = []

var mutations: Dictionary[String, Dictionary] = {}
var modules: Dictionary[String, Dictionary] = {}
var starter_cores: Dictionary[String, Dictionary] = {}
var enemies: Dictionary[String, Dictionary] = {}

var run_config: Dictionary = {}
var encounters: Dictionary[String, Dictionary] = {}
var prologue_encounters: Dictionary[String, Dictionary] = {}
var mars_encounters: Dictionary[String, Dictionary] = {}
var venus_encounters: Dictionary[String, Dictionary] = {}
var proxima_encounters: Dictionary[String, Dictionary] = {}
var tauceti_encounters: Dictionary[String, Dictionary] = {}
var teegarden_encounters: Dictionary[String, Dictionary] = {}
var events: Dictionary[String, Dictionary] = {}
var event_order: Array[String] = []
var ascensions: Array[Dictionary] = []


func get_element(id: String) -> Dictionary:
	var item: Dictionary = elements.get(id, {})
	return item


func get_weather(id: String) -> Dictionary:
	if weathers.has(id):
		var item: Dictionary = weathers[id]
		return item
	var oc: Dictionary = overclocks.get(id, {})
	return oc


func get_overclock(id: String) -> Dictionary:
	var item: Dictionary = overclocks.get(id, {})
	return item


func get_tile(id: String) -> Dictionary:
	var item: Dictionary = tiles.get(id, {})
	return item


func get_obstacle(id: String) -> Dictionary:
	var item: Dictionary = obstacles.get(id, {})
	return item


func get_reaction(id: String) -> Dictionary:
	var item: Dictionary = reactions.get(id, {})
	return item


func get_card(id: String) -> Dictionary:
	var item: Dictionary = cards.get(id, {})
	return item


func get_mutation(id: String) -> Dictionary:
	var item: Dictionary = mutations.get(id, {})
	return item


func get_module(id: String) -> Dictionary:
	var item: Dictionary = modules.get(id, {})
	return item


func get_starter_core(id: String) -> Dictionary:
	var item: Dictionary = starter_cores.get(id, {})
	return item


func get_enemy(id: String) -> Dictionary:
	var item: Dictionary = enemies.get(id, {})
	return item


func get_encounter(id: String) -> Dictionary:
	if encounters.has(id):
		var item: Dictionary = encounters[id]
		return item
	var p_item: Dictionary = prologue_encounters.get(id, {})
	if not p_item.is_empty():
		return p_item
	var m_item: Dictionary = mars_encounters.get(id, {})
	if not m_item.is_empty():
		return m_item
	var v_item: Dictionary = venus_encounters.get(id, {})
	if not v_item.is_empty():
		return v_item
	var pr_item: Dictionary = proxima_encounters.get(id, {})
	if not pr_item.is_empty():
		return pr_item
	var tc_item: Dictionary = tauceti_encounters.get(id, {})
	if not tc_item.is_empty():
		return tc_item
	return teegarden_encounters.get(id, {})


func has_encounter(id: String) -> bool:
	return encounters.has(id) or prologue_encounters.has(id) or mars_encounters.has(id) or venus_encounters.has(id) or proxima_encounters.has(id) or tauceti_encounters.has(id) or teegarden_encounters.has(id)


func get_event(id: String) -> Dictionary:
	var item: Dictionary = events.get(id, {})
	return item


func get_ascension(level: int) -> Dictionary:
	for a: Dictionary in ascensions:
		if int(roundf(float(a.get("level", -1)))) == level:
			return a
	if not ascensions.is_empty():
		return ascensions[0]
	return { "level": 0, "name": "A0 标准", "enemy_hp_pct": 100, "enemy_dmg_pct": 100, "boss_hp_pct": 100, "elite_shield_bonus": 0, "start_overload": 0, "start_residue": 0, "shop_price_pct": 100, "heal_mult_pct": 100 }
