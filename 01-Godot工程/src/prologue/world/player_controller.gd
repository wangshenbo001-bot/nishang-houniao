class_name ProloguePlayerController
extends CharacterBody2D

signal step_tick

const SHEET_PATH: String = "res://assets/prologue/sprites/hero_417_sheet.png"
const MATURE_417_PATH: String = "res://assets/art/v3_flagship/actors/actor_417_mature.png"
const HAZARD_417_PATH: String = "res://assets/art/v3_flagship/actors/actor_417_hazard_field.png"
const TARGET_MATURE_HEIGHT: float = 118.0
const FRAME_W: int = 96
const FRAME_H: int = 128
const COLS: int = 4
const ROWS: int = 4
const ROW_NAMES: Array[String] = ["down", "left", "right", "up"]
const FOOT_OFFSET: Vector2 = Vector2(0.0, -54.0)

@export var move_speed: float = 225.0

var map_bounds: Vector2 = Vector2(1920.0, 1080.0)
var facing: String = "down"
var input_locked: bool = false
var mouse_walk_enabled: bool = true
var nav_pathfinder: NavMeshPathfinder = null
var sprite: AnimatedSprite2D = null
var mature_sprite: Sprite2D = null
var _seinen_node: Node2D = null
var _using_mature_cutout: bool = false
var _walk_phase: float = 0.0
var _idle_t: float = 0.0
var _is_moving: bool = false
var _facing_left: bool = false
var _is_hazard_field: bool = false
var current_region_posture: String = "ship_hub"
var active_actor_texture_path: String = ""
var _scanner_pulse_node: Node2D = null
var _jump_y_offset: float = 0.0
var _shadow_node: Node2D = null
var _dust_node: Node2D = null
var _dust_particles: Array[Dictionary] = []
var _dust_accum: float = 0.0
var _step_accum: float = 0.0
var _anim_ready: bool = false
var _mouse_walk_active: bool = false
var _mouse_walk_has_screen_pos: bool = false
var _mouse_walk_screen_pos: Vector2 = Vector2.ZERO
var _mouse_walk_test_override: bool = false
var _mouse_walk_test_pos: Vector2 = Vector2.ZERO
var _mouse_walk_screen_test_override: bool = false
var _mouse_walk_screen_test_pos: Vector2 = Vector2.ZERO
var _click_move_active: bool = false
var _nav_path: PackedVector2Array = PackedVector2Array()
var _nav_path_idx: int = 0
var _mouse_repath_accum: float = 0.0
var _jump_cd: float = 0.0
var _jump_tw: Tween = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	y_sort_enabled = false
	_ensure_visuals_and_collision()


func _ensure_visuals_and_collision() -> void:
	if _anim_ready:
		return
	_anim_ready = true
	_rng.seed = 41705

	var col: CollisionShape2D = CollisionShape2D.new()
	col.name = "FootCollision"
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 15.0
	col.shape = shape
	col.position = Vector2.ZERO
	add_child(col)

	_dust_node = Node2D.new()
	_dust_node.name = "FootDustLayer"
	_dust_node.z_index = -2
	_dust_node.draw.connect(_draw_dust)
	add_child(_dust_node)

	_shadow_node = Node2D.new()
	_shadow_node.name = "ContactShadow"
	_shadow_node.z_index = -1
	_shadow_node.draw.connect(_draw_shadow)
	add_child(_shadow_node)
	_shadow_node.queue_redraw()

	sprite = AnimatedSprite2D.new()
	sprite.name = "HeroSprite"
	sprite.centered = true
	sprite.offset = FOOT_OFFSET
	sprite.sprite_frames = build_hero_sprite_frames()
	# Keep AnimatedSprite2D built for backwards-compatible queries, hidden in favor of mature 6-head Seinen visual!
	sprite.visible = false
	add_child(sprite)
	sprite.play("idle_down")

	# v3.0.1 Regional 6-Head-Tall Seinen 417 Cutout (512x768 RGBA, Hub vs Planetary Hazard posture!)
	mature_sprite = Sprite2D.new()
	mature_sprite.name = "HeroMatureSprite"
	mature_sprite.centered = true
	add_child(mature_sprite)
	_scanner_pulse_node = Node2D.new()
	_scanner_pulse_node.name = "HazardScannerPulse"
	_scanner_pulse_node.z_index = 2
	_scanner_pulse_node.draw.connect(_draw_hazard_scanner_pulse)
	add_child(_scanner_pulse_node)
	apply_region_posture("")

	# Crisp 6-Head-Tall Adult Hard-Sci-Fi Seinen Silhouette Fallback (head = 15% height, ZERO Chibi dolls!)
	_seinen_node = Node2D.new()
	_seinen_node.name = "HeroSeinenSilhouette"
	_seinen_node.visible = not _using_mature_cutout
	_seinen_node.draw.connect(_draw_seinen_hero)
	add_child(_seinen_node)
	_seinen_node.queue_redraw()


