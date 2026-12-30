extends SceneTree
## v2.0 Championship 5,000+ Match Monte Carlo Balance Lab
## Usage:
##   godot --headless --path 01-Godot工程 --script res://src/sim/championship_balance_lab.gd
##   Optional flags:
##     --scale=1.0            (trial multiplier; 1.0 = ~5,500+ battles, 0.25 = quick sweep)
##     --section=all|chapters|matrix|cards|archetypes
##     --json-out=/abs/path.json

const ALL_ELEMENTS: Array[String] = [
	"kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical",
]

const CORE_FOR_ELEMENT: Dictionary = {
	"kinetic": "catapult",
	"thermal": "furnace",
	"gravity": "singularity",
	"electromagnetic": "phase_prism",
	"pressure": "furnace",
	"radiation": "phase_prism",
	"biochemical": "singularity",
}

var gd: GameData = null
var bot: StrategyBot = null
var card_telemetry: Dictionary = {}
var total_battles: int = 0
var total_zone_errors: int = 0


func _initialize() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	if not bool(loaded.get("ok", false)):
		push_error("DataLoader failed: %s" % str(loaded.get("errors", [])))
		quit(1)
		return
	gd = loaded["data"] as GameData
	bot = StrategyBot.new()

	var scale_f: float = _parse_float_arg("--scale=", 1.0)
	var section: String = _parse_str_arg("--section=", "all")
	var json_out: String = _parse_str_arg("--json-out=", "")

	_init_card_telemetry()

	var t0: int = Time.get_ticks_msec()
	var report: Dictionary = {
		"scale": scale_f,
		"chapters_boss": [],
		"chapters_wild": [],
		"tri_element_matrix": [],
		"speed_philosophies": [],
		"element_summary": {},
		"archetypes": [],
		"card_coverage": {},
	}

	print("====================================================================================")
	print("=== 逆熵-候鸟 v2.0 Championship Monte Carlo Balance Lab (scale=%.2f, section=%s) ===" % [scale_f, section])
	print("====================================================================================")

	if section == "all" or section == "chapters":
		_run_all_15_chapters(scale_f, report)
	if section == "all" or section == "matrix":
		_run_21_tri_element_matrix(scale_f, report)
	if section == "all" or section == "archetypes":
		_run_speed_and_flagship_archetypes(scale_f, report)
	if section == "all" or section == "cards":
		_run_192_card_stratified_audit(scale_f, report)

	_summarize_card_telemetry(report)

	var elapsed_s: float = float(Time.get_ticks_msec() - t0) / 1000.0
	report["total_battles"] = total_battles
	report["total_zone_errors"] = total_zone_errors
	report["elapsed_sec"] = elapsed_s

	print("\n====================================================================================")
	print("GRAND TOTALS: battles=%d | zone_errors=%d | elapsed=%.2fs" % [total_battles, total_zone_errors, elapsed_s])
	print("====================================================================================")

	if json_out != "":
		var fa: FileAccess = FileAccess.open(json_out, FileAccess.WRITE)
		if fa != null:
			fa.store_string(JSON.stringify(report, "  "))
			fa.close()
			print("Saved JSON telemetry to: %s" % json_out)

	quit(1 if total_zone_errors > 0 else 0)


func _parse_float_arg(prefix: String, default_val: float) -> float:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return float(a.get_slice("=", 1))
	return default_val


