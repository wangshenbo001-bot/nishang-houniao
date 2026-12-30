class_name AreaWildExpedition
extends PrologueAreaBase

## Data-driven Expanded Non-Mainline Planetary Wild Expedition Sector (2560 x 1440).
## Supports all 14 planets from res://data/wild_expeditions.json, including the bespoke
## CH08 TOI-700 d Pink-Purple Crystal Canyon (toi700_wild) with ResourceLoader-guarded
## painted backdrop + floating bioluminescent amethyst-magenta crystal spore particles!

var wild_area_id: String = ""
var planet_id: String = ""
var sector_def: Dictionary = {}
var _terrain_layer: Node2D = null
var _biome_ground: Color = Color("#16202B")
var _biome_terrace: Color = Color("#223142")
var _biome_accent: Color = Color("#5EC7A8")
var _biome_glow: Color = Color("#96F2D7")
var _is_pink_showcase: bool = false
var _vein_nodes: Array[Dictionary] = []
var _quest_nodes: Array[Dictionary] = []
var roaming_actors: Array[RoamingWildActor] = []
var _has_painted_bg: bool = false


static func create_for_planet(p_planet_id: String) -> AreaWildExpedition:
	var sec: Dictionary = WorldExpansionRegistry.get_sector_for_planet(p_planet_id)
	var area: AreaWildExpedition = AreaWildExpedition.new()
	area.configure_from_sector(sec)
	return area


static func create_by_id(p_wild_area_id: String) -> AreaWildExpedition:
	var sec: Dictionary = WorldExpansionRegistry.get_sector_by_id(p_wild_area_id)
	var area: AreaWildExpedition = AreaWildExpedition.new()
	area.configure_from_sector(sec)
	return area


func configure_from_sector(sec: Dictionary) -> void:
	sector_def = sec.duplicate(true)
	wild_area_id = str(sector_def.get("id", ""))
	planet_id = str(sector_def.get("planet_id", ""))
	area_id = wild_area_id


func _configure_area_meta() -> void:
	if sector_def.is_empty():
		if wild_area_id != "":
			sector_def = WorldExpansionRegistry.get_sector_by_id(wild_area_id)
		elif planet_id != "":
			sector_def = WorldExpansionRegistry.get_sector_for_planet(planet_id)
	if sector_def.is_empty():
		sector_def = WorldExpansionRegistry.get_sector_for_planet("toi_700_d")

	wild_area_id = str(sector_def.get("id", "toi700_wild"))
	planet_id = str(sector_def.get("planet_id", "toi_700_d"))
	area_id = wild_area_id
	_is_pink_showcase = bool(sector_def.get("is_pink_planet_showcase", false)) or planet_id == "toi_700_d"

	var msz: Array = sector_def.get("map_size", [2560, 1440]) as Array
	if msz.size() >= 2:
		map_width = maxf(1920.0, float(msz[0]))
		map_height = maxf(1080.0, float(msz[1]))
	else:
		map_width = 2560.0
		map_height = 1440.0

	var pal: Dictionary = sector_def.get("biome_palette", {}) as Dictionary
	_biome_ground = Color(str(pal.get("ground", "#16202B")))
	_biome_terrace = Color(str(pal.get("terrace", "#223142")))
	_biome_accent = Color(str(pal.get("accent", "#5EC7A8")))
	_biome_glow = Color(str(pal.get("glow", "#96F2D7")))

	var pref_bg: String = str(sector_def.get("bg_path", ""))
	var fall_bg: String = str(sector_def.get("bg_fallback_path", ""))
	bg_path = WorldExpansionRegistry.resolve_guarded_art_path(pref_bg, fall_bg)
	_has_painted_bg = (bg_path != "" and ResourceLoader.exists(bg_path))

	particle_mode = str(sector_def.get("particle_mode", "pink_crystal_spores" if _is_pink_showcase else "dust"))
	primary_light_pos = Vector2(map_width * 0.56, map_height * 0.34)
	primary_light_color = Color(_biome_glow.r, _biome_glow.g, _biome_glow.b, 0.30 if _is_pink_showcase else 0.24)
	primary_light_radius = 780.0

	var sp_start: Vector2 = _vec2_from_json(sector_def.get("spawn_pos", [340, 740]), Vector2(340.0, 740.0))
	var sp_camp: Vector2 = _vec2_from_json(sector_def.get("camp_pos", [640, 740]), Vector2(640.0, 740.0))
	register_spawn("start", sp_start)
	register_spawn("from_hub", sp_start)
	register_spawn("camp", sp_camp)


