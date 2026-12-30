extends SceneTree
## Headless balance simulator.
##   godot --headless --path . --script res://src/sim/sim_runner.gd                  -> 28 cells x 50 = 1400 battles
##   godot --headless --path . --script res://src/sim/sim_runner.gd -- --trials=100  -> exactly 100 battles,
##     dealt round-robin over the same 28 cells (16 Zone-1 starter cells + 12 built-deck boss cells).
##   Optional difficulty multipliers (default 100/100, never alters default data):
##     --hp-mult=135 --dmg-mult=125
##   Optional prologue 6-battle verification (B01..B04, O01..O02):
##     --prologue [--trials=20]

const RUNS_PER_BUCKET: int = 50
const CORES: Array[String] = ["furnace", "catapult", "singularity", "phase_prism"]
const Z1_ENCS: Array[String] = ["z1_riot_pair", "z1_alley_ambush", "z1_steam_elite", "z1_boss_sweeper"]
const BUILT_ENCS: Array[String] = ["z2_boss_smelter", "z2_boss_phase_hunter", "z3_boss_arbiter"]


func _initialize() -> void:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	if not bool(loaded.get("ok", false)):
		push_error("DataLoader failed: %s" % str(loaded.get("errors", [])))
		quit(1)
		return
	var gd: GameData = loaded["data"] as GameData
	var bot: StrategyBot = StrategyBot.new()

	if _has_flag("--prologue"):
		_run_prologue_battles(gd, bot)
		quit(0)
		return
	if _has_flag("--ch03"):
		_run_ch03_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch04"):
		_run_ch04_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch05"):
		_run_ch05_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch06"):
		_run_ch06_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch07"):
		_run_ch07_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch08"):
		_run_ch08_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch09"):
		_run_ch09_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch10"):
		_run_ch10_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch11"):
		_run_ch11_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch12"):
		_run_ch12_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch13"):
		_run_ch13_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--ch14"):
		_run_ch14_sims(gd, bot)
		quit(0)
		return
	if _has_flag("--v2-archetypes"):
		_run_v2_archetype_sims(gd, bot)
		quit(0)
		return

	var cells: Array[Dictionary] = []
	for core_id: String in CORES:
		for enc_id: String in Z1_ENCS:
			cells.append({ "bucket": "A", "core": core_id, "enc": enc_id, "deck": [], "mods": [] as Array[String], "seed_base": 10000 })
	for core_id: String in CORES:
		var cfg: Dictionary = _build_archetype(gd, core_id)
		for enc_id: String in BUILT_ENCS:
			cells.append({ "bucket": "B", "core": core_id, "enc": enc_id, "deck": cfg["deck"] as Array, "mods": cfg["modules"] as Array[String], "seed_base": 50000 })

	var trials: int = _parse_int_arg("--trials=", 0)
	var hp_mult: int = _parse_int_arg("--hp-mult=", 100)
	var dmg_mult: int = _parse_int_arg("--dmg-mult=", 100)
	var battle_opts: Dictionary = {}
	if hp_mult != 100 or dmg_mult != 100:
		battle_opts = {
			"enemy_hp_mult_pct": hp_mult,
			"boss_hp_mult_pct": hp_mult,
			"enemy_dmg_mult_pct": dmg_mult,
		}
	if trials <= 0:
		trials = cells.size() * RUNS_PER_BUCKET
	var diff_tag: String = "标准模式 (100% HP / 100% DMG)" if battle_opts.is_empty() else ("高压模式 (%d%% HP / %d%% DMG)" % [hp_mult, dmg_mult])
	print("=== 逆熵-候鸟 Headless Balance Simulator [%s] (total battles = %d over %d cells) ===" % [diff_tag, trials, cells.size()])

	var per_cell: Array[Dictionary] = []
	for _c: int in range(cells.size()):
		per_cell.append(_new_acc())
	var crashes: int = 0
	for i: int in range(trials):
		var ci: int = i % cells.size()
		var cell: Dictionary = cells[ci]
		var rep: int = int(float(i - ci) / float(cells.size()))
		var core_id: String = str(cell["core"])
		var enc_id: String = str(cell["enc"])
		var seed_val: int = int(cell["seed_base"]) + rep * 97 + core_id.hash() % 1000 + enc_id.hash() % 1000
		var eng: BattleEngine = BattleEngine.create_battle(gd, enc_id, core_id, seed_val, cell["deck"] as Array, cell["mods"] as Array[String], battle_opts)
		if eng == null:
			crashes += 1
			continue
		bot.play_battle(eng)
		var zone_errs: Array[String] = eng.state.check_zone_invariant()
		if not zone_errs.is_empty():
			crashes += 1
			push_error("ZONE INVARIANT %s/%s seed %d: %s" % [core_id, enc_id, seed_val, str(zone_errs)])
		_accumulate(per_cell[ci], eng.state)

	print("\nCore         | Encounter            | N  | Win%   | AvgHP% | AvgEP | AvgTurns | Pursuit/r | Pursuit% | OD/r | Col/r | React/r | RedHit/Dodge")
	print("-------------|----------------------|----|--------|--------|-------|----------|-----------|----------|------|-------|---------|-------------")
	for ci: int in range(cells.size()):
		var acc: Dictionary = per_cell[ci]
		if int(acc["n"]) == 0:
			continue
		_print_row("%-12s | %-20s" % [str(cells[ci]["core"]), str(cells[ci]["enc"])], acc)

	print("\n[Aggregates]")
	var total: Dictionary = _new_acc()
	var by_bucket: Dictionary = {}
	var by_core: Dictionary = {}
	var by_zone: Dictionary = {}
	for ci: int in range(cells.size()):
		var acc: Dictionary = per_cell[ci]
		var zone_key: String = "Zone %d" % int(roundf(float(gd.get_encounter(str(cells[ci]["enc"])).get("zone", 1))))
		_merge(total, acc)
		_merge(_bucket_acc(by_bucket, "Bucket %s" % str(cells[ci]["bucket"])), acc)
		_merge(_bucket_acc(by_core, str(cells[ci]["core"])), acc)
		_merge(_bucket_acc(by_zone, zone_key), acc)
	for k: Variant in by_bucket.keys():
		_print_row("%-35s" % str(k), by_bucket[k] as Dictionary)
	for k: Variant in by_zone.keys():
		_print_row("%-35s" % str(k), by_zone[k] as Dictionary)
	for k: Variant in by_core.keys():
		_print_row("%-35s" % str(k), by_core[k] as Dictionary)
	_print_row("%-35s" % "ALL", total)
	print("\nTotals: battles=%d wins=%d crashes/invariant_errors=%d pursuits=%d enemy_actions=%d" % [
		int(total["n"]), int(total["wins"]), crashes, int(total["pursuits"]), int(total["enemy_actions"]),
	])
	print("Simulation complete.")
	quit(0)


