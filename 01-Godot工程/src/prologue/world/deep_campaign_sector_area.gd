class_name DeepCampaignSectorArea
extends PrologueAreaBase

## v3.0 14-Hour Deep-Sector Exploration Map (28 Playable Maps: Stage A & Stage B for CH01-CH14).
## - CH00 Prologue remains completely untouched as the crisp tutorial chapter.
## - Each Deep-Sector map is a full-screen 1920x1080 3/4 top-down walkable exploration sector
##   with calibrated NavMesh masks in data/nav_masks.json (zero sky/void walking, 100% A* reachability).
## - Stage A: 3-4 tactical vanguard/ambush encounters + 1 Hard-Sci-Fi Expedition Dilemma Terminal +
##   1 visible patrolling RoamingWildActor + Return Hub Portal + Forward Stage B Gate.
## - Stage B: 1 Hard-Sci-Fi Expedition Dilemma Terminal + Supply/Merchant Beacon +
##   Chapter Sub-Boss Warden Arena Hotspot (14 unique Sub-Bosses) + Forward Chapter Boss Gate.

signal deep_encounter_requested(chapter_num: int, stage_key: String, encounter_id: String, meta: Dictionary)
signal deep_dilemma_requested(chapter_num: int, event_id: String, meta: Dictionary)
signal deep_subboss_requested(chapter_num: int, encounter_id: String, sub_boss_enemy_id: String, meta: Dictionary)

const BG_MARS_FOUNDRY: String = "res://assets/art/v3_expansion/maps/deep_mars_foundry_explore.png"
const BG_VENUS_CONDENSER: String = "res://assets/art/v3_expansion/maps/deep_venus_condenser_explore.png"
const BG_TOI700_SANCTUM: String = "res://assets/art/v3_expansion/maps/deep_toi700_violet_sanctum_explore.png"
const BG_INDUSTRIAL_RUIN: String = "res://assets/art/v3_flagship/maps/deep_sector_industrial_ruin_explore.png"
const BG_CRYSTALLINE_ABYSS: String = "res://assets/art/v3_flagship/maps/deep_sector_crystalline_abyss_explore.png"

const CHAPTER_ROUTING: Dictionary = {
	1: { "planet_id": "mars", "hub_area": "m1_utopia", "boss_area": "m3_polar", "wild_area": "mars_wild", "bg_v3": BG_MARS_FOUNDRY, "tint": Color(1.0, 0.86, 0.76, 1.0), "particle": "warm_dust" },
	2: { "planet_id": "venus", "hub_area": "venus_cloud", "boss_area": "venus_anchor", "wild_area": "venus_wild", "bg_v3": BG_VENUS_CONDENSER, "tint": Color(1.0, 0.90, 0.72, 1.0), "particle": "steam" },
	3: { "planet_id": "proxima_b", "hub_area": "proxima_term", "boss_area": "proxima_base", "wild_area": "proxima_wild", "bg_v3": BG_VENUS_CONDENSER, "tint": Color(1.0, 0.82, 0.74, 1.0), "particle": "sparks" },
	4: { "planet_id": "tau_ceti_e", "hub_area": "tauceti_ring", "boss_area": "tauceti_surface", "wild_area": "tauceti_wild", "bg_v3": BG_INDUSTRIAL_RUIN, "tint": Color(0.84, 0.90, 1.0, 1.0), "particle": "dust" },
	5: { "planet_id": "teegarden_b", "hub_area": "teegarden_hot", "boss_area": "teegarden_station", "wild_area": "teegarden_wild", "bg_v3": BG_VENUS_CONDENSER, "tint": Color(1.0, 0.78, 0.66, 1.0), "particle": "sparks" },
	6: { "planet_id": "trappist_1e", "hub_area": "trappist_plain", "boss_area": "trappist_relay", "wild_area": "trappist_wild", "bg_v3": BG_INDUSTRIAL_RUIN, "tint": Color(0.76, 0.90, 1.0, 1.0), "particle": "wind" },
	7: { "planet_id": "lhs_1140_b", "hub_area": "lhs_canyon", "boss_area": "lhs_mine", "wild_area": "lhs_wild", "bg_v3": BG_MARS_FOUNDRY, "tint": Color(0.82, 0.86, 0.96, 1.0), "particle": "slow_dust" },
	8: { "planet_id": "toi_700_d", "hub_area": "toi700_night", "boss_area": "toi700_tower", "wild_area": "toi700_wild", "bg_v3": BG_TOI700_SANCTUM, "tint": Color(1.0, 0.86, 1.0, 1.0), "particle": "pink_crystal_spores" },
	9: { "planet_id": "k2_18b", "hub_area": "k218b_sea", "boss_area": "k218b_lab", "wild_area": "k218b_wild", "bg_v3": BG_CRYSTALLINE_ABYSS, "tint": Color(0.74, 0.94, 1.0, 1.0), "particle": "mist" },
	10: { "planet_id": "kepler_186f", "hub_area": "k186_coast", "boss_area": "k186_station", "wild_area": "k186_wild", "bg_v3": BG_CRYSTALLINE_ABYSS, "tint": Color(0.86, 0.90, 1.0, 1.0), "particle": "wind" },
	11: { "planet_id": "kepler_442b", "hub_area": "k442_plateau", "boss_area": "k442_observatory", "wild_area": "k442_wild", "bg_v3": BG_CRYSTALLINE_ABYSS, "tint": Color(0.94, 0.84, 1.0, 1.0), "particle": "pink_crystal_spores" },
	12: { "planet_id": "kepler_452b", "hub_area": "k452_plain", "boss_area": "k452_well", "wild_area": "k452_wild", "bg_v3": BG_MARS_FOUNDRY, "tint": Color(0.96, 0.90, 0.78, 1.0), "particle": "dust" },
	13: { "planet_id": "earth", "hub_area": "earth_return", "boss_area": "earth_receiver", "wild_area": "earth_wild", "bg_v3": BG_INDUSTRIAL_RUIN, "tint": Color(0.82, 0.92, 0.98, 1.0), "particle": "sparks" },
	14: { "planet_id": "guichao", "hub_area": "home_coast", "boss_area": "home_tower", "wild_area": "guichao_wild", "bg_v3": BG_CRYSTALLINE_ABYSS, "tint": Color(0.86, 1.0, 0.94, 1.0), "particle": "slow_dust" },
}