func build_area() -> void:
	var already_built: bool = _built
	super.build_area()
	if already_built and _terrain_layer != null:
		return
	# Scale background texture gracefully across expanded 2560 x 1440 wilderness and overlay procedural terrain detail
	if bg_sprite != null and bg_sprite.texture != null:
		var tsz: Vector2 = bg_sprite.texture.get_size()
		if tsz.x > 0.0 and tsz.y > 0.0:
			bg_sprite.scale = Vector2(map_width / tsz.x, map_height / tsz.y)
		bg_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0) if (_is_pink_showcase and bg_path.contains("pink_planet")) else Color(0.84, 0.86, 0.92, 0.90)

	if _terrain_layer == null:
		_terrain_layer = Node2D.new()
		_terrain_layer.name = "WildTerrainLayer"
		_terrain_layer.z_index = -8
		_terrain_layer.draw.connect(_draw_wild_terrain)
		add_child(_terrain_layer)
	_terrain_layer.queue_redraw()
	_spawn_periodic_roaming_monsters()


func _spawn_periodic_roaming_monsters() -> void:
	for ra_old: RoamingWildActor in roaming_actors:
		if is_instance_valid(ra_old):
			ra_old.queue_free()
	roaming_actors.clear()
	var ps_cfg: Variant = sector_def.get("periodic_spawns", null)
	if typeof(ps_cfg) != TYPE_DICTIONARY:
		ps_cfg = sector_def.get("return_periodic_spawns", null)
	if typeof(ps_cfg) != TYPE_DICTIONARY:
		return
	var slots_arr: Array = (ps_cfg as Dictionary).get("spawn_slots", []) as Array
	var respawn_sec: float = float((ps_cfg as Dictionary).get("respawn_seconds", PeriodicWildSpawner.DEFAULT_RESPAWN_SECONDS))
	var sp_start: Vector2 = get_spawn_position("start")
	for i: int in range(slots_arr.size()):
		if typeof(slots_arr[i]) != TYPE_DICTIONARY:
			continue
		var sl_raw: Dictionary = slots_arr[i] as Dictionary
		var sidx: int = int(roundf(float(sl_raw.get("slot_index", i))))
		var hid: String = "ROAM_SLOT_%d" % sidx
		var rpos: Vector2 = _vec2_from_json(sl_raw.get("pos", [1360 + i * 240, 560]), Vector2(1360.0 + float(i) * 240.0, 560.0))
		if nav_pathfinder != null and nav_pathfinder.is_loaded():
			if not nav_pathfinder.is_point_walkable(rpos) or not nav_pathfinder.has_path(sp_start, rpos, 84.0, true):
				rpos = nav_pathfinder.find_nearest_walkable(rpos, sp_start)
		var slot_data: Dictionary = {
			"slot_index": sidx,
			"id": str(sl_raw.get("id", hid)),
			"pos": rpos,
			"encounter_id": str(sl_raw.get("encounter_id", "")),
			"label": str(sl_raw.get("label", "周期游荡野怪")),
			"active": true,
			"is_apex": false,
			"cooldown_remaining_sec": 0.0,
			"respawn_seconds": respawn_sec,
		}
		var ra: RoamingWildActor = RoamingWildActor.new()
		ra.name = "RoamingWild_%d" % sidx
		y_sort_layer.add_child(ra)
		ra.setup_slot(hid, wild_area_id, planet_id, slot_data, nav_pathfinder)
		roaming_actors.append(ra)
		add_interactable(
			hid,
			ra.position,
			104.0,
			"interact",
			"迎击巡游野怪：%s" % ra.display_label,
			{
				"hotspot_id": hid,
				"type": "periodic_wild_slot",
				"wild_area_id": wild_area_id,
				"planet_id": planet_id,
				"slot_index": sidx,
				"encounter_id": ra.encounter_id,
				"is_apex": false,
			},
			null
		)