func _has_flag(flag: String) -> bool:
	for a: String in OS.get_cmdline_user_args():
		if a == flag:
			return true
	return false


func _parse_int_arg(prefix: String, default_val: int) -> int:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return int(a.get_slice("=", 1))
	return default_val


func _run_ch03_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "backdraft", "mutations": [] },
		{ "card_id": "gravity_lash", "mutations": [] }, { "card_id": "arc_stun", "mutations": [] },
		{ "card_id": "pressure_bullet", "mutations": [] }, { "card_id": "gale_wall", "mutations": [] },
		{ "card_id": "vacuum_cavity", "mutations": [] }, { "card_id": "sonic_cannon", "mutations": [] },
	]
	var rad_deck: Array = [
		{ "card_id": "contaminate", "mutations": [] }, { "card_id": "contaminate", "mutations": [] },
		{ "card_id": "ray", "mutations": [] }, { "card_id": "irradiate", "mutations": [] },
		{ "card_id": "half_life", "mutations": [] }, { "card_id": "rad_shield", "mutations": [] },
		{ "card_id": "rad_shield", "mutations": [] }, { "card_id": "isotope", "mutations": [] },
		{ "card_id": "decay_field", "mutations": [] }, { "card_id": "penetrating_beam", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
	]
	var configs: Array[Dictionary] = [
		{ "label": "P3-01 Guards (base)", "enc": "p3_day_guards", "pool": "proxima_pool", "sw": "eternal_day", "deck": base_4elem },
		{ "label": "P3-O1 Stalker (base)", "enc": "p3_stalker", "pool": "proxima_pool", "sw": "eternal_night", "deck": base_4elem },
		{ "label": "P3-BOSS B-1 (base4)", "enc": "p3_boss_b1", "pool": "proxima_boss_pool", "sw": "eternal_day", "deck": base_4elem },
		{ "label": "P3-BOSS B-1 (rad8)", "enc": "p3_boss_b1", "pool": "proxima_boss_pool", "sw": "eternal_day", "deck": rad_deck },
	]
	print("=== CH03 比邻星 b 双牌组无头平衡模拟 (trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"day_night_zones": true,
				"day_side": "right",
				"unlocked_elements": ["pressure", "radiation"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(gd, str(cfg["enc"]), "furnace", 39930 + i * 31, cfg["deck"] as Array, ["entropy_expander"], opts)
			if eng == null:
				errs += 1
				continue
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-22s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH03 sim total_errs=%d" % total_errs)


func _run_ch04_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "battering_ram", "mutations": [] }, { "card_id": "point_blank", "mutations": [] },
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "gravity_lash", "mutations": [] },
		{ "card_id": "arc_stun", "mutations": [] }, { "card_id": "pressure_bullet", "mutations": [] },
		{ "card_id": "contaminate", "mutations": [] }, { "card_id": "rad_shield", "mutations": [] },
	]
	var kinetic_ch04: Array = [
		{ "card_id": "debris_sling", "mutations": [] }, { "card_id": "debris_sling", "mutations": [] },
		{ "card_id": "impact_plate", "mutations": [] }, { "card_id": "impact_plate", "mutations": [] },
		{ "card_id": "mass_driver", "mutations": [] }, { "card_id": "mass_driver", "mutations": [] },
		{ "card_id": "battering_ram", "mutations": [] }, { "card_id": "rocket_punch", "mutations": [] },
		{ "card_id": "point_blank", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "arc_stun", "mutations": [] },
	]
	var configs: Array[Dictionary] = [
		{ "label": "C4-01 Sweepers (base)", "enc": "c4_sweepers", "pool": "tauceti_pool", "sw": "debris_storm", "deck": base_4elem },
		{ "label": "C4-O1 Reclaimer (base)", "enc": "c4_reclaimer", "pool": "tauceti_pool", "sw": "gale", "deck": base_4elem },
		{ "label": "C4-BOSS C-1 (base4)", "enc": "c4_boss_c1", "pool": "tauceti_boss_pool", "sw": "debris_storm", "deck": base_4elem },
		{ "label": "C4-BOSS C-1 (ch04)", "enc": "c4_boss_c1", "pool": "tauceti_boss_pool", "sw": "debris_storm", "deck": kinetic_ch04 },
	]
	print("=== CH04 Tau Ceti e 双牌组无头平衡模拟 (EP=5, 碰撞x150%%, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"collision_bonus_pct": 150,
				"unlocked_elements": ["pressure", "radiation"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"catapult",
				40040 + i * 31,
				cfg["deck"] as Array,
				["entropy_expander", "phase_battery"],
				opts
			)
			if eng == null:
				errs += 1
				continue
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-24s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH04 sim total_errs=%d" % total_errs)


func _run_ch05_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "ember_spark", "mutations": [] }, { "card_id": "ember_storm", "mutations": [] },
		{ "card_id": "flare_burst", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "point_blank", "mutations": [] }, { "card_id": "backdraft", "mutations": [] },
		{ "card_id": "micro_well", "mutations": [] }, { "card_id": "arc_stun", "mutations": [] },
	]
	var thermal_ch05: Array = [
		{ "card_id": "heat_sink", "mutations": [] }, { "card_id": "heat_sink", "mutations": [] },
		{ "card_id": "solar_mirror", "mutations": [] }, { "card_id": "solar_mirror", "mutations": [] },
		{ "card_id": "hot_edge", "mutations": [] }, { "card_id": "hot_edge", "mutations": [] },
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "compressed_oxygen", "mutations": [] },
		{ "card_id": "backdraft", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "phase_blink", "mutations": [] },
	]
	var configs: Array[Dictionary] = [
		{ "label": "T5-01 Patrols (base)", "enc": "t5_patrols", "pool": "teegarden_pool", "sw": "hot_edge", "deck": base_4elem, "mods": ["entropy_expander", "phase_battery"] },
		{ "label": "T5-O1 Recycler (base)", "enc": "t5_recycler", "pool": "teegarden_pool", "sw": "heatwave", "deck": base_4elem, "mods": ["entropy_expander", "phase_battery"] },
		{ "label": "T5-BOSS T-1 (base4)", "enc": "t5_boss_t1", "pool": "teegarden_boss_pool", "sw": "hot_edge", "deck": base_4elem, "mods": ["entropy_expander", "phase_battery"] },
		{ "label": "T5-BOSS T-1 (ch05)", "enc": "t5_boss_t1", "pool": "teegarden_boss_pool", "sw": "hot_edge", "deck": thermal_ch05, "mods": ["entropy_expander", "phase_battery", "solar_furnace"] },
	]
	print("=== CH05 蒂加登星 b 双牌组无头平衡模拟 (EP=5, 灼缘热浪/地热裂隙, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40050 + i * 31,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-24s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH05 sim total_errs=%d" % total_errs)