func apply_region_posture(area_id: String) -> void:
	_is_hazard_field = PrologueTheme.is_hazard_field_area(area_id)
	current_region_posture = "hazard_field" if _is_hazard_field else "ship_hub"
	var chosen_path: String = PrologueTheme.resolve_actor_texture_path("417", area_id)
	if chosen_path == "" and ResourceLoader.exists(MATURE_417_PATH):
		chosen_path = MATURE_417_PATH
	active_actor_texture_path = chosen_path
	_using_mature_cutout = false
	if mature_sprite != null and chosen_path != "" and ResourceLoader.exists(chosen_path):
		var mtex: Texture2D = ResourceLoader.load(chosen_path) as Texture2D
		if mtex != null and mtex.get_size().y > 0.0:
			mature_sprite.texture = mtex
			var sc: float = TARGET_MATURE_HEIGHT / mtex.get_size().y
			mature_sprite.scale = Vector2(sc, sc)
			# Anchor feet precisely at NavMesh collision origin (0, 0)
			mature_sprite.offset = Vector2(0.0, -mtex.get_size().y * 0.48)
			mature_sprite.visible = true
			_using_mature_cutout = true
	if mature_sprite != null and not _using_mature_cutout:
		mature_sprite.visible = false
	if _seinen_node != null:
		_seinen_node.visible = not _using_mature_cutout
	if _scanner_pulse_node != null:
		_scanner_pulse_node.visible = _is_hazard_field and _using_mature_cutout
		_scanner_pulse_node.queue_redraw()


func _draw_hazard_scanner_pulse() -> void:
	if not _is_hazard_field or not _using_mature_cutout or _scanner_pulse_node == null:
		return
	var sx: float = -1.0 if _facing_left else 1.0
	var p: float = fposmod(_idle_t * 0.85, 1.0)
	var origin: Vector2 = Vector2(-14.0 * sx, -64.0)
	var r: float = 5.0 + p * 18.0
	var a: float = (1.0 - p) * 0.48
	_scanner_pulse_node.draw_arc(origin, r, 0.0, TAU, 20, Color(0.26, 0.88, 1.0, a), 1.5, true)
	_scanner_pulse_node.draw_circle(origin, 2.4, Color(0.45, 0.95, 1.0, 0.55 + 0.30 * sin(_idle_t * 4.6)))


func is_using_mature_cutout() -> bool:
	return _using_mature_cutout


func get_visual_height_px() -> float:
	return TARGET_MATURE_HEIGHT


func get_head_height_ratio() -> float:
	# 6-head-tall mature Seinen proportion: head = 15% of total height (<= 17%)
	return 0.15


