class_name PrologueStarGlobe
extends Control
## 星域球体（只负责画球和交互）：三维点投影到二维、拖动旋转、滚轮缩放、点星球。
## 由 StarMap（父节点）把数据喂进来，选中时发 planet_picked(id)。

signal planet_picked(id: String)

const FG := Color(0.86, 0.84, 0.78)
const ACCENT := Color(0.95, 0.78, 0.4)

# Adaptive layout: at 1280x720 this resolves to centre ~(550, 382), radius ~230,
# keeping the whole globe left of the 324px information panel. Recalculated from
# the live viewport so the globe never slides under the panel on other sizes.
const FOV := 3.0
const RIGHT_PANEL_RESERVE := 360.0
const TOP_TITLE_RESERVE := 96.0
const ZOOM_MIN := 0.75
const ZOOM_MAX := 1.35
const DEFAULT_YAW := 0.35
const DEFAULT_PITCH := -0.1
const LABEL_LAYER_Z := 200

var worlds: Array = []
var ghosts: Array = []
var yaw := DEFAULT_YAW
var pitch := DEFAULT_PITCH
var zoom := 1.0
var dragging := false
var drag_moved := 0.0
var last_mouse := Vector2.ZERO
var selected_id := ""
var hover_id := ""
var focus_target_yaw := 0.0
var focus_target_pitch := 0.0
var focusing := false
var time := 0.0

var planet_screen := {}
var planet_scale := {}
var planet_depth := {}
var planet_radius := {}
var planet_label_layouts: Array[Dictionary] = []
var planet_label_rects: Dictionary = {}

var unlocked_fn: Callable   # 父节点给的判断：func(world) -> bool
var name_fn: Callable       # 可选动态星球显示名：func(world) -> String（供第 13 颗防剧透）
var planet_alerts: Dictionary = {}  # id -> { "star_tide_surge": bool, "elite_bounty": bool, "vein_ready": bool }
var planet_nodes: Dictionary = {}   # id -> Sprite2D（星球贴图用节点画，_draw 里画贴图会变白）
var _exclusion_rects: Array[Rect2] = []
var _label_layer: Control = null
var _shade_tex: GradientTexture2D = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shade_texture()
	_ghosts()
	_ensure_label_layer()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and not worlds.is_empty():
		recompute_layout_now()


func _ensure_label_layer() -> void:
	if _label_layer != null and is_instance_valid(_label_layer):
		return
	_label_layer = Control.new()
	_label_layer.name = "PlanetLabelFrontLayer"
	_label_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label_layer.z_index = LABEL_LAYER_Z
	_label_layer.draw.connect(_draw_planet_labels)
	add_child(_label_layer)


func _build_shade_texture() -> void:
	# Soft dark halo behind the wireframe globe so it reads against bright nebula art.
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 0.82, 1.0])
	grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.58),
		Color(0.0, 0.0, 0.0, 0.42),
		Color(0.0, 0.0, 0.0, 0.14),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	_shade_tex = GradientTexture2D.new()
	_shade_tex.width = 128
	_shade_tex.height = 128
	_shade_tex.fill = GradientTexture2D.FILL_RADIAL
	_shade_tex.fill_from = Vector2(0.5, 0.5)
	_shade_tex.fill_to = Vector2(1.0, 0.5)
	_shade_tex.gradient = grad


func _ghosts() -> void:
	ghosts.clear()
	for i in 22:
		var y := 1.0 - 2.0 * (float(i) + 0.5) / 22.0
		var r := sqrt(maxf(0.0, 1.0 - y * y))
		var th := float(i) * 2.399963
		ghosts.append(Vector3(r * cos(th), y, r * sin(th)))


func setup(ws: Array, unlocked_check: Callable, name_resolver: Callable = Callable()) -> void:
	worlds = ws
	unlocked_fn = unlocked_check
	name_fn = name_resolver
	for ch in planet_nodes.values():
		if is_instance_valid(ch):
			ch.queue_free()
	planet_nodes.clear()
	for w in worlds:
		var wid: String = str(w.get("id", ""))
		var path := str(w.get("sprite", ""))
		var resolved_path := ""
		# v2.0 CH08 TOI-700 d Pink-Purple Amethyst-Aurora Planet sphere auto-binding (guarded for Wave 3B PNG drop)
		if wid == "toi_700_d" and ResourceLoader.exists(WorldExpansionRegistry.PINK_PLANET_SPHERE_PATH):
			resolved_path = WorldExpansionRegistry.PINK_PLANET_SPHERE_PATH
		elif path != "" and ResourceLoader.exists(path):
			resolved_path = path
		else:
			var fb_path := str(w.get("sprite_fallback", ""))
			if fb_path != "" and ResourceLoader.exists(fb_path):
				resolved_path = fb_path
		if resolved_path == "":
			continue
		var sp := Sprite2D.new()
		sp.texture = load(resolved_path)
		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(sp)
		planet_nodes[wid] = sp
	_ensure_label_layer()
	move_child(_label_layer, get_child_count() - 1)
	recompute_layout_now()