func _run_ch06_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "static_needle", "mutations": [] }, { "card_id": "static_needle", "mutations": [] },
		{ "card_id": "arc_lance", "mutations": [] }, { "card_id": "magnet_shield", "mutations": [] },
		{ "card_id": "emp_cannon", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "micro_well", "mutations": [] }, { "card_id": "phase_blink", "mutations": [] },
	]
	var em_ch06: Array = [
		{ "card_id": "charge_primer", "mutations": [] }, { "card_id": "charge_primer", "mutations": [] },
		{ "card_id": "ion_storm", "mutations": [] }, { "card_id": "ion_storm", "mutations": [] },
		{ "card_id": "surge_coil", "mutations": [] }, { "card_id": "surge_coil", "mutations": [] },
		{ "card_id": "entropy_capacitor", "mutations": [] }, { "card_id": "arc_lance", "mutations": [] },
		{ "card_id": "static_needle", "mutations": [] }, { "card_id": "magnet_shield", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
	]
	var configs: Array[Dictionary] = [
		{ "label": "E6-01 MagGuards (base)", "enc": "e6_mag_guards", "pool": "trappist_pool", "sw": "magnet_storm", "deck": base_4elem, "mods": ["entropy_expander", "phase_battery"] },
		{ "label": "E6-O1 Reclaimer (base)", "enc": "e6_reclaimer", "pool": "trappist_pool", "sw": "thin_air", "deck": base_4elem, "mods": ["entropy_expander", "phase_battery"] },
		{ "label": "E6-BOSS E-1 (base4)", "enc": "e6_boss_e1", "pool": "trappist_boss_pool", "sw": "magnet_storm", "deck": base_4elem, "mods": ["entropy_expander", "phase_battery"] },
		{ "label": "E6-BOSS E-1 (ch06)", "enc": "e6_boss_e1", "pool": "trappist_boss_pool", "sw": "magnet_storm", "deck": em_ch06, "mods": ["entropy_expander", "phase_battery"] },
	]
	print("=== CH06 TRAPPIST-1e 双牌组无头平衡模拟 (EP=5, 磁暴/稀薄大气, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40060 + i * 31,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-24s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH06 sim total_errs=%d" % total_errs)


func _run_ch07_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "static_needle", "mutations": [] }, { "card_id": "static_needle", "mutations": [] },
		{ "card_id": "arc_lance", "mutations": [] }, { "card_id": "magnet_shield", "mutations": [] },
		{ "card_id": "emp_cannon", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "micro_well", "mutations": [] }, { "card_id": "phase_blink", "mutations": [] },
	]
	var grav_ch07: Array = [
		{ "card_id": "ballast_drop", "mutations": [] }, { "card_id": "ballast_drop", "mutations": [] },
		{ "card_id": "deep_well", "mutations": [] }, { "card_id": "deep_well", "mutations": [] },
		{ "card_id": "heavy_press", "mutations": [] }, { "card_id": "heavy_press", "mutations": [] },
		{ "card_id": "singularity_crush", "mutations": [] }, { "card_id": "micro_well", "mutations": [] },
		{ "card_id": "gravity_lash", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "magnet_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
	]
	var mods_ep6: Array[String] = ["phase_battery", "resonance_capacitor"]
	var mods_ep6_hg: Array[String] = ["phase_battery", "resonance_capacitor", "high_g_reflex"]
	var configs: Array[Dictionary] = [
		{ "label": "L7-01 Haulers (base)", "enc": "l7_ore_haulers", "pool": "lhs1140_pool", "sw": "high_gravity", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "L7-O1 MineGuard (base)", "enc": "l7_mine_guard", "pool": "lhs1140_pool", "sw": "high_gravity", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "L7-BOSS L-1 (base4)", "enc": "l7_boss_l1", "pool": "lhs1140_boss_pool", "sw": "high_gravity", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "L7-BOSS L-1 (ch07)", "enc": "l7_boss_l1", "pool": "lhs1140_boss_pool", "sw": "high_gravity", "deck": grav_ch07, "mods": mods_ep6_hg },
	]
	print("=== CH07 LHS 1140 b 双牌组无头平衡模拟 (EP=6, 高重压境, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40070 + i * 31,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max != 6:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-24s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH07 sim total_errs=%d" % total_errs)


func _run_ch08_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "rocket_punch", "mutations": [] }, { "card_id": "rocket_punch", "mutations": [] },
		{ "card_id": "momentum_rush", "mutations": [] }, { "card_id": "debris_sling", "mutations": [] },
		{ "card_id": "magnet_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "phase_blink", "mutations": [] }, { "card_id": "static_needle", "mutations": [] },
	]
	var kinetic_ch08: Array = [
		{ "card_id": "aurora_dash", "mutations": [] }, { "card_id": "aurora_dash", "mutations": [] },
		{ "card_id": "gale_combo", "mutations": [] }, { "card_id": "gale_combo", "mutations": [] },
		{ "card_id": "wind_shear", "mutations": [] }, { "card_id": "wind_shear", "mutations": [] },
		{ "card_id": "debris_sling", "mutations": [] }, { "card_id": "impact_plate", "mutations": [] },
		{ "card_id": "momentum_rush", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "magnet_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
	]
	var mods_ep6: Array[String] = ["phase_battery", "resonance_capacitor"]
	var configs: Array[Dictionary] = [
		{ "label": "N8-01 NightGuards (base)", "enc": "n8_night_guards", "pool": "toi700_pool", "sw": "wind_band", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "N8-O1 Reclaimer (base)", "enc": "n8_reclaimer", "pool": "toi700_pool", "sw": "eternal_frost", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "N8-BOSS N-1 (base4)", "enc": "n8_boss_n1", "pool": "toi700_boss_pool", "sw": "wind_band", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "N8-BOSS N-1 (ch08)", "enc": "n8_boss_n1", "pool": "toi700_boss_pool", "sw": "wind_band", "deck": kinetic_ch08, "mods": mods_ep6 },
	]
	print("=== CH08 TOI-700 d 双牌组无头平衡模拟 (EP=6, 极夜风带, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40080 + i * 31,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max != 6:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-24s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH08 sim total_errs=%d" % total_errs)


func _run_ch09_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "arc_lance", "mutations": [] }, { "card_id": "arc_lance", "mutations": [] },
		{ "card_id": "charge_primer", "mutations": [] }, { "card_id": "ion_storm", "mutations": [] },
		{ "card_id": "magnet_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "phase_blink", "mutations": [] }, { "card_id": "static_needle", "mutations": [] },
	]
	var bio_ch09: Array = [
		{ "card_id": "bite", "mutations": [] }, { "card_id": "bite", "mutations": [] },
		{ "card_id": "corrode", "mutations": [] }, { "card_id": "corrode", "mutations": [] },
		{ "card_id": "blight", "mutations": [] }, { "card_id": "spore_burst", "mutations": [] },
		{ "card_id": "spore_cloud", "mutations": [] }, { "card_id": "regrow", "mutations": [] },
		{ "card_id": "parasite", "mutations": [] }, { "card_id": "parasite", "mutations": [] },
		{ "card_id": "bio_armor", "mutations": [] }, { "card_id": "bio_armor", "mutations": [] },
	]
	var mods_ep6: Array[String] = ["phase_battery", "resonance_capacitor"]
	var mods_bio: Array[String] = ["phase_battery", "resonance_capacitor", "bio_loop"]
	var configs: Array[Dictionary] = [
		{ "label": "D9-01 Divers (base)", "enc": "d9_divers", "pool": "k218b_pool", "sw": "deep_sea", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "D9-O1 Biomass (base)", "enc": "d9_biomass", "pool": "k218b_pool", "sw": "deep_sea", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "D9-BOSS D-1 (base4)", "enc": "d9_boss_d1", "pool": "k218b_boss_pool", "sw": "deep_sea", "deck": base_4elem, "mods": mods_ep6 },
		{ "label": "D9-BOSS D-1 (bio)", "enc": "d9_boss_d1", "pool": "k218b_boss_pool", "sw": "deep_sea", "deck": bio_ch09, "mods": mods_bio },
	]
	print("=== CH09 K2-18b 双牌组无头平衡模拟 (EP=6, 深蓝洋面/no_ground, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"no_ground": true,
				"unlocked_elements": ["pressure", "radiation", "biochemical"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40090 + i * 31,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max != 6:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-24s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH09 sim total_errs=%d" % total_errs)


func _run_ch10_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "micro_well", "mutations": [] }, { "card_id": "gravity_pull", "mutations": [] },
		{ "card_id": "heavy_press", "mutations": [] }, { "card_id": "counterweight_drop", "mutations": [] },
		{ "card_id": "ember_spark", "mutations": [] }, { "card_id": "phase_blink", "mutations": [] },
	]
	var thermal_ch10: Array = [
		{ "card_id": "warm_core", "mutations": [] }, { "card_id": "warm_core", "mutations": [] },
		{ "card_id": "steam_burst", "mutations": [] }, { "card_id": "steam_burst", "mutations": [] },
		{ "card_id": "frostburn", "mutations": [] }, { "card_id": "frostburn", "mutations": [] },
		{ "card_id": "hot_edge", "mutations": [] }, { "card_id": "heat_sink", "mutations": [] },
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "ember_spark", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
	]
	var mods_ep7: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor"]
	var mods_thermal: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "solar_furnace"]
	var configs: Array[Dictionary] = [
		{ "label": "K10-01 Guards (base)", "enc": "k10_coast_guards", "pool": "kepler186_pool", "sw": "cold_shore", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K10-O1 Reclaimer (base)", "enc": "k10_reclaimer", "pool": "kepler186_pool", "sw": "cold_shore", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K10-BOSS Furnace (base4)", "enc": "k10_boss_furnace", "pool": "kepler186_boss_pool", "sw": "cold_shore", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K10-BOSS Furnace (thermal)", "enc": "k10_boss_furnace", "pool": "kepler186_boss_pool", "sw": "cold_shore", "deck": thermal_ch10, "mods": mods_thermal },
	]
	print("=== CH10 Kepler-186f 双牌组无头平衡模拟 (EP=7, 寒岸极寒/暖核, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation", "biochemical"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40100 + i * 31,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max != 7:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-26s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH10 sim total_errs=%d" % total_errs)


func _run_ch11_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "micro_well", "mutations": [] }, { "card_id": "gravity_pull", "mutations": [] },
		{ "card_id": "heavy_press", "mutations": [] }, { "card_id": "counterweight_drop", "mutations": [] },
		{ "card_id": "ember_spark", "mutations": [] }, { "card_id": "phase_blink", "mutations": [] },
	]
	var gravity_ch11: Array = [
		{ "card_id": "tidal_lash", "mutations": [] }, { "card_id": "tidal_lash", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] }, { "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "long_gate", "mutations": [] }, { "card_id": "long_gate", "mutations": [] },
		{ "card_id": "deep_well", "mutations": [] }, { "card_id": "heavy_press", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "bio_armor", "mutations": [] },
	]
	var mods_ep7: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor"]
	var mods_grav: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "grav_death_boom"]
	var configs: Array[Dictionary] = [
		{ "label": "K11-01 Guards (base)", "enc": "k11_long_guards", "pool": "kepler442_pool", "sw": "long_dusk", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K11-O1 Reclaimer (base)", "enc": "k11_reclaimer", "pool": "kepler442_pool", "sw": "long_dusk", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K11-BOSS K-11 (base4)", "enc": "k11_boss_k11", "pool": "kepler442_boss_pool", "sw": "long_dusk", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K11-BOSS K-11 (gravity)", "enc": "k11_boss_k11", "pool": "kepler442_boss_pool", "sw": "long_dusk", "deck": gravity_ch11, "mods": mods_grav },
	]
	print("=== CH11 Kepler-442b 双牌组无头平衡模拟 (EP=7, 长庚潮汐/长门重力, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation", "biochemical"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40110 + i * 37,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max != 7:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-26s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH11 sim total_errs=%d" % total_errs)


func _run_ch12_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "pulse", "mutations": [] }, { "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "micro_well", "mutations": [] }, { "card_id": "gravity_pull", "mutations": [] },
		{ "card_id": "heavy_press", "mutations": [] }, { "card_id": "counterweight_drop", "mutations": [] },
		{ "card_id": "ember_spark", "mutations": [] }, { "card_id": "phase_blink", "mutations": [] },
	]
	var gravity_ch12: Array = [
		{ "card_id": "quiet_star", "mutations": [] }, { "card_id": "phase_anchor", "mutations": [] },
		{ "card_id": "ancient_sun", "mutations": [] }, { "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] }, { "card_id": "long_gate", "mutations": [] },
		{ "card_id": "tidal_lash", "mutations": [] }, { "card_id": "deep_well", "mutations": [] },
		{ "card_id": "penetrating_beam", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "bio_armor", "mutations": [] },
	]
	var mods_ep7: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor"]
	var mods_ch12: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_anchor_kit", "grav_death_boom"]
	var configs: Array[Dictionary] = [
		{ "label": "K12-01 Guards (base)", "enc": "k12_guards", "pool": "kepler452_pool", "sw": "ancient_sun", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K12-O1 Reclaimer (base)", "enc": "k12_reclaimer", "pool": "kepler452_pool", "sw": "ancient_sun", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K12-BOSS P-12 (base4)", "enc": "k12_boss_p12", "pool": "kepler452_boss_pool", "sw": "ancient_sun", "deck": base_4elem, "mods": mods_ep7 },
		{ "label": "K12-BOSS P-12 (ch12)", "enc": "k12_boss_p12", "pool": "kepler452_boss_pool", "sw": "ancient_sun", "deck": gravity_ch12, "mods": mods_ch12 },
	]
	print("=== CH12 Kepler-452b 双牌组无头平衡模拟 (EP=7, 古日/相位锚重力, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation", "biochemical"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40120 + i * 37,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max != 7:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-26s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH12 sim total_errs=%d" % total_errs)


func _run_ch13_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "ember_storm", "mutations": [] },
		{ "card_id": "deflagration", "mutations": [] }, { "card_id": "deflagration", "mutations": [] },
		{ "card_id": "backdraft", "mutations": [] }, { "card_id": "solar_beacon", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] }, { "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "phase_anchor", "mutations": [] },
	]
	var ch13_full_deck: Array = [
		{ "card_id": "inverse_entropy", "mutations": [] }, { "card_id": "inverse_entropy", "mutations": [] },
		{ "card_id": "sunrise", "mutations": [] }, { "card_id": "quiet_star", "mutations": [] },
		{ "card_id": "phase_anchor", "mutations": [] }, { "card_id": "ancient_sun", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] }, { "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "long_gate", "mutations": [] }, { "card_id": "tidal_lash", "mutations": [] },
		{ "card_id": "deep_well", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] },
	]
	var mods_ep8: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"]
	var mods_ch13: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit", "entropy_expander"]
	var configs: Array[Dictionary] = [
		{ "label": "E13-01 Guards (base)", "enc": "e13_guards", "pool": "earth_final_pool", "sw": "receiver_veil", "deck": base_4elem, "mods": mods_ep8, "rx_off": false },
		{ "label": "E13-O1 Reclaimer (base)", "enc": "e13_reclaimer", "pool": "earth_final_pool", "sw": "receiver_veil", "deck": base_4elem, "mods": mods_ep8, "rx_off": false },
		{ "label": "E13-BOSS Fann (no-IE)", "enc": "e13_boss_fann", "pool": "earth_fann_pool", "sw": "receiver_veil", "deck": base_4elem, "mods": mods_ep8, "rx_off": false },
		{ "label": "E13-BOSS Fann (ch13)", "enc": "e13_boss_fann", "pool": "earth_fann_pool", "sw": "receiver_veil", "deck": ch13_full_deck, "mods": mods_ch13, "rx_off": false },
		{ "label": "E13-BOSS Shep (base4)", "enc": "e13_boss_shepherd", "pool": "earth_shepherd_pool", "sw": "receiver_veil", "deck": base_4elem, "mods": mods_ep8, "rx_off": true },
		{ "label": "E13-BOSS Shep (ch13)", "enc": "e13_boss_shepherd", "pool": "earth_shepherd_pool", "sw": "receiver_veil", "deck": ch13_full_deck, "mods": mods_ch13, "rx_off": true },
	]
	print("=== CH13 地球重返《逆潮》双牌组双 Boss 无头平衡模拟 (EP=8/9, 零软锁双轨打断+七元素轮换, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation", "biochemical"],
				"receiver_disabled": bool(cfg["rx_off"]),
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40130 + i * 37,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max < 8:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-26s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH13 sim total_errs=%d" % total_errs)


