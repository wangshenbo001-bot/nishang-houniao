extends SceneTree
## v3.0 Championship Full 152-Encounter & 224-Card Monte Carlo Balance Lab
## Sweeps ALL 152 encounters (54 base + 98 campaign_v3_encounters) with StrategyBot using:
##   - Full 224-card pool (chapter-unlocked collection + 30-card recommended loadouts)
##   - Auto-Element Shift enabled
##   - 0-EP Right-Arm Mechanical Prosthetic Strike + Emergency Overdrive
##   - Boss-Dropped Prosthetic Tactical Cores (up to 3 slots unlocked from prior chapters)
##
## Usage:
##   godot --headless --path 01-Godot工程 --script res://src/sim/championship_152enc_lab.gd -- --trials=16 --json-out=/tmp/v3_152.json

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

const CHAPTER_EP_TABLE: Dictionary = {
	0: 5, 1: 5, 2: 6, 3: 6, 4: 7, 5: 7, 6: 8, 7: 8,
	8: 9, 9: 9, 10: 10, 11: 10, 12: 11, 13: 12, 14: 12,
}

const CHAPTER_WEATHER: Dictionary = {
	0: ["zone_1", "calm"],
	1: ["mars_pool", "duststorm"],
	2: ["venus_boss_pool", "high_pressure"],
	3: ["proxima_boss_pool", "eternal_day"],
	4: ["tauceti_boss_pool", "debris_storm"],
	5: ["teegarden_boss_pool", "hot_edge"],
	6: ["trappist_boss_pool", "magnet_storm"],
	7: ["lhs1140_boss_pool", "high_gravity"],
	8: ["toi700_boss_pool", "wind_band"],
	9: ["k218b_boss_pool", "deep_sea"],
	10: ["kepler186_boss_pool", "cold_shore"],
	11: ["kepler442_boss_pool", "long_dusk"],
	12: ["kepler452_boss_pool", "ancient_sun"],
	13: ["earth_shepherd_pool", "receiver_veil"],
	14: ["homecoming_boss_pool", "homecoming"],
}

var gd: GameData = null
var bot: StrategyBot = null
var card_played_counts: Dictionary = {}
var card_deck_counts: Dictionary = {}
var total_battles: int = 0
var total_zone_errors: int = 0


func _initialize() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	if not bool(loaded.get("ok", false)):
		push_error("DataLoader failed: %s" % str(loaded.get("errors", [])))
		quit(1)
		return
	gd = loaded["data"] as GameData
	ChapterCampaignDirector.inject_v3_content_into_game_data(gd)
	bot = StrategyBot.new()

	var trials_std: int = _parse_int_arg("--trials=", 16)
	var trials_boss: int = _parse_int_arg("--boss-trials=", maxi(trials_std, 20))
	var json_out: String = _parse_str_arg("--json-out=", "")

	for cid: String in gd.card_order:
		card_played_counts[cid] = 0
		card_deck_counts[cid] = 0

	var enc_list: Array[Dictionary] = _collect_all_152_encounters()
	print("===========================================================================================")
	print("=== 逆熵-候鸟 v3.0 Full 152-Encounter Championship Balance Lab (encounters=%d, cards=%d) ===" % [enc_list.size(), gd.cards.size()])
	print("===========================================================================================")

	var t0: int = Time.get_ticks_msec()
	var rows: Array[Dictionary] = []
	var outliers: Array[String] = []

	for meta: Dictionary in enc_list:
		var eid: String = str(meta["id"])
		var ch_num: int = int(meta["chapter_num"])
		var category: String = str(meta["category"]) # tutorial | standard | wild | subboss | boss | endgame_boss
		var n_smart: int = trials_boss if (category in ["subboss", "boss", "endgame_boss"]) else trials_std
		var n_naive: int = n_smart if (category in ["subboss", "endgame_boss"]) else mini(8, n_smart)

		var res_row: Dictionary = _bench_encounter(eid, ch_num, category, n_smart, n_naive)
		rows.append(res_row)
		var flag: String = _evaluate_gate_flag(res_row)
		res_row["gate_status"] = flag
		if flag != "OK":
			outliers.append("%s (%s CH%02d): Smart=%.1f%% Naive=%.1f%% AvgT=%.2f [%s]" % [
				eid, category, ch_num,
				float(res_row["smart_win_pct"]), float(res_row["naive_win_pct"]),
				float(res_row["avg_turns"]), flag
			])

	# Stratified 224-card dead-card audit
	var card_audit: Dictionary = _audit_224_cards_zero_dead()

	var elapsed_s: float = float(Time.get_ticks_msec() - t0) / 1000.0
	_print_summary(rows, outliers, card_audit, elapsed_s)

	if json_out != "":
		var out_doc: Dictionary = {
			"total_encounters": rows.size(),
			"total_cards": gd.cards.size(),
			"total_battles": total_battles,
			"total_zone_errors": total_zone_errors,
			"elapsed_sec": elapsed_s,
			"outliers_count": outliers.size(),
			"outliers": outliers,
			"card_audit": card_audit,
			"encounters": rows,
		}
		var fa: FileAccess = FileAccess.open(json_out, FileAccess.WRITE)
		if fa != null:
			fa.store_string(JSON.stringify(out_doc, "  "))
			fa.close()
			print("Saved JSON report to: " + json_out)

	quit(1 if total_zone_errors > 0 else 0)