func set_planet_alerts(alerts_map: Dictionary) -> void:
	planet_alerts = alerts_map.duplicate(true)
	queue_redraw()


func set_exclusion_rects(rects: Array[Rect2]) -> void:
	_exclusion_rects = rects.duplicate()
	recompute_layout_now()


func get_planet_alerts() -> Dictionary:
	return planet_alerts.duplicate(true)


func get_label_layer_z_index() -> int:
	return _label_layer.z_index if (_label_layer != null and is_instance_valid(_label_layer)) else LABEL_LAYER_Z


func get_max_planet_sphere_z_index() -> int:
	var max_z: int = -999
	for sp_raw: Variant in planet_nodes.values():
		var sp: Sprite2D = sp_raw as Sprite2D
		if sp != null and is_instance_valid(sp):
			max_z = maxi(max_z, sp.z_index)
	return max_z


func get_min_planet_sphere_z_index() -> int:
	var min_z: int = 999
	for sp_raw: Variant in planet_nodes.values():
		var sp: Sprite2D = sp_raw as Sprite2D
		if sp != null and is_instance_valid(sp):
			min_z = mini(min_z, sp.z_index)
	return min_z


func get_drawn_sphere_diagnostics() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w_raw: Variant in worlds:
		var w: Dictionary = w_raw as Dictionary
		var id: String = str(w.get("id", ""))
		var sp: Sprite2D = planet_nodes.get(id, null) as Sprite2D
		if sp == null or not is_instance_valid(sp):
			continue
		var tex: Texture2D = sp.texture
		out.append({
			"id": id,
			"pos": sp.position,
			"radius": float(planet_radius.get(id, 0.0)),
			"depth": float(planet_depth.get(id, 0.0)),
			"alpha": sp.modulate.a,
			"z_index": sp.z_index,
			"visible": sp.visible,
			"tex_valid": tex != null,
			"tex_size": tex.get_size() if tex != null else Vector2.ZERO,
			"sprite_path": str(w.get("sprite", "")),
			"resource_path": tex.resource_path if tex != null else "",
		})
	return out


func get_planet_label_rects() -> Dictionary:
	return planet_label_rects.duplicate(true)


func get_planet_sphere_circles() -> Dictionary:
	var out: Dictionary = {}
	for w: Variant in worlds:
		var id: String = str((w as Dictionary).get("id", ""))
		if planet_screen.has(id):
			out[id] = {
				"pos": planet_screen[id],
				"radius": float(planet_radius.get(id, 46.0)),
				"depth": float(planet_depth.get(id, 0.0)),
			}
	return out


func recompute_layout_now() -> void:
	_update_planet_projections()
	_update_planet_nodes()
	_compute_planet_label_layouts()
	queue_redraw()
	if _label_layer != null and is_instance_valid(_label_layer):
		_label_layer.queue_redraw()


func _world_unlocked(w: Dictionary) -> bool:
	if unlocked_fn.is_valid():
		return bool(unlocked_fn.call(w))
	return true


# ---------------------------------------------------------------- 投影

func _rotated(v: Vector3) -> Vector3:
	var cy := cos(yaw)
	var sy := sin(yaw)
	var x1 := v.x * cy + v.z * sy
	var z1 := -v.x * sy + v.z * cy
	var cp := cos(pitch)
	var sp := sin(pitch)
	var y2 := v.y * cp - z1 * sp
	var z2 := v.y * sp + z1 * cp
	return Vector3(x1, y2, z2)


func _world_pos3(w: Dictionary) -> Vector3:
	var a: Array = w.get("pos3", [0.0, 0.0, 1.0])
	var v := Vector3(float(a[0]), float(a[1]), float(a[2]))
	if v.length() < 0.001:
		return Vector3(0, 0, 1)
	return v.normalized()


