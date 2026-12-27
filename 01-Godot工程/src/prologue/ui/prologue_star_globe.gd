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
const ZOOM_MIN := 0.75
const ZOOM_MAX := 1.35

var worlds: Array = []
var ghosts: Array = []
var yaw := 0.35
var pitch := -0.1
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

var unlocked_fn: Callable   # 父节点给的判断：func(world) -> bool
var planet_nodes: Dictionary = {}   # id -> Sprite2D（星球贴图用节点画，_draw 里画贴图会变白）
var _shade_tex: GradientTexture2D = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shade_texture()
	_ghosts()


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


func setup(ws: Array, unlocked_check: Callable) -> void:
	worlds = ws
	unlocked_fn = unlocked_check
	for ch in planet_nodes.values():
		if is_instance_valid(ch):
			ch.queue_free()
	planet_nodes.clear()
	for w in worlds:
		var path := str(w.get("sprite", ""))
		if path == "" or not ResourceLoader.exists(path):
			continue
		var sp := Sprite2D.new()
		sp.texture = load(path)
		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(sp)
		planet_nodes[str(w["id"])] = sp
	queue_redraw()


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
		return Vector2(550.0, 382.0)
	return Vector2(size.x * 0.43, size.y * 0.53)


func _radius() -> float:
	if size.x < 10.0 or size.y < 10.0:
		return 230.0
	return minf(size.x * 0.27, size.y * 0.32)


func _project(v: Vector3) -> Dictionary:
	var r := _rotated(v)
	var scale_persp := FOV / (FOV - r.z)
	var p := _center() + Vector2(r.x, -r.y) * _radius() * zoom * scale_persp
	return {"pos": p, "depth": r.z, "scale": scale_persp * zoom}


# ---------------------------------------------------------------- 每帧

func _process(delta: float) -> void:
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
	_update_planet_nodes()
	queue_redraw()


# ---------------------------------------------------------------- 绘制

func _update_planet_nodes() -> void:
	for w in worlds:
		var id := str(w["id"])
		if not planet_nodes.has(id):
			continue
		var sp: Sprite2D = planet_nodes[id]
		var pr: Dictionary = _project(_world_pos3(w))
		var sc: float = float(pr["scale"])
		var depth: float = float(pr["depth"])
		var rad: float = 46.0 * sc
		var unlocked := _world_unlocked(w)
		sp.position = pr["pos"]
		var tw: float = float(sp.texture.get_width())
		sp.scale = Vector2(rad * 2.0 / tw, rad * 2.0 / tw)
		var alpha := 1.0 if unlocked else 0.85
		if depth < -0.2:
			alpha *= 0.55
		if unlocked:
			sp.modulate = Color(1, 1, 1, alpha)
		else:
			sp.modulate = Color(0.40, 0.42, 0.50, alpha)
		sp.z_index = int(depth * 100.0)


func _draw() -> void:
	_draw_sphere()
	_draw_links()
	_draw_planets()
	_draw_ghosts()


func _draw_sphere() -> void:
	var halo_r: float = _radius() * zoom * 1.42
	if _shade_tex != null:
		draw_texture_rect(_shade_tex, Rect2(_center() - Vector2(halo_r, halo_r), Vector2(halo_r * 2.0, halo_r * 2.0)), false, Color(1, 1, 1, 1))
	for i in 6:
		var rr := _radius() * zoom * (0.98 + 0.03 * float(i))
		draw_arc(_center(), rr, 0, TAU, 96, Color(0.30, 0.62, 0.60, 0.07), 2.0)
	# Crisp teal limb so the sphere silhouette stays readable over the nebula.
	draw_arc(_center(), _radius() * zoom, 0, TAU, 96, Color(0.33, 0.78, 0.72, 0.24), 2.0, true)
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
	planet_screen.clear()
	planet_scale.clear()
	planet_depth.clear()
	var order: Array = []
	for w in worlds:
		var p: Dictionary = _project(_world_pos3(w))
		var id := str(w["id"])
		planet_screen[id] = p["pos"]
		planet_scale[id] = p["scale"]
		planet_depth[id] = p["depth"]
		order.append(w)
	order.sort_custom(func(x, y): return float(planet_depth[x["id"]]) < float(planet_depth[y["id"]]))

	var font := get_theme_default_font()
	var placed_label_rects: Array[Rect2] = []
	for w in order:
		var id := str(w["id"])
		var p: Vector2 = planet_screen[id]
		var sc: float = planet_scale[id]
		var depth: float = planet_depth[id]
		var unlocked := _world_unlocked(w)
		var base_col := Color(str(w.get("color", "#6a86a8")))
		var rad := 46.0 * sc
		var alpha := 1.0 if unlocked else 0.6
		if depth < -0.2:
			alpha *= 0.55
		for g in 4:
			draw_circle(p, rad * (1.35 + 0.18 * g), Color(base_col.r, base_col.g, base_col.b, 0.05 * alpha))
		if not planet_nodes.has(id):
			draw_circle(p, rad, Color(base_col.r, base_col.g, base_col.b, alpha))
			draw_circle(p + Vector2(-rad * 0.25, -rad * 0.25), rad * 0.55, Color(1, 1, 1, 0.08 * alpha))
			draw_arc(p, rad, 0, TAU, 48, Color(1, 1, 1, 0.35 * alpha), 2.0)
		if id == selected_id:
			draw_arc(p, rad + 10.0 + sin(time * 4.0) * 2.0, 0, TAU, 48, ACCENT, 3.0)
		elif id == hover_id:
			draw_arc(p, rad + 8.0, 0, TAU, 48, Color(1, 1, 1, 0.6), 2.0)
		if font != null:
			var nm := str(w.get("name", id))
			var fs := int(26.0 * clampf(sc, 0.8, 1.2))
			var tw := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			# Keep labels clear of the right information panel, viewport edges, and sibling labels.
			var safe_w: float = maxf(80.0, size.x - RIGHT_PANEL_RESERVE)
			var lx: float = clampf(p.x - tw * 0.5, 8.0, maxf(8.0, safe_w - tw))
			var label_y: float = p.y + rad + 34.0
			var above: bool = false
			if label_y > size.y - 12.0:
				label_y = p.y - rad - 14.0
				above = true
			var lh: float = float(fs) + (24.0 if not unlocked else 6.0)
			var cand_rect := Rect2(lx - 6.0, label_y - float(fs), tw + 12.0, lh)
			var collides := false
			for prev_r: Rect2 in placed_label_rects:
				if cand_rect.intersects(prev_r):
					collides = true
					break
			if collides:
				var alt_y: float = (p.y + rad + 34.0) if above else (p.y - rad - 14.0)
				if alt_y >= float(fs) + 12.0 and alt_y <= size.y - 12.0:
					label_y = alt_y
					above = not above
					cand_rect = Rect2(lx - 6.0, label_y - float(fs), tw + 12.0, lh)
			placed_label_rects.append(cand_rect)
			draw_string(font, Vector2(lx, label_y), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(FG.r, FG.g, FG.b, alpha if unlocked else 0.6))
			if not unlocked:
				var lk := "未抵达"
				var lw := font.get_string_size(lk, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
				var lk_y: float = label_y - 22.0 if above else label_y + 24.0
				var lk_x: float = clampf(p.x - lw * 0.5, 8.0, maxf(8.0, safe_w - lw))
				draw_string(font, Vector2(lk_x, lk_y), lk, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.62, 0.62, 0.62, 0.9))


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


func snap_to_target() -> void:
	yaw = focus_target_yaw
	pitch = focus_target_pitch
	focusing = false
	queue_redraw()
