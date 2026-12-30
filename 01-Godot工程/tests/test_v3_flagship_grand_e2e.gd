extends SceneTree
## Master v3.0.0 Flagship Grand Integration E2E Suite (#54/54):
##  1. All 61 merged v3.0 commercial PNGs (25 v3_flagship + 20 v3_expansion + 16 v3_expansion_b2)
##     load as valid Texture2Ds with exact pixel dimensions & canonical aspect metadata.
##  2. All 14/14 Chapter Sub-Boss Wardens (CH01-CH14) resolve to 14 distinct 1024x1024 RGBA sprites
##     in both enemies.json and ArtRegistry; all 18/18 v3 card illustrations bound across 32 v3 cards.
##  3. All 9 mature 6.5-head Seinen actors & roaming monsters (incl. both Toma & Ines) uniquely bound.
##  4. All 10 painted 2x2 VFX flipbooks (1024x1024) slice cleanly to exact 512x512 quadrant Rect2s
##     with compiled HDR additive & shockwave shaders.
##  5. All 78 maps in nav_masks.json (36 mainline + 14 wild + 28 deep-sector incl. Track 1D painted maps)
##     pass 100.0% A* reachability & 0 sky-walking.
##  6. All 1,140 voice entries (895 dialogues + 49 crew quests + 168 deep campaign/events + 28 barks)
##     resolve non-null AudioStreams.
##  7. All 22 --v3-qa-stage GPU/interactive presets initialize cleanly with 0 errors and valid telemetry,
##     including v3_22_interactive_live_probe (V3_INTERACTIVE_PROBE_ALL_PASS == true).
##  8. export_presets.cfg packs all .gdshader, .ttf, .ogg, .wav, .mp3, .json, .png assets at v3.0.0.

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("[FAIL] " + msg)
		printerr("[FAIL] " + msg)


func _read_json(path: String) -> Dictionary:
	var txt: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	return parsed as Dictionary if typeof(parsed) == TYPE_DICTIONARY else {}


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("=== test_v3_flagship_grand_e2e (Suite #54) ===")
	_test_01_all_61_v3_artworks_and_bindings()
	_test_02_10_flipbooks_quadrants_and_shaders()
	_test_03_all_78_maps_astar_reachability()
	_test_04_all_1140_voice_streams()
	await _test_05_all_28_v3_qa_stages()
	_test_06_export_presets_v3_coverage()
	await _test_07_wave4b_9_surgical_regressions()
	await _test_08_wave4d_zero_defect_layout_assertions()
	await _test_09_v301_51_assets_and_full_cast_director()
	await _test_10_post_naming_custom_names_and_villain_exception()
	await _test_11_all_78_maps_zero_npc_silhouettes_and_wave3b_fixes()
	await _test_12_v302_grounded_combat_and_hover_grid()

	ArtRegistry.clear_cache()
	FlipbookVfxPlayer.clear_fallback_cache()
	await process_frame
	await process_frame

	print("=== Summary: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


# ---------------------------------------------------------------------------
# 1. All 61 New Commercial PNGs, 14/14 Wardens, 18/18 Card Art, 9/9 Actors
# ---------------------------------------------------------------------------

func _test_01_all_61_v3_artworks_and_bindings() -> void:
	print("[1/6] Auditing all 61 v3.0 commercial PNGs, 14/14 Sub-Boss Wardens, 18/18 v3 cards & 9/9 mature actors...")
	var expected_assets: Array[Dictionary] = [
		# Group 1D: v3_flagship (25 PNGs)
		{ "p": "res://assets/art/v3_flagship/portraits/hero_417_combat_avatar.png", "w": 896, "h": 896 },
		{ "p": "res://assets/art/v3_flagship/units/hero_417_battle_v3.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_417_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_418_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_chen_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_toma_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_ines_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_miao_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_qi_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/roaming_mech_hunter.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/roaming_xeno_behemoth.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_prosthetic_mecha_cannon.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_kinetic_rail_slash.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_thermal_supernova_blast.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_cryo_frost_shatter.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_gravity_singularity_hole.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_em_thunder_chain.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_pressure_cyclone_burst.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_radiation_gamma_fission.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_bio_abyssal_tendrils.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_overcap_cosmic_cataclysm.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/maps/deep_sector_industrial_ruin_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_flagship/maps/deep_sector_crystalline_abyss_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_flagship/maps/battle_deck_derelict_reactor.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_flagship/maps/battle_deck_void_sanctum.png", "w": 1920, "h": 1080 },
		# Group 2C: v3_expansion (20 PNGs)
		{ "p": "res://assets/art/v3_expansion/units/warden_mars_siege.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_venus_furnace.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_proxima_cryo.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_tau_corsair.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_toi700_crystal_archon.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_earth_aegis.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_ap_rail_sniper.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_overwatch_tripwire.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_prosthetic_overdrive.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_kinetic_breach_charge.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_thermal_plasma_lance.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_gravity_rail_hammer.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_em_arc_execution.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_bio_acid_flechette.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/maps/deep_mars_foundry_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_expansion/maps/deep_venus_condenser_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_expansion/maps/deep_toi700_violet_sanctum_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_expansion/maps/battle_deck_pink_crystal_abyss.png", "w": 1920, "h": 1080 },
		# Group 2E: v3_expansion_b2 (16 PNGs)
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_teegarden_spore.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_trappist_tidal.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_lhs1140_drill.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_ross128_flare.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_k218_leviathan.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_kepler186_crimson.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_kepler442_relic.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_kepler452_chronos.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_cryo_shatter_shot.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_rad_isotope_volley.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_pressure_sonic_lance.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_universal_blade_flurry.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_prosthetic_chain_hook.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_counter_aegis_slam.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_drone_orbital_laser.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_overcap_reactor_surge.png", "w": 1152, "h": 864 },
	]
	_assert(expected_assets.size() == 61, "exact 61 v3.0 commercial PNGs audited (%d)" % expected_assets.size())
	for item: Dictionary in expected_assets:
		var p: String = str(item["p"])
		var ew: int = int(item["w"])
		var eh: int = int(item["h"])
		_assert(ResourceLoader.exists(p), "v3 PNG exists: " + p)
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_assert(tex != null, "v3 PNG loads as Texture2D: " + p)
		if tex != null:
			var sz: Vector2 = tex.get_size()
			_assert(int(sz.x) == ew and int(sz.y) == eh, "v3 PNG exact dimensions %s (%dx%d == %dx%d)" % [p, int(sz.x), int(sz.y), ew, eh])

	# Hero 417 Front-3/4 Combat Avatar & 1024x1024 Battle Unit with 1:1 Aspect Meta
	ArtRegistry.clear_cache()
	var av417: Texture2D = ArtRegistry.get_unit_avatar("player", "417")
	_assert(av417 != null and av417.resource_path == ArtRegistry.HERO_417_COMBAT_AVATAR_V3, "BattleScreen 417 avatar loads hero_417_combat_avatar.png")
	var u417: Texture2D = ArtRegistry.get_unit_texture("player", "417")
	_assert(u417 != null and u417.resource_path == ArtRegistry.HERO_417_BATTLE_V3, "BattleStage 417 unit loads hero_417_battle_v3.png")
	var meta417: Dictionary = ArtRegistry.get_unit_meta("player", "417")
	_assert(absf(float(meta417.get("aspect", 0.0)) - 1.0) < 0.01, "417 unit meta uses 1:1 aspect for 1024x1024 hero_417_battle_v3.png")

	# All 14/14 Sub-Boss Wardens resolve to 14 distinct bespoke sprites in both enemies.json and ArtRegistry
	var warden_ids: Array[String] = [
		"v3_subboss_mars_warden", "v3_subboss_venus_arbiter", "v3_subboss_proxima_warden",
		"v3_subboss_tauceti_warden", "v3_subboss_teegarden_warden", "v3_subboss_trappist_warden",
		"v3_subboss_lhs_warden", "v3_subboss_toi700_warden", "v3_subboss_k218_warden",
		"v3_subboss_k186_warden", "v3_subboss_k442_warden", "v3_subboss_k452_warden",
		"v3_subboss_earth_warden", "v3_subboss_guichao_warden",
	]
	var resolved_warden_paths: Dictionary = {}
	for wid: String in warden_ids:
		var wtex: Texture2D = ArtRegistry.get_unit_texture("enemy", wid)
		_assert(wtex != null, "Sub-Boss Warden loads texture: " + wid)
		if wtex != null:
			resolved_warden_paths[wtex.resource_path] = true
			var wmeta: Dictionary = ArtRegistry.get_unit_meta("enemy", wid)
			_assert(absf(float(wmeta.get("aspect", 0.0)) - 1.0) < 0.01, "Sub-Boss Warden 1:1 aspect meta: " + wid)
	_assert(resolved_warden_paths.size() == 14, "14/14 Chapter Sub-Boss Wardens have 100%% distinct bespoke sprites (%d/14)" % resolved_warden_paths.size())

	var en_doc: Dictionary = _read_json("res://data/enemies.json")
	var json_warden_paths: Dictionary = {}
	for e_raw: Variant in (en_doc.get("campaign_v3_enemies", []) as Array):
		var ed: Dictionary = e_raw as Dictionary
		var eid: String = str(ed.get("id", ""))
		if eid.begins_with("v3_subboss_"):
			var ap: String = str(ed.get("art_path", ""))
			_assert(ap != "" and ResourceLoader.exists(ap), "enemies.json art_path exists for %s -> %s" % [eid, ap])
			json_warden_paths[ap] = true
	_assert(json_warden_paths.size() == 14, "enemies.json binds 14/14 unique Warden sprites (%d/14)" % json_warden_paths.size())

	# All 18/18 v3 card illustrations bound across 32 new v3.0 cards in cards.json & ArtRegistry
	var v3_card_ids: Array[String] = [
		"uni_rapid_burst", "uni_twin_blades", "uni_triple_barrage", "uni_flurry_combo",
		"uni_ricochet_salvo", "uni_momentum_volley", "uni_gatling_sweep", "uni_pierce_shot",
		"uni_rail_snipe", "uni_weakpoint_lock", "uni_shatter_round", "uni_orbital_beam",
		"uni_longrange_laser", "uni_execution_rail", "uni_overwatch_stance", "uni_claymore_mine",
		"uni_counter_parry", "uni_tripwire_snare", "uni_reactive_armor", "uni_killzone_grid",
		"uni_arm_blade_mod", "uni_arm_cleave_mod", "uni_arm_twin_actuator", "uni_arm_siphon_mod",
		"uni_arm_shock_knuckle", "uni_arm_overdrive_core", "uni_gun_drone", "uni_laser_drone",
		"uni_shield_drone", "uni_flak_drone", "uni_drone_salvo", "uni_swarm_command",
	]
	var distinct_v3_card_tex: Dictionary = {}
	for cid: String in v3_card_ids:
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		_assert(ctex != null, "v3 card texture loads: " + cid)
		if ctex != null:
			distinct_v3_card_tex[ctex.resource_path] = true
	_assert(distinct_v3_card_tex.size() == 18, "All 18/18 v3 card paintings actively bound across 32 v3 cards (%d/18)" % distinct_v3_card_tex.size())

	# Verify mature crew actor bindings point to v3.0.1 unified Seinen actors (incl. Toma, Ines, Lin Yan & 312)!
	_assert(str(PrologueMapActor.MATURE_NPC_PATHS.get("toma", "")) == "res://assets/art/v301_cast_a/actors/actor_toma_mature.png", "Toma bound to v301_cast_a actor_toma_mature.png")
	_assert(str(PrologueMapActor.MATURE_NPC_PATHS.get("ines", "")) == "res://assets/art/v301_cast_a/actors/actor_ines_mature.png", "Ines bound to v301_cast_a actor_ines_mature.png")
	_assert(str(PrologueMapActor.MATURE_NPC_PATHS.get("linyan", "")) == "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png", "Lin Yan bound to v301_cast_b actor_linyan_mature.png")
	_assert(str(PrologueMapActor.MATURE_NPC_PATHS.get("312", "")) == "res://assets/art/v301_cast_b/actors/actor_312_holo.png", "312 bound to v301_cast_b actor_312_holo.png")


# ---------------------------------------------------------------------------
# 2. All 10 Painted 2x2 VFX Flipbooks, Exact 512x512 Quadrants & Shaders
# ---------------------------------------------------------------------------

func _test_02_10_flipbooks_quadrants_and_shaders() -> void:
	print("[2/6] Verifying all 10 2x2 VFX flipbooks, exact quadrant Rect2 slicing & HDR shaders...")
	_assert(FlipbookVfxPlayer.are_shaders_compiled(), "Flipbook & shockwave shaders compile cleanly")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(0) == Rect2(0, 0, 512, 512), "Quadrant 0 == Rect2(0,0,512,512)")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(1) == Rect2(512, 0, 512, 512), "Quadrant 1 == Rect2(512,0,512,512)")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(2) == Rect2(0, 512, 512, 512), "Quadrant 2 == Rect2(0,512,512,512)")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(3) == Rect2(512, 512, 512, 512), "Quadrant 3 == Rect2(512,512,512,512)")

	var fb: FlipbookVfxPlayer = FlipbookVfxPlayer.new()
	root.add_child(fb)
	for vkey: String in FlipbookVfxPlayer.FLIPBOOK_KEYS:
		var tex: Texture2D = ArtRegistry.get_v3_vfx_flipbook(vkey)
		_assert(tex != null and tex.get_size() == Vector2(1024, 1024), "Flipbook %s loads 1024x1024 PNG" % vkey)
		var info: Dictionary = fb.play_flipbook_frozen(vkey, Vector2(220, 420), Vector2(820, 420), 2, 1.35, true, 0.42)
		_assert(bool(info.get("using_painted_png", false)), "Flipbook %s uses real painted PNG (not fallback)" % vkey)
		_assert(bool(info.get("shader_ready", false)), "Flipbook %s attaches compiled HDR shader" % vkey)
	fb.clear_all()
	fb.queue_free()