func _draw_seinen_hero() -> void:
	if _seinen_node == null or _using_mature_cutout:
		return
	var sx: float = -1.0 if _facing_left else 1.0
	var stride: float = sin(_walk_phase * 9.5) * (7.5 if _is_moving else 0.0)
	var bob: float = absf(sin(_walk_phase * 9.5)) * (3.2 if _is_moving else 0.0) + _jump_y_offset
	var h: float = TARGET_MATURE_HEIGHT # 118px total height
	# Head = 15% height (~17.7px, radius ~8.8px) -> sleek 6-head-tall adult proportions!
	var coat_dark: Color = Color("#16212E")
	var coat_mid: Color = Color("#243648")
	var coat_rim: Color = Color("#6CE6F0")
	var arm_gold: Color = Color("#F5C35A")
	var arm_cyan: Color = Color("#3AF2FF")

	# Legs (48% height: y = -56..0)
	_seinen_node.draw_line(Vector2(-5.5 * sx, -52.0 - bob), Vector2((-6.5 + stride) * sx, -2.0 - _jump_y_offset), Color("#101720"), 6.0, true)
	_seinen_node.draw_line(Vector2(5.5 * sx, -52.0 - bob), Vector2((6.5 - stride) * sx, -2.0 - _jump_y_offset), Color("#182330"), 6.0, true)
	# Combat boots
	_seinen_node.draw_line(Vector2((-8.5 + stride) * sx, -2.0 - _jump_y_offset), Vector2((-1.5 + stride) * sx, -2.0 - _jump_y_offset), Color("#34495E"), 4.2, true)
	_seinen_node.draw_line(Vector2((3.5 - stride) * sx, -2.0 - _jump_y_offset), Vector2((10.5 - stride) * sx, -2.0 - _jump_y_offset), Color("#34495E"), 4.2, true)

	# Long tactical expedition coat + torso (y = -98..-42)
	var coat: PackedVector2Array = PackedVector2Array([
		Vector2(-12.5 * sx, -96.0 - bob),
		Vector2(12.5 * sx, -96.0 - bob),
		Vector2(15.5 * sx, -42.0 - bob),
		Vector2(-14.5 * sx, -40.0 - bob),
	])
	_seinen_node.draw_colored_polygon(coat, coat_dark)
	var trim: PackedVector2Array = coat.duplicate()
	trim.append(coat[0])
	_seinen_node.draw_polyline(trim, coat_mid, 1.8, true)
	# Shoulder harness & cyan chest telemetry stripe
	_seinen_node.draw_line(Vector2(-11.0 * sx, -92.0 - bob), Vector2(11.0 * sx, -70.0 - bob), coat_rim, 2.0, true)

	# Left organic arm + Right glowing negentropy prosthetic arm!
	_seinen_node.draw_line(Vector2(-12.5 * sx, -92.0 - bob), Vector2((-15.0 - stride * 0.6) * sx, -60.0 - bob), coat_mid, 4.6, true)
	_seinen_node.draw_line(Vector2(12.5 * sx, -92.0 - bob), Vector2((16.5 + stride * 0.6) * sx, -60.0 - bob), arm_gold, 5.0, true)
	_seinen_node.draw_circle(Vector2((16.5 + stride * 0.6) * sx, -60.0 - bob), 3.6, arm_cyan)

	# Neck & Adult 6-head proportioned head (head_h = 17.7px = 15% of 118px, y = -h..-100.3)
	_seinen_node.draw_line(Vector2(0.0, -96.0 - bob), Vector2(0.0, -101.0 - bob), Color("#D8B89E"), 4.2, true)
	var head_c: Vector2 = Vector2(0.5 * sx, -h + 9.0 - bob)
	_seinen_node.draw_circle(head_c, 8.6, Color("#E6C6AC"))
	# Sharp dark hair crown & visor highlight
	var hair: PackedVector2Array = PackedVector2Array([
		head_c + Vector2(-9.2 * sx, -1.0),
		head_c + Vector2(-7.0 * sx, -9.6),
		head_c + Vector2(5.0 * sx, -9.8),
		head_c + Vector2(9.4 * sx, -2.5),
		head_c + Vector2(4.0 * sx, -4.2),
		head_c + Vector2(-4.5 * sx, -3.5),
	])
	_seinen_node.draw_colored_polygon(hair, Color("#1A222E"))
	_seinen_node.draw_line(head_c + Vector2(2.0 * sx, -0.5), head_c + Vector2(7.5 * sx, -0.5), Color("#5CE6FF", 0.85), 1.8, true)


