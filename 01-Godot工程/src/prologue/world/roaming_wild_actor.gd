class_name RoamingWildActor
extends Node2D

## v3.0 Visible Patrolling & Periodically Respawning Roaming Wild Monster Actor.
## - Patrols smoothly along valid walkable NavMesh paths on Wild Expeditions & exterior Deep-Sector maps.
## - Guard-binds Track 1D painted monster sprites (roaming_mech_hunter.png / roaming_xeno_behemoth.png)
##   with sharp dark-sci-fi multi-limbed mecha-stalker / xeno-behemoth vector silhouettes when unmerged.
## - Displays a pulsing crimson-violet aura & 【异变霸主野怪】 nameplate when promoted to Apex Mutated Alpha.
## - Renders a glowing Periodic Respawn Beacon (刷新倒计时 XXs) with progress ring while on cooldown.

const MECH_SPRITE_PATH: String = "res://assets/art/v3_flagship/actors/roaming_mech_hunter.png"
const XENO_SPRITE_PATH: String = "res://assets/art/v3_flagship/actors/roaming_xeno_behemoth.png"
const TARGET_VISUAL_HEIGHT: float = 112.0

const MECH_PLANETS: Array[String] = [
	"mars", "venus", "tau_ceti_e", "trappist_1e", "lhs_1140_b", "kepler_452b", "earth",
]

var actor_id: String = ""
var wild_area_id: String = ""
var planet_id: String = ""
var slot_index: int = 0
var encounter_id: String = ""
var display_label: String = "周期野怪"
var is_active: bool = true
var is_apex: bool = false
var is_mechanical: bool = true
var cooldown_remaining_sec: float = 0.0
var respawn_total_sec: float = 90.0
var aggro_radius: float = 86.0
var patrol_speed: float = 76.0
var highlighted: bool = false

var home_pos: Vector2 = Vector2.ZERO
var patrol_waypoints: Array[Vector2] = []
var nav_pathfinder: NavMeshPathfinder = null

var _wp_idx: int = 0
var _pause_timer: float = 0.0
var _facing_x: float = 1.0
var _t: float = 0.0
var _sprite: Sprite2D = null
var _using_painted_sprite: bool = false
var _last_step_moved: float = 0.0


func setup_slot(
	p_actor_id: String,
	p_wild_area_id: String,
	p_planet_id: String,
	p_slot_data: Dictionary,
	p_nav: NavMeshPathfinder = null
) -> void:
	actor_id = p_actor_id
	wild_area_id = p_wild_area_id
	planet_id = p_planet_id
	is_mechanical = MECH_PLANETS.has(planet_id)
	nav_pathfinder = p_nav
	slot_index = int(p_slot_data.get("slot_index", 0))
	var p_raw: Variant = p_slot_data.get("pos", Vector2(1360.0, 560.0))
	if p_raw is Vector2:
		home_pos = p_raw as Vector2
	elif typeof(p_raw) == TYPE_ARRAY and (p_raw as Array).size() >= 2:
		home_pos = Vector2(float((p_raw as Array)[0]), float((p_raw as Array)[1]))
	else:
		home_pos = Vector2(1360.0, 560.0)
	if nav_pathfinder != null and nav_pathfinder.is_loaded() and not nav_pathfinder.is_point_walkable(home_pos):
		home_pos = nav_pathfinder.find_nearest_walkable(home_pos)
	position = home_pos
	_build_sprite_visual()
	build_patrol_waypoints(nav_pathfinder, home_pos)
	sync_from_slot(p_slot_data)


func _build_sprite_visual() -> void:
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.queue_free()
		_sprite = null
	_using_painted_sprite = false
	var target_path: String = MECH_SPRITE_PATH if is_mechanical else XENO_SPRITE_PATH
	if ResourceLoader.exists(target_path):
		var tex: Texture2D = ResourceLoader.load(target_path) as Texture2D
		if tex != null and tex.get_size().y > 0.0:
			_sprite = Sprite2D.new()
			_sprite.name = "MonsterSprite"
			_sprite.texture = tex
			_sprite.centered = true
			var s: float = TARGET_VISUAL_HEIGHT / tex.get_size().y
			_sprite.scale = Vector2(s, s)
			# Anchor feet precisely at local (0, 0)
			_sprite.offset = Vector2(0.0, -tex.get_size().y * 0.46)
			add_child(_sprite)
			_using_painted_sprite = true