func _parse_str_arg(prefix: String, default_val: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return a.get_slice("=", 1)
	return default_val


func _scaled_trials(base_n: int, scale_f: float, min_n: int = 4) -> int:
	return maxi(min_n, int(roundf(float(base_n) * scale_f)))


func _init_card_telemetry() -> void:
	card_telemetry.clear()
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		card_telemetry[cid] = {
			"card_id": cid,
			"name": str(cdef.get("name", cid)),
			"scope": str(cdef.get("scope", "")),
			"element": str(cdef.get("element", "")),
			"cost": int(roundf(float(cdef.get("cost", 0)))),
			"rarity": str(cdef.get("rarity", "common")),
			"decks_included": 0,
			"wins_when_in_deck": 0,
			"drawn_turns": 0,
			"affordable_turns": 0,
			"played_count": 0,
			"total_ep_spent": 0,
			"total_impact": 0.0,
			"overcap_turn_sum": 0,
			"overcap_plays": 0,
		}


func _build_chapter_collection(chapter_num: int, unlocked_elems: Array[String]) -> Dictionary:
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		var uch: int = int(roundf(float(cdef.get("unlock_chapter", 0))))
		if uch > chapter_num:
			continue
		var sc: String = str(cdef.get("scope", ""))
		var el: String = str(cdef.get("element", ""))
		if sc == "element" and not unlocked_elems.has(el):
			continue
		var lim: int = DeckBuilder.copy_limit_for_card(cdef)
		if lim > 0:
			col[cid] = lim
	return col


func _build_full_collection() -> Dictionary:
	var col: Dictionary = {}
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		var lim: int = DeckBuilder.copy_limit_for_card(cdef)
		if lim > 0:
			col[cid] = lim
	return col


func _unlocked_elements_for_chapter(ch_num: int) -> Array[String]:
	var out: Array[String] = ["kinetic", "thermal", "gravity"]
	if ch_num >= 1:
		out.append("electromagnetic")
	if ch_num >= 2:
		out.append("pressure")
	if ch_num >= 3:
		out.append("radiation")
	if ch_num >= 9:
		out.append("biochemical")
	return out


func _chapter_configs() -> Array[Dictionary]:
	return [
		{ "ch": "CH00", "num": 0, "ep": 5, "boss_enc": "z1_boss_sweeper", "wild_enc": "z1_riot_pair", "pool": "zone_1", "sw": "calm", "opts": {}, "mods": [] },
		{ "ch": "CH01", "num": 1, "ep": 5, "boss_enc": "m3_seeder", "wild_enc": "m2_maintenance", "pool": "mars_pool", "sw": "duststorm", "opts": {}, "mods": ["entropy_expander"] },
		{ "ch": "CH02", "num": 2, "ep": 6, "boss_enc": "v2_boss_a1", "wild_enc": "v1_furnace", "pool": "venus_boss_pool", "sw": "high_pressure", "opts": {}, "mods": ["entropy_expander"] },
		{ "ch": "CH03", "num": 3, "ep": 6, "boss_enc": "p3_boss_b1", "wild_enc": "p3_day_guards", "pool": "proxima_boss_pool", "sw": "eternal_day", "opts": { "day_night_zones": true, "day_side": "right" }, "mods": ["entropy_expander"] },
		{ "ch": "CH04", "num": 4, "ep": 7, "boss_enc": "c4_boss_c1", "wild_enc": "c4_sweepers", "pool": "tauceti_boss_pool", "sw": "debris_storm", "opts": { "collision_bonus_pct": 150 }, "mods": ["entropy_expander", "phase_battery"] },
		{ "ch": "CH05", "num": 5, "ep": 7, "boss_enc": "t5_boss_t1", "wild_enc": "t5_patrols", "pool": "teegarden_boss_pool", "sw": "hot_edge", "opts": {}, "mods": ["entropy_expander", "phase_battery"] },
		{ "ch": "CH06", "num": 6, "ep": 8, "boss_enc": "e6_boss_e1", "wild_enc": "e6_mag_guards", "pool": "trappist_boss_pool", "sw": "magnet_storm", "opts": {}, "mods": ["entropy_expander", "phase_battery"] },
		{ "ch": "CH07", "num": 7, "ep": 8, "boss_enc": "l7_boss_l1", "wild_enc": "l7_ore_haulers", "pool": "lhs1140_boss_pool", "sw": "high_gravity", "opts": {}, "mods": ["phase_battery", "resonance_capacitor"] },
		{ "ch": "CH08", "num": 8, "ep": 9, "boss_enc": "n8_boss_n1", "wild_enc": "n8_night_guards", "pool": "toi700_boss_pool", "sw": "wind_band", "opts": {}, "mods": ["phase_battery", "resonance_capacitor"] },
		{ "ch": "CH09", "num": 9, "ep": 9, "boss_enc": "d9_boss_d1", "wild_enc": "d9_divers", "pool": "k218b_boss_pool", "sw": "deep_sea", "opts": { "no_ground": true }, "mods": ["phase_battery", "resonance_capacitor"] },
		{ "ch": "CH10", "num": 10, "ep": 10, "boss_enc": "k10_boss_furnace", "wild_enc": "k10_coast_guards", "pool": "kepler186_boss_pool", "sw": "cold_shore", "opts": {}, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor"] },
		{ "ch": "CH11", "num": 11, "ep": 10, "boss_enc": "k11_boss_k11", "wild_enc": "k11_long_guards", "pool": "kepler442_boss_pool", "sw": "long_dusk", "opts": {}, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor"] },
		{ "ch": "CH12", "num": 12, "ep": 11, "boss_enc": "k12_boss_p12", "wild_enc": "k12_guards", "pool": "kepler452_boss_pool", "sw": "ancient_sun", "opts": {}, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_anchor_kit"] },
		{ "ch": "CH13a", "num": 13, "ep": 11, "boss_enc": "e13_boss_fann", "wild_enc": "e13_guards", "pool": "earth_fann_pool", "sw": "receiver_veil", "opts": { "receiver_disabled": false }, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"] },
		{ "ch": "CH13b", "num": 13, "ep": 12, "boss_enc": "e13_boss_shepherd", "wild_enc": "e13_reclaimer", "pool": "earth_shepherd_pool", "sw": "receiver_veil", "opts": { "receiver_disabled": true }, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit"] },
		{ "ch": "CH14", "num": 14, "ep": 12, "boss_enc": "h14_boss_keeper", "wild_enc": "", "pool": "homecoming_boss_pool", "sw": "homecoming", "opts": {}, "mods": ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit"] },
	]


func _build_generalist_loadout(chapter_num: int, unlocked: Array[String], col: Dictionary, boss_enc: String) -> Dictionary:
	# Pick a balanced non-counter 3-element set (excludes boss weakness, also avoids putting boss 0.5x resist as primary)
	var enc: Dictionary = gd.get_encounter(boss_enc)
	var boss_weak: String = ""
	var boss_resist: String = ""
	for er: Variant in (enc.get("enemies", []) as Array):
		var ed: Dictionary = gd.get_enemy(str((er as Dictionary).get("enemy_id", "")))
		if boss_weak == "":
			boss_weak = str(ed.get("weak", ""))
		if boss_resist == "":
			boss_resist = str(ed.get("resist", ""))
	var elems: Array[String] = []
	for cand: String in ["thermal", "gravity", "electromagnetic", "pressure", "radiation", "kinetic", "biochemical"]:
		if unlocked.has(cand) and cand != boss_weak and cand != boss_resist and not elems.has(cand):
			elems.append(cand)
			if elems.size() >= 3:
				break
	for cand2: String in unlocked:
		if elems.size() >= 3:
			break
		if cand2 != boss_weak and not elems.has(cand2):
			elems.append(cand2)
	for cand3: String in unlocked:
		if elems.size() >= 3:
			break
		if not elems.has(cand3):
			elems.append(cand3)
	var deck: Array[String] = DeckBuilder._assemble_30_card_deck(gd, elems, col, [], boss_resist)
	return { "elements": elems, "cards": deck }


func _run_single_battle(
	enc_id: String,
	core_id: String,
	seed_val: int,
	deck_cards: Array,
	mods: Array[String],
	opts: Dictionary,
	mode: String, # "smart" | "naive"
	record_telemetry: bool
) -> Dictionary:
	var eng: BattleEngine = BattleEngine.create_battle(gd, enc_id, core_id, seed_val, deck_cards, mods, opts)
	total_battles += 1
	if eng == null:
		total_zone_errors += 1
		return { "won": false, "turns": 0, "hp_pct": 0.0, "unused_ep": 0.0, "ult_plays": 0, "err": true }

	var unused_ep_sum: int = 0
	var turns_counted: int = 0
	var card_played_this_battle: Dictionary = {}

	if mode == "naive":
		bot.play_battle_naive(eng, seed_val + 7771)
	elif record_telemetry:
		while eng.state.result == "ongoing" and eng.state.turn <= StrategyBot.MAX_TURNS:
			if eng.state.phase != "player":
				break
			var st: BattleState = eng.state
			# Track drawn/hand & affordable at start of turn (before shift/plays)
			var seen_hand_cids: Dictionary = {}
			for ci: CardInstance in st.hand:
				var cid: String = ci.card_id
				if not card_telemetry.has(cid):
					continue
				if not seen_hand_cids.has(cid):
					seen_hand_cids[cid] = true
					var rec: Dictionary = card_telemetry[cid] as Dictionary
					rec["drawn_turns"] = int(rec["drawn_turns"]) + 1
					var cdef: Dictionary = gd.get_card(cid)
					var sc: String = str(cdef.get("scope", ""))
					var cel: String = str(cdef.get("element", ""))
					var el_ok: bool = (sc != "element") or st.equipped_elements.is_empty() or st.equipped_elements.has(cel)
					var cost: int = eng.get_effective_card_cost(ci)
					var mythic_ready: bool = (int(roundf(float(cdef.get("cost", 0)))) < 11) or (st.turn >= 2)
					var shift_need: int = 0 if (sc != "element" or cel == st.current_element) else eng.get_shift_ep_cost()
					if el_ok and mythic_ready and (cost + shift_need) <= st.ep:
						rec["affordable_turns"] = int(rec["affordable_turns"]) + 1

			bot._maybe_shift_element(eng)
			var actions: int = 0
			var want_bank: int = bot._desired_bank_ep_for_hand(eng)
			while st.result == "ongoing" and st.phase == "player" and actions < StrategyBot.MAX_ACTIONS_PER_TURN:
				actions += 1
				var best: Dictionary = bot._pick_best_play(eng, want_bank)
				if best.is_empty():
					if bot._maybe_shift_element(eng):
						continue
					break
				var inst_id: int = int(best.get("instance_id", -1))
				var ci_p: CardInstance = st.get_card_in_hand(inst_id)
				if ci_p == null:
					break
				var p_cid: String = ci_p.card_id
				var eff_cost: int = eng.get_effective_card_cost(ci_p)
				var e_tot_pre: int = _sum_enemy_hp_sh(st)
				var p_sh_pre: int = st.player_shield
				var p_hp_pre: int = st.player_hp
				var res: Dictionary = eng.play_card(inst_id, best.get("target_info", {}) as Dictionary)
				if not bool(res.get("ok", false)):
					break
				var e_tot_post: int = _sum_enemy_hp_sh(st)
				var impact: float = float(maxi(0, e_tot_pre - e_tot_post)) + float(maxi(0, st.player_shield - p_sh_pre)) * 0.85 + float(maxi(0, st.player_hp - p_hp_pre)) * 1.1
				if card_telemetry.has(p_cid):
					var rec2: Dictionary = card_telemetry[p_cid] as Dictionary
					rec2["played_count"] = int(rec2["played_count"]) + 1
					rec2["total_ep_spent"] = int(rec2["total_ep_spent"]) + maxi(1, eff_cost)
					rec2["total_impact"] = float(rec2["total_impact"]) + impact
					if eff_cost >= 11:
						rec2["overcap_plays"] = int(rec2["overcap_plays"]) + 1
						rec2["overcap_turn_sum"] = int(rec2["overcap_turn_sum"]) + st.turn
				card_played_this_battle[p_cid] = true
				want_bank = bot._desired_bank_ep_for_hand(eng)
			if st.result == "ongoing" and st.phase == "player":
				unused_ep_sum += st.ep
				turns_counted += 1
				var disc: Array[int] = bot._pick_discards(eng)
				eng.end_turn(disc)
	else:
		while eng.state.result == "ongoing" and eng.state.turn <= StrategyBot.MAX_TURNS:
			if eng.state.phase != "player":
				break
			bot._maybe_shift_element(eng)
			var actions2: int = 0
			var want_bank2: int = bot._desired_bank_ep_for_hand(eng)
			while eng.state.result == "ongoing" and eng.state.phase == "player" and actions2 < StrategyBot.MAX_ACTIONS_PER_TURN:
				actions2 += 1
				var best2: Dictionary = bot._pick_best_play(eng, want_bank2)
				if best2.is_empty():
					if bot._maybe_shift_element(eng):
						continue
					break
				var res2: Dictionary = eng.play_card(int(best2.get("instance_id", -1)), best2.get("target_info", {}) as Dictionary)
				if not bool(res2.get("ok", false)):
					break
				want_bank2 = bot._desired_bank_ep_for_hand(eng)
			if eng.state.result == "ongoing" and eng.state.phase == "player":
				unused_ep_sum += eng.state.ep
				turns_counted += 1
				eng.end_turn(bot._pick_discards(eng))

	var zerrs: Array[String] = eng.state.check_zone_invariant()
	var had_err: bool = not zerrs.is_empty()
	if had_err:
		total_zone_errors += 1
		push_error("ZONE INVARIANT %s seed=%d: %s" % [enc_id, seed_val, str(zerrs)])

	var won: bool = (eng.state.result == "victory")
	if record_telemetry:
		var uniq_deck: Dictionary = {}
		for entry: Variant in deck_cards:
			var cid_d: String = str(entry) if typeof(entry) == TYPE_STRING else str((entry as Dictionary).get("card_id", ""))
			if cid_d != "" and not uniq_deck.has(cid_d):
				uniq_deck[cid_d] = true
				if card_telemetry.has(cid_d):
					var rec_d: Dictionary = card_telemetry[cid_d] as Dictionary
					rec_d["decks_included"] = int(rec_d["decks_included"]) + 1
					if won:
						rec_d["wins_when_in_deck"] = int(rec_d["wins_when_in_deck"]) + 1

	return {
		"won": won,
		"turns": eng.state.turn,
		"hp_pct": float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0,
		"unused_ep": float(unused_ep_sum) / float(maxi(1, turns_counted)),
		"ult_plays": eng.state.stats_overcap_plays,
		"tshocks": eng.state.stats_thermal_shocks,
		"corrodes": eng.state.stats_corrode_melts,
		"err": had_err,
	}


func _sum_enemy_hp_sh(st: BattleState) -> int:
	var s: int = 0
	for e: Dictionary in st.enemies:
		if bool(e.get("alive", false)):
			s += maxi(0, int(e.get("hp", 0))) + maxi(0, int(e.get("shield", 0)))
	return s


func _run_all_15_chapters(scale_f: float, report: Dictionary) -> void:
	var n_smart: int = _scaled_trials(50, scale_f, 8)
	var n_gen: int = _scaled_trials(45, scale_f, 8)
	var n_naive: int = _scaled_trials(45, scale_f, 8)
	var n_wild: int = _scaled_trials(30, scale_f, 6)

	print("\n--- [1] ALL-15-CHAPTER BOSS PROGRESSION SWEEP (Smart=%d / Gen=%d / Naive=%d per Boss) ---" % [n_smart, n_gen, n_naive])
	print("Ch    | Boss Encounter     | EP | SmartWin% | GenWin% | NaiveWin% | AvgT  | WinHP% | UnEP | Ult/B | Counter Elems")
	print("------|--------------------|----|-----------|---------|-----------|-------|--------|------|-------|-------------------------")

	var boss_rows: Array = []
	var wild_rows: Array = []

	for cfg: Dictionary in _chapter_configs():
		var ch_lbl: String = str(cfg["ch"])
		var ch_num: int = int(cfg["num"])
		var ep_val: int = int(cfg["ep"])
		var boss_enc: String = str(cfg["boss_enc"])
		var unlocked: Array[String] = _unlocked_elements_for_chapter(ch_num)
		var col: Dictionary = _build_chapter_collection(ch_num, unlocked)
		var mods: Array[String] = []
		for mv: Variant in (cfg["mods"] as Array):
			mods.append(str(mv))

		var base_opts: Dictionary = (cfg["opts"] as Dictionary).duplicate(true)
		base_opts["weather_pool_override"] = str(cfg["pool"])
		base_opts["start_weather"] = str(cfg["sw"])
		base_opts["ep_max_override"] = ep_val
		base_opts["overcap_enabled"] = true
		base_opts["unlocked_elements"] = unlocked.duplicate()

		var rec_smart: Dictionary = DeckBuilder.build_recommended_loadout(gd, boss_enc, unlocked, col, base_opts)
		var smart_elems: Array[String] = []
		for ev: Variant in (rec_smart.get("elements", []) as Array):
			smart_elems.append(str(ev))
		var smart_cards: Array = rec_smart.get("cards", []) as Array
		var smart_core: String = str(CORE_FOR_ELEMENT.get(smart_elems[0] if not smart_elems.is_empty() else "furnace", "furnace"))

		var opts_smart: Dictionary = base_opts.duplicate(true)
		opts_smart["equipped_elements"] = smart_elems

		var gen_cfg: Dictionary = _build_generalist_loadout(ch_num, unlocked, col, boss_enc)
		var gen_elems: Array[String] = gen_cfg["elements"] as Array[String]
		var gen_cards: Array = gen_cfg["cards"] as Array
		var gen_core: String = str(CORE_FOR_ELEMENT.get(gen_elems[0] if not gen_elems.is_empty() else "furnace", "furnace"))
		var opts_gen: Dictionary = base_opts.duplicate(true)
		opts_gen["equipped_elements"] = gen_elems

		# Smart Counter Bot
		var sw: int = 0
		var st_sum: float = 0.0
		var shp_sum: float = 0.0
		var suep_sum: float = 0.0
		var sult_sum: int = 0
		for i: int in range(n_smart):
			var r: Dictionary = _run_single_battle(boss_enc, smart_core, 100000 + ch_num * 1000 + i * 37, smart_cards, mods, opts_smart, "smart", true)
			if bool(r["won"]):
				sw += 1
				st_sum += float(r["turns"])
				shp_sum += float(r["hp_pct"])
			suep_sum += float(r["unused_ep"])
			sult_sum += int(r["ult_plays"])

		# Generalist Bot
		var gw: int = 0
		for i2: int in range(n_gen):
			var r2: Dictionary = _run_single_battle(boss_enc, gen_core, 200000 + ch_num * 1000 + i2 * 41, gen_cards, mods, opts_gen, "smart", false)
			if bool(r2["won"]):
				gw += 1

		# Naive Bot (using same counter deck so we isolate player skill vs deck power!)
		var nw: int = 0
		for i3: int in range(n_naive):
			var r3: Dictionary = _run_single_battle(boss_enc, smart_core, 300000 + ch_num * 1000 + i3 * 43, smart_cards, mods, opts_smart, "naive", false)
			if bool(r3["won"]):
				nw += 1

		var smart_pct: float = float(sw) * 100.0 / float(n_smart)
		var gen_pct: float = float(gw) * 100.0 / float(n_gen)
		var naive_pct: float = float(nw) * 100.0 / float(n_naive)
		var avg_t: float = st_sum / float(maxi(1, sw)) if sw > 0 else 0.0
		var avg_hp: float = shp_sum / float(maxi(1, sw)) if sw > 0 else 0.0
		var avg_uep: float = suep_sum / float(n_smart)
		var ult_per_b: float = float(sult_sum) / float(n_smart)

		print("%-5s | %-18s | %2d | %8.1f%% | %6.1f%% | %8.1f%% | %5.2f | %5.1f%% | %4.2f | %5.2f | %s" % [
			ch_lbl, boss_enc, ep_val, smart_pct, gen_pct, naive_pct, avg_t, avg_hp, avg_uep, ult_per_b, ",".join(smart_elems)
		])
		boss_rows.append({
			"chapter": ch_lbl, "encounter": boss_enc, "ep": ep_val,
			"smart_win_pct": smart_pct, "gen_win_pct": gen_pct, "naive_win_pct": naive_pct,
			"avg_turns": avg_t, "avg_win_hp_pct": avg_hp, "avg_unused_ep": avg_uep,
			"ult_per_battle": ult_per_b, "elements": smart_elems,
		})

		# Wild / Elite encounter for this chapter
		var wild_enc: String = str(cfg["wild_enc"])
		if wild_enc != "":
			var w_sw: int = 0
			var w_nw: int = 0
			var w_t: float = 0.0
			var w_hp: float = 0.0
			for wi: int in range(n_wild):
				var wr: Dictionary = _run_single_battle(wild_enc, smart_core, 400000 + ch_num * 1000 + wi * 29, smart_cards, mods, opts_smart, "smart", false)
				if bool(wr["won"]):
					w_sw += 1
					w_t += float(wr["turns"])
					w_hp += float(wr["hp_pct"])
				var wrn: Dictionary = _run_single_battle(wild_enc, smart_core, 450000 + ch_num * 1000 + wi * 31, smart_cards, mods, opts_smart, "naive", false)
				if bool(wrn["won"]):
					w_nw += 1
			wild_rows.append({
				"chapter": ch_lbl, "encounter": wild_enc, "ep": ep_val,
				"smart_win_pct": float(w_sw) * 100.0 / float(n_wild),
				"naive_win_pct": float(w_nw) * 100.0 / float(n_wild),
				"avg_turns": w_t / float(maxi(1, w_sw)) if w_sw > 0 else 0.0,
				"avg_win_hp_pct": w_hp / float(maxi(1, w_sw)) if w_sw > 0 else 0.0,
			})

	print("\n--- [1B] WILD / ELITE ENCOUNTERS (Smart=%d / Naive=%d each) ---" % [n_wild, n_wild])
	for wr_d: Dictionary in wild_rows:
		print("  %-5s | %-18s | EP=%2d | Smart=%5.1f%% | Naive=%5.1f%% | AvgT=%4.1f | WinHP=%5.1f%%" % [
			str(wr_d["chapter"]), str(wr_d["encounter"]), int(wr_d["ep"]),
			float(wr_d["smart_win_pct"]), float(wr_d["naive_win_pct"]),
			float(wr_d["avg_turns"]), float(wr_d["avg_win_hp_pct"])
		])

	report["chapters_boss"] = boss_rows
	report["chapters_wild"] = wild_rows


func _run_21_tri_element_matrix(scale_f: float, report: Dictionary) -> void:
	# All C(7,2) = 21 primary element pairs, each paired with a complementary 3rd element
	var n_trials: int = _scaled_trials(50, scale_f, 8)
	var full_col: Dictionary = _build_full_collection()
	var test_bosses: Array[Dictionary] = [
		{ "enc": "n8_boss_n1", "ep": 9, "pool": "toi700_boss_pool", "sw": "wind_band" },
		{ "enc": "k11_boss_k11", "ep": 10, "pool": "kepler442_boss_pool", "sw": "long_dusk" },
		{ "enc": "k12_boss_p12", "ep": 11, "pool": "kepler452_boss_pool", "sw": "ancient_sun" },
		{ "enc": "e13_boss_shepherd", "ep": 12, "pool": "earth_shepherd_pool", "sw": "solar_wind" },
		{ "enc": "h14_boss_keeper", "ep": 12, "pool": "homecoming_boss_pool", "sw": "homecoming" },
	]
	var elem_acc: Dictionary = {}
	for el: String in ALL_ELEMENTS:
		elem_acc[el] = { "n": 0, "wins": 0, "hp": 0.0, "turns": 0.0, "ults": 0 }

	print("\n--- [2] 21 TRI-ELEMENT MATRIX (C(7,2) pairs + 3rd element, %d trials each across 5 late bosses) ---" % n_trials)
	print("Idx | Tri-Element Combo                 | Win%   | AvgT  | WinHP% | Ult/B")
	print("----|-----------------------------------|--------|-------|--------|------")

	var matrix_rows: Array = []
	var pair_idx: int = 0
	for i: int in range(ALL_ELEMENTS.size()):
		for j: int in range(i + 1, ALL_ELEMENTS.size()):
			pair_idx += 1
			var el_a: String = ALL_ELEMENTS[i]
			var el_b: String = ALL_ELEMENTS[j]
			# Deterministically pick a distinct 3rd element so all 7 elements get uniform exposure (9x each)
			var k_idx: int = (i + j + 2) % ALL_ELEMENTS.size()
			while k_idx == i or k_idx == j:
				k_idx = (k_idx + 1) % ALL_ELEMENTS.size()
			var el_c: String = ALL_ELEMENTS[k_idx]
			var triple: Array[String] = [el_a, el_b, el_c]
			var deck: Array[String] = DeckBuilder._assemble_30_card_deck(gd, triple, full_col, [el_a, el_b], "")
			var core_id: String = str(CORE_FOR_ELEMENT.get(el_a, "furnace"))

			var wins: int = 0
			var t_sum: float = 0.0
			var hp_sum: float = 0.0
			var ult_sum: int = 0
			for tr: int in range(n_trials):
				var bcfg: Dictionary = test_bosses[tr % test_bosses.size()]
				var opts: Dictionary = {
					"equipped_elements": triple,
					"unlocked_elements": ALL_ELEMENTS.duplicate(),
					"ep_max_override": int(bcfg["ep"]),
					"overcap_enabled": true,
					"weather_pool_override": str(bcfg["pool"]),
					"start_weather": str(bcfg["sw"]),
					"receiver_disabled": true,
				}
				var r: Dictionary = _run_single_battle(str(bcfg["enc"]), core_id, 500000 + pair_idx * 1000 + tr * 19, deck, ["phase_battery", "resonance_capacitor"], opts, "smart", true)
				if bool(r["won"]):
					wins += 1
					t_sum += float(r["turns"])
					hp_sum += float(r["hp_pct"])
				ult_sum += int(r["ult_plays"])
				for member_el: String in triple:
					var ea: Dictionary = elem_acc[member_el] as Dictionary
					ea["n"] = int(ea["n"]) + 1
					if bool(r["won"]):
						ea["wins"] = int(ea["wins"]) + 1
						ea["hp"] = float(ea["hp"]) + float(r["hp_pct"])
						ea["turns"] = float(ea["turns"]) + float(r["turns"])
					ea["ults"] = int(ea["ults"]) + int(r["ult_plays"])

			var wp: float = float(wins) * 100.0 / float(n_trials)
			var at: float = t_sum / float(maxi(1, wins)) if wins > 0 else 0.0
			var ahp: float = hp_sum / float(maxi(1, wins)) if wins > 0 else 0.0
			var upb: float = float(ult_sum) / float(n_trials)
			var combo_lbl: String = "%s+%s+%s" % [el_a, el_b, el_c]
			print("%2d  | %-33s | %5.1f%% | %5.2f | %5.1f%% | %5.2f" % [pair_idx, combo_lbl, wp, at, ahp, upb])
			matrix_rows.append({
				"idx": pair_idx, "combo": combo_lbl, "elements": triple,
				"win_pct": wp, "avg_turns": at, "avg_win_hp_pct": ahp, "ult_per_battle": upb,
			})

	print("\n--- [2B] ALL-7-ELEMENT REPRESENTATION SUMMARY ---")
	var elem_summary: Dictionary = {}
	for el: String in ALL_ELEMENTS:
		var ea: Dictionary = elem_acc[el] as Dictionary
		var en: int = maxi(1, int(ea["n"]))
		var ew: int = int(ea["wins"])
		var ewp: float = float(ew) * 100.0 / float(en)
		var eat: float = float(ea["turns"]) / float(maxi(1, ew)) if ew > 0 else 0.0
		var ehp: float = float(ea["hp"]) / float(maxi(1, ew)) if ew > 0 else 0.0
		var eult: float = float(int(ea["ults"])) / float(en)
		print("  %-16s | N=%4d | Win=%5.1f%% | AvgT=%5.2f | WinHP=%5.1f%% | Ult/B=%5.2f" % [el, en, ewp, eat, ehp, eult])
		elem_summary[el] = { "n": en, "win_pct": ewp, "avg_turns": eat, "avg_win_hp_pct": ehp, "ult_per_battle": eult }

	report["tri_element_matrix"] = matrix_rows
	report["element_summary"] = elem_summary


func _run_speed_and_flagship_archetypes(scale_f: float, report: Dictionary) -> void:
	var n_trials: int = _scaled_trials(50, scale_f, 10)
	var archetypes: Array[Dictionary] = [
		{
			"name": "Speed-A: Low-Curve Aggro (0-2 EP)",
			"speed": "aggro",
			"elements": ["kinetic", "thermal", "electromagnetic"] as Array[String],
			"core": "catapult",
			"ep_max": 7,
			"enc": "c4_boss_c1",
			"weather_pool": "tauceti_boss_pool",
			"start_weather": "debris_storm",
			"opts_extra": { "collision_bonus_pct": 150 },
			"cards": [
				"pulse", "pulse", "forward_lunge", "forward_lunge", "backdraft", "backdraft",
				"hard_shell", "hard_shell", "phase_blink", "phase_blink", "tactical_dash", "tactical_dash",
				"insulation_tape", "insulation_tape", "charge_primer", "charge_primer",
				"debris_sling", "debris_sling", "rocket_punch", "rocket_punch", "momentum_rush", "momentum_rush",
				"kinetic_gather_hook", "kinetic_gather_hook", "kinetic_momentum_drive", "kinetic_momentum_drive",
				"battering_ram", "battering_ram", "mass_driver", "overcap_surge_cell",
			],
		},
		{
			"name": "Speed-B1: Midrange Kinetic+Grav",
			"speed": "midrange",
			"elements": ["kinetic", "gravity", "pressure"] as Array[String],
			"core": "catapult",
			"ep_max": 9,
			"enc": "n8_boss_n1",
			"weather_pool": "toi700_boss_pool",
			"start_weather": "wind_band",
			"opts_extra": {},
			"cards": [
				"pulse", "pulse", "hard_shell", "hard_shell", "phase_blink", "phase_blink", "tactical_dash", "tactical_dash",
				"capacitor_array_v2", "overcap_surge_cell", "insulation_tape", "insulation_tape",
				"kinetic_gather_hook", "kinetic_gather_hook", "kinetic_scatter_blast", "kinetic_pinball_barrage", "battering_ram", "battering_ram", "rocket_punch", "kinetic_momentum_drive",
				"micro_well", "deep_well", "gravity_mass_barrier", "gravity_mass_crush", "gravity_crush", "singularity_crush",
				"pressure_pneumatic_wave", "pressure_vacuum_strip", "ult_kinetic_orbital_drop", "ult_gravity_event_horizon",
			],
		},
		{
			"name": "Speed-B2: Thermal+Press DualTemp",
			"speed": "midrange",
			"elements": ["thermal", "pressure", "kinetic"] as Array[String],
			"core": "furnace",
			"ep_max": 11,
			"enc": "e13_boss_fann",
			"weather_pool": "earth_fann_pool",
			"start_weather": "receiver_veil",
			"opts_extra": { "receiver_disabled": false },
			"cards": [
				"hard_shell", "hard_shell", "phase_blink", "phase_blink", "tactical_dash", "tactical_dash", "coolant_shield", "insulation_tape",
				"capacitor_array_v2", "overcap_surge_cell", "orbital_supply_drop",
				"warm_core", "warm_core", "igniter_fuse", "igniter_fuse", "ember_storm", "ember_storm", "deflagration",
				"thermal_cryo_lance", "thermal_cryo_lance", "thermal_cryo_field", "thermal_shock_breaker", "thermal_shock_breaker", "thermal_cryo_nova",
				"pressure_oxy_vent", "pressure_oxy_vent", "pressure_vacuum_strip", "pressure_hyper_oxy_blast",
				"kinetic_gather_hook", "ult_thermal_supernova",
			],
		},
		{
			"name": "Speed-C1: EM+Rad Overcap Burst",
			"speed": "heavy_overcap",
			"elements": ["electromagnetic", "radiation", "gravity"] as Array[String],
			"core": "phase_prism",
			"ep_max": 11,
			"enc": "k12_boss_p12",
			"weather_pool": "kepler452_boss_pool",
			"start_weather": "ancient_sun",
			"opts_extra": {},
			"cards": [
				"hard_shell", "hard_shell", "phase_blink", "phase_blink", "tactical_dash", "tactical_dash", "insulation_tape", "capacitor_array_v2", "overcap_surge_cell",
				"static_needle", "em_arc_conductor", "em_arc_conductor", "em_rail_capacitor", "em_emp_paralyzer",
				"em_overclock_discharge", "em_overclock_discharge", "em_storm_lance", "em_superconductor_core",
				"contaminate", "rad_gamma_pulse", "rad_fission_spread", "rad_fission_spread", "rad_reactor_tap", "rad_reactor_tap",
				"rad_neutron_lance", "rad_critical_harvest", "rad_chernobyl_field",
				"gravity_mass_barrier", "ult_em_global_blackout", "ult_radiation_critical_core",
			],
		},
		{
			"name": "Speed-C2: Bio+Grav Overcap Control",
			"speed": "heavy_overcap",
			"elements": ["biochemical", "gravity", "radiation"] as Array[String],
			"core": "singularity",
			"ep_max": 12,
			"enc": "e13_boss_shepherd",
			"weather_pool": "earth_shepherd_pool",
			"start_weather": "receiver_veil",
			"opts_extra": { "receiver_disabled": true },
			"cards": [
				"hard_shell", "hard_shell", "phase_blink", "capacitor_array_v2", "overcap_surge_cell", "orbital_supply_drop", "tactical_evac_matrix",
				"bite", "bite", "bio_acid_spit", "bio_acid_spit", "bio_spore_turret_card", "bio_spore_turret_card",
				"bio_leech_tendril", "bio_acid_deluge", "bio_mycelium_carapace", "bio_enzyme_dissolve", "bio_hive_colony", "bio_predator_maw",
				"micro_well", "deep_well", "gravity_mass_barrier", "gravity_mass_barrier", "gravity_mass_crush", "gravity_crush",
				"rad_reactor_tap", "rad_critical_harvest", "ult_bio_apex_bloom", "ult_uni_entropy_reversal", "ult_uni_migratory_ark",
			],
		},
	]

	print("\n--- [3] FLAGSHIP ARCHETYPES & 3 DECK-SPEED PHILOSOPHIES (%d Smart + %d Naive each) ---" % [n_trials, n_trials])
	print("Archetype                          | EP | SmartWin% | NaiveWin% | AvgT  | WinHP% | Ult/B")
	print("-----------------------------------|----|-----------|-----------|-------|--------|------")
	var rows: Array = []
	for arc: Dictionary in archetypes:
		var elems: Array[String] = arc["elements"] as Array[String]
		var cards: Array = arc["cards"] as Array
		var sw: int = 0
		var nw: int = 0
		var st_sum: float = 0.0
		var shp_sum: float = 0.0
		var sult_sum: int = 0
		for i: int in range(n_trials):
			var opts: Dictionary = (arc["opts_extra"] as Dictionary).duplicate(true)
			opts["equipped_elements"] = elems
			opts["unlocked_elements"] = ALL_ELEMENTS.duplicate()
			opts["ep_max_override"] = int(arc["ep_max"])
			opts["overcap_enabled"] = true
			opts["weather_pool_override"] = str(arc["weather_pool"])
			opts["start_weather"] = str(arc["start_weather"])
			var rs: Dictionary = _run_single_battle(str(arc["enc"]), str(arc["core"]), 600000 + i * 41, cards, ["entropy_expander", "resonance_capacitor"], opts, "smart", true)
			if bool(rs["won"]):
				sw += 1
				st_sum += float(rs["turns"])
				shp_sum += float(rs["hp_pct"])
			sult_sum += int(rs["ult_plays"])
			var rn: Dictionary = _run_single_battle(str(arc["enc"]), str(arc["core"]), 650000 + i * 43, cards, ["entropy_expander", "resonance_capacitor"], opts, "naive", false)
			if bool(rn["won"]):
				nw += 1
		var spct: float = float(sw) * 100.0 / float(n_trials)
		var npct: float = float(nw) * 100.0 / float(n_trials)
		var at: float = st_sum / float(maxi(1, sw)) if sw > 0 else 0.0
		var ahp: float = shp_sum / float(maxi(1, sw)) if sw > 0 else 0.0
		var upb: float = float(sult_sum) / float(n_trials)
		print("%-34s | %2d | %8.1f%% | %8.1f%% | %5.2f | %5.1f%% | %5.2f" % [str(arc["name"]), int(arc["ep_max"]), spct, npct, at, ahp, upb])
		rows.append({
			"name": str(arc["name"]), "speed": str(arc["speed"]), "ep": int(arc["ep_max"]),
			"smart_win_pct": spct, "naive_win_pct": npct, "avg_turns": at, "avg_win_hp_pct": ahp, "ult_per_battle": upb,
		})
	report["archetypes"] = rows


func _run_192_card_stratified_audit(scale_f: float, report: Dictionary) -> void:
	# Ensure every single collectible card (all 191!) is included in >= 25 battles (scaled)
	var min_decks_target: int = _scaled_trials(28, scale_f, 6)
	var full_col: Dictionary = _build_full_collection()
	var rng: BattleRng = BattleRng.new()
	rng.init_seed(20261229)

	var audit_encs: Array[Dictionary] = [
		{ "enc": "c4_boss_c1", "ep": 7, "pool": "tauceti_boss_pool", "sw": "debris_storm" },
		{ "enc": "e6_boss_e1", "ep": 8, "pool": "trappist_boss_pool", "sw": "magnet_storm" },
		{ "enc": "n8_boss_n1", "ep": 9, "pool": "toi700_boss_pool", "sw": "wind_band" },
		{ "enc": "k11_boss_k11", "ep": 10, "pool": "kepler442_boss_pool", "sw": "long_dusk" },
		{ "enc": "k12_boss_p12", "ep": 11, "pool": "kepler452_boss_pool", "sw": "ancient_sun" },
		{ "enc": "e13_boss_shepherd", "ep": 12, "pool": "earth_shepherd_pool", "sw": "solar_wind" },
	]

	var extra_battles: int = 0
	var max_extra: int = _scaled_trials(850, scale_f, 120)
	while extra_battles < max_extra:
		# Find cards with lowest decks_included
		var needy: Array[String] = []
		for cid: String in gd.card_order:
			var cdef: Dictionary = gd.get_card(cid)
			if bool(cdef.get("uncollectible", false)):
				continue
			var rec: Dictionary = card_telemetry[cid] as Dictionary
			if int(rec["decks_included"]) < min_decks_target:
				needy.append(cid)
		if needy.is_empty():
			break
		needy.sort_custom(func(a: String, b: String) -> bool:
			return int((card_telemetry[a] as Dictionary)["decks_included"]) < int((card_telemetry[b] as Dictionary)["decks_included"])
		)
		var focus_cid: String = needy[0]
		var focus_def: Dictionary = gd.get_card(focus_cid)
		var focus_el: String = str(focus_def.get("element", ""))
		var triple: Array[String] = []
		if focus_el != "" and ALL_ELEMENTS.has(focus_el):
			triple.append(focus_el)
		while triple.size() < 3:
			var pick_el: String = ALL_ELEMENTS[rng.randi_range(0, ALL_ELEMENTS.size() - 1)]
			if not triple.has(pick_el):
				triple.append(pick_el)

		# Pack up to 10 needy compatible cards + fill rest with legal synergistic cards
		var deck: Array[String] = []
		var used: Dictionary = {}
		for cand_cid: String in needy:
			if deck.size() >= 18:
				break
			var cd: Dictionary = gd.get_card(cand_cid)
			var sc: String = str(cd.get("scope", ""))
			var el: String = str(cd.get("element", ""))
			if sc == "element" and not triple.has(el):
				continue
			var lim: int = DeckBuilder.copy_limit_for_card(cd)
			var take: int = mini(lim, mini(2, 18 - deck.size()))
			for _k: int in range(take):
				deck.append(cand_cid)
				used[cand_cid] = int(used.get(cand_cid, 0)) + 1

		# Fill remainder to 30 with solid base cards
		var filler: Array[String] = DeckBuilder._assemble_30_card_deck(gd, triple, full_col, triple, "")
		for fcid: String in filler:
			if deck.size() >= 30:
				break
			var flim: int = DeckBuilder.copy_limit_for_card(gd.get_card(fcid))
			if int(used.get(fcid, 0)) < flim:
				deck.append(fcid)
				used[fcid] = int(used.get(fcid, 0)) + 1

		var enc_pick: Dictionary = audit_encs[extra_battles % audit_encs.size()]
		var ep_pick: int = int(enc_pick["ep"])
		if int(roundf(float(focus_def.get("cost", 1)))) >= 11:
			ep_pick = 12
		var opts: Dictionary = {
			"equipped_elements": triple,
			"unlocked_elements": ALL_ELEMENTS.duplicate(),
			"ep_max_override": ep_pick,
			"overcap_enabled": true,
			"weather_pool_override": str(enc_pick["pool"]),
			"start_weather": str(enc_pick["sw"]),
			"receiver_disabled": true,
		}
		var core_id: String = str(CORE_FOR_ELEMENT.get(triple[0], "furnace"))
		_run_single_battle(str(enc_pick["enc"]), core_id, 800000 + extra_battles * 23, deck, ["phase_battery", "resonance_capacitor"], opts, "smart", true)
		extra_battles += 1

	print("\n--- [4] 192-CARD STRATIFIED COVERAGE AUDIT (extra_battles=%d) ---" % extra_battles)


func _summarize_card_telemetry(report: Dictionary) -> void:
	var covered: int = 0
	var dead_cards: Array = []
	var op_cards: Array = []
	var ult_cards: Array = []
	var all_cards_out: Array = []

	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		var rec: Dictionary = card_telemetry[cid] as Dictionary
		var decks_n: int = int(rec["decks_included"])
		var aff_n: int = int(rec["affordable_turns"])
		var play_n: int = int(rec["played_count"])
		var ep_s: int = int(rec["total_ep_spent"])
		if decks_n > 0:
			covered += 1
		var play_rate: float = float(play_n) * 100.0 / float(maxi(1, aff_n)) if aff_n > 0 else 0.0
		var win_rate: float = float(int(rec["wins_when_in_deck"])) * 100.0 / float(maxi(1, decks_n)) if decks_n > 0 else 0.0
		var val_per_ep: float = float(rec["total_impact"]) / float(maxi(1, ep_s)) if ep_s > 0 else 0.0
		var oc_plays: int = int(rec["overcap_plays"])
		var oc_turn: float = float(int(rec["overcap_turn_sum"])) / float(maxi(1, oc_plays)) if oc_plays > 0 else 0.0

		var row: Dictionary = {
			"card_id": cid, "name": str(rec["name"]), "scope": str(rec["scope"]),
			"element": str(rec["element"]), "cost": int(rec["cost"]), "rarity": str(rec["rarity"]),
			"decks": decks_n, "drawn_turns": int(rec["drawn_turns"]), "aff_turns": aff_n,
			"played": play_n, "play_rate_pct": play_rate, "win_rate_pct": win_rate,
			"impact_per_ep": val_per_ep, "overcap_plays": oc_plays, "overcap_avg_turn": oc_turn,
		}
		all_cards_out.append(row)
		if int(rec["cost"]) >= 11:
			ult_cards.append(row)
		if aff_n >= 15 and play_rate < 12.0:
			dead_cards.append(row)
		if play_n >= 15 and (val_per_ep > 1100.0 or (decks_n >= 20 and win_rate > 92.0 and val_per_ep > 750.0)):
			op_cards.append(row)

	dead_cards.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["play_rate_pct"]) < float(b["play_rate_pct"]))
	op_cards.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["impact_per_ep"]) > float(b["impact_per_ep"]))

	print("Collectible Cards Covered: %d / 191 | Low Play-Rate (<12%%): %d | High Impact Outliers: %d" % [covered, dead_cards.size(), op_cards.size()])
	if not dead_cards.is_empty():
		print("\n  [Low Play-Rate / Potential Dead Cards (<12% when affordable)]:")
		for dc: Dictionary in dead_cards.slice(0, 25):
			print("    %-32s cost=%2d elem=%-14s decks=%3d aff=%4d play=%3d rate=%5.1f%% imp/EP=%5.0f win=%5.1f%%" % [
				str(dc["card_id"]), int(dc["cost"]), str(dc["element"]), int(dc["decks"]),
				int(dc["aff_turns"]), int(dc["played"]), float(dc["play_rate_pct"]), float(dc["impact_per_ep"]), float(dc["win_rate_pct"])
			])
	if not op_cards.is_empty():
		print("\n  [High Impact / Potential OP Outliers]:")
		for oc: Dictionary in op_cards.slice(0, 20):
			print("    %-32s cost=%2d elem=%-14s decks=%3d play=%4d rate=%5.1f%% imp/EP=%5.0f win=%5.1f%%" % [
				str(oc["card_id"]), int(oc["cost"]), str(oc["element"]), int(oc["decks"]),
				int(oc["played"]), float(oc["play_rate_pct"]), float(oc["impact_per_ep"]), float(oc["win_rate_pct"])
			])
	print("\n  [9 Mythic Overcap Ultimates (11-14 EP) Telemetry]:")
	for uc: Dictionary in ult_cards:
		print("    %-34s cost=%2d decks=%3d aff=%3d plays=%3d avg_turn=%4.1f imp/EP=%5.0f win=%5.1f%%" % [
			str(uc["card_id"]), int(uc["cost"]), int(uc["decks"]), int(uc["aff_turns"]),
			int(uc["overcap_plays"]), float(uc["overcap_avg_turn"]), float(uc["impact_per_ep"]), float(uc["win_rate_pct"])
		])

	report["card_coverage"] = {
		"covered": covered,
		"total_collectible": 191,
		"dead_cards": dead_cards,
		"op_cards": op_cards,
		"ult_cards": ult_cards,
		"all_cards": all_cards_out,
	}