static func build_hero_sprite_frames() -> SpriteFrames:
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	var tex: Texture2D = PrologueTheme.load_tex(SHEET_PATH)
	for r: int in range(ROWS):
		var dir_name: String = ROW_NAMES[r]
		var idle_name: String = "idle_" + dir_name
		var walk_name: String = "walk_" + dir_name
		sf.add_animation(idle_name)
		sf.set_animation_loop(idle_name, true)
		sf.set_animation_speed(idle_name, 2.5)
		sf.add_animation(walk_name)
		sf.set_animation_loop(walk_name, true)
		sf.set_animation_speed(walk_name, 8.0)
		if tex != null:
			var f0: AtlasTexture = _make_atlas_frame(tex, 0, r)
			sf.add_frame(idle_name, f0)
			for c: int in range(COLS):
				sf.add_frame(walk_name, _make_atlas_frame(tex, c, r))
	return sf


static func _make_atlas_frame(tex: Texture2D, col: int, row: int) -> AtlasTexture:
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(float(col * FRAME_W), float(row * FRAME_H), float(FRAME_W), float(FRAME_H))
	return at


func _draw_shadow() -> void:
	if _shadow_node == null:
		return
	var pts: PackedVector2Array = PackedVector2Array()
	var rx: float = 21.0
	var ry: float = 9.0
	for i: int in range(20):
		var a: float = float(i) * TAU / 20.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry + 2.0))
	_shadow_node.draw_colored_polygon(pts, Color(0.02, 0.04, 0.08, 0.56))


func _draw_dust() -> void:
	if _dust_node == null or _dust_particles.is_empty():
		return
	for d: Dictionary in _dust_particles:
		var t: float = float(d["t"])
		var dur: float = maxf(0.05, float(d["dur"]))
		var u: float = clampf(t / dur, 0.0, 1.0)
		var local_p: Vector2 = to_local(d["world_pos"] as Vector2)
		var rad: float = lerpf(float(d["r0"]), float(d["r1"]), u)
		var alpha: float = (1.0 - u) * (1.0 - u) * float(d["a0"])
		_dust_node.draw_circle(local_p, rad, Color(0.76, 0.74, 0.70, alpha))


func _spawn_foot_dust(move_dir: Vector2) -> void:
	if _dust_particles.size() >= 18:
		_dust_particles.pop_front()
	var jitter: Vector2 = Vector2(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-2.0, 4.0))
	var drift: Vector2 = -move_dir * _rng.randf_range(12.0, 24.0) + Vector2(_rng.randf_range(-8.0, 8.0), -_rng.randf_range(6.0, 16.0))
	_dust_particles.append({
		"world_pos": global_position + jitter,
		"vel": drift,
		"t": 0.0,
		"dur": _rng.randf_range(0.28, 0.42),
		"r0": _rng.randf_range(2.6, 3.8),
		"r1": _rng.randf_range(6.2, 8.8),
		"a0": _rng.randf_range(0.18, 0.28),
	})


func _step_foot_dust(delta: float) -> void:
	if _dust_particles.is_empty():
		return
	var i: int = _dust_particles.size() - 1
	while i >= 0:
		var d: Dictionary = _dust_particles[i]
		var nt: float = float(d["t"]) + delta
		if nt >= float(d["dur"]):
			_dust_particles.remove_at(i)
		else:
			d["t"] = nt
			d["world_pos"] = (d["world_pos"] as Vector2) + (d["vel"] as Vector2) * delta
		i -= 1
	if _dust_node != null:
		_dust_node.queue_redraw()


func get_dust_particle_count() -> int:
	return _dust_particles.size()


func set_mouse_walk_target_for_test(active: bool, world_pos: Vector2 = Vector2.ZERO) -> void:
	_mouse_walk_test_override = active
	_mouse_walk_test_pos = world_pos


