class_name BattleEngine
extends RefCounted

var state: BattleState = BattleState.new()


static func create_battle(
	gd: GameData,
	encounter_id: String,
	starter_core_id: String,
	seed_val: int,
	deck_overrides: Array = [],
	module_ids: Array[String] = [],
	battle_opts: Dictionary = {}
) -> BattleEngine:
	var engine: BattleEngine = BattleEngine.new()
	var st: BattleState = engine.state
	st.gd = gd
	st.rng = BattleRng.new()
	st.rng.init_seed(seed_val)
	st.encounter_id = encounter_id
	st.starter_core_id = starter_core_id
	var hdn: String = str(battle_opts.get("hero_display_name", "")).strip_edges()
	st.hero_display_name = hdn if hdn != "" else "417"
	st.modules = []
	for mid: String in module_ids:
		st.modules.append(mid)
	for sk_var: Variant in (battle_opts.get("skills", []) as Array):
		st.skills.append(str(sk_var))
	# 元素树：战斗开始时结算（绝缘护盾 / 磁偏转闪避）
	if st.has_skill("insulation"):
		st.player_shield += 500
	if st.has_skill("magnetic_deflection"):
		st.player_dodge += 1

	var cfg: Dictionary = gd.run_config
	var grid_w: int = int(roundf(float(gd.tile_config.get("grid_width", gd.tile_config.get("grid_size", 6)))))
	var grid_h: int = int(roundf(float(gd.tile_config.get("grid_height", 1))))
	st.init_empty_tiles(grid_w, grid_h)

	var base_max_hp: int = int(roundf(float(cfg.get("player_base_hp", 6500))))
	var raw_max_hp: int = int(battle_opts.get("player_max_hp", base_max_hp))
	var weak_stacks_opt: int = clampi(int(roundf(float(battle_opts.get("weakness_stacks", 0)))), 0, 3)
	st.weakness_stacks = weak_stacks_opt
	if not battle_opts.has("player_max_hp") and weak_stacks_opt > 0:
		var w_pen_pct: int = mini(50, weak_stacks_opt * 20)
		raw_max_hp = maxi(1000, int(floor(float(raw_max_hp * (100 - w_pen_pct)) / 100.0)))
	st.player_max_hp = raw_max_hp
	if battle_opts.has("player_hp"):
		st.player_hp = clampi(int(battle_opts.get("player_hp", st.player_max_hp)), 1, st.player_max_hp)
	elif battle_opts.has("hp_ratio_permille"):
		var ratio_pm: int = clampi(int(roundf(float(battle_opts.get("hp_ratio_permille", 1000)))), 200, 1000)
		st.player_hp = clampi(int(floor(float(st.player_max_hp * ratio_pm) / 1000.0)), 500, st.player_max_hp)
	else:
		st.player_hp = st.player_max_hp
	st.ep_max = int(roundf(float(cfg.get("player_base_ep_max", 4))))
	# 永久模块 EP 上限：统一累加 modules.json 的 ep_max_bonus（熵域扩容环 / 相位电池 / 共振电容 / 生物反应堆 / 相位沉井……）
	st.ep_max += sum_module_ep_max_bonus(gd, st.modules)
	# v2.0 剧情绑定 5->12 EP 成长覆盖（仅在显式提供 ep_max_override / chapter_id / ep_milestones 时启用，保证旧测试向后兼容）
	if battle_opts.has("ep_max_override"):
		st.ep_max = clampi(int(roundf(float(battle_opts.get("ep_max_override", st.ep_max)))), 4, EpProgression.MAX_PROGRESSION_EP)
	elif battle_opts.has("ep_chapter_id") or battle_opts.has("ep_flags"):
		var ch_id_opt: String = str(battle_opts.get("ep_chapter_id", ""))
		var fl_opt: Dictionary = battle_opts.get("ep_flags", {}) as Dictionary
		st.ep_max = EpProgression.compute_ep_max(ch_id_opt, fl_opt, st.modules, st.skills, gd)
	st.overcap_max_ep = EpProgression.compute_overcap_limit(st.ep_max)
	st.ep = st.ep_max

	# v2.0 战前 3 元素挂载槽（最多 3 种；未传时保持旧测试兼容行为）
	var eq_opt: Array = battle_opts.get("equipped_elements", []) as Array
	for eq_var: Variant in eq_opt:
		var eq_id: String = str(eq_var)
		if gd.elements.has(eq_id) and not st.equipped_elements.has(eq_id):
			st.equipped_elements.append(eq_id)
			if st.equipped_elements.size() >= DeckBuilder.MAX_EQUIPPED_ELEMENTS:
				break
	var v2_overcap_on: bool = bool(battle_opts.get("overcap_enabled", false)) or not st.equipped_elements.is_empty() or st.has_skill("overcap_bank_1") or st.has_skill("overcap_bank_2")
	st.ep_reserve_cap = EpProgression.compute_reserve_cap(st.modules, st.skills, 0, v2_overcap_on)

	# v3.0 自动元素切换、虚弱层数、章节义体成长与战前补给针剂
	st.auto_element_shift = bool(battle_opts.get("auto_element_shift", GameSettingsV3.auto_element_shift))
	st.weakness_stacks = clampi(int(roundf(float(battle_opts.get("weakness_stacks", 0)))), 0, 3)
	st.chapter_tier = clampi(int(roundf(float(battle_opts.get("chapter_tier", maxi(0, st.ep_max - 4))))), 0, 14)
	var pre_sh: int = maxi(0, int(roundf(float(battle_opts.get("prebattle_shield", 0)))))
	if pre_sh > 0:
		st.player_shield += pre_sh
	var pre_ep: int = maxi(0, int(roundf(float(battle_opts.get("prebattle_stored_ep", 0)))))
	if pre_ep > 0:
		st.stored_ep = mini(EpProgression.MAX_RESERVE_CAP, st.stored_ep + pre_ep)
	var eq_cores_opt: Array = battle_opts.get("equipped_prosthetic_cores", []) as Array
	for cid_var: Variant in eq_cores_opt:
		var cid_s: String = str(cid_var)
		if ProstheticArmSystem.is_valid_core_id(cid_s) and not st.equipped_prosthetic_cores.has(cid_s):
			st.equipped_prosthetic_cores.append(cid_s)
			if st.equipped_prosthetic_cores.size() >= ProstheticArmSystem.MAX_EQUIPPED_CORES:
				break
	if st.has_prosthetic_core("core_ch13_earth_aegis"):
		st.player_shield += 800
		st.stats_prosthetic_core_triggers += 1

	var core: Dictionary = gd.get_starter_core(starter_core_id)
	st.current_element = str(core.get("default_element", "kinetic"))
	if not st.equipped_elements.is_empty() and not st.equipped_elements.has(st.current_element):
		st.current_element = st.equipped_elements[0]

	var enc: Dictionary = gd.get_encounter(encounter_id)
	st.backdrop_override = str(battle_opts.get("backdrop_override", ""))
	st.player_tile = int(roundf(float(enc.get("player_tile", cfg.get("player_start_tile", 7)))))
	var wp_override: String = str(battle_opts.get("weather_pool_override", ""))
	st.weather_pool_id = wp_override if wp_override != "" else str(enc.get("weather_pool", "zone_1"))
	var start_w: String = str(battle_opts.get("start_weather", ""))
	if start_w != "" and gd.weathers.has(start_w):
		st.weather_queue.append(start_w)

	var goal_dict: Dictionary = {}
	var opt_obj: Variant = battle_opts.get("objective", null)
	if typeof(opt_obj) == TYPE_DICTIONARY and not (opt_obj as Dictionary).is_empty():
		goal_dict = opt_obj as Dictionary
	else:
		var enc_obj: Variant = enc.get("objective", null)
		if typeof(enc_obj) == TYPE_DICTIONARY:
			goal_dict = enc_obj as Dictionary
	var gtype: String = str(goal_dict.get("type", "defeat_all"))
	st.goal_type = "survive_turns" if gtype == "survive_turns" else "defeat_all"
	st.goal_turns = maxi(0, int(roundf(float(goal_dict.get("turns", 0)))))
	st.survive_cleared_notified = false

	var enc_tier: String = str(enc.get("tier", "normal"))
	var enemy_hp_mult: int = int(battle_opts.get("enemy_hp_mult_pct", 100))
	var boss_hp_mult: int = int(battle_opts.get("boss_hp_mult_pct", enemy_hp_mult))
	st.enemy_dmg_mult_pct = int(battle_opts.get("enemy_dmg_mult_pct", 100))
	# v2.0 30-card x 3-element constructed scaling: keep 5..12 EP boss fights tense & 8-16 turns without touching legacy v1 tests
	var v2_shield_mult: int = 100
	if v2_overcap_on and st.ep_max >= 5 and not battle_opts.has("enemy_hp_mult_pct") and not battle_opts.has("enemy_dmg_mult_pct"):
		var v2_scale_tbl: Dictionary = cfg.get("v2_ep_scaling", {}) as Dictionary
		var scale_row: Dictionary = v2_scale_tbl.get(str(st.ep_max), {}) as Dictionary
		if not scale_row.is_empty():
			enemy_hp_mult = int(roundf(float(scale_row.get("hp_pct", 100))))
			boss_hp_mult = enemy_hp_mult
			st.enemy_dmg_mult_pct = int(roundf(float(scale_row.get("dmg_pct", 100))))
			v2_shield_mult = int(roundf(float(scale_row.get("shield_pct", 100))))
		var v2_boss_tbl: Dictionary = cfg.get("v2_boss_overrides", {}) as Dictionary
		var boss_ov: Dictionary = v2_boss_tbl.get(encounter_id, {}) as Dictionary
		if not boss_ov.is_empty():
			if boss_ov.has("hp_pct"):
				boss_hp_mult = int(roundf(float(boss_ov.get("hp_pct", boss_hp_mult))))
			if boss_ov.has("dmg_pct"):
				st.enemy_dmg_mult_pct = int(roundf(float(boss_ov.get("dmg_pct", st.enemy_dmg_mult_pct))))
			if boss_ov.has("shield_pct"):
				v2_shield_mult = int(roundf(float(boss_ov.get("shield_pct", v2_shield_mult))))
		var v3_enc_tbl: Dictionary = cfg.get("v3_encounter_overrides", {}) as Dictionary
		var enc_ov: Dictionary = v3_enc_tbl.get(encounter_id, {}) as Dictionary
		if not enc_ov.is_empty():
			if enc_ov.has("hp_pct"):
				enemy_hp_mult = int(roundf(float(enc_ov.get("hp_pct", enemy_hp_mult))))
				boss_hp_mult = enemy_hp_mult
			if enc_ov.has("dmg_pct"):
				st.enemy_dmg_mult_pct = int(roundf(float(enc_ov.get("dmg_pct", st.enemy_dmg_mult_pct))))
			if enc_ov.has("shield_pct"):
				v2_shield_mult = int(roundf(float(enc_ov.get("shield_pct", v2_shield_mult))))
		# Adaptive Boss Prosthetic-Core escalation: when fighting Chapter Bosses with equipped Tactical Cores
		if enc_tier == "boss" and not st.equipped_prosthetic_cores.is_empty():
			var core_n: int = st.equipped_prosthetic_cores.size()
			boss_hp_mult = int(roundf(float(boss_hp_mult) * (1.0 + 0.04 * float(core_n))))
			st.enemy_dmg_mult_pct = int(roundf(float(st.enemy_dmg_mult_pct) * (1.0 + 0.035 * float(core_n))))
	st.displacement_penalty_opt = maxi(0, int(battle_opts.get("displacement_penalty", 0)))
	st.no_ground = bool(battle_opts.get("no_ground", false))
	var elite_sh_bonus: int = int(battle_opts.get("elite_shield_bonus", 0))
	var start_ov: int = int(battle_opts.get("start_overload", 0))
	if start_ov > 0:
		st.overload = clampi(start_ov, 0, 9500)
	# 火星沙暴变体（可选）：每 sandstorm_period 回合触发 1 回合「视距归零」
	st.sandstorm_enabled = bool(battle_opts.get("sandstorm", false))
	st.sandstorm_period = maxi(2, int(battle_opts.get("sandstorm_period", 3)))
	for le_var: Variant in (battle_opts.get("locked_elements", []) as Array):
		st.locked_elements.append(str(le_var))
	# 后续章节元素（气压/辐射/生化）默认灰锁，只有 battle_opts.unlocked_elements 显式解锁才可切
	var unlocked_opt: Array = battle_opts.get("unlocked_elements", []) as Array
	for eq_el: String in st.equipped_elements:
		if not unlocked_opt.has(eq_el):
			unlocked_opt.append(eq_el)
	for el_id: String in gd.element_order:
		if not bool(gd.get_element(el_id).get("default_locked", false)):
			continue
		if unlocked_opt.has(el_id):
			continue
		st.unreleased_elements.append(el_id)
		if not st.locked_elements.has(el_id):
			st.locked_elements.append(el_id)
	# 回合末压碎护盾（供旧锚 A-1 二阶段等 Boss 规则使用；默认 0）
	st.end_turn_shield_crush_pct = clampi(int(battle_opts.get("end_turn_shield_crush_pct", 0)), 0, 100)
	# 第三章比邻星 b 昼夜半场规则（默认 false）
	st.day_night_zones = bool(battle_opts.get("day_night_zones", false))
	st.day_side = str(battle_opts.get("day_side", "right"))
	if st.day_side != "left" and st.day_side != "right":
		st.day_side = "right"
	# 第四章 Tau Ceti e 碎环碰撞增幅（默认 100；CH04 设 150）
	st.collision_bonus_pct = maxi(100, int(battle_opts.get("collision_bonus_pct", 100)))
	# 第十三章地球《逆潮》：三节点释放后抑制 receiver_veil 天幕吸取
	st.receiver_disabled = bool(battle_opts.get("receiver_disabled", false))

	# Spawn enemies
	for ent_raw: Variant in (enc.get("enemies", []) as Array):
		var ent: Dictionary = ent_raw as Dictionary
		var eid: String = str(ent.get("enemy_id", ""))
		var edef: Dictionary = gd.get_enemy(eid)
		var base_hp: int = int(roundf(float(edef.get("hp", 1000))))
		var hp_pct: int = boss_hp_mult if eid.begins_with("boss_") else enemy_hp_mult
		var hp_val: int = maxi(50, int(floor(float(base_hp * hp_pct) / 100.0)))
		var sh_val: int = int(roundf(float(edef.get("shield", 0))))
		if (eid.begins_with("boss_") or eid.begins_with("v3_subboss_")) and v2_shield_mult != 100:
			sh_val = int(floor(float(sh_val * v2_shield_mult) / 100.0))
		if enc_tier == "elite" and elite_sh_bonus > 0:
			sh_val += elite_sh_bonus
		var uid: int = st.next_entity_uid
		st.next_entity_uid += 1
		var enemy_inst: Dictionary = {
			"uid": uid,
			"enemy_id": eid,
			"name": str(edef.get("name", eid)),
			"hp": hp_val,
			"max_hp": hp_val,
			"shield": sh_val,
			"size_tiles": int(roundf(float(edef.get("size_tiles", 1)))),
			"tile": int(roundf(float(ent.get("tile", 3)))),
			"weak": str(edef.get("weak", "")),
			"weak_extra": (edef.get("weak_extra", []) as Array).duplicate(),
			"weak_rotate_order": (edef.get("weak_rotate_order", []) as Array).duplicate(),
			"weak_rotate_period": int(roundf(float(edef.get("weak_rotate_period", 0)))),
			"weak_rotate_index": 0,
			"weak_hit_this_turn": false,
			"resist": str(edef.get("resist", "")),
			"phase": 1,
			"action_index": 0,
			"statuses": {},
			"displaced_this_turn": false,
			"locked_tiles": [] as Array[int],
			"planned_pursuit": false,
			"planned_pursuit_dest": -1,
			"planned_pursuit_steps": 0,
			"planned_pursuit_shield": 0,
			"alive": true,
		}
		st.enemies.append(enemy_inst)

	# Spawn obstacles
	for obs_raw: Variant in (enc.get("obstacles", []) as Array):
		var obs: Dictionary = obs_raw as Dictionary
		var oid: String = str(obs.get("obstacle_id", ""))
		var odef: Dictionary = gd.get_obstacle(oid)
		var uid: int = st.next_entity_uid
		st.next_entity_uid += 1
		st.obstacles.append({
			"uid": uid,
			"obstacle_id": oid,
			"tile": int(roundf(float(obs.get("tile", 5)))),
			"hp": int(roundf(float(odef.get("hp", 400)))),
			"turns": int(roundf(float(odef.get("default_turns", 4)))),
			"alive": true,
		})

	# Opening gravity wells module
	if st.has_module("opening_wells"):
		for e: Dictionary in st.enemies:
			for ft: int in GridSystem.enemy_footprint(st, e):
				GridSystem.place_tile(st, ft, "gravity_well", 2, engine, false)

	# Build deck
	var source_deck: Array = deck_overrides if not deck_overrides.is_empty() else (core.get("starter_deck", []) as Array)
	for entry: Variant in source_deck:
		var cid: String = ""
		var muts: Array[String] = []
		if typeof(entry) == TYPE_STRING:
			cid = str(entry)
		elif typeof(entry) == TYPE_DICTIONARY:
			var d: Dictionary = entry as Dictionary
			cid = str(d.get("card_id", ""))
			for mv: Variant in (d.get("mutations", []) as Array):
				muts.append(str(mv))
		engine._create_card_instance(cid, muts, st.draw_pile)
	var start_res: int = int(battle_opts.get("start_residue_count", 0))
	for _ri: int in range(start_res):
		engine._create_card_instance("overheat_residue", [] as Array[String], st.draw_pile)
	st.rng.shuffle_array(st.draw_pile)

	# Init weather queue
	engine._refill_weather_bag()
	st.turn = 1
	engine.start_turn()
	return engine


## 永久模块提供的 EP 上限总和（modules.json 每个模块的整数 ep_max_bonus，缺省 0）。
static func sum_module_ep_max_bonus(gd: GameData, module_ids: Array[String]) -> int:
	var total: int = 0
	if gd == null:
		return 0
	for mid: String in module_ids:
		var mdef: Dictionary = gd.get_module(mid)
		total += maxi(0, int(roundf(float(mdef.get("ep_max_bonus", 0)))))
	return total


## 是否为本场尚未发布（后续章节、未解锁）的元素。
func is_element_unreleased(elem: String) -> bool:
	return state.unreleased_elements.has(elem)


func _create_card_instance(card_id: String, mutations: Array[String], dest: Array[CardInstance]) -> CardInstance:
	var ci: CardInstance = CardInstance.new(state.next_instance_id, card_id, mutations)
	state.next_instance_id += 1
	state.total_cards_created += 1
	dest.append(ci)
	return ci


func _refill_weather_bag() -> void:
	var pool: Dictionary = state.gd.zone_pools.get(state.weather_pool_id, {}) as Dictionary
	var bag_size: int = int(roundf(float(state.gd.weather_config.get("bag_size", 12))))
	var bag: Array[String] = []
	for _i: int in range(bag_size):
		var picked: String = state.rng.pick_weighted(pool)
		if picked != "":
			bag.append(picked)
	if bag.is_empty():
		bag.append("calm")
	state.rng.shuffle_array(bag)
	for w: String in bag:
		state.weather_queue.append(w)


func start_turn() -> void:
	if state.result != "ongoing":
		return
	state.phase = "start"
	# 火星沙暴「视距归零」：每 sandstorm_period 回合触发 1 回合
	state.sandstorm_active = state.sandstorm_enabled and state.sandstorm_period > 0 and (state.turn % state.sandstorm_period == 0)

	# 1. Advance weather queue
	if state.weather_lock_turns > 0:
		state.weather_lock_turns -= 1
	else:
		if state.weather_overclock_turns > 0:
			state.weather_overclock_turns -= 1
			if state.weather_overclock_turns <= 0:
				state.weather_overclock_id = ""
		if state.secondary_weather_turns > 0:
			state.secondary_weather_turns -= 1
			if state.secondary_weather_turns <= 0:
				state.secondary_weather_id = ""
		while state.weather_queue.size() < 5:
			_refill_weather_bag()
		var next_w: String = state.weather_queue.pop_front() as String
		state.current_weather_id = next_w
		state.logs.append("T%d WEATHER %s" % [state.turn, next_w])

	# 2. Settle ground tile effects
	_settle_ground_tiles_turn_start()
	_spawn_weather_debris_if_due()
	_spawn_weather_charged_if_due()
	_check_battle_end()
	if state.result != "ongoing":
		return

	# 3. Execute orbital summons
	_execute_summons()
	_check_battle_end()
	if state.result != "ongoing":
		return

	# 4. Reset per-turn flags and lift overdrive shield block
	state.cards_played_this_turn = 0
	state.prosthetic_strike_used_this_turn = false
	state.prosthetic_strike_uses_this_turn = 0
	state.core_ch01_wall_draws_this_turn = 0
	state.core_ch05_auto_shift_triggered_this_turn = false
	state.core_ch05_next_attack_flat_bonus = 0
	state.core_ch07_active_this_turn = state.core_ch07_charged_for_next_turn
	state.core_ch07_charged_for_next_turn = false
	state.core_ch08_prism_triggered_this_turn = false
	state.core_ch09_anchor_triggered_this_turn = false
	state.shifted_this_turn = false
	state.shifts_count_this_turn = 0
	state.active_phase_bonus = ""
	state.phase_bonus_charges = 0
	state.phase_bonus_mult = 1
	state.phase_collision_mult_pct = 100
	state.played_element_counts = {}
	state.next_cost_minus = 0
	state.next_cost_scope_filter = ""
	state.next_damage_bonus_pct = 0
	for ae_rst: Dictionary in state.get_alive_enemies():
		ae_rst["weak_hit_this_turn"] = false
	state.next_damage_scope_filter = ""
	state.next_element_dmg_pct = 0
	state.next_element_dmg_charges = 0
	state.next_element_dmg_elem = ""
	state.pressurize_active = false
	state.em_surge_dmg_pct = 0
	state.em_surge_extra_chain = 0
	state.em_surge_chain_dmg = 250
	state.self_moves_this_turn = 0
	state.enemies_displaced_this_turn = 0
	state.tiles_displaced_this_turn = 0
	state.free_shift_this_turn = false
	state.high_g_reflex_used = false
	state.catapult_triggered_this_turn = false
	state.prism_free_shift_used = false
	state.prism_draw_triggers_this_turn = 0
	state.collision_refund_used = 0
	state.phase_cap_used = 0
	state.grav_light_used = false
	state.kinetic_refund_used = 0
	state.turn_reserve_bonus = 0
	state.shield_blocked_until_turn_start = false
	for ci: CardInstance in state.hand:
		ci.temp_cost_delta = 0
	for e: Dictionary in state.enemies:
		e["displaced_this_turn"] = false

	# 5. Restore EP + capacitor release + emp_field player DEBUFF
	var weather: Dictionary = state.get_effective_weather_dict()
	var ep_delta: int = int(roundf(float(weather.get("ep_delta", 0))))
	var emp_ep_penalty: int = 0
	var p_tile_te: Dictionary = state.tile_effects[state.player_tile]
	if str(p_tile_te.get("kind", "")) == "emp_field":
		var emp_def: Dictionary = state.gd.get_tile("emp_field")
		emp_ep_penalty = int(roundf(float(emp_def.get("ep_penalty", 1))))
		var emp_vuln: int = int(roundf(float(emp_def.get("vuln_pct", 20))))
		_add_status(state.player_statuses, "emp_vuln", emp_vuln, 1, false)
		state.logs.append("TILE_EMP_PLAYER ep-%d vuln+%d%%" % [emp_ep_penalty, emp_vuln])
		state.push_visual_event({ "type": "emp_debuff", "tile": state.player_tile, "ep_penalty": emp_ep_penalty, "vuln_pct": emp_vuln })
	elif str(p_tile_te.get("kind", "")) == "charged_field":
		var ch_def: Dictionary = state.gd.get_tile("charged_field")
		emp_ep_penalty = int(roundf(float(ch_def.get("ep_penalty", 1))))
		state.logs.append("TILE_CHARGED_PLAYER ep-%d" % emp_ep_penalty)
		state.push_visual_event({ "type": "emp_debuff", "tile": state.player_tile, "ep_penalty": emp_ep_penalty, "vuln_pct": 0 })
	var ep_drain: int = state.pending_ep_drain
	state.pending_ep_drain = 0
	if ep_drain > 0:
		state.logs.append("EP_DRAIN -%d" % ep_drain)
	state.ep = maxi(1, state.ep_max + ep_delta - emp_ep_penalty - ep_drain)
	if state.stored_ep > 0:
		var release_cap: int = EpProgression.compute_overcap_limit(state.ep_max)
		state.overcap_max_ep = release_cap
		var before_ep: int = state.ep
		state.ep = mini(release_cap, state.ep + state.stored_ep)
		state.logs.append("OVERCAP_RELEASE +%d (%d->%d)" % [state.ep - before_ep, before_ep, state.ep])
		state.push_visual_event({ "type": "overcap_release", "amount": state.ep - before_ep, "ep": state.ep })
		state.stored_ep = 0
	if state.capacitor_turns > 0:
		if state.capacitor_turns == 1:
			var released: int = int(floor(float(state.capacitor_stored_ep * state.capacitor_bonus_pct) / 100.0))
			state.ep = mini(EpProgression.compute_overcap_limit(state.ep_max), state.ep + released)
			state.logs.append("CAPACITOR_RELEASE +%d EP" % released)
			state.capacitor_stored_ep = 0
			state.capacitor_turns = 0
		else:
			state.capacitor_turns -= 1

	# 6. Draw cards
	var cfg: Dictionary = state.gd.run_config
	var draw_n: int = int(roundf(float(cfg.get("draw_turn_1", 5)))) if state.turn == 1 else int(roundf(float(cfg.get("draw_per_turn", 3))))
	draw_n += int(roundf(float(weather.get("bonus_draw", 0))))
	# 元素树「场感知」：每回合额外抽 1 张牌
	if state.has_skill("field_awareness"):
		draw_n += 1
	# CH09 生物护甲：下回合开始额外抽牌（触发一次后清空）
	if state.player_statuses.has("next_turn_draw"):
		var ntd: Dictionary = state.player_statuses["next_turn_draw"] as Dictionary
		if int(ntd.get("turns", 0)) > 0:
			var ex_draw: int = maxi(1, int(ntd.get("value", 1)))
			draw_n += ex_draw
			state.logs.append("NEXT_TURN_DRAW +%d" % ex_draw)
		state.player_statuses.erase("next_turn_draw")
	draw_cards(draw_n)
	if state.turn == 1:
		_enforce_opening_hand_anti_brick()

	# 7. Pending overdrive triggered during enemy turn fires now
	if state.pending_overdrive and not state.in_overdrive:
		state.pending_overdrive = false
		_trigger_overdrive()

	# 8. Lock enemy turn intents (melee attack vs 2D pursuit telegraph consistency)
	refresh_enemy_turn_intents()

	_check_battle_end()
	if state.result == "ongoing":
		state.phase = "player"


## Computes each alive enemy's committed turn intent (normal attack vs melee pursuit).
## Called at turn start so telegraphs and enemy execution match strictly.
func refresh_enemy_turn_intents() -> void:
	for e: Dictionary in state.get_alive_enemies():
		var edef: Dictionary = state.gd.get_enemy(str(e.get("enemy_id", "")))
		var acts: Array = edef.get("actions", []) as Array
		if acts.is_empty():
			e["planned_pursuit"] = false
			e["planned_pursuit_dest"] = -1
			e["planned_pursuit_steps"] = 0
			e["planned_pursuit_shield"] = 0
			continue
		var act: Dictionary = acts[int(e.get("action_index", 0)) % acts.size()] as Dictionary
		if GridSystem.should_enemy_plan_pursuit(state, e, act):
			var p_steps: int = GridSystem.get_enemy_pursuit_steps(state, e, act)
			var p_shield: int = GridSystem.get_enemy_pursuit_shield(state, e, act)
			var path: Array[int] = GridSystem.compute_pursuit_path(state, e, p_steps)
			e["planned_pursuit"] = true
			e["planned_pursuit_steps"] = p_steps
			e["planned_pursuit_shield"] = p_shield
			e["planned_pursuit_dest"] = path[path.size() - 1] if not path.is_empty() else -1
		else:
			e["planned_pursuit"] = false
			e["planned_pursuit_dest"] = -1
			e["planned_pursuit_steps"] = 0
			e["planned_pursuit_shield"] = 0


func _settle_ground_tiles_turn_start() -> void:
	var spread_targets: Array[int] = []
	for t: int in range(state.grid_size):
		var te: Dictionary = state.tile_effects[t]
		var kind: String = str(te.get("kind", ""))
		if kind == "":
			continue

		if kind == "lava":
			for n: int in GridSystem.neighbors4(state, t):
				spread_targets.append(n)

		if kind == "singularity_well":
			# Pull 4-neighbour enemies 1 tile toward t
			_pull_adjacent_enemies_toward(t, 1)

		var occ: Dictionary = state.get_entity_at_tile(t)
		var occ_kind: String = str(occ.get("kind", ""))
		var occ_uid: int = int(occ.get("uid", -1))

		var fire_dmg: int = 0
		if kind == "fire" or kind == "lava":
			fire_dmg = int(te.get("dot_dmg", 400))
		if bool(te.get("molten_cage", false)):
			var base_f: int = maxi(fire_dmg, int(te.get("fire_dot_dmg", 400)))
			fire_dmg = base_f + int(te.get("cage_bonus_dmg", 0))
			te["cage_bonus_dmg"] = int(te.get("cage_bonus_dmg", 0)) + 200

		var well_dmg: int = 0
		if kind == "singularity_well":
			var w: Dictionary = state.get_effective_weather_dict()
			well_dmg = 400 + int(roundf(float(w.get("well_dmg_bonus", 0))))

		if occ_kind == "enemy":
			if fire_dmg > 0:
				deal_direct_damage_to_enemy(occ_uid, fire_dmg, true, "tile_fire")
			if well_dmg > 0:
				deal_direct_damage_to_enemy(occ_uid, well_dmg, true, "singularity_well")
			if state.starter_core_id == "singularity" and (kind == "gravity_well" or kind == "singularity_well"):
				var e_well: Dictionary = state.get_enemy_by_uid(occ_uid)
				if not e_well.is_empty() and bool(e_well.get("alive", false)):
					var w_sts: Dictionary = e_well.get("statuses", {}) as Dictionary
					_add_status(w_sts, "collapse", 1, 99, true)
					var col_d: Dictionary = w_sts["collapse"] as Dictionary
					col_d["value"] = mini(4, int(col_d.get("value", 1)))
					e_well["statuses"] = w_sts
		elif occ_kind == "player" and fire_dmg > 0:
			_apply_hazard_to_player(fire_dmg)

	for st_idx: int in spread_targets:
		if st_idx >= 0 and st_idx < state.grid_size and str(state.tile_effects[st_idx].get("kind", "")) == "":
			GridSystem.place_tile(state, st_idx, "fire", 2, self, false)