func _run_ch14_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var base_4elem: Array = [
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "ember_storm", "mutations": [] },
		{ "card_id": "deflagration", "mutations": [] }, { "card_id": "deflagration", "mutations": [] },
		{ "card_id": "backdraft", "mutations": [] }, { "card_id": "solar_beacon", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] }, { "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "coolant_shield", "mutations": [] }, { "card_id": "coolant_shield", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] }, { "card_id": "phase_anchor", "mutations": [] },
	]
	var ch14_finale_deck: Array = [
		{ "card_id": "all_hands", "mutations": [] }, { "card_id": "homecoming", "mutations": [] },
		{ "card_id": "nest", "mutations": [] }, { "card_id": "sunrise", "mutations": [] },
		{ "card_id": "inverse_entropy", "mutations": [] }, { "card_id": "inverse_entropy", "mutations": [] },
		{ "card_id": "ancient_sun", "mutations": [] }, { "card_id": "ancient_sun", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] }, { "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "ember_storm", "mutations": [] }, { "card_id": "deflagration", "mutations": [] },
	]
	var mods_ep8: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"]
	var mods_ch14: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "phase_anchor_kit", "entropy_expander"]
	var configs: Array[Dictionary] = [
		{ "label": "H14-BOSS Keeper (base4)", "enc": "h14_boss_keeper", "pool": "homecoming_boss_pool", "sw": "homecoming", "deck": base_4elem, "mods": mods_ep8 },
		{ "label": "H14-BOSS Keeper (ch14)", "enc": "h14_boss_keeper", "pool": "homecoming_boss_pool", "sw": "homecoming", "deck": ch14_finale_deck, "mods": mods_ch14 },
	]
	print("=== CH14 第 13 颗「归巢」《候鸟》终章试炼无头平衡模拟 (EP=8/9, 静区全系×125%%/0切态/相变×2, trials=%d per bucket) ===" % trials)
	var total_errs: int = 0
	for cfg: Dictionary in configs:
		var wins: int = 0
		var hp_sum: float = 0.0
		var turns_sum: float = 0.0
		var errs: int = 0
		var mod_arr: Array[String] = []
		for m_raw: Variant in (cfg["mods"] as Array):
			mod_arr.append(str(m_raw))
		for i: int in range(trials):
			var opts: Dictionary = {
				"weather_pool_override": str(cfg["pool"]),
				"start_weather": str(cfg["sw"]),
				"unlocked_elements": ["pressure", "radiation", "biochemical"],
			}
			var eng: BattleEngine = BattleEngine.create_battle(
				gd,
				str(cfg["enc"]),
				"furnace",
				40140 + i * 37,
				cfg["deck"] as Array,
				mod_arr,
				opts
			)
			if eng == null:
				errs += 1
				continue
			if eng.state.ep_max < 8:
				errs += 1
			bot.play_battle(eng)
			if not eng.state.check_zone_invariant().is_empty():
				errs += 1
			if eng.state.result == "victory":
				wins += 1
			hp_sum += float(eng.state.player_hp) / maxf(1.0, float(eng.state.player_max_hp)) * 100.0
			turns_sum += float(eng.state.turn)
		total_errs += errs
		print("%-26s | N=%2d | Win=%5.1f%% | AvgHP=%5.1f%% | AvgT=%4.1f | Errs=%d" % [
			str(cfg["label"]), trials, float(wins) * 100.0 / float(trials), hp_sum / float(trials), turns_sum / float(trials), errs
		])
	print("CH14 sim total_errs=%d" % total_errs)