func build_patrol_waypoints(pf: NavMeshPathfinder, center: Vector2) -> void:
	nav_pathfinder = pf
	patrol_waypoints.clear()
	var anchor: Vector2 = center
	if pf != null and pf.is_loaded() and not pf.is_point_walkable(anchor):
		anchor = pf.find_nearest_walkable(anchor)
	patrol_waypoints.append(anchor)
	var offsets: Array[Vector2] = [
		Vector2(128.0, -48.0),
		Vector2(-118.0, 62.0),
		Vector2(92.0, 88.0),
		Vector2(-132.0, -52.0),
		Vector2(150.0, 12.0),
		Vector2(0.0, -108.0),
	]
	for off: Vector2 in offsets:
		if patrol_waypoints.size() >= 4:
			break
		var cand: Vector2 = anchor + off
		if pf != null and pf.is_loaded():
			if not pf.is_point_walkable(cand):
				cand = pf.find_nearest_walkable(cand, anchor)
			if cand.distance_to(anchor) >= 44.0 and pf.is_point_walkable(cand) and pf.has_path(anchor, cand, 0.0, false):
				var too_close: bool = false
				for ex: Vector2 in patrol_waypoints:
					if ex.distance_to(cand) < 42.0:
						too_close = true
						break
				if not too_close:
					patrol_waypoints.append(cand)
		else:
			patrol_waypoints.append(cand)
	_wp_idx = 1 if patrol_waypoints.size() > 1 else 0


func sync_from_slot(slot_data: Dictionary) -> void:
	var was_active: bool = is_active
	is_active = bool(slot_data.get("active", true))
	is_apex = bool(slot_data.get("is_apex", false))
	encounter_id = str(slot_data.get("encounter_id", encounter_id))
	display_label = str(slot_data.get("label", display_label))
	cooldown_remaining_sec = maxf(0.0, float(slot_data.get("cooldown_remaining_sec", 0.0)))
	respawn_total_sec = maxf(1.0, float(slot_data.get("respawn_seconds", 90.0)))
	aggro_radius = 104.0 if is_apex else 84.0
	if is_active and not was_active:
		position = home_pos
		_wp_idx = 1 if patrol_waypoints.size() > 1 else 0
	elif not is_active:
		position = home_pos
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.visible = is_active
		var base_s: float = TARGET_VISUAL_HEIGHT / maxf(1.0, _sprite.texture.get_size().y)
		var mult: float = 1.24 if is_apex else 1.0
		_sprite.scale = Vector2(base_s * mult, base_s * mult)
		_sprite.modulate = Color(1.22, 0.78, 0.92, 1.0) if is_apex else Color.WHITE
	queue_redraw()


func set_highlighted(is_hi: bool) -> void:
	if highlighted != is_hi:
		highlighted = is_hi
		queue_redraw()


func get_respawn_progress() -> float:
	if is_active:
		return 1.0
	return clampf(1.0 - cooldown_remaining_sec / maxf(1.0, respawn_total_sec), 0.0, 1.0)


func get_last_step_distance() -> float:
	return _last_step_moved