# ---------------------------------------------------------------------------
# 3. All 78 Maps 100% A* Reachability & Track 1D Deep-Sector Live Verification
# ---------------------------------------------------------------------------

func _test_03_all_78_maps_astar_reachability() -> void:
	print("[3/6] Verifying all 78 maps in nav_masks.json + live A* on Track 1D & 2C deep maps...")
	var nav_doc: Dictionary = _read_json("res://data/nav_masks.json")
	var maps: Dictionary = nav_doc.get("maps", {}) as Dictionary
	_assert(maps.size() == 78, "nav_masks.json contains all 78 maps (%d)" % maps.size())

	var total_hs: int = 0
	var reach_hs: int = 0
	for aid_v: Variant in maps.keys():
		var aid: String = str(aid_v)
		var m: Dictionary = maps[aid] as Dictionary
		var v: Dictionary = m.get("verification", {}) as Dictionary
		var sky: int = int(v.get("sky_walkable_cells", -1))
		var ht: int = int(v.get("hotspots_total", 0))
		var hr: int = int(v.get("hotspots_reachable", -1))
		total_hs += ht
		reach_hs += hr
		_assert(sky == 0, "Map %s sky_walkable_cells == 0 (got %d)" % [aid, sky])
		_assert(hr == ht and ht > 0, "Map %s 100%% hotspots reachable (%d/%d)" % [aid, hr, ht])
	_assert(reach_hs == total_hs and total_hs >= 650, "All %d/%d hotspots across 78 maps reachable" % [reach_hs, total_hs])

	# Live NavMeshPathfinder A* proof on both Track 1D painted deep-sector maps + Track 2C maps
	for deep_id: String in ["deep_ch01_a", "deep_ch02_a", "deep_ch04_a", "deep_ch08_a", "deep_ch09_a", "deep_ch13_b", "deep_ch14_b"]:
		var area: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(deep_id)
		root.add_child(area)
		area.build_area()
		var pf: NavMeshPathfinder = area.nav_pathfinder
		_assert(pf != null and pf.is_loaded(), "Live NavMesh loaded for " + deep_id)
		if pf != null and pf.is_loaded():
			var sp: Vector2 = area.get_spawn_position("start")
			_assert(pf.is_point_walkable(sp), "Start spawn walkable on " + deep_id)
			_assert(not pf.is_point_walkable(Vector2(960.0, 20.0)), "Sky blocked on " + deep_id)
			for item: Dictionary in area.interactables:
				var hpos: Vector2 = item["pos"] as Vector2
				_assert(pf.has_path(sp, hpos, 98.0, true), "A* path reaches %s on %s" % [str(item["id"]), deep_id])
		area.queue_free()


# ---------------------------------------------------------------------------
# 4. All 1,140 Voice Entries Resolve Non-Null AudioStream
# ---------------------------------------------------------------------------

func _test_04_all_1140_voice_streams() -> void:
	print("[4/6] Verifying all 1,140 voice entries resolve non-null AudioStreams...")
	var dlgs_doc: Dictionary = _read_json("res://data/prologue/dialogues.json")
	var csq_doc: Dictionary = _read_json("res://data/crew_side_quests.json")
	var camp_doc: Dictionary = _read_json("res://data/chapter_deep_campaigns.json")

	var paths: Array[String] = []
	for d_raw: Variant in (dlgs_doc.get("dialogues", []) as Array):
		var d: Dictionary = d_raw as Dictionary
		var did: String = str(d.get("id", ""))
		var nodes: Array = d.get("nodes", []) as Array
		for i: int in range(nodes.size()):
			var nd: Dictionary = nodes[i] as Dictionary
			paths.append(ChapterCampaignDirector.resolve_voice_path(did, i, str(nd.get("voice", ""))))

	for q_raw: Variant in (csq_doc.get("quests", []) as Array):
		for st_raw: Variant in ((q_raw as Dictionary).get("stages", []) as Array):
			for ln_raw: Variant in ((st_raw as Dictionary).get("dialogue", []) as Array):
				paths.append(str((ln_raw as Dictionary).get("voice", "")))

	for ch_raw: Variant in (camp_doc.get("chapters", []) as Array):
		var ch: Dictionary = ch_raw as Dictionary
		for pair: Array in [
			["stage_a", "briefing"], ["stage_a", "debrief"],
			["stage_b", "pre_battle"], ["stage_b", "post_battle"],
		]:
			var sec_d: Dictionary = ch.get(str(pair[0]), {}) as Dictionary
			for ln_raw: Variant in (sec_d.get(str(pair[1]), []) as Array):
				paths.append(str((ln_raw as Dictionary).get("voice", "")))
		for ev_raw: Variant in (ch.get("dilemma_events", []) as Array):
			for ln_raw: Variant in ((ev_raw as Dictionary).get("intro", []) as Array):
				paths.append(str((ln_raw as Dictionary).get("voice", "")))

	for bk_raw: Variant in (camp_doc.get("barks", []) as Array):
		paths.append(str((bk_raw as Dictionary).get("voice", "")))

	_assert(paths.size() == 1140, "Total audited voice entries == 1,140 (got %d)" % paths.size())
	var ok_cnt: int = 0
	var bad_samples: Array[String] = []
	for vp: String in paths:
		if vp != "" and ResourceLoader.exists(vp):
			var st: AudioStream = ResourceLoader.load(vp) as AudioStream
			if st != null:
				ok_cnt += 1
				continue
		bad_samples.append(vp)
	_assert(ok_cnt == paths.size(), "All %d/%d voice entries load non-null AudioStream (bad=%s)" % [ok_cnt, paths.size(), str(bad_samples.slice(0, 5))])


# ---------------------------------------------------------------------------
# 5. All 28 --v3-qa-stage Presets Initialize with 0 Errors (incl. v3.0.1 v3_23..v3_28)
# ---------------------------------------------------------------------------

