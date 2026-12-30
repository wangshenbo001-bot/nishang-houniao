class_name BattleState
extends RefCounted

var gd: GameData = null
var rng: BattleRng = null
var encounter_id: String = ""
var backdrop_override: String = ""
var starter_core_id: String = ""
var hero_display_name: String = "417"
var modules: Array[String] = []

var turn: int = 0
var phase: String = "init"
var result: String = "ongoing"
var goal_type: String = "defeat_all"
var goal_turns: int = 0
var survive_cleared_notified: bool = false
var grid_width: int = 6
var grid_height: int = 3
var grid_size: int = 18
var enemy_dmg_mult_pct: int = 100
# 火星沙暴「视距归零」战斗变体（每 sandstorm_period 回合触发 1 回合；磁选护目镜免疫）
var sandstorm_enabled: bool = false
var sandstorm_active: bool = false
var sandstorm_period: int = 3
# 尚未解锁的元素（例如电磁要等 S2 磁选机房解锁）
var locked_elements: Array[String] = []
# 尚未发布的后续章节元素（elements.json default_locked 且未通过 unlocked_elements 解锁），
# 它们同时也在 locked_elements 里；单独记录以便「下一个元素」轮换跳过它们而不改变旧 4 系行为。
var unreleased_elements: Array[String] = []
# 回合末碾碎玩家护盾的百分比（Boss/战斗规则；默认 0 = 不影响任何现有战斗）
var end_turn_shield_crush_pct: int = 0
# 第三章比邻星 b 昼夜半场规则：按列分左(0..2)/右(3..5)两半场；永昼区辐射/热能受击 +30%，永夜区玩家回合末回血 200
var day_night_zones: bool = false
var day_side: String = "right" # "right" (cols 3..5) | "left" (cols 0..2)
# 第四章 Tau Ceti e 碎环碰撞增幅百分比（默认 100；CH04 设 150 → 撞墙/撞人/撞障碍伤害 ×150%）
var collision_bonus_pct: int = 100
# 被敌人临时瘫痪的指定元素（例如播种机 A-7 的电磁脉冲只锁电磁）
var element_locked_ids: Array[String] = []
var element_locked_turns: int = 0
# v2.0 战前挂载元素槽（至多 3 种；为空时兼容旧测试自由切换）
var equipped_elements: Array[String] = []
# v3.0 自动元素共鸣切换、开局换牌（Mulligan）、机械臂普攻与战术反击陷阱
var auto_element_shift: bool = true
var mulligan_used: bool = false
var cards_played_this_turn: int = 0
var chapter_tier: int = 0
var weakness_stacks: int = 0
var prosthetic_strike_used_this_turn: bool = false
var prosthetic_strike_uses_this_turn: int = 0
var prosthetic_mods: Dictionary = {}
var equipped_prosthetic_cores: Array[String] = []
var core_ch01_wall_draws_this_turn: int = 0
var core_ch05_auto_shift_triggered_this_turn: bool = false
var core_ch05_next_attack_flat_bonus: int = 0
var core_ch07_charged_for_next_turn: bool = false
var core_ch07_active_this_turn: bool = false
var core_ch08_prism_triggered_this_turn: bool = false
var core_ch09_anchor_triggered_this_turn: bool = false
var tactical_traps: Array[Dictionary] = []
# 第一章元素树：已学技能（由 PrologueStateManager.skills 经 battle_opts 传入）
var skills: Array[String] = []