func sync_roaming_from_spawner(spawner: PeriodicWildSpawner) -> void:
	if spawner == null or roaming_actors.is_empty():
		return
	var slots: Array[Dictionary] = spawner.get_slots(wild_area_id)
	for i: int in range(mini(roaming_actors.size(), slots.size())):
		var ra: RoamingWildActor = roaming_actors[i]
		if not is_instance_valid(ra):
			continue
		var sl: Dictionary = slots[i].duplicate(true)
		sl["pos"] = ra.home_pos
		ra.sync_from_slot(sl)
		var hid: String = ra.actor_id
		for item: Dictionary in interactables:
			if str(item.get("id", "")) == hid:
				item["pos"] = ra.position
				item["active"] = ra.is_active
				var m: Dictionary = item["meta"] as Dictionary
				m["encounter_id"] = ra.encounter_id
				m["is_apex"] = ra.is_apex
				item["prompt"] = ("【异变霸主野怪】挑战：%s" % ra.display_label) if ra.is_apex else ("迎击巡游野怪：%s" % ra.display_label)
				break


func get_roaming_actors() -> Array[RoamingWildActor]:
	return roaming_actors


func _process(_delta: float) -> void:
	for ra: RoamingWildActor in roaming_actors:
		if not is_instance_valid(ra):
			continue
		var hid: String = ra.actor_id
		for item: Dictionary in interactables:
			if str(item.get("id", "")) == hid:
				item["pos"] = ra.position
				item["active"] = ra.is_active
				ra.set_highlighted(hid == _nearest_id and ra.is_active)
				break


func _build_area_collisions() -> void:
	# Bespoke PIL-calibrated canyon cliffs for CH08 TOI-700 d Pink-Purple Crystal Canyon (pink_planet_explore_wild.png)
	if _is_pink_showcase and _has_painted_bg and bg_path.contains("pink_planet"):
		# North sheer crystal cliff wall (leaves monolith door stairs at x=500..700, y=545..660 & NE terrace x=1640..1920, y=410..560 open!)
		add_wall_polygon(PackedVector2Array([
			Vector2(0.0, 0.0), Vector2(map_width, 0.0), Vector2(map_width, 415.0),
			Vector2(2040.0, 415.0), Vector2(1890.0, 390.0), Vector2(1585.0, 425.0),
			Vector2(1010.0, 445.0), Vector2(720.0, 520.0), Vector2(460.0, 540.0),
			Vector2(290.0, 665.0), Vector2(0.0, 665.0),
		]))
		# East canyon chasm north of the landing pad
		add_wall_polygon(PackedVector2Array([
			Vector2(1985.0, 390.0), Vector2(map_width, 390.0), Vector2(map_width, 865.0),
			Vector2(2360.0, 865.0), Vector2(1940.0, 770.0), Vector2(1915.0, 605.0),
		]))
		# South chasm & cliff drop west of the octagonal landing pad
		add_wall_polygon(PackedVector2Array([
			Vector2(0.0, 965.0), Vector2(560.0, 1020.0), Vector2(1150.0, 995.0),
			Vector2(1595.0, 1045.0), Vector2(1715.0, 1265.0), Vector2(2380.0, 1275.0),
			Vector2(map_width, 1185.0), Vector2(map_width, map_height), Vector2(0.0, map_height),
		]))
		add_wall_rect(Rect2(0.0, 665.0, 290.0, 305.0))
		add_wall_rect(Rect2(map_width - 140.0, 860.0, 140.0, 340.0))
		return

	# Rim rock cliffs bounding the 2560 x 1440 expanded wild sector with three open survey pockets
	# North canyon rim (leaves recessed sealed-vein alcove at x=1280..1640, y=170..340 open!)
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1240.0, 0.0), Vector2(1240.0, 195.0),
		Vector2(920.0, 230.0), Vector2(520.0, 265.0), Vector2(120.0, 390.0),
		Vector2(0.0, 390.0),
	]))
	add_wall_polygon(PackedVector2Array([
		Vector2(1680.0, 0.0), Vector2(map_width, 0.0), Vector2(map_width, 355.0),
		Vector2(2380.0, 310.0), Vector2(2110.0, 240.0), Vector2(1680.0, 195.0),
	]))
	# South canyon rim (leaves south survey pocket y=920..1240 wide open!)
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 1145.0), Vector2(190.0, 1175.0), Vector2(680.0, 1265.0),
		Vector2(1480.0, 1300.0), Vector2(2260.0, 1265.0), Vector2(map_width, 1185.0),
		Vector2(map_width, map_height), Vector2(0.0, map_height),
	]))
	# West & East natural cliff borders
	add_wall_rect(Rect2(0.0, 390.0, 105.0, 755.0))
	add_wall_rect(Rect2(map_width - 110.0, 355.0, 110.0, 830.0))
	# Two interior scenic crystal/rock outcrops that frame paths while keeping >=220px corridors clear
	add_wall_polygon(PackedVector2Array([
		Vector2(890.0, 620.0), Vector2(1010.0, 595.0), Vector2(1055.0, 675.0),
		Vector2(980.0, 735.0), Vector2(880.0, 695.0),
	]))
	add_wall_polygon(PackedVector2Array([
		Vector2(1585.0, 745.0), Vector2(1705.0, 725.0), Vector2(1745.0, 805.0),
		Vector2(1660.0, 855.0), Vector2(1570.0, 810.0),
	]))