func _execute_summons() -> void:
	for s: Dictionary in state.summons:
		var sid: String = str(s.get("summon_id", ""))
		var alive: Array[Dictionary] = state.get_alive_enemies()
		if alive.is_empty():
			return
		if sid == "ember_furnace":
			for e: Dictionary in alive:
				_apply_burn(e, 200, 1)
			state.logs.append("SUMMON ember_furnace")
		elif sid == "sentry_drone":
			var nearest: Dictionary = _find_nearest_enemy(alive)
			var nuid: int = int(nearest.get("uid", -1))
			deal_direct_damage_to_enemy(nuid, 400, false, "sentry_drone")
			var n_ref: Dictionary = state.get_enemy_by_uid(nuid)
			if not n_ref.is_empty() and bool(n_ref.get("alive", false)):
				var n_dir: Vector2i = GridSystem.direction_away(state, state.player_tile, GridSystem.enemy_closest_tile(state, n_ref, state.player_tile))
				GridSystem.displace_unit_dir(state, "enemy", nuid, n_dir, 1, self)
			state.logs.append("SUMMON sentry_drone")
		elif sid == "gravity_beacon":
			for e: Dictionary in alive:
				_add_status(e.get("statuses", {}) as Dictionary, "weaken", 1, 1, false)
			state.logs.append("SUMMON gravity_beacon")
		elif sid == "spore_turret":
			var nearest_sp: Dictionary = _find_nearest_enemy(alive)
			var sp_uid: int = int(nearest_sp.get("uid", -1))
			deal_direct_damage_to_enemy(sp_uid, 350, true, "spore_turret")
			var sp_ref: Dictionary = state.get_enemy_by_uid(sp_uid)
			if not sp_ref.is_empty() and bool(sp_ref.get("alive", false)):
				_add_status(sp_ref.get("statuses", {}) as Dictionary, "corrode", 300, 2, false)
			_heal_player(100, "spore_turret")
			state.logs.append("SUMMON spore_turret")
		elif sid == "bio_hive":
			for e_bh: Dictionary in alive:
				var bh_uid: int = int(e_bh.get("uid", -1))
				deal_direct_damage_to_enemy(bh_uid, 350, true, "bio_hive")
				if bool(e_bh.get("alive", false)):
					_add_status(e_bh.get("statuses", {}) as Dictionary, "corrode", 400, 2, false)
			_heal_player(150, "bio_hive")
			state.logs.append("SUMMON bio_hive")
		elif sid == "auto_turret":
			var nearest_at: Dictionary = _find_nearest_enemy(alive)
			deal_direct_damage_to_enemy(int(nearest_at.get("uid", -1)), 300, false, "auto_turret")
			state.logs.append("SUMMON auto_turret")
		elif sid == "laser_drone":
			var nearest_ld: Dictionary = _find_nearest_enemy(alive)
			var ld_uid: int = int(nearest_ld.get("uid", -1))
			_deal_card_damage(ld_uid, 250, 50, 0, false, "universal")
			state.logs.append("SUMMON laser_drone")
		elif sid == "interceptor_drone":
			var nearest_id: Dictionary = _find_nearest_enemy(alive)
			deal_direct_damage_to_enemy(int(nearest_id.get("uid", -1)), 200, false, "interceptor_drone")
			gain_player_shield(200)
			state.logs.append("SUMMON interceptor_drone")
		elif sid == "flak_drone":
			for e_fd: Dictionary in alive:
				deal_direct_damage_to_enemy(int(e_fd.get("uid", -1)), 250, false, "flak_drone")
			state.logs.append("SUMMON flak_drone")


func _find_nearest_enemy(alive: Array[Dictionary]) -> Dictionary:
	var best: Dictionary = alive[0]
	var best_d: int = 999
	for e: Dictionary in alive:
		var d: int = GridSystem.enemy_distance_to_tile(state, e, state.player_tile)
		if d < best_d:
			best_d = d
			best = e
	return best


func draw_cards(count: int) -> int:
	var hand_cap: int = int(roundf(float(state.gd.run_config.get("hand_cap", 10))))
	var drawn: int = 0
	for _i: int in range(count):
		if state.hand.size() >= hand_cap:
			break
		if state.draw_pile.is_empty():
			if state.discard_pile.is_empty():
				break
			while not state.discard_pile.is_empty():
				var card_item: CardInstance = state.discard_pile.pop_back() as CardInstance
				state.draw_pile.append(card_item)
			state.rng.shuffle_array(state.draw_pile)
		var top: CardInstance = state.draw_pile.pop_back() as CardInstance
		state.hand.append(top)
		drawn += 1
	return drawn


func get_shift_ep_cost() -> int:
	var base_cost: int = int(roundf(float(state.gd.elements_config.get("shift_ep_cost", 1))))
	var weather: Dictionary = state.get_effective_weather_dict()
	var w_override: int = int(roundf(float(weather.get("shift_ep_cost_override", -1))))
	if w_override >= 0:
		return w_override
	if state.free_shift_this_turn:
		return 0
	if state.starter_core_id == "phase_prism" and not state.prism_free_shift_used:
		return 0
	return base_cost


func can_shift_element(target_element: String, free_override: bool = false) -> Dictionary:
	if state.result != "ongoing" or state.phase != "player":
		return { "ok": false, "reason": "not_player_phase" }
	if not state.gd.elements.has(target_element):
		return { "ok": false, "reason": "invalid_element" }
	if target_element == state.current_element:
		return { "ok": false, "reason": "same_element" }
	if not state.equipped_elements.is_empty() and not state.equipped_elements.has(target_element):
		return { "ok": false, "reason": "not_in_equipped_elements" }
	if state.locked_elements.has(target_element):
		return { "ok": false, "reason": "element_unavailable" }
	if state.element_lock_turns > 0:
		return { "ok": false, "reason": "element_locked" }
	if state.element_locked_turns > 0 and state.element_locked_ids.has(target_element):
		return { "ok": false, "reason": "element_locked" }
	var cost: int = 0 if free_override else get_shift_ep_cost()
	if state.ep < cost:
		return { "ok": false, "reason": "not_enough_ep" }
	return { "ok": true, "cost": cost }


func shift_element(target_element: String, free_override: bool = false, double_bonus: bool = false, is_auto: bool = false) -> Dictionary:
	var chk: Dictionary = can_shift_element(target_element, free_override)
	if not bool(chk.get("ok", false)):
		return chk
	var cost: int = int(chk.get("cost", 0))
	state.ep -= cost
	var weather_free: bool = int(roundf(float(state.get_effective_weather_dict().get("shift_ep_cost_override", -1)))) == 0
	if state.free_shift_this_turn and not free_override and not weather_free:
		state.free_shift_this_turn = false
	elif state.starter_core_id == "phase_prism" and not state.prism_free_shift_used and not free_override and not weather_free:
		state.prism_free_shift_used = true

	state.previous_element = state.current_element
	state.current_element = target_element
	state.shifted_this_turn = true
	state.shifts_count_this_turn += 1
	state.stats_shifts += 1

	var weather: Dictionary = state.get_effective_weather_dict()
	var w_mult: int = int(roundf(float(weather.get("phase_bonus_mult", 1))))
	var bonus_mult: int = w_mult * (2 if double_bonus else 1)
	state.phase_bonus_mult = bonus_mult
	state.phase_bonus_charges = 1

	if target_element == "kinetic":
		state.active_phase_bonus = "momentum"
		state.phase_collision_mult_pct = 200
	elif target_element == "thermal":
		state.active_phase_bonus = "flare"
		for e: Dictionary in state.get_alive_enemies():
			var sts: Dictionary = e.get("statuses", {}) as Dictionary
			if sts.has("burn"):
				var bd: Dictionary = sts["burn"] as Dictionary
				var tick_dmg: int = int(bd.get("value", 0)) * bonus_mult
				deal_direct_damage_to_enemy(int(e.get("uid", -1)), tick_dmg, true, "flare_burn_tick")
	elif target_element == "gravity":
		state.active_phase_bonus = "collapse_shift"
		for t: int in range(state.grid_size):
			var te: Dictionary = state.tile_effects[t]
			var tk: String = str(te.get("kind", ""))
			if tk == "gravity_well" or tk == "singularity_well":
				_pull_adjacent_enemies_toward(t, bonus_mult)
	elif target_element == "electromagnetic":
		# 放电：下一次电磁牌命中后引爆所有电荷
		state.active_phase_bonus = "discharge"
	elif target_element == "pressure":
		# 增压：本回合气压牌击退/拉近 +1 格、对已位移目标 +30% 伤害（整回合有效）
		state.active_phase_bonus = "pressurize"
		state.pressurize_active = true
	elif target_element == "radiation":
		# 裂变：下 1 张辐射牌命中后引爆污染（主目标无污染则改为施加 1 层）
		state.active_phase_bonus = "fission"
	elif target_element == "biochemical":
		# 增殖：下 1 张生化牌命中后按伤害回血并叠腐蚀
		state.active_phase_bonus = "proliferate"

	# Core passive: phase_prism
	if state.starter_core_id == "phase_prism" and state.prism_draw_triggers_this_turn < 2:
		state.prism_draw_triggers_this_turn += 1
		var form_cards: Array[CardInstance] = []
		for ci: CardInstance in state.hand:
			var cdef: Dictionary = state.gd.get_card(ci.card_id)
			if str(cdef.get("scope", "")) == "form":
				form_cards.append(ci)
		if not form_cards.is_empty():
			var idx: int = state.rng.randi_range(0, form_cards.size() - 1)
			var chosen: CardInstance = form_cards[idx]
			chosen.temp_cost_delta -= 1
		draw_cards(1)

	# Module: phase_capacitor
	if state.has_module("phase_capacitor") and state.phase_cap_used < 2:
		state.phase_cap_used += 1
		state.ep += 1
		draw_cards(1)

	# Weather: prism_aurora draw on shift
	var w_draw_on_shift: int = int(roundf(float(weather.get("draw_on_shift", 0))))
	if w_draw_on_shift > 0:
		draw_cards(w_draw_on_shift)

	state.logs.append("SHIFT %s->%s (cost %d, mult %d, auto=%s)" % [state.previous_element, state.current_element, cost, bonus_mult, str(is_auto)])
	state.push_visual_event({
		"type": "shift",
		"from": state.previous_element,
		"to": state.current_element,
		"bonus": state.active_phase_bonus,
		"tile": state.player_tile,
		"auto": is_auto,
	})
	state.push_visual_event({
		"type": "element_switched",
		"from": state.previous_element,
		"to": state.current_element,
		"bonus": state.active_phase_bonus,
		"tile": state.player_tile,
		"auto": is_auto,
	})
	_check_battle_end()
	return { "ok": true, "cost": cost, "phase_bonus": state.active_phase_bonus, "auto": is_auto }


func drain_visual_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ev: Dictionary in state.visual_events:
		out.append(ev)
	state.visual_events.clear()
	return out


func get_effective_card_cost(inst: CardInstance) -> int:
	var cdef: Dictionary = state.gd.get_card(inst.card_id)
	var cost: int = int(roundf(float(cdef.get("cost", 0)))) + inst.temp_cost_delta
	if inst.has_mutation("lightweight"):
		cost -= 1
	if inst.has_mutation("phase_zero") and state.shifted_this_turn:
		cost -= 1
	if state.in_overdrive:
		cost -= int(roundf(float(state.gd.run_config.get("overdrive_cost_minus", 1))))
	var scope: String = str(cdef.get("scope", "universal"))
	var elem: String = str(cdef.get("element", ""))
	if state.has_module("grav_light_core") and not state.grav_light_used and scope == "element" and elem == "gravity":
		cost -= 1
	if state.next_cost_minus > 0 and _matches_scope_filter(cdef, state.next_cost_scope_filter):
		cost -= state.next_cost_minus
	return maxi(0, cost)


func can_play_card(instance_id: int, target_info: Dictionary = {}) -> Dictionary:
	if state.result != "ongoing" or state.phase != "player":
		return { "ok": false, "reason": "not_player_phase" }
	var inst: CardInstance = state.get_card_in_hand(instance_id)
	if inst == null:
		return { "ok": false, "reason": "card_not_in_hand" }
	var cdef: Dictionary = state.gd.get_card(inst.card_id)
	var scope: String = str(cdef.get("scope", "universal"))
	var elem: String = str(cdef.get("element", ""))
	var auto_shift_elem: String = ""
	if scope == "element" and elem != state.current_element:
		var can_auto: bool = (
			state.auto_element_shift
			and not state.equipped_elements.is_empty()
			and state.equipped_elements.has(elem)
			and not state.locked_elements.has(elem)
			and state.element_lock_turns <= 0
			and not (state.element_locked_turns > 0 and state.element_locked_ids.has(elem))
		)
		if can_auto:
			auto_shift_elem = elem
		else:
			return { "ok": false, "reason": "wrong_element" }
	# 火星沙暴「视距归零」：远程攻击牌失效（近战/环境/护盾牌不受影响；磁选护目镜免疫）
	if state.sandstorm_active and not state.has_module("magnet_goggles"):
		if str(cdef.get("category", "")) == "attack" and str(cdef.get("range", "global")) != "close":
			return { "ok": false, "reason": "sandstorm_blind" }
	var cost: int = get_effective_card_cost(inst)
	# Mythic Overcap Ultimates (11-14 EP) require >=1 turn of reactor warmup; never castable on Turn 1
	if int(roundf(float(cdef.get("cost", 0)))) >= 11 and state.turn <= 1:
		return { "ok": false, "reason": "overcap_warmup_turn1" }
	if state.ep < cost:
		return { "ok": false, "reason": "not_enough_ep" }

	if bool(cdef.get("needs_target", false)):
		var range_band: String = str(cdef.get("range", "global"))
		var target_kind: String = _infer_card_target_kind(cdef)
		if target_kind == "enemy":
			var euid: int = int(target_info.get("enemy_uid", -1))
			var e: Dictionary = state.get_enemy_by_uid(euid)
			if e.is_empty() or not bool(e.get("alive", false)):
				return { "ok": false, "reason": "invalid_enemy_target" }
			if not GridSystem.is_in_range(state, range_band, int(e.get("tile", 0)), int(e.get("size_tiles", 1))):
				return { "ok": false, "reason": "out_of_range" }
		elif target_kind == "tile":
			var tidx: int = int(target_info.get("tile", -1))
			if tidx < 0 or tidx >= state.grid_size:
				return { "ok": false, "reason": "invalid_tile" }
		elif target_kind == "empty_tile":
			var etidx: int = int(target_info.get("tile", -1))
			if etidx < 0 or etidx >= state.grid_size or not state.get_entity_at_tile(etidx).is_empty():
				return { "ok": false, "reason": "tile_occupied" }
		elif target_kind == "move_tile":
			var anchor_st: Dictionary = state.player_statuses.get("anchor_self", {}) as Dictionary
			if int(anchor_st.get("turns", 0)) > 0:
				return { "ok": false, "reason": "player_anchored" }
			var mtidx: int = int(target_info.get("tile", -1))
			var mv_el: String = str(cdef.get("element", ""))
			if str(cdef.get("scope", "")) == "form":
				mv_el = state.current_element
			var max_st: int = _apply_self_move_penalty(_get_move_to_tile_max_steps(cdef), mv_el)
			if mtidx < 0 or mtidx >= state.grid_size:
				return { "ok": false, "reason": "invalid_tile" }
			if not state.get_entity_at_tile(mtidx).is_empty():
				return { "ok": false, "reason": "tile_occupied" }
			var mdist: int = GridSystem.manhattan(state, state.player_tile, mtidx)
			if mdist < 1 or mdist > max_st:
				return { "ok": false, "reason": "out_of_range" }
	return { "ok": true, "cost": cost, "auto_shift_element": auto_shift_elem }


func play_card(instance_id: int, target_info: Dictionary = {}) -> Dictionary:
	var chk: Dictionary = can_play_card(instance_id, target_info)
	if not bool(chk.get("ok", false)):
		return chk
	var inst: CardInstance = state.get_card_in_hand(instance_id)
	var cdef: Dictionary = state.gd.get_card(inst.card_id)
	var cost: int = int(chk.get("cost", 0))
	var auto_shift_el: String = str(chk.get("auto_shift_element", ""))

	# Atomic commit: pay cost and move hand -> limbo
	state.ep -= cost
	var scope: String = str(cdef.get("scope", "universal"))
	var elem: String = str(cdef.get("element", ""))
	if auto_shift_el != "" and auto_shift_el != state.current_element:
		var sh_res: Dictionary = shift_element(auto_shift_el, true, false, true)
		if bool(sh_res.get("ok", false)):
			state.stats_auto_shifts += 1
			if state.has_prosthetic_core("core_ch05_trappist_surge") and not state.core_ch05_auto_shift_triggered_this_turn:
				state.core_ch05_auto_shift_triggered_this_turn = true
				state.core_ch05_next_attack_flat_bonus += 250
				state.stats_prosthetic_core_triggers += 1
				state.logs.append("PROSTHETIC_CORE core_ch05_trappist_surge +250 NEXT_ATK")
				state.push_visual_event({
					"type": "prosthetic_core_trigger",
					"core_id": "core_ch05_trappist_surge",
					"tile": state.player_tile,
					"bonus_dmg": 250,
				})
	if state.has_module("grav_light_core") and not state.grav_light_used and scope == "element" and elem == "gravity":
		state.grav_light_used = true
	if state.next_cost_minus > 0 and _matches_scope_filter(cdef, state.next_cost_scope_filter):
		state.next_cost_minus = 0
		state.next_cost_scope_filter = ""

	state.hand.erase(inst)
	state.limbo.append(inst)
	state.stats_cards_played += 1
	state.cards_played_this_turn += 1
	if cost >= 11:
		state.stats_overcap_plays += 1
	var vfx_prof: Dictionary = cdef.get("vfx_profile", {}) as Dictionary
	if not vfx_prof.is_empty():
		state.push_visual_event({
			"type": "card_vfx",
			"card_id": inst.card_id,
			"element": state.current_element if scope != "universal" else "universal",
			"target_tile": int(target_info.get("tile", -1)),
			"target_enemy_uid": int(target_info.get("enemy_uid", -1)),
			"vfx_profile": vfx_prof,
		})

	var resolved_elem: String = state.current_element if scope != "universal" else "universal"
	if resolved_elem != "universal":
		var prev_cnt: int = int(state.played_element_counts.get(resolved_elem, 0))
		state.played_element_counts[resolved_elem] = prev_cnt + 1
		ProstheticArmSystem.check_tri_element_resonance(self)

	# Assemble FIFO op list
	var assembled: Array[Dictionary] = []
	if inst.has_mutation("overclocked"):
		assembled.append({ "op": "add_overload", "value": 2000 })

	var has_dual_op: bool = false
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var od: Dictionary = (op_raw as Dictionary).duplicate(true)
		if str(od.get("op", "")) == "dual_element_resolve":
			has_dual_op = true
		assembled.append(od)

	if scope == "form":
		var by_e: Dictionary = cdef.get("by_element", {}) as Dictionary
		if has_dual_op and state.shifted_this_turn and state.previous_element != "" and state.previous_element != state.current_element:
			var prev_branch: Dictionary = by_e.get(state.previous_element, {}) as Dictionary
			for bop_raw: Variant in (prev_branch.get("ops", []) as Array):
				assembled.append((bop_raw as Dictionary).duplicate(true))
		var cur_branch: Dictionary = by_e.get(state.current_element, {}) as Dictionary
		for cop_raw: Variant in (cur_branch.get("ops", []) as Array):
			assembled.append((cop_raw as Dictionary).duplicate(true))

	if state.is_critical() and cdef.has("critical_ops"):
		for crop_raw: Variant in (cdef.get("critical_ops", []) as Array):
			assembled.append((crop_raw as Dictionary).duplicate(true))

	var target_euid: int = int(target_info.get("enemy_uid", -1))
	if inst.has_mutation("pyro_coat") and target_euid != -1:
		assembled.append({ "op": "place_tile", "tile_id": "fire", "turns": 2, "target": "enemy_tile" })
	if inst.has_mutation("well_coat") and target_euid != -1:
		assembled.append({ "op": "place_tile", "tile_id": "gravity_well", "turns": 2, "target": "enemy_tile" })
	if inst.has_mutation("impact_boost") and target_euid != -1:
		assembled.append({ "op": "push", "value": 1, "target": "enemy" })

	if inst.has_mutation("echo"):
		var echo_copy: Array[Dictionary] = []
		for od: Dictionary in assembled:
			echo_copy.append(od.duplicate(true))
		for od2: Dictionary in echo_copy:
			assembled.append(od2)

	# Card damage multiplier from mutations & retain
	var card_mult_pct: int = 100
	if inst.has_mutation("overclocked"):
		card_mult_pct = int(floor(float(card_mult_pct * 180) / 100.0))
	if inst.has_mutation("lightweight"):
		card_mult_pct = int(floor(float(card_mult_pct * 85) / 100.0))
	if inst.has_mutation("charged_retain") and inst.retain_turns > 0:
		card_mult_pct = int(floor(float(card_mult_pct * (100 + inst.retain_turns * 40)) / 100.0))

	var ctx: Dictionary = {
		"source_card": inst,
		"card_def": cdef,
		"scope": scope,
		"element": resolved_elem,
		"target_enemy_uid": target_euid,
		"target_tile": int(target_info.get("tile", -1)),
		"player_prev_tile": state.player_tile,
		"card_dmg_mult_pct": card_mult_pct,
		"attack_consumed_buffs": false,
		"elem_card_buff_pct": _consume_next_element_buff(resolved_elem, assembled),
	}

	state.logs.append("PLAY %s (cost %d, elem %s)" % [inst.card_id, cost, resolved_elem])
	run_op_queue(assembled, ctx)

	# Weather overload_per_play (skip if cold_snap cools)
	var weather: Dictionary = state.get_effective_weather_dict()
	var w_ov: int = int(roundf(float(weather.get("overload_per_play", 0))))
	if w_ov != 0:
		add_overload(w_ov)

	# Move limbo -> exhaust or discard
	inst.retain_turns = 0
	inst.temp_cost_delta = 0
	state.limbo.erase(inst)
	if bool(cdef.get("exhaust", false)):
		state.exhaust_pile.append(inst)
	else:
		state.discard_pile.append(inst)

	# CH14 Ark Harmonic Core: playing an Overcap Mythic Ultimate resets prosthetic strike cooldown this turn!
	if (cost >= 11 or str(cdef.get("rarity", "")) == "mythic") and state.has_prosthetic_core("core_ch14_ark_harmonic"):
		state.prosthetic_strike_uses_this_turn = 0
		state.prosthetic_strike_used_this_turn = false
		state.stats_prosthetic_core_triggers += 1
		state.logs.append("PROSTHETIC_CORE core_ch14_ark_harmonic RESET_PROSTHETIC_CD")
		state.push_visual_event({
			"type": "prosthetic_core_trigger",
			"core_id": "core_ch14_ark_harmonic",
			"tile": state.player_tile,
			"reset_prosthetic": true,
		})

	_check_battle_end()
	return { "ok": true, "cost": cost }


func run_op_queue(queue: Array[Dictionary], ctx: Dictionary) -> int:
	var max_steps: int = int(roundf(float(state.gd.run_config.get("max_queue_steps", 100))))
	var steps: int = 0
	while not queue.is_empty():
		if state.player_hp <= 0:
			state.result = "defeat"
			state.phase = "defeat"
			queue.clear()
			break
		if steps >= max_steps:
			queue.clear()
			state.logs.append("TRIGGER_LOOP_CAP max=%d" % max_steps)
			break
		var op_dict: Dictionary = queue.pop_front() as Dictionary
		steps += 1
		_execute_single_op(op_dict, ctx, queue)
	return steps