# Player state
var player_hp: int = 10000
var player_max_hp: int = 10000
var player_shield: int = 0
var player_dodge: int = 0
var player_tile: int = 7
var ep: int = 4
var ep_max: int = 4
var current_element: String = "kinetic"
var previous_element: String = ""
var shifted_this_turn: bool = false
var shifts_count_this_turn: int = 0
var active_phase_bonus: String = ""
var phase_bonus_charges: int = 0
var phase_bonus_mult: int = 1
var phase_collision_mult_pct: int = 100
var element_lock_turns: int = 0
var player_statuses: Dictionary = {}
var played_element_counts: Dictionary = {}
var next_cost_minus: int = 0
var next_cost_scope_filter: String = ""
var next_damage_bonus_pct: int = 0
var next_damage_scope_filter: String = ""
# 下 N 张指定元素牌伤害 +X%（高压罐：下 2 张气压牌 +40%）；回合开始清空
var next_element_dmg_pct: int = 0
var next_element_dmg_charges: int = 0
var next_element_dmg_elem: String = ""
# 气压相变「增压」：本回合气压牌击退/拉近 +N 格、对已位移目标 +X% 伤害
var pressurize_active: bool = false
# CH06 电磁超导蓄力（超导线圈）：本回合下张电磁牌增伤与额外连锁；回合开始清空
var em_surge_dmg_pct: int = 0
var em_surge_extra_chain: int = 0
var em_surge_chain_dmg: int = 250
# Boss 放电削减下回合 EP（保底 1 EP）
var pending_ep_drain: int = 0
# CH07 高重压境：battle_opts 指定的位移惩罚（与星象 displacement_penalty 取大）
var displacement_penalty_opt: int = 0
# CH09 K2-18b 全海洋浮台规则：非生化牌推拉/位移 -1 格（自身保底 1 格 +500 过载），生化牌豁免
var no_ground: bool = false
# CH13 地球《逆潮》：解开接收层三节点谜题后抑制 receiver_veil 天幕汲取（护盾/EP 吸取）
var receiver_disabled: bool = false
# CH08 极夜风带与极光冲刺：本回合自身位移次数（供风带连击增段）与下次 0 费切态标志；回合开始清空
var self_moves_this_turn: int = 0
var enemies_displaced_this_turn: int = 0
var tiles_displaced_this_turn: int = 0
var free_shift_this_turn: bool = false
var em_overclock_stacks: int = 0

# Capacitor & Overcap Entropy
var capacitor_turns: int = 0
var capacitor_stored_ep: int = 0
var capacitor_bonus_pct: int = 100
var stored_ep: int = 0
var ep_reserve_cap: int = 0
var turn_reserve_bonus: int = 0
var overcap_max_ep: int = 18

# Overload / Overdrive
var overload: int = 0
var in_overdrive: bool = false
var pending_overdrive: bool = false
var shield_blocked_until_turn_start: bool = false

# Card zones
var draw_pile: Array[CardInstance] = []
var hand: Array[CardInstance] = []
var limbo: Array[CardInstance] = []
var discard_pile: Array[CardInstance] = []
var exhaust_pile: Array[CardInstance] = []
var next_instance_id: int = 1
var total_cards_created: int = 0

# Sky layer
var weather_pool_id: String = ""
var weather_queue: Array[String] = []
var current_weather_id: String = "calm"
var weather_overclock_id: String = ""
var weather_overclock_turns: int = 0
var weather_lock_turns: int = 0
var secondary_weather_id: String = ""
var secondary_weather_turns: int = 0

# Ground layer
var tile_effects: Array[Dictionary] = []
var obstacles: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var summons: Array[Dictionary] = []
var next_entity_uid: int = 1

# Passive, module & telemetry counters
var furnace_burn_bonus: int = 0
var catapult_triggered_this_turn: bool = false
var prism_free_shift_used: bool = false
var prism_draw_triggers_this_turn: int = 0
var collision_refund_used: int = 0
var phase_cap_used: int = 0
var grav_light_used: bool = false
var kinetic_refund_used: int = 0
var last_target_uid: int = -1
var tidal_lock_stacks: int = 0
# 模块：高重反射（每回合首次在高重力星象下受击 -30%）/ 相位锚套件（每场首次范围伤害 -20%）
var high_g_reflex_used: bool = false
var phase_anchor_kit_used: bool = false