func step_patrol(delta: float) -> Vector2:
	_t += delta
	_last_step_moved = 0.0
	if not is_active or patrol_waypoints.size() < 2:
		if not is_active:
			position = home_pos
		queue_redraw()
		return position
	if _pause_timer > 0.0:
		_pause_timer = maxf(0.0, _pause_timer - delta)
		queue_redraw()
		return position
	var tgt: Vector2 = patrol_waypoints[_wp_idx % patrol_waypoints.size()]
	var diff: Vector2 = tgt - position
	var dist: float = diff.length()
	if dist <= 10.0:
		_wp_idx = (_wp_idx + 1) % patrol_waypoints.size()
		_pause_timer = 0.45
		queue_redraw()
		return position
	var spd: float = patrol_speed * (1.18 if is_apex else 1.0)
	var step_vec: Vector2 = diff.normalized() * minf(dist, spd * delta)
	var prev: Vector2 = position
	if nav_pathfinder != null and nav_pathfinder.is_loaded():
		var next_p: Vector2 = nav_pathfinder.resolve_wasd_step(position, step_vec)
		if next_p.distance_to(prev) < 0.25:
			_wp_idx = (_wp_idx + 1) % patrol_waypoints.size()
		else:
			position = next_p
	else:
		position += step_vec
	_last_step_moved = position.distance_to(prev)
	if absf(step_vec.x) > 0.2:
		_facing_x = 1.0 if step_vec.x >= 0.0 else -1.0
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.flip_h = (_facing_x < 0.0)
		var bob: float = absf(sin(_t * 6.0)) * 4.0
		_sprite.position = Vector2(0.0, -bob)
	queue_redraw()
	return position


func _process(delta: float) -> void:
	step_patrol(delta)