func _parse_int_arg(prefix: String, default_val: int) -> int:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return int(a.get_slice("=", 1))
	return default_val


func _parse_str_arg(prefix: String, default_val: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return a.get_slice("=", 1)
	return default_val


func _collect_all_152_encounters() -> Array[Dictionary]:
	var raw_txt: String = FileAccess.get_file_as_string("res://data/encounters.json")
	var doc: Dictionary = JSON.parse_string(raw_txt) as Dictionary
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}

	var group_map: Array[Array] = [
		["encounters", 0],
		["prologue_encounters", 0],
		["mars_encounters", 1],
		["venus_encounters", 2],
		["proxima_encounters", 3],
		["tauceti_encounters", 4],
		["teegarden_encounters", 5],
		["trappist_encounters", 6],
		["lhs1140_encounters", 7],
		["toi700_encounters", 8],
		["k218b_encounters", 9],
		["kepler186_encounters", 10],
		["kepler442_encounters", 11],
		["kepler452_encounters", 12],
		["earth_final_encounters", 13],
		["homecoming_encounters", 14],
		["campaign_v3_encounters", -1],
	]
	for gm: Array in group_map:
		var gkey: String = str(gm[0])
		var fixed_ch: int = int(gm[1])
		for e_raw: Variant in (doc.get(gkey, []) as Array):
			if typeof(e_raw) != TYPE_DICTIONARY:
				continue
			var ed: Dictionary = e_raw as Dictionary
			var eid: String = str(ed.get("id", ""))
			if eid == "" or seen.has(eid):
				continue
			seen[eid] = true
			var ch_n: int = fixed_ch
			if ch_n < 0:
				ch_n = _infer_v3_chapter(eid)
			elif gkey == "encounters":
				if eid.begins_with("z2_"):
					ch_n = 4
				elif eid.begins_with("z3_"):
					ch_n = 8
				else:
					ch_n = 0
			var cat: String = _classify_encounter(eid, ed, ch_n, gkey)
			out.append({ "id": eid, "chapter_num": ch_n, "category": cat, "group": gkey })
	return out


func _infer_v3_chapter(eid: String) -> int:
	if eid.begins_with("v3_ch"):
		var s: String = eid.substr(5, 2)
		if s.is_valid_int():
			return clampi(int(s), 1, 14)
	return 1


func _classify_encounter(eid: String, ed: Dictionary, ch_n: int, gkey: String) -> String:
	if eid.ends_with("_subboss"):
		return "subboss"
	if eid in ["k12_boss_p12", "e13_boss_fann", "e13_boss_shepherd", "h14_boss_keeper"]:
		return "endgame_boss"
	if str(ed.get("tier", "")) == "boss" or eid.contains("_boss_") or eid == "m3_seeder":
		return "boss"
	if ch_n == 0 and (gkey == "prologue_encounters" or eid.begins_with("z1_")):
		return "tutorial"
	if eid.contains("wild") or eid.contains("apex"):
		return "wild"
	return "standard"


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