func _vec2_from_json(arr: Variant, fallback: Vector2) -> Vector2:
	if typeof(arr) == TYPE_ARRAY and (arr as Array).size() >= 2:
		var a: Array = arr as Array
		return Vector2(float(a[0]), float(a[1]))
	return fallback


func _build_area_entities() -> void:
	_vein_nodes.clear()
	_quest_nodes.clear()

	# 1. Bidirectional Return Portal back to Planetary Main Hub (always unlocked!)
	var hub_id: String = str(sector_def.get("hub_area_id", "toi700_night"))
	var hub_sp: String = str(sector_def.get("hub_return_spawn", "start"))
	var ret_pos: Vector2 = _vec2_from_json(sector_def.get("return_pos", [210, 740]), Vector2(210.0, 740.0))
	var ret_dir: String = "right" if ret_pos.x > map_width * 0.5 else "left"
	var ret_actor: PrologueMapActor = PrologueMapActor.new()
	ret_actor.setup_marker_only("WILD_RETURN", "exit", "返回主降落区")
	add_actor("WILD_RETURN", ret_pos, ret_actor)
	add_portal(
		"WILD_RETURN",
		ret_pos,
		hub_id,
		hub_sp,
		"返回主降落区",
		ret_dir,
		"",
		56.0,
		104.0,
		ret_actor
	)
	set_portal_state("WILD_RETURN", true)

	# 2. Interstellar Merchant Beacon
	var m_pos: Vector2 = _vec2_from_json(sector_def.get("merchant_pos", [520, 560]), Vector2(520.0, 560.0))
	var m_act: PrologueMapActor = PrologueMapActor.new()
	m_act.setup_diegetic_node("WILD_MERCHANT", "merchant_beacon", "星际行商信标", Color("#F5C362"))
	add_actor("WILD_MERCHANT", m_pos, m_act)
	add_interactable(
		"WILD_MERCHANT",
		m_pos,
		105.0,
		"interact",
		"接入星际行商信标（跨星特产兑换）",
		{ "hotspot_id": "WILD_MERCHANT", "type": "merchant_beacon", "planet_id": planet_id },
		m_act
	)

	# 3. Migrant Arcade Terminal
	var a_pos: Vector2 = _vec2_from_json(sector_def.get("arcade_pos", [540, 930]), Vector2(540.0, 930.0))
	var a_act: PrologueMapActor = PrologueMapActor.new()
	a_act.setup_diegetic_node("WILD_ARCADE", "arcade_terminal", "候鸟娱乐终端", Color("#64D8F5"))
	add_actor("WILD_ARCADE", a_pos, a_act)
	add_interactable(
		"WILD_ARCADE",
		a_pos,
		105.0,
		"interact",
		"启动候鸟娱乐终端（小游戏挑战）",
		{ "hotspot_id": "WILD_ARCADE", "type": "arcade_terminal", "planet_id": planet_id },
		a_act
	)

	# 4. Crew Quartermaster Commission Relay
	var c_pos: Vector2 = _vec2_from_json(sector_def.get("commission_pos", [760, 740]), Vector2(760.0, 740.0))
	var comm_crew: String = str(sector_def.get("commission_crew_id", "chen"))
	var c_act: PrologueMapActor = PrologueMapActor.new()
	c_act.setup_diegetic_node("WILD_COMMISSION", "crew_commission", "船员军需委托台", Color("#E8B968"))
	add_actor("WILD_COMMISSION", c_pos, c_act)
	add_interactable(
		"WILD_COMMISSION",
		c_pos,
		100.0,
		"interact",
		"查看船员军需委托台",
		{ "hotspot_id": "WILD_COMMISSION", "type": "crew_commission", "planet_id": planet_id, "crew_id": comm_crew },
		c_act
	)

	# 5. Specialty Resource Veins (Tier-2 Planetary Specialties w/ 2x Star-Tide Surge VFX)
	for v_raw: Variant in (sector_def.get("specialty_veins", []) as Array):
		if typeof(v_raw) != TYPE_DICTIONARY:
			continue
		var vdef: Dictionary = v_raw as Dictionary
		var vid: String = str(vdef.get("id", ""))
		var vpos: Vector2 = _vec2_from_json(vdef.get("pos", [1200, 420]), Vector2(1200.0, 420.0))
		var vlbl: String = str(vdef.get("label", "星域特产矿脉"))
		var byld: int = int(roundf(float(vdef.get("base_yield", 2))))
		var v_act: PrologueMapActor = PrologueMapActor.new()
		v_act.setup_diegetic_node(vid, "specialty_vein", vlbl, _biome_glow)
		add_actor(vid, vpos, v_act)
		add_interactable(
			vid,
			vpos,
			100.0,
			"interact",
			"采集：%s" % vlbl,
			{
				"hotspot_id": vid,
				"type": "specialty_vein",
				"planet_id": planet_id,
				"vein_id": vid,
				"base_yield": byld,
			},
			v_act
		)
		_vein_nodes.append({ "id": vid, "base_yield": byld, "label": vlbl })

	# 6. Metroidvania Sealed Vein (Wired to EconomyEngine sealed_veins)
	var sv_def: Dictionary = sector_def.get("sealed_vein", {}) as Dictionary
	if not sv_def.is_empty():
		var sv_id: String = str(sv_def.get("id", "vein_" + planet_id))
		var sv_pos: Vector2 = _vec2_from_json(sv_def.get("pos", [1460, 240]), Vector2(1460.0, 240.0))
		var sv_lbl: String = str(sv_def.get("label", "深层封锁矿脉"))
		var sv_act: PrologueMapActor = PrologueMapActor.new()
		sv_act.setup_diegetic_node("WILD_SEALED_VEIN", "sealed_vein", sv_lbl, Color("#D87CE8"))
		add_actor("WILD_SEALED_VEIN", sv_pos, sv_act)
		add_interactable(
			"WILD_SEALED_VEIN",
			sv_pos,
			105.0,
			"interact",
			sv_lbl,
			{
				"hotspot_id": "WILD_SEALED_VEIN",
				"type": "sealed_vein",
				"planet_id": planet_id,
				"vein_id": sv_id,
			},
			sv_act
		)

	# 7. Repeatable Wild Patrol Node
	var p_pos: Vector2 = _vec2_from_json(sector_def.get("patrol_pos", [1990, 710]), Vector2(1990.0, 710.0))
	var p_lbl: String = str(sector_def.get("patrol_label", "游荡野怪巡猎"))
	var p_act: PrologueMapActor = PrologueMapActor.new()
	p_act.setup_diegetic_node("WILD_PATROL", "wild_patrol", p_lbl, Color("#EF6B6B"))
	add_actor("WILD_PATROL", p_pos, p_act)
	add_interactable(
		"WILD_PATROL",
		p_pos,
		112.0,
		"interact",
		"发起巡猎战：%s" % p_lbl,
		{
			"hotspot_id": "WILD_PATROL",
			"type": "wild_patrol",
			"planet_id": planet_id,
			"is_elite": false,
		},
		p_act
	)

	# 8. Dynamic Elite Bounty Node (Spawns when sector_alert == "elite_bounty" is active on this planet!)
	var e_pos: Vector2 = _vec2_from_json(sector_def.get("elite_pos", [2240, 1000]), Vector2(2240.0, 1000.0))
	var e_lbl: String = str(sector_def.get("elite_label", "异变悬赏首领"))
	var e_act: PrologueMapActor = PrologueMapActor.new()
	e_act.setup_diegetic_node("WILD_ELITE_BOUNTY", "elite_bounty", e_lbl, Color("#F6B74E"))
	e_act.visible = false
	add_actor("WILD_ELITE_BOUNTY", e_pos, e_act)
	add_interactable(
		"WILD_ELITE_BOUNTY",
		e_pos,
		118.0,
		"interact",
		"【异变悬赏】挑战：%s（必掉逆熵奇点母核）" % e_lbl,
		{
			"hotspot_id": "WILD_ELITE_BOUNTY",
			"type": "elite_bounty",
			"planet_id": planet_id,
			"is_elite": true,
		},
		e_act
	)
	set_interactable_active("WILD_ELITE_BOUNTY", false)

	# 9. Interwoven Crew Side-Quest Anchors stationed in this Wild Expedition Sector
	var q_stages: Array[Dictionary] = WorldExpansionRegistry.get_quest_stages_for_wild_area(wild_area_id)
	for qst: Dictionary in q_stages:
		var qid: String = str(qst.get("quest_id", ""))
		var sidx: int = int(roundf(float(qst.get("stage_index", 1))))
		var hid: String = "CQ_%s_S%d" % [qid, sidx]
		var qpos: Vector2 = _vec2_from_json(qst.get("pos", [1960, 420]), Vector2(1960.0, 420.0))
		var qlbl: String = "%s · %s" % [str(qst.get("crew_name", "")), str(qst.get("title", ""))]
		var q_act: PrologueMapActor = PrologueMapActor.new()
		q_act.setup_diegetic_node(hid, "crew_quest", qlbl, Color("#F5D77A"))
		add_actor(hid, qpos, q_act)
		add_interactable(
			hid,
			qpos,
			105.0,
			"interact",
			"船员支线：%s" % qlbl,
			{
				"hotspot_id": hid,
				"type": "crew_quest",
				"planet_id": planet_id,
				"quest_id": qid,
				"stage_index": sidx,
				"crew_id": str(qst.get("crew_id", "")),
			},
			q_act
		)
		_quest_nodes.append({ "id": hid, "quest_id": qid, "stage_index": sidx })


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	set_portal_state("WILD_RETURN", true)
	if p_state == null:
		return

	var is_surge: bool = WorldExpansionRegistry.has_active_alert_type(p_state, planet_id, "star_tide_surge")
	var is_bounty: bool = WorldExpansionRegistry.has_active_alert_type(p_state, planet_id, "elite_bounty")

	# Specialty veins: show cooldown dimming and 2x surge golden-cyan aura
	for vn: Dictionary in _vein_nodes:
		var vid: String = str(vn["id"])
		var on_cd: bool = WorldExpansionRegistry.is_vein_on_cooldown(p_state, vid)
		var v_act: PrologueMapActor = get_actor(vid)
		if v_act != null:
			v_act.set_marker_state(not on_cd, "clue")
			v_act.set_surge_vfx(is_surge and not on_cd)
		var base_lbl: String = str(vn["label"])
		var prompt_txt: String = "%s（冷却中：完成战斗后刷新）" % base_lbl if on_cd else (("【丰产潮 ×2】采集：%s" % base_lbl) if is_surge else ("采集：%s" % base_lbl))
		set_interactable_prompt(vid, prompt_txt)
		set_interactable_active(vid, true)

	# Sealed vein visual lock/harvested status
	var sv_def: Dictionary = sector_def.get("sealed_vein", {}) as Dictionary
	var sv_id: String = str(sv_def.get("id", ""))
	var sv_harvested: bool = sv_id != "" and p_state.sealed_veins_harvested.has(sv_id)
	var sv_act: PrologueMapActor = get_actor("WILD_SEALED_VEIN")
	if sv_act != null:
		sv_act.set_marker_state(not sv_harvested, "event")
		sv_act.set_sealed_unlocked(sv_harvested)
	set_interactable_active("WILD_SEALED_VEIN", not sv_harvested)

	# Dynamic Elite Bounty boss visibility
	var e_act: PrologueMapActor = get_actor("WILD_ELITE_BOUNTY")
	if e_act != null:
		e_act.visible = is_bounty
		e_act.set_marker_state(is_bounty, "enemy")
	set_interactable_active("WILD_ELITE_BOUNTY", is_bounty)

	# Sync periodic roaming wild monsters if PrologueState has spawner
	if p_state.has_method("get_wild_spawner"):
		sync_roaming_from_spawner(p_state.get_wild_spawner())

	# Crew Side-Quest stages: show active/pending stages whose prerequisite stage & story flags are satisfied
	for qn: Dictionary in _quest_nodes:
		var hid: String = str(qn["id"])
		var qid: String = str(qn["quest_id"])
		var sidx: int = int(qn["stage_index"])
		var done: bool = WorldExpansionRegistry.is_crew_quest_stage_done(p_state, qid, sidx)
		var prev_ok: bool = (sidx == 1) or WorldExpansionRegistry.is_crew_quest_stage_done(p_state, qid, sidx - 1)
		var qdef: Dictionary = WorldExpansionRegistry.get_crew_quest(qid)
		var sdef: Dictionary = WorldExpansionRegistry.get_crew_quest_stage_def(qid, sidx)
		var flags_ok: bool = WorldExpansionRegistry.is_story_flag_satisfied(p_state, str(qdef.get("requires_flag", ""))) and WorldExpansionRegistry.is_story_flag_satisfied(p_state, str(sdef.get("requires_flag", "")))
		var show_q: bool = prev_ok and flags_ok and not done
		sync_hotspot_state(hid, show_q, show_q, show_q, "main")