func _center() -> Vector2:
	if size.x < 10.0 or size.y < 10.0:
		return Vector2(480.0, 381.6)
	return Vector2(size.x * 0.375, size.y * 0.530)


func _radius() -> float:
	if size.x < 10.0 or size.y < 10.0:
		return 244.8
	return minf(size.x * 0.248, size.y * 0.340)


func _project(v: Vector3) -> Dictionary:
	var r := _rotated(v)
	var scale_persp := FOV / (FOV - r.z)
	var p := _center() + Vector2(r.x, -r.y) * _radius() * zoom * scale_persp
	return {"pos": p, "depth": r.z, "scale": scale_persp * zoom}


# ---------------------------------------------------------------- 每帧

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	time += delta
	if dragging:
		pass
	elif focusing:
		var dy := wrapf(focus_target_yaw - yaw, -PI, PI)
		yaw += dy * min(1.0, delta * 6.0)
		pitch += (focus_target_pitch - pitch) * min(1.0, delta * 6.0)
		if absf(dy) < 0.004 and absf(focus_target_pitch - pitch) < 0.004:
			focusing = false
	elif selected_id == "":
		yaw += delta * 0.04
	recompute_layout_now()


# ---------------------------------------------------------------- 绘制

func _update_planet_projections() -> void:
	planet_screen.clear()
	planet_scale.clear()
	planet_depth.clear()
	planet_radius.clear()
	for w in worlds:
		var id := str(w["id"])
		var pr: Dictionary = _project(_world_pos3(w))
		var sc: float = float(pr["scale"])
		var depth: float = float(pr["depth"])
		var depth_t: float = clampf((depth + 1.0) * 0.5, 0.0, 1.0)
		var rad: float = 30.0 * lerpf(0.76, 1.16, depth_t) * zoom
		if id == "guichao":
			rad = maxf(rad * 1.24, 38.0 * zoom)
		elif id == "earth":
			rad *= 1.08
		planet_screen[id] = pr["pos"]
		planet_scale[id] = sc
		planet_depth[id] = depth
		planet_radius[id] = rad


func _update_planet_nodes() -> void:
	for w in worlds:
		var id := str(w["id"])
		if not planet_nodes.has(id) or not planet_screen.has(id):
			continue
		var sp: Sprite2D = planet_nodes[id]
		var depth: float = float(planet_depth[id])
		var depth_t: float = clampf((depth + 1.0) * 0.5, 0.0, 1.0)
		var rad: float = float(planet_radius[id])
		var unlocked := _world_unlocked(w)
		sp.position = planet_screen[id]
		sp.visible = true
		var tw: float = maxf(1.0, float(sp.texture.get_width()))
		sp.scale = Vector2(rad * 2.0 / tw, rad * 2.0 / tw)
		var alpha := lerpf(0.88, 1.0, depth_t) if unlocked else 0.85
		if unlocked:
			sp.modulate = Color(1, 1, 1, alpha)
		else:
			sp.modulate = Color(0.46, 0.48, 0.56, alpha)
		# Keep all 14 spheres strictly > 0 so back-hemisphere planets never sink behind the opaque starfield backdrop (z=0).
		sp.z_index = 10 + clampi(int(roundf((depth + 1.0) * 50.0)), 0, 100)


func _draw() -> void:
	if planet_screen.size() != worlds.size():
		_update_planet_projections()
		_compute_planet_label_layouts()
	_draw_sphere()
	_draw_links()
	_draw_planets()
	_draw_ghosts()