func _execute_single_op(op_dict: Dictionary, ctx: Dictionary, queue: Array[Dictionary]) -> void:
	var op_name: String = str(op_dict.get("op", ""))
	var source_card: CardInstance = ctx.get("source_card") as CardInstance
	var scope: String = str(ctx.get("scope", "universal"))
	var elem: String = str(ctx.get("element", "universal"))
	var target_euid: int = int(ctx.get("target_enemy_uid", -1))

	if op_name == "loop_test":
		queue.append(op_dict.duplicate(true))
		return

	if op_name == "damage":
		var dmg_tgt_mode: String = str(op_dict.get("target", "enemy"))
		var targets: Array[Dictionary] = []
		if dmg_tgt_mode == "tile_enemy":
			var tt: int = int(ctx.get("target_tile", -1))
			if tt >= 0 and tt < state.grid_size:
				for ae_t: Dictionary in state.get_alive_enemies():
					if GridSystem.enemy_footprint(state, ae_t).has(tt):
						targets.append(ae_t)
						break
		else:
			targets = _resolve_enemy_targets(dmg_tgt_mode, target_euid)
		var hits: int = maxi(1, int(roundf(float(op_dict.get("hits", 1)))))
		# CH08 风带连击：本回合每自身位移 1 次额外 +1 段（上限 max_extra_hits）
		var per_mv_hits: int = int(roundf(float(op_dict.get("extra_hits_per_self_move", 0))))
		if per_mv_hits > 0 and state.self_moves_this_turn > 0:
			var max_ex_hits: int = int(roundf(float(op_dict.get("max_extra_hits", 3))))
			var bonus_hits: int = mini(max_ex_hits, state.self_moves_this_turn * per_mv_hits)
			hits += bonus_hits
			state.logs.append("GALE_COMBO_HITS +%d (moves=%d)" % [bonus_hits, state.self_moves_this_turn])
		# CH11 潮汐索：本回合每有敌方被位移 1 次额外 +1 段（上限 max_extra_hits）
		var per_ed_hits: int = int(roundf(float(op_dict.get("extra_hits_per_enemy_displaced", 0))))
		if per_ed_hits > 0 and state.enemies_displaced_this_turn > 0:
			var max_ed_hits: int = int(roundf(float(op_dict.get("max_extra_hits", 2))))
			var ed_bonus: int = mini(max_ed_hits, state.enemies_displaced_this_turn * per_ed_hits)
			hits += ed_bonus
			state.logs.append("TIDAL_LASH_HITS +%d (displaced=%d)" % [ed_bonus, state.enemies_displaced_this_turn])
		var base_dmg: int = int(roundf(float(op_dict.get("value", 0))))
		if op_dict.has("if_on_fire_value"):
			var check_t: int = int(ctx.get("target_tile", -1))
			if check_t < 0 and not targets.is_empty():
				check_t = int(targets[0].get("tile", -1))
			if check_t >= 0 and check_t < state.tile_effects.size():
				var chk_kind: String = str(state.tile_effects[check_t].get("kind", ""))
				if chk_kind == "fire" or chk_kind == "lava":
					base_dmg = int(roundf(float(op_dict.get("if_on_fire_value", base_dmg))))
		var per_elem_bonus: int = int(roundf(float(op_dict.get("bonus_per_element_played", 0))))
		if per_elem_bonus > 0 and elem != "universal":
			var played_n: int = maxi(0, int(state.played_element_counts.get(elem, 1)) - 1)
			base_dmg += per_elem_bonus * played_n
		var per_tile_disp: int = int(roundf(float(op_dict.get("bonus_per_tile_displaced", 0))))
		if per_tile_disp > 0 and state.tiles_displaced_this_turn > 0:
			base_dmg += per_tile_disp * mini(12, state.tiles_displaced_this_turn)
		var per_summon_bonus: int = int(roundf(float(op_dict.get("bonus_per_summon", 0))))
		if per_summon_bonus > 0 and not state.summons.is_empty():
			base_dmg += per_summon_bonus * state.summons.size()

		var preserve_buff: bool = bool(op_dict.get("preserve_next_dmg_buff", false))
		var consume_buff: bool = (not preserve_buff) and (not bool(ctx.get("attack_consumed_buffs", false)))
		if consume_buff and state.core_ch05_next_attack_flat_bonus > 0:
			base_dmg += state.core_ch05_next_attack_flat_bonus
			state.core_ch05_next_attack_flat_bonus = 0
		var buff_pct: int = 100
		if consume_buff and state.next_damage_bonus_pct > 0 and _matches_scope_filter(ctx.get("card_def", {}) as Dictionary, state.next_damage_scope_filter):
			buff_pct += state.next_damage_bonus_pct
			state.next_damage_bonus_pct = 0
			state.next_damage_scope_filter = ""
		var ignore_sh: bool = bool(op_dict.get("ignore_shield", false))
		# CH07 重压：自身过载达到阈值（临界过载）时无视护盾
		if op_dict.has("ignore_shield_if_overload_pct"):
			var ov_cap: int = maxi(1, int(roundf(float(state.gd.run_config.get("overload_max", 10000)))))
			var ov_need: int = int(roundf(float(op_dict.get("ignore_shield_if_overload_pct", 60))))
			if state.overload * 100 >= ov_cap * ov_need:
				ignore_sh = true
				state.logs.append("HEAVY_PRESS_PIERCE overload=%d" % state.overload)
		if state.active_phase_bonus == "collapse_shift" and state.phase_bonus_charges > 0 and scope != "universal":
			ignore_sh = true
			state.phase_bonus_charges -= 1
			state.active_phase_bonus = ""
		var flare_fire: bool = false
		if state.active_phase_bonus == "flare" and state.phase_bonus_charges > 0 and scope != "universal":
			flare_fire = true
			state.phase_bonus_charges -= 1
			state.active_phase_bonus = ""
		# 电磁：强起电（命中叠电荷）+ 放电（相变红利引爆全部电荷）
		var em_discharge: bool = false
		if state.active_phase_bonus == "discharge" and state.phase_bonus_charges > 0 and scope != "universal" and elem == "electromagnetic":
			em_discharge = true
			state.phase_bonus_charges -= 1
			state.active_phase_bonus = ""
		var em_trait: Dictionary = {}
		if elem == "electromagnetic":
			em_trait = state.gd.get_element(elem).get("trait", {}) as Dictionary
		# 辐射：裂变（相变红利引爆污染 / 主目标无污染则施加 1 层）
		var rad_fission: bool = false
		if state.active_phase_bonus == "fission" and state.phase_bonus_charges > 0 and scope != "universal" and elem == "radiation":
			rad_fission = true
			state.phase_bonus_charges -= 1
			state.active_phase_bonus = ""
		# 生化：增殖（相变红利按伤害回血 + 叠腐蚀）
		var bio_prolif: bool = false
		if state.active_phase_bonus == "proliferate" and state.phase_bonus_charges > 0 and scope != "universal" and elem == "biochemical":
			bio_prolif = true
			state.phase_bonus_charges -= 1
			state.active_phase_bonus = ""
		# 吸血：按实际造成的生命伤害回复（生物循环模块与超频深蓝洋面：生化牌吸血额外 +15%）
		var lifesteal_pct: int = maxi(0, int(roundf(float(op_dict.get("lifesteal_pct", 0)))))
		var bonus_ls_vuln_pct: int = maxi(0, int(roundf(float(op_dict.get("bonus_lifesteal_if_vulnerable_pct", 0)))))
		if lifesteal_pct > 0 and elem == "biochemical":
			if state.has_module("bio_loop"):
				lifesteal_pct += _module_effect_value("bio_loop", 15)
			var w_bio_ls: int = int(roundf(float(state.get_effective_weather_dict().get("biochemical_lifesteal_bonus_pct", 0))))
			if w_bio_ls > 0:
				lifesteal_pct += w_bio_ls
		var total_vuln_hp_dmg: int = 0
		# 气压：压缩腔（pressure_boost）+ 增压（对已位移目标）
		var pr_boost_pct: int = 0
		var pr_displaced_pct: int = 0
		if elem == "pressure":
			var pb_st: Dictionary = state.player_statuses.get("pressure_boost", {}) as Dictionary
			if int(pb_st.get("turns", 0)) > 0:
				pr_boost_pct = maxi(0, int(pb_st.get("value", 30)))
			if state.pressurize_active:
				var pr_ps: Dictionary = state.gd.get_element("pressure").get("phase_shift", {}) as Dictionary
				pr_displaced_pct = int(roundf(float(pr_ps.get("displaced_dmg_pct", 30))))
		var elem_card_buff: int = int(ctx.get("elem_card_buff_pct", 0))
		var total_hp_dmg: int = 0
		var hit_targets: Array[Dictionary] = []
		ctx["attack_consumed_buffs"] = true

		for e: Dictionary in targets:
			for _h: int in range(hits):
				if not bool(e.get("alive", false)):
					break
				var eid_uid: int = int(e.get("uid", -1))
				var local_base: int = base_dmg
				if op_dict.has("bonus_if_in_well_flat") and GridSystem.is_enemy_in_well(state, e):
					local_base += int(roundf(float(op_dict.get("bonus_if_in_well_flat", 0))))
				if op_dict.has("bonus_target_shield_pct"):
					var sh_pct_b: int = maxi(0, int(roundf(float(op_dict.get("bonus_target_shield_pct", 0)))))
					var cur_esh: int = maxi(0, int(e.get("shield", 0)))
					if sh_pct_b > 0 and cur_esh > 0:
						local_base += int(floor(float(cur_esh * sh_pct_b) / 100.0))
				var sts: Dictionary = e.get("statuses", {}) as Dictionary
				var cond_pct: int = 100
				if op_dict.has("bonus_if_burning_pct") and sts.has("burn"):
					cond_pct += int(roundf(float(op_dict.get("bonus_if_burning_pct", 0))))
				if op_dict.has("bonus_if_no_shield_pct") and int(e.get("shield", 0)) <= 0:
					cond_pct += int(roundf(float(op_dict.get("bonus_if_no_shield_pct", 0))))
				if op_dict.has("bonus_if_displaced_pct") and bool(e.get("displaced_this_turn", false)):
					cond_pct += int(roundf(float(op_dict.get("bonus_if_displaced_pct", 0))))
				if op_dict.has("bonus_if_displaced_or_hazard_pct") and (bool(e.get("displaced_this_turn", false)) or GridSystem.is_enemy_adjacent_to_debris_or_obstacle(state, e)):
					cond_pct += int(roundf(float(op_dict.get("bonus_if_displaced_or_hazard_pct", 0))))
				if op_dict.has("bonus_if_in_well_pct") and GridSystem.is_enemy_in_well(state, e):
					cond_pct += int(roundf(float(op_dict.get("bonus_if_in_well_pct", 0))))
				if op_dict.has("bonus_if_shield_or_in_well_pct") and (int(e.get("shield", 0)) > 0 or GridSystem.is_enemy_in_well(state, e)):
					cond_pct += int(roundf(float(op_dict.get("bonus_if_shield_or_in_well_pct", 0))))
				if op_dict.has("bonus_if_polluted_pct") and pollution_stacks(e) > 0:
					cond_pct += int(roundf(float(op_dict.get("bonus_if_polluted_pct", 0))))
				if op_dict.has("bonus_if_vulnerable_pct") and sts.has("vulnerable"):
					cond_pct += int(roundf(float(op_dict.get("bonus_if_vulnerable_pct", 0))))
				if op_dict.has("bonus_if_cold_weather_or_weaken_pct"):
					var is_cold_w: bool = (
						state.current_weather_id == "cold_shore"
						or state.current_weather_id == "cold_snap"
						or state.current_weather_id == "eternal_frost"
						or state.weather_overclock_id == "hyper_cold_shore"
						or state.weather_overclock_id == "absolute_zero"
						or state.weather_overclock_id == "hyper_eternal_frost"
					)
					if is_cold_w or sts.has("weaken") or sts.has("chill"):
						cond_pct += int(roundf(float(op_dict.get("bonus_if_cold_weather_or_weaken_pct", 0))))
				var near_fire_tile: int = -1
				if op_dict.has("bonus_if_near_fire_pct"):
					near_fire_tile = _find_enemy_near_fire_tile(e)
					if near_fire_tile >= 0:
						cond_pct += int(roundf(float(op_dict.get("bonus_if_near_fire_pct", 0))))
				# 比邻星 b 昼夜半场：处于永昼区的目标受辐射/热能伤害 +30%
				if state.day_night_zones and (elem == "radiation" or elem == "thermal") and state.is_tile_in_day_zone(int(e.get("tile", 0))):
					cond_pct += 30
				# 贴脸压制是【动能】的元素特质，不是每张伤害牌自带的常驻规则：
				# 只有当前结算元素为 kinetic（主元素切到动能时的形态牌 / 动能专属牌）才生效。
				if elem == "kinetic":
					var k_trait: Dictionary = state.gd.get_element(elem).get("trait", {}) as Dictionary
					var close_bonus: int = int(roundf(float(k_trait.get("close_bonus_pct", 0))))
					if close_bonus > 0:
						var close_decay: int = int(roundf(float(k_trait.get("close_bonus_decay_pct", close_bonus))))
						var close_dist: int = GridSystem.enemy_distance_to_tile(state, e, state.player_tile)
						var close_extra: int = close_bonus - maxi(0, close_dist - 1) * close_decay
						if close_extra > 0:
							cond_pct += close_extra
				# 电磁「强起电」：目标每层电荷，受到的电磁伤害 +charge_dmg_pct%
				var had_charge_pre: bool = false
				var csts_pre: Dictionary = e.get("statuses", {}) as Dictionary
				if csts_pre.has("charge") and int((csts_pre["charge"] as Dictionary).get("value", 0)) > 0:
					had_charge_pre = true
					if op_dict.has("bonus_if_charged_pct"):
						cond_pct += int(roundf(float(op_dict.get("bonus_if_charged_pct", 0))))
				if elem == "electromagnetic" and GridSystem.is_enemy_in_tile_kind(state, e, "charged_field"):
					var cf_vuln: int = int(roundf(float(state.gd.get_tile("charged_field").get("em_vuln_pct", 20))))
					cond_pct += cf_vuln
				if elem == "electromagnetic" and state.em_surge_dmg_pct > 0:
					cond_pct += state.em_surge_dmg_pct
				if elem == "electromagnetic" and int(em_trait.get("charge_dmg_pct", 0)) > 0:
					var csts_now: Dictionary = e.get("statuses", {}) as Dictionary
					if csts_now.has("charge"):
						# 元素树「静电感度」：每层电荷加成 +100 个百分点
						var ch_pct: int = int(em_trait.get("charge_dmg_pct", 30))
						if state.has_skill("static_sensitivity"):
							ch_pct += 100
						cond_pct += int((csts_now["charge"] as Dictionary).get("value", 0)) * ch_pct
				if had_charge_pre:
					ctx["_em_hit_charged"] = true
				# 元素树「脉冲炮」：所有电磁牌伤害 +20%
				if elem == "electromagnetic" and state.has_skill("pulse_cannon"):
					cond_pct += 20
				# 气压：压缩腔 +30%；增压状态下对本回合已被位移的目标 +30%
				cond_pct += pr_boost_pct
				if pr_displaced_pct > 0 and bool(e.get("displaced_this_turn", false)):
					cond_pct += pr_displaced_pct
				# 下 N 张指定元素牌增伤（高压罐）
				cond_pct += elem_card_buff
				# 尘暴星象：命中型（攻击牌）伤害按 weather.attack_damage_pct 折算
				if str((ctx.get("card_def", {}) as Dictionary).get("category", "")) == "attack":
					var w_atk_pct: int = int(roundf(float(state.get_effective_weather_dict().get("attack_damage_pct", 100))))
					if w_atk_pct != 100:
						cond_pct = int(floor(float(cond_pct * w_atk_pct) / 100.0))
				var card_m: int = int(ctx.get("card_dmg_mult_pct", 100))
				var final_dmg: int = compute_damage(e, local_base, scope, elem, buff_pct, cond_pct, card_m)
				var had_vuln_pre: bool = sts.has("vulnerable")
				var hp_dealt: int = _deal_card_damage(eid_uid, final_dmg, int(roundf(float(op_dict.get("pierce_pct", 0)))), 0, ignore_sh, elem)
				total_hp_dmg += hp_dealt
				# CH13 逆熵脉冲双轨打断（途径 A）：直接击碎 Boss 相位换体蓄力并附加眩晕 1 回合
				if bool(op_dict.get("interrupt_channel", false)) and bool(e.get("alive", false)):
					var ic_sts: Dictionary = e.get("statuses", {}) as Dictionary
					if ic_sts.has("channel_transfer"):
						ic_sts.erase("channel_transfer")
						e["shield"] = 0
						_add_status(ic_sts, "stun", 1, 1, false)
						e["statuses"] = ic_sts
						state.logs.append("CHANNEL_TRANSFER_INTERRUPTED_PULSE %s" % str(e.get("enemy_id", "")))
						state.push_visual_event({
							"type": "channel_interrupt",
							"uid": eid_uid,
							"tile": int(e.get("tile", 0)),
							"by_pulse": true,
						})
				if had_vuln_pre:
					total_vuln_hp_dmg += hp_dealt
				if not hit_targets.has(e):
					hit_targets.append(e)
				# CH10 蒸汽爆：消耗目标脚下/相邻火格并向目标周围 1 格溅射蒸汽伤
				var steam_splash: int = int(roundf(float(op_dict.get("steam_splash_dmg", 0))))
				if near_fire_tile >= 0 and steam_splash > 0:
					state.tile_effects[near_fire_tile] = {}
					state.logs.append("STEAM_BURST_CONSUME_FIRE %d" % near_fire_tile)
					state.push_visual_event({
						"type": "steam_burst",
						"tile": near_fire_tile,
						"amount": steam_splash,
					})
					for other_s: Dictionary in state.get_alive_enemies():
						if int(other_s.get("uid", -1)) == eid_uid:
							continue
						if GridSystem.enemy_pair_distance(state, e, other_s) <= 1:
							deal_direct_damage_to_enemy(int(other_s.get("uid", -1)), steam_splash, false, "steam_splash")
				# 电磁「强起电」：命中后叠电荷（上限 charge_max）
				if elem == "electromagnetic" and bool(e.get("alive", false)) and int(em_trait.get("charge_on_hit", 0)) > 0:
					var ch_sts: Dictionary = e.get("statuses", {}) as Dictionary
					var ch_add: int = int(em_trait.get("charge_on_hit", 1))
					var ch_max: int = int(em_trait.get("charge_max", 4))
					var ch_turns: int = int(em_trait.get("charge_turns", 4))
					_add_status(ch_sts, "charge", ch_add, ch_turns, true)
					var ch_cur: Dictionary = ch_sts.get("charge", {}) as Dictionary
					ch_cur["value"] = mini(ch_max, int(ch_cur.get("value", 0)))
					# 元素树「静电链」：相邻 1 格内的敌人也叠 1 层电荷
					if state.has_skill("static_chain"):
						for other_e: Dictionary in state.get_alive_enemies():
							if int(other_e.get("uid", -1)) == eid_uid or not bool(other_e.get("alive", false)):
								continue
							if GridSystem.enemy_pair_distance(state, e, other_e) <= 1:
								var o_sts: Dictionary = other_e.get("statuses", {}) as Dictionary
								_add_status(o_sts, "charge", 1, ch_turns, true)
								var o_cur: Dictionary = o_sts.get("charge", {}) as Dictionary
								o_cur["value"] = mini(ch_max, int(o_cur.get("value", 0)))
			if flare_fire and bool(e.get("alive", false)):
				GridSystem.place_tile(state, int(e.get("tile", 0)), "fire", 2, self, true)
		# CH06 离子风暴 / 超导线圈：电磁连锁弹射
		var chain_total: int = 0
		var chain_dmg_val: int = int(roundf(float(op_dict.get("chain_dmg", 250))))
		var base_chain: int = int(roundf(float(op_dict.get("chain_count", 0))))
		var chain_needs_charge: bool = op_dict.has("bonus_if_charged_pct")
		if base_chain > 0 and (not chain_needs_charge or bool(ctx.get("_em_hit_charged", false))):
			chain_total += base_chain
		if elem == "electromagnetic" and (state.em_surge_dmg_pct > 0 or state.em_surge_extra_chain > 0):
			chain_total += state.em_surge_extra_chain
			chain_dmg_val = maxi(chain_dmg_val, state.em_surge_chain_dmg)
			state.em_surge_dmg_pct = 0
			state.em_surge_extra_chain = 0
			state.em_surge_chain_dmg = 250
		if chain_total > 0 and chain_dmg_val > 0:
			for _ci_idx: int in range(chain_total):
				var alive_pool: Array[Dictionary] = state.get_alive_enemies()
				if alive_pool.is_empty():
					break
				var picked: Dictionary = alive_pool[state.rng.randi_range(0, alive_pool.size() - 1)]
				deal_direct_damage_to_enemy(int(picked.get("uid", -1)), chain_dmg_val, false, "em_chain")
		if em_discharge:
			# 放电：所有带电荷的敌人受 150×层数 伤害，然后电荷清空
			var dis_per_stack: int = int(roundf(float((state.gd.get_element("electromagnetic").get("phase_shift", {}) as Dictionary).get("discharge_dmg_per_stack", 150))))
			for e2: Dictionary in state.get_alive_enemies():
				var s2: Dictionary = e2.get("statuses", {}) as Dictionary
				if not s2.has("charge"):
					continue
				var stacks: int = int((s2["charge"] as Dictionary).get("value", 0))
				if stacks > 0:
					deal_direct_damage_to_enemy(int(e2.get("uid", -1)), stacks * dis_per_stack, false, "discharge")
				s2.erase("charge")
		if rad_fission:
			_resolve_fission(hit_targets, target_euid)
		if (lifesteal_pct > 0 or bonus_ls_vuln_pct > 0) and total_hp_dmg > 0:
			var ls_heal: int = int(floor(float(total_hp_dmg * lifesteal_pct + total_vuln_hp_dmg * bonus_ls_vuln_pct) / 100.0))
			var _ls_over: int = _heal_player(ls_heal, "lifesteal")
		if bio_prolif:
			_resolve_proliferate(hit_targets, total_hp_dmg)
		return

	if op_name == "shield":
		gain_player_shield(int(roundf(float(op_dict.get("value", 0)))))
		return

	if op_name == "dodge":
		state.player_dodge = mini(1, state.player_dodge + int(roundf(float(op_dict.get("value", 1)))))
		return

	if op_name == "heal":
		if op_dict.has("percent"):
			var pct: int = int(roundf(float(op_dict.get("percent", 0))))
			state.player_hp = mini(state.player_max_hp, state.player_hp + int(floor(float(state.player_max_hp * pct) / 100.0)))
		else:
			state.player_hp = mini(state.player_max_hp, state.player_hp + int(roundf(float(op_dict.get("value", 0)))))
		return

	if op_name == "gain_ep":
		if op_dict.has("if_weather_in"):
			var allowed_w: Array = op_dict.get("if_weather_in", []) as Array
			var cur_w_id: String = state.current_weather_id
			var cur_w_def: Dictionary = state.gd.get_weather(cur_w_id) if state.gd != null else {}
			var base_w_id: String = str(cur_w_def.get("base_id", cur_w_id))
			var matched_w: bool = false
			for aw_raw: Variant in allowed_w:
				var aws: String = str(aw_raw)
				if cur_w_id == aws or base_w_id == aws:
					matched_w = true
					break
			if not matched_w:
				return
		state.ep += int(roundf(float(op_dict.get("value", 0))))
		return

	if op_name == "draw":
		draw_cards(int(roundf(float(op_dict.get("value", 0)))))
		return

	if op_name == "next_cost_minus":
		state.next_cost_minus += int(roundf(float(op_dict.get("value", 0))))
		state.next_cost_scope_filter = str(op_dict.get("scope_filter", "any"))
		return

	if op_name == "next_damage_bonus_pct":
		state.next_damage_bonus_pct += int(roundf(float(op_dict.get("value", 0))))
		state.next_damage_scope_filter = str(op_dict.get("scope_filter", "any"))
		return

	# 下 N 张指定元素牌伤害 +X%（缺省元素 = 本牌结算元素）；只在打出带伤害的同元素牌时消耗 1 层
	if op_name == "next_element_dmg_pct":
		var nb_el: String = str(op_dict.get("element", ""))
		if nb_el == "":
			nb_el = elem if elem != "universal" else state.current_element
		var nb_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
		var nb_ch: int = maxi(1, int(roundf(float(op_dict.get("charges", 1)))))
		if state.next_element_dmg_charges > 0 and state.next_element_dmg_elem == nb_el:
			state.next_element_dmg_pct = maxi(state.next_element_dmg_pct, nb_val)
			state.next_element_dmg_charges += nb_ch
		else:
			state.next_element_dmg_elem = nb_el
			state.next_element_dmg_pct = nb_val
			state.next_element_dmg_charges = nb_ch
		state.logs.append("NEXT_ELEMENT_DMG %s +%d%% x%d" % [nb_el, state.next_element_dmg_pct, state.next_element_dmg_charges])
		return

	if op_name == "capacitor_arm":
		state.capacitor_turns = int(roundf(float(op_dict.get("turns", 2))))
		state.capacitor_bonus_pct = int(roundf(float(op_dict.get("bonus_pct", 100))))
		return

	if op_name == "em_surge":
		state.em_surge_dmg_pct = maxi(state.em_surge_dmg_pct, int(roundf(float(op_dict.get("dmg_bonus_pct", 50)))))
		state.em_surge_extra_chain += int(roundf(float(op_dict.get("extra_chain", 2))))
		state.em_surge_chain_dmg = maxi(50, int(roundf(float(op_dict.get("chain_dmg", 250)))))
		state.logs.append("EM_SURGE +%d%% chain+%d" % [state.em_surge_dmg_pct, state.em_surge_extra_chain])
		return

	if op_name == "add_overload":
		add_overload(int(roundf(float(op_dict.get("value", 0)))))
		return

	if op_name == "vent_overload":
		var mode: String = str(op_dict.get("mode", "shield"))
		var ratio: int = int(roundf(float(op_dict.get("ratio_pct", 25))))
		var amt: int = int(floor(float(state.overload * ratio) / 100.0))
		# clear_pct：清除当前过载的百分比（缺省 100 = 旧行为，全部清空；泄压阀用 30）
		var clear_pct: int = clampi(int(roundf(float(op_dict.get("clear_pct", 100)))), 0, 100)
		if clear_pct >= 100:
			state.overload = 0
		else:
			state.overload = maxi(0, state.overload - int(floor(float(state.overload * clear_pct) / 100.0)))
		if mode == "shield":
			gain_player_shield(amt)
		elif mode == "damage":
			var te: Dictionary = state.get_enemy_by_uid(target_euid)
			if not te.is_empty() and bool(te.get("alive", false)) and amt > 0:
				deal_calculated_damage_to_enemy(target_euid, amt, 0, 0, false, "universal")
		elif mode == "ep":
			state.ep += amt
		return

	if op_name == "self_damage":
		_apply_self_damage(int(roundf(float(op_dict.get("value", 0)))), bool(op_dict.get("ignore_shield", true)))
		return

	if op_name == "shift_element":
		var target_el: String = str(op_dict.get("element", "next"))
		if target_el == "next":
			# 跳过尚未发布的后续章节元素，保持旧 4 系轮换顺序不变
			var order: Array[String] = state.gd.element_order
			var cur_idx: int = order.find(state.current_element)
			target_el = order[(cur_idx + 1) % order.size()]
			for step_i: int in range(1, order.size() + 1):
				var cand: String = order[(cur_idx + step_i) % order.size()]
				if not state.unreleased_elements.has(cand):
					target_el = cand
					break
		shift_element(target_el, bool(op_dict.get("free", false)), bool(op_dict.get("double_bonus", false)))
		return

	if op_name == "dual_element_resolve":
		# Handled during op assembly in play_card
		return

	if op_name == "move_self":
		var d: int = int(roundf(float(op_dict.get("delta", 0))))
		if d != 0:
			var mv_dir: Vector2i = _resolve_move_self_dir(str(op_dict.get("direction", "")), d)
			var mv_steps: int = _apply_self_move_penalty(absi(d), elem)
			var moved: int = GridSystem.displace_unit_dir(state, "player", 0, mv_dir, mv_steps, self, 0, source_card, false, true)
			if moved > 0:
				state.self_moves_this_turn += 1
				if state.has_module("thruster_boots"):
					gain_player_shield(300)
				_apply_high_g_move_overload(elem)
		return

	if op_name == "free_shift":
		# CH08 极光冲刺：本回合下次切换主元素 0 EP
		state.free_shift_this_turn = true
		state.logs.append("FREE_SHIFT_ARMED")
		state.push_visual_event({ "type": "aurora_shimmer", "tile": state.player_tile })
		return

	if op_name == "deep_well":
		# CH07 深重力井：目标格铺重力井（已有重力井/奇点井则升阶为更持久的奇点井）
		var dw_t: int = int(ctx.get("target_tile", -1))
		if dw_t < 0 or dw_t >= state.grid_size:
			return
		var dw_kind: String = str(state.tile_effects[dw_t].get("kind", ""))
		var dw_turns: int = maxi(1, int(roundf(float(op_dict.get("turns", 3)))))
		if dw_kind == "gravity_well" or dw_kind == "singularity_well":
			var up_turns: int = maxi(dw_turns, int(roundf(float(op_dict.get("upgrade_turns", 4)))))
			GridSystem.place_tile(state, dw_t, "singularity_well", up_turns, self, true)
			var sw_te: Dictionary = state.tile_effects[dw_t]
			sw_te["turns"] = maxi(int(sw_te.get("turns", 1)), up_turns)
			state.logs.append("DEEP_WELL_UPGRADE %d singularity_well (%dt)" % [dw_t, up_turns])
			state.push_visual_event({ "type": "tile_place", "tile": dw_t, "tile_id": "singularity_well", "upgraded": true })
		else:
			GridSystem.place_tile(state, dw_t, str(op_dict.get("tile_id", "gravity_well")), dw_turns, self, true)
			state.logs.append("DEEP_WELL %d (%dt)" % [dw_t, dw_turns])
		return

	if op_name == "long_gate":
		# CH11 长门：在目标敌方脚下铺 gravity_well 3 回合；单格敌且场上已有其他空重力井时换位砸井，否则拉近 2 格（兼容 2-tile Boss）；并叠 1 层坍缩
		var lg_targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
		var lg_tile_id: String = str(op_dict.get("tile_id", "gravity_well"))
		var lg_turns: int = maxi(1, int(roundf(float(op_dict.get("turns", 3)))))
		var lg_pull: int = maxi(1, int(roundf(float(op_dict.get("pull_steps", 2)))))
		var lg_col: int = maxi(1, int(roundf(float(op_dict.get("collapse_stacks", 1)))))
		if lg_targets.is_empty():
			var fallback_t: int = int(ctx.get("target_tile", -1))
			if fallback_t >= 0 and fallback_t < state.grid_size:
				GridSystem.place_tile(state, fallback_t, lg_tile_id, lg_turns, self, true)
				state.logs.append("LONG_GATE_TILE %d (%dt)" % [fallback_t, lg_turns])
				state.push_visual_event({ "type": "gate_warp", "tile": fallback_t })
			return
		for lg_e: Dictionary in lg_targets:
			if not bool(lg_e.get("alive", false)):
				continue
			var lg_uid: int = int(lg_e.get("uid", -1))
			var orig_t: int = int(lg_e.get("tile", -1))
			var sz_t: int = int(lg_e.get("size_tiles", 1))
			# 先寻找场上其他已存在且空置的重力井/奇点井，供单格敌换位砸井
			var swap_well: int = -1
			var best_d: int = 999
			if sz_t == 1 and orig_t >= 0:
				for wt: int in range(state.grid_size):
					if wt == orig_t:
						continue
					var wk: String = str(state.tile_effects[wt].get("kind", ""))
					if wk != "gravity_well" and wk != "singularity_well":
						continue
					if not state.get_entity_at_tile(wt).is_empty():
						continue
					var d_wt: int = GridSystem.manhattan(state, orig_t, wt)
					if d_wt < best_d:
						best_d = d_wt
						swap_well = wt
			if orig_t >= 0 and orig_t < state.grid_size:
				GridSystem.place_tile(state, orig_t, lg_tile_id, lg_turns, self, true)
			var lg_sts: Dictionary = lg_e.get("statuses", {}) as Dictionary
			var is_anc: bool = lg_sts.has("anchored") and int((lg_sts["anchored"] as Dictionary).get("turns", 0)) > 0
			if not is_anc:
				if swap_well >= 0 and sz_t == 1:
					lg_e["tile"] = swap_well
					lg_e["displaced_this_turn"] = true
					state.enemies_displaced_this_turn += 1
					state.logs.append("LONG_GATE_SWAP enemy:%d %d->%d" % [lg_uid, orig_t, swap_well])
					state.push_visual_event({ "type": "move", "kind": "enemy", "uid": lg_uid, "from_tile": orig_t, "to_tile": swap_well })
					state.push_visual_event({ "type": "gate_warp", "uid": lg_uid, "from_tile": orig_t, "tile": swap_well })
				else:
					var near_e: int = GridSystem.enemy_closest_tile(state, lg_e, state.player_tile)
					var pull_dir: Vector2i = GridSystem.direction_toward(state, near_e, state.player_tile)
					if pull_dir != GridSystem.DIR_NONE:
						GridSystem.displace_unit_dir(state, "enemy", lg_uid, pull_dir, lg_pull, self, 0, source_card, true)
					state.logs.append("LONG_GATE_PULL enemy:%d %d->%d" % [lg_uid, orig_t, int(lg_e.get("tile", orig_t))])
					state.push_visual_event({ "type": "gate_warp", "uid": lg_uid, "from_tile": orig_t, "tile": int(lg_e.get("tile", orig_t)) })
			if bool(lg_e.get("alive", false)):
				var c_sts: Dictionary = lg_e.get("statuses", {}) as Dictionary
				_add_status(c_sts, "collapse", lg_col, 99, true)
				var col_d: Dictionary = c_sts["collapse"] as Dictionary
				col_d["value"] = mini(4, int(col_d.get("value", 1)))
				lg_e["statuses"] = c_sts
		return

	if op_name == "move_to_tile":
		var anchor_st2: Dictionary = state.player_statuses.get("anchor_self", {}) as Dictionary
		if int(anchor_st2.get("turns", 0)) > 0:
			state.logs.append("PLAYER_ANCHORED")
			return
		var dest_t: int = int(ctx.get("target_tile", -1))
		var max_st2: int = maxi(1, int(roundf(float(op_dict.get("max_steps", 2)))))
		if dest_t < 0 or dest_t >= state.grid_size or not state.get_entity_at_tile(dest_t).is_empty():
			return
		max_st2 = _apply_self_move_penalty(max_st2, elem)
		var step_d: int = GridSystem.manhattan(state, state.player_tile, dest_t)
		if step_d < 1 or step_d > max_st2:
			return
		_apply_high_g_move_overload(elem)
		var old_pt: int = state.player_tile
		var alive_pre: Array[Dictionary] = state.get_alive_enemies()
		var old_min_d: int = 999
		for ae: Dictionary in alive_pre:
			old_min_d = mini(old_min_d, GridSystem.enemy_distance_to_tile(state, ae, old_pt))
		state.player_tile = dest_t
		state.self_moves_this_turn += 1
		state.tiles_displaced_this_turn += step_d
		state.logs.append("MOVE_TO_TILE %d->%d" % [old_pt, dest_t])
		state.push_visual_event({ "type": "move", "kind": "player", "uid": 0, "from_tile": old_pt, "to_tile": dest_t })
		if state.has_module("thruster_boots"):
			gain_player_shield(300)
		var fwd_pct: int = int(roundf(float(op_dict.get("forward_bonus_dmg_pct", 0))))
		if fwd_pct > 0 and not alive_pre.is_empty():
			var new_min_d: int = 999
			for ae2: Dictionary in alive_pre:
				new_min_d = mini(new_min_d, GridSystem.enemy_distance_to_tile(state, ae2, dest_t))
			if new_min_d < old_min_d:
				state.next_damage_bonus_pct += fwd_pct
				state.next_damage_scope_filter = "any"
				state.logs.append("FORWARD_ADVANCE +%d%%" % fwd_pct)
				state.push_visual_event({ "type": "forward_bonus", "tile": dest_t, "pct": fwd_pct })
		return

	if op_name == "push" or op_name == "pull":
		var is_pull: bool = (op_name == "pull")
		var base_dist: int = int(roundf(float(op_dict.get("value", 1))))
		var weather: Dictionary = state.get_effective_weather_dict()
		var disp_mult: int = maxi(1, int(roundf(float(weather.get("displacement_mult", 1)))))
		var dist: int = base_dist * disp_mult
		if state.active_phase_bonus == "momentum" and state.phase_bonus_charges > 0:
			dist += state.phase_bonus_mult
			state.phase_bonus_charges -= 1
			state.active_phase_bonus = ""
		dist += _pressure_displacement_bonus(elem)
		# CH07 高重压境 / CH09 全海洋浮台：敌方被推/拉格数 -N（最低 0；生化牌在全海洋浮台豁免）
		var disp_pen: int = get_displacement_penalty(elem)
		if disp_pen > 0:
			dist = maxi(0, dist - disp_pen)
			state.logs.append("HIGH_G_DISPLACE_PENALTY -%d -> %d" % [disp_pen, dist])
			if dist <= 0:
				state.push_visual_event({ "type": "high_g_resist", "tile": state.player_tile })
				return
		var targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
		var forced_dir: Vector2i = GridSystem.direction_from_name(str(op_dict.get("direction", "")))
		# Keep chain order: push resolves far-to-near from the player, pull near-to-far.
		_sort_enemies_by_player_distance(targets, not is_pull)
		var col_bonus_dmg: int = int(roundf(float(op_dict.get("collision_bonus_dmg", 0))))
		for e: Dictionary in targets:
			if not bool(e.get("alive", false)):
				continue
			var near_t: int = GridSystem.enemy_closest_tile(state, e, state.player_tile)
			var disp_dir: Vector2i = forced_dir
			if disp_dir == GridSystem.DIR_NONE:
				if is_pull:
					disp_dir = GridSystem.direction_toward(state, near_t, state.player_tile)
				else:
					disp_dir = GridSystem.direction_away(state, state.player_tile, near_t)
			if disp_dir == GridSystem.DIR_NONE:
				continue
			var euid_p: int = int(e.get("uid", -1))
			var col_before: int = state.stats_collisions
			GridSystem.displace_unit_dir(state, "enemy", euid_p, disp_dir, dist, self, 0, source_card, is_pull)
			if col_bonus_dmg > 0 and state.stats_collisions > col_before and bool(e.get("alive", false)):
				deal_direct_damage_to_enemy(euid_p, col_bonus_dmg, false, "collision_bonus")
		return

	if op_name == "pull_to_center":
		_execute_pull_to_center(op_dict, ctx, source_card)
		return

	if op_name == "spawn_obstacle":
		var oid: String = str(op_dict.get("obstacle_id", "force_wall"))
		var tidx: int = int(ctx.get("target_tile", -1))
		if tidx >= 0 and tidx < state.grid_size and state.get_entity_at_tile(tidx).is_empty():
			var odef: Dictionary = state.gd.get_obstacle(oid)
			var uid: int = state.next_entity_uid
			state.next_entity_uid += 1
			state.obstacles.append({
				"uid": uid,
				"obstacle_id": oid,
				"tile": tidx,
				"hp": int(roundf(float(odef.get("hp", 1200)))),
				"turns": int(roundf(float(op_dict.get("turns", odef.get("default_turns", 2))))),
				"alive": true,
			})
		return

	if op_name == "place_tile":
		var tile_id: String = str(op_dict.get("tile_id", "fire"))
		var turns: int = int(roundf(float(op_dict.get("turns", 2))))
		var tgt_mode: String = str(op_dict.get("target", "tile"))
		if tgt_mode == "tile":
			GridSystem.place_tile(state, int(ctx.get("target_tile", -1)), tile_id, turns, self, true)
		elif tgt_mode == "player_prev_tile":
			GridSystem.place_tile(state, int(ctx.get("player_prev_tile", state.player_tile)), tile_id, turns, self, true)
		elif tgt_mode == "enemy_tile":
			var e: Dictionary = state.get_enemy_by_uid(target_euid)
			if not e.is_empty():
				GridSystem.place_tile(state, int(e.get("tile", -1)), tile_id, turns, self, true)
		elif tgt_mode == "tile_and_lr":
			var center_t: int = int(ctx.get("target_tile", -1))
			if center_t >= 0 and center_t < state.grid_size:
				GridSystem.place_tile(state, center_t, tile_id, turns, self, true)
				var cx: int = state.tile_x(center_t)
				var cy: int = state.tile_y(center_t)
				if cx > 0:
					GridSystem.place_tile(state, cy * state.grid_width + (cx - 1), tile_id, turns, self, true)
				if cx + 1 < state.grid_width:
					GridSystem.place_tile(state, cy * state.grid_width + (cx + 1), tile_id, turns, self, true)
		elif tgt_mode == "all_enemy_tiles":
			for e: Dictionary in state.get_alive_enemies():
				GridSystem.place_tile(state, int(e.get("tile", -1)), tile_id, turns, self, true)
		return

	if op_name == "apply_status":
		var st_name: String = str(op_dict.get("status", ""))
		var st_val: int = int(roundf(float(op_dict.get("value", 0))))
		var st_turns: int = int(roundf(float(op_dict.get("turns", 1))))
		var tgt_mode: String = str(op_dict.get("target", "enemy"))
		if tgt_mode == "player":
			_add_status(state.player_statuses, st_name, st_val, st_turns, false)
		else:
			var targets: Array[Dictionary] = _resolve_enemy_targets(tgt_mode, target_euid)
			for e: Dictionary in targets:
				if st_name == "burn":
					_apply_burn(e, st_val, st_turns)
				elif st_name == "pollution":
					var had_pol: bool = pollution_stacks(e) > 0
					var eff_turns: int = int(roundf(float(op_dict.get("if_polluted_turns", st_turns)))) if had_pol else st_turns
					_apply_pollution(e, st_val, eff_turns)
					var extra_draw: int = int(roundf(float(op_dict.get("if_polluted_draw", 0))))
					if had_pol and extra_draw > 0:
						draw_cards(extra_draw)
				else:
					_add_status(e.get("statuses", {}) as Dictionary, st_name, st_val, st_turns, false)
		return

	if op_name == "detonate_burn":
		var mult_pct: int = int(roundf(float(op_dict.get("mult_pct", 100))))
		var targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
		var w: Dictionary = state.get_effective_weather_dict()
		var is_oxy_weather: bool = (state.current_weather_id == "rich_oxygen" or state.weather_overclock_id == "hyper_oxygen")
		for e: Dictionary in targets:
			var sts: Dictionary = e.get("statuses", {}) as Dictionary
			if not sts.has("burn"):
				continue
			var bd: Dictionary = sts["burn"] as Dictionary
			var total_burn: int = int(bd.get("value", 0)) * int(bd.get("turns", 0))
			var det_dmg: int = int(floor(float(total_burn * mult_pct) / 100.0))
			var te: Dictionary = state.tile_effects[int(e.get("tile", 0))]
			if is_oxy_weather or str(te.get("kind", "")) == "oxygen":
				det_dmg *= 2
			if state.is_critical():
				var crit_r: int = int(roundf(float(state.gd.run_config.get("critical_reaction_bonus_pct", 50))))
				det_dmg = int(floor(float(det_dmg * (100 + crit_r)) / 100.0))
			if state.in_overdrive:
				det_dmg = int(floor(float(det_dmg * int(roundf(float(state.gd.run_config.get("overdrive_out_mult_pct", 200))))) / 100.0))
			sts.erase("burn")
			e["statuses"] = sts
			deal_direct_damage_to_enemy(int(e.get("uid", -1)), det_dmg, true, "detonate_burn")
			var sp_pct_b: int = maxi(0, int(roundf(float(op_dict.get("splash_pct", 0)))))
			if sp_pct_b > 0 and det_dmg > 0:
				var sp_b_dmg: int = int(floor(float(det_dmg * sp_pct_b) / 100.0))
				for other_b: Dictionary in state.get_alive_enemies():
					if int(other_b.get("uid", -1)) == int(e.get("uid", -1)):
						continue
					if GridSystem.enemy_pair_distance(state, e, other_b) <= 1:
						deal_direct_damage_to_enemy(int(other_b.get("uid", -1)), sp_b_dmg, true, "detonate_burn_splash")
			if int(roundf(float(w.get("deflagration_mult_pct", 100)))) > 100:
				state.stats_reactions += 1
		return

	if op_name == "spread_burn":
		var r_tiles: int = int(roundf(float(op_dict.get("range_tiles", 1))))
		var src_e: Dictionary = state.get_enemy_by_uid(target_euid)
		if src_e.is_empty():
			return
		var src_tile: int = int(src_e.get("tile", 0))
		var src_sts: Dictionary = src_e.get("statuses", {}) as Dictionary
		var b_val: int = 250
		var b_turns: int = 2
		if src_sts.has("burn"):
			var bd: Dictionary = src_sts["burn"] as Dictionary
			b_val = int(bd.get("value", 250))
			b_turns = int(bd.get("turns", 2))
		for other: Dictionary in state.get_alive_enemies():
			var ouid: int = int(other.get("uid", -1))
			if ouid == target_euid:
				continue
			if src_tile >= 0 and GridSystem.enemy_pair_distance(state, src_e, other) <= r_tiles:
				_apply_burn(other, b_val, b_turns)
		return

	if op_name == "strip_shield":
		var val: int = int(roundf(float(op_dict.get("value", 0))))
		var targets: Array[Dictionary] = _resolve_enemy_targets("all_enemies" if bool(op_dict.get("all", false)) else "enemy", target_euid)
		for e: Dictionary in targets:
			var sh_before_s: int = int(e.get("shield", 0))
			if val == -1:
				e["shield"] = 0
			else:
				e["shield"] = maxi(0, sh_before_s - val)
			_check_channel_transfer_shield_break(e, sh_before_s)
		return

	if op_name == "cleanse_player":
		var cleansed_keys: Array[String] = []
		for neg_k: String in ["burn", "pollution", "weaken", "vulnerable", "emp_vuln", "chill"]:
			if state.player_statuses.has(neg_k):
				state.player_statuses.erase(neg_k)
				cleansed_keys.append(neg_k)
		state.logs.append("PLAYER_CLEANSE %s" % str(cleansed_keys))
		state.push_visual_event({ "type": "player_cleanse", "tile": state.player_tile, "cleared": cleansed_keys })
		return

	if op_name == "rewrite_weather":
		var wid: String = str(op_dict.get("weather_id", "calm"))
		var slot_offset: int = int(roundf(float(op_dict.get("slot_offset", 0))))
		var turns: int = int(roundf(float(op_dict.get("turns", 2))))
		rewrite_weather(wid, slot_offset, turns, true)
		return

	if op_name == "lock_weather":
		state.weather_lock_turns += int(roundf(float(op_dict.get("turns", 2))))
		return

	if op_name == "advance_weather":
		var steps_adv: int = maxi(1, int(roundf(float(op_dict.get("steps", 1)))))
		for _s: int in range(steps_adv):
			while state.weather_queue.size() < 5:
				_refill_weather_bag()
			state.current_weather_id = state.weather_queue.pop_front() as String
			state.weather_overclock_id = ""
			state.weather_overclock_turns = 0
		return

	if op_name == "summon":
		var max_sum: int = int(roundf(float(state.gd.run_config.get("max_summons", 2))))
		while state.summons.size() >= max_sum:
			state.summons.pop_front()
		var uid: int = state.next_entity_uid
		state.next_entity_uid += 1
		state.summons.append({
			"uid": uid,
			"summon_id": str(op_dict.get("summon_id", "sentry_drone")),
			"turns": int(roundf(float(op_dict.get("turns", 3)))),
		})
		return

	if op_name == "dismantle_summon":
		if not state.summons.is_empty():
			state.summons.pop_front()
			draw_cards(int(roundf(float(op_dict.get("draw", 2)))))
			state.ep += int(roundf(float(op_dict.get("gain_ep", 1))))
		return

	# === v2.0 11 Signature Element & Overcap Ops ===
	if op_name == "swap_pos":
		_execute_swap_pos(op_dict, ctx, target_euid)
		return

	if op_name == "gather_enemies":
		_execute_gather_enemies(op_dict, ctx, source_card)
		return

	if op_name == "scatter_enemies":
		_execute_scatter_enemies(op_dict, ctx, source_card)
		return

	if op_name == "thermal_shock":
		_execute_thermal_shock(op_dict, ctx, target_euid)
		return

	if op_name == "mass_crush":
		_execute_mass_crush(op_dict, ctx, target_euid)
		return

	if op_name == "singularity_collapse":
		_execute_singularity_collapse(op_dict, ctx, source_card)
		return

	if op_name == "mass_barrier":
		var mb_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
		var mb_turns: int = maxi(1, int(roundf(float(op_dict.get("retain_turns", 2)))))
		gain_player_shield(mb_val)
		_add_status(state.player_statuses, "mass_barrier", mb_val, mb_turns, false)
		state.logs.append("MASS_BARRIER +%d (%dt)" % [mb_val, mb_turns])
		return

	if op_name == "overclock_charge":
		var oc_add: int = int(roundf(float(op_dict.get("value", 0))))
		if oc_add > 0:
			state.em_overclock_stacks = mini(6, state.em_overclock_stacks + oc_add)
			state.logs.append("EM_OVERCLOCK -> %d" % state.em_overclock_stacks)
		if bool(op_dict.get("consume_for_ep", false)) and state.em_overclock_stacks > 0:
			var gained_ep: int = maxi(1, int(floor(float(state.em_overclock_stacks + 1) / 2.0)))
			var cap_oc: int = EpProgression.compute_overcap_limit(state.ep_max)
			state.ep = mini(cap_oc, state.ep + gained_ep)
			state.logs.append("EM_OVERCLOCK_CONSUME stacks=%d -> +%d EP" % [state.em_overclock_stacks, gained_ep])
			state.em_overclock_stacks = 0
		return

	if op_name == "vacuum_strip":
		_execute_vacuum_strip(op_dict, ctx, target_euid)
		return

	if op_name == "fission_double":
		_execute_fission_double(op_dict, target_euid)
		return

	if op_name == "bank_ep":
		_execute_bank_ep(op_dict)
		return

	# === v3.0 Tactical Traps & Prosthetic Arm Weapon Mods ===
	if op_name == "counter_trap":
		var trap_dmg: int = maxi(50, int(roundf(float(op_dict.get("value", 500)))))
		var trap_turns: int = maxi(1, int(roundf(float(op_dict.get("turns", 2)))))
		var trap_trigger: String = str(op_dict.get("trigger", "on_hit"))
		if state.tactical_traps.size() >= 3:
			state.tactical_traps.pop_front()
		var trap_entry: Dictionary = {
			"uid": state.next_entity_uid,
			"card_id": source_card.card_id if source_card != null else "trap",
			"damage": trap_dmg,
			"turns": trap_turns,
			"charges": maxi(1, int(roundf(float(op_dict.get("charges", 1))))),
			"trigger": trap_trigger,
			"push": maxi(0, int(roundf(float(op_dict.get("push", 0))))),
			"ignore_shield": bool(op_dict.get("ignore_shield", false)),
			"apply_weaken": bool(op_dict.get("apply_weaken", false)),
		}
		state.next_entity_uid += 1
		state.tactical_traps.append(trap_entry)
		state.logs.append("COUNTER_TRAP armed (%s, dmg=%d, %dt)" % [trap_trigger, trap_dmg, trap_turns])
		state.push_visual_event({ "type": "trap_armed", "tile": state.player_tile, "trigger": trap_trigger, "damage": trap_dmg, "turns": trap_turns })
		return

	if op_name == "prosthetic_mod":
		var mod_id: String = str(op_dict.get("mod_id", "bonus_dmg"))
		var mod_val: int = int(roundf(float(op_dict.get("value", 250))))
		if mod_id == "bonus_dmg":
			state.prosthetic_mods["bonus_dmg"] = int(state.prosthetic_mods.get("bonus_dmg", 0)) + maxi(50, mod_val)
		elif mod_id == "cleave":
			state.prosthetic_mods["cleave"] = maxi(int(state.prosthetic_mods.get("cleave", 0)), clampi(mod_val, 30, 100))
		elif mod_id == "double_cast":
			state.prosthetic_mods["double_cast"] = true
			if state.prosthetic_strike_uses_this_turn < 2:
				state.prosthetic_strike_used_this_turn = false
		elif mod_id == "lifesteal_pct":
			state.prosthetic_mods["lifesteal_pct"] = maxi(int(state.prosthetic_mods.get("lifesteal_pct", 0)), clampi(mod_val, 10, 80))
		elif mod_id == "overdrive_stun":
			state.prosthetic_mods["overdrive_stun"] = true
		if bool(op_dict.get("refresh_strike", false)):
			state.prosthetic_strike_uses_this_turn = 0
			state.prosthetic_strike_used_this_turn = false
		state.logs.append("PROSTHETIC_MOD %s=%d" % [mod_id, mod_val])
		state.push_visual_event({ "type": "prosthetic_mod", "tile": state.player_tile, "mod_id": mod_id, "value": mod_val })
		return