func _run_prologue_battles(gd: GameData, bot: StrategyBot) -> void:
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	if not bool(pd_res.get("ok", false)):
		push_error("PrologueData failed: %s" % str(pd_res.get("errors", [])))
		return
	var p_data: PrologueData = pd_res["data"] as PrologueData
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var multi_trials: int = maxi(1, _parse_int_arg("--trials=", 20))
	var battle_ids: Array[String] = ["B01", "B02", "O01", "B03", "O02", "B04"]
	print("=== 逆熵-候鸟 序章《断光》6 场战斗无头验证 (固定种子 + %d 场变种子) ===" % multi_trials)
	print("Battle | Name                 | Goal          | FixedSeed | FixedRes | FixedT | FixedHP% | MultiWin% | AvgT  | AvgHP% | Errs")
	print("-------|----------------------|---------------|-----------|----------|--------|----------|-----------|-------|--------|-----")
	var total_errs: int = 0
	for bid: String in battle_ids:
		var ps: PrologueStateManager = PrologueStateManager.new()
		ps.set_prologue_data(p_data)
		ps.new_game(398001)
		# Advance realistic prologue progression deck/modules before each encounter
		if bid in ["B02", "O01", "B03", "O02", "B04"]:
			ps.record_battle_result("B01", "victory")
		if bid in ["O01", "B03", "O02", "B04"]:
			ps.record_battle_result("B02", "victory")
		if bid in ["B03", "O02", "B04"]:
			ps.claim_p5_upgrade()
		if bid == "B04":
			ps.record_battle_result("B03", "victory")
			ps.claim_b04_pre_supply()
		var bdef: Dictionary = p_data.get_battle(bid)
		var req: Dictionary = bridge.build_battle_request(bid, ps, p_data)
		var fixed_seed: int = int(req.get("seed", 39801))
		var fixed_eng: BattleEngine = bridge.create_headless_engine(bid, ps, p_data, gd)
		var b_errs: int = 0
		if fixed_eng == null:
			b_errs += 1
			total_errs += 1
			ps.free()
			continue
		bot.play_battle(fixed_eng)
		if not fixed_eng.state.check_zone_invariant().is_empty():
			b_errs += 1
		var fixed_res: String = fixed_eng.state.result
		var fixed_t: int = fixed_eng.state.turn
		var fixed_hp_pct: float = (float(fixed_eng.state.player_hp) / float(maxi(1, fixed_eng.state.player_max_hp))) * 100.0
		var goal_str: String = "生存%dT" % fixed_eng.state.goal_turns if fixed_eng.state.goal_type == "survive_turns" else "歼灭全敌"

		var wins: int = 0
		var sum_t: float = 0.0
		var sum_hp: float = 0.0
		var deck_arr: Array = req.get("deck_overrides", []) as Array
		var mod_arr: Array[String] = []
		for mv: Variant in (req.get("module_ids", []) as Array):
			mod_arr.append(str(mv))
		var bopts: Dictionary = req.get("battle_opts", {}) as Dictionary
		for rep: int in range(multi_trials):
			var eng2: BattleEngine = BattleEngine.create_battle(
				gd,
				str(req.get("encounter_id", "")),
				str(req.get("core_id", "furnace")),
				fixed_seed + rep * 97,
				deck_arr,
				mod_arr,
				bopts
			)
			if eng2 == null:
				b_errs += 1
				continue
			bot.play_battle(eng2)
			if not eng2.state.check_zone_invariant().is_empty():
				b_errs += 1
			if eng2.state.result == "victory":
				wins += 1
				sum_t += float(eng2.state.turn)
				sum_hp += (float(eng2.state.player_hp) / float(maxi(1, eng2.state.player_max_hp))) * 100.0
		total_errs += b_errs
		var wf: float = float(maxi(1, wins))
		print("%-6s | %-20s | %-13s | %9d | %-8s | %6d | %7.1f%% | %8.1f%% | %5.2f | %5.1f%% | %4d" % [
			bid, str(bdef.get("name", bid)).left(18), goal_str, fixed_seed,
			fixed_res, fixed_t, fixed_hp_pct,
			float(wins) / float(multi_trials) * 100.0,
			sum_t / wf if wins > 0 else 0.0,
			sum_hp / wf if wins > 0 else 0.0,
			b_errs,
		])
		ps.free()
	bridge.free()
	print("Prologue 6-battle verification complete. total_errors=%d" % total_errs)


