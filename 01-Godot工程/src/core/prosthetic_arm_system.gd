class_name ProstheticArmSystem
extends RefCounted
## Right-Arm Mechanical Prosthetic Elemental Basic Attack & 14 Boss-Dropped Tactical Cores (v3.0).
## Costs 0 EP, available once per turn (or twice with Double-Cast mod, or refreshed via CH14 Ark Harmonic).
## Automatically gains +35% Emergency Overdrive boost (or +75% + 450 shield with CH11 Twin Sun Core)
## when the player has 0 playable cards in hand.
## All HP, damage, and shield values use the project's x100 integer scale.

const EMERGENCY_OVERDRIVE_MULT_PCT: int = 135
const TWIN_SUN_OVERDRIVE_MULT_PCT: int = 175
const MAX_EQUIPPED_CORES: int = 3

const ELEMENTAL_STRIKES: Dictionary = {
	"kinetic": {
		"id": "prosthetic_kinetic",
		"name": "义体液压重拳",
		"base_dmg": 550,
		"push": 1,
		"desc": "0 EP：液压重拳轰击目标并击退 1 格，可触发撞墙追伤。",
	},
	"thermal": {
		"id": "prosthetic_thermal",
		"name": "义体等离子喷枪",
		"base_dmg": 500,
		"ignite_val": 200,
		"ignite_turns": 2,
		"thermal_shock_shatter": 800,
		"desc": "0 EP：等离子喷枪灼烧目标并附加 2 层点燃（对霜灼目标触发热冲击）。",
	},
	"gravity": {
		"id": "prosthetic_gravity",
		"name": "义体重力斥力掌",
		"base_dmg": 480,
		"shield": 350,
		"shield_crush_bonus": 250,
		"desc": "0 EP：重力斥力掌压击目标并获 350 护盾，对持盾目标额外破压 +250 伤。",
	},
	"electromagnetic": {
		"id": "prosthetic_electromagnetic",
		"name": "义体高频电弧爪",
		"base_dmg": 450,
		"chain_dmg": 250,
		"overclock_gain": 1,
		"charge_gain": 1,
		"desc": "0 EP：高频电弧爪打击目标并向 1 名邻敌连锁 250 伤，+1 超频电荷。",
	},
	"pressure": {
		"id": "prosthetic_pressure",
		"name": "义体超压空气炮",
		"base_dmg": 480,
		"pierce_pct": 50,
		"strip_shield": 300,
		"front_row_splash_pct": 55,
		"desc": "0 EP：超压空气炮剥除 300 护盾并贯击前排，无视 50% 护盾。",
	},
	"radiation": {
		"id": "prosthetic_radiation",
		"name": "义体同位素射钉",
		"base_dmg": 420,
		"pollution_dmg": 250,
		"pollution_stacks": 2,
		"desc": "0 EP：同位素射钉打击目标并注入 250 穿盾辐射污染。",
	},
	"biochemical": {
		"id": "prosthetic_biochemical",
		"name": "义体强酸蚀甲刃",
		"base_dmg": 460,
		"corrode_val": 350,
		"corrode_turns": 2,
		"heal": 180,
		"desc": "0 EP：强酸蚀甲刃斩击目标，施加酸蚀破除机械抗性并回复 180 生命。",
	},
}

const TACTICAL_CORE_ORDER: Array[String] = [
	"core_ch01_mars_ram",
	"core_ch02_venus_valve",
	"core_ch03_proxima_cryo",
	"core_ch04_teegarden_spore",
	"core_ch05_trappist_surge",
	"core_ch06_lhs_drill",
	"core_ch07_ross_capacitor",
	"core_ch08_toi700_prism",
	"core_ch09_k218_anchor",
	"core_ch10_k186_mycelium",
	"core_ch11_k442_twin_sun",
	"core_ch12_k452_chronos",
	"core_ch13_earth_aegis",
	"core_ch14_ark_harmonic",
]