func _draw_sphere() -> void:
	var ctr: Vector2 = _center()
	var rad: float = _radius() * zoom
	var halo_r: float = rad * 1.42
	if _shade_tex != null:
		draw_texture_rect(_shade_tex, Rect2(ctr - Vector2(halo_r, halo_r), Vector2(halo_r * 2.0, halo_r * 2.0)), false, Color(1, 1, 1, 1))
	for i in 6:
		var rr := rad * (0.98 + 0.03 * float(i))
		draw_arc(ctr, rr, 0, TAU, 96, Color(0.0, 0.82, 1.0, 0.075), 2.0)
	# Crisp electric-cyan cosmic limb + outer astrolabe telemetry orbital ring
	draw_arc(ctr, rad, 0, TAU, 96, Color(0.0, 0.90, 1.0, 0.30), 2.2, true)
	draw_arc(ctr, rad * 1.08, time * 0.10, time * 0.10 + PI * 0.58, 40, Color(1.0, 0.72, 0.19, 0.36), 1.8, true)
	draw_arc(ctr, rad * 1.08, time * 0.10 + PI, time * 0.10 + PI * 1.58, 40, Color(0.78, 0.36, 1.0, 0.34), 1.8, true)
	# Astrolabe compass ticks around limb
	for ti: int in range(36):
		var ta: float = time * 0.04 + TAU * float(ti) / 36.0
		var r0: float = rad * 1.01
		var r1: float = rad * (1.06 if (ti % 3 == 0) else 1.035)
		draw_line(ctr + Vector2(cos(ta), sin(ta)) * r0, ctr + Vector2(cos(ta), sin(ta)) * r1, Color(0.0, 0.90, 1.0, 0.28 if (ti % 3 == 0) else 0.14), 1.2, true)
	for lat in [-0.55, 0.0, 0.55]:
		_draw_lat_ring(lat)
	for lon in [0.0, 1.047, 2.094]:
		_draw_lon_ring(lon)


func _draw_lat_ring(lat: float) -> void:
	var r := sqrt(maxf(0.0, 1.0 - lat * lat))
	var pts := PackedVector2Array()
	for i in 49:
		var a := TAU * float(i) / 48.0
		var p: Dictionary = _project(Vector3(r * cos(a), lat, r * sin(a)))
		pts.append(p["pos"])
	draw_polyline(pts, Color(0.38, 0.70, 0.67, 0.18), 1.5, true)


func _draw_lon_ring(lon: float) -> void:
	var pts := PackedVector2Array()
	for i in 49:
		var a := TAU * float(i) / 48.0
		var v := Vector3(cos(a) * cos(lon), sin(a), cos(a) * sin(lon))
		var p: Dictionary = _project(v)
		pts.append(p["pos"])
	draw_polyline(pts, Color(0.38, 0.70, 0.67, 0.13), 1.0, true)


func _draw_links() -> void:
	if worlds.size() < 2:
		return
	var earth: Dictionary = worlds[0]
	for i in range(1, worlds.size()):
		var w: Dictionary = worlds[i]
		var a := _world_pos3(earth)
		var b := _world_pos3(w)
		var unlocked := _world_unlocked(w)
		var col := Color(0.95, 0.75, 0.35, 0.8) if unlocked else Color(0.55, 0.55, 0.6, 0.3)
		var prev := Vector2.ZERO
		var first := true
		for s in 25:
			var t := float(s) / 24.0
			var v := a.lerp(b, t).normalized()
			var p: Dictionary = _project(v)
			if not first:
				if s % 2 == 0:
					draw_line(prev, p["pos"], col, 2.5, true)
			prev = p["pos"]
			first = false