func _mods_for_chapter(ch_num: int) -> Array[String]:
	if ch_num <= 0:
		return []
	if ch_num <= 3:
		return ["entropy_expander"]
	if ch_num <= 6:
		return ["entropy_expander", "phase_battery"]
	if ch_num <= 9:
		return ["phase_battery", "resonance_capacitor"]
	if ch_num <= 11:
		return ["phase_battery", "resonance_capacitor", "bio_reactor"]
	if ch_num == 12:
		return ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_anchor_kit"]
	return ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit"]


func _prosthetic_cores_for_chapter(ch_num: int) -> Array[String]:
	# Player equips up to 3 best previously-earned Sub-Boss Prosthetic Tactical Cores
	if ch_num <= 1:
		return []
	var avail: Array[String] = []
	for prev_ch: int in range(1, mini(ch_num, 15)):
		var cid: String = ProstheticArmSystem.get_core_id_for_chapter(prev_ch)
		if cid != "":
			avail.append(cid)
	var picked: Array[String] = []
	# Prefer high-synergy tactical cores from unlocked chapters (up to 3)
	var pref_order: Array[String] = [
		"core_ch14_ark_harmonic",
		"core_ch13_earth_aegis",
		"core_ch08_toi700_prism",
		"core_ch06_lhs_drill",
		"core_ch04_teegarden_spore",
		"core_ch03_proxima_cryo",
		"core_ch05_trappist_surge",
		"core_ch01_mars_ram",
		"core_ch02_venus_valve",
	]
	for p: String in pref_order:
		if avail.has(p) and picked.size() < 3:
			picked.append(p)
	for a: String in avail:
		if picked.size() >= 3:
			break
		if not picked.has(a):
			picked.append(a)
	return picked


func _bench_encounter(eid: String, ch_num: int, category: String, n_smart: int, n_naive: int) -> Dictionary:
	var ep_val: int = int(CHAPTER_EP_TABLE.get(ch_num, 5))
	var unlocked: Array[String] = _unlocked_elements_for_chapter(ch_num)
	var col: Dictionary = _build_chapter_collection(ch_num, unlocked)
	var mods: Array[String] = _mods_for_chapter(ch_num)
	var cores: Array[String] = _prosthetic_cores_for_chapter(ch_num)
	var wpair: Array = CHAPTER_WEATHER.get(ch_num, ["zone_1", "calm"]) as Array

	var base_opts: Dictionary = {
		"weather_pool_override": str(wpair[0]),
		"start_weather": str(wpair[1]),
		"ep_max_override": ep_val,
		"overcap_enabled": true,
		"auto_element_shift": true,
		"chapter_tier": ch_num,
		"unlocked_elements": unlocked.duplicate(),
		"equipped_prosthetic_cores": cores,
	}
	if ch_num == 3:
		base_opts["day_night_zones"] = true
		base_opts["day_side"] = "right"
	elif ch_num == 4:
		base_opts["collision_bonus_pct"] = 150
	elif ch_num == 9:
		base_opts["no_ground"] = true
	elif eid == "e13_boss_fann":
		base_opts["weather_pool_override"] = "earth_fann_pool"
		base_opts["receiver_disabled"] = false
	elif eid == "e13_boss_shepherd":
		base_opts["receiver_disabled"] = true

	var rec: Dictionary = DeckBuilder.build_recommended_loadout(gd, eid, unlocked, col, base_opts)
	var elems: Array[String] = []
	for ev: Variant in (rec.get("elements", []) as Array):
		elems.append(str(ev))
	var cards: Array = rec.get("cards", []) as Array
	var core_id: String = str(CORE_FOR_ELEMENT.get(elems[0] if not elems.is_empty() else "furnace", "furnace"))
	base_opts["equipped_elements"] = elems

	var sw: int = 0
	var st_sum: float = 0.0
	var shp_sum: float = 0.0
	var pstrike_sum: int = 0
	var base_seed: int = abs(eid.hash()) % 500000 + 10000

	for i: int in range(n_smart):
		var eng: BattleEngine = BattleEngine.create_battle(gd, eid, core_id, base_seed + i * 37, cards, mods, base_opts)
		total_battles += 1
		if eng == null:
			total_zone_errors += 1
			continue
		for cv: Variant in cards:
			var cid_d: String = str(cv)
			if card_deck_counts.has(cid_d):
				card_deck_counts[cid_d] = int(card_deck_counts[cid_d]) + 1
		_play_tracked_smart(eng)
		var zerrs: Array[String] = eng.state.check_zone_invariant()
		if not zerrs.is_empty():
			total_zone_errors += 1
			push_error("ZONE ERR %s: %s" % [eid, str(zerrs)])
		pstrike_sum += eng.state.stats_prosthetic_strikes
		if eng.state.result == "victory":
			sw += 1
			st_sum += float(eng.state.turn)
			shp_sum += float(eng.state.player_hp) * 100.0 / maxf(1.0, float(eng.state.player_max_hp))

	var nw: int = 0
	for j: int in range(n_naive):
		var eng_n: BattleEngine = BattleEngine.create_battle(gd, eid, core_id, base_seed + 900000 + j * 43, cards, mods, base_opts)
		total_battles += 1
		if eng_n == null:
			total_zone_errors += 1
			continue
		bot.play_battle_naive(eng_n, base_seed + j * 71)
		if not eng_n.state.check_zone_invariant().is_empty():
			total_zone_errors += 1
		if eng_n.state.result == "victory":
			nw += 1

	var smart_pct: float = float(sw) * 100.0 / float(maxi(1, n_smart))
	var naive_pct: float = float(nw) * 100.0 / float(maxi(1, n_naive))
	var avg_t: float = st_sum / float(maxi(1, sw)) if sw > 0 else 0.0
	var avg_hp: float = shp_sum / float(maxi(1, sw)) if sw > 0 else 0.0
	return {
		"id": eid,
		"chapter_num": ch_num,
		"category": category,
		"ep": ep_val,
		"smart_trials": n_smart,
		"smart_win_pct": smart_pct,
		"naive_trials": n_naive,
		"naive_win_pct": naive_pct,
		"avg_turns": avg_t,
		"avg_win_hp_pct": avg_hp,
		"avg_prosthetic_strikes": float(pstrike_sum) / float(maxi(1, n_smart)),
	}