const TACTICAL_CORES: Dictionary = {
	"core_ch01_mars_ram": {
		"id": "core_ch01_mars_ram",
		"chapter_num": 1,
		"name": "铁暴破城液压栓",
		"short_name": "铁暴液压栓",
		"element": "kinetic",
		"subboss_enemy_id": "v3_subboss_mars_warden",
		"subboss_encounter_id": "v3_ch01_subboss",
		"desc": "右臂义体普攻伤害 +200，且造成击退撞墙时额外抽 1 张牌。",
	},
	"core_ch02_venus_valve": {
		"id": "core_ch02_venus_valve",
		"chapter_num": 2,
		"name": "熔压双温裂变阀",
		"short_name": "双温裂变阀",
		"element": "thermal",
		"subboss_enemy_id": "v3_subboss_venus_arbiter",
		"subboss_encounter_id": "v3_ch02_subboss",
		"desc": "义体普攻与卡牌触发【热能休克】时回复 1 EP 并获得 350 护盾。",
	},
	"core_ch03_proxima_cryo": {
		"id": "core_ch03_proxima_cryo",
		"chapter_num": 3,
		"name": "永冻绝对零度芯",
		"short_name": "绝对零度芯",
		"element": "thermal",
		"subboss_enemy_id": "v3_subboss_proxima_warden",
		"subboss_encounter_id": "v3_ch03_subboss",
		"desc": "每场战斗首回合义体普攻额外施加 2 层【低温灼烧】与 300 护盾。",
	},
	"core_ch04_teegarden_spore": {
		"id": "core_ch04_teegarden_spore",
		"chapter_num": 4,
		"name": "生体共生汲取环",
		"short_name": "共生汲取环",
		"element": "biochemical",
		"subboss_enemy_id": "v3_subboss_tauceti_warden",
		"subboss_encounter_id": "v3_ch04_subboss",
		"desc": "义体普攻命中后为 417 恢复 220 生命值。",
	},
	"core_ch05_trappist_surge": {
		"id": "core_ch05_trappist_surge",
		"chapter_num": 5,
		"name": "潮汐超压增幅器",
		"short_name": "超压增幅器",
		"element": "pressure",
		"subboss_enemy_id": "v3_subboss_teegarden_warden",
		"subboss_encounter_id": "v3_ch05_subboss",
		"desc": "触发【出牌自动切换元素】时（每回合首次），本回合下一次攻击伤害 +250。",
	},
	"core_ch06_lhs_drill": {
		"id": "core_ch06_lhs_drill",
		"chapter_num": 6,
		"name": "深核钨钢穿甲锥",
		"short_name": "钨钢穿甲锥",
		"element": "pressure",
		"subboss_enemy_id": "v3_subboss_trappist_warden",
		"subboss_encounter_id": "v3_ch06_subboss",
		"desc": "义体普攻无视目标 50% 护盾并额外削减目标 350 护盾。",
	},
	"core_ch07_ross_capacitor": {
		"id": "core_ch07_ross_capacitor",
		"chapter_num": 7,
		"name": "耀斑高频蓄能匣",
		"short_name": "高频蓄能匣",
		"element": "electromagnetic",
		"subboss_enemy_id": "v3_subboss_lhs_warden",
		"subboss_encounter_id": "v3_ch07_subboss",
		"desc": "回合结束若有剩余 EP 转入超容储备，下回合义体普攻伤害 +350。",
	},
	"core_ch08_toi700_prism": {
		"id": "core_ch08_toi700_prism",
		"chapter_num": 8,
		"name": "暮光紫晶共鸣核",
		"short_name": "紫晶共鸣核",
		"element": "electromagnetic",
		"subboss_enemy_id": "v3_subboss_toi700_warden",
		"subboss_encounter_id": "v3_ch08_subboss",
		"desc": "携带的 3 种元素均在同一回合内打出过卡牌或普攻时，立即抽 1 张牌并回复 1 EP（每回合限 1 次）。",
	},
	"core_ch09_k218_anchor": {
		"id": "core_ch09_k218_anchor",
		"chapter_num": 9,
		"name": "深渊重锚稳定器",
		"short_name": "重锚稳定器",
		"element": "gravity",
		"subboss_enemy_id": "v3_subboss_k218_warden",
		"subboss_encounter_id": "v3_ch09_subboss",
		"desc": "受到敌方强制位移或重击时，自动获得 400 护盾（每回合限 1 次）。",
	},
	"core_ch10_k186_mycelium": {
		"id": "core_ch10_k186_mycelium",
		"chapter_num": 10,
		"name": "赤林孢子催化器",
		"short_name": "孢子催化器",
		"element": "biochemical",
		"subboss_enemy_id": "v3_subboss_k186_warden",
		"subboss_encounter_id": "v3_ch10_subboss",
		"desc": "目标每带有 1 种负面状态，义体普攻对其额外造成 +150 伤害（上限 +450）。",
	},
	"core_ch11_k442_twin_sun": {
		"id": "core_ch11_k442_twin_sun",
		"chapter_num": 11,
		"name": "双日聚变增压阀",
		"short_name": "双日增压阀",
		"element": "radiation",
		"subboss_enemy_id": "v3_subboss_k442_warden",
		"subboss_encounter_id": "v3_ch11_subboss",
		"desc": "空手/无牌可出触发【义体应急超载】时，伤害加成由 +35% 提升至 +75% 并获得 450 护盾。",
	},
	"core_ch12_k452_chronos": {
		"id": "core_ch12_k452_chronos",
		"chapter_num": 12,
		"name": "纪元星盘回响仪",
		"short_name": "星盘回响仪",
		"element": "radiation",
		"subboss_enemy_id": "v3_subboss_k452_warden",
		"subboss_encounter_id": "v3_ch12_subboss",
		"desc": "每场战斗第 1 次使用【起手战术调度 (Mulligan)】后，开局额外获得 1 点临时 EP。",
	},
	"core_ch13_earth_aegis": {
		"id": "core_ch13_earth_aegis",
		"chapter_num": 13,
		"name": "天穹逆熵反应装甲",
		"short_name": "天穹反应甲",
		"element": "gravity",
		"subboss_enemy_id": "v3_subboss_earth_warden",
		"subboss_encounter_id": "v3_ch13_subboss",
		"desc": "每场战斗开始时获得 800 初始护盾，且义体普攻附带 1 层【易伤/破绽】。",
	},
	"core_ch14_ark_harmonic": {
		"id": "core_ch14_ark_harmonic",
		"chapter_num": 14,
		"name": "归巢候鸟终焉核",
		"short_name": "归巢终焉核",
		"element": "kinetic",
		"subboss_enemy_id": "v3_subboss_guichao_warden",
		"subboss_encounter_id": "v3_ch14_subboss",
		"desc": "全属性义体普攻基础威力 +30%，打出超限神话终极卡后重置当回合义体普攻冷却！",
	},
}