func set_mouse_walk_screen_pos_for_test(active: bool, screen_pos: Vector2 = Vector2.ZERO) -> void:
	_mouse_walk_screen_test_override = active
	_mouse_walk_screen_test_pos = screen_pos


## 将视口屏幕坐标（逻辑 1280x720 坐标，含 Camera2D 滚动偏移）换算到 2D 世界坐标。
func screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos


func set_nav_pathfinder(pf: NavMeshPathfinder) -> void:
	nav_pathfinder = pf
	clear_move_targets()


func clear_move_targets() -> void:
	_mouse_walk_active = false
	_mouse_walk_has_screen_pos = false
	_click_move_active = false
	_nav_path = PackedVector2Array()
	_nav_path_idx = 0
	_mouse_repath_accum = 0.0
	velocity = Vector2.ZERO


func get_active_nav_path() -> PackedVector2Array:
	return _nav_path


func set_click_move_target(world_pos: Vector2) -> bool:
	if input_locked:
		return false
	if nav_pathfinder != null and nav_pathfinder.is_loaded():
		var path: PackedVector2Array = nav_pathfinder.find_path(global_position, world_pos)
		if path.is_empty():
			_click_move_active = false
			_nav_path = PackedVector2Array()
			_nav_path_idx = 0
			return false
		_nav_path = path
		_nav_path_idx = 0
		_click_move_active = true
		return true
	if world_pos.distance_to(global_position) <= 14.0:
		return false
	_nav_path = PackedVector2Array([world_pos])
	_nav_path_idx = 0
	_click_move_active = true
	return true


func _unhandled_input(ev: InputEvent) -> void:
	if not mouse_walk_enabled or input_locked:
		return
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var ps: PrologueStateManager = get_node_or_null("/root/PrologueState") as PrologueStateManager
			if ps == null or not ps.busy:
				_mouse_walk_active = true
				_mouse_walk_has_screen_pos = true
				_mouse_walk_screen_pos = mb.position
				_mouse_repath_accum = 0.0
				var world_dest: Vector2 = screen_to_world(mb.position)
				set_click_move_target(world_dest)


func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_mouse_walk_active = false
			_mouse_walk_has_screen_pos = false
	elif ev is InputEventMouseMotion:
		var mm: InputEventMouseMotion = ev as InputEventMouseMotion
		if _mouse_walk_active:
			_mouse_walk_has_screen_pos = true
			_mouse_walk_screen_pos = mm.position


func compute_move_direction(kb_dir: Vector2) -> Vector2:
	if kb_dir.length_squared() > 0.001:
		_mouse_walk_active = false
		_mouse_walk_has_screen_pos = false
		_click_move_active = false
		_nav_path = PackedVector2Array()
		_nav_path_idx = 0
		return kb_dir
	if not mouse_walk_enabled:
		return Vector2.ZERO
	if _mouse_walk_test_override:
		var diff_t: Vector2 = _mouse_walk_test_pos - global_position
		return diff_t.normalized() if diff_t.length() > 14.0 else Vector2.ZERO
	if _mouse_walk_screen_test_override:
		var world_st: Vector2 = screen_to_world(_mouse_walk_screen_test_pos)
		var diff_st: Vector2 = world_st - global_position
		return diff_st.normalized() if diff_st.length() > 14.0 else Vector2.ZERO
	if _click_move_active and _nav_path_idx < _nav_path.size():
		while _nav_path_idx < _nav_path.size() and global_position.distance_to(_nav_path[_nav_path_idx]) <= 12.0:
			_nav_path_idx += 1
		if _nav_path_idx >= _nav_path.size():
			_click_move_active = false
			_nav_path = PackedVector2Array()
			_nav_path_idx = 0
			return Vector2.ZERO
		var diff_wp: Vector2 = _nav_path[_nav_path_idx] - global_position
		return diff_wp.normalized() if diff_wp.length() > 2.0 else Vector2.ZERO
	if _mouse_walk_active:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_mouse_walk_active = false
			_mouse_walk_has_screen_pos = false
			return Vector2.ZERO
		var world_target: Vector2 = screen_to_world(_mouse_walk_screen_pos) if _mouse_walk_has_screen_pos else get_global_mouse_position()
		var diff_m: Vector2 = world_target - global_position
		return diff_m.normalized() if diff_m.length() > 14.0 else Vector2.ZERO
	return Vector2.ZERO