func rewrite_weather(weather_id: String, slot_offset: int, turns: int, from_player: bool = true) -> void:
	if from_player and state.starter_core_id == "furnace" and (weather_id == "heatwave" or weather_id == "rich_oxygen"):
		state.furnace_burn_bonus += 50
		add_overload(1000)

	if slot_offset == 0:
		if state.current_weather_id == weather_id:
			var wdef: Dictionary = state.gd.get_weather(weather_id)
			var oc_id: String = str(wdef.get("overclock_id", ""))
			if oc_id != "":
				state.weather_overclock_id = oc_id
				state.weather_overclock_turns = maxi(2, turns)
				state.stats_reactions += 1
				state.logs.append("WEATHER_OVERCLOCK %s->%s" % [weather_id, oc_id])
				state.push_visual_event({
					"type": "weather_overclock",
					"weather_id": oc_id,
				})
		else:
			if from_player and state.has_module("weather_harmonizer"):
				state.secondary_weather_id = state.current_weather_id
				state.secondary_weather_turns = 1
			state.current_weather_id = weather_id
			state.weather_overclock_id = ""
			state.weather_overclock_turns = 0
			state.logs.append("WEATHER_REWRITE %s" % weather_id)
	else:
		var idx: int = slot_offset - 1
		while state.weather_queue.size() <= idx:
			_refill_weather_bag()
		state.weather_queue[idx] = weather_id