func _new_acc() -> Dictionary:
	return {
		"n": 0, "wins": 0, "hp_pct": 0.0, "ep": 0.0, "turns": 0.0,
		"od": 0.0, "col": 0.0, "react": 0.0, "rh": 0.0, "rd": 0.0,
		"pursuits": 0, "enemy_actions": 0,
	}


func _bucket_acc(map: Dictionary, key: String) -> Dictionary:
	if not map.has(key):
		map[key] = _new_acc()
	return map[key] as Dictionary


func _accumulate(acc: Dictionary, st: BattleState) -> void:
	acc["n"] = int(acc["n"]) + 1
	if st.result == "victory":
		acc["wins"] = int(acc["wins"]) + 1
		acc["hp_pct"] = float(acc["hp_pct"]) + (float(st.player_hp) / float(st.player_max_hp)) * 100.0
		acc["ep"] = float(acc["ep"]) + float(st.ep)
		acc["turns"] = float(acc["turns"]) + float(st.turn)
	acc["od"] = float(acc["od"]) + float(st.stats_overdrives)
	acc["col"] = float(acc["col"]) + float(st.stats_collisions)
	acc["react"] = float(acc["react"]) + float(st.stats_reactions)
	acc["rh"] = float(acc["rh"]) + float(st.stats_red_box_hit)
	acc["rd"] = float(acc["rd"]) + float(st.stats_red_box_dodged)
	acc["pursuits"] = int(acc["pursuits"]) + st.stats_pursuits
	acc["enemy_actions"] = int(acc["enemy_actions"]) + st.stats_enemy_actions