func _draw_planets() -> void:
	var order: Array = worlds.duplicate()
	order.sort_custom(func(x, y): return float(planet_depth.get(x["id"], 0.0)) < float(planet_depth.get(y["id"], 0.0)))
	for w in order:
		var id := str(w["id"])
		if not planet_screen.has(id):
			continue
		var p: Vector2 = planet_screen[id]
		var depth: float = float(planet_depth[id])
		var unlocked := _world_unlocked(w)
		var base_col := Color(str(w.get("color", "#6a86a8")))
		var rad: float = float(planet_radius[id])
		var depth_t: float = clampf((depth + 1.0) * 0.5, 0.0, 1.0)
		var alpha := lerpf(0.88, 1.0, depth_t) if unlocked else 0.6
		for g in 4:
			draw_circle(p, rad * (1.35 + 0.18 * g), Color(base_col.r, base_col.g, base_col.b, 0.05 * alpha))
		if id == "guichao" and unlocked:
			draw_arc(p, rad * 1.18, 0, TAU, 56, Color(0.95, 0.81, 0.48, 0.72), 2.0, true)
			draw_arc(p, rad * 1.34, 0, TAU, 56, Color(0.37, 0.78, 0.66, 0.36), 1.6, true)
		elif id == "toi_700_d":
			# Pink-Purple Amethyst-Aurora planetary halo ring
			draw_arc(p, rad * 1.16, 0, TAU, 56, Color(0.88, 0.45, 0.84, 0.62 * alpha), 1.9, true)
			draw_arc(p, rad * 1.30, 0, TAU, 56, Color(0.62, 0.34, 0.92, 0.32 * alpha), 1.4, true)
		if planet_alerts.has(id):
			var al_info: Dictionary = planet_alerts[id] as Dictionary
			if bool(al_info.get("star_tide_surge", false)):
				var pulse_r: float = rad + 6.0 + sin(time * 3.8) * 2.0
				draw_arc(p, pulse_r, 0.0, TAU, 44, Color(0.33, 0.86, 0.78, 0.78), 2.2, true)
			if bool(al_info.get("elite_bounty", false)):
				var bounty_r: float = rad + 7.5 + cos(time * 4.4) * 2.2
				draw_arc(p, bounty_r, 0.0, TAU, 44, Color(0.96, 0.44, 0.36, 0.82), 2.4, true)
			if bool(al_info.get("vein_ready", false)):
				draw_arc(p, rad + 4.0, -PI * 0.35, PI * 0.35, 16, Color(0.22, 0.88, 0.64, 0.78), 2.0, true)
				draw_arc(p, rad + 4.0, PI * 0.65, PI * 1.35, 16, Color(0.22, 0.88, 0.64, 0.78), 2.0, true)
		if not planet_nodes.has(id):
			draw_circle(p, rad, Color(base_col.r, base_col.g, base_col.b, alpha))
			draw_circle(p + Vector2(-rad * 0.25, -rad * 0.25), rad * 0.55, Color(1, 1, 1, 0.08 * alpha))
			draw_arc(p, rad, 0, TAU, 48, Color(1, 1, 1, 0.35 * alpha), 2.0)
		if id == selected_id:
			draw_arc(p, rad + 10.0 + sin(time * 4.0) * 2.0, 0, TAU, 48, ACCENT, 3.0)
		elif id == hover_id:
			draw_arc(p, rad + 8.0, 0, TAU, 48, Color(1, 1, 1, 0.6), 2.0)


static func _rect_circle_overlap_area(r: Rect2, c: Vector2, rad: float) -> float:
	var cx: float = clampf(c.x, r.position.x, r.end.x)
	var cy: float = clampf(c.y, r.position.y, r.end.y)
	var d: float = c.distance_to(Vector2(cx, cy))
	if d >= rad:
		return 0.0
	var pen: float = rad - d
	return pen * pen + pen * minf(r.size.x, r.size.y) * 0.35


static func _rect_overlap_area(a: Rect2, b: Rect2) -> float:
	if not a.intersects(b):
		return 0.0
	var inter: Rect2 = a.intersection(b)
	return inter.size.x * inter.size.y


func _safe_label_bounds() -> Rect2:
	var vw: float = size.x if size.x >= 100.0 else 1280.0
	var vh: float = size.y if size.y >= 100.0 else 720.0
	var safe_w: float = maxf(240.0, vw - RIGHT_PANEL_RESERVE - 12.0)
	return Rect2(10.0, TOP_TITLE_RESERVE, safe_w - 10.0, maxf(180.0, vh - TOP_TITLE_RESERVE - 12.0))