var chapter_num: int = 1
var stage_key: String = "a" # "a" | "b"
var planet_id: String = "mars"
var chapter_def: Dictionary = {}
var routing_def: Dictionary = {}
var roaming_actors: Array[RoamingWildActor] = []

var _encounter_hotspots: Array[Dictionary] = []
var _dilemma_event_id: String = ""
var _subboss_encounter_id: String = ""
var _subboss_enemy_id: String = ""
var _overlay_layer: Node2D = null


static func make_area_id(p_chapter_num: int, p_stage_key: String) -> String:
	var sk: String = "b" if p_stage_key.to_lower() == "b" else "a"
	return "deep_ch%02d_%s" % [clampi(p_chapter_num, 1, 14), sk]


static func get_all_deep_sector_ids() -> Array[String]:
	var out: Array[String] = []
	for ch: int in range(1, 15):
		out.append(make_area_id(ch, "a"))
		out.append(make_area_id(ch, "b"))
	return out


static func parse_deep_sector_id(aid: String) -> Dictionary:
	if not aid.begins_with("deep_ch"):
		return { "ok": false }
	var parts: PackedStringArray = aid.split("_")
	if parts.size() != 3:
		return { "ok": false }
	var ch_str: String = parts[1].replace("ch", "")
	if not ch_str.is_valid_int():
		return { "ok": false }
	var ch_n: int = int(ch_str)
	var sk: String = parts[2].to_lower()
	if ch_n < 1 or ch_n > 14 or (sk != "a" and sk != "b"):
		return { "ok": false }
	return { "ok": true, "chapter_num": ch_n, "stage_key": sk }


static func is_deep_sector_id(aid: String) -> bool:
	return bool(parse_deep_sector_id(aid).get("ok", false))


static func get_chapter_routing(p_chapter_num: int) -> Dictionary:
	if CHAPTER_ROUTING.has(p_chapter_num):
		return (CHAPTER_ROUTING[p_chapter_num] as Dictionary).duplicate(true)
	return (CHAPTER_ROUTING[1] as Dictionary).duplicate(true)


static func get_chapter_num_for_hub(hub_area_id: String) -> int:
	for ch_k: Variant in CHAPTER_ROUTING.keys():
		var rd: Dictionary = CHAPTER_ROUTING[ch_k] as Dictionary
		if str(rd.get("hub_area", "")) == hub_area_id:
			return int(ch_k)
	return 0