func _merge(dst: Dictionary, src: Dictionary) -> void:
	for k: Variant in src.keys():
		if typeof(src[k]) == TYPE_INT:
			dst[k] = int(dst[k]) + int(src[k])
		else:
			dst[k] = float(dst[k]) + float(src[k])


func _print_row(label: String, acc: Dictionary) -> void:
	var n: int = int(acc["n"])
	if n <= 0:
		return
	var wins: int = int(acc["wins"])
	var nf: float = float(n)
	var wf: float = float(maxi(1, wins))
	var acts: int = int(acc["enemy_actions"])
	var pursuit_pct: float = (float(int(acc["pursuits"])) / float(acts)) * 100.0 if acts > 0 else 0.0
	print("%s | %2d | %5.1f%% | %5.1f%% | %5.2f | %8.2f | %9.2f | %7.1f%% | %4.2f | %5.2f | %7.2f | %4.1f / %4.1f" % [
		label, n, float(wins) / nf * 100.0,
		float(acc["hp_pct"]) / wf if wins > 0 else 0.0,
		float(acc["ep"]) / wf if wins > 0 else 0.0,
		float(acc["turns"]) / wf if wins > 0 else 0.0,
		float(int(acc["pursuits"])) / nf, pursuit_pct,
		float(acc["od"]) / nf, float(acc["col"]) / nf, float(acc["react"]) / nf,
		float(acc["rh"]) / nf, float(acc["rd"]) / nf,
	])


func _build_archetype(gd: GameData, core_id: String) -> Dictionary:
	var core: Dictionary = gd.get_starter_core(core_id)
	var deck: Array = []
	for cid_var: Variant in (core.get("starter_deck", []) as Array):
		var cid: String = str(cid_var)
		var muts: Array[String] = []
		if cid == "pulse" and deck.is_empty():
			muts.append("echo")
		elif cid == "backdraft" and deck.size() == 2:
			muts.append("vent_discard")
		deck.append({ "card_id": cid, "mutations": muts })

	var mods: Array[String] = []
	if core_id == "furnace":
		deck.append({ "card_id": "deflagration", "mutations": [] })
		deck.append({ "card_id": "solar_beacon", "mutations": [] })
		deck.append({ "card_id": "ember_furnace_card", "mutations": [] })
		deck.append({ "card_id": "field_patch", "mutations": [] })
		mods = ["oxy_amplifier", "white_hot"]
	elif core_id == "catapult":
		deck.append({ "card_id": "battering_ram", "mutations": [] })
		deck.append({ "card_id": "gale_generator", "mutations": [] })
		deck.append({ "card_id": "sentry_drone_card", "mutations": [] })
		deck.append({ "card_id": "field_patch", "mutations": [] })
		mods = ["collision_refund", "overram_weaken"]
	elif core_id == "singularity":
		deck.append({ "card_id": "singularity_crush", "mutations": [] })
		deck.append({ "card_id": "gravity_anchor", "mutations": [] })
		deck.append({ "card_id": "gravity_beacon_card", "mutations": [] })
		deck.append({ "card_id": "field_patch", "mutations": [] })
		mods = ["opening_wells", "grav_light_core"]
	else:
		deck.append({ "card_id": "focus", "mutations": ["phase_zero"] })
		deck.append({ "card_id": "collapse_form", "mutations": [] })
		deck.append({ "card_id": "vent_cannon", "mutations": [] })
		deck.append({ "card_id": "field_patch", "mutations": [] })
		mods = ["phase_capacitor", "entropy_expander"]

	return { "deck": deck, "modules": mods }