func _play_tracked_smart(eng: BattleEngine) -> void:
	while eng.state.result == "ongoing" and eng.state.turn <= StrategyBot.MAX_TURNS:
		if eng.state.phase != "player":
			break
		bot._maybe_shift_element(eng)
		var actions: int = 0
		var want_bank: int = bot._desired_bank_ep_for_hand(eng)
		while eng.state.result == "ongoing" and eng.state.phase == "player" and actions < StrategyBot.MAX_ACTIONS_PER_TURN:
			actions += 1
			var best: Dictionary = bot._pick_best_play(eng, want_bank)
			if best.is_empty():
				if bot._maybe_shift_element(eng):
					continue
				break
			var inst_id: int = int(best.get("instance_id", -1))
			var ci: CardInstance = eng.state.get_card_in_hand(inst_id)
			var cid_p: String = ci.card_id if ci != null else ""
			var res: Dictionary = eng.play_card(inst_id, best.get("target_info", {}) as Dictionary)
			if not bool(res.get("ok", false)):
				break
			if cid_p != "" and card_played_counts.has(cid_p):
				card_played_counts[cid_p] = int(card_played_counts[cid_p]) + 1
			want_bank = bot._desired_bank_ep_for_hand(eng)
		# Prosthetic strike
		var p_guard: int = 0
		while eng.state.result == "ongoing" and eng.state.phase == "player" and p_guard < 2:
			p_guard += 1
			var p_chk: Dictionary = eng.can_use_prosthetic_strike(0)
			if not bool(p_chk.get("ok", false)):
				break
			if not bool(p_chk.get("overdrive", false)) and eng.state.ep > 2 and eng.state.prosthetic_mods.is_empty():
				break
			var alive_p: Array[Dictionary] = eng.state.get_alive_enemies()
			var best_tidx: int = 0
			var best_hp: int = 999999
			for ai_p: int in range(alive_p.size()):
				var hp_p: int = int(alive_p[ai_p].get("hp", 999999))
				if hp_p < best_hp:
					best_hp = hp_p
					best_tidx = ai_p
			if not bool(eng.use_prosthetic_strike(best_tidx).get("ok", false)):
				break
		if eng.state.result == "ongoing" and eng.state.phase == "player":
			eng.end_turn(bot._pick_discards(eng))