const ENEMY_DEBUFF_KEYS: Array[String] = [
	"burn", "frostburn", "vulnerable", "weaken", "weak",
	"pollution", "corrode", "stun", "emp", "emp_vuln",
	"charge", "chill", "collapse", "blight",
]


static func get_all_core_ids() -> Array[String]:
	return TACTICAL_CORE_ORDER.duplicate()


static func is_valid_core_id(core_id: String) -> bool:
	return TACTICAL_CORES.has(core_id)


static func get_core_def(core_id: String) -> Dictionary:
	if not TACTICAL_CORES.has(core_id):
		return {}
	return (TACTICAL_CORES[core_id] as Dictionary).duplicate(true)


static func get_core_id_for_chapter(chapter_num: int) -> String:
	if chapter_num < 1 or chapter_num > TACTICAL_CORE_ORDER.size():
		return ""
	return TACTICAL_CORE_ORDER[chapter_num - 1]


static func get_core_id_for_subboss(encounter_or_enemy_id: String) -> String:
	if encounter_or_enemy_id == "":
		return ""
	for cid: String in TACTICAL_CORE_ORDER:
		var cdef: Dictionary = TACTICAL_CORES[cid] as Dictionary
		if str(cdef.get("subboss_encounter_id", "")) == encounter_or_enemy_id or str(cdef.get("subboss_enemy_id", "")) == encounter_or_enemy_id:
			return cid
	return ""


static func get_overdrive_mult_pct(state: BattleState) -> int:
	if state != null and state.has_prosthetic_core("core_ch11_k442_twin_sun"):
		return TWIN_SUN_OVERDRIVE_MULT_PCT
	return EMERGENCY_OVERDRIVE_MULT_PCT


static func count_enemy_debuffs(enemy: Dictionary) -> int:
	if enemy.is_empty():
		return 0
	var sts: Dictionary = enemy.get("statuses", {}) as Dictionary
	var cnt: int = 0
	for k: String in ENEMY_DEBUFF_KEYS:
		if sts.has(k):
			cnt += 1
	return cnt