func set_map_bounds(bounds: Vector2) -> void:
	map_bounds = Vector2(maxf(640.0, bounds.x), maxf(480.0, bounds.y))


func set_facing(dir_name: String) -> void:
	if ROW_NAMES.has(dir_name):
		facing = dir_name
		_play_anim(false)


## 火星低重力跳跃（S1）：朝当前朝向轻跳一小段，撞到碰撞会安全停住；只做表现，不穿墙。
func low_gravity_jump() -> void:
	if input_locked or _jump_cd > 0.0:
		return
	var dir: Vector2 = Vector2.ZERO
	match facing:
		"left":
			dir = Vector2(-1.0, 0.0)
		"right":
			dir = Vector2(1.0, 0.0)
		"up":
			dir = Vector2(0.0, -1.0)
		_:
			dir = Vector2(0.0, 1.0)
	_jump_cd = 0.5
	# 低重力：跳得比地球远一些；碰到导航边界或碰撞停住（不会穿墙/悬空）
	if nav_pathfinder != null and nav_pathfinder.is_loaded():
		var step_pos: Vector2 = global_position
		for _s: int in range(12):
			var cand: Vector2 = step_pos + dir * 8.0
			if nav_pathfinder.is_point_walkable(cand):
				step_pos = cand
			else:
				break
		global_position = step_pos
	else:
		move_and_collide(dir * 96.0)
	position.x = clampf(position.x, 28.0, map_bounds.x - 28.0)
	position.y = clampf(position.y, 48.0, map_bounds.y - 28.0)
	_spawn_foot_dust(dir)
	if sprite != null:
		if _jump_tw != null and _jump_tw.is_valid():
			_jump_tw.kill()
		sprite.offset = FOOT_OFFSET
		_jump_tw = create_tween()
		_jump_tw.set_trans(Tween.TRANS_SINE)
		_jump_tw.set_ease(Tween.EASE_OUT)
		_jump_tw.tween_property(sprite, "offset:y", FOOT_OFFSET.y - 36.0, 0.17)
		_jump_tw.set_ease(Tween.EASE_IN)
		_jump_tw.tween_property(sprite, "offset:y", FOOT_OFFSET.y, 0.27)


func teleport_to(world_pos: Vector2, face_dir: String = "") -> void:
	clear_move_targets()
	global_position = world_pos
	velocity = Vector2.ZERO
	if face_dir != "" and ROW_NAMES.has(face_dir):
		facing = face_dir
	_play_anim(false)


func _read_move_input() -> Vector2:
	var vx: float = 0.0
	var vy: float = 0.0
	var k_up: int = GameSettingsV3.get_keybind("move_up")
	var k_down: int = GameSettingsV3.get_keybind("move_down")
	var k_left: int = GameSettingsV3.get_keybind("move_left")
	var k_right: int = GameSettingsV3.get_keybind("move_right")
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or (k_left > 0 and Input.is_key_pressed(k_left as Key)):
		vx -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or (k_right > 0 and Input.is_key_pressed(k_right as Key)):
		vx += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or (k_up > 0 and Input.is_key_pressed(k_up as Key)):
		vy -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or (k_down > 0 and Input.is_key_pressed(k_down as Key)):
		vy += 1.0
	var v: Vector2 = Vector2(vx, vy)
	if v.length_squared() > 0.001:
		v = v.normalized()
	return v