func interact_expansion_hotspot(
	hotspot_id: String,
	p_state: PrologueStateManager,
	gd: GameData,
	current_chapter: int = 99
) -> Dictionary:
	for item: Dictionary in interactables:
		if str(item.get("id", "")) == hotspot_id:
			var meta: Dictionary = item.get("meta", {}) as Dictionary
			var res: Dictionary = dispatch_expansion_interaction(hotspot_id, meta, p_state, gd, current_chapter)
			refresh_visual_state(p_state)
			return res
	return { "ok": false, "reason": "unknown_hotspot", "hotspot_id": hotspot_id }


func _draw_wild_terrain() -> void:
	if _terrain_layer == null:
		return
	# When the bespoke painted pink_planet_explore_wild.png is active, let the commercial art shine unobstructed!
	if _has_painted_bg and bg_path.contains("pink_planet"):
		return
	var w: float = map_width
	var h: float = map_height

	# Fallback procedural planetary wilderness canvas when no painted wild backdrop is loaded
	if not _has_painted_bg or not bg_path.contains("pink_planet"):
		var bg_alpha: float = 0.42 if _has_painted_bg else 1.0
		_terrain_layer.draw_rect(Rect2(0.0, 0.0, w, h), Color(_biome_ground.r, _biome_ground.g, _biome_ground.b, bg_alpha))

	# Layered organic canyon terraces (smooth elliptical plateaus, zero flat placeholder boxes)
	var terrace_specs: Array = [
		[Vector2(540.0, 740.0), 420.0, 290.0, 0.24],
		[Vector2(1420.0, 410.0), 520.0, 220.0, 0.22],
		[Vector2(2040.0, 810.0), 460.0, 310.0, 0.22],
		[Vector2(1420.0, 1080.0), 440.0, 190.0, 0.18],
	]
	for ts in terrace_specs:
		var c: Vector2 = ts[0] as Vector2
		var rx: float = float(ts[1])
		var ry: float = float(ts[2])
		var al: float = float(ts[3])
		var pts: PackedVector2Array = PackedVector2Array()
		for i: int in range(36):
			var ang: float = float(i) * TAU / 36.0
			pts.append(c + Vector2(cos(ang) * rx, sin(ang) * ry))
		_terrain_layer.draw_colored_polygon(pts, Color(_biome_terrace.r, _biome_terrace.g, _biome_terrace.b, al))
		var outline: PackedVector2Array = pts.duplicate()
		outline.append(pts[0])
		_terrain_layer.draw_polyline(outline, Color(_biome_accent.r, _biome_accent.g, _biome_accent.b, 0.34), 2.0, true)

	# Survey trail guide lines linking Basecamp -> Mineral Ridge -> Hunt Basin
	var trails: Array = [
		PackedVector2Array([Vector2(340.0, 740.0), Vector2(760.0, 740.0), Vector2(1150.0, 430.0), Vector2(1460.0, 280.0)]),
		PackedVector2Array([Vector2(760.0, 740.0), Vector2(1260.0, 720.0), Vector2(1990.0, 710.0), Vector2(2240.0, 1000.0)]),
		PackedVector2Array([Vector2(1150.0, 430.0), Vector2(1700.0, 450.0), Vector2(1990.0, 710.0)]),
	]
	for tr: PackedVector2Array in trails:
		_terrain_layer.draw_polyline(tr, Color(_biome_glow.r, _biome_glow.g, _biome_glow.b, 0.18), 4.0, true)
		_terrain_layer.draw_polyline(tr, Color(_biome_accent.r, _biome_accent.g, _biome_accent.b, 0.35), 1.4, true)

	# Bespoke Pink-Purple Amethyst-Magenta Crystal Spires on CH08 TOI-700 d showcase!
	if _is_pink_showcase:
		var spire_centers: Array[Vector2] = [
			Vector2(950.0, 655.0),
			Vector2(1655.0, 785.0),
			Vector2(1220.0, 260.0),
			Vector2(1720.0, 255.0),
			Vector2(2360.0, 480.0),
		]
		for sc: Vector2 in spire_centers:
			var spire: PackedVector2Array = PackedVector2Array([
				sc + Vector2(-26.0, 24.0),
				sc + Vector2(-12.0, -34.0),
				sc + Vector2(6.0, -52.0),
				sc + Vector2(24.0, -14.0),
				sc + Vector2(30.0, 22.0),
			])
			_terrain_layer.draw_colored_polygon(spire, Color(0.58, 0.24, 0.68, 0.52))
			var sp_rim: PackedVector2Array = spire.duplicate()
			sp_rim.append(spire[0])
			_terrain_layer.draw_polyline(sp_rim, Color(0.98, 0.62, 0.92, 0.78), 1.8, true)
			_terrain_layer.draw_line(sc + Vector2(6.0, -52.0), sc + Vector2(2.0, 20.0), Color(1.0, 0.80, 0.98, 0.55), 1.4, true)