static func get_max_uses_per_turn(state: BattleState) -> int:
	if state == null:
		return 1
	return 2 if bool(state.prosthetic_mods.get("double_cast", false)) else 1


static func get_tier_bonus_damage(state: BattleState) -> int:
	if state == null:
		return 0
	var ch_bonus: int = int(floor(float(clampi(state.chapter_tier, 0, 14)) / 2.0)) * 50
	var skill_bonus: int = 0
	if state.skills.size() >= 6:
		skill_bonus = 100
	elif state.skills.size() >= 3:
		skill_bonus = 50
	var mod_bonus: int = maxi(0, int(state.prosthetic_mods.get("bonus_dmg", 0)))
	var core_bonus: int = 0
	if state.has_prosthetic_core("core_ch01_mars_ram"):
		core_bonus += 200
	if state.has_prosthetic_core("core_ch07_ross_capacitor") and state.core_ch07_active_this_turn:
		core_bonus += 350
	return ch_bonus + skill_bonus + mod_bonus + core_bonus


static func get_strike_spec(element_id: String, state: BattleState = null, is_overdrive: bool = false, target_enemy: Dictionary = {}) -> Dictionary:
	var el: String = element_id if ELEMENTAL_STRIKES.has(element_id) else "kinetic"
	var base: Dictionary = (ELEMENTAL_STRIKES[el] as Dictionary).duplicate(true)
	var tier_add: int = get_tier_bonus_damage(state)
	var raw_base: int = int(base.get("base_dmg", 450))
	if state != null and state.has_prosthetic_core("core_ch14_ark_harmonic"):
		raw_base = int(floor(float(raw_base * 130) / 100.0))
	var raw_dmg: int = raw_base + tier_add
	if state != null and state.has_prosthetic_core("core_ch10_k186_mycelium") and not target_enemy.is_empty():
		var debuff_cnt: int = count_enemy_debuffs(target_enemy)
		raw_dmg += mini(450, debuff_cnt * 150)
	if state != null and state.core_ch05_next_attack_flat_bonus > 0:
		raw_dmg += state.core_ch05_next_attack_flat_bonus
	var raw_sh: int = int(base.get("shield", 0))
	var raw_heal: int = int(base.get("heal", 0))
	var raw_chain: int = int(base.get("chain_dmg", 0))
	var raw_strip: int = int(base.get("strip_shield", 0))
	var od_mult: int = get_overdrive_mult_pct(state)
	if is_overdrive:
		raw_dmg = int(floor(float(raw_dmg * od_mult) / 100.0))
		raw_sh = int(floor(float(raw_sh * od_mult) / 100.0))
		raw_heal = int(floor(float(raw_heal * od_mult) / 100.0))
		raw_chain = int(floor(float(raw_chain * od_mult) / 100.0))
		raw_strip = int(floor(float(raw_strip * od_mult) / 100.0))
	if state != null and state.has_prosthetic_core("core_ch04_teegarden_spore"):
		raw_heal += 220
	if state != null and state.has_prosthetic_core("core_ch06_lhs_drill"):
		raw_strip += 350
	if state != null and is_overdrive and state.has_prosthetic_core("core_ch11_k442_twin_sun"):
		raw_sh += 450
	if state != null and state.turn == 1 and state.has_prosthetic_core("core_ch03_proxima_cryo"):
		raw_sh += 300
	base["element"] = el
	base["effective_dmg"] = raw_dmg
	base["effective_shield"] = raw_sh
	base["effective_heal"] = raw_heal
	base["effective_chain_dmg"] = raw_chain
	base["effective_strip_shield"] = raw_strip
	base["overdrive"] = is_overdrive
	base["overdrive_mult_pct"] = od_mult
	base["tier_bonus"] = tier_add
	base["active_cores"] = state.equipped_prosthetic_cores.duplicate() if state != null else []
	return base


static func on_thermal_shock_triggered(engine: BattleEngine) -> void:
	if engine == null or engine.state == null:
		return
	var st: BattleState = engine.state
	if not st.has_prosthetic_core("core_ch02_venus_valve"):
		return
	var cap: int = maxi(st.ep_max, st.overcap_max_ep)
	st.ep = mini(cap, st.ep + 1)
	engine.gain_player_shield(350)
	st.stats_prosthetic_core_triggers += 1
	st.logs.append("PROSTHETIC_CORE core_ch02_venus_valve +1EP +350SH")
	st.push_visual_event({
		"type": "prosthetic_core_trigger",
		"core_id": "core_ch02_venus_valve",
		"tile": st.player_tile,
		"ep_gain": 1,
		"shield": 350,
	})