var stats_collisions: int = 0
var stats_reactions: int = 0
var stats_overdrives: int = 0
var stats_red_box_hit: int = 0
var stats_red_box_dodged: int = 0
var stats_cards_played: int = 0
var stats_shifts: int = 0
var stats_pursuits: int = 0
var stats_enemy_actions: int = 0
var stats_overcap_plays: int = 0
var stats_thermal_shocks: int = 0
var stats_corrode_melts: int = 0
var stats_prosthetic_strikes: int = 0
var stats_prosthetic_core_triggers: int = 0
var stats_auto_shifts: int = 0
var stats_trap_triggers: int = 0
var logs: Array[String] = []
var visual_events: Array[Dictionary] = []


func push_visual_event(ev: Dictionary) -> void:
	visual_events.append(ev)


func _init() -> void:
	init_empty_tiles(6, 3)


## 2D battlefield: width × height tiles, index = y * width + x (y = 0 back row, y = height - 1 front row).
func init_empty_tiles(width: int, height: int = 1) -> void:
	grid_width = maxi(1, width)
	grid_height = maxi(1, height)
	grid_size = grid_width * grid_height
	tile_effects = []
	for _i: int in range(grid_size):
		tile_effects.append({})


func tile_x(tile_idx: int) -> int:
	return posmod(tile_idx, grid_width)


func tile_y(tile_idx: int) -> int:
	return int(float(tile_idx - posmod(tile_idx, grid_width)) / float(grid_width))


func is_tile_in_day_zone(tile_idx: int) -> bool:
	if not day_night_zones or tile_idx < 0 or tile_idx >= grid_size:
		return false
	var col: int = tile_x(tile_idx)
	var half: int = int(float(grid_width) * 0.5)
	return (col >= half) if day_side == "right" else (col < half)


func is_critical() -> bool:
	var threshold: int = int(roundf(float(gd.run_config.get("critical_threshold", 6000)))) if gd != null else 6000
	return overload >= threshold and not in_overdrive


func has_module(mod_id: String) -> bool:
	return modules.has(mod_id)


func has_prosthetic_core(core_id: String) -> bool:
	return equipped_prosthetic_cores.has(core_id)


func get_alive_enemies() -> Array[Dictionary]:
	var alive: Array[Dictionary] = []
	for e: Dictionary in enemies:
		if bool(e.get("alive", false)) and int(e.get("hp", 0)) > 0:
			alive.append(e)
	return alive


func get_enemy_by_uid(uid: int) -> Dictionary:
	for e: Dictionary in enemies:
		if int(e.get("uid", -1)) == uid:
			return e
	return {}


func get_obstacle_by_uid(uid: int) -> Dictionary:
	for o: Dictionary in obstacles:
		if int(o.get("uid", -1)) == uid:
			return o
	return {}


func get_entity_at_tile(tile_idx: int) -> Dictionary:
	if tile_idx < 0 or tile_idx >= grid_size:
		return { "kind": "wall", "uid": -1 }
	if player_tile == tile_idx:
		return { "kind": "player", "uid": 0 }
	for e: Dictionary in enemies:
		if not bool(e.get("alive", false)):
			continue
		var etile: int = int(e.get("tile", -1))
		var sz: int = int(e.get("size_tiles", 1))
		# Multi-tile enemies span adjacent columns of the SAME row only.
		if etile >= 0 and tile_y(etile) == tile_y(tile_idx):
			var dx: int = tile_x(tile_idx) - tile_x(etile)
			if dx >= 0 and dx < sz:
				return { "kind": "enemy", "uid": int(e.get("uid", -1)) }
	for o: Dictionary in obstacles:
		if not bool(o.get("alive", false)):
			continue
		if int(o.get("tile", -1)) == tile_idx:
			return { "kind": "obstacle", "uid": int(o.get("uid", -1)) }
	return {}


func get_card_in_hand(instance_id: int) -> CardInstance:
	for ci: CardInstance in hand:
		if ci.instance_id == instance_id:
			return ci
	return null