func _physics_process(delta: float) -> void:
	_idle_t += delta
	if _jump_cd > 0.0:
		_jump_cd = maxf(0.0, _jump_cd - delta)
	_step_foot_dust(delta)
	var ps: PrologueStateManager = get_node_or_null("/root/PrologueState") as PrologueStateManager
	var st_busy: bool = ps.busy if ps != null else false
	if input_locked or st_busy:
		clear_move_targets()
		_dust_accum = 0.0
		_play_anim(false)
		return
	if _mouse_walk_active:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_mouse_walk_active = false
			_mouse_walk_has_screen_pos = false
		else:
			_mouse_repath_accum += delta
			if _mouse_repath_accum >= 0.12:
				_mouse_repath_accum = 0.0
				var drag_world: Vector2 = screen_to_world(_mouse_walk_screen_pos) if _mouse_walk_has_screen_pos else get_global_mouse_position()
				set_click_move_target(drag_world)
	var dir: Vector2 = compute_move_direction(_read_move_input())
	velocity = dir * move_speed
	if dir.length_squared() > 0.001:
		if absf(dir.x) > absf(dir.y) * 1.05:
			facing = "right" if dir.x > 0.0 else "left"
		else:
			facing = "down" if dir.y > 0.0 else "up"
		if nav_pathfinder != null and nav_pathfinder.is_loaded():
			var prev_pos: Vector2 = global_position
			var next_pos: Vector2 = nav_pathfinder.resolve_wasd_step(prev_pos, velocity * delta)
			global_position = next_pos
			if _click_move_active and next_pos.distance_to(prev_pos) < 0.2:
				_nav_path_idx += 1
				if _nav_path_idx >= _nav_path.size():
					clear_move_targets()
		else:
			move_and_slide()
		position.x = clampf(position.x, 28.0, map_bounds.x - 28.0)
		position.y = clampf(position.y, 48.0, map_bounds.y - 28.0)
		_play_anim(true)
		_dust_accum += delta
		if _dust_accum >= 0.11:
			_dust_accum = 0.0
			_spawn_foot_dust(dir)
			if _dust_node != null:
				_dust_node.queue_redraw()
		_step_accum += delta
		if _step_accum >= 0.31:
			_step_accum = 0.0
			step_tick.emit()
	else:
		_dust_accum = 0.06
		_step_accum = 0.22
		_play_anim(false)


func _play_anim(moving: bool) -> void:
	_is_moving = moving
	if facing == "left":
		_facing_left = true
	elif facing == "right":
		_facing_left = false
	if moving:
		_walk_phase += 0.016
	if mature_sprite != null and is_instance_valid(mature_sprite) and mature_sprite.texture != null:
		mature_sprite.flip_h = _facing_left
		var base_sc: float = TARGET_MATURE_HEIGHT / maxf(1.0, mature_sprite.texture.get_size().y)
		var stride_freq: float = 11.0 if _is_hazard_field else 9.2
		var stride_amp: float = 4.6 if _is_hazard_field else 3.2
		var bob_y: float = -absf(sin(_walk_phase * stride_freq)) * (stride_amp if moving else 0.0)
		var breath_rate: float = 3.2 if _is_hazard_field else 2.0
		var breath_amp: float = 0.016 if _is_hazard_field else 0.011
		var breathe: float = 1.0 + sin(_idle_t * breath_rate) * breath_amp
		mature_sprite.scale = Vector2(base_sc, base_sc * breathe)
		if _is_hazard_field:
			var sway: float = sin(_idle_t * 3.1) * 0.020
			var move_lean: float = ((-0.035 if _facing_left else 0.035) if moving else 0.0)
			mature_sprite.rotation = sway + move_lean
		else:
			mature_sprite.rotation = ((-0.015 if _facing_left else 0.015) if moving else 0.0)
		mature_sprite.position = Vector2(0.0, bob_y)
		if _scanner_pulse_node != null and _is_hazard_field:
			_scanner_pulse_node.position = Vector2(0.0, bob_y)
			_scanner_pulse_node.queue_redraw()
	if _seinen_node != null and is_instance_valid(_seinen_node) and _seinen_node.visible:
		_seinen_node.queue_redraw()
	if sprite == null or sprite.sprite_frames == null:
		return
	var target: String = ("walk_" if moving else "idle_") + facing
	if sprite.sprite_frames.has_animation(target) and sprite.animation != target:
		sprite.play(target)