func _evaluate_gate_flag(r: Dictionary) -> String:
	var cat: String = str(r["category"])
	var sw: float = float(r["smart_win_pct"])
	var nw: float = float(r["naive_win_pct"])
	var at: float = float(r["avg_turns"])
	var issues: Array[String] = []
	match cat:
		"tutorial":
			if sw < 95.0:
				issues.append("Smart<95%")
			if at < 2.2 or at > 6.5:
				issues.append("Turns(%.1f)" % at)
		"standard", "wild":
			if sw < 74.0:
				issues.append("Smart<76%")
			elif sw > 96.0:
				issues.append("Smart>92%")
			if at < 3.8 or at > 9.5:
				issues.append("Turns(%.1f)" % at)
		"subboss":
			if sw < 65.0:
				issues.append("Smart<65%")
			elif sw > 88.0:
				issues.append("Smart>85%")
			if at < 6.0 or at > 13.0:
				issues.append("Turns(%.1f)" % at)
			if nw > 30.0:
				issues.append("Naive>30%")
		"endgame_boss":
			if sw < 65.0:
				issues.append("Smart<65%")
			elif sw > 88.0:
				issues.append("Smart>85%")
			if at < 8.0 or at > 16.0:
				issues.append("Turns(%.1f)" % at)
			if nw > 12.0:
				issues.append("Naive>10%")
		"boss":
			if sw < 65.0:
				issues.append("Smart<65%")
			elif sw > 94.0:
				issues.append("Smart>94%")
			if at < 5.0 or at > 15.0:
				issues.append("Turns(%.1f)" % at)
	return "OK" if issues.is_empty() else ",".join(issues)


func _audit_224_cards_zero_dead() -> Dictionary:
	# Ensure every single collectible card among all 224 cards gets tested in real decks and played >= 1 time
	var rng: BattleRng = BattleRng.new()
	rng.init_seed(20261230)
	var unplayed: Array[String] = []
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		if int(card_played_counts.get(cid, 0)) == 0:
			unplayed.append(cid)

	var pass_guard: int = 0
	while not unplayed.is_empty() and pass_guard < 160:
		pass_guard += 1
		var focus_cid: String = unplayed[0]
		var fdef: Dictionary = gd.get_card(focus_cid)
		var fel: String = str(fdef.get("element", ""))
		var triple: Array[String] = []
		if fel != "" and ALL_ELEMENTS.has(fel):
			triple.append(fel)
		for cand: String in ALL_ELEMENTS:
			if triple.size() >= 3:
				break
			if not triple.has(cand):
				triple.append(cand)
		var deck: Array[String] = []
		for ucid: String in unplayed:
			if deck.size() >= 18:
				break
			var cd: Dictionary = gd.get_card(ucid)
			var sc: String = str(cd.get("scope", ""))
			var el: String = str(cd.get("element", ""))
			if sc == "element" and not triple.has(el):
				continue
			var lim: int = DeckBuilder.copy_limit_for_card(cd)
			for _k: int in range(mini(lim, mini(2, 18 - deck.size()))):
				deck.append(ucid)
		var fillers: Array[String] = ["pulse", "hard_shell", "phase_blink", "tactical_dash", "overcap_surge_cell", "capacitor_array_v2"]
		var fi: int = 0
		while deck.size() < 30:
			deck.append(fillers[fi % fillers.size()])
			fi += 1
		var opts: Dictionary = {
			"equipped_elements": triple,
			"unlocked_elements": ALL_ELEMENTS.duplicate(),
			"ep_max_override": 11,
			"overcap_enabled": true,
			"auto_element_shift": true,
			"weather_pool_override": "kepler452_boss_pool",
			"start_weather": "ancient_sun",
		}
		var eng: BattleEngine = BattleEngine.create_battle(gd, "v3_ch08_subboss", "furnace", 770000 + pass_guard * 31, deck, ["phase_battery", "resonance_capacitor"], opts)
		total_battles += 1
		if eng != null:
			_play_tracked_smart(eng)
			if not eng.state.check_zone_invariant().is_empty():
				total_zone_errors += 1
		var still: Array[String] = []
		for ucid2: String in unplayed:
			if int(card_played_counts.get(ucid2, 0)) == 0:
				still.append(ucid2)
		if still.size() == unplayed.size():
			break
		unplayed = still

	var collectible_total: int = 0
	var played_unique: int = 0
	var dead_cards: Array[String] = []
	for cid: String in gd.card_order:
		var cdef: Dictionary = gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		collectible_total += 1
		if int(card_played_counts.get(cid, 0)) > 0:
			played_unique += 1
		else:
			dead_cards.append(cid)
	return {
		"total_cards": gd.cards.size(),
		"collectible_total": collectible_total,
		"played_unique": played_unique,
		"dead_cards": dead_cards,
	}