func get_effective_weather_dict() -> Dictionary:
	if gd == null:
		return {}
	var base: Dictionary = gd.get_weather(current_weather_id).duplicate(true)
	if weather_overclock_turns > 0 and weather_overclock_id != "":
		var oc: Dictionary = gd.get_overclock(weather_overclock_id)
		for k_var: Variant in oc.keys():
			var k: String = str(k_var)
			base[k] = oc[k_var]
	if secondary_weather_turns > 0 and secondary_weather_id != "":
		var sec: Dictionary = gd.get_weather(secondary_weather_id)
		if not sec.is_empty():
			var base_mults: Dictionary = (base.get("element_mult_pct", {}) as Dictionary).duplicate(true)
			var sec_mults: Dictionary = sec.get("element_mult_pct", {}) as Dictionary
			for el_var: Variant in sec_mults.keys():
				var el: String = str(el_var)
				var bm: int = int(roundf(float(base_mults.get(el, 100))))
				var sm: int = int(roundf(float(sec_mults[el_var])))
				if sm > bm:
					base_mults[el] = sm
			base["element_mult_pct"] = base_mults
			base["bonus_draw"] = int(roundf(float(base.get("bonus_draw", 0)))) + int(roundf(float(sec.get("bonus_draw", 0))))
			base["fire_bonus_turns"] = int(roundf(float(base.get("fire_bonus_turns", 0)))) + int(roundf(float(sec.get("fire_bonus_turns", 0))))
			base["collision_splash_pct"] = maxi(int(roundf(float(base.get("collision_splash_pct", 0)))), int(roundf(float(sec.get("collision_splash_pct", 0)))))
			if int(roundf(float(sec.get("shift_ep_cost_override", -1)))) == 0:
				base["shift_ep_cost_override"] = 0
			base["phase_bonus_mult"] = maxi(int(roundf(float(base.get("phase_bonus_mult", 1)))), int(roundf(float(sec.get("phase_bonus_mult", 1)))))
	return base


func get_weather_forecast() -> Array[String]:
	var forecast: Array[String] = []
	var active_id: String = weather_overclock_id if (weather_overclock_turns > 0 and weather_overclock_id != "") else current_weather_id
	forecast.append(active_id)
	var q_idx: int = 0
	var lock_rem: int = weather_lock_turns
	for _i: int in range(3):
		if lock_rem > 0:
			forecast.append(active_id)
			lock_rem -= 1
		elif q_idx < weather_queue.size():
			forecast.append(weather_queue[q_idx])
			q_idx += 1
		else:
			forecast.append(current_weather_id)
	return forecast


func check_zone_invariant() -> Array[String]:
	var errors: Array[String] = []
	var seen: Dictionary[int, String] = {}
	var zones: Dictionary = {
		"draw_pile": draw_pile,
		"hand": hand,
		"limbo": limbo,
		"discard_pile": discard_pile,
		"exhaust_pile": exhaust_pile,
	}
	for z_name_var: Variant in zones.keys():
		var z_name: String = str(z_name_var)
		var arr: Array = zones[z_name_var] as Array
		for ci_var: Variant in arr:
			var ci: CardInstance = ci_var as CardInstance
			if ci == null:
				errors.append("Null CardInstance in %s" % z_name)
				continue
			if seen.has(ci.instance_id):
				errors.append("Duplicate instance_id %d in %s and %s" % [ci.instance_id, seen[ci.instance_id], z_name])
			else:
				seen[ci.instance_id] = z_name
	if seen.size() != total_cards_created:
		errors.append("Card count mismatch: seen %d != created %d" % [seen.size(), total_cards_created])
	return errors