## v2.0 5-Archetype x 30-Card x 3-Element Balance Benchmark (Smart Bot vs Naive Random Bot)
func _run_v2_archetype_sims(gd: GameData, bot: StrategyBot) -> void:
	var trials: int = maxi(4, _parse_int_arg("--trials=", 12))
	var archetypes: Array[Dictionary] = [
		{
			"name": "1.Aggro Low-Curve",
			"elements": ["kinetic", "thermal", "electromagnetic"] as Array[String],
			"core": "catapult",
			"ep_max": 7,
			"enc": "c4_boss_c1",
			"weather_pool": "tauceti_boss_pool",
			"start_weather": "debris_storm",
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
			"name": "2.Kinetic+Grav Collision",
			"elements": ["kinetic", "gravity", "pressure"] as Array[String],
			"core": "catapult",
			"ep_max": 9,
			"enc": "n8_boss_n1",
			"weather_pool": "toi700_boss_pool",
			"start_weather": "wind_band",
			"cards": [
				"pulse", "pulse", "hard_shell", "hard_shell", "phase_blink", "phase_blink", "tactical_dash", "tactical_dash",
				"capacitor_array_v2", "overcap_surge_cell", "insulation_tape", "insulation_tape",
				"kinetic_gather_hook", "kinetic_gather_hook", "kinetic_scatter_blast", "kinetic_pinball_barrage", "battering_ram", "battering_ram", "rocket_punch", "kinetic_momentum_drive",
				"micro_well", "deep_well", "gravity_mass_barrier", "gravity_mass_crush", "gravity_crush", "singularity_crush",
				"pressure_pneumatic_wave", "pressure_vacuum_strip", "ult_kinetic_orbital_drop", "ult_gravity_event_horizon",
			],
		},
		{
			"name": "3.Thermal+Press DualTemp",
			"elements": ["thermal", "pressure", "kinetic"] as Array[String],
			"core": "furnace",
			"ep_max": 11,
			"enc": "e13_boss_fann",
			"weather_pool": "earth_fann_pool",
			"start_weather": "receiver_veil",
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
			"name": "4.EM+Rad Overclock",
			"elements": ["electromagnetic", "radiation", "gravity"] as Array[String],
			"core": "phase_prism",
			"ep_max": 11,
			"enc": "k12_boss_p12",
			"weather_pool": "kepler452_boss_pool",
			"start_weather": "ancient_sun",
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
			"name": "5.Bio+Grav Overcap",
			"elements": ["biochemical", "gravity", "radiation"] as Array[String],
			"core": "singularity",
			"ep_max": 12,
			"enc": "e13_boss_shepherd",
			"weather_pool": "earth_shepherd_pool",
			"start_weather": "solar_wind",
			"cards": [
				"hard_shell", "hard_shell", "phase_blink", "capacitor_array_v2", "overcap_surge_cell", "orbital_supply_drop", "tactical_evac_matrix",
				"bite", "bite", "bio_acid_spit", "bio_acid_spit", "bio_spore_turret_card", "bio_spore_turret_card",
				"bio_leech_tendril", "bio_acid_deluge", "bio_mycelium_carapace", "bio_enzyme_dissolve", "bio_hive_colony", "bio_predator_maw",
				"micro_well", "deep_well", "gravity_mass_barrier", "gravity_mass_barrier", "gravity_mass_crush", "gravity_crush",
				"rad_reactor_tap", "rad_critical_harvest", "ult_bio_apex_bloom", "ult_uni_entropy_reversal", "ult_uni_migratory_ark",
			],
		},
	]
	print("=== v2.0 5-Archetype x 30-Card x 3-Element Balance Benchmark (trials=%d each) ===" % trials)
	print("Archetype                | Legal | EP | SmartWin% | NaiveWin% | AvgTurns | AvgHP% | UltPlays | TShock | Corrode | Errs")
	print("-------------------------|-------|----|-----------|-----------|----------|--------|----------|--------|---------|-----")
	var total_errs: int = 0
	for arc: Dictionary in archetypes:
		var elems: Array[String] = arc["elements"] as Array[String]
		var cards: Array = arc["cards"] as Array
		var vres: Dictionary = DeckBuilder.validate_deck(gd, cards, elems)
		var is_ok: bool = bool(vres.get("ok", false))
		if not is_ok:
			push_error("Archetype %s invalid: %s" % [str(arc["name"]), str(vres.get("errors", []))])
			total_errs += 1
		var smart_wins: int = 0
		var naive_wins: int = 0
		var sum_t: float = 0.0
		var sum_hp: float = 0.0
		var sum_ult: int = 0
		var sum_ts: int = 0
		var sum_cr: int = 0
		var a_errs: int = 0
		for i: int in range(trials):
			var opts: Dictionary = {
				"equipped_elements": elems,
				"ep_max_override": int(arc["ep_max"]),
				"overcap_enabled": true,
				"weather_pool_override": str(arc["weather_pool"]),
				"start_weather": str(arc["start_weather"]),
				"receiver_disabled": true,
			}
			var eng_s: BattleEngine = BattleEngine.create_battle(gd, str(arc["enc"]), str(arc["core"]), 60000 + i * 41, cards, ["entropy_expander"], opts)
			bot.play_battle(eng_s)
			if not eng_s.state.check_zone_invariant().is_empty():
				a_errs += 1
			if eng_s.state.result == "victory":
				smart_wins += 1
				sum_t += float(eng_s.state.turn)
				sum_hp += float(eng_s.state.player_hp) / maxf(1.0, float(eng_s.state.player_max_hp)) * 100.0
			sum_ult += eng_s.state.stats_overcap_plays
			sum_ts += eng_s.state.stats_thermal_shocks
			sum_cr += eng_s.state.stats_corrode_melts

			var eng_n: BattleEngine = BattleEngine.create_battle(gd, str(arc["enc"]), str(arc["core"]), 60000 + i * 41, cards, ["entropy_expander"], opts)
			bot.play_battle_naive(eng_n, 70000 + i * 29)
			if eng_n.state.result == "victory":
				naive_wins += 1
		total_errs += a_errs
		var wf: float = float(maxi(1, smart_wins))
		print("%-24s | %-5s | %2d | %8.1f%% | %8.1f%% | %8.2f | %5.1f%% | %8d | %6d | %7d | %4d" % [
			str(arc["name"]),
			"OK" if is_ok else "FAIL",
			int(arc["ep_max"]),
			float(smart_wins) * 100.0 / float(trials),
			float(naive_wins) * 100.0 / float(trials),
			sum_t / wf if smart_wins > 0 else 0.0,
			sum_hp / wf if smart_wins > 0 else 0.0,
			sum_ult, sum_ts, sum_cr, a_errs,
		])
	print("v2.0 5-Archetype Benchmark complete. total_errors=%d" % total_errs)