static func create_by_id(aid: String) -> DeepCampaignSectorArea:
	var parsed: Dictionary = parse_deep_sector_id(aid)
	var area: DeepCampaignSectorArea = DeepCampaignSectorArea.new()
	if bool(parsed.get("ok", false)):
		area.configure(int(parsed["chapter_num"]), str(parsed["stage_key"]))
	else:
		area.configure(1, "a")
	return area


func configure(p_chapter_num: int, p_stage_key: String = "a") -> void:
	chapter_num = clampi(p_chapter_num, 1, 14)
	stage_key = "b" if p_stage_key.to_lower() == "b" else "a"
	area_id = make_area_id(chapter_num, stage_key)
	routing_def = get_chapter_routing(chapter_num)
	planet_id = str(routing_def.get("planet_id", "mars"))
	chapter_def = ChapterCampaignDirector.get_chapter(chapter_num)


func get_display_title() -> String:
	if chapter_def.is_empty():
		chapter_def = ChapterCampaignDirector.get_chapter(chapter_num)
	var st_d: Dictionary = chapter_def.get("stage_b" if stage_key == "b" else "stage_a", {}) as Dictionary
	var ch_title: String = str(chapter_def.get("title", "CH%02d 纵深战区" % chapter_num))
	var st_title: String = str(st_d.get("title", "纵深区"))
	return "%s · %s" % [ch_title, st_title]


func _configure_area_meta() -> void:
	if area_id == "":
		configure(chapter_num, stage_key)
	if chapter_def.is_empty():
		chapter_def = ChapterCampaignDirector.get_chapter(chapter_num)
	routing_def = get_chapter_routing(chapter_num)
	planet_id = str(routing_def.get("planet_id", "mars"))
	map_width = 1920.0
	map_height = 1080.0

	var pref_bg: String = str(routing_def.get("bg_v3", BG_INDUSTRIAL_RUIN))
	var hub_a: String = str(routing_def.get("hub_area", "m1_utopia"))
	var fall_bg: String = "res://assets/prologue/map/%s/background.png" % hub_a
	bg_path = pref_bg
	bg_fallback_path = fall_bg
	bg_fallback_tint = routing_def.get("tint", Color(0.86, 0.90, 0.98, 1.0)) as Color
	particle_mode = str(routing_def.get("particle", "dust"))
	primary_light_pos = Vector2(960.0, 420.0)
	primary_light_color = Color(bg_fallback_tint.r, bg_fallback_tint.g, bg_fallback_tint.b, 0.24)
	primary_light_radius = 560.0

	register_spawn("start", Vector2(240.0, 640.0))
	register_spawn("from_hub", Vector2(240.0, 640.0))
	register_spawn("from_stage_a", Vector2(240.0, 640.0))
	register_spawn("from_stage_b", Vector2(1620.0, 640.0))


func build_area() -> void:
	var already_built: bool = _built
	super.build_area()
	if already_built and _overlay_layer != null:
		return
	if bg_sprite != null and bg_sprite.texture != null:
		var tsz: Vector2 = bg_sprite.texture.get_size()
		if tsz.x > 0.0 and tsz.y > 0.0:
			bg_sprite.scale = Vector2(map_width / tsz.x, map_height / tsz.y)
	if _overlay_layer == null:
		_overlay_layer = Node2D.new()
		_overlay_layer.name = "DeepSectorTacticalOverlay"
		_overlay_layer.z_index = -7
		_overlay_layer.draw.connect(_draw_tactical_floor_guides)
		add_child(_overlay_layer)
	_overlay_layer.queue_redraw()
	_spawn_exterior_roaming_pack()


func _build_area_collisions() -> void:
	# Clean 3/4 top-down walkable arena (y = 330..940, x = 110..1810) with 0 sky-walking
	add_wall_rect(Rect2(0.0, 0.0, map_width, 320.0))
	add_wall_rect(Rect2(0.0, 955.0, map_width, 125.0))
	add_wall_rect(Rect2(0.0, 320.0, 96.0, 635.0))
	add_wall_rect(Rect2(1824.0, 320.0, 96.0, 635.0))
	# Two tactical cover outcrops with wide >= 220px corridors on every side
	if stage_key == "a":
		add_wall_polygon(PackedVector2Array([
			Vector2(680.0, 560.0), Vector2(790.0, 550.0), Vector2(810.0, 630.0), Vector2(695.0, 645.0),
		]))
		add_wall_polygon(PackedVector2Array([
			Vector2(1140.0, 680.0), Vector2(1260.0, 670.0), Vector2(1275.0, 755.0), Vector2(1150.0, 765.0),
		]))
	else:
		add_wall_polygon(PackedVector2Array([
			Vector2(690.0, 480.0), Vector2(800.0, 475.0), Vector2(810.0, 550.0), Vector2(700.0, 560.0),
		]))
		add_wall_polygon(PackedVector2Array([
			Vector2(1060.0, 760.0), Vector2(1180.0, 755.0), Vector2(1195.0, 830.0), Vector2(1070.0, 840.0),
		]))