func _compute_planet_label_layouts() -> void:
	planet_label_layouts.clear()
	planet_label_rects.clear()
	var font: Font = UiTheme.get_ui_font()
	if font == null:
		font = get_theme_default_font()
	if font == null:
		return

	var safe: Rect2 = _safe_label_bounds()
	var spheres: Array[Dictionary] = []
	for w_raw: Variant in worlds:
		var w: Dictionary = w_raw as Dictionary
		var id: String = str(w.get("id", ""))
		if not planet_screen.has(id):
			continue
		spheres.append({
			"id": id,
			"pos": planet_screen[id] as Vector2,
			"radius": float(planet_radius[id]) + 5.0,
		})

	# Place front-most planets first so foreground labels get canonical anchors.
	var order: Array = worlds.duplicate()
	order.sort_custom(func(x, y): return float(planet_depth.get(x["id"], 0.0)) > float(planet_depth.get(y["id"], 0.0)))

	var placed: Array[Dictionary] = []
	for w_raw: Variant in order:
		var w: Dictionary = w_raw as Dictionary
		var id: String = str(w.get("id", ""))
		if not planet_screen.has(id):
			continue
		var p: Vector2 = planet_screen[id] as Vector2
		var sc: float = float(planet_scale[id])
		var depth: float = float(planet_depth[id])
		var rad: float = float(planet_radius[id])
		var unlocked: bool = _world_unlocked(w)
		var nm: String = str(name_fn.call(w)) if name_fn.is_valid() else str(w.get("name", id))
		var is_crown: bool = (id == "guichao" and unlocked)
		var lbl_font: Font = UiTheme.get_ui_font_bold() if is_crown else font
		if lbl_font == null:
			lbl_font = font
		var fs: int = 22 if is_crown else int(roundf(19.0 * clampf(sc, 0.84, 1.12)))
		var name_sz: Vector2 = lbl_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		var name_h: float = ceilf(lbl_font.get_height(fs))
		var sub_txt: String = "" if unlocked else "未抵达"
		var sub_fs: int = 14
		var sub_w: float = font.get_string_size(sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs).x if sub_txt != "" else 0.0
		var sub_h: float = ceilf(font.get_height(sub_fs)) + 2.0 if sub_txt != "" else 0.0
		var box_w: float = maxf(name_sz.x, sub_w) + 10.0
		var box_h: float = name_h + sub_h + 4.0

		var candidates: Array[Vector2] = []
		for ring_pad: float in [6.0, 16.0, 28.0, 44.0]:
			var gap: float = rad + ring_pad
			# Below, above, right, left, and 4 diagonals
			candidates.append(Vector2(p.x - box_w * 0.5, p.y + gap))
			candidates.append(Vector2(p.x - box_w * 0.5, p.y - gap - box_h))
			candidates.append(Vector2(p.x + gap, p.y - box_h * 0.5))
			candidates.append(Vector2(p.x - gap - box_w, p.y - box_h * 0.5))
			candidates.append(Vector2(p.x + gap * 0.72, p.y + gap * 0.72))
			candidates.append(Vector2(p.x - gap * 0.72 - box_w, p.y + gap * 0.72))
			candidates.append(Vector2(p.x + gap * 0.72, p.y - gap * 0.72 - box_h))
			candidates.append(Vector2(p.x - gap * 0.72 - box_w, p.y - gap * 0.72 - box_h))

		var best_rect: Rect2 = Rect2(
			clampf(p.x - box_w * 0.5, safe.position.x, safe.end.x - box_w),
			clampf(p.y + rad + 8.0, safe.position.y, safe.end.y - box_h),
			box_w,
			box_h
		)
		var best_score: float = 1e18
		for ci: int in range(candidates.size()):
			var raw_pos: Vector2 = candidates[ci]
			var clamped_pos: Vector2 = Vector2(
				clampf(raw_pos.x, safe.position.x, safe.end.x - box_w),
				clampf(raw_pos.y, safe.position.y, safe.end.y - box_h)
			)
			var cand_r: Rect2 = Rect2(clamped_pos, Vector2(box_w, box_h))
			var score: float = float(ci) * 1.5 + raw_pos.distance_to(clamped_pos) * 4.0 + cand_r.get_center().distance_to(p) * 0.12
			for sp: Dictionary in spheres:
				var ov_s: float = _rect_circle_overlap_area(cand_r, sp["pos"] as Vector2, float(sp["radius"]))
				if ov_s > 0.0:
					score += 20000.0 + ov_s * 50.0
			for prev: Dictionary in placed:
				var prev_r: Rect2 = (prev["rect"] as Rect2).grow(3.0)
				var ov_l: float = _rect_overlap_area(cand_r, prev_r)
				if ov_l > 0.0:
					score += 15000.0 + ov_l * 40.0
			for ex_r: Rect2 in _exclusion_rects:
				var ov_ex: float = _rect_overlap_area(cand_r, ex_r.grow(10.0))
				if ov_ex > 0.0:
					score += 25000.0 + ov_ex * 60.0
			if score < best_score:
				best_score = score
				best_rect = cand_r
				if score < 80.0:
					break

		var alpha: float = 1.0 if unlocked else 0.72
		if depth < -0.2:
			alpha = maxf(0.76, alpha * 0.85)
		placed.append({
			"id": id,
			"name": nm,
			"sub": sub_txt,
			"fs": fs,
			"sub_fs": sub_fs,
			"name_w": name_sz.x,
			"sub_w": sub_w,
			"ascent": lbl_font.get_ascent(fs),
			"name_h": name_h,
			"sub_ascent": font.get_ascent(sub_fs),
			"planet_pos": p,
			"planet_rad": rad,
			"unlocked": unlocked,
			"is_crown": is_crown,
			"alpha": alpha,
			"depth": depth,
			"rect": best_rect,
		})

	# Iterative 2D repulsion pass (label-vs-sphere + label-vs-label) to guarantee 0 occlusion / 0 overlap
	for _iter: int in range(24):
		var moved_any: bool = false
		for i: int in range(placed.size()):
			var ri: Rect2 = placed[i]["rect"] as Rect2
			var push: Vector2 = Vector2.ZERO
			# Repel from ALL planet spheres
			for sp: Dictionary in spheres:
				var sc_pos: Vector2 = sp["pos"] as Vector2
				var srad: float = float(sp["radius"])
				var near_pt: Vector2 = Vector2(
					clampf(sc_pos.x, ri.position.x, ri.end.x),
					clampf(sc_pos.y, ri.position.y, ri.end.y)
				)
				var diff: Vector2 = near_pt - sc_pos
				var dist: float = diff.length()
				if dist < srad:
					var dir: Vector2 = (diff / dist) if dist > 0.01 else ((ri.get_center() - sc_pos).normalized() if ri.get_center().distance_to(sc_pos) > 0.01 else Vector2(0.0, 1.0))
					push += dir * (srad - dist + 2.0)
			# Repel from ALL sibling labels
			for j: int in range(placed.size()):
				if i == j:
					continue
				var rj: Rect2 = (placed[j]["rect"] as Rect2).grow(3.0)
				if ri.intersects(rj):
					var inter: Rect2 = ri.intersection(rj)
					var ci: Vector2 = ri.get_center()
					var cj: Vector2 = rj.get_center()
					if inter.size.x < inter.size.y:
						var sgn_x: float = -1.0 if ci.x < cj.x else 1.0
						push.x += sgn_x * (inter.size.x * 0.55 + 1.5)
					else:
						var sgn_y: float = -1.0 if ci.y < cj.y else 1.0
						push.y += sgn_y * (inter.size.y * 0.55 + 1.5)
			# Repel from UI exclusion rects (e.g. ShipBridgeQuickBar)
			for ex_r: Rect2 in _exclusion_rects:
				var ex_pad: Rect2 = ex_r.grow(10.0)
				if ri.intersects(ex_pad):
					var inter_ex: Rect2 = ri.intersection(ex_pad)
					var ci_ex: Vector2 = ri.get_center()
					var ce_ex: Vector2 = ex_pad.get_center()
					if inter_ex.size.x < inter_ex.size.y:
						push.x += (-1.0 if ci_ex.x < ce_ex.x else 1.0) * (inter_ex.size.x + 4.0)
					else:
						push.y += (-1.0 if ci_ex.y < ce_ex.y else 1.0) * (inter_ex.size.y + 4.0)
			if push.length_squared() > 0.01:
				var new_pos: Vector2 = Vector2(
					clampf(ri.position.x + push.x, safe.position.x, safe.end.x - ri.size.x),
					clampf(ri.position.y + push.y, safe.position.y, safe.end.y - ri.size.y)
				)
				if new_pos.distance_squared_to(ri.position) > 0.01:
					placed[i]["rect"] = Rect2(new_pos, ri.size)
					moved_any = true
		if not moved_any:
			break

	# Draw back-to-front in the front label layer
	placed.sort_custom(func(a, b): return float(a["depth"]) < float(b["depth"]))
	planet_label_layouts = placed
	for item: Dictionary in placed:
		planet_label_rects[str(item["id"])] = item["rect"] as Rect2