func _test_05_all_28_v3_qa_stages() -> void:
	print("[5/12] Executing all 32 --v3-qa-stage presets + live interactive probe...")
	var stages: Array[String] = PrologueMain.V3_QA_STAGES
	_assert(stages.size() == 32, "PrologueMain.V3_QA_STAGES defines exact 32 stages (%d)" % stages.size())

	var main: PrologueMain = PrologueMain.new()
	root.add_child(main)
	await process_frame
	await process_frame

	# Isolate save slots to a temporary test path so real user saves stay untouched
	var orig_save_path: String = main.p_state.save_path
	main.p_state.save_path = "user://v3_grand_e2e_qa_tmp.json"

	for sid: String in stages:
		if main.battle_bridge != null:
			main.battle_bridge.close_battle()
		main._in_battle = false
		main.last_v3_qa_telemetry = {}
		main.apply_stage_preset(sid)
		for _f: int in range(6):
			await process_frame
		var tel: Dictionary = main.last_v3_qa_telemetry
		_assert(str(tel.get("stage", "")) == sid, "QA stage %s emitted [V3_QA_READY] telemetry" % sid)
		_assert(int(tel.get("errors", -1)) == 0, "QA stage %s reported 0 errors" % sid)
		if bool(tel.get("in_battle", false)):
			_assert(not bool(tel.get("intro_splash_active", true)), "QA battle stage %s cleared transient intro splash before [V3_QA_READY]" % sid)

		match sid:
			"v3_01_battle_front417_prosthetic_overdrive":
				_assert(bool(tel.get("avatar_v3", false)), "%s: hero_417_combat_avatar active" % sid)
				_assert(bool(tel.get("unit_417_v3", false)), "%s: hero_417_battle_v3 active" % sid)
				_assert(bool(tel.get("prosthetic_overdrive_active", false)), "%s: +35%% overdrive active" % sid)
			"v3_02_battle_flipbook_prosthetic_cannon", "v3_03_battle_flipbook_thermal_supernova", "v3_04_battle_subboss_mars_gravity_vfx", "v3_15_deep_sector_venus_subboss_warden", "v3_17_subboss_pink_crystal_archon", "v3_21_subboss_chronos_void_sanctum":
				var fb_info: Dictionary = tel.get("flipbook", {}) as Dictionary
				_assert(bool(fb_info.get("using_painted_png", false)), "%s: real painted VFX flipbook active" % sid)
				if sid == "v3_21_subboss_chronos_void_sanctum":
					_assert(str(tel.get("hero_hud_name", "")).begins_with("星河 · "), "%s: post-naming CH12 hero HUD displays custom name 星河 (got %s)" % [sid, str(tel.get("hero_hud_name", ""))])
			"v3_05_battle_mulligan_overlay":
				_assert(bool(tel.get("mulligan_visible", false)), "%s: MulliganOverlay visible" % sid)
			"v3_06_settings_tab1_clarity_display", "v3_07_settings_tab2_audio_5bus", "v3_08_settings_tab4_keybinds", "v3_20_pause_3slot_manual_saves":
				_assert(bool(tel.get("settings_visible", false)), "%s: Settings/Pause UI visible" % sid)
			"v3_09_battle_tactical_retreat_modal":
				_assert(bool(tel.get("retreat_modal_visible", false)), "%s: TacticalRetreatConfirmModal visible" % sid)
			"v3_10_explore_mature_seinen_actors_weakness":
				_assert(bool(tel.get("hero_mature_cutout", false)), "%s: mature 417 cutout active" % sid)
				_assert(int(tel.get("weakness_stacks", 0)) == 1, "%s: weakness badge x1 active" % sid)
			"v3_11_merchant_medical_recovery_potions":
				_assert(bool(tel.get("merchant_visible", false)), "%s: InterstellarMerchantUI medical tab visible" % sid)
			"v3_12_prebattle_3elem_prosthetic_cores":
				_assert(bool(tel.get("prebattle_visible", false)), "%s: PreBattleLoadoutUI visible" % sid)
				_assert(int(tel.get("equipped_cores_count", 0)) == 3, "%s: 3 Prosthetic Tactical Cores equipped" % sid)
			"v3_13_armory_224_codex_new_card_art":
				_assert(bool(tel.get("armory_visible", false)) and int(tel.get("total_cards", 0)) == 224, "%s: 224-Card Codex visible" % sid)
			"v3_18_expedition_mature_dilemma_voiced":
				_assert(bool(tel.get("dilemma_opened", false)), "%s: ExpeditionDilemmaModal opened" % sid)
				_assert(bool(tel.get("voice_stream_active", false)) and bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: ExpeditionDilemmaModal auto-plays voice on open" % sid)
				_assert(bool(tel.get("toast_hidden", false)) and bool(tel.get("save_pill_hidden", false)), "%s: bottom-left toast/autosave pills hidden while ExpeditionDilemmaModal visible" % sid)
				if main.hud != null:
					_assert(not main.hud._toast_pill.visible and not main.hud._save_pill.visible, "%s: HUD bottom-left pills remain hidden during ExpeditionDilemmaModal" % sid)
			"v3_19_voiced_dialogue_mature_crew":
				_assert(bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: VOICE_STREAM_ACTIVE == true" % sid)
				_assert(bool(tel.get("is_hazard_m1_utopia", false)), "%s: m1_utopia classified as planetary hazard field exterior" % sid)
				_assert(str(tel.get("player_region_posture", "")) == "hazard_field", "%s: player uses hazard_field stance on m1_utopia" % sid)
				_assert(str(tel.get("player_actor_path", "")) == ArtRegistry.HERO_417_ACTOR_HAZARD, "%s: player uses actor_417_hazard_field.png on m1_utopia" % sid)
				_assert(str(tel.get("actor_418_path", "")) == "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "%s: M1_418 uses actor_418_hazard_field.png on m1_utopia" % sid)
				_assert(str(tel.get("actor_chen_path", "")) == "res://assets/art/v301_cast_a/actors/actor_chen_mature.png", "%s: M1_CHEN uses actor_chen_mature.png on m1_utopia" % sid)
				if main.hud != null:
					_assert(not main.hud._toast_pill.visible and not main.hud._save_pill.visible, "%s: bottom-left HUD toast/save pills hidden during dialogue" % sid)
			"v3_22_interactive_live_probe":
				_assert(bool(tel.get("V3_INTERACTIVE_PROBE_ALL_PASS", false)), "%s: V3_INTERACTIVE_PROBE_ALL_PASS == true" % sid)
			"v3_23_unify_417_dialogue_standing":
				_assert(bool(tel.get("dialogue_visible", false)), "%s: DialogueUI visible" % sid)
				_assert(str(tel.get("speaker_displayed", "")) == "星河", "%s: custom post-naming hero speaker displayed (got %s)" % [sid, str(tel.get("speaker_displayed", ""))])
				_assert(str(tel.get("dialogue_text_displayed", "")).contains("挽月") and not str(tel.get("dialogue_text_displayed", "")).contains("418"), "%s: custom post-naming companion name substituted in dialogue" % sid)
				_assert(str(tel.get("hud_hp_label", "")).begins_with("星河 生命"), "%s: HUD HP label uses custom hero name (got %s)" % [sid, str(tel.get("hud_hp_label", ""))])
				_assert(str(tel.get("portrait_mood", "")) == "default", "%s: 417 default mood active" % sid)
				_assert(str(tel.get("portrait_path", "")) == ArtRegistry.HERO_417_STANDING_DEFAULT, "%s: 417_standing_default.png bound" % sid)
				_assert(str(tel.get("player_region_posture", "")) == "ship_hub", "%s: safe hub posture active on p5_dock" % sid)
				_assert(str(tel.get("player_actor_path", "")) == ArtRegistry.HERO_417_ACTOR_HUB, "%s: actor_417_mature.png active" % sid)
				_assert(str(tel.get("actor_418_path", "")) == "res://assets/art/v301_cast_a/actors/actor_418_mature.png", "%s: actor_418_mature.png active on p5_dock" % sid)
				_assert(bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: VOICE_STREAM_ACTIVE == true" % sid)
			"v3_24_unify_417_dialogue_combat_mood":
				_assert(bool(tel.get("dialogue_visible", false)), "%s: DialogueUI visible" % sid)
				_assert(str(tel.get("speaker_displayed", "")) == "星河", "%s: custom hero speaker active" % sid)
				_assert(str(tel.get("portrait_mood", "")) == "combat", "%s: 417 combat mood active" % sid)
				_assert(str(tel.get("portrait_path", "")) == ArtRegistry.HERO_417_STANDING_COMBAT, "%s: 417_standing_combat.png bound" % sid)
				_assert(str(tel.get("player_region_posture", "")) == "hazard_field", "%s: hazard field posture active on deep_ch01_a" % sid)
				_assert(str(tel.get("player_actor_path", "")) == ArtRegistry.HERO_417_ACTOR_HAZARD, "%s: actor_417_hazard_field.png active" % sid)
				_assert(str(tel.get("actor_418_path", "")) == "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "%s: actor_418_hazard_field.png active on deep_ch01_a" % sid)
				_assert(bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: VOICE_STREAM_ACTIVE == true" % sid)
			"v3_25_unify_417_battle_and_starter_cards":
				_assert(bool(tel.get("avatar_v3", false)), "%s: hero_417_combat_avatar active" % sid)
				_assert(bool(tel.get("unit_417_v3", false)), "%s: hero_417_battle_v3 active" % sid)
				_assert(str(tel.get("hero_hud_name", "")).begins_with("星河 · "), "%s: Battle HUD displays custom hero name (got %s)" % [sid, str(tel.get("hero_hud_name", ""))])
				_assert(int(tel.get("starter_hand_count", 0)) == 6, "%s: all 6 unified 417 starter cards loaded in hand" % sid)
			"v3_26_unify_cast_418_alert_and_chen":
				_assert(bool(tel.get("dialogue_visible", false)), "%s: DialogueUI visible" % sid)
				_assert(str(tel.get("speaker_displayed", "")) == "挽月", "%s: custom companion speaker 挽月 displayed (got %s)" % [sid, str(tel.get("speaker_displayed", ""))])
				_assert(str(tel.get("dialogue_text_displayed", "")).contains("星河") and not str(tel.get("dialogue_text_displayed", "")).contains("417"), "%s: companion dialogue substitutes custom hero name 星河" % sid)
				_assert(str(tel.get("portrait_mood", "")) == "alert", "%s: 418 alert mood active" % sid)
				_assert(str(tel.get("portrait_path", "")) == "res://assets/art/v301_cast_a/portraits/418_standing_alert.png", "%s: 418_standing_alert.png bound" % sid)
				_assert(str(tel.get("actor_418_path", "")) == "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "%s: actor_418_hazard_field.png active" % sid)
				_assert(str(tel.get("actor_chen_path", "")) == "res://assets/art/v301_cast_a/actors/actor_chen_mature.png", "%s: actor_chen_mature.png active" % sid)
				_assert(bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: VOICE_STREAM_ACTIVE == true" % sid)
			"v3_27_unify_cast_crew_ensemble":
				_assert(bool(tel.get("commission_visible", false)), "%s: CrewCommissionUI visible" % sid)
				_assert(int(tel.get("commission_count", 0)) == 8, "%s: all 8 crew commission cards rendered side-by-side" % sid)
				var cavs: Dictionary = tel.get("crew_avatar_paths", {}) as Dictionary
				for ck_chk: String in ["toma", "ines", "miao", "seven", "linyan", "chen", "418", "312"]:
					var ap_c: String = str(cavs.get(ck_chk, ""))
					_assert(ap_c.contains("v301_cast_"), "%s: crew %s avatar uses v3.0.1 unified asset (%s)" % [sid, ck_chk, ap_c])
			"v3_28_unify_villain_fann_417_exception":
				_assert(bool(tel.get("dialogue_visible", false)), "%s: DialogueUI visible" % sid)
				_assert(str(tel.get("speaker_displayed", "")) == "凡恩", "%s: villain speaker 凡恩 displayed" % sid)
				_assert(str(tel.get("hud_hp_label", "")).begins_with("星河 生命"), "%s: top-left HUD still displays custom hero name 星河" % sid)
				_assert(str(tel.get("dialogue_text_displayed", "")).contains("417") and str(tel.get("dialogue_text_displayed", "")).contains("418") and not str(tel.get("dialogue_text_displayed", "")).contains("星河"), "%s: villain 凡恩 preserves cold 417/418 serials" % sid)
				_assert(str(tel.get("portrait_path", "")) == "res://assets/art/v301_cast_b/portraits/fann_standing_default.png", "%s: fann_standing_default.png bound" % sid)
				_assert(bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: VOICE_STREAM_ACTIVE == true" % sid)
			"v3_29_battle_grounded_clean_reactor":
				_assert(is_equal_approx(float(tel.get("grid_overlay_alpha", -1.0)), 0.0), "%s: default idle battle has grid_overlay_alpha == 0.0" % sid)
				_assert(float(tel.get("floor_y_back", 0.0)) >= 565.0 and float(tel.get("floor_y_back", 0.0)) >= float(tel.get("rail_curb_y", 0.0)) + 18.0, "%s: Row 0 foot contact strictly on steel floor below guardrail" % sid)
			"v3_30_battle_hover_enemy_attack_range":
				_assert(float(tel.get("grid_overlay_alpha", 0.0)) > 0.9, "%s: hovering enemy raises tactical grid_overlay_alpha > 0.9" % sid)
				_assert(int(tel.get("hovered_enemy_uid", -1)) >= 0, "%s: hovered_enemy_uid >= 0" % sid)
				_assert((tel.get("hovered_attack_tiles", []) as Array).size() > 0, "%s: hovered enemy projects attack range tiles" % sid)
			"v3_31_battle_grounded_clean_pink_crystal":
				_assert(is_equal_approx(float(tel.get("grid_overlay_alpha", -1.0)), 0.0), "%s: default idle pink crystal battle has grid_overlay_alpha == 0.0" % sid)
				_assert(float(tel.get("floor_y_back", 0.0)) >= 565.0 and float(tel.get("floor_y_back", 0.0)) >= float(tel.get("rail_curb_y", 0.0)) + 18.0, "%s: pink crystal Row 0 strictly below guardrail" % sid)
			"v3_32_battle_grounded_clean_mars_exterior":
				_assert(is_equal_approx(float(tel.get("grid_overlay_alpha", -1.0)), 0.0), "%s: default idle Mars battle has grid_overlay_alpha == 0.0" % sid)
				_assert(int(tel.get("token_count", 0)) >= 3, "%s: multi-row tokens rendered on Mars sand" % sid)

	# Clean up temporary test save slots
	for s_i: int in range(0, 4):
		main.p_state.delete_slot(s_i)
	main.p_state.save_path = orig_save_path
	if main.battle_bridge != null:
		main.battle_bridge.close_battle()
	main.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 6. export_presets.cfg Bundles All Required v3.0.1 Assets & Version 3.0.1
# ---------------------------------------------------------------------------

func _test_06_export_presets_v3_coverage() -> void:
	print("[6/12] Verifying export_presets.cfg asset filters, v301_cast_a/b inclusion & v3.0.2 metadata...")
	var txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_assert(txt.length() > 200, "export_presets.cfg readable")
	for ext_pat: String in ["*.gdshader", "*.ttf", "*.ogg", "*.wav", "*.mp3", "*.json", "*.png", "*.otf"]:
		_assert(txt.contains(ext_pat), "export_presets.cfg includes " + ext_pat)
	_assert(txt.contains("export_filter=\"all_resources\""), "export_presets.cfg uses all_resources filter (packs v301_cast_a & v301_cast_b)")
	_assert(not txt.contains("v301_cast_a") and not txt.contains("v301_cast_b"), "export_presets.cfg does NOT exclude v301_cast_a or v301_cast_b")
	_assert(txt.contains("application/file_version=\"3.0.2.0\""), "Windows export file_version == 3.0.2.0")
	_assert(txt.contains("application/product_version=\"3.0.2\""), "Windows export product_version == 3.0.2")
	_assert(txt.contains("application/short_version=\"3.0.2\""), "macOS export short_version == 3.0.2")
	_assert(txt.contains("application/version=\"3.0.2\""), "macOS export version == 3.0.2")


# ---------------------------------------------------------------------------
# 7. Wave 4B Surgical Regressions (All 2 P1 + 7 P2 Metal 3.2 GPU Audit Fixes)
# ---------------------------------------------------------------------------

func _test_07_wave4b_9_surgical_regressions() -> void:
	print("[7/7] Verifying all 9 Wave 4B surgical regressions (2 P1 + 7 P2)...")
	var gd: GameData = DataLoader.load_all("res://data").get("data") as GameData

	# P1-1: All 78 area IDs localize to Chinese (0 snake_case/deep_/area_ leaks) & clean autosave slot header
	var nav_doc: Dictionary = _read_json("res://data/nav_masks.json")
	var maps: Dictionary = nav_doc.get("maps", {}) as Dictionary
	for aid_v: Variant in maps.keys():
		var aid: String = str(aid_v)
		var loc: String = PrologueStateManager.get_localized_area_title(aid)
		_assert(loc != "" and not loc.contains("_") and not loc.begins_with("deep"), "P1-1 localized title for %s -> %s" % [aid, loc])

	var pst: PrologueStateManager = PrologueStateManager.new()
	pst.save_path = "user://v3_wave4b_slot_reg_tmp.json"
	pst.new_game(12345)
	pst.enter_area("deep_ch08_a", "start")
	pst.last_saved_slot_label = ""
	pst.save_game()
	pst.save_to_slot(1, "")
	var sums: Array[Dictionary] = pst.get_all_slot_summaries()
	_assert(sums.size() == 4, "P1-1: 4 slot summaries returned")
	var s0: Dictionary = sums[0]
	var s1: Dictionary = sums[1]
	_assert(str(s0.get("label", "")).begins_with("自动存档 · "), "P1-1: Slot 0 autosave header has clean 自动存档 prefix (%s)" % str(s0.get("label", "")))
	_assert(not str(s0.get("label", "")).begins_with("·"), "P1-1: Slot 0 never starts with bare middle dot")
	_assert(not str(s0.get("area_title", "")).contains("_") and str(s0.get("area_title", "")) != "", "P1-1: Slot 0 area_title localized (%s)" % str(s0.get("area_title", "")))
	_assert(str(s1.get("label", "")).begins_with("存档槽 1 · ") and not str(s1.get("area_title", "")).contains("_"), "P1-1: Slot 1 default header localized (%s)" % str(s1.get("label", "")))
	for si: int in range(4):
		pst.delete_slot(si)
	pst.free()

	# P1-2: PreBattleLoadoutUI AI tactical advice box >= 56px tall + Preset 1 offensive starter ordering
	var pb: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
	root.add_child(pb)
	await process_frame
	var hint_box: PanelContainer = pb.find_child("AiTacticalHintBox", true, false) as PanelContainer
	_assert(hint_box != null and hint_box.custom_minimum_size.y >= 56.0, "P1-2: AiTacticalHintBox min height >= 56px")
	_assert(pb._hints_lbl != null and pb._hints_lbl.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "P1-2: AI hint label uses AUTOWRAP_WORD_SMART")
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var presets: Array[Dictionary] = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])
	var p1_cards: Array = presets[0].get("cards", []) as Array
	_assert(p1_cards.size() == 30 and not p1_cards.has("insulation_tape"), "P1-2: Preset 1 (熔炉突击队) replaces pure-shield insulation_tape with offensive cards")
	var p1_val: Dictionary = DeckBuilder.validate_deck(gd, p1_cards, presets[0].get("elements", []) as Array[String], col, false)
	_assert(bool(p1_val.get("ok", false)), "P1-2: Preset 1 remains 100%% legal 30-card deck")
	pb.queue_free()

	# P2-1: Keybind defaults match HUD [K] / [Tab] / [Space] & BattleScreen End Turn shows [ Space ]
	GameSettingsV3.reset_keybinds()
	_assert(GameSettingsV3.get_keybind("open_tech") == KEY_K, "P2-1: open_tech default == KEY_K")
	_assert(GameSettingsV3.get_keybind("open_clues") == KEY_TAB, "P2-1: open_clues default == KEY_TAB")
	_assert(GameSettingsV3.get_keybind("end_turn") == KEY_SPACE, "P2-1: end_turn default == KEY_SPACE")
	var bs_packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	var bs: BattleScreen = bs_packed.instantiate() as BattleScreen
	root.add_child(bs)
	await process_frame
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 41701, p1_cards, [], { "equipped_elements": ["thermal", "kinetic", "gravity"] })
	bs.start_external_battle(eng, { "node_label": "Wave4B 回归验证" })
	await process_frame
	_assert(bs._end_turn_key_badge() == "[ Space ]", "P2-1: BattleScreen End Turn badge dynamically displays [ Space ] (got %s)" % bs._end_turn_key_badge())

	# P2-2: CardVfxDirector below Top HUD + Overcap VFX size <= 480px & standard <= 400px
	_assert(bs.vfx_director.z_index < BattleScreen.Z_TOP_HUD, "P2-2: CardVfxDirector z_index (%d) < Z_TOP_HUD (%d)" % [bs.vfx_director.z_index, BattleScreen.Z_TOP_HUD])
	var ov_info: Dictionary = bs.vfx_director.flipbook_player.play_flipbook_frozen("overcap", Vector2(260, 420), Vector2(880, 420), 2, 2.0, true, 0.42)
	var st_info: Dictionary = bs.vfx_director.flipbook_player.play_flipbook_frozen("thermal", Vector2(260, 420), Vector2(880, 420), 2, 2.0, true, 0.42)
	_assert(float(ov_info.get("rendered_size", 999.0)) <= 480.0, "P2-2: Overcap flipbook clamped <= 480px (got %s)" % str(ov_info.get("rendered_size", -1)))
	_assert(float(st_info.get("rendered_size", 999.0)) <= 400.0, "P2-2: Standard flipbook clamped <= 400px (got %s)" % str(st_info.get("rendered_size", -1)))

	# P2-3: Settings Tab 1 right margin >= 16px
	var sc_panel: SettingsPanelContent = bs._settings_overlay.settings_content
	var disp_margin: MarginContainer = sc_panel.find_child("DisplaySettingsPageMargin", true, false) as MarginContainer
	_assert(disp_margin != null and disp_margin.get_theme_constant("margin_right") >= 16, "P2-3: Settings Display page has >= 16px right scrollbar clearance")

	# P2-4: Enemy HUD HP bar height >= 20px
	_assert(not bs._ui_enemy_row_refs.is_empty(), "P2-4: Enemy HUD row built")
	if not bs._ui_enemy_row_refs.is_empty():
		var ebar: ProgressBar = bs._ui_enemy_row_refs[0]["bar"] as ProgressBar
		var ewrap: Control = ebar.get_parent() as Control if ebar != null else null
		_assert(ewrap != null and ewrap.custom_minimum_size.y >= 20.0, "P2-4: Enemy HUD HP bar height >= 20px (got %.1f)" % (ewrap.custom_minimum_size.y if ewrap != null else -1.0))

	bs.queue_free()

	# P2-5: Zero (Stage A) / (Stage B) English tags in DeepCampaignSectorArea portals
	for did: String in ["deep_ch01_a", "deep_ch01_b"]:
		var da: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(did)
		root.add_child(da)
		da.build_area()
		for p_dict: Dictionary in da.portals:
			var plbl: String = str(p_dict.get("label", ""))
			_assert(not plbl.contains("Stage A") and not plbl.contains("Stage B"), "P2-5: Portal label pure Chinese on %s (%s)" % [did, plbl])
		da.queue_free()

	# P2-7: PrologueHud hides bottom-left toast/autosave pills when dialogue focus is active and restores on close
	var hud_test: PrologueHud = PrologueHud.new()
	root.add_child(hud_test)
	await process_frame
	hud_test.show_toast("补充记录：测试条目", 4.0)
	hud_test.show_autosave_badge()
	_assert(hud_test._toast_pill.visible and hud_test._save_pill.visible, "P2-7: Toast & autosave pills visible before dialogue")
	hud_test.set_dialogue_focus(true)
	_assert(not hud_test._toast_pill.visible and not hud_test._save_pill.visible, "P2-7: Toast & autosave pills hidden during DialogueUI")
	hud_test.set_dialogue_focus(false)
	_assert(hud_test._toast_pill.visible and hud_test._save_pill.visible, "P2-7: Toast & autosave pills restored after DialogueUI closes")
	hud_test.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 8. Wave 4D Zero-Defect Layout Assertions (P2-A PreBattle, P2-B Row Badges, P2-C Portal Wording)
# ---------------------------------------------------------------------------

func _test_08_wave4d_zero_defect_layout_assertions() -> void:
	print("[8/8] Verifying Wave 4D P2-A (PreBattleLoadoutUI bounds), P2-B (Row Badges vs Hazard/Prosthetic) & P2-C (Portal wording)...")
	var gd: GameData = DataLoader.load_all("res://data").get("data") as GameData
	ChapterCampaignDirector.inject_v3_content_into_game_data(gd)
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var pst: PrologueStateManager = PrologueStateManager.new()
	pst.save_path = "user://v3_wave4d_layout_tmp.json"
	pst.new_game(41709)
	pst.unlocked_prosthetic_cores.clear()
	pst.equipped_prosthetic_cores.clear()
	for cid_core: String in [
		"core_ch01_mars_ram",
		"core_ch02_venus_valve",
		"core_ch08_toi700_prism",
		"core_ch12_k452_chronos",
		"core_ch13_earth_aegis",
	]:
		pst.unlock_prosthetic_core(cid_core, pst.equipped_prosthetic_cores.size() < 3)

	# P2-A: PreBattleLoadoutUI at BOTH 1920x1080 and 1280x720 (actual canvas_items logical resolution scaled 1.5x to 1080p)
	for vp_sz: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		var max_y: float = float(vp_sz.y) - 12.0 # 1068 at 1080p, 708 at 720p (margin_bottom=16 -> target <= vp_sz.y - 16)
		var vp: SubViewport = SubViewport.new()
		vp.size = vp_sz
		root.add_child(vp)
		var pb: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
		pb.theme = UiTheme.build_theme()
		vp.add_child(pb)
		pb.open_briefing(
			gd,
			"v3_ch08_subboss",
			["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"],
			col,
			[],
			0,
			{ "start_weather": "calm" },
			null,
			pst
		)
		await process_frame
		await process_frame

		var col1: Control = pb.find_child("OpponentDossierPanel", true, false) as Control
		var col2: Control = pb.find_child("CenterLoadoutColumn", true, false) as Control
		var ai_box: Control = pb.find_child("AiTacticalHintBox", true, false) as Control
		var cores_panel: Control = pb.find_child("ProstheticCoresPanel", true, false) as Control
		var engage_btn: Button = pb._engage_btn
		_assert(col1 != null and col2 != null and ai_box != null and cores_panel != null and engage_btn != null, "P2-A (%s): all layout nodes found" % str(vp_sz))
		if col1 != null and col2 != null and ai_box != null and cores_panel != null and engage_btn != null:
			var col1_rect: Rect2 = col1.get_global_rect()
			var col2_rect: Rect2 = col2.get_global_rect()
			var ai_rect: Rect2 = ai_box.get_global_rect()
			var cores_rect: Rect2 = cores_panel.get_global_rect()
			var eng_rect: Rect2 = engage_btn.get_global_rect()
			_assert(col1_rect.end.y <= max_y, "P2-A (%s): col1_rect.end.y (%.1f) <= %.1f" % [str(vp_sz), col1_rect.end.y, max_y])
			_assert(col2_rect.end.y <= max_y, "P2-A (%s): col2_rect.end.y (%.1f) <= %.1f" % [str(vp_sz), col2_rect.end.y, max_y])
			_assert(eng_rect.end.y <= max_y, "P2-A (%s): engage_btn.end.y (%.1f) <= %.1f" % [str(vp_sz), eng_rect.end.y, max_y])
			_assert(ai_rect.end.y <= col1_rect.end.y - 4.0, "P2-A (%s): ai_advice_box.end.y (%.1f) <= col1_rect.end.y - 4 (%.1f)" % [str(vp_sz), ai_rect.end.y, col1_rect.end.y - 4.0])
			_assert(cores_rect.end.y <= col2_rect.end.y - 4.0, "P2-A (%s): prosthetic_cores.end.y (%.1f) <= col2_rect.end.y - 4 (%.1f)" % [str(vp_sz), cores_rect.end.y, col2_rect.end.y - 4.0])
		vp.queue_free()
		await process_frame

	for si: int in range(4):
		pst.delete_slot(si)
	pst.free()

	# P2-B: All 3 row badges (后排/中排/前排) NEVER intersect ProstheticArmHudWidget OR ANY of the 18 grid cells' 危 hazard pills
	var bs_packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	for vp_sz2: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		for deck_case: Dictionary in [
			{ "enc": "v3_ch01_subboss", "bg": ArtRegistry.V3_BATTLE_DECK_REACTOR, "tag": "v3_01_reactor" },
			{ "enc": "v3_ch08_subboss", "bg": ArtRegistry.V3_BATTLE_DECK_PINK_ABYSS, "tag": "v3_17_pink_abyss" },
		]:
			var vp2: SubViewport = SubViewport.new()
			vp2.size = vp_sz2
			root.add_child(vp2)
			var bs2: BattleScreen = bs_packed.instantiate() as BattleScreen
			vp2.add_child(bs2)
			await process_frame
			var p_cards: Array[String] = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])[0].get("cards", []) as Array[String]
			var eng2: BattleEngine = BattleEngine.create_battle(gd, str(deck_case["enc"]), "calm", 41702, p_cards, [], {
				"equipped_elements": ["thermal", "kinetic", "gravity"],
				"backdrop_override": str(deck_case["bg"]),
			})
			bs2.start_external_battle(eng2, { "node_label": str(deck_case["tag"]) })
			await process_frame
			await process_frame

			var stg: BattleStage = bs2._stage
			var prosth_global: Rect2 = bs2._prosthetic_widget.get_global_rect()
			var prosth_local: Rect2 = Rect2(prosth_global.position - stg.global_position, prosth_global.size)
			for ry: int in range(BattleStage.GRID_H):
				var br: Rect2 = stg.get_row_badge_rect(ry)
				_assert(br.position.x >= 0.0 and br.end.x <= stg.size.x and br.position.y >= 0.0 and br.end.y <= stg.size.y,
					"P2-B (%s %s row %d): badge %s inside stage bounds %s" % [str(deck_case["tag"]), str(vp_sz2), ry, str(br), str(stg.size)])
				_assert(not br.intersects(prosth_local),
					"P2-B (%s %s row %d): badge %s does not intersect ProstheticArmHudWidget %s" % [str(deck_case["tag"]), str(vp_sz2), ry, str(br), str(prosth_local)])
				for tile_i: int in range(BattleStage.GRID_SIZE):
					var hp_r: Rect2 = stg.get_tile_hazard_pill_rect(tile_i)
					_assert(not br.intersects(hp_r),
						"P2-B (%s %s row %d): badge %s does not intersect tile %d hazard pill %s" % [str(deck_case["tag"]), str(vp_sz2), ry, str(br), tile_i, str(hp_r)])
			vp2.queue_free()
			await process_frame

	# P2-C: Portal labels never duplicate 禁区 or 前线
	for did2: String in ["deep_ch01_a", "deep_ch01_b"]:
		var da2: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(did2)
		root.add_child(da2)
		da2.build_area()
		for p_dict2: Dictionary in da2.portals:
			var plbl2: String = str(p_dict2.get("label", ""))
			_assert(plbl2.count("禁区") <= 1, "P2-C: Portal label on %s does not duplicate 禁区 (%s)" % [did2, plbl2])
			_assert(plbl2.count("前线") <= 1, "P2-C: Portal label on %s does not duplicate 前线 (%s)" % [did2, plbl2])
		da2.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 9. v3.0.1 Protagonist 417 Full Visual Unification & Full-Cast Region/Mood Director
# ---------------------------------------------------------------------------

func _count_green_aa_pixels(tex: Texture2D) -> int:
	if tex == null:
		return -1
	var img: Image = tex.get_image()
	if img == null:
		return -1
	var w: int = img.get_width()
	var h: int = img.get_height()
	var count: int = 0
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			# Semi-transparent AA edge pixels (0 < a < 250) must have zero green chroma-key halo
			if c.a > 0.01 and c.a < 0.98:
				var r8: int = int(roundf(c.r * 255.0))
				var g8: int = int(roundf(c.g * 255.0))
				var b8: int = int(roundf(c.b * 255.0))
				if g8 >= 90 and (g8 - maxi(r8, b8)) >= 18:
					count += 1
	return count


func _test_09_v301_51_assets_and_full_cast_director() -> void:
	print("[9/10] Verifying ALL 51 v3.0.1 unified PNGs (12 Track A + 18 Track B + 21 Track C), greenAA=0, 12/12 cast resolution & aliases...")

	# 1. All 51 new/repainted v3.0.1 PNGs exist and load with exact pixel dimensions & greenAA==0
	var v301_assets: Array[Dictionary] = [
		# Track A (12 PNGs): 417 standing portraits (4) + regional actors (2) + starter cards (6)
		{ "p": ArtRegistry.HERO_417_STANDING_DEFAULT, "w": 896, "h": 1152, "cutout": true },
		{ "p": ArtRegistry.HERO_417_STANDING_COMBAT, "w": 896, "h": 1152, "cutout": true },
		{ "p": ArtRegistry.HERO_417_STANDING_THOUGHTFUL, "w": 896, "h": 1152, "cutout": true },
		{ "p": ArtRegistry.HERO_417_STANDING_DAMAGED, "w": 896, "h": 1152, "cutout": true },
		{ "p": ArtRegistry.HERO_417_ACTOR_HUB, "w": 512, "h": 768, "cutout": true },
		{ "p": ArtRegistry.HERO_417_ACTOR_HAZARD, "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v3_flagship/cards/v301_417_phase_flash.png", "w": 1152, "h": 864, "cutout": false },
		{ "p": "res://assets/art/v3_flagship/cards/v301_417_tactical_slide.png", "w": 1152, "h": 864, "cutout": false },
		{ "p": "res://assets/art/v3_flagship/cards/v301_417_focus_reactor.png", "w": 1152, "h": 864, "cutout": false },
		{ "p": "res://assets/art/v3_flagship/cards/v301_417_hard_shell.png", "w": 1152, "h": 864, "cutout": false },
		{ "p": "res://assets/art/v3_flagship/cards/v301_417_field_patch.png", "w": 1152, "h": 864, "cutout": false },
		{ "p": "res://assets/art/v3_flagship/cards/v301_417_rush_strike.png", "w": 1152, "h": 864, "cutout": false },
		# Track B (18 PNGs in v301_cast_a): 418, Chen, Toma, Ines
		{ "p": "res://assets/art/v301_cast_a/portraits/418_standing_calm.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/418_standing_alert.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/418_standing_emotional.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/chen_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/chen_standing_grave.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/toma_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/toma_standing_brace.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/ines_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/portraits/ines_standing_stern.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/actors/actor_418_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/actors/actor_chen_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/actors/actor_toma_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/actors/actor_ines_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_a/avatars/418.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_a/avatars/chen.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_a/avatars/toma.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_a/avatars/ines.png", "w": 256, "h": 256, "cutout": false },
		# Track C (21 PNGs in v301_cast_b): Miao, Qi, Lin Yan, 312, Fann, Shepherd, Keeper
		{ "p": "res://assets/art/v301_cast_b/portraits/miao_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/miao_standing_urgent.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/qi_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/qi_standing_alert.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/linyan_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/linyan_standing_combat.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/p312_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/fann_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/shepherd_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/portraits/keeper_standing_default.png", "w": 896, "h": 1152, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/actors/actor_miao_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/actors/actor_qi_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/actors/actor_312_holo.png", "w": 512, "h": 768, "cutout": true },
		{ "p": "res://assets/art/v301_cast_b/avatars/miao.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_b/avatars/qi.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_b/avatars/linyan.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_b/avatars/312.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_b/avatars/fann.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_b/avatars/shepherd.png", "w": 256, "h": 256, "cutout": false },
		{ "p": "res://assets/art/v301_cast_b/avatars/keeper.png", "w": 256, "h": 256, "cutout": false },
	]
	_assert(v301_assets.size() == 51, "Exact 51 v3.0.1 unified PNGs audited (got %d)" % v301_assets.size())
	for item: Dictionary in v301_assets:
		var p: String = str(item["p"])
		_assert(ResourceLoader.exists(p), "v3.0.1 asset exists: " + p)
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_assert(tex != null, "v3.0.1 asset loads: " + p)
		if tex != null:
			var sz: Vector2 = tex.get_size()
			_assert(int(sz.x) == int(item["w"]) and int(sz.y) == int(item["h"]),
				"v3.0.1 exact dimensions %s (%dx%d == %dx%d)" % [p, int(sz.x), int(sz.y), int(item["w"]), int(item["h"])])
			if bool(item["cutout"]):
				var img: Image = tex.get_image()
				_assert(img != null and img.get_pixel(0, 0).a < 0.02 and img.get_pixel(img.get_width() - 1, 0).a < 0.02,
					"v3.0.1 cutout top corners transparent: " + p)
				var gaa: int = _count_green_aa_pixels(tex)
				_assert(gaa == 0, "v3.0.1 cutout greenAA == 0 for %s (got %d)" % [p, gaa])

	# 1b. All 12 characters AND all key aliases resolve 100% to v301/v3_flagship standing portraits & avatars (0 legacy!)
	var alias_checks: Array[Array] = [
		["417", "417"], ["jiangdu", "417"], ["江渡", "417"],
		["418", "418"], ["suweixi", "418"], ["苏未晞", "418"],
		["chen", "chen"], ["old_chen", "chen"], ["老陈", "chen"],
		["toma", "toma"], ["托马", "toma"],
		["ines", "ines"], ["伊内斯", "ines"],
		["miao", "miao"], ["miaolan", "miao"], ["苗岚", "miao"],
		["seven", "seven"], ["qi", "seven"], ["7", "seven"], ["七", "seven"],
		["linyan", "linyan"], ["lin_yan", "linyan"], ["林砚", "linyan"],
		["312", "312"], ["v312", "312"], ["p312", "312"], ["p_312", "312"],
		["fann", "fann"], ["凡恩", "fann"],
		["well_master", "well_master"], ["shepherd", "well_master"], ["井主", "well_master"],
		["keeper", "keeper"], ["守巢者", "keeper"],
	]
	for pair_a: Array in alias_checks:
		var raw_k: String = str(pair_a[0])
		var want_k: String = str(pair_a[1])
		_assert(PrologueTheme.normalize_character_id(raw_k) == want_k, "Alias %s -> %s" % [raw_k, want_k])
		var pp: String = PrologueTheme.resolve_portrait_path(raw_k, "default")
		_assert(pp.contains("v301_cast_") or pp.contains("v3_flagship/portraits/417_standing_"),
			"Character %s resolves to unified v3.0.1 standing portrait (got %s)" % [raw_k, pp])
		var av: Texture2D = PrologueTheme.load_avatar(raw_k)
		_assert(av != null and (av.resource_path.contains("v301_cast_") or av.resource_path.contains("hero_417_combat_avatar")),
			"Character %s resolves to unified v3.0.1 avatar (got %s)" % [raw_k, av.resource_path if av != null else "null"])

	# 1c. Regional map actors resolve to unified v301/v3_flagship cutouts for all 9 map characters
	_assert(PrologueTheme.resolve_actor_texture_path("418", "p5_dock") == "res://assets/art/v301_cast_a/actors/actor_418_mature.png", "418 hub actor")
	_assert(PrologueTheme.resolve_actor_texture_path("418", "deep_ch01_a") == "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "418 hazard actor")
	_assert(PrologueTheme.resolve_actor_texture_path("old_chen", "deep_ch01_a") == "res://assets/art/v301_cast_a/actors/actor_chen_mature.png", "Chen actor")
	_assert(PrologueTheme.resolve_actor_texture_path("toma", "p5_dock") == "res://assets/art/v301_cast_a/actors/actor_toma_mature.png", "Toma actor")
	_assert(PrologueTheme.resolve_actor_texture_path("ines", "p5_dock") == "res://assets/art/v301_cast_a/actors/actor_ines_mature.png", "Ines actor")
	_assert(PrologueTheme.resolve_actor_texture_path("miaolan", "p5_dock") == "res://assets/art/v301_cast_b/actors/actor_miao_mature.png", "Miao actor")
	_assert(PrologueTheme.resolve_actor_texture_path("qi", "p5_dock") == "res://assets/art/v301_cast_b/actors/actor_qi_mature.png", "Qi actor")
	_assert(PrologueTheme.resolve_actor_texture_path("lin_yan", "deep_ch03_a") == "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png", "Lin Yan actor")
	_assert(PrologueTheme.resolve_actor_texture_path("p_312", "p5_dock") == "res://assets/art/v301_cast_b/actors/actor_312_holo.png", "312 holo actor")

	# 2. All 6 starter cards resolve to 6 distinct unified v301_417_*.png textures
	var starter_pairs: Dictionary = {
		"phase_blink": "res://assets/art/v3_flagship/cards/v301_417_phase_flash.png",
		"tactical_dash": "res://assets/art/v3_flagship/cards/v301_417_tactical_slide.png",
		"focus": "res://assets/art/v3_flagship/cards/v301_417_focus_reactor.png",
		"hard_shell": "res://assets/art/v3_flagship/cards/v301_417_hard_shell.png",
		"insulation_tape": "res://assets/art/v3_flagship/cards/v301_417_field_patch.png",
		"forward_lunge": "res://assets/art/v3_flagship/cards/v301_417_rush_strike.png",
	}
	for cid: String in starter_pairs.keys():
		var expected_p: String = str(starter_pairs[cid])
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		_assert(ctex != null and ctex.resource_path == expected_p,
			"Starter card %s resolves to unified %s" % [cid, expected_p])

	# 3. DialogueBox actively displays 417 on left portrait slot across all 4 moods
	var dlg: PrologueDialogueBox = PrologueDialogueBox.new()
	root.add_child(dlg)
	await process_frame
	var mood_cases: Array[Dictionary] = [
		{ "text": "泊位闸锁已经解封，我们按航线出发。", "mood": "", "want_mood": "default", "want_path": ArtRegistry.HERO_417_STANDING_DEFAULT },
		{ "text": "迎战！全员稳住阵型，右臂义体已经蓄能！", "mood": "", "want_mood": "combat", "want_path": ArtRegistry.HERO_417_STANDING_COMBAT },
		{ "text": "这份加密坐标的读数为什么和旧航线对不上？", "mood": "", "want_mood": "thoughtful", "want_path": ArtRegistry.HERO_417_STANDING_THOUGHTFUL },
		{ "text": "右臂回路过载灼烧了……但我还能撑住。", "mood": "", "want_mood": "damaged", "want_path": ArtRegistry.HERO_417_STANDING_DAMAGED },
	]
	for mc: Dictionary in mood_cases:
		dlg.start_dialogue("test_417_mood", [{ "speaker": "417", "portrait_id": "417", "portrait_mood": str(mc["mood"]), "text": str(mc["text"]) }], [])
		_assert(dlg._left_portrait.visible and dlg._left_portrait.texture != null, "DialogueUI shows 417 left standing portrait for mood " + str(mc["want_mood"]))
		_assert(dlg.last_resolved_portrait_mood == str(mc["want_mood"]), "DialogueUI resolved mood == %s (got %s)" % [str(mc["want_mood"]), dlg.last_resolved_portrait_mood])
		_assert(dlg.last_resolved_portrait_path == str(mc["want_path"]), "DialogueUI resolved texture == %s (got %s)" % [str(mc["want_path"]), dlg.last_resolved_portrait_path])
	dlg.queue_free()

	# 4. Regional posture switching on ProloguePlayerController (hub vs planetary hazard)
	var pc: ProloguePlayerController = ProloguePlayerController.new()
	root.add_child(pc)
	await process_frame
	pc.apply_region_posture("p5_dock")
	_assert(pc.current_region_posture == "ship_hub" and pc.active_actor_texture_path == ArtRegistry.HERO_417_ACTOR_HUB,
		"PlayerController uses ship_hub actor_417_mature.png on p5_dock")
	pc.apply_region_posture("deep_ch01_a")
	_assert(pc.current_region_posture == "hazard_field" and pc.active_actor_texture_path == ArtRegistry.HERO_417_ACTOR_HAZARD,
		"PlayerController switches to hazard_field actor_417_hazard_field.png on deep_ch01_a")
	pc.queue_free()

	# 5. Full-cast mood inference sanity across all crew characters (ready for sibling Tracks B & C merge)
	_assert(PrologueTheme.infer_dialogue_mood("418", "欢迎回到 K-7 舰桥。", "p5_dock", 0, "", 1) == "calm", "418 calm in safe hub")
	_assert(PrologueTheme.infer_dialogue_mood("418", "警戒！前方有敌袭！", "deep_ch01_a", 0, "", 1) == "alert", "418 alert in hazard combat")
	_assert(PrologueTheme.infer_dialogue_mood("418", "名字簿上写着我们答应活下去的人。", "home_coast", 0, "", 14) == "emotional", "418 emotional in late chapter")
	_assert(PrologueTheme.infer_dialogue_mood("chen", "先喝口热茶。", "p5_dock", 0) == "default", "chen default in hub")
	_assert(PrologueTheme.infer_dialogue_mood("chen", "稳住！别退！", "deep_ch01_a", 0) == "grave", "chen grave in hazard")
	_assert(PrologueTheme.infer_dialogue_mood("toma", "引擎油路刚修好。", "p5_dock", 0) == "default", "toma default in hub")
	_assert(PrologueTheme.infer_dialogue_mood("toma", "舱壁破口了！", "deep_ch02_a", 0) == "brace", "toma brace in hazard")
	_assert(PrologueTheme.infer_dialogue_mood("ines", "今天配给充足。", "p5_dock", 0) == "stern", "ines stern on ration keyword")
	_assert(PrologueTheme.infer_dialogue_mood("miao", "生命体征有污染排异！", "deep_ch04_a", 1) == "urgent", "miao urgent on contamination")
	_assert(PrologueTheme.infer_dialogue_mood("seven", "检测到防火墙入侵！", "deep_ch06_a", 0) == "alert", "seven alert on hack breach")
	_assert(PrologueTheme.infer_dialogue_mood("linyan", "冰暴来了，迎击！", "proxima_term", 0) == "combat", "linyan combat in storm")
	await process_frame


# ---------------------------------------------------------------------------
# 10. Post-Naming Custom Hero/Companion Name Substitution & Villain 417/418 Exception
# ---------------------------------------------------------------------------

func _assert_no_leaked_default_or_serial(txt: String, label: String) -> void:
	for forbidden: String in ["417", "418", "江渡", "苏未晞", "苏昧晞"]:
		_assert(not txt.contains(forbidden), "%s must NOT contain '%s' after custom naming (got: %s)" % [label, forbidden, txt])


func _test_10_post_naming_custom_names_and_villain_exception() -> void:
	print("[10/10] Verifying post-naming custom names (凌霄 / 星澜) across all UIs + villain 417/418 exception...")
	var gd: GameData = DataLoader.load_all("res://data").get("data") as GameData
	ChapterCampaignDirector.inject_v3_content_into_game_data(gd)
	var pd: PrologueData = PrologueData.load_all("res://data/prologue").get("data") as PrologueData

	var ps: PrologueStateManager = root.get_node_or_null("/root/PrologueState") as PrologueStateManager
	var created_local_ps: bool = false
	if ps == null:
		ps = PrologueStateManager.new()
		ps.name = "PrologueState"
		root.add_child(ps)
		created_local_ps = true
	var orig_save_p: String = ps.save_path
	ps.save_path = "user://v301_custom_names_tmp.json"
	ps.new_game(99417)

	# Pre-naming: display names MUST be 417 / 418 and hardcoded 江渡/苏未晞/苏昧晞 must NOT leak
	_assert(not ps.has_named_characters(), "Pre-naming: has_named_characters() == false")
	_assert(ps.get_hero_display_name() == "417" and ps.get_companion_display_name() == "418", "Pre-naming display names == 417 / 418")
	var pre_fmt: String = ps.format_display_text("江渡和苏未晞（苏昧晞）正在检修。", "老陈")
	_assert(pre_fmt.contains("417") and pre_fmt.contains("418") and not pre_fmt.contains("江渡") and not pre_fmt.contains("苏未晞") and not pre_fmt.contains("苏昧晞"),
		"Pre-naming normalizes leaked default names to 417/418 (got: %s)" % pre_fmt)

	# Complete naming ceremony with custom player names: 凌霄 & 星澜
	ps.set_hero_name("凌霄")
	ps.set_guide_name("星澜")
	_assert(ps.has_named_characters(), "Post-naming: has_named_characters() == true")
	_assert(ps.get_hero_display_name() == "凌霄" and ps.get_companion_display_name() == "星澜", "Post-naming display names == 凌霄 / 星澜")

	# Numeric boundary safety guard: 1417 / 4170 / hero_417 must NEVER be corrupted!
	var tech_safe: String = ps.format_display_text("编号417、418号与江渡、苏未晞、苏昧晞读出 1417 赫兹与 4170 米（hero_417）", "老陈")
	_assert(tech_safe.contains("1417") and tech_safe.contains("4170") and tech_safe.contains("hero_417"),
		"Numeric/identifier boundaries preserved (got: %s)" % tech_safe)
	_assert(tech_safe.contains("凌霄") and tech_safe.contains("星澜") and not tech_safe.contains("编号417") and not tech_safe.contains("418号") and not tech_safe.contains("江渡") and not tech_safe.contains("苏未晞") and not tech_safe.contains("苏昧晞"),
		"All serial/default references substituted cleanly (got: %s)" % tech_safe)

	# 1. DialogueBox: Crew & protagonist lines substitute to 凌霄/星澜, while Villains (凡恩, 井主, 守巢者) KEEP 417/418!
	var dlg: PrologueDialogueBox = PrologueDialogueBox.new()
	root.add_child(dlg)
	await process_frame
	var nodes_mix: Array = [
		{ "speaker": "老陈", "text": "417 和 418（苏未晞 / 苏昧晞），快去检查江渡的引擎。" },
		{ "speaker": "凡恩", "text": "417，还有你身边的 418，回收名单从来不认什么名字。" },
		{ "speaker": "417", "text": "别再叫我 417，也别碰 418！" },
		{ "speaker": "井主", "text": "实验体 417 与 418，你们不过是旧账本上的两行编号。" },
		{ "speaker": "418", "text": "417，我们走！" },
		{ "speaker": "守巢者", "text": "417，418，未经授权禁止踏入迁徙门。" },
	]
	dlg.start_dialogue("test_custom_names_villain", nodes_mix, [{ "id": "go", "label": "让 417 和 418 突围" }])
	# Node 0: 老陈 (friendly crew -> 0 leaks)
	_assert(dlg._speaker_lbl.text == "老陈", "Crew speaker == 老陈")
	_assert_no_leaked_default_or_serial(dlg._full_text, "Crew dialogue body")
	_assert(dlg._full_text.contains("凌霄") and dlg._full_text.contains("星澜"), "Crew dialogue uses 凌霄 & 星澜")

	# Node 1: 凡恩 (villain -> PRESERVES 417 & 418!)
	dlg.advance_or_skip()
	_assert(dlg._speaker_lbl.text == "凡恩", "Villain speaker == 凡恩")
	_assert(dlg._full_text.contains("417") and dlg._full_text.contains("418"), "Villain 凡恩 coldly preserves 417/418 (got: %s)" % dlg._full_text)

	# Node 2: 417 replying to 凡恩 (own nameplate MUST be 凌霄, body substitutes to 凌霄/星澜!)
	dlg.advance_or_skip()
	_assert(dlg._speaker_lbl.text == "凌霄", "Protagonist reply nameplate in villain scene == 凌霄 (got: %s)" % dlg._speaker_lbl.text)
	_assert_no_leaked_default_or_serial(dlg._full_text, "Protagonist reply body")

	# Node 3: 井主 (villain -> PRESERVES 417 & 418!)
	dlg.advance_or_skip()
	_assert(dlg._full_text.contains("417") and dlg._full_text.contains("418"), "Villain 井主 coldly preserves 417/418")

	# Node 4: 418 replying (own nameplate MUST be 星澜, body uses 凌霄!)
	dlg.advance_or_skip()
	_assert(dlg._speaker_lbl.text == "星澜", "Companion reply nameplate in villain scene == 星澜 (got: %s)" % dlg._speaker_lbl.text)
	_assert_no_leaked_default_or_serial(dlg._full_text, "Companion reply body")

	# Node 5: 守巢者 (villain -> PRESERVES 417 & 418!) + choice button formatted to 凌霄 & 星澜!
	dlg.advance_or_skip()
	_assert(dlg._full_text.contains("417") and dlg._full_text.contains("418"), "Villain 守巢者 coldly preserves 417/418")
	var choice_btns: Array = dlg._choices_box.get_children()
	_assert(not choice_btns.is_empty(), "Choice button rendered")
	if not choice_btns.is_empty():
		var ctxt: String = (choice_btns[0] as Button).text
		_assert_no_leaked_default_or_serial(ctxt, "Dialogue choice button")
		_assert(ctxt.contains("凌霄") and ctxt.contains("星澜"), "Choice button uses 凌霄 & 星澜 (got: %s)" % ctxt)
	dlg.queue_free()

	# 2. BattleScreen HUD + UnitToken display "凌霄 · ..." (0 "417"!)
	var bs_packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	var bs: BattleScreen = bs_packed.instantiate() as BattleScreen
	root.add_child(bs)
	await process_frame
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var p_cards: Array = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])[0].get("cards", []) as Array
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 41791, p_cards, [], {
		"equipped_elements": ["thermal", "kinetic", "gravity"],
		"hero_display_name": ps.get_hero_display_name(),
	})
	bs.start_external_battle(eng, { "node_label": "自定义命名检验" })
	await process_frame
	_assert(bs._ui_player_name.text.begins_with("凌霄 · "), "BattleScreen top-left HUD displays '凌霄 · ...' (got: %s)" % bs._ui_player_name.text)
	_assert_no_leaked_default_or_serial(bs._ui_player_name.text, "BattleScreen player nameplate")
	bs.queue_free()

	# 3. PrologueHUD + PauseSettingsUI + SaveSlot summaries + NameInputModal ceremony
	var nm: PrologueNameInputModal = PrologueNameInputModal.new()
	root.add_child(nm)
	await process_frame
	var captured_roles: Dictionary = {}
	nm.name_confirmed.connect(func(r: String, fn: String) -> void: captured_roles[r] = fn)
	nm.open_for_role("hero", "江渡")
	nm._input.text = "凌霄"
	_assert(nm.submit() == "凌霄" and str(captured_roles.get("hero", "")) == "凌霄", "NameInputModal confirms custom hero name 凌霄")
	nm.open_for_role("guide", "苏未晞")
	nm._input.text = "星澜"
	_assert(nm.submit() == "星澜" and str(captured_roles.get("guide", "")) == "星澜", "NameInputModal confirms custom companion name 星澜")
	nm.queue_free()

	var hud_n: PrologueHud = PrologueHud.new()
	root.add_child(hud_n)
	await process_frame
	hud_n.sync_state(ps, "旧船坞", "与 418 汇合")
	hud_n.set_interact_prompt("与 418 交谈")
	_assert(hud_n._obj_lbl.text.contains("星澜") and not hud_n._obj_lbl.text.contains("418"), "PrologueHUD objective label uses 星澜 (got: %s)" % hud_n._obj_lbl.text)
	_assert(hud_n._interact_lbl.text.contains("星澜") and not hud_n._interact_lbl.text.contains("418"), "PrologueHUD interact prompt uses 星澜 (got: %s)" % hud_n._interact_lbl.text)
	_assert(hud_n._hp_status_lbl.text.begins_with("凌霄 生命"), "PrologueHUD HP label displays '凌霄 生命' (got: %s)" % hud_n._hp_status_lbl.text)
	_assert(hud_n._comm_name.text.begins_with("星澜"), "PrologueHUD comm label displays '星澜' (got: %s)" % hud_n._comm_name.text)
	hud_n.queue_free()

	var pause_n: ProloguePauseSettingsModal = ProloguePauseSettingsModal.new()
	root.add_child(pause_n)
	await process_frame
	pause_n.open_menu(ps, gd, true)
	_assert(pause_n._core_lbl.text.contains("主角：凌霄 · 同伴：星澜"), "PauseSettingsUI displays '主角：凌霄 · 同伴：星澜' (got: %s)" % pause_n._core_lbl.text)
	_assert_no_leaked_default_or_serial(pause_n._core_lbl.text, "PauseSettingsUI core label")
	pause_n.queue_free()

	ps.save_to_slot(1, "自定义命名验证")
	var slot1_sum: Dictionary = ps.get_slot_summary(1)
	_assert(str(slot1_sum.get("hero_name", "")) == "凌霄", "Save slot 1 summary hero_name == 凌霄 (got: %s)" % str(slot1_sum.get("hero_name", "")))
	for si: int in range(4):
		ps.delete_slot(si)

	# 4. ArmoryBackpackUI (Crew Dossier) + ClueBoardUI + ExpeditionDilemmaModal
	var arm: ArmoryBackpackUI = ArmoryBackpackUI.new()
	root.add_child(arm)
	await process_frame
	arm.open_armory(ps, pd, gd, "crew")
	var arm_texts: Array[String] = []
	var stack: Array[Node] = [arm._crew_grid]
	while not stack.is_empty():
		var cur_n: Node = stack.pop_back()
		if cur_n is Label:
			arm_texts.append((cur_n as Label).text)
		for ch_n: Node in cur_n.get_children():
			stack.append(ch_n)
	var arm_joined: String = "\n".join(arm_texts)
	_assert(arm_joined.contains("凌霄") and arm_joined.contains("星澜"), "ArmoryBackpackUI Crew Dossier shows 凌霄 & 星澜")
	_assert_no_leaked_default_or_serial(arm_joined, "ArmoryBackpackUI Crew Dossier")
	arm.queue_free()

	ps.add_clue("C01")
	var cb: PrologueClueBoard = PrologueClueBoard.new()
	root.add_child(cb)
	await process_frame
	cb.open_board(ps, pd, true)
	_assert_no_leaked_default_or_serial(cb._synthesis_lbl.text, "ClueBoard synthesis text")
	_assert_no_leaked_default_or_serial(cb._syn_hdr_lbl.text, "ClueBoard synthesis header")
	_assert_no_leaked_default_or_serial(cb._tutorial_banner_lbl.text, "ClueBoard tutorial banner")
	cb.queue_free()

	var dm: ExpeditionDilemmaModal = ExpeditionDilemmaModal.new()
	root.add_child(dm)
	await process_frame
	var ev_eng: ExpeditionEventEngine = ps.get_expedition_event_engine()
	dm.open_dilemma("evt_ch04_shrapnel_hull_choice", ev_eng, ps, gd, ps.get_wild_spawner())
	_assert_no_leaked_default_or_serial(dm._narrative_lbl.text, "ExpeditionDilemmaModal narrative")
	dm.queue_free()

	# 5. CrewCommissionUI (all 8 unified avatars incl. 312 + custom companion name) & GrandFinaleOverlay crew tabs
	var ccu: CrewCommissionUI = CrewCommissionUI.new()
	root.add_child(ccu)
	await process_frame
	ccu.open_commissions(ps, gd, 14)
	_assert(ccu.get_displayed_commission_count() == 8, "CrewCommissionUI displays all 8 crew commissions")
	_assert(str(CrewCommissionUI.CREW_PORTRAIT_MAP.get("v312", "")) == "312", "CrewCommissionUI binds v312 to 312 unified avatar")
	ccu.queue_free()

	var gfo: GrandFinaleOverlay = GrandFinaleOverlay.new()
	root.add_child(gfo)
	await process_frame
	gfo.open_finale(ps)
	_assert(gfo._crew_tabs[0].text == "凌霄" and gfo._crew_tabs[1].text == "星澜", "GrandFinaleOverlay crew tabs use custom names 凌霄 & 星澜")
	gfo.queue_free()

	ps.save_path = orig_save_p
	if created_local_ps:
		ps.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 11. Wave 3B Hard Gate: ALL 78 Maps Zero Procedural NPC Silhouettes + Mars Hazard Stance + Dilemma Toast Hide
# ---------------------------------------------------------------------------

func _test_11_all_78_maps_zero_npc_silhouettes_and_wave3b_fixes() -> void:
	print("[11/11] Instantiating ALL 78 maps -> asserting 0 procedural NPC/Player/Roaming silhouettes, Mars hazard stance & DilemmaModal toast hide...")

	# 1. Verify PrologueTheme.load_actor_texture() covers EVERY named crew/story/villain/townsfolk variant
	var required_variants: Array[String] = [
		"miao", "miaolan", "qi", "7", "seven", "ines", "toma", "thomas",
		"chen", "old_chen", "418", "suweixi", "417", "jiangdu",
		"linyan", "lin_yan", "312", "p312", "fann", "warden",
		"merchant", "guard", "survivor", "worker", "old_li", "child",
	]
	for vk: String in required_variants:
		var vtex: Texture2D = PrologueTheme.load_actor_texture(vk, "p5_dock")
		_assert(vtex != null, "PrologueTheme.load_actor_texture('%s') loads real painted Texture2D" % vk)

	# 2. Verify hub (p1..p6) vs planetary exterior hazard classification (Mars m1..m3, Venus v1..v2, CH03..CH13 surfaces)
	var hub_areas: Array[String] = ["p1_pipe", "p2_homes", "p3_bridge", "p4_market", "p5_dock", "p6_launch"]
	for ha: String in hub_areas:
		_assert(not PrologueTheme.is_hazard_field_area(ha), "Hub/ship deck %s uses calm upright hub stance" % ha)
		_assert(PrologueTheme.resolve_actor_texture_path("417", ha) == ArtRegistry.HERO_417_ACTOR_HUB, "%s -> 417 hub texture" % ha)
		_assert(PrologueTheme.resolve_actor_texture_path("418", ha) == "res://assets/art/v301_cast_a/actors/actor_418_mature.png", "%s -> 418 hub texture" % ha)

	var surface_areas: Array[String] = [
		"m1_utopia", "m2_valles", "m3_polar",
		"venus_cloud", "venus_anchor",
		"proxima_term", "tauceti_ring", "tauceti_surface", "teegarden_hot",
		"trappist_plain", "trappist_relay", "lhs_canyon", "lhs_mine",
		"toi700_night", "toi700_tower", "k218b_sea", "k186_coast",
		"k442_plateau", "k452_plain", "k452_well",
		"earth_return", "earth_tower", "earth_receiver",
	]
	for sa: String in surface_areas:
		_assert(PrologueTheme.is_hazard_field_area(sa), "Planetary exterior %s classified as hazard field" % sa)
		_assert(PrologueTheme.resolve_actor_texture_path("417", sa) == ArtRegistry.HERO_417_ACTOR_HAZARD, "%s -> 417 hazard field texture" % sa)
		_assert(PrologueTheme.resolve_actor_texture_path("418", sa) == "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "%s -> 418 hazard field texture" % sa)

	# 3. Instantiate ALL 78 maps (36 mainline + 14 wild + 28 deep) and assert 0 procedural silhouettes on every MapActor / Player / RoamingWildActor!
	var checked_maps: int = 0
	var checked_npc_actors: int = 0
	var checked_roaming_actors: int = 0
	var pc_check: ProloguePlayerController = ProloguePlayerController.new()
	root.add_child(pc_check)
	await process_frame

	var all_entries: Array[Dictionary] = []
	for aid_k: Variant in PrologueMain.AREA_SCENES.keys():
		all_entries.append({ "kind": "mainline", "id": str(aid_k), "scene": str(PrologueMain.AREA_SCENES[aid_k]) })
	var wild_sectors: Array[Dictionary] = WorldExpansionRegistry.get_all_sectors()
	for ws_d: Dictionary in wild_sectors:
		all_entries.append({ "kind": "wild", "id": str(ws_d.get("id", "")) })
	for deep_id: String in DeepCampaignSectorArea.get_all_deep_sector_ids():
		all_entries.append({ "kind": "deep", "id": deep_id })

	_assert(all_entries.size() == 78, "78-map zero-silhouette audit covers exact 78 maps (got %d)" % all_entries.size())

	for ent: Dictionary in all_entries:
		var aid: String = str(ent["id"])
		var kind: String = str(ent["kind"])
		var area_inst: PrologueAreaBase = null
		if kind == "mainline":
			var packed: PackedScene = load(str(ent["scene"])) as PackedScene
			_assert(packed != null, "78-map load: %s scene exists" % aid)
			if packed != null:
				area_inst = packed.instantiate() as PrologueAreaBase
		elif kind == "wild":
			area_inst = AreaWildExpedition.create_by_id(aid)
		else:
			area_inst = DeepCampaignSectorArea.create_by_id(aid)
		_assert(area_inst != null, "78-map instantiate: %s non-null" % aid)
		if area_inst == null:
			continue
		root.add_child(area_inst)
		area_inst.build_area()
		checked_maps += 1

		# Verify PlayerController loads real painted cutout texture on this map
		pc_check.apply_region_posture(aid)
		_assert(pc_check.is_using_mature_cutout() and pc_check.mature_sprite != null and pc_check.mature_sprite.texture != null,
			"Map %s: PlayerController uses real painted Texture2D (0 procedural silhouette)" % aid)

		# Verify EVERY MapActor in area.actors
		for act_k: Variant in area_inst.actors.keys():
			var ma: PrologueMapActor = area_inst.actors[act_k] as PrologueMapActor
			if ma == null:
				continue
			ma.apply_region_context(aid)
			_assert(not ma.is_using_procedural_silhouette(),
				"Map %s actor %s MUST NOT use procedural geometric silhouette fallback!" % [aid, str(act_k)])
			if ma.has_npc_visual():
				checked_npc_actors += 1
				var ntex: Texture2D = ma.get_active_npc_texture()
				_assert(ntex != null, "Map %s NPC actor %s has real painted Texture2D" % [aid, str(act_k)])
				if ma.marker_kind != "enemy":
					_assert(ma._using_mature_cutout and ma.active_mature_texture_path != "",
						"Map %s NPC %s uses painted v3.0.1/v3_flagship mature cutout (got '%s')" % [aid, str(act_k), ma.active_mature_texture_path])

		# Specific regression assertions on p5_dock (P5-04 catwalk NPC) and m1_utopia (K-7 doorway crew)
		if aid == "p5_dock":
			var p5_04: PrologueMapActor = area_inst.get_actor("P5-04")
			_assert(p5_04 != null and not p5_04.is_using_procedural_silhouette() and p5_04._using_mature_cutout and p5_04.get_active_npc_texture() != null,
				"p5_dock P5-04 upper catwalk NPC uses painted v3.0.1 cutout (%s)" % (p5_04.active_mature_texture_path if p5_04 != null else "null"))
		elif aid == "m1_utopia":
			var m1_418: PrologueMapActor = area_inst.get_actor("M1_418")
			var m1_chen: PrologueMapActor = area_inst.get_actor("M1_CHEN")
			var m1_seven: PrologueMapActor = area_inst.get_actor("M1-05")
			_assert(m1_418 != null and m1_418.active_mature_texture_path == "res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png",
				"m1_utopia M1_418 renders actor_418_hazard_field.png (NOT 417 red scarf, got %s)" % (m1_418.active_mature_texture_path if m1_418 != null else "null"))
			_assert(m1_chen != null and m1_chen.active_mature_texture_path == "res://assets/art/v301_cast_a/actors/actor_chen_mature.png",
				"m1_utopia M1_CHEN renders actor_chen_mature.png (got %s)" % (m1_chen.active_mature_texture_path if m1_chen != null else "null"))
			_assert(m1_seven != null and m1_seven.active_mature_texture_path == "res://assets/art/v301_cast_b/actors/actor_qi_mature.png",
				"m1_utopia M1-05 renders actor_qi_mature.png")
			if area_inst.nav_pathfinder != null and area_inst.nav_pathfinder.is_loaded():
				_assert(area_inst.nav_pathfinder.is_point_walkable(m1_418.position), "m1_utopia M1_418 stands on walkable Mars ground")
				_assert(area_inst.nav_pathfinder.is_point_walkable(m1_chen.position), "m1_utopia M1_CHEN stands on walkable Mars ground")

		# Verify every RoamingWildActor on wild & deep maps
		if area_inst.has_method("get_roaming_actors"):
			for ra_v: Variant in (area_inst.call("get_roaming_actors") as Array):
				var ra: RoamingWildActor = ra_v as RoamingWildActor
				if ra != null:
					checked_roaming_actors += 1
					_assert(ra._using_painted_sprite and ra._sprite != null and ra._sprite.texture != null,
						"Map %s RoamingWildActor %s uses painted Texture2D" % [aid, ra.actor_id])
		elif area_inst is DeepCampaignSectorArea:
			for ra_d: RoamingWildActor in (area_inst as DeepCampaignSectorArea).roaming_actors:
				if ra_d != null:
					checked_roaming_actors += 1
					_assert(ra_d._using_painted_sprite and ra_d._sprite != null and ra_d._sprite.texture != null,
						"Map %s DeepCampaignSectorArea RoamingWildActor %s uses painted Texture2D" % [aid, ra_d.actor_id])

		area_inst.queue_free()

	pc_check.queue_free()
	await process_frame
	_assert(checked_maps == 78, "Verified all 78/78 instantiated maps (%d)" % checked_maps)
	_assert(checked_npc_actors >= 83, "Audited all %d NPC/enemy actors across 78 maps with 0 procedural silhouettes" % checked_npc_actors)
	_assert(checked_roaming_actors >= 42, "Audited all %d roaming wild actors with painted textures" % checked_roaming_actors)

	# 4. Live ExpeditionDilemmaModal open/close hides & restores bottom-left HUD toast/autosave pills
	var main_d: PrologueMain = PrologueMain.new()
	root.add_child(main_d)
	await process_frame
	await process_frame
	var orig_sp_d: String = main_d.p_state.save_path
	main_d.p_state.save_path = "user://v3_wave3b_dilemma_pill_tmp.json"
	main_d._prep_v3_showcase_state()
	main_d._enter_gameplay_area("deep_ch04_a", "start")
	main_d.hud.show_toast("补充记录：测试抉择遮罩", 6.0)
	main_d.hud.show_autosave_badge()
	await process_frame
	_assert(main_d.hud._toast_pill.visible and main_d.hud._save_pill.visible, "P2-1: Toast & autosave pills visible before ExpeditionDilemmaModal opens")
	var ev_eng_d: ExpeditionEventEngine = main_d.p_state.get_expedition_event_engine()
	var opened_d: bool = main_d.dilemma_modal.open_dilemma("evt_ch04_shrapnel_hull_choice", ev_eng_d, main_d.p_state, main_d.gd, main_d.p_state.get_wild_spawner())
	_assert(opened_d, "P2-1: ExpeditionDilemmaModal opened live")
	await process_frame
	await process_frame
	_assert(not main_d.hud._toast_pill.visible and not main_d.hud._save_pill.visible, "P2-1: Toast & autosave pills hidden while ExpeditionDilemmaModal is visible")
	main_d.dilemma_modal.close_modal()
	await process_frame
	await process_frame
	_assert(main_d.hud._toast_pill.visible and main_d.hud._save_pill.visible, "P2-1: Toast & autosave pills restored after ExpeditionDilemmaModal closes")
	for si_d: int in range(4):
		main_d.p_state.delete_slot(si_d)
	main_d.p_state.save_path = orig_sp_d
	main_d.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 12. v3.0.2 Grounded Combat Across All 29 Backdrops + Default Grid-Less Hover UX
# ---------------------------------------------------------------------------

func _test_12_v302_grounded_combat_and_hover_grid() -> void:
	print("[12/12] Verifying v3.0.2 29-backdrop physical floor calibration, 0.0px boot-sole grounding, default grid-less combat & hover range UX...")
	var orig_grid_mode: String = GameSettingsV3.battle_grid_mode
	GameSettingsV3.battle_grid_mode = "smart_hover"

	# 1. All 29 registered battle backdrops pass strict physical floor perspective & guardrail clearance invariants
	var floor_keys: Array[String] = ArtRegistry.get_all_backdrop_floor_keys()
	_assert(floor_keys.size() == 29, "ArtRegistry.BACKDROP_FLOOR_META calibrates all 29 battle backdrops (got %d)" % floor_keys.size())
	for fk: String in floor_keys:
		var fm: Dictionary = ArtRegistry.get_backdrop_floor_meta(fk)
		var y_back: float = float(fm.get("floor_y_back", 0.0))
		var y_front: float = float(fm.get("floor_y_front", 0.0))
		var curb_y: float = float(fm.get("rail_curb_y", 0.0))
		var is_rail: bool = bool(fm.get("is_rail_deck", false))
		_assert(y_back >= curb_y + 18.0, "Backdrop %s: Row 0 floor_y_back (%.1f) >= curb_y+18 (%.1f)" % [fk, y_back, curb_y + 18.0])
		if is_rail:
			_assert(y_back >= 565.0, "Rail-deck %s: Row 0 floor_y_back (%.1f) >= 565.0" % [fk, y_back])
		_assert(y_front >= 690.0 and y_front <= 735.0, "Backdrop %s: Row 2 floor_y_front (%.1f) inside [690, 735]" % [fk, y_front])
		_assert(float(fm.get("floor_x_left_front", 9999.0)) < float(fm.get("floor_x_left_back", 0.0)), "Backdrop %s: valid left 1-point perspective trapezoid" % fk)
		_assert(float(fm.get("floor_x_right_front", 0.0)) > float(fm.get("floor_x_right_back", 9999.0)), "Backdrop %s: valid right 1-point perspective trapezoid" % fk)

	# 2. Exact boot-sole foot_row_norm for hero_417_battle_v3 & all 14 Wardens (0.0px air gap!)
	var hero_m: Dictionary = ArtRegistry.get_unit_meta("player", "417")
	_assert(absf(float(hero_m.get("foot_row_norm", 0.0)) - 0.9678) < 0.002, "hero_417_battle_v3 exact foot_row_norm == 0.9678 (got %.4f)" % float(hero_m.get("foot_row_norm", 0.0)))
	for wid_k: Variant in ArtRegistry.V3_WARDEN_UNIT_PATHS.keys():
		var wm: Dictionary = ArtRegistry.get_unit_meta("enemy", str(wid_k))
		var fn: float = float(wm.get("foot_row_norm", 0.0))
		_assert(fn >= 0.960 and fn <= 0.975, "Warden %s exact foot_row_norm in [0.960, 0.975] (got %.4f)" % [str(wid_k), fn])

	# 3. Live BattleScreen: default grid_overlay_alpha == 0.0, enemy hover -> 1.0, unhover -> 0.0, move-card hover -> 1.0 -> 0.0, 0.0px token boot gap
	var gd: GameData = DataLoader.load_all("res://data").get("data") as GameData
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var bs_packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)
	var bs: BattleScreen = bs_packed.instantiate() as BattleScreen
	vp.add_child(bs)
	await process_frame
	var p_cards_raw: Array = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])[0].get("cards", []) as Array
	var p_cards: Array = []
	for pc_v: Variant in p_cards_raw:
		p_cards.append({ "card_id": str(pc_v), "mutations": [] })
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 417302, p_cards, [], {
		"equipped_elements": ["thermal", "kinetic", "gravity"],
		"backdrop_override": ArtRegistry.V3_BATTLE_DECK_REACTOR,
	})
	bs.prepare_external_mode(true)
	bs.start_external_battle(eng, { "node_label": "v302_grounding_check" })
	await process_frame
	await process_frame

	var stg: BattleStage = bs._stage
	_assert(is_equal_approx(stg.grid_overlay_alpha, 0.0) and not stg.is_grid_overlay_visible(), "v3.0.2 Default battle state hides 6x3 grid (grid_overlay_alpha == 0.0)")

	# Boot-sole landing check on player & enemy tokens (0.0px vertical air gap!)
	var p_tok: UnitToken = stg.get_token_for_tile(eng.state.player_tile)
	_assert(p_tok != null, "Player 417 UnitToken exists")
	if p_tok != null:
		var boot_gap: float = absf(p_tok.get_boot_sole_local_y() - p_tok.get_foot_contact_local_y())
		_assert(boot_gap < 0.5, "Player 417 boot-sole air gap < 0.5px (got %.3fpx)" % boot_gap)

	# Hovering Enemy #0 raises grid_overlay_alpha > 0.9 & highlights that enemy's attack tiles; unhover returns to 0.0
	var hov_uid: int = stg.set_hovered_enemy_by_index(0, true)
	_assert(hov_uid >= 0 and stg.get_hovered_enemy_uid() == hov_uid, "Hovering Enemy #0 sets hovered_enemy_uid")
	_assert(stg.grid_overlay_alpha > 0.9 and stg.is_grid_overlay_visible(), "Hovering Enemy #0 raises grid_overlay_alpha > 0.9")
	_assert(not stg.get_hovered_enemy_attack_tiles().is_empty(), "Hovering Enemy #0 populates its attack range tiles")
	stg.clear_external_hovered_enemy(true)
	_assert(is_equal_approx(stg.grid_overlay_alpha, 0.0) and stg.get_hovered_enemy_uid() == -1, "Unhovering Enemy #0 returns grid_overlay_alpha to 0.0")

	# Hovering a movement card previews movement tiles and clears back to 0.0 on exit
	eng.state.hand.clear()
	var mv_ci: CardInstance = eng._create_card_instance("phase_blink", [], eng.state.hand)
	bs.refresh_all(false)
	bs.preview_hand_card_on_stage(mv_ci.instance_id, true)
	_assert(stg.grid_overlay_alpha > 0.9, "Hovering movement card (phase_blink) projects movement preview tiles (alpha > 0.9)")
	bs.preview_hand_card_on_stage(mv_ci.instance_id, false)
	_assert(is_equal_approx(stg.grid_overlay_alpha, 0.0), "Unhovering movement card fades grid_overlay_alpha back to 0.0")

	# Accessibility setting toggle: always_visible <-> smart_hover
	GameSettingsV3.battle_grid_mode = "always_visible"
	stg.refresh_grid_visibility(true)
	_assert(stg.grid_overlay_alpha > 0.9, "Settings battle_grid_mode='always_visible' keeps tactical grid visible")
	GameSettingsV3.battle_grid_mode = "smart_hover"
	stg.refresh_grid_visibility(true)
	_assert(is_equal_approx(stg.grid_overlay_alpha, 0.0), "Settings battle_grid_mode='smart_hover' restores clean grid-less battlefield")

	vp.queue_free()
	GameSettingsV3.battle_grid_mode = orig_grid_mode
	await process_frame

	# 4. v3.0.2 Wave 2B MANDATORY REGRESSION: 100.0% of ALL enemies in data/enemies.json (base + campaign_v3_enemies),
	#    ALL obstacles in data/tiles.json & ALL summons in data/cards.json resolve valid >=64x64 painted textures & avatars!
	var en_doc_all: Dictionary = _read_json("res://data/enemies.json")
	var total_enemies_checked: int = 0
	for list_k: String in ["enemies", "campaign_v3_enemies"]:
		for e_entry_v: Variant in (en_doc_all.get(list_k, []) as Array):
			var e_entry: Dictionary = e_entry_v as Dictionary
			var eid_chk: String = str(e_entry.get("id", ""))
			_assert(eid_chk != "", "enemies.json [%s] entry has non-empty id" % list_k)
			var etex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid_chk)
			_assert(etex != null and etex.get_width() >= 64 and etex.get_height() >= 64,
				"Enemy %s (%s) resolves valid >=64x64 painted texture via ArtRegistry.get_unit_texture()" % [eid_chk, str(e_entry.get("name", ""))])
			var eav: Texture2D = ArtRegistry.get_unit_avatar("enemy", eid_chk)
			_assert(eav != null and eav.get_width() >= 64 and eav.get_height() >= 64,
				"Enemy %s (%s) resolves valid >=64x64 Enemy HUD avatar via ArtRegistry.get_unit_avatar()" % [eid_chk, str(e_entry.get("name", ""))])
			var emeta: Dictionary = ArtRegistry.get_unit_meta("enemy", eid_chk)
			var efn: float = float(emeta.get("foot_row_norm", 0.0))
			_assert(efn >= 0.95 and efn <= 1.0, "Enemy %s exact foot_row_norm in [0.95, 1.0] (got %.4f)" % [eid_chk, efn])
			total_enemies_checked += 1
	_assert(total_enemies_checked >= 94, "Audited 100%% of all enemies in data/enemies.json (%d >= 94)" % total_enemies_checked)

	var tiles_doc_all: Dictionary = _read_json("res://data/tiles.json")
	for obs_v: Variant in (tiles_doc_all.get("obstacles", []) as Array):
		var oid_chk: String = str((obs_v as Dictionary).get("id", ""))
		var otex: Texture2D = ArtRegistry.get_unit_texture("obstacle", oid_chk)
		_assert(otex != null and otex.get_width() >= 64 and otex.get_height() >= 64, "Obstacle %s resolves valid >=64x64 painted texture" % oid_chk)

	var cards_doc_all: Dictionary = _read_json("res://data/cards.json")
	var seen_summons: Dictionary = {}
	for c_raw_s: Variant in (cards_doc_all.get("cards", []) as Array):
		for op_s: Variant in ((c_raw_s as Dictionary).get("ops", []) as Array):
			var od_s: Dictionary = op_s as Dictionary
			var sid_s: String = str(od_s.get("summon_id", ""))
			if sid_s != "":
				seen_summons[sid_s] = true
	for sid_k: Variant in seen_summons.keys():
		var stex: Texture2D = ArtRegistry.get_unit_texture("summon", str(sid_k))
		_assert(stex != null and stex.get_width() >= 64 and stex.get_height() >= 64, "Summon %s resolves valid >=64x64 painted texture" % str(sid_k))

	# 5. v3.0.2 Wave 2B: Verify 2nd-enemy sprites in v3_ch01_subboss (裂谷迫击炮), v3_ch08_subboss (晶峡折射炮),
	#    v3_ch12_subboss (深空净除机) render non-null & 0.0px grounded + centered 危 centroid pills + Mulligan button
	#    docked cleanly above End Turn with 0 overlap against floor tiles, End Turn, or 10-card FannedHand at 720p & 1080p!
	ChapterCampaignDirector.inject_v3_content_into_game_data(gd)
	for v3_enc_chk: String in ["v3_ch01_subboss", "v3_ch08_subboss", "v3_ch12_subboss"]:
		var vp_v3: SubViewport = SubViewport.new()
		vp_v3.size = Vector2i(1280, 720)
		root.add_child(vp_v3)
		var bs_v3: BattleScreen = bs_packed.instantiate() as BattleScreen
		vp_v3.add_child(bs_v3)
		await process_frame
		var eng_v3: BattleEngine = BattleEngine.create_battle(gd, v3_enc_chk, "furnace", 417309, p_cards, [], {
			"equipped_elements": ["thermal", "kinetic", "gravity"],
			"backdrop_override": ArtRegistry.V3_BATTLE_DECK_REACTOR,
		})
		bs_v3.prepare_external_mode(true)
		bs_v3.start_external_battle(eng_v3, { "node_label": v3_enc_chk })
		await process_frame
		await process_frame
		var alive_v3: Array[Dictionary] = eng_v3.state.get_alive_enemies()
		_assert(alive_v3.size() >= 2, "%s spawns >= 2 enemies (%d)" % [v3_enc_chk, alive_v3.size()])
		for ae_v3: Dictionary in alive_v3:
			var etok_v3: UnitToken = bs_v3._stage.get_token_for_tile(int(ae_v3.get("tile", 0)))
			_assert(etok_v3 != null and etok_v3.get_sprite_texture() != null,
				"%s enemy %s renders non-null UnitToken sprite on stage" % [v3_enc_chk, str(ae_v3.get("enemy_id", ""))])
			if etok_v3 != null:
				var egap: float = absf(etok_v3.get_boot_sole_local_y() - etok_v3.get_foot_contact_local_y())
				_assert(egap < 0.5, "%s enemy %s grounded < 0.5px (got %.3fpx)" % [v3_enc_chk, str(ae_v3.get("enemy_id", "")), egap])
		vp_v3.queue_free()
		await process_frame

	for vp_mul_sz: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var vp_m: SubViewport = SubViewport.new()
		vp_m.size = vp_mul_sz
		root.add_child(vp_m)
		var bs_m: BattleScreen = bs_packed.instantiate() as BattleScreen
		vp_m.add_child(bs_m)
		await process_frame
		var eng_m: BattleEngine = BattleEngine.create_battle(gd, "v3_ch01_subboss", "furnace", 417310, p_cards, [], {
			"equipped_elements": ["thermal", "kinetic", "gravity"],
			"backdrop_override": ArtRegistry.V3_BATTLE_DECK_REACTOR,
		})
		bs_m.prepare_external_mode(true)
		bs_m.start_external_battle(eng_m, { "node_label": "mulligan_dock_audit" })
		# Fill hand to max 10 cards on Turn 1 before playing any card to stress-test FannedHand vs Mulligan button!
		while eng_m.state.hand.size() < 10:
			eng_m._create_card_instance("pulse", [], eng_m.state.hand)
		bs_m.refresh_all(false)
		await process_frame
		await process_frame
		var stg_m: BattleStage = bs_m._stage
		# Verify all 18 tile hazard pills are centered at exact 4-corner perspective centroid
		for ti_m: int in range(BattleStage.GRID_SIZE):
			var q_m: PackedVector2Array = stg_m.get_tile_quad(ti_m)
			var cent_m: Vector2 = (q_m[0] + q_m[1] + q_m[2] + q_m[3]) * 0.25
			var pill_m: Rect2 = stg_m.get_tile_hazard_pill_rect(ti_m)
			_assert(pill_m.get_center().distance_to(cent_m) < 0.5,
				"Wave2B (%s): tile %d 危 pill centered at 4-corner centroid (err=%.2fpx)" % [str(vp_mul_sz), ti_m, pill_m.get_center().distance_to(cent_m)])
		# Verify Turn-1 Mulligan button sits cleanly above End Turn with 0 overlap against End Turn, 10-card FannedHand, or ANY floor tile
		_assert(bs_m._mulligan_btn.visible, "Wave2B (%s): Turn-1 Mulligan button visible" % str(vp_mul_sz))
		var mul_r: Rect2 = bs_m._mulligan_btn.get_global_rect()
		var end_r: Rect2 = bs_m._end_turn_btn.get_global_rect()
		var hand_r: Rect2 = bs_m._hand.get_global_rect()
		_assert(mul_r.position.x >= 0.0 and mul_r.end.x <= float(vp_mul_sz.x) and mul_r.position.y >= 0.0 and mul_r.end.y <= float(vp_mul_sz.y),
			"Wave2B (%s): Mulligan button inside viewport %s" % [str(vp_mul_sz), str(mul_r)])
		_assert(not mul_r.intersects(end_r) and mul_r.end.y <= end_r.position.y,
			"Wave2B (%s): Mulligan button (%s) sits cleanly above End Turn (%s)" % [str(vp_mul_sz), str(mul_r), str(end_r)])
		_assert(not mul_r.intersects(hand_r),
			"Wave2B (%s): Mulligan button (%s) has 0 overlap with 10-card FannedHand (%s)" % [str(vp_mul_sz), str(mul_r), str(hand_r)])
		for ti_f: int in range(BattleStage.GRID_SIZE):
			var tr_f: Rect2 = stg_m.get_tile_rect(ti_f)
			var tr_g: Rect2 = Rect2(stg_m.global_position + tr_f.position, tr_f.size)
			_assert(not mul_r.intersects(tr_g),
				"Wave2B (%s): Mulligan button (%s) has 0 overlap with floor tile %d (%s)" % [str(vp_mul_sz), str(mul_r), ti_f, str(tr_g)])
		vp_m.queue_free()
		await process_frame