func _build_area_entities() -> void:
	_encounter_hotspots.clear()
	_dilemma_event_id = ""
	_subboss_encounter_id = ""
	_subboss_enemy_id = ""

	var hub_area: String = str(routing_def.get("hub_area", "m1_utopia"))
	var boss_area: String = str(routing_def.get("boss_area", "m3_polar"))
	var dilemmas: Array = chapter_def.get("dilemma_events", []) as Array

	if stage_key == "a":
		var st_a: Dictionary = chapter_def.get("stage_a", {}) as Dictionary
		# 1. Return Portal to Chapter Main Hub
		var ret_pos: Vector2 = Vector2(165.0, 640.0)
		var ret_act: PrologueMapActor = PrologueMapActor.new()
		ret_act.setup_marker_only("DEEP_RETURN", "exit", "返回主战区")
		add_actor("DEEP_RETURN", ret_pos, ret_act)
		add_portal("DEEP_RETURN", ret_pos, hub_area, "start", "返回主战区", "left", "", 52.0, 100.0, ret_act)
		set_portal_state("DEEP_RETURN", true)

		# 2. Tactical Chained Encounters (3 mandatory + 1 optional anomaly ambush)
		var enc_ids: Array = st_a.get("encounter_ids", []) as Array
		var enc_positions: Array[Vector2] = [
			Vector2(540.0, 520.0),
			Vector2(980.0, 500.0),
			Vector2(1380.0, 620.0),
			Vector2(940.0, 835.0),
		]
		var enc_labels: Array[String] = [
			"前哨封锁编队",
			"交叉火力伏击带",
			"纵深防线重兵节点",
			"【支线】异常高危异变体",
		]
		for i: int in range(mini(enc_ids.size(), enc_positions.size())):
			var eid: String = str(enc_ids[i])
			var hid: String = "DEEP_A_ENC_%d" % (i + 1)
			var is_opt: bool = (i == 3)
			var lbl: String = enc_labels[i]
			var act: PrologueMapActor = PrologueMapActor.new()
			act.setup_diegetic_node(hid, "elite_bounty" if is_opt else "wild_patrol", lbl, Color("#FFBE4F") if is_opt else Color("#EF6B6B"))
			add_actor(hid, enc_positions[i], act)
			var meta: Dictionary = {
				"hotspot_id": hid,
				"type": "deep_encounter",
				"chapter_num": chapter_num,
				"stage_key": "a",
				"encounter_id": eid,
				"optional": is_opt,
				"label": lbl,
			}
			add_interactable(hid, enc_positions[i], 104.0, "interact", "迎击：%s" % lbl, meta, act)
			_encounter_hotspots.append({ "id": hid, "encounter_id": eid, "optional": is_opt })

		# 3. Hard-Sci-Fi Expedition Dilemma Terminal (Event #1)
		if dilemmas.size() >= 1 and typeof(dilemmas[0]) == TYPE_DICTIONARY:
			var ev0: Dictionary = dilemmas[0] as Dictionary
			_dilemma_event_id = str(ev0.get("id", ""))
			var ev_pos: Vector2 = Vector2(560.0, 825.0)
			var ev_lbl: String = str(ev0.get("title", "纵深抉择终端"))
			var ev_act: PrologueMapActor = PrologueMapActor.new()
			ev_act.setup_diegetic_node("DEEP_DILEMMA", "crew_quest", ev_lbl, Color("#F5D77A"))
			add_actor("DEEP_DILEMMA", ev_pos, ev_act)
			add_interactable(
				"DEEP_DILEMMA",
				ev_pos,
				104.0,
				"interact",
				"接入探险抉择终端：%s" % ev_lbl,
				{
					"hotspot_id": "DEEP_DILEMMA",
					"type": "deep_dilemma",
					"chapter_num": chapter_num,
					"event_id": _dilemma_event_id,
					"title": ev_lbl,
				},
				ev_act
			)

		# 4. Forward Portal to Stage B (Sub-Boss Warden Sanctum)
		var next_id: String = make_area_id(chapter_num, "b")
		var fwd_pos: Vector2 = Vector2(1720.0, 640.0)
		var fwd_act: PrologueMapActor = PrologueMapActor.new()
		fwd_act.setup_marker_only("DEEP_TO_STAGE_B", "exit", "深入：守卫禁区 · 核心区")
		add_actor("DEEP_TO_STAGE_B", fwd_pos, fwd_act)
		add_portal(
			"DEEP_TO_STAGE_B",
			fwd_pos,
			next_id,
			"from_stage_a",
			"深入：守卫禁区 · 核心区",
			"right",
			"需先击溃本区三道前线封锁遭遇",
			54.0,
			104.0,
			fwd_act
		)
		set_portal_state("DEEP_TO_STAGE_B", false)
	else:
		var st_b: Dictionary = chapter_def.get("stage_b", {}) as Dictionary
		_subboss_encounter_id = str(st_b.get("encounter_id", ""))
		_subboss_enemy_id = str(st_b.get("sub_boss_enemy_id", ""))
		var sb_name: String = str(st_b.get("sub_boss_name", "深层守卫副首领"))

		# 1. Return Portal back to Stage A
		var prev_id: String = make_area_id(chapter_num, "a")
		var ret_b_pos: Vector2 = Vector2(165.0, 640.0)
		var ret_b_act: PrologueMapActor = PrologueMapActor.new()
		ret_b_act.setup_marker_only("DEEP_RETURN", "exit", "返回：纵深前线 · 突破带")
		add_actor("DEEP_RETURN", ret_b_pos, ret_b_act)
		add_portal("DEEP_RETURN", ret_b_pos, prev_id, "from_stage_b", "返回：纵深前线 · 突破带", "left", "", 52.0, 100.0, ret_b_act)
		set_portal_state("DEEP_RETURN", true)

		# 2. Forward Supply & Medical Merchant Relay (for retreat recovery & pre-boss prep!)
		var m_pos: Vector2 = Vector2(470.0, 470.0)
		var m_act: PrologueMapActor = PrologueMapActor.new()
		m_act.setup_diegetic_node("DEEP_MERCHANT", "merchant_beacon", "前线行商补给信标", Color("#F5C362"))
		add_actor("DEEP_MERCHANT", m_pos, m_act)
		add_interactable(
			"DEEP_MERCHANT",
			m_pos,
			104.0,
			"interact",
			"接入行商补给信标（医疗修复剂 / 卡牌兑换）",
			{ "hotspot_id": "DEEP_MERCHANT", "type": "merchant_beacon", "planet_id": planet_id },
			m_act
		)

		# 3. Hard-Sci-Fi Expedition Dilemma Terminal (Event #2)
		if dilemmas.size() >= 2 and typeof(dilemmas[1]) == TYPE_DICTIONARY:
			var ev1: Dictionary = dilemmas[1] as Dictionary
			_dilemma_event_id = str(ev1.get("id", ""))
			var ev1_pos: Vector2 = Vector2(540.0, 825.0)
			var ev1_lbl: String = str(ev1.get("title", "深层抉择终端"))
			var ev1_act: PrologueMapActor = PrologueMapActor.new()
			ev1_act.setup_diegetic_node("DEEP_DILEMMA", "crew_quest", ev1_lbl, Color("#F5D77A"))
			add_actor("DEEP_DILEMMA", ev1_pos, ev1_act)
			add_interactable(
				"DEEP_DILEMMA",
				ev1_pos,
				104.0,
				"interact",
				"接入深层抉择终端：%s" % ev1_lbl,
				{
					"hotspot_id": "DEEP_DILEMMA",
					"type": "deep_dilemma",
					"chapter_num": chapter_num,
					"event_id": _dilemma_event_id,
					"title": ev1_lbl,
				},
				ev1_act
			)

		# 4. Chapter Sub-Boss Warden Arena Hotspot
		var sb_pos: Vector2 = Vector2(1220.0, 610.0)
		var sb_act: PrologueMapActor = PrologueMapActor.new()
		sb_act.setup_diegetic_node("DEEP_SUBBOSS", "elite_bounty", "【章节副首领】%s" % sb_name, Color("#FF4E8C"))
		add_actor("DEEP_SUBBOSS", sb_pos, sb_act)
		add_interactable(
			"DEEP_SUBBOSS",
			sb_pos,
			120.0,
			"interact",
			"挑战章节副首领：%s（必掉稀有卡牌与星球特产）" % sb_name,
			{
				"hotspot_id": "DEEP_SUBBOSS",
				"type": "deep_subboss",
				"chapter_num": chapter_num,
				"stage_key": "b",
				"encounter_id": _subboss_encounter_id,
				"sub_boss_enemy_id": _subboss_enemy_id,
				"sub_boss_name": sb_name,
			},
			sb_act
		)

		# 5. Forward Portal to Chapter Boss Area (unlocked once Sub-Boss Warden is defeated!)
		var boss_pos: Vector2 = Vector2(1720.0, 640.0)
		var boss_act: PrologueMapActor = PrologueMapActor.new()
		boss_act.setup_marker_only("DEEP_TO_BOSS_AREA", "exit", "突入：章节首领核心区")
		add_actor("DEEP_TO_BOSS_AREA", boss_pos, boss_act)
		add_portal(
			"DEEP_TO_BOSS_AREA",
			boss_pos,
			boss_area,
			"start",
			"突入：章节首领核心区",
			"right",
			"需先击溃副首领【%s】解除禁区封锁" % sb_name,
			54.0,
			104.0,
			boss_act
		)
		set_portal_state("DEEP_TO_BOSS_AREA", false)