func compute_damage(enemy: Dictionary, base_dmg: int, scope: String, elem: String, buff_pct: int, cond_pct: int, card_mult_pct: int) -> int:
	if base_dmg <= 0:
		return 0
	var dmg: int = base_dmg
	var od_out_pct: int = int(roundf(float(state.gd.run_config.get("overdrive_out_mult_pct", 200)))) if state.in_overdrive else 100

	if scope == "universal" or elem == "universal":
		dmg = int(floor(float(dmg) * float(od_out_pct) / 100.0))
		dmg = int(floor(float(dmg) * float(buff_pct) / 100.0))
		dmg = int(floor(float(dmg) * float(cond_pct) / 100.0))
		dmg = int(floor(float(dmg) * float(card_mult_pct) / 100.0))
		var p_weak_u: Dictionary = state.player_statuses.get("weaken", {}) as Dictionary
		if int(p_weak_u.get("turns", 0)) > 0:
			var wpct_u: int = clampi(int(p_weak_u.get("value", 30)), 0, 80)
			dmg = int(floor(float(dmg) * float(100 - wpct_u) / 100.0))
		return maxi(0, dmg)

	# Non-universal full multiplier pipeline
	var edef: Dictionary = state.gd.get_element(elem)
	var elem_pct: int = int(roundf(float(edef.get("power_coef_pct", 100))))

	var wr_pct: int = 100
	if state.enemy_is_weak(enemy, elem):
		wr_pct = int(roundf(float(state.gd.elements_config.get("weak_mult_pct", 150))))
	elif str(enemy.get("resist", "")) == elem:
		wr_pct = int(roundf(float(state.gd.elements_config.get("resist_mult_pct", 50))))

	var w: Dictionary = state.get_effective_weather_dict()
	var w_mults: Dictionary = w.get("element_mult_pct", {}) as Dictionary
	var weather_pct: int = int(roundf(float(w_mults.get(elem, 100))))
	# CH10 暖核：寒潮/极寒热能减半被暖核状态抵消（超频寒岸可回正至 125%）
	if elem == "thermal" and weather_pct < 100 and state.player_statuses.has("warm_core"):
		var wc_st: Dictionary = state.player_statuses["warm_core"] as Dictionary
		if int(wc_st.get("turns", 0)) > 0:
			weather_pct = maxi(100, int(roundf(float(w.get("warm_core_thermal_mult_pct", 100)))))

	var crit_pct: int = 100
	if state.is_critical():
		crit_pct += int(roundf(float(state.gd.run_config.get("critical_elem_bonus_pct", 35))))

	# Gravity well bonus
	var well_pct: int = 100
	if elem == "gravity" and GridSystem.is_enemy_in_well(state, enemy):
		var te: Dictionary = state.tile_effects[int(enemy.get("tile", 0))]
		well_pct = maxi(150, int(te.get("gravity_dmg_mult_pct", 150)))

	# Biochemical -25% vs mechanical enemies (unless explicitly weak to biochemical OR enemy is corroded!)
	var mech_bio_pct: int = 100
	if elem == "biochemical" and state.enemy_is_mechanical(enemy) and not state.enemy_is_weak(enemy, "biochemical"):
		var e_sts_bio: Dictionary = enemy.get("statuses", {}) as Dictionary
		if e_sts_bio.has("corrode"):
			mech_bio_pct = 115
		else:
			var bio_tr: Dictionary = edef.get("trait", {}) as Dictionary
			mech_bio_pct = clampi(int(roundf(float(bio_tr.get("mechanical_pct", 75)))), 1, 100)

	dmg = int(floor(float(dmg) * float(elem_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(wr_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(mech_bio_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(weather_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(crit_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(well_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(od_out_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(buff_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(cond_pct) / 100.0))
	dmg = int(floor(float(dmg) * float(card_mult_pct) / 100.0))
	# 玩家虚弱（如 Boss B-1 P2 施加）：伤害 -30%
	var p_weak: Dictionary = state.player_statuses.get("weaken", {}) as Dictionary
	if int(p_weak.get("turns", 0)) > 0:
		var wpct: int = clampi(int(p_weak.get("value", 30)), 0, 80)
		dmg = int(floor(float(dmg) * float(100 - wpct) / 100.0))
	return maxi(0, dmg)


func deal_calculated_damage_to_enemy(uid: int, dmg: int, pierce_pct: int, sunder: int, ignore_shield: bool, elem: String) -> void:
	var _hp_dealt: int = _deal_card_damage(uid, dmg, pierce_pct, sunder, ignore_shield, elem)


## 同 deal_calculated_damage_to_enemy，但返回实际扣除的生命值（供吸血 / 增殖按实际伤害结算）。
func _deal_card_damage(uid: int, dmg: int, pierce_pct: int, sunder: int, ignore_shield: bool, elem: String) -> int:
	var e: Dictionary = state.get_enemy_by_uid(uid)
	if e.is_empty() or not bool(e.get("alive", false)) or dmg <= 0:
		return 0

	var final_dmg: int = dmg
	# Tidal lock module
	if state.has_module("tidal_lock"):
		if state.last_target_uid == uid:
			state.tidal_lock_stacks = mini(3, state.tidal_lock_stacks + 1)
		else:
			state.last_target_uid = uid
			state.tidal_lock_stacks = 0
		if state.tidal_lock_stacks > 0:
			final_dmg = int(floor(float(final_dmg * (100 + state.tidal_lock_stacks * 20)) / 100.0))

	# White hot module
	var sts: Dictionary = e.get("statuses", {}) as Dictionary
	if state.has_module("white_hot") and sts.has("burn"):
		final_dmg = int(floor(float(final_dmg * 125) / 100.0))

	# Collapse stacks (from singularity core, +20% per stack, max 4)
	if sts.has("collapse") and (elem == "gravity" or ignore_shield):
		var col_data: Dictionary = sts["collapse"] as Dictionary
		var stacks: int = mini(4, int(col_data.get("value", 0)))
		if stacks > 0:
			final_dmg = int(floor(float(final_dmg * (100 + stacks * 20)) / 100.0))
			sts.erase("collapse")
			e["statuses"] = sts

	# Bidirectional emp_field vulnerability (+20% damage taken while standing in emp_field)
	if GridSystem.is_enemy_in_tile_kind(state, e, "emp_field"):
		var emp_v: int = int(roundf(float(state.gd.get_tile("emp_field").get("vuln_pct", 20))))
		final_dmg = int(floor(float(final_dmg * (100 + emp_v)) / 100.0))
	# CH09 blight_mat vulnerability (+15% all damage taken while standing in blight_mat)
	if GridSystem.is_enemy_in_tile_kind(state, e, "blight_mat"):
		var bm_v: int = int(roundf(float(state.gd.get_tile("blight_mat").get("vuln_pct", 15))))
		final_dmg = int(floor(float(final_dmg * (100 + bm_v)) / 100.0))

	# Status vulnerability (from card control, e.g. shock_sweep): target takes +value% damage.
	if sts.has("vulnerable"):
		var vuln_pct: int = maxi(0, int((sts["vulnerable"] as Dictionary).get("value", 20)))
		final_dmg = int(floor(float(final_dmg * (100 + vuln_pct)) / 100.0))

	var sh_before: int = int(e.get("shield", 0))
	var hp_dmg: int = _subtract_enemy_shield(e, final_dmg, pierce_pct, sunder, ignore_shield)
	var absorbed: int = maxi(0, sh_before - int(e.get("shield", 0)))
	var sh_broken: bool = _check_channel_transfer_shield_break(e, sh_before)
	var is_weak_hit: bool = state.enemy_is_weak(e, elem)
	if is_weak_hit:
		e["weak_hit_this_turn"] = true
	var hp_before_hit: int = int(e.get("hp", 0))
	e["hp"] = maxi(0, int(e.get("hp", 0)) - hp_dmg)
	var hp_lost: int = hp_before_hit - int(e.get("hp", 0))
	state.push_visual_event({
		"type": "damage",
		"kind": "enemy",
		"uid": uid,
		"tile": int(e.get("tile", 0)),
		"amount": hp_dmg,
		"shield_absorbed": absorbed,
		"shield_broken": sh_broken,
		"element": elem,
		"weak": is_weak_hit,
		"ignore_shield": ignore_shield,
		"reason": "card",
	})

	# Orbit splash module (kinetic damage splashes 40% to ±1)
	if elem == "kinetic" and state.has_module("orbit_splash"):
		var splash_dmg: int = int(floor(float(final_dmg * 40) / 100.0))
		for other: Dictionary in state.get_alive_enemies():
			if int(other.get("uid", -1)) == uid:
				continue
			if GridSystem.enemy_pair_distance(state, e, other) <= 1:
				deal_direct_damage_to_enemy(int(other.get("uid", -1)), splash_dmg, false, "orbit_splash")

	if int(e.get("hp", 0)) <= 0:
		_kill_enemy(e)
	else:
		_check_enemy_phase_transition(e)
		# Phase hunter on_hit_teleport
		var edef: Dictionary = state.gd.get_enemy(str(e.get("enemy_id", "")))
		if bool(edef.get("on_hit_teleport", false)) and not GridSystem.is_enemy_rooted(state, e):
			var dest: int = GridSystem.find_open_tile_far_from_player(state, 2, int(e.get("size_tiles", 1)), uid)
			if dest >= 0:
				e["tile"] = dest
				state.logs.append("BOSS_TELEPORT %s->%d" % [str(e.get("enemy_id", "")), dest])
	return hp_lost


func deal_direct_damage_to_enemy(uid: int, dmg: int, ignore_shield: bool, _reason: String) -> void:
	var e: Dictionary = state.get_enemy_by_uid(uid)
	if e.is_empty() or not bool(e.get("alive", false)) or dmg <= 0:
		return
	var final_dmg: int = dmg
	var sts: Dictionary = e.get("statuses", {}) as Dictionary
	if state.has_module("white_hot") and sts.has("burn"):
		final_dmg = int(floor(float(final_dmg * 125) / 100.0))
	if sts.has("collapse") and ignore_shield:
		var col_data: Dictionary = sts["collapse"] as Dictionary
		var stacks: int = mini(4, int(col_data.get("value", 0)))
		if stacks > 0:
			final_dmg = int(floor(float(final_dmg * (100 + stacks * 20)) / 100.0))
			sts.erase("collapse")
			e["statuses"] = sts

	if GridSystem.is_enemy_in_tile_kind(state, e, "emp_field"):
		var emp_v2: int = int(roundf(float(state.gd.get_tile("emp_field").get("vuln_pct", 20))))
		final_dmg = int(floor(float(final_dmg * (100 + emp_v2)) / 100.0))
	if GridSystem.is_enemy_in_tile_kind(state, e, "blight_mat"):
		var bm_v2: int = int(roundf(float(state.gd.get_tile("blight_mat").get("vuln_pct", 15))))
		final_dmg = int(floor(float(final_dmg * (100 + bm_v2)) / 100.0))
	if sts.has("vulnerable"):
		var vuln_pct2: int = maxi(0, int((sts["vulnerable"] as Dictionary).get("value", 20)))
		final_dmg = int(floor(float(final_dmg * (100 + vuln_pct2)) / 100.0))

	var sh_before: int = int(e.get("shield", 0))
	var hp_dmg: int = _subtract_enemy_shield(e, final_dmg, 0, 0, ignore_shield)
	var absorbed: int = maxi(0, sh_before - int(e.get("shield", 0)))
	var sh_broken: bool = _check_channel_transfer_shield_break(e, sh_before)
	e["hp"] = maxi(0, int(e.get("hp", 0)) - hp_dmg)
	state.push_visual_event({
		"type": "damage",
		"kind": "enemy",
		"uid": uid,
		"tile": int(e.get("tile", 0)),
		"amount": hp_dmg,
		"shield_absorbed": absorbed,
		"shield_broken": sh_broken,
		"element": "direct",
		"weak": false,
		"ignore_shield": ignore_shield,
		"reason": _reason,
	})
	if int(e.get("hp", 0)) <= 0:
		_kill_enemy(e)
	else:
		_check_enemy_phase_transition(e)


## BOSS 二阶段：HP 比例降到 phase2.hp_pct 以下时切换行动表、加压沙暴、可瘫痪指定元素。
func _check_enemy_phase_transition(e: Dictionary) -> void:
	if not bool(e.get("alive", false)) or int(e.get("phase", 1)) >= 2:
		return
	var edef: Dictionary = state.gd.get_enemy(str(e.get("enemy_id", "")))
	var p2: Dictionary = edef.get("phase2", {}) as Dictionary
	if p2.is_empty():
		return
	var hp_pct: int = int(roundf(float(p2.get("hp_pct", 60))))
	var max_hp: int = maxi(1, int(e.get("max_hp", 1)))
	if int(e.get("hp", 0)) * 100 > max_hp * hp_pct:
		return
	e["phase"] = 2
	e["action_index"] = 0
	if p2.has("sandstorm_period"):
		state.sandstorm_period = maxi(2, int(roundf(float(p2.get("sandstorm_period", 2)))))
	if bool(p2.get("flip_day_night", false)) and state.day_night_zones:
		state.day_side = "left" if state.day_side == "right" else "right"
		state.logs.append("DAY_NIGHT_FLIP -> %s" % state.day_side)
		state.push_visual_event({ "type": "day_night_flip", "day_side": state.day_side })
	if p2.has("phase_shield"):
		var p2_sh: int = int(roundf(float(p2.get("phase_shield", 0))))
		if p2_sh > 0:
			e["shield"] = int(e.get("shield", 0)) + p2_sh
	if p2.has("absorb_debris_shield_per_tile"):
		var per_t: int = int(roundf(float(p2.get("absorb_debris_shield_per_tile", 1000))))
		var min_sh: int = int(roundf(float(p2.get("absorb_debris_min_shield", 0))))
		_enemy_absorb_debris_to_shield(e, per_t, min_sh)
	if bool(p2.get("spawn_edge_debris", false)):
		_spawn_edge_debris_tiles(2, 2)
	if bool(p2.get("purge_self_burn", false)):
		_enemy_purge_burn_and_fire(e)
	if bool(p2.get("clear_anchor", false)):
		var p2_as: Dictionary = e.get("statuses", {}) as Dictionary
		if p2_as.has("anchored"):
			p2_as.erase("anchored")
			e["statuses"] = p2_as
		state.logs.append("ENEMY_ANCHOR_RELEASED %s" % str(e.get("enemy_id", "")))
	if p2.has("self_charge"):
		var p2_ch: int = maxi(1, int(roundf(float(p2.get("self_charge", 1)))))
		var p2_sts: Dictionary = e.get("statuses", {}) as Dictionary
		_add_status(p2_sts, "charge", p2_ch, 4, true)
		var p2_cur: Dictionary = p2_sts["charge"] as Dictionary
		p2_cur["value"] = mini(4, int(p2_cur.get("value", 1)))
		e["statuses"] = p2_sts
	var lock_el: String = str(p2.get("lock_element", ""))
	if lock_el != "":
		if not state.element_locked_ids.has(lock_el):
			state.element_locked_ids.append(lock_el)
		state.element_locked_turns = maxi(state.element_locked_turns, int(roundf(float(p2.get("lock_element_turns", 2)))))
	var p2_rw: String = str(p2.get("rewrite_weather", ""))
	if p2_rw != "":
		rewrite_weather(p2_rw, 0, maxi(2, int(roundf(float(p2.get("rewrite_weather_turns", 3))))), false)
	state.logs.append("BOSS_PHASE2 %s" % str(e.get("enemy_id", "")))
	state.push_visual_event({
		"type": "boss_phase",
		"uid": int(e.get("uid", -1)),
		"phase": 2,
		"name": str(e.get("name", "")),
	})


func _subtract_enemy_shield(e: Dictionary, dmg: int, pierce_pct: int, sunder: int, ignore_shield: bool) -> int:
	if ignore_shield:
		return dmg
	var sh: int = int(e.get("shield", 0))
	if sh <= 0:
		return dmg
	var eff_sh: int = maxi(0, sh - sunder)
	if pierce_pct > 0:
		eff_sh = int(floor(float(eff_sh * (100 - pierce_pct)) / 100.0))
	var absorbed: int = mini(eff_sh, dmg)
	e["shield"] = maxi(0, sh - absorbed)
	return dmg - absorbed


func _kill_enemy(e: Dictionary) -> void:
	if not bool(e.get("alive", false)):
		return
	e["alive"] = false
	e["hp"] = 0
	var dtile: int = int(e.get("tile", 0))
	var sts: Dictionary = e.get("statuses", {}) as Dictionary
	state.logs.append("ENEMY_DEAD %s@%d" % [str(e.get("enemy_id", "")), dtile])
	state.push_visual_event({
		"type": "enemy_dead",
		"uid": int(e.get("uid", -1)),
		"tile": dtile,
		"name": str(e.get("name", "")),
	})

	# Module: burn_spread_on_death
	if state.has_module("burn_spread_on_death") and sts.has("burn"):
		var bd: Dictionary = sts["burn"] as Dictionary
		GridSystem.place_tile(state, dtile, "fire", 2, self, false)
		for other: Dictionary in state.get_alive_enemies():
			if GridSystem.enemy_pair_distance(state, e, other) <= 2:
				_apply_burn(other, int(bd.get("value", 250)), int(bd.get("turns", 2)))

	# Module: grav_death_boom
	if state.has_module("grav_death_boom") and (GridSystem.is_enemy_in_well(state, e) or sts.has("collapse")):
		for other: Dictionary in state.get_alive_enemies():
			deal_direct_damage_to_enemy(int(other.get("uid", -1)), 600, false, "grav_death_boom")


func apply_collision_damage(kind: String, uid: int, mult_pct: int, source_card: CardInstance = null) -> void:
	state.stats_collisions += 1
	var base_c: int = int(roundf(float(state.gd.tile_config.get("collision_base_dmg", 400))))
	if state.starter_core_id == "catapult":
		base_c += 200
	var total_dmg: int = int(floor(float(base_c) * float(state.phase_collision_mult_pct) / 100.0))
	total_dmg = int(floor(float(total_dmg) * float(mult_pct) / 100.0))
	if state.collision_bonus_pct != 100:
		total_dmg = int(floor(float(total_dmg) * float(state.collision_bonus_pct) / 100.0))
	if state.in_overdrive:
		total_dmg = int(floor(float(total_dmg * int(roundf(float(state.gd.run_config.get("overdrive_out_mult_pct", 200))))) / 100.0))

	if kind == "enemy":
		var e_col: Dictionary = state.get_enemy_by_uid(uid)
		var c_tile: int = int(e_col.get("tile", 0)) if not e_col.is_empty() else 0
		state.push_visual_event({
			"type": "collision",
			"kind": "enemy",
			"uid": uid,
			"tile": c_tile,
			"amount": total_dmg,
		})
		deal_direct_damage_to_enemy(uid, total_dmg, false, "collision")
		var w: Dictionary = state.get_effective_weather_dict()
		var sp_pct: int = int(roundf(float(w.get("collision_splash_pct", 0))))
		if sp_pct > 0:
			var e_src: Dictionary = state.get_enemy_by_uid(uid)
			if not e_src.is_empty():
				var sp_dmg: int = int(floor(float(total_dmg * sp_pct) / 100.0))
				for other: Dictionary in state.get_alive_enemies():
					if int(other.get("uid", -1)) != uid and GridSystem.enemy_pair_distance(state, e_src, other) <= 1:
						deal_direct_damage_to_enemy(int(other.get("uid", -1)), sp_dmg, false, "gale_splash")
	elif kind == "obstacle":
		var o: Dictionary = state.get_obstacle_by_uid(uid)
		if not o.is_empty() and bool(o.get("alive", false)):
			state.push_visual_event({
				"type": "collision",
				"kind": "obstacle",
				"uid": uid,
				"tile": int(o.get("tile", 0)),
				"amount": total_dmg,
			})
			o["hp"] = int(o.get("hp", 0)) - total_dmg
			if int(o.get("hp", 0)) <= 0:
				_destroy_obstacle(o)
	elif kind == "player":
		state.push_visual_event({
			"type": "collision",
			"kind": "player",
			"uid": 0,
			"tile": state.player_tile,
			"amount": total_dmg,
		})
		_apply_self_damage(total_dmg, false)

	# Catapult passive: first collision per turn gives +1 EP + draw 1
	if state.starter_core_id == "catapult" and not state.catapult_triggered_this_turn:
		state.catapult_triggered_this_turn = true
		state.ep += 1
		draw_cards(1)

	# Module: collision_refund (up to 2/turn)
	if state.has_module("collision_refund") and state.collision_refund_used < 2:
		state.collision_refund_used += 1
		state.ep += 1

	# Mutation: kinetic_refund (up to 2/turn)
	if source_card != null and source_card.has_mutation("kinetic_refund") and state.kinetic_refund_used < 2:
		state.kinetic_refund_used += 1
		state.ep += 1


func _destroy_obstacle(o: Dictionary) -> void:
	o["alive"] = false
	var otile: int = int(o.get("tile", 0))
	var odef: Dictionary = state.gd.get_obstacle(str(o.get("obstacle_id", "")))
	var exp_dmg: int = int(roundf(float(odef.get("explode_on_break_dmg", 0))))
	if exp_dmg > 0:
		var erange: int = int(roundf(float(odef.get("explode_range", 1))))
		var etile_id: String = str(odef.get("explode_tile", ""))
		state.logs.append("OBSTACLE_EXPLODE %s@%d" % [str(o.get("obstacle_id", "")), otile])
		state.push_visual_event({
			"type": "barrel_explode",
			"tile": otile,
		})
		var hit_uids: Dictionary[int, bool] = {}
		for t: int in GridSystem.tiles_in_radius(state, otile, erange):
			var occ: Dictionary = state.get_entity_at_tile(t)
			if str(occ.get("kind", "")) == "enemy":
				var ex_uid: int = int(occ.get("uid", -1))
				if not hit_uids.has(ex_uid):
					hit_uids[ex_uid] = true
					deal_direct_damage_to_enemy(ex_uid, exp_dmg, false, "barrel_explode")
			elif str(occ.get("kind", "")) == "player":
				_apply_self_damage(exp_dmg, false)
			if etile_id != "":
				GridSystem.place_tile(state, t, etile_id, 2, self, false)


func trigger_deflagration(center_tile: int, oxy_tier: int) -> void:
	var rdef: Dictionary = state.gd.get_reaction("deflagration")
	var dmg: int = int(roundf(float(rdef.get("dmg", 1000))))
	var splash: int = int(roundf(float(rdef.get("splash_dmg", 500))))
	var mult_pct: int = 100
	if oxy_tier >= 2:
		mult_pct = int(floor(float(mult_pct * 150) / 100.0))
	var w: Dictionary = state.get_effective_weather_dict()
	var w_dm: int = int(roundf(float(w.get("deflagration_mult_pct", 100))))
	if w_dm > 100:
		mult_pct = int(floor(float(mult_pct * w_dm) / 100.0))
	if state.is_critical():
		var crit_r: int = int(roundf(float(state.gd.run_config.get("critical_reaction_bonus_pct", 50))))
		mult_pct = int(floor(float(mult_pct * (100 + crit_r)) / 100.0))
	if state.has_module("oxy_amplifier"):
		mult_pct = int(floor(float(mult_pct * 150) / 100.0))
		add_overload(-1000)
	if state.in_overdrive:
		mult_pct = int(floor(float(mult_pct * int(roundf(float(state.gd.run_config.get("overdrive_out_mult_pct", 200))))) / 100.0))

	var center_dmg: int = int(floor(float(dmg * mult_pct) / 100.0))
	var splash_dmg: int = int(floor(float(splash * mult_pct) / 100.0))
	state.push_visual_event({
		"type": "reaction",
		"id": "deflagration",
		"tile": center_tile,
	})
	# Centre first, then the 4 orthogonal neighbours; a multi-tile enemy is hit once.
	var blast_tiles: Array[int] = [center_tile]
	blast_tiles.append_array(GridSystem.neighbors4(state, center_tile))
	var hit_uids: Dictionary[int, bool] = {}
	for t: int in blast_tiles:
		if not GridSystem.is_valid_tile(state, t):
			continue
		var d: int = center_dmg if t == center_tile else splash_dmg
		var occ: Dictionary = state.get_entity_at_tile(t)
		if str(occ.get("kind", "")) == "enemy":
			var df_uid: int = int(occ.get("uid", -1))
			if hit_uids.has(df_uid):
				continue
			hit_uids[df_uid] = true
			deal_direct_damage_to_enemy(df_uid, d, true, "deflagration")
		elif str(occ.get("kind", "")) == "obstacle":
			var o: Dictionary = state.get_obstacle_by_uid(int(occ.get("uid", -1)))
			if not o.is_empty():
				o["hp"] = int(o.get("hp", 0)) - d
				if int(o.get("hp", 0)) <= 0:
					_destroy_obstacle(o)


func gain_player_shield(amount: int) -> void:
	if amount <= 0 or state.shield_blocked_until_turn_start:
		return
	var w: Dictionary = state.get_effective_weather_dict()
	var sh_pct: int = int(roundf(float(w.get("shield_gain_pct", 100))))
	var gained: int = int(floor(float(amount * sh_pct) / 100.0))
	state.player_shield += gained
	var cap: int = int(roundf(float(state.gd.run_config.get("shield_cap", 0))))
	if cap > 0 and state.player_shield > cap:
		state.player_shield = cap
	state.push_visual_event({
		"type": "shield",
		"tile": state.player_tile,
		"amount": gained,
	})


func add_overload(amount: int) -> void:
	var ov_max: int = int(roundf(float(state.gd.run_config.get("overload_max", 10000))))
	state.overload = maxi(0, state.overload + amount)
	if state.overload >= ov_max and not state.in_overdrive:
		state.overload = ov_max
		if state.phase == "player":
			_trigger_overdrive()
		else:
			state.pending_overdrive = true


func _trigger_overdrive() -> void:
	var cfg: Dictionary = state.gd.run_config
	state.in_overdrive = true
	state.stats_overdrives += 1
	state.player_shield = 0
	state.shield_blocked_until_turn_start = true
	state.logs.append("OVERDRIVE_TRIGGERED T%d" % state.turn)
	state.push_visual_event({
		"type": "overdrive",
		"tile": state.player_tile,
	})

	var sw_dmg: int = int(roundf(float(cfg.get("overdrive_shockwave_dmg", 400))))
	var sw_range: int = int(roundf(float(cfg.get("overdrive_shockwave_range", 2))))
	var sw_push: int = int(roundf(float(cfg.get("overdrive_shockwave_push", 1))))
	var place_fire: bool = false
	if state.has_module("overdrive_reactor"):
		sw_dmg = int(floor(float(sw_dmg * 250) / 100.0))
		place_fire = true

	var hit_enemies: Array[Dictionary] = []
	for e: Dictionary in state.get_alive_enemies():
		if GridSystem.enemy_distance_to_tile(state, e, state.player_tile) <= sw_range:
			hit_enemies.append(e)
	# Push far to near (Manhattan distance from the player)
	_sort_enemies_by_player_distance(hit_enemies, true)
	for e: Dictionary in hit_enemies:
		var euid: int = int(e.get("uid", -1))
		var sw_dir: Vector2i = GridSystem.direction_away(state, state.player_tile, GridSystem.enemy_closest_tile(state, e, state.player_tile))
		deal_direct_damage_to_enemy(euid, sw_dmg, true, "overdrive_shockwave")
		if bool(e.get("alive", false)):
			GridSystem.displace_unit_dir(state, "enemy", euid, sw_dir, sw_push, self)
		if place_fire:
			GridSystem.place_tile(state, int(e.get("tile", 0)), "fire", 2, self, false)

	draw_cards(int(roundf(float(cfg.get("overdrive_draw", 2)))))


func end_turn(discard_instance_ids: Array[int] = []) -> Dictionary:
	if state.result != "ongoing" or state.phase != "player":
		return { "ok": false, "reason": "not_player_phase" }
	var max_disc: int = int(roundf(float(state.gd.run_config.get("max_manual_discard", 2))))
	if discard_instance_ids.size() > max_disc:
		return { "ok": false, "reason": "too_many_discards" }

	# Validate unique IDs all in hand
	var seen_d: Dictionary[int, bool] = {}
	var to_discard: Array[CardInstance] = []
	for id_val: int in discard_instance_ids:
		if seen_d.has(id_val):
			return { "ok": false, "reason": "duplicate_discard_id" }
		var ci: CardInstance = state.get_card_in_hand(id_val)
		if ci == null:
			return { "ok": false, "reason": "discard_not_in_hand" }
		seen_d[id_val] = true
		to_discard.append(ci)

	# 3. Manual discard (triggers vent_discard mutation)
	for ci: CardInstance in to_discard:
		state.hand.erase(ci)
		ci.retain_turns = 0
		ci.temp_cost_delta = 0
		state.discard_pile.append(ci)
		if ci.has_mutation("vent_discard"):
			add_overload(-1500)
			gain_player_shield(400)
			state.logs.append("MUTATION vent_discard %s" % ci.card_id)

	# Retain remaining cards
	for ci: CardInstance in state.hand:
		ci.retain_turns = mini(3, ci.retain_turns + 1)

	# Store remaining EP in capacitor if armed, else passive Overcap reserve bank (when enabled)
	if state.capacitor_turns > 0 and state.ep > 0:
		state.capacitor_stored_ep += state.ep
		if state.has_prosthetic_core("core_ch07_ross_capacitor"):
			state.core_ch07_charged_for_next_turn = true
			state.stats_prosthetic_core_triggers += 1
		state.ep = 0
	elif state.ep > 0:
		var eff_res_cap: int = mini(EpProgression.MAX_RESERVE_CAP, state.ep_reserve_cap + state.turn_reserve_bonus)
		if eff_res_cap > 0:
			var room: int = maxi(0, eff_res_cap - state.stored_ep)
			var banked: int = mini(room, state.ep)
			if banked > 0:
				state.stored_ep += banked
				state.ep -= banked
				if state.has_prosthetic_core("core_ch07_ross_capacitor"):
					state.core_ch07_charged_for_next_turn = true
					state.stats_prosthetic_core_triggers += 1
				state.logs.append("OVERCAP_BANK +%d (stored=%d/%d)" % [banked, state.stored_ep, eff_res_cap])
	state.turn_reserve_bonus = 0

	# 4. Enemy turn
	state.phase = "enemy"
	_execute_enemy_turn()
	_check_battle_end()
	if state.result != "ongoing":
		return { "ok": true, "result": state.result }

	# 5. End-of-turn settlement
	_settle_end_of_turn()
	state.push_visual_event({
		"type": "eot_settlement",
		"player_hp": state.player_hp,
		"player_shield": state.player_shield,
		"player_tile": state.player_tile,
	})
	_check_battle_end(true)
	if state.result != "ongoing":
		return { "ok": true, "result": state.result }

	state.turn += 1
	state.player_dodge = 0
	start_turn()
	state.push_visual_event({
		"type": "turn_start",
		"turn": state.turn,
		"weather_id": state.current_weather_id,
		"player_hp": state.player_hp,
		"player_shield": state.player_shield,
		"player_tile": state.player_tile,
	})
	return { "ok": true, "result": state.result }


func _make_enemy_step_snapshot(e: Dictionary) -> Dictionary:
	return {
		"player_hp": state.player_hp,
		"player_shield": state.player_shield,
		"player_tile": state.player_tile,
		"enemy_hp": int(e.get("hp", 0)),
		"enemy_shield": int(e.get("shield", 0)),
		"enemy_tile": int(e.get("tile", 0)),
		"enemy_alive": bool(e.get("alive", false)),
	}


func _execute_enemy_turn() -> void:
	var alive_sorted: Array[Dictionary] = state.get_alive_enemies()
	alive_sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tile", 0)) < int(b.get("tile", 0)))
	var od_in_pct: int = int(roundf(float(state.gd.run_config.get("overdrive_in_mult_pct", 200)))) if state.in_overdrive else 100

	for e: Dictionary in alive_sorted:
		if not bool(e.get("alive", false)) or state.player_hp <= 0:
			continue
		var edef_m: Dictionary = state.gd.get_enemy(str(e.get("enemy_id", "")))
		var action_count: int = maxi(1, int(roundf(float(edef_m.get("multi_action", 1)))))
		if int(e.get("phase", 1)) >= 2:
			var p2_m: Dictionary = edef_m.get("phase2", {}) as Dictionary
			if p2_m.has("multi_action"):
				action_count = maxi(1, int(roundf(float(p2_m.get("multi_action", 1)))))
		for _act_step: int in range(action_count):
			if not bool(e.get("alive", false)) or state.player_hp <= 0:
				break
			if not _execute_enemy_single_action(e, od_in_pct):
				break


func _execute_enemy_single_action(e: Dictionary, od_in_pct: int) -> bool:
		var euid: int = int(e.get("uid", -1))
		var eid: String = str(e.get("enemy_id", ""))
		var ename: String = str(e.get("name", eid))
		var actions: Array = state.get_enemy_actions(e)
		if actions.is_empty():
			return false
		var from_tile: int = int(e.get("tile", 0))
		# Stun: skip this enemy's action (and cancel any planned pursuit) without advancing
		# action_index, so the interrupted action is delayed rather than removed from the cycle.
		var pre_sts: Dictionary = e.get("statuses", {}) as Dictionary
		if pre_sts.has("stun"):
			e["planned_pursuit"] = false
			e["planned_pursuit_dest"] = -1
			if eid.begins_with("boss_"):
				# Boss stun resilience: after losing a turn to stun, resist consecutive stuns for 2 turns
				pre_sts["stun_immune"] = { "value": 1, "turns": 2 }
				e["statuses"] = pre_sts
			state.logs.append("ENEMY_STUNNED %s" % eid)
			var stun_start: Dictionary = {
				"type": "enemy_action_start",
				"uid": euid,
				"enemy_id": eid,
				"enemy_name": ename,
				"action_name": "眩晕",
				"from_tile": from_tile,
				"intent_tiles": [] as Array[int],
				"dmg": 0,
				"is_pursuit": false,
				"action_kind": "stun",
			}
			stun_start.merge(_make_enemy_step_snapshot(e), true)
			state.push_visual_event(stun_start)
			var stun_end: Dictionary = { "type": "enemy_action_end", "uid": euid }
			stun_end.merge(_make_enemy_step_snapshot(e), true)
			state.push_visual_event(stun_end)
			return false
		var aidx: int = int(e.get("action_index", 0)) % actions.size()
		var act: Dictionary = actions[aidx] as Dictionary
		state.stats_enemy_actions += 1

		# Committed 2D melee pursuit (planned at turn start when out of range): advance & gain shield,
		# keeping action_index ready so the enemy immediately threatens melee strike next turn.
		if bool(e.get("planned_pursuit", false)):
			var p_steps: int = int(e.get("planned_pursuit_steps", GridSystem.get_enemy_pursuit_steps(state, e, act)))
			var p_shield: int = int(e.get("planned_pursuit_shield", GridSystem.get_enemy_pursuit_shield(state, e, act)))
			e["planned_pursuit"] = false
			e["planned_pursuit_dest"] = -1
			state.stats_pursuits += 1
			var p_start_ev: Dictionary = {
				"type": "enemy_action_start",
				"uid": euid,
				"enemy_id": eid,
				"enemy_name": ename,
				"action_name": "前压追击",
				"from_tile": from_tile,
				"intent_tiles": [] as Array[int],
				"dmg": 0,
				"is_pursuit": true,
				"action_kind": "pursuit",
			}
			p_start_ev.merge(_make_enemy_step_snapshot(e), true)
			state.push_visual_event(p_start_ev)

			var moved_p: int = GridSystem.execute_pursuit_move(state, e, p_steps, self)
			var after_tile: int = int(e.get("tile", from_tile))
			if moved_p > 0 and after_tile != from_tile:
				state.logs.append("ENEMY_PURSUIT %s %d->%d" % [eid, from_tile, after_tile])
				var pmv_ev: Dictionary = {
					"type": "enemy_move",
					"uid": euid,
					"from_tile": from_tile,
					"to_tile": after_tile,
				}
				pmv_ev.merge(_make_enemy_step_snapshot(e), true)
				state.push_visual_event(pmv_ev)
				_try_trigger_tactical_traps(e, "on_move")
			if p_shield > 0 and bool(e.get("alive", false)):
				e["shield"] = int(e.get("shield", 0)) + p_shield
				var psh_ev: Dictionary = {
					"type": "enemy_shield",
					"uid": euid,
					"tile": int(e.get("tile", after_tile)),
					"amount": p_shield,
				}
				psh_ev.merge(_make_enemy_step_snapshot(e), true)
				state.push_visual_event(psh_ev)

			var p_end_ev: Dictionary = {
				"type": "enemy_action_end",
				"uid": euid,
			}
			p_end_ev.merge(_make_enemy_step_snapshot(e), true)
			state.push_visual_event(p_end_ev)
			return false

		e["action_index"] = aidx + 1
		var act_name: String = str(act.get("name", "行动"))
		var intent_tiles: Array[int] = GridSystem.compute_enemy_intent_tiles(state, e, act)
		var dmg: int = int(roundf(float(act.get("damage", 0))))
		if dmg > 0:
			dmg = int(floor(float(dmg * state.enemy_dmg_mult_pct) / 100.0))
		var sts: Dictionary = e.get("statuses", {}) as Dictionary
		if dmg > 0 and sts.has("heat_stack"):
			var hs_stacks: int = maxi(0, int((sts["heat_stack"] as Dictionary).get("value", 0)))
			dmg += hs_stacks * 100
		if sts.has("weaken"):
			dmg = int(floor(float(dmg * 70) / 100.0))
		if sts.has("chill"):
			var chill_pct: int = clampi(int((sts["chill"] as Dictionary).get("value", 20)), 5, 50)
			dmg = int(floor(float(dmg * (100 - chill_pct)) / 100.0))

		var action_kind: String = "skill"
		if dmg > 0:
			action_kind = "attack"
		elif int(roundf(float(act.get("self_shield", 0)))) > 0:
			action_kind = "shield"

		var start_ev: Dictionary = {
			"type": "enemy_action_start",
			"uid": euid,
			"enemy_id": eid,
			"enemy_name": ename,
			"action_name": act_name,
			"from_tile": from_tile,
			"intent_tiles": intent_tiles.duplicate(),
			"dmg": dmg,
			"is_pursuit": false,
			"action_kind": action_kind,
		}
		start_ev.merge(_make_enemy_step_snapshot(e), true)
		state.push_visual_event(start_ev)

		var ff: bool = bool(act.get("friendly_fire", false))
		var retaliate_triggered: bool = false
		if act.has("absorb_player_shield_pct") and bool(e.get("alive", false)) and state.player_shield > 0:
			var abs_pct: int = clampi(int(roundf(float(act.get("absorb_player_shield_pct", 50)))), 0, 100)
			var abs_cap: int = maxi(0, int(roundf(float(act.get("absorb_player_shield_cap", 1500)))))
			var stolen: int = int(floor(float(state.player_shield * abs_pct) / 100.0))
			if abs_cap > 0:
				stolen = mini(stolen, abs_cap)
			if int(e.get("weak_rotate_period", 0)) > 0 and bool(e.get("weak_hit_this_turn", false)):
				stolen = int(floor(float(stolen) / 2.0))
			if stolen > 0:
				state.player_shield = maxi(0, state.player_shield - stolen)
				e["shield"] = int(e.get("shield", 0)) + stolen
				state.logs.append("BOSS_ABSORB_SHIELD %s +%d" % [eid, stolen])
				state.push_visual_event({ "type": "shield_absorb", "uid": euid, "tile": int(e.get("tile", 0)), "amount": stolen })
		if dmg > 0:
			var in_box: bool = intent_tiles.has(state.player_tile)
			var evaded_by_dodge: bool = false
			var hit_player: bool = false
			var dodged: bool = false
			if in_box:
				state.stats_red_box_hit += 1
				var dodge_before: int = state.player_dodge
				var hit_dmg: int = int(floor(float(dmg * od_in_pct) / 100.0))
				if state.player_statuses.has("emp_vuln"):
					var ev_pct: int = int((state.player_statuses["emp_vuln"] as Dictionary).get("value", 20))
					hit_dmg = int(floor(float(hit_dmg * (100 + ev_pct)) / 100.0))
				if state.player_statuses.has("vulnerable"):
					var pv_pct: int = maxi(0, int((state.player_statuses["vulnerable"] as Dictionary).get("value", 20)))
					hit_dmg = int(floor(float(hit_dmg * (100 + pv_pct)) / 100.0))
				hit_dmg = _apply_defensive_modules(hit_dmg, intent_tiles)
				_apply_enemy_attack_to_player(hit_dmg, bool(act.get("ignore_shield", false)))
				evaded_by_dodge = (dodge_before > 0 and state.player_dodge < dodge_before)
				hit_player = not evaded_by_dodge
				dodged = evaded_by_dodge
				if hit_player and not retaliate_triggered:
					retaliate_triggered = _try_trigger_push_retaliate(e)
				if hit_player or evaded_by_dodge:
					_try_trigger_tactical_traps(e, "on_hit")
			elif str(act.get("range_pattern", "self")) != "self":
				state.stats_red_box_dodged += 1
				dodged = true

			var atk_ev: Dictionary = {
				"type": "enemy_attack",
				"uid": euid,
				"from_tile": from_tile,
				"tiles": intent_tiles.duplicate(),
				"dmg": dmg,
				"hit_player": hit_player,
				"dodged": dodged,
				"evaded_by_dodge": evaded_by_dodge,
			}
			atk_ev.merge(_make_enemy_step_snapshot(e), true)
			state.push_visual_event(atk_ev)

			if ff:
				var hit_other_uids: Dictionary[int, bool] = {}
				for t: int in intent_tiles:
					var occ: Dictionary = state.get_entity_at_tile(t)
					if str(occ.get("kind", "")) == "enemy":
						var ouid: int = int(occ.get("uid", -1))
						if ouid != euid and not hit_other_uids.has(ouid):
							hit_other_uids[ouid] = true
							state.logs.append("FRIENDLY_FIRE %s->%d" % [eid, ouid])
							deal_direct_damage_to_enemy(ouid, dmg, false, "friendly_fire")
					elif str(occ.get("kind", "")) == "obstacle":
						var o_uid: int = int(occ.get("uid", -1))
						var ob: Dictionary = state.get_obstacle_by_uid(o_uid)
						if not ob.is_empty():
							ob["hp"] = int(ob.get("hp", 0)) - dmg
							if int(ob.get("hp", 0)) <= 0:
								_destroy_obstacle(ob)

		if act.has("self_shield"):
			var sh_gain: int = int(roundf(float(act.get("self_shield", 0))))
			e["shield"] = int(e.get("shield", 0)) + sh_gain
			if sh_gain > 0:
				var sh_ev: Dictionary = {
					"type": "enemy_shield",
					"uid": euid,
					"tile": int(e.get("tile", from_tile)),
					"amount": sh_gain,
				}
				sh_ev.merge(_make_enemy_step_snapshot(e), true)
				state.push_visual_event(sh_ev)
		if act.has("move_toward_player"):
			var mv_pre: int = int(e.get("tile", from_tile))
			var mv_from: int = GridSystem.enemy_closest_tile(state, e, state.player_tile)
			var mv_dir: Vector2i = GridSystem.direction_toward(state, mv_from, state.player_tile)
			GridSystem.displace_unit_dir(state, "enemy", euid, mv_dir, int(roundf(float(act.get("move_toward_player", 1)))), self)
			var mv_post: int = int(e.get("tile", mv_pre))
			if mv_post != mv_pre:
				var mv_ev: Dictionary = {
					"type": "enemy_move",
					"uid": euid,
					"from_tile": mv_pre,
					"to_tile": mv_post,
				}
				mv_ev.merge(_make_enemy_step_snapshot(e), true)
				state.push_visual_event(mv_ev)
				_try_trigger_tactical_traps(e, "on_move")
		if act.has("push_player") and intent_tiles.has(state.player_tile):
			# Negative = knock the player away from the attacker, positive = yank toward it.
			var pp: int = int(roundf(float(act.get("push_player", -1))))
			var pp_from: int = GridSystem.enemy_closest_tile(state, e, state.player_tile)
			var pp_dir: Vector2i = GridSystem.direction_away(state, pp_from, state.player_tile)
			if pp > 0:
				pp_dir = -pp_dir
			GridSystem.displace_unit_dir(state, "player", 0, pp_dir, absi(pp), self)
			ProstheticArmSystem.on_player_heavy_hit_or_displaced(self, "forced_displace")
			if not retaliate_triggered:
				retaliate_triggered = _try_trigger_push_retaliate(e)
		if act.has("absorb_debris_shield_per_tile") and bool(e.get("alive", false)):
			var a_per: int = int(roundf(float(act.get("absorb_debris_shield_per_tile", 1000))))
			var a_min: int = int(roundf(float(act.get("absorb_debris_min_shield", 0))))
			_enemy_absorb_debris_to_shield(e, a_per, a_min)
		if bool(act.get("spawn_edge_debris", false)) and bool(e.get("alive", false)):
			_spawn_edge_debris_tiles(2, 2)
		if act.has("self_heat_stack") and bool(e.get("alive", false)):
			var hs_add: int = maxi(1, int(roundf(float(act.get("self_heat_stack", 1)))))
			var e_hsts: Dictionary = e.get("statuses", {}) as Dictionary
			_add_status(e_hsts, "heat_stack", hs_add, 99, true)
			var cur_hs: Dictionary = e_hsts["heat_stack"] as Dictionary
			cur_hs["value"] = mini(4, int(cur_hs.get("value", 1)))
			e["statuses"] = e_hsts
			state.logs.append("ENEMY_HEAT_STACK %s -> %d" % [eid, int(cur_hs["value"])])
		if bool(act.get("purge_self_burn", false)) and bool(e.get("alive", false)):
			_enemy_purge_burn_and_fire(e)
		if act.has("self_charge") and bool(e.get("alive", false)):
			var sc_add: int = maxi(1, int(roundf(float(act.get("self_charge", 1)))))
			var e_csts: Dictionary = e.get("statuses", {}) as Dictionary
			_add_status(e_csts, "charge", sc_add, 4, true)
			var cur_sc: Dictionary = e_csts["charge"] as Dictionary
			cur_sc["value"] = mini(4, int(cur_sc.get("value", 1)))
			e["statuses"] = e_csts
			state.logs.append("ENEMY_SELF_CHARGE %s -> %d" % [eid, int(cur_sc["value"])])
		if bool(act.get("emp_discharge", false)) and bool(e.get("alive", false)):
			var e_dsts: Dictionary = e.get("statuses", {}) as Dictionary
			var consumed_ch: int = int((e_dsts.get("charge", {}) as Dictionary).get("value", 0))
			if e_dsts.has("charge"):
				e_dsts.erase("charge")
				e["statuses"] = e_dsts
			state.logs.append("ENEMY_EMP_DISCHARGE %s stacks=%d" % [eid, consumed_ch])
		if act.has("self_anchor_turns") and bool(e.get("alive", false)):
			# CH07 沉锚锁地：自身锚定 N 个玩家回合免疫推拉（回合末结算会先衰减 1 次，故 +1）
			var anc_turns: int = maxi(1, int(roundf(float(act.get("self_anchor_turns", 2))))) + 1
			var e_asts: Dictionary = e.get("statuses", {}) as Dictionary
			_add_status(e_asts, "anchored", 1, anc_turns, false)
			e["statuses"] = e_asts
			state.logs.append("ENEMY_SELF_ANCHOR %s %dt" % [eid, anc_turns])
		if act.has("random_wells") and bool(e.get("alive", false)):
			_spawn_random_gravity_wells(maxi(1, int(roundf(float(act.get("random_wells", 2))))), maxi(1, int(roundf(float(act.get("random_wells_turns", 2))))))
		if act.has("ep_drain"):
			var drain_amt: int = maxi(1, int(roundf(float(act.get("ep_drain", 1)))))
			if int(e.get("weak_rotate_period", 0)) > 0 and bool(e.get("weak_hit_this_turn", false)):
				drain_amt = int(floor(float(drain_amt) / 2.0))
			if drain_amt > 0:
				state.pending_ep_drain += drain_amt
				state.logs.append("PLAYER_EP_DRAIN_NEXT -%d" % drain_amt)
		if act.has("channel_transfer_shield") and bool(e.get("alive", false)):
			var ct_sh: int = maxi(50, int(roundf(float(act.get("channel_transfer_shield", 3000)))))
			var ct_heal: int = maxi(0, int(roundf(float(act.get("channel_transfer_heal", 2500)))))
			var ct_post_sh: int = maxi(0, int(roundf(float(act.get("channel_transfer_post_shield", 1500)))))
			e["shield"] = int(e.get("shield", 0)) + ct_sh
			var ct_sts: Dictionary = e.get("statuses", {}) as Dictionary
			ct_sts["channel_transfer"] = { "value": ct_heal, "post_shield": ct_post_sh, "turns": 2 }
			e["statuses"] = ct_sts
			state.logs.append("CHANNEL_TRANSFER_START %s shield+%d heal=%d" % [eid, ct_sh, ct_heal])
			state.push_visual_event({ "type": "channel_start", "uid": euid, "tile": int(e.get("tile", from_tile)), "shield": ct_sh, "heal": ct_heal })
		if act.has("rewrite_weather"):
			rewrite_weather(str(act.get("rewrite_weather", "")), 0, 2, false)
		if act.has("lock_weather_turns"):
			state.weather_lock_turns = maxi(state.weather_lock_turns, int(roundf(float(act.get("lock_weather_turns", 0)))))
		if act.has("place_tile"):
			var pt_target_mode: String = str(act.get("place_tile_target", ""))
			var pt_tile: int = int(e.get("tile", 0))
			if pt_target_mode == "player":
				pt_tile = state.player_tile
			elif pt_target_mode == "target":
				if intent_tiles.has(state.player_tile):
					pt_tile = state.player_tile
				elif not intent_tiles.is_empty():
					var best_pt: int = intent_tiles[0]
					var best_pd: int = 999
					for cand_t: int in intent_tiles:
						var cd: int = GridSystem.manhattan(state, cand_t, state.player_tile)
						if cd < best_pd:
							best_pd = cd
							best_pt = cand_t
					pt_tile = best_pt
				else:
					pt_tile = state.player_tile
			elif pt_target_mode == "" and str(act.get("range_pattern", "")) == "player_and_adj":
				pt_tile = state.player_tile
			var pt_id: String = str(act.get("place_tile", ""))
			var pt_turns: int = int(roundf(float(act.get("place_tile_turns", 2))))
			GridSystem.place_tile(state, pt_tile, pt_id, pt_turns, self, false)
			var tp_ev: Dictionary = {
				"type": "tile_placed",
				"uid": euid,
				"tile": pt_tile,
				"tile_id": pt_id,
				"turns": pt_turns,
			}
			tp_ev.merge(_make_enemy_step_snapshot(e), true)
			state.push_visual_event(tp_ev)
			if bool(act.get("place_tile_also_adj", false)):
				var adj_t: int = -1
				if state.tile_x(pt_tile) > 0:
					adj_t = pt_tile - 1
				else:
					var n4: Array[int] = GridSystem.neighbors4(state, pt_tile)
					if not n4.is_empty():
						adj_t = n4[0]
				if adj_t >= 0 and adj_t < state.grid_size:
					GridSystem.place_tile(state, adj_t, pt_id, pt_turns, self, false)
					var tp_ev2: Dictionary = {
						"type": "tile_placed",
						"uid": euid,
						"tile": adj_t,
						"tile_id": pt_id,
						"turns": pt_turns,
					}
					tp_ev2.merge(_make_enemy_step_snapshot(e), true)
					state.push_visual_event(tp_ev2)
		if act.has("random_fire_tiles") and bool(e.get("alive", false)):
			_spawn_random_fire_tiles(maxi(1, int(roundf(float(act.get("random_fire_tiles", 2))))), maxi(1, int(roundf(float(act.get("random_fire_turns", 2))))))
		if act.has("detonate_fire_tiles_dmg") and bool(e.get("alive", false)):
			var per_fire: int = maxi(50, int(roundf(float(act.get("detonate_fire_tiles_dmg", 350)))))
			var det_cap: int = maxi(per_fire, int(roundf(float(act.get("detonate_fire_tiles_cap", 1050)))))
			var fire_tiles: Array[int] = []
			for ft_i: int in range(state.grid_size):
				var fkind: String = str(state.tile_effects[ft_i].get("kind", ""))
				if fkind == "fire" or fkind == "lava":
					fire_tiles.append(ft_i)
			if not fire_tiles.is_empty():
				var det_total: int = mini(det_cap, fire_tiles.size() * per_fire)
				for ft_c: int in fire_tiles:
					state.tile_effects[ft_c] = {}
				_apply_enemy_attack_to_player(det_total, false)
				state.logs.append("BOSS_DETONATE_FIRE_TILES %s count=%d dmg=%d" % [eid, fire_tiles.size(), det_total])
		if act.has("mark_player_tiles"):
			var marked: Array[int] = [state.player_tile]
			marked.append_array(GridSystem.neighbors4(state, state.player_tile))
			marked.sort()
			e["locked_tiles"] = marked
		if act.has("lock_element_turns"):
			state.element_lock_turns = maxi(state.element_lock_turns, int(roundf(float(act.get("lock_element_turns", 2)))))
		var lock_el_act: String = str(act.get("lock_element", ""))
		if lock_el_act != "":
			if not state.element_locked_ids.has(lock_el_act):
				state.element_locked_ids.append(lock_el_act)
			state.element_locked_turns = maxi(state.element_locked_turns, int(roundf(float(act.get("lock_element_turns", 2)))))
		if act.has("add_player_overload"):
			add_overload(int(roundf(float(act.get("add_player_overload", 0)))))
		if act.has("heal_self"):
			var h_self: int = int(roundf(float(act.get("heal_self", 0))))
			if h_self > 0 and bool(e.get("alive", false)):
				var max_h: int = int(e.get("max_hp", 1))
				e["hp"] = mini(max_h, int(e.get("hp", 0)) + h_self)
				state.logs.append("ENEMY_HEAL %s +%d" % [eid, h_self])
		var aps: String = str(act.get("apply_player_status", ""))
		if aps != "":
			var aps_val: int = int(roundf(float(act.get("apply_player_status_value", 30))))
			var aps_turns: int = maxi(1, int(roundf(float(act.get("apply_player_status_turns", 1)))))
			_add_status(state.player_statuses, aps, aps_val, aps_turns, false)
		if bool(act.get("flip_day_night", false)) and state.day_night_zones:
			state.day_side = "left" if state.day_side == "right" else "right"
			state.logs.append("DAY_NIGHT_FLIP -> %s" % state.day_side)
			state.push_visual_event({ "type": "day_night_flip", "day_side": state.day_side })
		if bool(act.get("teleport_away", false)) and not GridSystem.is_enemy_rooted(state, e):
			var tp_pre: int = int(e.get("tile", from_tile))
			var dest: int = GridSystem.find_open_tile_far_from_player(state, 2, int(e.get("size_tiles", 1)), euid)
			if dest >= 0 and dest != tp_pre:
				e["tile"] = dest
				var tp_mv: Dictionary = {
					"type": "enemy_move",
					"uid": euid,
					"from_tile": tp_pre,
					"to_tile": dest,
				}
				tp_mv.merge(_make_enemy_step_snapshot(e), true)
				state.push_visual_event(tp_mv)

		var end_ev: Dictionary = {
			"type": "enemy_action_end",
			"uid": euid,
		}
		end_ev.merge(_make_enemy_step_snapshot(e), true)
		state.push_visual_event(end_ev)
		return true


func _settle_end_of_turn() -> void:
	# Enemy burn DoT, radiation_field stacking, and status decay
	for e: Dictionary in state.get_alive_enemies():
		var e_tile: int = int(e.get("tile", -1))
		if e_tile >= 0 and e_tile < state.tile_effects.size():
			var e_te: Dictionary = state.tile_effects[e_tile]
			if str(e_te.get("kind", "")) == "radiation_field":
				_apply_pollution(e, 0, 1)
		var on_fissure: bool = false
		for et_idx: int in GridSystem.enemy_footprint(state, e):
			if et_idx >= 0 and et_idx < state.tile_effects.size() and str(state.tile_effects[et_idx].get("kind", "")) == "thermal_fissure":
				on_fissure = true
				break
		if on_fissure and bool(e.get("alive", false)):
			deal_direct_damage_to_enemy(int(e.get("uid", -1)), 150, true, "thermal_fissure")
		var on_charged: bool = false
		for et_c: int in GridSystem.enemy_footprint(state, e):
			if et_c >= 0 and et_c < state.tile_effects.size() and str(state.tile_effects[et_c].get("kind", "")) == "charged_field":
				on_charged = true
				break
		if on_charged and bool(e.get("alive", false)):
			var e_ch_s: Dictionary = e.get("statuses", {}) as Dictionary
			_add_status(e_ch_s, "charge", 1, 4, true)
			var cur_ec: Dictionary = e_ch_s["charge"] as Dictionary
			cur_ec["value"] = mini(4, int(cur_ec.get("value", 1)))
			e["statuses"] = e_ch_s
			state.logs.append("CHARGED_FIELD_ENEMY %s -> %d" % [str(e.get("enemy_id", "")), int(cur_ec["value"])])
		# CH07 超频沉锚重域：重力井/奇点井内敌人回合末额外受压伤
		var wc_dmg: int = int(roundf(float(state.get_effective_weather_dict().get("well_crush_dmg", 0))))
		if wc_dmg > 0 and bool(e.get("alive", false)) and GridSystem.is_enemy_in_well(state, e):
			deal_direct_damage_to_enemy(int(e.get("uid", -1)), wc_dmg, false, "well_crush")
			state.logs.append("WELL_CRUSH %s %d" % [str(e.get("enemy_id", "")), wc_dmg])
		var sts: Dictionary = e.get("statuses", {}) as Dictionary
		if sts.has("burn"):
			var bd: Dictionary = sts["burn"] as Dictionary
			var b_dmg: int = int(bd.get("value", 0))
			deal_direct_damage_to_enemy(int(e.get("uid", -1)), b_dmg, true, "burn_dot")
		# 热能·低温「霜灼」：回合末无视护盾穿透冻伤
		if sts.has("frostburn") and bool(e.get("alive", false)):
			var fbd: Dictionary = sts["frostburn"] as Dictionary
			var fb_dmg: int = maxi(0, int(fbd.get("value", 250)))
			if fb_dmg > 0:
				deal_direct_damage_to_enemy(int(e.get("uid", -1)), fb_dmg, true, "frostburn_dot")
		# 生化「酸蚀」：回合末持续熔毁敌方护盾（并在战斗中消解机械体抗性）
		if sts.has("corrode") and bool(e.get("alive", false)):
			var crd: Dictionary = sts["corrode"] as Dictionary
			var melt_amt: int = maxi(0, int(crd.get("value", 400)))
			var cur_esh_c: int = int(e.get("shield", 0))
			if melt_amt > 0 and cur_esh_c > 0:
				var melted: int = mini(cur_esh_c, melt_amt)
				e["shield"] = cur_esh_c - melted
				state.stats_corrode_melts += 1
				state.logs.append("CORRODE_MELT %s -%d" % [str(e.get("enemy_id", "")), melted])
				_check_channel_transfer_shield_break(e, cur_esh_c)
		# 辐射「污染」：回合末按污染强度掉血（无视护盾），机械敌人只受 mechanical_pct%
		if sts.has("pollution") and bool(e.get("alive", false)):
			var p_dmg: int = pollution_tick_damage(e)
			if p_dmg > 0:
				deal_direct_damage_to_enemy(int(e.get("uid", -1)), p_dmg, true, "pollution_dot")
		# CH13 凡恩换体蓄力结算：若玩家在蓄力回合内未能用逆熵脉冲或破盾打断，回合末回复 2500 HP + 1500 盾（绝不回满血）
		if sts.has("channel_transfer") and bool(e.get("alive", false)):
			var ct_d: Dictionary = sts["channel_transfer"] as Dictionary
			if int(ct_d.get("turns", 0)) == 1:
				var ct_h: int = maxi(0, int(ct_d.get("value", 2500)))
				var ct_ps: int = maxi(0, int(ct_d.get("post_shield", 1500)))
				var max_h_ct: int = int(e.get("max_hp", 1))
				if ct_h > 0:
					e["hp"] = mini(max_h_ct, int(e.get("hp", 0)) + ct_h)
				if ct_ps > 0:
					e["shield"] = int(e.get("shield", 0)) + ct_ps
				state.logs.append("CHANNEL_TRANSFER_COMPLETE %s +%dHP +%dSH" % [str(e.get("enemy_id", "")), ct_h, ct_ps])
				state.push_visual_event({
					"type": "channel_complete",
					"uid": int(e.get("uid", -1)),
					"tile": int(e.get("tile", 0)),
					"heal": ct_h,
					"shield": ct_ps,
				})
		_decay_status_dict(sts)
		e["statuses"] = sts
		# CH13 天幕·牧者七系弱点确定性轮换（每 weak_rotate_period 回合切换下一弱点）
		var wr_period: int = int(e.get("weak_rotate_period", 0))
		var wr_order: Array = e.get("weak_rotate_order", []) as Array
		if wr_period > 0 and not wr_order.is_empty() and bool(e.get("alive", false)) and (state.turn % wr_period) == 0:
			var next_idx: int = (int(e.get("weak_rotate_index", 0)) + 1) % wr_order.size()
			e["weak_rotate_index"] = next_idx
			var next_el: String = str(wr_order[next_idx])
			e["weak"] = next_el
			state.logs.append("WEAK_ROTATE %s -> %s" % [str(e.get("enemy_id", "")), next_el])
			state.push_visual_event({
				"type": "weak_rotate",
				"uid": int(e.get("uid", -1)),
				"element": next_el,
				"turn": state.turn,
			})

	# Weather end-of-turn hazard
	var w: Dictionary = state.get_effective_weather_dict()
	var hazard: int = int(roundf(float(w.get("end_turn_hazard_dmg", 0))))
	if hazard > 0:
		for e: Dictionary in state.get_alive_enemies():
			deal_direct_damage_to_enemy(int(e.get("uid", -1)), hazard, true, "weather_hazard")
		_apply_hazard_to_player(hazard)
	# CH12 古日周期灼烧：每 periodic_hazard_period 回合末对全场造成无视护盾热伤
	var p_haz_period: int = int(roundf(float(w.get("periodic_hazard_period", 0))))
	var p_haz_dmg: int = int(roundf(float(w.get("periodic_hazard_dmg", 0))))
	if p_haz_period > 0 and p_haz_dmg > 0 and (state.turn % p_haz_period) == 0:
		for e: Dictionary in state.get_alive_enemies():
			deal_direct_damage_to_enemy(int(e.get("uid", -1)), p_haz_dmg, true, "periodic_weather_hazard")
		_apply_hazard_to_player(p_haz_dmg)
		state.logs.append("PERIODIC_WEATHER_HAZARD turn=%d dmg=%d" % [state.turn, p_haz_dmg])
		state.push_visual_event({ "type": "ancient_sun_pulse", "dmg": p_haz_dmg, "turn": state.turn })
	var end_ov: int = int(roundf(float(w.get("end_turn_overload", 0))))
	if end_ov > 0:
		add_overload(end_ov)

	# CH13 天幕接收层吸取（receiver_veil）：每 receiver_drain_period 回合末吸取护盾并削减下回合 EP；解开三节点后自动抑制
	var rd_period: int = int(roundf(float(w.get("receiver_drain_period", 0))))
	if rd_period > 0 and not state.receiver_disabled and (state.turn % rd_period) == 0:
		var any_wr_hit: bool = false
		for ae_wr: Dictionary in state.get_alive_enemies():
			if int(ae_wr.get("weak_rotate_period", 0)) > 0 and bool(ae_wr.get("weak_hit_this_turn", false)):
				any_wr_hit = true
				break
		var rd_sh_pct: int = clampi(int(roundf(float(w.get("receiver_drain_shield_pct", 0)))), 0, 100)
		var rd_ep: int = maxi(0, int(roundf(float(w.get("receiver_drain_ep", 0)))))
		if any_wr_hit:
			rd_sh_pct = int(floor(float(rd_sh_pct) / 2.0))
			rd_ep = int(floor(float(rd_ep) / 2.0))
		var drained_sh: int = 0
		if rd_sh_pct > 0 and state.player_shield > 0:
			drained_sh = int(floor(float(state.player_shield * rd_sh_pct) / 100.0))
			state.player_shield = maxi(0, state.player_shield - drained_sh)
		if rd_ep > 0:
			state.pending_ep_drain += rd_ep
		if drained_sh > 0 or rd_ep > 0:
			state.logs.append("RECEIVER_VEIL_DRAIN -sh=%d -ep=%d" % [drained_sh, rd_ep])
			state.push_visual_event({
				"type": "receiver_drain",
				"tile": state.player_tile,
				"shield": drained_sh,
				"ep": rd_ep,
			})

	# CH08 极夜风带：每回合末顺风推未锚定敌人 1 格（撞墙/撞人触发标准 400 碰撞伤）；玩家未带盾且未锚定时顺风漂移 1 格
	var wind_push: int = int(roundf(float(w.get("wind_push_per_turn", 0))))
	if wind_push > 0:
		_settle_wind_band_gust(wind_push, bool(w.get("wind_push_all_enemies", false)))

	# CH11 长庚潮汐：奇数回合末向右（远离玩家）漂移 1 格，偶数回合末向左（拉近玩家）漂移 1 格；重力井内或锚定单位免疫
	var tidal_steps: int = int(roundf(float(w.get("tidal_pull_per_turn", 0))))
	if tidal_steps > 0:
		_settle_long_dusk_tide(tidal_steps)

	# 回合末压碎护盾（战斗规则 / 星象 / Boss 阶段字段 end_turn_shield_crush_pct，取最大值；默认 0；重力重壁垒免疫压碎）
	var crush_pct: int = get_end_turn_shield_crush_pct()
	if crush_pct > 0 and state.player_shield > 0 and not state.player_statuses.has("mass_barrier"):
		var crushed: int = int(floor(float(state.player_shield * crush_pct) / 100.0))
		if crushed > 0:
			state.player_shield = maxi(0, state.player_shield - crushed)
			state.logs.append("SHIELD_CRUSH -%d (%d%%)" % [crushed, crush_pct])
			state.push_visual_event({
				"type": "shield_crush",
				"tile": state.player_tile,
				"amount": crushed,
				"pct": crush_pct,
			})

	# 比邻星 b 昼夜半场：玩家回合末处于永夜区回复 200 生命（50 倍数）
	if state.day_night_zones and not state.is_tile_in_day_zone(state.player_tile):
		_heal_player(200, "eternal_night_zone")

	# 蒂加登星 b 地热裂隙：玩家回合末站立其上受 150 无视盾热伤且 +500 过载
	if state.player_tile >= 0 and state.player_tile < state.tile_effects.size():
		if str(state.tile_effects[state.player_tile].get("kind", "")) == "thermal_fissure":
			_apply_hazard_to_player(150)
			add_overload(500)
			state.logs.append("THERMAL_FISSURE_PLAYER %d" % state.player_tile)
		elif str(state.tile_effects[state.player_tile].get("kind", "")) == "charged_field":
			_apply_hazard_to_player(150)
			add_overload(500)
			state.logs.append("CHARGED_FIELD_PLAYER %d" % state.player_tile)
		elif str(state.tile_effects[state.player_tile].get("kind", "")) == "blight_mat":
			var bm_sh: int = int(roundf(float(state.gd.get_tile("blight_mat").get("player_shield_end_turn", 200))))
			if bm_sh > 0:
				gain_player_shield(bm_sh)
				state.logs.append("BLIGHT_MAT_PLAYER_SHIELD +%d" % bm_sh)

	# Overheat residue in hand triggers self-damage
	for ci: CardInstance in state.hand:
		if ci.card_id == "overheat_residue":
			var res_dmg: int = 400
			if state.has_module("overdrive_reactor"):
				res_dmg = 200
			_apply_self_damage(res_dmg, true)

	# End overdrive: reset overload and shuffle 1 overheat_residue into discard
	if state.in_overdrive:
		state.in_overdrive = false
		state.overload = 0
		_create_card_instance("overheat_residue", [], state.discard_pile)
		state.logs.append("OVERDRIVE_ENDED +residue")

	# CH10 暖核：玩家回合末自愈 250 HP（不触发 heal 卡牌强消耗校验）
	if state.player_statuses.has("warm_core"):
		var wc_eot: Dictionary = state.player_statuses["warm_core"] as Dictionary
		if int(wc_eot.get("turns", 0)) > 0:
			var wc_heal: int = maxi(50, int(wc_eot.get("value", 250)))
			_heal_player(wc_heal, "warm_core")
			state.logs.append("WARM_CORE_HEAL +%d" % wc_heal)

	# Decay player statuses, element lock, tiles, obstacles, summons
	_decay_status_dict(state.player_statuses)
	if state.element_lock_turns > 0:
		state.element_lock_turns -= 1
	if state.element_locked_turns > 0:
		state.element_locked_turns -= 1
		if state.element_locked_turns <= 0:
			state.element_locked_ids.clear()

	# 播种机 A-7 二阶段自爆倒计时：从 self_destruct_turn 起每回合末对玩家造成固定伤害（无视护盾）
	for e_self: Dictionary in state.get_alive_enemies():
		if int(e_self.get("phase", 1)) < 2:
			continue
		var edef_sd: Dictionary = state.gd.get_enemy(str(e_self.get("enemy_id", "")))
		var p2_sd: Dictionary = edef_sd.get("phase2", {}) as Dictionary
		var sd_turn: int = int(roundf(float(p2_sd.get("self_destruct_turn", 0))))
		var sd_dmg: int = int(roundf(float(p2_sd.get("self_destruct_dmg", 0))))
		if sd_turn > 0 and sd_dmg > 0 and state.turn >= sd_turn:
			state.logs.append("BOSS_SELF_DESTRUCT +%d" % (state.turn - sd_turn + 1))
			_apply_enemy_attack_to_player(sd_dmg, true)
		break

	for t: int in range(state.grid_size):
		var te: Dictionary = state.tile_effects[t]
		if not te.is_empty():
			te["turns"] = int(te.get("turns", 1)) - 1
			if int(te.get("turns", 0)) <= 0:
				state.tile_effects[t] = {}

	for o: Dictionary in state.obstacles:
		if bool(o.get("alive", false)):
			o["turns"] = int(o.get("turns", 1)) - 1
			if int(o.get("turns", 0)) <= 0:
				o["alive"] = false

	var kept_summons: Array[Dictionary] = []
	for s: Dictionary in state.summons:
		s["turns"] = int(s.get("turns", 1)) - 1
		if int(s.get("turns", 0)) > 0:
			kept_summons.append(s)
	state.summons = kept_summons

	var kept_traps: Array[Dictionary] = []
	for tr: Dictionary in state.tactical_traps:
		tr["turns"] = int(tr.get("turns", 1)) - 1
		if int(tr.get("turns", 0)) > 0:
			kept_traps.append(tr)
	state.tactical_traps = kept_traps


func _apply_enemy_attack_to_player(dmg: int, ignore_shield: bool = false) -> void:
	if dmg <= 0:
		return
	if state.player_dodge > 0:
		state.player_dodge -= 1
		state.logs.append("PLAYER_DODGED %d" % dmg)
		state.push_visual_event({
			"type": "dodge",
			"tile": state.player_tile,
			"avoided": dmg,
		})
		return
	if dmg >= 800:
		ProstheticArmSystem.on_player_heavy_hit_or_displaced(self, "heavy_hit")
	var sh_before: int = state.player_shield
	var absorbed: int = 0 if ignore_shield else mini(state.player_shield, dmg)
	state.player_shield -= absorbed
	var sh_broken: bool = (sh_before > 0 and state.player_shield == 0)
	var hp_loss: int = dmg - absorbed
	state.player_hp = maxi(0, state.player_hp - hp_loss)
	state.push_visual_event({
		"type": "damage",
		"kind": "player",
		"uid": 0,
		"tile": state.player_tile,
		"amount": hp_loss,
		"shield_absorbed": absorbed,
		"shield_broken": sh_broken,
		"element": "enemy",
		"weak": false,
		"ignore_shield": false,
		"reason": "enemy_attack",
	})


func _apply_hazard_to_player(dmg: int) -> void:
	var h: int = dmg
	if state.has_module("thermal_shield_vent"):
		h = int(floor(float(h) / 2.0))
		gain_player_shield(300)
	if state.in_overdrive:
		h = int(floor(float(h * int(roundf(float(state.gd.run_config.get("overdrive_in_mult_pct", 200))))) / 100.0))
	state.player_hp = maxi(0, state.player_hp - h)
	state.push_visual_event({
		"type": "damage",
		"kind": "player",
		"uid": 0,
		"tile": state.player_tile,
		"amount": h,
		"shield_absorbed": 0,
		"element": "thermal",
		"weak": false,
		"ignore_shield": true,
		"reason": "hazard",
	})


func _apply_self_damage(dmg: int, ignore_shield: bool) -> void:
	if dmg <= 0:
		return
	var hp_loss: int = dmg
	var absorbed: int = 0
	var sh_broken: bool = false
	if not ignore_shield:
		var sh_before: int = state.player_shield
		absorbed = mini(state.player_shield, dmg)
		state.player_shield -= absorbed
		sh_broken = (sh_before > 0 and state.player_shield == 0)
		hp_loss = dmg - absorbed
	state.player_hp = maxi(0, state.player_hp - hp_loss)
	state.push_visual_event({
		"type": "damage",
		"kind": "player",
		"uid": 0,
		"tile": state.player_tile,
		"amount": hp_loss,
		"shield_absorbed": absorbed,
		"shield_broken": sh_broken,
		"element": "enemy",
		"weak": false,
		"ignore_shield": ignore_shield,
		"reason": "self_damage",
	})


func _apply_burn(enemy: Dictionary, base_val: int, base_turns: int) -> void:
	var val: int = base_val + state.furnace_burn_bonus
	var turns: int = base_turns
	var psts: Dictionary = state.player_statuses
	if psts.has("burn_mult_turn"):
		var bmt: Dictionary = psts["burn_mult_turn"] as Dictionary
		val = int(floor(float(val * (100 + int(bmt.get("value", 0)))) / 100.0))
	if psts.has("next_thermal_extra_turn"):
		var nte: Dictionary = psts["next_thermal_extra_turn"] as Dictionary
		turns += int(nte.get("value", 1))
		psts.erase("next_thermal_extra_turn")
	# 模块：日冕炉（热能灼烧 +1 回合）
	if state.has_module("solar_furnace"):
		turns += _module_effect_value("solar_furnace", 1)

	var sts: Dictionary = enemy.get("statuses", {}) as Dictionary
	if sts.has("burn"):
		var cur: Dictionary = sts["burn"] as Dictionary
		cur["value"] = maxi(int(cur.get("value", 0)), val)
		cur["turns"] = mini(5, int(cur.get("turns", 0)) + turns)
	else:
		sts["burn"] = { "value": val, "turns": mini(5, turns) }
	enemy["statuses"] = sts

	# Solar storm overclock splashes 200 to all enemies on ignite
	var w: Dictionary = state.get_effective_weather_dict()
	var splash: int = int(roundf(float(w.get("ignite_splash_all_dmg", 0))))
	if splash > 0:
		for other: Dictionary in state.get_alive_enemies():
			deal_direct_damage_to_enemy(int(other.get("uid", -1)), splash, false, "solar_storm_ignite")


func _add_status(sts: Dictionary, st_name: String, val: int, turns: int, additive: bool) -> void:
	if st_name == "stun" and sts.has("stun_immune"):
		return
	if sts.has(st_name):
		var cur: Dictionary = sts[st_name] as Dictionary
		cur["value"] = int(cur.get("value", 0)) + val if additive else maxi(int(cur.get("value", 0)), val)
		cur["turns"] = maxi(int(cur.get("turns", 0)), turns)
	else:
		sts[st_name] = { "value": val, "turns": turns }


func _decay_status_dict(sts: Dictionary) -> void:
	var to_remove: Array[String] = []
	for k_var: Variant in sts.keys():
		var k: String = str(k_var)
		var d: Dictionary = sts[k_var] as Dictionary
		var t: int = int(d.get("turns", 1))
		if t >= 90:
			continue
		t -= 1
		if t <= 0:
			to_remove.append(k)
		else:
			d["turns"] = t
	for rk: String in to_remove:
		sts.erase(rk)


func _resolve_enemy_targets(target_mode: String, target_euid: int) -> Array[Dictionary]:
	if target_mode == "all_enemies":
		return state.get_alive_enemies()
	if target_mode == "nearest_enemy":
		var alive_n: Array[Dictionary] = state.get_alive_enemies()
		if alive_n.is_empty():
			return []
		return [_find_nearest_enemy(alive_n)]
	if target_mode == "furthest_enemy":
		var alive_f: Array[Dictionary] = state.get_alive_enemies()
		if alive_f.is_empty():
			return []
		var best_f: Dictionary = alive_f[0]
		var best_fd: int = -1
		for ef: Dictionary in alive_f:
			var df: int = GridSystem.enemy_distance_to_tile(state, ef, state.player_tile)
			if df > best_fd:
				best_fd = df
				best_f = ef
		return [best_f]
	if target_mode == "adjacent_enemies":
		# 与玩家正交相邻（曼哈顿距离 1）的敌人，例如风壁把相邻敌人推远
		var adj: Array[Dictionary] = []
		for ae: Dictionary in state.get_alive_enemies():
			if GridSystem.enemy_distance_to_tile(state, ae, state.player_tile) <= 1:
				adj.append(ae)
		return adj
	var e: Dictionary = state.get_enemy_by_uid(target_euid)
	if not e.is_empty() and bool(e.get("alive", false)):
		return [e]
	return []


func _infer_card_target_kind(cdef: Dictionary) -> String:
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var od: Dictionary = op_raw as Dictionary
		var op_n: String = str(od.get("op", ""))
		if op_n == "move_to_tile":
			return "move_tile"
		if op_n == "spawn_obstacle":
			return "empty_tile"
		if op_n == "deep_well":
			return "tile"
		if op_n == "place_tile" and (str(od.get("target", "")) == "tile" or str(od.get("target", "")) == "tile_and_lr"):
			return "tile"
		if op_n == "pull_to_center" and str(od.get("center", "target_tile")) == "target_tile":
			return "tile"
		if (op_n == "gather_enemies" or op_n == "scatter_enemies") and str(od.get("center", "target_tile")) == "target_tile":
			return "tile"
		if str(od.get("target", "")) == "enemy":
			return "enemy"
	return "enemy"


## CH07 高重压境 / CH09 全海洋浮台：位移惩罚（星象 displacement_penalty 与 battle_opts 取大；生化牌在全海洋浮台豁免）。
func get_displacement_penalty(elem: String = "") -> int:
	var w: Dictionary = state.get_effective_weather_dict()
	var w_pen: int = int(roundf(float(w.get("displacement_penalty", 0))))
	var base_pen: int = maxi(0, maxi(w_pen, state.displacement_penalty_opt))
	if state.no_ground:
		base_pen = maxi(base_pen, 1)
	if base_pen <= 0:
		return 0
	if elem == "biochemical":
		var exempt: Array = w.get("displacement_penalty_exempt_elements", []) as Array
		if state.no_ground or exempt.has("biochemical"):
			return 0
	return base_pen


## 玩家自身位移牌在高重/全海洋浮台下距离 -N，但保底可移 1 格（防止 1 格走位牌彻底失效）。
func _apply_self_move_penalty(steps: int, elem: String = "") -> int:
	var pen: int = get_displacement_penalty(elem)
	if pen <= 0:
		return steps
	return maxi(1, steps - pen)


## 高重/全海洋浮台下每次自身位移额外 +500 过载（生化牌在浮台豁免）。
func _apply_high_g_move_overload(elem: String = "") -> void:
	if get_displacement_penalty(elem) > 0:
		add_overload(500)
		state.logs.append("HIGH_G_SELF_MOVE_OVERLOAD +500")


func _get_move_to_tile_max_steps(cdef: Dictionary) -> int:
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var od: Dictionary = op_raw as Dictionary
		if str(od.get("op", "")) == "move_to_tile":
			return maxi(1, int(roundf(float(od.get("max_steps", 2)))))
	return 1


# ---------------------------------------------------------------------------
# 2D displacement helpers
# ---------------------------------------------------------------------------

## Sorts enemies by Manhattan distance to the player (far first when `far_first`); ties by tile then uid.
func _sort_enemies_by_player_distance(arr: Array[Dictionary], far_first: bool) -> void:
	var ptile: int = state.player_tile
	var st_ref: BattleState = state
	arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: int = GridSystem.enemy_distance_to_tile(st_ref, a, ptile)
		var db: int = GridSystem.enemy_distance_to_tile(st_ref, b, ptile)
		if da != db:
			return da > db if far_first else da < db
		var ta: int = int(a.get("tile", 0))
		var tb: int = int(b.get("tile", 0))
		if ta != tb:
			return ta > tb if far_first else ta < tb
		return int(a.get("uid", 0)) < int(b.get("uid", 0))
	)


## move_self direction: explicit `direction` (negative delta reverses it), otherwise
## delta > 0 steps toward the nearest enemy and delta < 0 away from it.
func _resolve_move_self_dir(dir_name: String, delta: int) -> Vector2i:
	var forced: Vector2i = GridSystem.direction_from_name(dir_name)
	if forced != GridSystem.DIR_NONE:
		return forced if delta > 0 else -forced
	var alive: Array[Dictionary] = state.get_alive_enemies()
	var toward: Vector2i = GridSystem.DIR_RIGHT
	if not alive.is_empty():
		var nearest: Dictionary = _find_nearest_enemy(alive)
		var near_t: int = GridSystem.enemy_closest_tile(state, nearest, state.player_tile)
		var d: Vector2i = GridSystem.direction_toward(state, state.player_tile, near_t)
		if d != GridSystem.DIR_NONE:
			toward = d
	return toward if delta > 0 else -toward


## Tile the player would reach with a one-step move_self (delta sign picks toward/away from the
## nearest enemy); -1 when blocked by a wall or a unit. Read-only preview for bots and UI hints.
func preview_move_self_tile(delta: int, dir_name: String = "") -> int:
	if delta == 0:
		return state.player_tile
	var dir: Vector2i = _resolve_move_self_dir(dir_name, delta)
	var t: int = GridSystem.step(state, state.player_tile, dir)
	if t < 0 or not state.get_entity_at_tile(t).is_empty():
		return -1
	return t


## Pulls every alive enemy whose footprint is orthogonally adjacent to `center` toward it.
func _pull_adjacent_enemies_toward(center: int, steps: int) -> void:
	var to_pull: Array[int] = []
	for e: Dictionary in state.get_alive_enemies():
		if GridSystem.enemy_distance_to_tile(state, e, center) == 1:
			to_pull.append(int(e.get("uid", -1)))
	for euid: int in to_pull:
		var eref: Dictionary = state.get_enemy_by_uid(euid)
		if eref.is_empty() or not bool(eref.get("alive", false)):
			continue
		var from_t: int = GridSystem.enemy_closest_tile(state, eref, center)
		var dir: Vector2i = GridSystem.direction_toward(state, from_t, center)
		GridSystem.displace_unit_dir(state, "enemy", euid, dir, steps, self, 0, null, true)


## pull_to_center: drags enemies within Manhattan `radius` of a centre tile toward it, one tile at
## a time, never past the centre. A blocked step is a gather collision (both take collision damage).
func _execute_pull_to_center(op_dict: Dictionary, ctx: Dictionary, source_card: CardInstance) -> void:
	var center_mode: String = str(op_dict.get("center", "target_tile"))
	var target_euid: int = int(ctx.get("target_enemy_uid", -1))
	var center: int = -1
	if center_mode == "player":
		center = state.player_tile
	elif center_mode == "enemy_tile":
		var ce: Dictionary = state.get_enemy_by_uid(target_euid)
		if not ce.is_empty():
			center = int(ce.get("tile", -1))
	else:
		center = int(ctx.get("target_tile", -1))
	if not GridSystem.is_valid_tile(state, center):
		return
	var radius: int = maxi(0, int(roundf(float(op_dict.get("radius", 1)))))
	var max_steps: int = maxi(1, int(roundf(float(op_dict.get("steps", 1)))))
	var tgt_mode: String = str(op_dict.get("target", "all_enemies"))
	var targets: Array[Dictionary] = []
	for e: Dictionary in _resolve_enemy_targets(tgt_mode, target_euid):
		var d0: int = GridSystem.enemy_distance_to_tile(state, e, center)
		if d0 > 0 and d0 <= radius:
			targets.append(e)
	var st_ref: BattleState = state
	targets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: int = GridSystem.enemy_distance_to_tile(st_ref, a, center)
		var db: int = GridSystem.enemy_distance_to_tile(st_ref, b, center)
		if da != db:
			return da < db
		return int(a.get("uid", 0)) < int(b.get("uid", 0))
	)
	state.push_visual_event({ "type": "reaction", "id": "gravity_gather", "tile": center })
	for e: Dictionary in targets:
		var euid: int = int(e.get("uid", -1))
		for s: int in range(max_steps):
			if not bool(e.get("alive", false)):
				break
			if GridSystem.enemy_distance_to_tile(state, e, center) <= 0:
				break
			if s > 0 and GridSystem.is_enemy_rooted(state, e):
				break
			var from_t: int = GridSystem.enemy_closest_tile(state, e, center)
			var dir: Vector2i = GridSystem.direction_toward(state, from_t, center)
			if dir == GridSystem.DIR_NONE:
				break
			var leading: Array[int] = GridSystem.footprint_leading_tiles(state, int(e.get("tile", 0)), int(e.get("size_tiles", 1)), dir)
			if leading.has(-1):
				break
			var blocker: Dictionary = {}
			for lt: int in leading:
				var o: Dictionary = state.get_entity_at_tile(lt)
				if not o.is_empty() and not (str(o.get("kind", "")) == "enemy" and int(o.get("uid", -1)) == euid):
					blocker = o
					break
			if not blocker.is_empty():
				if not GridSystem.is_enemy_rooted(state, e):
					apply_collision_damage("enemy", euid, 100, source_card)
					apply_collision_damage(str(blocker.get("kind", "")), int(blocker.get("uid", -1)), 100, source_card)
				break
			var moved: int = GridSystem.displace_unit_dir(state, "enemy", euid, dir, 1, self, 0, source_card, true)
			if moved <= 0:
				break


# ---------------------------------------------------------------------------
# 七元素扩展：气压 / 辐射 / 生化 + 模块 + 护盾压碎（纯确定性规则）
# ---------------------------------------------------------------------------

## 读取模块 effect.value（缺省 default_val）。
func _module_effect_value(mod_id: String, default_val: int) -> int:
	var eff: Dictionary = state.gd.get_module(mod_id).get("effect", {}) as Dictionary
	return int(roundf(float(eff.get("value", default_val))))


## 本张牌是否消耗「下 N 张指定元素牌增伤」：结算元素匹配且组装后的 ops 含伤害时消耗 1 层，返回加成百分点。
func _consume_next_element_buff(resolved_elem: String, assembled: Array[Dictionary]) -> int:
	if state.next_element_dmg_charges <= 0 or resolved_elem == "universal" or resolved_elem != state.next_element_dmg_elem:
		return 0
	var has_dmg: bool = false
	for od: Dictionary in assembled:
		if str(od.get("op", "")) == "damage":
			has_dmg = true
			break
	if not has_dmg:
		return 0
	var pct: int = state.next_element_dmg_pct
	state.next_element_dmg_charges -= 1
	if state.next_element_dmg_charges <= 0:
		state.next_element_dmg_charges = 0
		state.next_element_dmg_pct = 0
		state.next_element_dmg_elem = ""
	return pct


## 气压牌的位移加成：压缩腔（pressure_boost 状态）+ 相变「增压」（×相变倍率）。非气压牌返回 0。
func _pressure_displacement_bonus(elem: String) -> int:
	if elem != "pressure":
		return 0
	var bonus: int = 0
	var pdef: Dictionary = state.gd.get_element("pressure")
	var pb_st: Dictionary = state.player_statuses.get("pressure_boost", {}) as Dictionary
	if int(pb_st.get("turns", 0)) > 0:
		var tr: Dictionary = pdef.get("trait", {}) as Dictionary
		bonus += maxi(0, int(roundf(float(tr.get("boost_push_bonus", 1)))))
	if state.pressurize_active:
		var ps: Dictionary = pdef.get("phase_shift", {}) as Dictionary
		bonus += maxi(0, int(roundf(float(ps.get("push_pull_bonus", 1))))) * maxi(1, state.phase_bonus_mult)
	return bonus


## 施加污染：value = 每回合末伤害（取较大值），turns = 层数（叠加，上限 pollution_max_stacks）。
func _apply_pollution(enemy: Dictionary, val: int, add_stacks: int) -> void:
	if add_stacks <= 0 or not bool(enemy.get("alive", false)):
		return
	var tr: Dictionary = state.gd.get_element("radiation").get("trait", {}) as Dictionary
	var cap: int = maxi(1, int(roundf(float(tr.get("pollution_max_stacks", 5)))))
	var dmg_val: int = val if val > 0 else int(roundf(float(tr.get("pollution_dmg", 200))))
	var sts: Dictionary = enemy.get("statuses", {}) as Dictionary
	if sts.has("pollution"):
		var cur: Dictionary = sts["pollution"] as Dictionary
		cur["value"] = maxi(int(cur.get("value", 0)), dmg_val)
		cur["turns"] = mini(cap, int(cur.get("turns", 0)) + add_stacks)
	else:
		sts["pollution"] = { "value": dmg_val, "turns": mini(cap, add_stacks) }
	enemy["statuses"] = sts


## 污染层数（= 剩余回合数）。
func pollution_stacks(enemy: Dictionary) -> int:
	var sts: Dictionary = enemy.get("statuses", {}) as Dictionary
	if not sts.has("pollution"):
		return 0
	return maxi(0, int((sts["pollution"] as Dictionary).get("turns", 0)))


## 回合末污染伤害：value，机械敌人 × mechanical_pct%（向下取整）；若已被生化酸蚀（corrode）则破除机械减免！
func pollution_tick_damage(enemy: Dictionary) -> int:
	var sts: Dictionary = enemy.get("statuses", {}) as Dictionary
	if not sts.has("pollution"):
		return 0
	var dmg: int = maxi(0, int((sts["pollution"] as Dictionary).get("value", 0)))
	if state.enemy_is_mechanical(enemy) and not sts.has("corrode"):
		var tr: Dictionary = state.gd.get_element("radiation").get("trait", {}) as Dictionary
		var mech_pct: int = clampi(int(roundf(float(tr.get("mechanical_pct", 50)))), 0, 100)
		dmg = int(floor(float(dmg * mech_pct) / 100.0))
	return dmg


## 裂变：主目标无污染 → 改为施加 fallback_stacks 层；否则对所有带污染敌人造成 层数×detonate_dmg_per_stack（无视护盾）并清空。
## AOE（无主目标）时：场上无人带污染 → 给命中的敌人各施加 1 层；否则引爆。
func _resolve_fission(hit_targets: Array[Dictionary], primary_uid: int) -> void:
	var ps: Dictionary = state.gd.get_element("radiation").get("phase_shift", {}) as Dictionary
	var per_stack: int = int(roundf(float(ps.get("detonate_dmg_per_stack", 150))))
	var fb_stacks: int = maxi(1, int(roundf(float(ps.get("fallback_stacks", 1)))))
	var any_polluted: bool = false
	for ae: Dictionary in state.get_alive_enemies():
		if pollution_stacks(ae) > 0:
			any_polluted = true
			break
	var primary: Dictionary = state.get_enemy_by_uid(primary_uid) if primary_uid != -1 else {}
	var primary_alive: bool = not primary.is_empty() and bool(primary.get("alive", false))
	var fallback: bool = false
	if primary_alive:
		fallback = pollution_stacks(primary) <= 0
	elif primary_uid == -1:
		fallback = not any_polluted
	if fallback:
		var fb_targets: Array[Dictionary] = []
		if primary_alive:
			fb_targets.append(primary)
		else:
			for ht: Dictionary in hit_targets:
				if bool(ht.get("alive", false)):
					fb_targets.append(ht)
		for ft: Dictionary in fb_targets:
			_apply_pollution(ft, 0, fb_stacks)
		state.logs.append("FISSION_SEED %d targets" % fb_targets.size())
		state.push_visual_event({ "type": "reaction", "id": "fission_seed", "tile": int(primary.get("tile", state.player_tile)) if primary_alive else state.player_tile })
		return
	var detonations: Array[Dictionary] = []
	for e2: Dictionary in state.get_alive_enemies():
		var stacks: int = pollution_stacks(e2)
		if stacks <= 0:
			continue
		detonations.append({ "uid": int(e2.get("uid", -1)), "dmg": stacks * per_stack })
		var s2: Dictionary = e2.get("statuses", {}) as Dictionary
		s2.erase("pollution")
		e2["statuses"] = s2
	for det: Dictionary in detonations:
		deal_direct_damage_to_enemy(int(det["uid"]), int(det["dmg"]), true, "fission")
	state.stats_reactions += 1 if not detonations.is_empty() else 0
	state.logs.append("FISSION_DETONATE %d targets" % detonations.size())


## 增殖：按本次生命伤害回复 heal_pct%（溢出转护盾），并给命中目标叠腐蚀（易伤）。
func _resolve_proliferate(hit_targets: Array[Dictionary], total_hp_dmg: int) -> void:
	var ps: Dictionary = state.gd.get_element("biochemical").get("phase_shift", {}) as Dictionary
	var heal_pct: int = maxi(0, int(roundf(float(ps.get("heal_pct", 30)))))
	var v_pct: int = maxi(0, int(roundf(float(ps.get("vulnerable_pct", 20)))))
	var v_turns: int = maxi(1, int(roundf(float(ps.get("vulnerable_turns", 2)))))
	var heal_amt: int = int(floor(float(total_hp_dmg * heal_pct) / 100.0))
	var overflow: int = _heal_player(heal_amt, "proliferate")
	if overflow > 0:
		gain_player_shield(overflow)
	for e: Dictionary in hit_targets:
		if bool(e.get("alive", false)):
			_add_status(e.get("statuses", {}) as Dictionary, "vulnerable", v_pct, v_turns, false)
	state.logs.append("PROLIFERATE heal %d overflow %d" % [heal_amt - overflow, overflow])


## 回复玩家生命（不超过上限）；返回未能回复的溢出量。
func _heal_player(amount: int, reason: String) -> int:
	if amount <= 0:
		return 0
	var before: int = state.player_hp
	state.player_hp = mini(state.player_max_hp, state.player_hp + amount)
	var healed: int = state.player_hp - before
	if healed > 0:
		state.push_visual_event({ "type": "heal", "tile": state.player_tile, "amount": healed, "reason": reason })
	return amount - healed


## 防御模块：高重反射（重力 ≥200% 的星象下每回合首次受击 -30%）、相位锚套件（每场首次范围攻击 -20%）。
func _apply_defensive_modules(hit_dmg: int, intent_tiles: Array[int]) -> int:
	var out: int = hit_dmg
	if state.player_dodge > 0:
		return out
	if state.has_module("high_g_reflex") and not state.high_g_reflex_used:
		var w: Dictionary = state.get_effective_weather_dict()
		var g_mult: int = int(roundf(float((w.get("element_mult_pct", {}) as Dictionary).get("gravity", 100))))
		if g_mult >= 200:
			state.high_g_reflex_used = true
			out = int(floor(float(out * (100 - _module_effect_value("high_g_reflex", 30))) / 100.0))
	if state.has_module("phase_anchor_kit") and not state.phase_anchor_kit_used and intent_tiles.size() > 1:
		state.phase_anchor_kit_used = true
		out = int(floor(float(out * (100 - _module_effect_value("phase_anchor_kit", 20))) / 100.0))
	# 辐射屏障（rad_barrier）：2 回合内首次受击减伤 value%
	if state.player_statuses.has("rad_barrier"):
		var rb: Dictionary = state.player_statuses["rad_barrier"] as Dictionary
		if int(rb.get("turns", 0)) > 0:
			var rpct: int = clampi(int(rb.get("value", 30)), 0, 80)
			out = int(floor(float(out * (100 - rpct)) / 100.0))
			state.player_statuses.erase("rad_barrier")
	return maxi(0, out)


## 回合末护盾压碎百分比：battle_opts / 当前星象 / 存活敌人（按阶段取 phase2 或本体字段）中的最大值。
func get_end_turn_shield_crush_pct() -> int:
	var pct: int = state.end_turn_shield_crush_pct
	var w: Dictionary = state.get_effective_weather_dict()
	pct = maxi(pct, int(roundf(float(w.get("end_turn_shield_crush_pct", 0)))))
	for e: Dictionary in state.get_alive_enemies():
		var edef: Dictionary = state.gd.get_enemy(str(e.get("enemy_id", "")))
		var src: Dictionary = edef
		if int(e.get("phase", 1)) >= 2 and not (edef.get("phase2", {}) as Dictionary).is_empty():
			src = edef.get("phase2", {}) as Dictionary
		pct = maxi(pct, int(roundf(float(src.get("end_turn_shield_crush_pct", 0)))))
	return clampi(pct, 0, 100)


func _matches_scope_filter(cdef: Dictionary, flt: String) -> bool:
	if flt == "" or flt == "any":
		return true
	var scope: String = str(cdef.get("scope", ""))
	return scope == flt


## CH04 碎屑风暴星象：按 debris_spawn_period 在空格投放碎屑带（确定性 RNG）。
func _spawn_weather_debris_if_due() -> void:
	var w: Dictionary = state.get_effective_weather_dict()
	var period: int = int(roundf(float(w.get("debris_spawn_period", 0))))
	if period <= 0:
		return
	if period > 1 and (state.turn % period) != 1:
		return
	var d_min: int = maxi(1, int(roundf(float(w.get("debris_spawn_min", 1)))))
	var d_max: int = maxi(d_min, int(roundf(float(w.get("debris_spawn_max", 2)))))
	var d_turns: int = maxi(1, int(roundf(float(w.get("debris_tile_turns", 2)))))
	var candidates: Array[int] = []
	for t: int in range(state.grid_size):
		if str(state.tile_effects[t].get("kind", "")) != "":
			continue
		if not state.get_entity_at_tile(t).is_empty():
			continue
		candidates.append(t)
	if candidates.is_empty():
		return
	state.rng.shuffle_array(candidates)
	var count: int = mini(candidates.size(), state.rng.randi_range(d_min, d_max))
	for i: int in range(count):
		GridSystem.place_tile(state, candidates[i], "debris_field", d_turns, self, false)


## CH06 磁暴星象：按 charged_spawn_period 在空格投放磁暴脉冲格（确定性 RNG）。
func _spawn_weather_charged_if_due() -> void:
	var w: Dictionary = state.get_effective_weather_dict()
	var period: int = int(roundf(float(w.get("charged_spawn_period", 0))))
	if period <= 0:
		return
	if period > 1 and (state.turn % period) != 1:
		return
	var c_min: int = maxi(1, int(roundf(float(w.get("charged_spawn_min", 1)))))
	var c_max: int = maxi(c_min, int(roundf(float(w.get("charged_spawn_max", 2)))))
	var c_turns: int = maxi(1, int(roundf(float(w.get("charged_tile_turns", 2)))))
	var candidates: Array[int] = []
	for t: int in range(state.grid_size):
		if str(state.tile_effects[t].get("kind", "")) != "":
			continue
		if not state.get_entity_at_tile(t).is_empty():
			continue
		candidates.append(t)
	if candidates.is_empty():
		return
	state.rng.shuffle_array(candidates)
	var count: int = mini(candidates.size(), state.rng.randi_range(c_min, c_max))
	for i: int in range(count):
		GridSystem.place_tile(state, candidates[i], "charged_field", c_turns, self, false)


## CH08 极夜风带：回合末顺风（向右）推未锚定敌人 1 格（撞墙/撞人触发标准 400 碰撞伤）；
## 玩家未带盾且未锚定时顺风漂移 1 格（不撞单位，仅在前方空位顺风滑移并播风带提示）。
func _settle_wind_band_gust(steps: int, push_all_enemies: bool) -> void:
	var unrooted: Array[Dictionary] = []
	for e: Dictionary in state.get_alive_enemies():
		if not GridSystem.is_enemy_rooted(state, e):
			unrooted.append(e)
	var wind_dir: Vector2i = GridSystem.DIR_RIGHT
	var targets: Array[Dictionary] = []
	if push_all_enemies:
		# Push rightmost enemies first so they resolve cleanly into wall/adjacent units
		unrooted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return state.tile_x(int(a.get("tile", 0))) > state.tile_x(int(b.get("tile", 0)))
		)
		targets = unrooted
	elif not unrooted.is_empty():
		var pick_idx: int = state.rng.randi_range(0, unrooted.size() - 1)
		targets.append(unrooted[pick_idx])
	for te_e: Dictionary in targets:
		if not bool(te_e.get("alive", false)):
			continue
		var uid: int = int(te_e.get("uid", -1))
		var pre_t: int = int(te_e.get("tile", -1))
		GridSystem.displace_unit_dir(state, "enemy", uid, wind_dir, steps, self, 0, null, false)
		state.logs.append("WIND_BAND_PUSH enemy:%d %d->%d" % [uid, pre_t, int(te_e.get("tile", pre_t))])
	# Unshielded & unanchored player drifts downwind 1 tile if open
	var p_anchor: Dictionary = state.player_statuses.get("anchor_self", {}) as Dictionary
	var player_anchored: bool = int(p_anchor.get("turns", 0)) > 0
	if state.player_shield <= 0 and not player_anchored:
		var old_pt: int = state.player_tile
		var cur_pt: int = old_pt
		for _s: int in range(steps):
			var nxt: int = GridSystem.step(state, cur_pt, wind_dir)
			if nxt < 0 or not state.get_entity_at_tile(nxt).is_empty():
				break
			cur_pt = nxt
		if cur_pt != old_pt:
			state.player_tile = cur_pt
			state.logs.append("WIND_BAND_DRIFT player %d->%d" % [old_pt, cur_pt])
			state.push_visual_event({ "type": "move", "kind": "player", "uid": 0, "from_tile": old_pt, "to_tile": cur_pt })
			state.push_visual_event({ "type": "wind_band_gust", "tile": cur_pt, "player_drifted": true })
		else:
			state.push_visual_event({ "type": "wind_band_gust", "tile": state.player_tile, "player_drifted": false })
	else:
		state.push_visual_event({ "type": "wind_band_gust", "tile": state.player_tile, "player_drifted": false })


## CH11 长庚潮汐：奇数回合末向右（远离玩家）漂移 1 格，偶数回合末向左（拉近玩家）漂移 1 格；
## 处于重力井/奇点井内或锚定状态的敌方免疫潮汐牵引。
func _settle_long_dusk_tide(steps: int) -> void:
	var tide_dir: Vector2i = GridSystem.DIR_RIGHT if (state.turn % 2 == 1) else GridSystem.DIR_LEFT
	var unrooted: Array[Dictionary] = []
	for e: Dictionary in state.get_alive_enemies():
		if GridSystem.is_enemy_rooted(state, e) or GridSystem.is_enemy_in_well(state, e):
			continue
		unrooted.append(e)
	if tide_dir == GridSystem.DIR_RIGHT:
		unrooted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return state.tile_x(int(a.get("tile", 0))) > state.tile_x(int(b.get("tile", 0)))
		)
	else:
		unrooted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return state.tile_x(int(a.get("tile", 0))) < state.tile_x(int(b.get("tile", 0)))
		)
	var moved_any: bool = false
	for te_e: Dictionary in unrooted:
		if not bool(te_e.get("alive", false)):
			continue
		var uid: int = int(te_e.get("uid", -1))
		var pre_t: int = int(te_e.get("tile", -1))
		var moved_n: int = GridSystem.displace_unit_dir(state, "enemy", uid, tide_dir, steps, self, 0, null, tide_dir == GridSystem.DIR_LEFT)
		if moved_n > 0:
			moved_any = true
		state.logs.append("LONG_DUSK_TIDE dir=%s enemy:%d %d->%d" % ["R" if tide_dir == GridSystem.DIR_RIGHT else "L", uid, pre_t, int(te_e.get("tile", pre_t))])
	state.push_visual_event({
		"type": "long_dusk_tide",
		"tile": state.player_tile,
		"dir": "right" if tide_dir == GridSystem.DIR_RIGHT else "left",
		"moved": moved_any,
	})


## CH07 沉锚 L-1 二阶段「抬升震地」：在随机空格投放重力井（确定性 RNG，不覆盖已有地形格）。
func _spawn_random_gravity_wells(count: int, turns: int) -> void:
	var candidates: Array[int] = []
	for t: int in range(state.grid_size):
		if str(state.tile_effects[t].get("kind", "")) != "":
			continue
		if not state.get_entity_at_tile(t).is_empty():
			continue
		candidates.append(t)
	if candidates.is_empty():
		return
	state.rng.shuffle_array(candidates)
	for i: int in range(mini(count, candidates.size())):
		GridSystem.place_tile(state, candidates[i], "gravity_well", turns, self, false)
	state.logs.append("RANDOM_WELLS %d" % mini(count, candidates.size()))


func _find_enemy_near_fire_tile(enemy: Dictionary) -> int:
	var fp: Array[int] = GridSystem.enemy_footprint(state, enemy)
	for ft: int in fp:
		if ft >= 0 and ft < state.tile_effects.size():
			var fk: String = str(state.tile_effects[ft].get("kind", ""))
			if fk == "fire" or fk == "lava":
				return ft
	for ft2: int in fp:
		for nb: int in GridSystem.neighbors4(state, ft2):
			if nb >= 0 and nb < state.tile_effects.size():
				var nk: String = str(state.tile_effects[nb].get("kind", ""))
				if nk == "fire" or nk == "lava":
					return nb
	return -1


func _spawn_random_fire_tiles(count: int, turns: int) -> void:
	var candidates: Array[int] = []
	for t: int in range(state.grid_size):
		var cur_k: String = str(state.tile_effects[t].get("kind", ""))
		if cur_k == "fire" or cur_k == "lava":
			continue
		candidates.append(t)
	if candidates.is_empty():
		return
	state.rng.shuffle_array(candidates)
	var placed_n: int = mini(count, candidates.size())
	for i: int in range(placed_n):
		GridSystem.place_tile(state, candidates[i], "fire", turns, self, false)
	state.logs.append("RANDOM_FIRE_TILES %d" % placed_n)


## CH04 撞击板（push_retaliate）：玩家受击或被推拉时反推攻击者 1 格并造成反击伤害。
func _try_trigger_push_retaliate(attacker: Dictionary) -> bool:
	if attacker.is_empty() or not bool(attacker.get("alive", false)) or state.player_hp <= 0:
		return false
	if not state.player_statuses.has("push_retaliate"):
		return false
	var pr: Dictionary = state.player_statuses["push_retaliate"] as Dictionary
	if int(pr.get("turns", 0)) <= 0:
		return false
	var dmg: int = maxi(50, int(pr.get("value", 300)))
	var euid: int = int(attacker.get("uid", -1))
	var near_t: int = GridSystem.enemy_closest_tile(state, attacker, state.player_tile)
	var away_dir: Vector2i = GridSystem.direction_away(state, state.player_tile, near_t)
	state.logs.append("PUSH_RETALIATE -> enemy:%d dmg:%d" % [euid, dmg])
	deal_direct_damage_to_enemy(euid, dmg, false, "push_retaliate")
	if bool(attacker.get("alive", false)) and away_dir != GridSystem.DIR_NONE:
		GridSystem.displace_unit_dir(state, "enemy", euid, away_dir, 1, self)
	return true


## CH04 Boss C-1 二阶段「碎环合围」：吸收场上全部碎屑带转化为护盾（保底 min_shield）。
func _enemy_absorb_debris_to_shield(enemy: Dictionary, per_tile: int, min_shield: int) -> int:
	var count: int = 0
	for t: int in range(state.grid_size):
		if str(state.tile_effects[t].get("kind", "")) == "debris_field":
			state.tile_effects[t] = {}
			count += 1
	var gain: int = maxi(min_shield, count * per_tile)
	if gain > 0 and bool(enemy.get("alive", false)):
		enemy["shield"] = int(enemy.get("shield", 0)) + gain
		state.logs.append("DEBRIS_ABSORB count=%d shield+%d" % [count, gain])
		state.push_visual_event({
			"type": "enemy_shield",
			"uid": int(enemy.get("uid", -1)),
			"tile": int(enemy.get("tile", 0)),
			"amount": gain,
		})
	return gain


## CH04 Boss C-1 二阶段在边列（col 0 / col 5）投放碎屑带压窄战场。
func _spawn_edge_debris_tiles(max_count: int, turns: int) -> void:
	var edge_cands: Array[int] = []
	for y: int in range(state.grid_height):
		for x: int in [0, state.grid_width - 1, 2, 3]:
			var t: int = GridSystem.tile_of(state, x, y)
			if t < 0:
				continue
			if str(state.tile_effects[t].get("kind", "")) != "":
				continue
			if not state.get_entity_at_tile(t).is_empty():
				continue
			edge_cands.append(t)
	if edge_cands.is_empty():
		return
	var placed: int = 0
	for t: int in edge_cands:
		if placed >= max_count:
			break
		GridSystem.place_tile(state, t, "debris_field", turns, self, false)
		placed += 1


## CH05 Boss T-1 二阶段强制排热：清除自身点燃/升温并清空自身及相邻格火/熔岩格。
func _enemy_purge_burn_and_fire(enemy: Dictionary) -> int:
	var sts: Dictionary = enemy.get("statuses", {}) as Dictionary
	var purged_burn: bool = sts.has("burn")
	sts.erase("burn")
	sts.erase("heat_stack")
	enemy["statuses"] = sts
	var to_clear: Dictionary[int, bool] = {}
	for et: int in GridSystem.enemy_footprint(state, enemy):
		to_clear[et] = true
		for nb: int in GridSystem.neighbors4(state, et):
			to_clear[nb] = true
	var cleared_tiles: int = 0
	for t: int in to_clear.keys():
		if t >= 0 and t < state.tile_effects.size():
			var tk: String = str(state.tile_effects[t].get("kind", ""))
			if tk == "fire" or tk == "lava":
				state.tile_effects[t] = {}
				cleared_tiles += 1
	state.logs.append("BOSS_PURGE_BURN burn=%s fire_cleared=%d" % [str(purged_burn), cleared_tiles])
	state.push_visual_event({
		"type": "enemy_purge_burn",
		"uid": int(enemy.get("uid", -1)),
		"tile": int(enemy.get("tile", 0)),
		"cleared_tiles": cleared_tiles,
	})
	return cleared_tiles


# ---------------------------------------------------------------------------
# v2.0 7-Element Signature Mechanics & Overcap Helpers
# ---------------------------------------------------------------------------

## CH13 双轨零软锁打断统一入口（途径 B）：无论经由卡牌伤害、直接伤害、剥盾、热冲击碎盾或酸蚀熔盾，
## 只要将蓄力护盾从 >0 击碎至 0，即立即打断 channel_transfer！返回是否发生了破盾。
func _check_channel_transfer_shield_break(e: Dictionary, sh_before: int) -> bool:
	var sh_broken: bool = (sh_before > 0 and int(e.get("shield", 0)) == 0)
	if not sh_broken:
		return false
	var sts: Dictionary = e.get("statuses", {}) as Dictionary
	if sts.has("channel_transfer"):
		sts.erase("channel_transfer")
		e["statuses"] = sts
		state.logs.append("CHANNEL_TRANSFER_INTERRUPTED_SHIELD %s" % str(e.get("enemy_id", "")))
		state.push_visual_event({
			"type": "channel_interrupt",
			"uid": int(e.get("uid", -1)),
			"tile": int(e.get("tile", 0)),
			"by_pulse": false,
		})
	return true


func _execute_swap_pos(op_dict: Dictionary, ctx: Dictionary, target_euid: int) -> void:
	var e: Dictionary = state.get_enemy_by_uid(target_euid)
	if e.is_empty() or not bool(e.get("alive", false)):
		return
	var elem: String = str(ctx.get("element", "kinetic"))
	var scope: String = str(ctx.get("scope", "element"))
	var dmg_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
	var old_p: int = state.player_tile
	var old_e: int = int(e.get("tile", -1))
	var sz: int = int(e.get("size_tiles", 1))
	var p_anchor_st: Dictionary = state.player_statuses.get("anchor_self", {}) as Dictionary
	var player_rooted: bool = int(p_anchor_st.get("turns", 0)) > 0
	if sz == 1 and old_e >= 0 and old_e != old_p and not player_rooted and not GridSystem.is_enemy_rooted(state, e):
		var dist: int = GridSystem.manhattan(state, old_p, old_e)
		state.player_tile = old_e
		e["tile"] = old_p
		e["displaced_this_turn"] = true
		state.self_moves_this_turn += 1
		state.enemies_displaced_this_turn += 1
		state.tiles_displaced_this_turn += maxi(1, dist)
		state.logs.append("SWAP_POS player:%d<->enemy:%d(%d)" % [old_p, target_euid, old_e])
		state.push_visual_event({ "type": "move", "kind": "player", "uid": 0, "from_tile": old_p, "to_tile": old_e })
		state.push_visual_event({ "type": "move", "kind": "enemy", "uid": target_euid, "from_tile": old_e, "to_tile": old_p })
	if dmg_val > 0 and bool(e.get("alive", false)):
		var fdmg: int = compute_damage(e, dmg_val, scope, elem, 100, 100, int(ctx.get("card_dmg_mult_pct", 100)))
		_deal_card_damage(target_euid, fdmg, 0, 0, false, elem)


func _execute_gather_enemies(op_dict: Dictionary, ctx: Dictionary, source_card: CardInstance) -> void:
	var center_mode: String = str(op_dict.get("center", "target_tile"))
	var target_euid: int = int(ctx.get("target_enemy_uid", -1))
	var center: int = -1
	if center_mode == "player":
		center = state.player_tile
	elif center_mode == "enemy_tile":
		var ce: Dictionary = state.get_enemy_by_uid(target_euid)
		if not ce.is_empty():
			center = int(ce.get("tile", -1))
	else:
		center = int(ctx.get("target_tile", -1))
	if not GridSystem.is_valid_tile(state, center):
		center = 9 if state.grid_size > 9 else 0
	var max_steps: int = maxi(1, int(roundf(float(op_dict.get("steps", 2)))))
	var targets: Array[Dictionary] = state.get_alive_enemies()
	var st_ref: BattleState = state
	targets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: int = GridSystem.enemy_distance_to_tile(st_ref, a, center)
		var db: int = GridSystem.enemy_distance_to_tile(st_ref, b, center)
		if da != db:
			return da < db
		return int(a.get("uid", 0)) < int(b.get("uid", 0))
	)
	state.push_visual_event({ "type": "reaction", "id": "gather_enemies", "tile": center })
	for e: Dictionary in targets:
		var euid: int = int(e.get("uid", -1))
		for s: int in range(max_steps):
			if not bool(e.get("alive", false)):
				break
			if GridSystem.enemy_distance_to_tile(state, e, center) <= 0:
				break
			if s > 0 and GridSystem.is_enemy_rooted(state, e):
				break
			var from_t: int = GridSystem.enemy_closest_tile(state, e, center)
			var dir: Vector2i = GridSystem.direction_toward(state, from_t, center)
			if dir == GridSystem.DIR_NONE:
				break
			var leading: Array[int] = GridSystem.footprint_leading_tiles(state, int(e.get("tile", 0)), int(e.get("size_tiles", 1)), dir)
			if leading.has(-1):
				break
			var blocker: Dictionary = {}
			for lt: int in leading:
				var o: Dictionary = state.get_entity_at_tile(lt)
				if not o.is_empty() and not (str(o.get("kind", "")) == "enemy" and int(o.get("uid", -1)) == euid):
					blocker = o
					break
			if not blocker.is_empty():
				if not GridSystem.is_enemy_rooted(state, e):
					apply_collision_damage("enemy", euid, 100, source_card)
					apply_collision_damage(str(blocker.get("kind", "")), int(blocker.get("uid", -1)), 100, source_card)
				break
			var moved: int = GridSystem.displace_unit_dir(state, "enemy", euid, dir, 1, self, 0, source_card, true)
			if moved <= 0:
				break


func _execute_scatter_enemies(op_dict: Dictionary, ctx: Dictionary, source_card: CardInstance) -> void:
	var center_mode: String = str(op_dict.get("center", "target_tile"))
	var target_euid: int = int(ctx.get("target_enemy_uid", -1))
	var center: int = -1
	if center_mode == "player":
		center = state.player_tile
	elif center_mode == "enemy_tile":
		var ce: Dictionary = state.get_enemy_by_uid(target_euid)
		if not ce.is_empty():
			center = int(ce.get("tile", -1))
	else:
		center = int(ctx.get("target_tile", -1))
	if not GridSystem.is_valid_tile(state, center):
		center = 9 if state.grid_size > 9 else 0
	var max_steps: int = maxi(1, int(roundf(float(op_dict.get("steps", 2)))))
	var targets: Array[Dictionary] = state.get_alive_enemies()
	var st_ref: BattleState = state
	# Push farthest from center outward first to keep chain collisions crisp
	targets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: int = GridSystem.enemy_distance_to_tile(st_ref, a, center)
		var db: int = GridSystem.enemy_distance_to_tile(st_ref, b, center)
		if da != db:
			return da > db
		return int(a.get("uid", 0)) < int(b.get("uid", 0))
	)
	state.push_visual_event({ "type": "reaction", "id": "scatter_enemies", "tile": center })
	for e: Dictionary in targets:
		if not bool(e.get("alive", false)):
			continue
		var euid: int = int(e.get("uid", -1))
		var from_t: int = GridSystem.enemy_closest_tile(state, e, center)
		var dir: Vector2i = GridSystem.direction_away(state, center, from_t)
		if dir == GridSystem.DIR_NONE:
			dir = GridSystem.DIR_RIGHT
		GridSystem.displace_unit_dir(state, "enemy", euid, dir, max_steps, self, 0, source_card, false)


func _execute_thermal_shock(op_dict: Dictionary, ctx: Dictionary, target_euid: int) -> void:
	var temp_mode: String = str(op_dict.get("temp_mode", "hot"))
	var base_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
	var shock_mult: int = maxi(100, int(roundf(float(op_dict.get("shock_mult_pct", 150)))))
	var shatter_sh: int = maxi(0, int(roundf(float(op_dict.get("shatter_shield", 1000)))))
	var scope: String = str(ctx.get("scope", "element"))
	var elem: String = str(ctx.get("element", "thermal"))
	var targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
	for e: Dictionary in targets:
		if not bool(e.get("alive", false)):
			continue
		var euid: int = int(e.get("uid", -1))
		var sts: Dictionary = e.get("statuses", {}) as Dictionary
		var triggered: bool = false
		if temp_mode == "hot" and sts.has("frostburn"):
			triggered = true
			sts.erase("frostburn")
		elif temp_mode == "cold" and sts.has("burn"):
			triggered = true
			sts.erase("burn")
		var cond_pct: int = 100
		if triggered:
			cond_pct = shock_mult
			if shatter_sh > 0:
				var sh_before_ts: int = int(e.get("shield", 0))
				e["shield"] = maxi(0, sh_before_ts - shatter_sh)
				_check_channel_transfer_shield_break(e, sh_before_ts)
			_add_status(sts, "vulnerable", 25, 2, false)
			e["statuses"] = sts
			state.stats_reactions += 1
			state.stats_thermal_shocks += 1
			state.logs.append("REACTION thermal_shock %s (%s x%d%%)" % [str(e.get("enemy_id", "")), temp_mode, shock_mult])
			state.push_visual_event({ "type": "reaction", "id": "thermal_shock", "tile": int(e.get("tile", 0)), "mode": temp_mode })
			ProstheticArmSystem.on_thermal_shock_triggered(self)
		var fdmg: int = compute_damage(e, base_val, scope, elem, 100, cond_pct, int(ctx.get("card_dmg_mult_pct", 100)))
		_deal_card_damage(euid, fdmg, 0, 0, false, elem)


func _execute_mass_crush(op_dict: Dictionary, ctx: Dictionary, target_euid: int) -> void:
	var base_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
	var sh_pct: int = maxi(0, int(roundf(float(op_dict.get("target_shield_pct", 50)))))
	var hp_pct: int = maxi(0, int(roundf(float(op_dict.get("target_max_hp_pct", 0)))))
	var well_pct: int = maxi(0, int(roundf(float(op_dict.get("well_bonus_pct", 0)))))
	var scope: String = str(ctx.get("scope", "element"))
	var elem: String = str(ctx.get("element", "gravity"))
	var targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
	for e: Dictionary in targets:
		if not bool(e.get("alive", false)):
			continue
		var local_dmg: int = base_val
		if sh_pct > 0:
			local_dmg += int(floor(float(maxi(0, int(e.get("shield", 0))) * sh_pct) / 100.0))
		if hp_pct > 0:
			local_dmg += mini(1200, int(floor(float(maxi(0, int(e.get("max_hp", 0))) * hp_pct) / 100.0)))
		var cond_pct: int = 100
		if well_pct > 0 and GridSystem.is_enemy_in_well(state, e):
			cond_pct += well_pct
		var fdmg: int = compute_damage(e, local_dmg, scope, elem, 100, cond_pct, int(ctx.get("card_dmg_mult_pct", 100)))
		_deal_card_damage(int(e.get("uid", -1)), fdmg, 0, 0, true, elem)


func _execute_singularity_collapse(op_dict: Dictionary, ctx: Dictionary, source_card: CardInstance) -> void:
	var dmg_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
	var radius: int = maxi(1, int(roundf(float(op_dict.get("radius", 2)))))
	var wells: Array[int] = []
	for t: int in range(state.grid_size):
		var tk: String = str(state.tile_effects[t].get("kind", ""))
		if tk == "gravity_well" or tk == "singularity_well":
			wells.append(t)
	if wells.is_empty():
		var fallback_t: int = int(ctx.get("target_tile", -1))
		if fallback_t < 0:
			var alive_w: Array[Dictionary] = state.get_alive_enemies()
			fallback_t = int(alive_w[0].get("tile", 9)) if not alive_w.is_empty() else 9
		GridSystem.place_tile(state, fallback_t, "gravity_well", 2, self, true)
		wells.append(fallback_t)
	for wt: int in wells:
		_execute_pull_to_center({ "center": "target_tile", "radius": radius, "steps": 1, "target": "all_enemies" }, { "target_tile": wt }, source_card)
	for e: Dictionary in state.get_alive_enemies():
		if GridSystem.is_enemy_in_well(state, e):
			var fdmg: int = compute_damage(e, dmg_val, str(ctx.get("scope", "element")), "gravity", 100, 100, int(ctx.get("card_dmg_mult_pct", 100)))
			_deal_card_damage(int(e.get("uid", -1)), fdmg, 0, 0, true, "gravity")


func _execute_vacuum_strip(op_dict: Dictionary, ctx: Dictionary, target_euid: int) -> void:
	var strip_val: int = int(roundf(float(op_dict.get("strip_shield", 0))))
	var dmg_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
	var scope: String = str(ctx.get("scope", "element"))
	var elem: String = str(ctx.get("element", "pressure"))
	var targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
	for e: Dictionary in targets:
		if not bool(e.get("alive", false)):
			continue
		var stripped_bonus: int = 0
		var sh_before: int = int(e.get("shield", 0))
		if strip_val == -1:
			e["shield"] = 0
		elif strip_val > 0:
			e["shield"] = maxi(0, sh_before - strip_val)
		_check_channel_transfer_shield_break(e, sh_before)
		if sh_before > int(e.get("shield", 0)):
			stripped_bonus += 200
		var sts: Dictionary = e.get("statuses", {}) as Dictionary
		for buff_k: String in ["heat_stack", "anchored"]:
			if sts.has(buff_k):
				sts.erase(buff_k)
				stripped_bonus += 250
		e["statuses"] = sts
		var fdmg: int = compute_damage(e, dmg_val + stripped_bonus, scope, elem, 100, 100, int(ctx.get("card_dmg_mult_pct", 100)))
		_deal_card_damage(int(e.get("uid", -1)), fdmg, 0, 0, true, elem)


func _execute_fission_double(op_dict: Dictionary, target_euid: int) -> void:
	var radius: int = maxi(1, int(roundf(float(op_dict.get("radius", 2)))))
	var targets: Array[Dictionary] = _resolve_enemy_targets(str(op_dict.get("target", "enemy")), target_euid)
	var cap: int = 8
	for e: Dictionary in targets:
		if not bool(e.get("alive", false)):
			continue
		var cur_stacks: int = pollution_stacks(e)
		if cur_stacks <= 0:
			_apply_pollution(e, 200, 2)
			cur_stacks = 2
		else:
			var sts: Dictionary = e.get("statuses", {}) as Dictionary
			var pd: Dictionary = sts["pollution"] as Dictionary
			pd["turns"] = mini(cap, cur_stacks * 2)
			sts["pollution"] = pd
			e["statuses"] = sts
		var spread_stacks: int = maxi(1, int(floor(float(cur_stacks) / 2.0)))
		for other: Dictionary in state.get_alive_enemies():
			if int(other.get("uid", -1)) == int(e.get("uid", -1)):
				continue
			if GridSystem.enemy_pair_distance(state, e, other) <= radius:
				_apply_pollution(other, 200, spread_stacks)
		state.stats_reactions += 1
		state.logs.append("FISSION_DOUBLE %s -> %d" % [str(e.get("enemy_id", "")), pollution_stacks(e)])


func _execute_bank_ep(op_dict: Dictionary) -> void:
	var bank_val: int = maxi(0, int(roundf(float(op_dict.get("value", 0)))))
	var imm_val: int = maxi(0, int(roundf(float(op_dict.get("immediate_ep", 0)))))
	var res_bonus: int = maxi(0, int(roundf(float(op_dict.get("reserve_bonus", 0)))))
	if res_bonus > 0:
		state.turn_reserve_bonus = mini(EpProgression.MAX_RESERVE_CAP, state.turn_reserve_bonus + res_bonus)
	if bool(op_dict.get("consume_pollution_ep", false)):
		var total_stacks: int = 0
		for e: Dictionary in state.get_alive_enemies():
			var ps: int = pollution_stacks(e)
			if ps > 0:
				total_stacks += ps
				var sts: Dictionary = e.get("statuses", {}) as Dictionary
				sts.erase("pollution")
				e["statuses"] = sts
		if total_stacks > 0:
			var bonus_ep: int = mini(4, maxi(1, int(floor(float(total_stacks + 1) / 2.0))))
			bank_val += bonus_ep
			state.logs.append("RAD_POLLUTION_TO_EP stacks=%d -> +%d stored" % [total_stacks, bonus_ep])
	if bank_val > 0:
		var max_bank: int = EpProgression.MAX_RESERVE_CAP
		state.stored_ep = mini(max_bank, state.stored_ep + bank_val)
		state.logs.append("BANK_EP +%d (stored=%d)" % [bank_val, state.stored_ep])
	if imm_val > 0:
		var cap_ep: int = EpProgression.compute_overcap_limit(state.ep_max)
		state.ep = mini(cap_ep, state.ep + imm_val)
		state.logs.append("OVERCAP_SURGE +%d -> %d/%d" % [imm_val, state.ep, state.ep_max])


func _check_battle_end(after_eot: bool = false) -> void:
	if state.player_hp <= 0:
		state.player_hp = 0
		state.result = "defeat"
		state.phase = "defeat"
		return
	if state.goal_type == "survive_turns":
		var enemies_cleared: bool = state.get_alive_enemies().is_empty()
		if enemies_cleared and not state.survive_cleared_notified:
			state.survive_cleared_notified = true
			state.logs.append("SURVIVE_ENEMIES_CLEARED turn=%d/%d" % [state.turn, state.goal_turns])
			state.push_visual_event({
				"type": "survive_cleared",
				"turn": state.turn,
				"goal_turns": state.goal_turns,
				"message": "清理队已停，闸门仍在充能",
			})
		# 生存目标：清空全部敌人立即胜利；否则必须撑到目标回合结算后。
		if enemies_cleared or (state.goal_turns > 0 and ((after_eot and state.turn >= state.goal_turns) or state.turn > state.goal_turns)):
			state.result = "victory"
			state.phase = "victory"
		return
	if state.get_alive_enemies().is_empty():
		state.result = "victory"
		state.phase = "victory"


# ---------------------------------------------------------------------------
# v3.0 Anti-Brick Opening Hand, Turn-1 Mulligan, Prosthetic Arm Strike & Traps
# ---------------------------------------------------------------------------

func _is_attack_capable_card(ci: CardInstance) -> bool:
	if ci == null or state.gd == null:
		return false
	var cdef: Dictionary = state.gd.get_card(ci.card_id)
	if cdef.is_empty():
		return false
	if str(cdef.get("category", "")) == "attack":
		return true
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var on: String = str((op_raw as Dictionary).get("op", ""))
		if on in ["damage", "thermal_shock", "mass_crush", "vacuum_strip", "singularity_collapse", "swap_pos", "detonate_burn", "summon", "counter_trap", "prosthetic_mod"]:
			return true
		if on == "vent_overload" and str((op_raw as Dictionary).get("mode", "")) == "damage":
			return true
	return false


## Turn-1 Opening-Hand Anti-Brick Guarantee:
## Guarantees >= 2 attack-capable cards AND >= 2 low-cost (<= 2 EP) cards in the opening hand
## via deterministic seeded swaps with draw_pile (preserving exact zone invariant).
func _enforce_opening_hand_anti_brick() -> void:
	if state.hand.is_empty() or state.draw_pile.is_empty():
		return
	var count_attacks: Callable = func() -> int:
		var c: int = 0
		for ci: CardInstance in state.hand:
			if _is_attack_capable_card(ci):
				c += 1
		return c
	var count_low_cost: Callable = func() -> int:
		var c: int = 0
		for ci: CardInstance in state.hand:
			if get_effective_card_cost(ci) <= 2:
				c += 1
		return c

	# 1. Guarantee >= 2 attack-capable cards
	var guard1: int = 0
	while count_attacks.call() < 2 and guard1 < 5:
		guard1 += 1
		var swap_out_idx: int = -1
		var highest_cost: int = -1
		for hi: int in range(state.hand.size()):
			var hci: CardInstance = state.hand[hi]
			if not _is_attack_capable_card(hci):
				var hc: int = get_effective_card_cost(hci)
				if hc > highest_cost:
					highest_cost = hc
					swap_out_idx = hi
		if swap_out_idx < 0:
			break
		var swap_in_idx: int = -1
		for di: int in range(state.draw_pile.size() - 1, -1, -1):
			var dci: CardInstance = state.draw_pile[di]
			if _is_attack_capable_card(dci):
				if get_effective_card_cost(dci) <= 2:
					swap_in_idx = di
					break
				elif swap_in_idx < 0:
					swap_in_idx = di
		if swap_in_idx < 0:
			break
		var out_card: CardInstance = state.hand[swap_out_idx]
		var in_card: CardInstance = state.draw_pile[swap_in_idx]
		state.hand[swap_out_idx] = in_card
		state.draw_pile[swap_in_idx] = out_card

	# 2. Guarantee >= 2 low-cost (<= 2 EP) cards without breaking attack_count >= 2
	var guard2: int = 0
	while count_low_cost.call() < 2 and guard2 < 5:
		guard2 += 1
		var swap_out_idx2: int = -1
		# Prefer swapping out a high-cost non-attack card first; fall back to high-cost attack card
		for hi2: int in range(state.hand.size()):
			var hci2: CardInstance = state.hand[hi2]
			if get_effective_card_cost(hci2) > 2:
				if not _is_attack_capable_card(hci2):
					swap_out_idx2 = hi2
					break
				elif swap_out_idx2 < 0:
					swap_out_idx2 = hi2
		if swap_out_idx2 < 0:
			break
		var need_attack: bool = _is_attack_capable_card(state.hand[swap_out_idx2]) and (count_attacks.call() <= 2)
		var swap_in_idx2: int = -1
		for di2: int in range(state.draw_pile.size() - 1, -1, -1):
			var dci2: CardInstance = state.draw_pile[di2]
			if get_effective_card_cost(dci2) <= 2:
				if not need_attack or _is_attack_capable_card(dci2):
					swap_in_idx2 = di2
					break
		if swap_in_idx2 < 0:
			break
		var out_card2: CardInstance = state.hand[swap_out_idx2]
		var in_card2: CardInstance = state.draw_pile[swap_in_idx2]
		state.hand[swap_out_idx2] = in_card2
		state.draw_pile[swap_in_idx2] = out_card2


func can_mulligan() -> Dictionary:
	if state.result != "ongoing" or state.phase != "player":
		return { "ok": false, "reason": "not_player_phase" }
	if state.turn != 1:
		return { "ok": false, "reason": "only_turn_1" }
	if state.mulligan_used:
		return { "ok": false, "reason": "mulligan_already_used" }
	if state.cards_played_this_turn > 0:
		return { "ok": false, "reason": "already_played_card" }
	return { "ok": true, "max_cards": 3 }


## Optional Turn-1 Pre-Combat Mulligan: redraw up to 3 opening-hand cards once before playing any card.
func mulligan_cards(card_instance_ids: Array) -> Dictionary:
	var chk: Dictionary = can_mulligan()
	if not bool(chk.get("ok", false)):
		return chk
	if card_instance_ids.size() > 3:
		return { "ok": false, "reason": "too_many_mulligan_cards" }
	var seen: Dictionary[int, bool] = {}
	var to_redraw: Array[CardInstance] = []
	for raw_id: Variant in card_instance_ids:
		var cid_i: int = int(raw_id)
		if seen.has(cid_i):
			return { "ok": false, "reason": "duplicate_mulligan_id" }
		var inst: CardInstance = state.get_card_in_hand(cid_i)
		if inst == null:
			return { "ok": false, "reason": "card_not_in_hand" }
		seen[cid_i] = true
		to_redraw.append(inst)

	state.mulligan_used = true
	if to_redraw.is_empty():
		return { "ok": true, "redrawn": 0 }

	# Hold removed cards aside while drawing replacements so the player gets fresh cards first
	for ci_rm: CardInstance in to_redraw:
		state.hand.erase(ci_rm)
	var needed: int = to_redraw.size()
	var drawn_now: int = 0
	for _i: int in range(needed):
		if state.draw_pile.is_empty():
			break
		state.hand.append(state.draw_pile.pop_back() as CardInstance)
		drawn_now += 1
	for ci_ret: CardInstance in to_redraw:
		state.draw_pile.append(ci_ret)
	state.rng.shuffle_array(state.draw_pile)
	while drawn_now < needed and not state.draw_pile.is_empty():
		state.hand.append(state.draw_pile.pop_back() as CardInstance)
		drawn_now += 1

	state.logs.append("MULLIGAN redrawn=%d" % drawn_now)
	state.push_visual_event({ "type": "mulligan", "redrawn": drawn_now })
	if drawn_now > 0 and state.has_prosthetic_core("core_ch12_k452_chronos"):
		var cap_m: int = maxi(state.ep_max, state.overcap_max_ep)
		state.ep = mini(cap_m, state.ep + 1)
		state.stats_prosthetic_core_triggers += 1
		state.logs.append("PROSTHETIC_CORE core_ch12_k452_chronos MULLIGAN +1EP")
		state.push_visual_event({
			"type": "prosthetic_core_trigger",
			"core_id": "core_ch12_k452_chronos",
			"tile": state.player_tile,
			"ep_gain": 1,
		})
	return { "ok": true, "redrawn": drawn_now }


func has_any_playable_card() -> bool:
	if state.result != "ongoing" or state.phase != "player":
		return false
	var alive: Array[Dictionary] = state.get_alive_enemies()
	for ci: CardInstance in state.hand:
		var cdef: Dictionary = state.gd.get_card(ci.card_id)
		if not bool(cdef.get("needs_target", false)):
			if bool(can_play_card(ci.instance_id, {}).get("ok", false)):
				return true
			continue
		var tk: String = _infer_card_target_kind(cdef)
		if tk == "enemy":
			for ae: Dictionary in alive:
				if bool(can_play_card(ci.instance_id, { "enemy_uid": int(ae.get("uid", -1)) }).get("ok", false)):
					return true
		else:
			for t: int in range(state.grid_size):
				if bool(can_play_card(ci.instance_id, { "tile": t }).get("ok", false)):
					return true
	return false


func can_use_prosthetic_strike(target_idx: int = 0) -> Dictionary:
	return ProstheticArmSystem.can_use_strike(self, target_idx)


func use_prosthetic_strike(target_idx: int = 0) -> Dictionary:
	return ProstheticArmSystem.execute_strike(self, target_idx)


func get_prosthetic_strike_preview(target_idx: int = 0) -> Dictionary:
	var is_od: bool = not has_any_playable_card()
	var alive: Array[Dictionary] = state.get_alive_enemies()
	var tgt: Dictionary = alive[clampi(target_idx, 0, alive.size() - 1)] if not alive.is_empty() else {}
	var spec: Dictionary = ProstheticArmSystem.get_strike_spec(state.current_element, state, is_od, tgt)
	var chk: Dictionary = ProstheticArmSystem.can_use_strike(self, target_idx)
	spec["can_use"] = bool(chk.get("ok", false))
	spec["reason"] = str(chk.get("reason", ""))
	spec["uses_remaining"] = int(chk.get("uses_remaining", 0))
	return spec


func on_prosthetic_wall_collision(enemy_uid: int) -> void:
	if not state.has_prosthetic_core("core_ch01_mars_ram"):
		return
	if state.core_ch01_wall_draws_this_turn >= 2:
		return
	state.core_ch01_wall_draws_this_turn += 1
	state.stats_prosthetic_core_triggers += 1
	draw_cards(1)
	state.logs.append("PROSTHETIC_CORE core_ch01_mars_ram WALL_SLAM +1DRAW uid=%d" % enemy_uid)
	state.push_visual_event({
		"type": "prosthetic_core_trigger",
		"core_id": "core_ch01_mars_ram",
		"tile": state.player_tile,
		"draw": 1,
	})


func _try_trigger_tactical_traps(attacker: Dictionary, trigger_kind: String) -> void:
	if attacker.is_empty() or not bool(attacker.get("alive", false)) or state.player_hp <= 0:
		return
	if state.tactical_traps.is_empty():
		return
	var euid: int = int(attacker.get("uid", -1))
	var remaining_traps: Array[Dictionary] = []
	for tr: Dictionary in state.tactical_traps:
		var tk: String = str(tr.get("trigger", "on_hit"))
		if (tk != "any" and tk != trigger_kind) or not bool(attacker.get("alive", false)):
			remaining_traps.append(tr)
			continue
		var dmg: int = maxi(50, int(tr.get("damage", 400)))
		var ig_sh: bool = bool(tr.get("ignore_shield", false))
		state.stats_trap_triggers += 1
		state.logs.append("TRAP_TRIGGER %s -> enemy:%d dmg=%d" % [trigger_kind, euid, dmg])
		state.push_visual_event({
			"type": "trap_trigger",
			"trigger": trigger_kind,
			"uid": euid,
			"tile": int(attacker.get("tile", 0)),
			"damage": dmg,
		})
		deal_direct_damage_to_enemy(euid, dmg, ig_sh, "tactical_trap")
		if bool(attacker.get("alive", false)):
			if bool(tr.get("apply_weaken", false)):
				_add_status(attacker.get("statuses", {}) as Dictionary, "weaken", 1, 1, false)
			var push_v: int = int(tr.get("push", 0))
			if push_v > 0:
				var near_t: int = GridSystem.enemy_closest_tile(state, attacker, state.player_tile)
				var away_dir: Vector2i = GridSystem.direction_away(state, state.player_tile, near_t)
				if away_dir != GridSystem.DIR_NONE:
					GridSystem.displace_unit_dir(state, "enemy", euid, away_dir, push_v, self)
		var rem_ch: int = int(tr.get("charges", 1)) - 1
		if rem_ch > 0:
			tr["charges"] = rem_ch
			remaining_traps.append(tr)
	state.tactical_traps = remaining_traps