func compute_state_hash() -> String:
	var enemies_canon: Array = []
	for e: Dictionary in enemies:
		enemies_canon.append({
			"uid": int(e.get("uid", 0)),
			"id": str(e.get("enemy_id", "")),
			"hp": int(e.get("hp", 0)),
			"shield": int(e.get("shield", 0)),
			"tile": int(e.get("tile", 0)),
			"alive": bool(e.get("alive", false)),
			"action_index": int(e.get("action_index", 0)),
			"statuses": e.get("statuses", {}),
		})
	var obs_canon: Array = []
	for o: Dictionary in obstacles:
		obs_canon.append({
			"uid": int(o.get("uid", 0)),
			"id": str(o.get("obstacle_id", "")),
			"hp": int(o.get("hp", 0)),
			"tile": int(o.get("tile", 0)),
			"turns": int(o.get("turns", 0)),
			"alive": bool(o.get("alive", false)),
		})
	var snap: Dictionary = {
		"turn": turn,
		"phase": phase,
		"result": result,
		"goal_type": goal_type,
		"goal_turns": goal_turns,
		"player_hp": player_hp,
		"player_shield": player_shield,
		"player_dodge": player_dodge,
		"player_tile": player_tile,
		"ep": ep,
		"ep_max": ep_max,
		"stored_ep": stored_ep,
		"equipped_elements": equipped_elements,
		"em_overclock": em_overclock_stacks,
		"element": current_element,
		"prev_element": previous_element,
		"phase_bonus": active_phase_bonus,
		"overload": overload,
		"in_overdrive": in_overdrive,
		"shield_blocked": shield_blocked_until_turn_start,
		"weather": current_weather_id,
		"weather_oc": weather_overclock_id,
		"weather_oc_turns": weather_overclock_turns,
		"weather_lock": weather_lock_turns,
		"weather_queue": weather_queue,
		"tiles": tile_effects,
		"enemies": enemies_canon,
		"obstacles": obs_canon,
		"summons": summons,
		"prosthetic_uses": prosthetic_strike_uses_this_turn,
		"prosthetic_mods": prosthetic_mods,
		"equipped_prosthetic_cores": equipped_prosthetic_cores,
		"tactical_traps": tactical_traps,
		"draw": _canon_zone(draw_pile),
		"hand": _canon_zone(hand),
		"limbo": _canon_zone(limbo),
		"discard": _canon_zone(discard_pile),
		"exhaust": _canon_zone(exhaust_pile),
		"rng_state": rng.get_state() if rng != null else 0,
	}
	return JSON.stringify(snap, "", true).sha256_text()


func _canon_zone(arr: Array[CardInstance]) -> Array:
	var out: Array = []
	for ci: CardInstance in arr:
		out.append(ci.to_canonical_dict())
	return out


func has_skill(skill_id: String) -> bool:
	return skills.has(skill_id)


## 敌人行动表：进入第二阶段（如播种机 A-7）后改用 phase2.actions。
func get_enemy_actions(e: Dictionary) -> Array:
	var edef: Dictionary = gd.get_enemy(str(e.get("enemy_id", ""))) if gd != null else {}
	var p2: Dictionary = edef.get("phase2", {}) as Dictionary
	if int(e.get("phase", 1)) >= 2 and not (p2.get("actions", []) as Array).is_empty():
		return p2.get("actions", []) as Array
	return edef.get("actions", []) as Array


## 机械敌人判断：实例/定义上的 is_mechanical，或定义 tags 含 "mechanical"（污染只造成 50%）。
func enemy_is_mechanical(e: Dictionary) -> bool:
	if bool(e.get("is_mechanical", false)):
		return true
	var edef: Dictionary = gd.get_enemy(str(e.get("enemy_id", ""))) if gd != null else {}
	if bool(edef.get("is_mechanical", false)):
		return true
	for tag_var: Variant in (edef.get("tags", []) as Array):
		if str(tag_var) == "mechanical":
			return true
	return false


## 敌人弱点判断（支持主弱点 + weak_extra 多弱点）。
func enemy_is_weak(e: Dictionary, elem: String) -> bool:
	if str(e.get("weak", "")) == elem:
		return true
	for we: Variant in (e.get("weak_extra", []) as Array):
		if str(we) == elem:
			return true
	return false