func _draw_planet_labels() -> void:
	if _label_layer == null:
		return
	var font: Font = UiTheme.get_ui_font()
	if font == null:
		font = get_theme_default_font()
	if font == null:
		return
	var outline_col: Color = Color(0.01, 0.03, 0.04, 0.92)
	for item: Dictionary in planet_label_layouts:
		var r: Rect2 = item["rect"] as Rect2
		var p: Vector2 = item["planet_pos"] as Vector2
		var rad: float = float(item["planet_rad"])
		var alpha: float = float(item["alpha"])
		var unlocked: bool = bool(item["unlocked"])
		var fs: int = int(item["fs"])
		var nm: String = str(item["name"])
		var name_w: float = float(item["name_w"])
		var ascent: float = float(item["ascent"])
		# Subtle leader line if label was pushed well clear of sphere edge
		var near_pt: Vector2 = Vector2(
			clampf(p.x, r.position.x, r.end.x),
			clampf(p.y, r.position.y, r.end.y)
		)
		var gap_from_rim: float = near_pt.distance_to(p) - rad
		if gap_from_rim > 24.0:
			var rim_pt: Vector2 = p + (near_pt - p).normalized() * (rad + 4.0)
			_label_layer.draw_line(rim_pt, near_pt, Color(0.55, 0.80, 0.78, 0.38 * alpha), 1.2, true)
		var lx: float = r.position.x + (r.size.x - name_w) * 0.5
		var ly: float = r.position.y + 2.0 + ascent
		var is_crown: bool = bool(item.get("is_crown", false))
		var draw_font: Font = UiTheme.get_ui_font_bold() if is_crown else font
		if draw_font == null:
			draw_font = font
		var txt_col: Color = Color(ACCENT.r, ACCENT.g, ACCENT.b, alpha) if is_crown else (Color(FG.r, FG.g, FG.b, alpha) if unlocked else Color(0.70, 0.74, 0.76, alpha))
		_label_layer.draw_string_outline(draw_font, Vector2(lx, ly), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(outline_col.r, outline_col.g, outline_col.b, 0.92 * alpha))
		_label_layer.draw_string(draw_font, Vector2(lx, ly), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, txt_col)
		var sub_txt: String = str(item["sub"])
		if sub_txt != "":
			var sub_fs: int = int(item["sub_fs"])
			var sub_w: float = float(item["sub_w"])
			var slx: float = r.position.x + (r.size.x - sub_w) * 0.5
			var sly: float = r.position.y + 2.0 + float(item["name_h"]) + float(item["sub_ascent"])
			_label_layer.draw_string_outline(font, Vector2(slx, sly), sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs, 4, Color(outline_col.r, outline_col.g, outline_col.b, 0.88))
			_label_layer.draw_string(font, Vector2(slx, sly), sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs, Color(0.68, 0.72, 0.74, 0.92))