func _spawn_exterior_roaming_pack() -> void:
	for r: RoamingWildActor in roaming_actors:
		if is_instance_valid(r):
			r.queue_free()
	roaming_actors.clear()
	var wild_id: String = str(routing_def.get("wild_area", "mars_wild"))
	var roam_pos: Vector2 = Vector2(1420.0, 825.0) if stage_key == "a" else Vector2(880.0, 720.0)
	if nav_pathfinder != null and nav_pathfinder.is_loaded():
		if nav_pathfinder.hotspot_overrides.has("DEEP_ROAM_0"):
			roam_pos = nav_pathfinder.hotspot_overrides["DEEP_ROAM_0"] as Vector2
		elif not nav_pathfinder.is_point_walkable(roam_pos):
			roam_pos = nav_pathfinder.find_nearest_walkable(roam_pos)
	var enc_id: String = str((chapter_def.get("wild_encounter_ids", {}) as Dictionary).get("wild_pack", "v3_ch01_wild_pack"))
	var ra: RoamingWildActor = RoamingWildActor.new()
	ra.name = "DeepRoamingPack"
	var slot_stub: Dictionary = {
		"slot_index": 0,
		"pos": roam_pos,
		"encounter_id": enc_id,
		"label": "纵深巡游野怪群",
		"active": true,
		"is_apex": false,
		"respawn_seconds": 90.0,
	}
	y_sort_layer.add_child(ra)
	ra.setup_slot("DEEP_ROAM_0", wild_id, planet_id, slot_stub, nav_pathfinder)
	roaming_actors.append(ra)
	add_interactable(
		"DEEP_ROAM_0",
		ra.position,
		98.0,
		"interact",
		"迎击巡游野怪群（获资源与蓝图碎片）",
		{
			"hotspot_id": "DEEP_ROAM_0",
			"type": "periodic_wild_slot",
			"wild_area_id": wild_id,
			"planet_id": planet_id,
			"slot_index": 0,
			"encounter_id": enc_id,
		},
		null
	)