static func check_tri_element_resonance(engine: BattleEngine) -> void:
	if engine == null or engine.state == null:
		return
	var st: BattleState = engine.state
	if not st.has_prosthetic_core("core_ch08_toi700_prism") or st.core_ch08_prism_triggered_this_turn:
		return
	var matched: bool = false
	if st.equipped_elements.size() >= 3:
		matched = true
		for eq_el: String in st.equipped_elements:
			if int(st.played_element_counts.get(eq_el, 0)) <= 0:
				matched = false
				break
	else:
		var distinct_played: int = 0
		for k: Variant in st.played_element_counts.keys():
			if int(st.played_element_counts[k]) > 0:
				distinct_played += 1
		matched = (distinct_played >= 3)
	if not matched:
		return
	st.core_ch08_prism_triggered_this_turn = true
	st.stats_prosthetic_core_triggers += 1
	engine.draw_cards(1)
	var cap: int = maxi(st.ep_max, st.overcap_max_ep)
	st.ep = mini(cap, st.ep + 1)
	st.logs.append("PROSTHETIC_CORE core_ch08_toi700_prism TRI_RESONANCE +1DRAW +1EP")
	st.push_visual_event({
		"type": "prosthetic_core_trigger",
		"core_id": "core_ch08_toi700_prism",
		"tile": st.player_tile,
		"draw": 1,
		"ep_gain": 1,
	})


static func on_player_heavy_hit_or_displaced(engine: BattleEngine, reason: String = "heavy_hit") -> void:
	if engine == null or engine.state == null:
		return
	var st: BattleState = engine.state
	if not st.has_prosthetic_core("core_ch09_k218_anchor") or st.core_ch09_anchor_triggered_this_turn:
		return
	st.core_ch09_anchor_triggered_this_turn = true
	st.stats_prosthetic_core_triggers += 1
	engine.gain_player_shield(400)
	st.logs.append("PROSTHETIC_CORE core_ch09_k218_anchor (%s) +400SH" % reason)
	st.push_visual_event({
		"type": "prosthetic_core_trigger",
		"core_id": "core_ch09_k218_anchor",
		"tile": st.player_tile,
		"shield": 400,
		"reason": reason,
	})


static func can_use_strike(engine: BattleEngine, target_idx: int = 0) -> Dictionary:
	if engine == null or engine.state == null:
		return { "ok": false, "reason": "missing_engine" }
	var st: BattleState = engine.state
	if st.result != "ongoing" or st.phase != "player":
		return { "ok": false, "reason": "not_player_phase" }
	var max_uses: int = get_max_uses_per_turn(st)
	if st.prosthetic_strike_uses_this_turn >= max_uses or (max_uses <= 1 and st.prosthetic_strike_used_this_turn):
		return { "ok": false, "reason": "already_used_this_turn", "uses_remaining": 0 }
	var alive: Array[Dictionary] = st.get_alive_enemies()
	if alive.is_empty():
		return { "ok": false, "reason": "no_alive_enemies" }
	var clamped_idx: int = clampi(target_idx, 0, alive.size() - 1)
	var is_overdrive: bool = not engine.has_any_playable_card()
	var spec: Dictionary = get_strike_spec(st.current_element, st, is_overdrive, alive[clamped_idx])
	return {
		"ok": true,
		"cost": 0,
		"element": str(spec["element"]),
		"strike_name": str(spec["name"]),
		"overdrive": is_overdrive,
		"target_idx": clamped_idx,
		"target_uid": int(alive[clamped_idx].get("uid", -1)),
		"uses_remaining": max_uses - st.prosthetic_strike_uses_this_turn,
		"spec": spec,
	}