func _draw_ghosts() -> void:
	for g in ghosts:
		var p: Dictionary = _project(g)
		if p["depth"] < -0.35:
			continue
		var a: float = clampf((p["depth"] + 0.35) * 0.6, 0.05, 0.35)
		draw_circle(p["pos"], 3.5 * p["scale"], Color(0.75, 0.8, 0.9, a))


# ---------------------------------------------------------------- 交互

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				dragging = true
				drag_moved = 0.0
				last_mouse = mb.position
			else:
				dragging = false
				if drag_moved < 8.0:
					var id := _planet_at(mb.position)
					if id != "":
						planet_picked.emit(id)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			zoom = clampf(zoom * 1.08, ZOOM_MIN, ZOOM_MAX)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			zoom = clampf(zoom / 1.08, ZOOM_MIN, ZOOM_MAX)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if dragging:
			var d := mm.position - last_mouse
			last_mouse = mm.position
			drag_moved += d.length()
			yaw -= d.x * 0.006
			pitch = clampf(pitch + d.y * 0.006, -1.2, 1.2)
			focusing = false
		else:
			hover_id = _planet_at(mm.position)


func _planet_at(p: Vector2) -> String:
	var best := ""
	var best_d := 9999.0
	for w in worlds:
		var id := str(w["id"])
		if not planet_screen.has(id):
			continue
		var pp: Vector2 = planet_screen[id]
		var rad: float = 38.0 * float(planet_scale[id]) + 14.0
		var d := p.distance_to(pp)
		if d < rad and d < best_d:
			best = id
			best_d = d
	return best


## 把某颗星球转到正面
func focus_world(w: Dictionary) -> void:
	selected_id = str(w.get("id", ""))
	var v := _world_pos3(w)
	focus_target_yaw = atan2(-v.x, v.z)
	var z1 := sqrt(v.x * v.x + v.z * v.z)
	focus_target_pitch = atan2(v.y, z1)
	focusing = true


func clear_selection() -> void:
	selected_id = ""
	hover_id = ""
	focusing = false


func reset_view() -> void:
	yaw = DEFAULT_YAW
	pitch = DEFAULT_PITCH
	zoom = 1.0
	clear_selection()
	recompute_layout_now()


func snap_to_target() -> void:
	yaw = focus_target_yaw
	pitch = focus_target_pitch
	focusing = false
	recompute_layout_now()