func sync_roaming_from_spawner(spawner: PeriodicWildSpawner) -> void:
	if spawner == null or roaming_actors.is_empty():
		return
	var wild_id: String = str(routing_def.get("wild_area", "mars_wild"))
	var slots: Array[Dictionary] = spawner.get_slots(wild_id)
	if slots.is_empty():
		return
	var ra: RoamingWildActor = roaming_actors[0]
	var sl: Dictionary = slots[0].duplicate(true)
	sl["pos"] = ra.home_pos
	ra.sync_from_slot(sl)
	for item: Dictionary in interactables:
		if str(item.get("id", "")) == "DEEP_ROAM_0":
			item["pos"] = ra.position
			item["active"] = ra.is_active
			var m: Dictionary = item["meta"] as Dictionary
			m["encounter_id"] = ra.encounter_id
			m["is_apex"] = ra.is_apex
			item["prompt"] = ("【异变霸主野怪】迎击：%s" % ra.display_label) if ra.is_apex else ("迎击巡游野怪：%s" % ra.display_label)
			break


func _process(_delta: float) -> void:
	if not roaming_actors.is_empty():
		var ra: RoamingWildActor = roaming_actors[0]
		if is_instance_valid(ra):
			for item: Dictionary in interactables:
				if str(item.get("id", "")) == "DEEP_ROAM_0":
					item["pos"] = ra.position
					item["active"] = ra.is_active
					break


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	set_portal_state("DEEP_RETURN", true)
	if p_state == null:
		return
	var dir: ChapterCampaignDirector = p_state.get_campaign_director()
	var ev_eng: ExpeditionEventEngine = p_state.get_expedition_event_engine()

	if stage_key == "a":
		for eh: Dictionary in _encounter_hotspots:
			var hid: String = str(eh["id"])
			var eid: String = str(eh["encounter_id"])
			var cleared: bool = bool(dir.cleared_encounters.get(eid, false)) if dir != null else false
			sync_hotspot_state(hid, not cleared, not cleared, not cleared, "enemy")
		var unlocked_b: bool = (dir != null and dir.is_stage_b_unlocked(chapter_num))
		set_portal_state("DEEP_TO_STAGE_B", unlocked_b)
	else:
		var sb_cleared: bool = (dir != null and dir.is_stage_b_cleared(chapter_num))
		sync_hotspot_state("DEEP_SUBBOSS", not sb_cleared, not sb_cleared, not sb_cleared, "enemy")
		set_portal_state("DEEP_TO_BOSS_AREA", sb_cleared)

	if _dilemma_event_id != "":
		var ev_done: bool = (ev_eng != null and ev_eng.is_event_completed(_dilemma_event_id))
		sync_hotspot_state("DEEP_DILEMMA", not ev_done, not ev_done, not ev_done, "main")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(-1.0, -1.0)
	var dir: ChapterCampaignDirector = p_state.get_campaign_director()
	if stage_key == "a":
		for eh: Dictionary in _encounter_hotspots:
			if bool(eh.get("optional", false)):
				continue
			var eid: String = str(eh["encounter_id"])
			if dir == null or not bool(dir.cleared_encounters.get(eid, false)):
				var act: PrologueMapActor = get_actor(str(eh["id"]))
				if act != null:
					return act.position
		return Vector2(1720.0, 640.0)
	else:
		if dir == null or not dir.is_stage_b_cleared(chapter_num):
			var sb_act: PrologueMapActor = get_actor("DEEP_SUBBOSS")
			return sb_act.position if sb_act != null else Vector2(1220.0, 610.0)
		var boss_act: PrologueMapActor = get_actor("DEEP_TO_BOSS_AREA")
		return boss_act.position if boss_act != null else Vector2(1720.0, 640.0)