static func execute_strike(engine: BattleEngine, target_idx: int = 0) -> Dictionary:
	var chk: Dictionary = can_use_strike(engine, target_idx)
	if not bool(chk.get("ok", false)):
		return chk
	var st: BattleState = engine.state
	var alive: Array[Dictionary] = st.get_alive_enemies()
	var clamped_idx: int = int(chk["target_idx"])
	var target: Dictionary = alive[clamped_idx]
	var target_uid: int = int(target.get("uid", -1))
	var target_tile: int = int(target.get("tile", 0))
	var is_overdrive: bool = bool(chk["overdrive"])
	var spec: Dictionary = chk["spec"] as Dictionary
	var elem: String = str(spec["element"])
	var base_dmg: int = int(spec["effective_dmg"])
	var shield_gained: int = 0
	var heal_gained: int = 0
	var total_hp_dmg: int = 0

	# Consume CH05 auto-shift flat attack bonus if it was factored into effective_dmg
	if st.core_ch05_next_attack_flat_bonus > 0:
		st.core_ch05_next_attack_flat_bonus = 0

	# Commit usage counters & track element usage for CH08 Tri-Element Resonance
	st.prosthetic_strike_uses_this_turn += 1
	var max_uses: int = get_max_uses_per_turn(st)
	st.prosthetic_strike_used_this_turn = (st.prosthetic_strike_uses_this_turn >= max_uses)
	st.stats_prosthetic_strikes += 1
	st.played_element_counts[elem] = int(st.played_element_counts.get(elem, 0)) + 1

	# Element-specific pre-damage / damage / post-damage effects
	var cond_pct: int = 100
	var pierce_pct: int = 0
	if elem == "thermal":
		var t_sts: Dictionary = target.get("statuses", {}) as Dictionary
		if t_sts.has("frostburn"):
			# Trigger Thermal Shock!
			t_sts.erase("frostburn")
			cond_pct += 50
			var sh_pre: int = int(target.get("shield", 0))
			var shatter_v: int = int(spec.get("thermal_shock_shatter", 800))
			target["shield"] = maxi(0, sh_pre - shatter_v)
			engine._check_channel_transfer_shield_break(target, sh_pre)
			engine._add_status(t_sts, "vulnerable", 25, 2, false)
			target["statuses"] = t_sts
			st.stats_reactions += 1
			st.stats_thermal_shocks += 1
			st.push_visual_event({ "type": "reaction", "id": "thermal_shock", "tile": target_tile, "mode": "hot" })
			on_thermal_shock_triggered(engine)
	elif elem == "gravity":
		var grav_sh_base: int = int(ELEMENTAL_STRIKES["gravity"].get("shield", 350))
		if is_overdrive:
			grav_sh_base = int(floor(float(grav_sh_base * get_overdrive_mult_pct(st)) / 100.0))
		if grav_sh_base > 0:
			var sh_before_p: int = st.player_shield
			engine.gain_player_shield(grav_sh_base)
			shield_gained += maxi(0, st.player_shield - sh_before_p)
		if int(target.get("shield", 0)) > 0:
			base_dmg += int(spec.get("shield_crush_bonus", 250))
	elif elem == "pressure":
		pierce_pct = int(spec.get("pierce_pct", 50))
		var strip_v: int = int(ELEMENTAL_STRIKES["pressure"].get("strip_shield", 300))
		if is_overdrive:
			strip_v = int(floor(float(strip_v * get_overdrive_mult_pct(st)) / 100.0))
		if strip_v > 0:
			var sh_pre_p: int = int(target.get("shield", 0))
			target["shield"] = maxi(0, sh_pre_p - strip_v)
			engine._check_channel_transfer_shield_break(target, sh_pre_p)

	# CH06 Deep-Core Tungsten Drill: 50% shield pierce + strip 350 enemy shield
	if st.has_prosthetic_core("core_ch06_lhs_drill"):
		pierce_pct = maxi(pierce_pct, 50)
		var sh_pre_d: int = int(target.get("shield", 0))
		if sh_pre_d > 0:
			target["shield"] = maxi(0, sh_pre_d - 350)
			engine._check_channel_transfer_shield_break(target, sh_pre_d)
		st.stats_prosthetic_core_triggers += 1

	# CH11 Twin Sun Overdrive bonus shield (+450)
	if is_overdrive and st.has_prosthetic_core("core_ch11_k442_twin_sun"):
		var sh_before_ts: int = st.player_shield
		engine.gain_player_shield(450)
		shield_gained += maxi(0, st.player_shield - sh_before_ts)
		st.stats_prosthetic_core_triggers += 1

	# CH03 Proxima Cryo Core: Turn-1 prosthetic strike grants +300 shield & 2 stacks frostburn
	if st.turn == 1 and st.has_prosthetic_core("core_ch03_proxima_cryo"):
		var sh_before_c3: int = st.player_shield
		engine.gain_player_shield(300)
		shield_gained += maxi(0, st.player_shield - sh_before_c3)
		st.stats_prosthetic_core_triggers += 1

	var final_dmg: int = engine.compute_damage(target, base_dmg, "element", elem, 100, cond_pct, 100)
	var hp_lost: int = engine._deal_card_damage(target_uid, final_dmg, pierce_pct, 0, false, elem)
	total_hp_dmg += hp_lost

	# Post-hit elemental signature effects
	if elem == "kinetic":
		if bool(target.get("alive", false)):
			var push_d: int = int(spec.get("push", 1))
			var near_t: int = GridSystem.enemy_closest_tile(st, target, st.player_tile)
			var away_dir: Vector2i = GridSystem.direction_away(st, st.player_tile, near_t)
			if away_dir != GridSystem.DIR_NONE:
				GridSystem.displace_unit_dir(st, "enemy", target_uid, away_dir, push_d, engine, 0, null, false)
	elif elem == "thermal":
		if bool(target.get("alive", false)):
			engine._apply_burn(target, int(spec.get("ignite_val", 200)), int(spec.get("ignite_turns", 2)))
	elif elem == "electromagnetic":
		var oc_add: int = int(spec.get("overclock_gain", 1))
		st.em_overclock_stacks = mini(6, st.em_overclock_stacks + oc_add)
		if bool(target.get("alive", false)):
			var em_sts: Dictionary = target.get("statuses", {}) as Dictionary
			engine._add_status(em_sts, "charge", int(spec.get("charge_gain", 1)), 4, true)
			var ch_cur: Dictionary = em_sts["charge"] as Dictionary
			ch_cur["value"] = mini(4, int(ch_cur.get("value", 1)))
			target["statuses"] = em_sts
		var chain_dmg: int = int(spec.get("effective_chain_dmg", 250))
		if chain_dmg > 0:
			var adj_enemy: Dictionary = _find_nearest_other_enemy(st, target_uid, target_tile)
			if not adj_enemy.is_empty():
				engine.deal_direct_damage_to_enemy(int(adj_enemy.get("uid", -1)), chain_dmg, false, "prosthetic_em_chain")
	elif elem == "pressure":
		# Front-row splash against enemies in same row as target
		var splash_pct: int = int(spec.get("front_row_splash_pct", 55))
		var splash_dmg: int = int(floor(float(final_dmg * splash_pct) / 100.0))
		if splash_dmg > 0:
			var tgt_row: int = st.tile_y(target_tile)
			for other_p: Dictionary in st.get_alive_enemies():
				if int(other_p.get("uid", -1)) == target_uid:
					continue
				if st.tile_y(int(other_p.get("tile", 0))) == tgt_row:
					engine.deal_direct_damage_to_enemy(int(other_p.get("uid", -1)), splash_dmg, false, "prosthetic_pressure_row")
	elif elem == "radiation":
		if bool(target.get("alive", false)):
			engine._apply_pollution(target, int(spec.get("pollution_dmg", 250)), int(spec.get("pollution_stacks", 2)))
	elif elem == "biochemical":
		if bool(target.get("alive", false)):
			var bio_sts: Dictionary = target.get("statuses", {}) as Dictionary
			engine._add_status(bio_sts, "corrode", int(spec.get("corrode_val", 350)), int(spec.get("corrode_turns", 2)), false)
			target["statuses"] = bio_sts
		var base_heal: int = int(ELEMENTAL_STRIKES["biochemical"].get("heal", 180))
		if is_overdrive:
			base_heal = int(floor(float(base_heal * get_overdrive_mult_pct(st)) / 100.0))
		if base_heal > 0:
			var hp_pre_b: int = st.player_hp
			engine._heal_player(base_heal, "prosthetic_biochemical")
			heal_gained += maxi(0, st.player_hp - hp_pre_b)

	# CH03 Proxima Cryo Core post-hit: apply 2 stacks frostburn on Turn 1
	if st.turn == 1 and st.has_prosthetic_core("core_ch03_proxima_cryo") and bool(target.get("alive", false)):
		var c3_sts: Dictionary = target.get("statuses", {}) as Dictionary
		engine._add_status(c3_sts, "frostburn", 250, 2, false)
		var fb_entry: Dictionary = c3_sts["frostburn"] as Dictionary
		fb_entry["stacks"] = int(fb_entry.get("stacks", 0)) + 2
		target["statuses"] = c3_sts

	# CH04 Teegarden Spore Ring: heal 417 for 220 HP on prosthetic strike hit
	if st.has_prosthetic_core("core_ch04_teegarden_spore"):
		var hp_pre_c4: int = st.player_hp
		engine._heal_player(220, "core_ch04_teegarden_spore")
		heal_gained += maxi(0, st.player_hp - hp_pre_c4)
		st.stats_prosthetic_core_triggers += 1

	# CH13 Earth Aegis: apply 1 layer vulnerable on prosthetic strike
	if st.has_prosthetic_core("core_ch13_earth_aegis") and bool(target.get("alive", false)):
		var c13_sts: Dictionary = target.get("statuses", {}) as Dictionary
		engine._add_status(c13_sts, "vulnerable", 25, 1, false)
		target["statuses"] = c13_sts
		st.stats_prosthetic_core_triggers += 1

	# Prosthetic Weapon Mods (played during this battle)
	var cleave_pct: int = int(st.prosthetic_mods.get("cleave", 0))
	if cleave_pct > 0:
		var adj_c: Dictionary = _find_nearest_other_enemy(st, target_uid, target_tile)
		if not adj_c.is_empty():
			var c_dmg: int = int(floor(float(final_dmg * cleave_pct) / 100.0))
			if c_dmg > 0:
				engine.deal_direct_damage_to_enemy(int(adj_c.get("uid", -1)), c_dmg, false, "prosthetic_cleave")

	var ls_pct: int = int(st.prosthetic_mods.get("lifesteal_pct", 0))
	if ls_pct > 0 and total_hp_dmg > 0:
		var ls_heal: int = int(floor(float(total_hp_dmg * ls_pct) / 100.0))
		if ls_heal > 0:
			var hp_pre_ls: int = st.player_hp
			engine._heal_player(ls_heal, "prosthetic_lifesteal")
			heal_gained += maxi(0, st.player_hp - hp_pre_ls)

	if bool(st.prosthetic_mods.get("overdrive_stun", false)) and is_overdrive and bool(target.get("alive", false)):
		var os_sts: Dictionary = target.get("statuses", {}) as Dictionary
		engine._add_status(os_sts, "stun", 1, 1, false)
		engine._add_status(os_sts, "weaken", 1, 1, false)
		target["statuses"] = os_sts

	# CH08 Tri-Element Resonance check
	check_tri_element_resonance(engine)

	st.logs.append("PROSTHETIC_STRIKE %s (%s) overdrive=%s dmg=%d sh=%d heal=%d" % [
		str(spec["name"]), elem, str(is_overdrive), final_dmg, shield_gained, heal_gained
	])
	st.push_visual_event({
		"type": "prosthetic_strike",
		"element": elem,
		"strike_id": str(spec["id"]),
		"strike_name": str(spec["name"]),
		"overdrive": is_overdrive,
		"target_uid": target_uid,
		"target_tile": target_tile,
		"damage": final_dmg,
		"hp_damage": total_hp_dmg,
		"shield": shield_gained,
		"heal": heal_gained,
		"uses_remaining": maxi(0, max_uses - st.prosthetic_strike_uses_this_turn),
	})
	engine._check_battle_end()
	return {
		"ok": true,
		"element": elem,
		"strike_name": str(spec["name"]),
		"overdrive": is_overdrive,
		"damage": final_dmg,
		"hp_damage": total_hp_dmg,
		"shield": shield_gained,
		"heal": heal_gained,
		"target_uid": target_uid,
		"uses_remaining": maxi(0, max_uses - st.prosthetic_strike_uses_this_turn),
	}


static func _find_nearest_other_enemy(st: BattleState, exclude_uid: int, origin_tile: int) -> Dictionary:
	var best: Dictionary = {}
	var best_d: int = 999
	for e: Dictionary in st.get_alive_enemies():
		if int(e.get("uid", -1)) == exclude_uid:
			continue
		var d: int = GridSystem.enemy_distance_to_tile(st, e, origin_tile)
		if d < best_d:
			best_d = d
			best = e
	return best