func _draw() -> void:
	var pulse: float = 0.65 + 0.35 * sin(_t * 4.0 + float(slot_index) * 1.3)
	if not is_active:
		_draw_respawn_beacon(pulse)
		return
	# 1. Ground shadow & aggro perimeter ring
	var sh_rx: float = 34.0 if is_apex else 26.0
	var sh_ry: float = 13.0 if is_apex else 10.0
	var sh_pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(20):
		var a: float = float(i) * TAU / 20.0
		sh_pts.append(Vector2(cos(a) * sh_rx, sin(a) * sh_ry + 2.0))
	draw_colored_polygon(sh_pts, Color(0.02, 0.03, 0.06, 0.56))

	var ring_col: Color = Color("#FF467E") if is_apex else Color("#EF585C")
	var ring_pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(33):
		var a2: float = float(i) * TAU / 32.0
		ring_pts.append(Vector2(cos(a2) * aggro_radius, sin(a2) * aggro_radius * 0.50))
	draw_colored_polygon(ring_pts, Color(ring_col.r, ring_col.g, ring_col.b, (0.14 if is_apex else 0.08) * pulse))
	draw_polyline(ring_pts, Color(ring_col.r, ring_col.g, ring_col.b, (0.85 if highlighted or is_apex else 0.55) * pulse), 2.2 if is_apex else 1.5, true)

	if is_apex:
		var rot: float = _t * 2.2
		draw_arc(Vector2(0.0, -46.0), 46.0, rot, rot + PI * 1.1, 24, Color("#FF3B6B", 0.78 * pulse), 2.6, true)
		draw_arc(Vector2(0.0, -46.0), 54.0, -rot * 0.8, -rot * 0.8 + PI * 0.85, 24, Color("#C75CFF", 0.65 * pulse), 2.0, true)

	# 2. Sharp dark-sci-fi multi-limbed procedural silhouette fallback (when Track 1D PNG not yet merged)
	if not _using_painted_sprite:
		_draw_scifi_monster_silhouette(pulse)

	# 3. Tactical nameplate (always visible for Apex or when highlighted)
	var font: Font = UiTheme.get_ui_font_bold() if is_apex else UiTheme.get_ui_font()
	if font != null and (is_apex or highlighted):
		var tag_txt: String = ("【异变霸主野怪】%s" % display_label) if is_apex else display_label
		var fsz: int = 13 if is_apex else 12
		var tsz: Vector2 = font.get_string_size(tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
		var pill_y: float = -134.0 if is_apex else -118.0
		var pill: Rect2 = Rect2(-tsz.x * 0.5 - 10.0, pill_y, tsz.x + 20.0, 22.0)
		draw_rect(pill, Color(0.08, 0.03, 0.08, 0.92) if is_apex else Color(0.05, 0.08, 0.14, 0.90))
		draw_rect(pill, Color("#FF467E") if is_apex else Color("#F26868"), false, 1.6)
		draw_string(font, Vector2(pill.position.x + 10.0, pill.position.y + 15.5), tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color("#FFD6E4") if is_apex else Color("#FFE8C8"))


func _draw_scifi_monster_silhouette(pulse: float) -> void:
	var sx: float = _facing_x * (1.22 if is_apex else 1.0)
	var sy: float = 1.22 if is_apex else 1.0
	var stride: float = sin(_t * 6.5) * 6.0
	var body_bob: float = absf(sin(_t * 6.5)) * 3.5

	if is_mechanical:
		# Articulated quadruped dark-titanium hunter-killer mech (sharp angular plates, 4 piston legs, laser optic)
		var armor_dark: Color = Color("#1B2432") if not is_apex else Color("#281428")
		var armor_edge: Color = Color("#7A92AE") if not is_apex else Color("#FF5A8A")
		var core_glow: Color = Color("#FF4A4A") if not is_apex else Color("#FF2A7A")
		# 4 articulated angular spider/stalker legs
		var leg_specs: Array = [
			[Vector2(-16.0, -34.0), Vector2(-34.0, -22.0), Vector2(-28.0 + stride, 0.0)],
			[Vector2(-8.0, -30.0), Vector2(-20.0, -16.0), Vector2(-12.0 - stride, 2.0)],
			[Vector2(10.0, -30.0), Vector2(24.0, -16.0), Vector2(18.0 + stride, 2.0)],
			[Vector2(18.0, -34.0), Vector2(36.0, -22.0), Vector2(30.0 - stride, 0.0)],
		]
		for ls: Array in leg_specs:
			var p0: Vector2 = Vector2((ls[0] as Vector2).x * sx, (ls[0] as Vector2).y * sy - body_bob)
			var p1: Vector2 = Vector2((ls[1] as Vector2).x * sx, (ls[1] as Vector2).y * sy - body_bob * 0.5)
			var p2: Vector2 = Vector2((ls[2] as Vector2).x * sx, (ls[2] as Vector2).y * sy)
			draw_line(p0, p1, armor_dark, 5.5, true)
			draw_line(p1, p2, armor_edge, 3.6, true)
			draw_circle(p1, 3.5, armor_edge)
		# Angular armored hull + dorsal rail-cannon turret
		var hull: PackedVector2Array = PackedVector2Array([
			Vector2(-26.0 * sx, -38.0 * sy - body_bob),
			Vector2(-18.0 * sx, -66.0 * sy - body_bob),
			Vector2(6.0 * sx, -74.0 * sy - body_bob),
			Vector2(30.0 * sx, -58.0 * sy - body_bob),
			Vector2(24.0 * sx, -34.0 * sy - body_bob),
			Vector2(-12.0 * sx, -30.0 * sy - body_bob),
		])
		draw_colored_polygon(hull, armor_dark)
		var hrim: PackedVector2Array = hull.duplicate()
		hrim.append(hull[0])
		draw_polyline(hrim, armor_edge, 2.0, true)
		# Shoulder railgun barrel
		draw_line(
			Vector2(4.0 * sx, -66.0 * sy - body_bob),
			Vector2(38.0 * sx, -76.0 * sy - body_bob),
			Color("#A8BED4"), 4.2, true
		)
		# Crimson targeting scanner slit
		draw_line(
			Vector2(10.0 * sx, -52.0 * sy - body_bob),
			Vector2(25.0 * sx, -50.0 * sy - body_bob),
			Color(core_glow.r, core_glow.g, core_glow.b, 0.95 * pulse), 3.4, true
		)
		draw_circle(Vector2(18.0 * sx, -51.0 * sy - body_bob), 4.0, Color(1.0, 0.85, 0.85, 0.95))
	else:
		# Sharp chitinous/crystalline alien apex predator (horned carapace, 4 scythe limbs, glowing dorsal spines)
		var shell_dark: Color = Color("#1F1830") if not is_apex else Color("#341028")
		var shell_rim: Color = Color("#A86CE8") if not is_apex else Color("#FF4E8C")
		var bio_glow: Color = Color("#5CF2D6") if not is_apex else Color("#FF2D78")
		var limbs: Array = [
			[Vector2(-12.0, -34.0), Vector2(-34.0, -26.0), Vector2(-24.0 + stride, 0.0)],
			[Vector2(12.0, -34.0), Vector2(34.0, -26.0), Vector2(26.0 - stride, 0.0)],
			[Vector2(-6.0, -48.0), Vector2(-36.0, -56.0), Vector2(-42.0, -30.0 + stride * 0.5)],
			[Vector2(14.0, -48.0), Vector2(40.0, -58.0), Vector2(44.0, -32.0 - stride * 0.5)],
		]
		for lb: Array in limbs:
			var a0: Vector2 = Vector2((lb[0] as Vector2).x * sx, (lb[0] as Vector2).y * sy - body_bob)
			var a1: Vector2 = Vector2((lb[1] as Vector2).x * sx, (lb[1] as Vector2).y * sy - body_bob)
			var a2: Vector2 = Vector2((lb[2] as Vector2).x * sx, (lb[2] as Vector2).y * sy)
			draw_line(a0, a1, shell_dark, 5.0, true)
			draw_line(a1, a2, shell_rim, 3.2, true)
		var torso: PackedVector2Array = PackedVector2Array([
			Vector2(-20.0 * sx, -34.0 * sy - body_bob),
			Vector2(-24.0 * sx, -64.0 * sy - body_bob),
			Vector2(-8.0 * sx, -88.0 * sy - body_bob),
			Vector2(14.0 * sx, -82.0 * sy - body_bob),
			Vector2(28.0 * sx, -60.0 * sy - body_bob),
			Vector2(18.0 * sx, -32.0 * sy - body_bob),
		])
		draw_colored_polygon(torso, shell_dark)
		var trim: PackedVector2Array = torso.duplicate()
		trim.append(torso[0])
		draw_polyline(trim, shell_rim, 2.0, true)
		# Bioluminescent core & predator crest eyes
		draw_circle(Vector2(2.0 * sx, -56.0 * sy - body_bob), 6.5, Color(bio_glow.r, bio_glow.g, bio_glow.b, 0.85 * pulse))
		draw_circle(Vector2(16.0 * sx, -70.0 * sy - body_bob), 3.0, Color("#FFF3D4", 0.95))
		draw_circle(Vector2(22.0 * sx, -65.0 * sy - body_bob), 2.4, Color(bio_glow.r, bio_glow.g, bio_glow.b, 0.95))


func _draw_respawn_beacon(pulse: float) -> void:
	var prog: float = get_respawn_progress()
	var col: Color = Color("#5CF2F5")
	# Subtle ground beacon ring + radial respawn fill arc
	draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.26), 2.0, true)
	draw_arc(Vector2.ZERO, 24.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 24, Color(col.r, col.g, col.b, 0.92), 3.0, true)
	draw_circle(Vector2(0.0, -14.0), 5.0 + 1.5 * pulse, Color(col.r, col.g, col.b, 0.72 * pulse))
	draw_line(Vector2(0.0, 0.0), Vector2(0.0, -14.0), Color(col.r, col.g, col.b, 0.65), 2.0, true)
	var font: Font = UiTheme.get_ui_font()
	if font != null:
		var rem_sec: int = maxi(1, int(ceilf(cooldown_remaining_sec)))
		var txt: String = "刷新倒计时 %ds" % rem_sec
		var tsz: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
		var pill: Rect2 = Rect2(-tsz.x * 0.5 - 8.0, -44.0, tsz.x + 16.0, 20.0)
		draw_rect(pill, Color(0.02, 0.06, 0.11, 0.88))
		draw_rect(pill, Color(col.r, col.g, col.b, 0.72), false, 1.2)
		draw_string(font, Vector2(pill.position.x + 8.0, pill.position.y + 14.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#C6F6FF"))