func _draw_tactical_floor_guides() -> void:
	if _overlay_layer == null:
		return
	var acc: Color = bg_fallback_tint
	# Subtle tactical sector lane markings along the 1920x1080 floor
	var lane: PackedVector2Array = PackedVector2Array([
		Vector2(165.0, 640.0), Vector2(540.0, 520.0), Vector2(980.0, 500.0),
		Vector2(1380.0, 620.0), Vector2(1720.0, 640.0),
	]) if stage_key == "a" else PackedVector2Array([
		Vector2(165.0, 640.0), Vector2(540.0, 640.0), Vector2(1220.0, 610.0), Vector2(1720.0, 640.0),
	])
	_overlay_layer.draw_polyline(lane, Color(acc.r, acc.g, acc.b, 0.16), 6.0, true)
	_overlay_layer.draw_polyline(lane, Color(0.32, 0.90, 0.96, 0.28), 1.6, true)
	if stage_key == "b":
		# Sub-Boss Warden tactical arena ring
		var arena_pts: PackedVector2Array = PackedVector2Array()
		for i: int in range(37):
			var a: float = float(i) * TAU / 36.0
			arena_pts.append(Vector2(1220.0 + cos(a) * 145.0, 610.0 + sin(a) * 78.0))
		_overlay_layer.draw_colored_polygon(arena_pts, Color(0.95, 0.20, 0.36, 0.10))
		_overlay_layer.draw_polyline(arena_pts, Color(1.0, 0.34, 0.56, 0.48), 2.2, true)