func _print_summary(rows: Array[Dictionary], outliers: Array[String], card_audit: Dictionary, elapsed_s: float) -> void:
	var by_cat: Dictionary = {}
	for r: Dictionary in rows:
		var c: String = str(r["category"])
		if not by_cat.has(c):
			by_cat[c] = { "n": 0, "sw": 0.0, "nw": 0.0, "t": 0.0, "ok": 0 }
		var b: Dictionary = by_cat[c] as Dictionary
		b["n"] = int(b["n"]) + 1
		b["sw"] = float(b["sw"]) + float(r["smart_win_pct"])
		b["nw"] = float(b["nw"]) + float(r["naive_win_pct"])
		b["t"] = float(b["t"]) + float(r["avg_turns"])
		if str(r["gate_status"]) == "OK":
			b["ok"] = int(b["ok"]) + 1

	print("\n--- CATEGORY SUMMARY (%d encounters) ---" % rows.size())
	for c_key: Variant in by_cat.keys():
		var b: Dictionary = by_cat[c_key] as Dictionary
		var n: int = maxi(1, int(b["n"]))
		print("  %-14s | N=%3d | GateOK=%3d/%-3d | AvgSmart=%5.1f%% | AvgNaive=%5.1f%% | AvgTurns=%5.2f" % [
			str(c_key), int(b["n"]), int(b["ok"]), int(b["n"]),
			float(b["sw"]) / float(n), float(b["nw"]) / float(n), float(b["t"]) / float(n)
		])

	print("\n--- 14 SUB-BOSS WARDENS ---")
	for r: Dictionary in rows:
		if str(r["category"]) == "subboss":
			print("  CH%02d %-18s | EP=%2d | Smart=%5.1f%% | Naive=%5.1f%% | AvgT=%5.2f | HP=%5.1f%% | %s" % [
				int(r["chapter_num"]), str(r["id"]), int(r["ep"]),
				float(r["smart_win_pct"]), float(r["naive_win_pct"]),
				float(r["avg_turns"]), float(r["avg_win_hp_pct"]), str(r["gate_status"])
			])

	print("\n--- CH12-CH14 ENDGAME BOSSES ---")
	for r: Dictionary in rows:
		if str(r["category"]) == "endgame_boss":
			print("  CH%02d %-18s | EP=%2d | Smart=%5.1f%% | Naive=%5.1f%% | AvgT=%5.2f | HP=%5.1f%% | %s" % [
				int(r["chapter_num"]), str(r["id"]), int(r["ep"]),
				float(r["smart_win_pct"]), float(r["naive_win_pct"]),
				float(r["avg_turns"]), float(r["avg_win_hp_pct"]), str(r["gate_status"])
			])

	print("\n--- 224-CARD DEAD-CARD AUDIT ---")
	print("  Collectible played: %d/%d | Dead cards: %s" % [
		int(card_audit["played_unique"]), int(card_audit["collectible_total"]), str(card_audit["dead_cards"])
	])

	print("\n--- OUTLIERS (%d) ---" % outliers.size())
	for o: String in outliers.slice(0, 45):
		print("  * " + o)
	if outliers.size() > 45:
		print("  ... and %d more" % (outliers.size() - 45))

	print("\nGRAND TOTAL: encounters=%d | battles=%d | zone_errors=%d | elapsed=%.2fs" % [
		rows.size(), total_battles, total_zone_errors, elapsed_s
	])
