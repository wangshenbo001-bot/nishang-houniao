class_name NavMeshPathfinder
extends RefCounted

## Pixel-accurate 2D walkable NavMesh + AStarGrid2D pathfinder + smooth WASD curb-sliding.
## Backed by res://data/nav_masks.json (calibrated against all 50 painted map backgrounds).

const NAV_MASKS_PATH: String = "res://data/nav_masks.json"
const DEFAULT_CELL_SIZE: int = 24
const BORDER_MARGIN: float = 20.0
const SKY_CUTOFF_FRAC: float = 0.14

static var _cache_loaded: bool = false
static var _masks_by_area: Dictionary = {}

var area_id: String = ""
var map_size: Vector2 = Vector2(1920.0, 1080.0)
var cell_size: int = DEFAULT_CELL_SIZE
var grid_w: int = 80
var grid_h: int = 45
var astar: AStarGrid2D = null
var walkable_polygons: Array[PackedVector2Array] = []
var obstacle_polygons: Array[PackedVector2Array] = []
var wall_polygons: Array[PackedVector2Array] = []
var replace_walls: bool = false
var spawn_overrides: Dictionary = {}
var hotspot_overrides: Dictionary = {}
var bridge_links: Array = []
var _is_loaded: bool = false


static func clear_cache() -> void:
	_cache_loaded = false
	_masks_by_area = {}


static func ensure_masks_loaded(force_reload: bool = false) -> bool:
	if _cache_loaded and not force_reload:
		return not _masks_by_area.is_empty()
	_cache_loaded = true
	_masks_by_area = {}
	if not FileAccess.file_exists(NAV_MASKS_PATH):
		return false
	var raw: String = FileAccess.get_file_as_string(NAV_MASKS_PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var maps_var: Variant = (parsed as Dictionary).get("maps", {})
	if typeof(maps_var) == TYPE_DICTIONARY:
		_masks_by_area = maps_var as Dictionary
	return not _masks_by_area.is_empty()


static func get_all_calibrated_area_ids() -> Array[String]:
	ensure_masks_loaded()
	var out: Array[String] = []
	for k: Variant in _masks_by_area.keys():
		out.append(str(k))
	out.sort()
	return out


func is_loaded() -> bool:
	return _is_loaded and astar != null


func load_for_area(
	p_area_id: String,
	fallback_size: Vector2 = Vector2(1920.0, 1080.0),
	fallback_walls: Array[PackedVector2Array] = []
) -> bool:
	ensure_masks_loaded()
	area_id = p_area_id
	walkable_polygons.clear()
	obstacle_polygons.clear()
	wall_polygons.clear()
	spawn_overrides.clear()
	hotspot_overrides.clear()
	bridge_links.clear()
	replace_walls = false
	_is_loaded = false

	if _masks_by_area.has(p_area_id):
		var entry: Dictionary = _masks_by_area[p_area_id] as Dictionary
		var msz: Array = entry.get("map_size", [fallback_size.x, fallback_size.y]) as Array
		map_size = Vector2(float(msz[0]), float(msz[1])) if msz.size() >= 2 else fallback_size
		cell_size = maxi(8, int(entry.get("cell_size", DEFAULT_CELL_SIZE)))
		replace_walls = bool(entry.get("replace_walls", false))
		for wp_raw: Variant in (entry.get("walkable_polygons", []) as Array):
			var pv: PackedVector2Array = _json_to_poly(wp_raw)
			if pv.size() >= 3:
				walkable_polygons.append(pv)
		for op_raw: Variant in (entry.get("obstacle_polygons", []) as Array):
			if typeof(op_raw) == TYPE_DICTIONARY:
				var pv2: PackedVector2Array = _json_to_poly((op_raw as Dictionary).get("points", []))
				if pv2.size() >= 3:
					obstacle_polygons.append(pv2)
		for wl_raw: Variant in (entry.get("wall_polygons", []) as Array):
			var pv3: PackedVector2Array = _json_to_poly(wl_raw)
			if pv3.size() >= 3:
				wall_polygons.append(pv3)
		var sp_ov: Variant = entry.get("spawn_overrides", {})
		if typeof(sp_ov) == TYPE_DICTIONARY:
			for sk: Variant in (sp_ov as Dictionary).keys():
				var v_arr: Variant = (sp_ov as Dictionary)[sk]
				if typeof(v_arr) == TYPE_ARRAY and (v_arr as Array).size() >= 2:
					spawn_overrides[str(sk)] = Vector2(float((v_arr as Array)[0]), float((v_arr as Array)[1]))
		var hs_ov: Variant = entry.get("hotspot_overrides", {})
		if typeof(hs_ov) == TYPE_DICTIONARY:
			for hk: Variant in (hs_ov as Dictionary).keys():
				var h_arr: Variant = (hs_ov as Dictionary)[hk]
				if typeof(h_arr) == TYPE_ARRAY and (h_arr as Array).size() >= 2:
					hotspot_overrides[str(hk)] = Vector2(float((h_arr as Array)[0]), float((h_arr as Array)[1]))
		for lk_raw: Variant in (entry.get("bridge_links", []) as Array):
			if typeof(lk_raw) == TYPE_ARRAY and (lk_raw as Array).size() >= 2:
				var a_arr: Array = (lk_raw as Array)[0] as Array
				var b_arr: Array = (lk_raw as Array)[1] as Array
				if a_arr.size() >= 2 and b_arr.size() >= 2:
					bridge_links.append([
						Vector2(float(a_arr[0]), float(a_arr[1])),
						Vector2(float(b_arr[0]), float(b_arr[1])),
					])
	else:
		map_size = fallback_size
		cell_size = DEFAULT_CELL_SIZE
		walkable_polygons.append(PackedVector2Array([
			Vector2(BORDER_MARGIN, map_size.y * SKY_CUTOFF_FRAC),
			Vector2(map_size.x - BORDER_MARGIN, map_size.y * SKY_CUTOFF_FRAC),
			Vector2(map_size.x - BORDER_MARGIN, map_size.y - BORDER_MARGIN),
			Vector2(BORDER_MARGIN, map_size.y - BORDER_MARGIN),
		]))
		for fw: PackedVector2Array in fallback_walls:
			if fw.size() >= 3:
				obstacle_polygons.append(fw)
				wall_polygons.append(fw)

	_rebuild_astar_grid()
	_is_loaded = true
	return true


static func _json_to_poly(arr_var: Variant) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if typeof(arr_var) != TYPE_ARRAY:
		return out
	for pt_var: Variant in (arr_var as Array):
		if typeof(pt_var) == TYPE_ARRAY and (pt_var as Array).size() >= 2:
			var pt: Array = pt_var as Array
			out.append(Vector2(float(pt[0]), float(pt[1])))
	return out


func _rebuild_astar_grid() -> void:
	grid_w = maxi(1, int(floorf(map_size.x / float(cell_size))))
	grid_h = maxi(1, int(floorf(map_size.y / float(cell_size))))
	astar = AStarGrid2D.new()
	astar.region = Rect2i(0, 0, grid_w, grid_h)
	astar.cell_size = Vector2(float(cell_size), float(cell_size))
	astar.offset = Vector2(float(cell_size) * 0.5, float(cell_size) * 0.5)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()

	for gy: int in range(grid_h):
		for gx: int in range(grid_w):
			var cpos: Vector2 = cell_to_world(Vector2i(gx, gy))
			var ok: bool = is_point_walkable(cpos)
			astar.set_point_solid(Vector2i(gx, gy), not ok)


func world_to_cell(world_pos: Vector2) -> Vector2i:
	var gx: int = clampi(int(floorf(world_pos.x / float(cell_size))), 0, grid_w - 1)
	var gy: int = clampi(int(floorf(world_pos.y / float(cell_size))), 0, grid_h - 1)
	return Vector2i(gx, gy)


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(
		(float(cell.x) + 0.5) * float(cell_size),
		(float(cell.y) + 0.5) * float(cell_size)
	)


func is_cell_walkable(cell: Vector2i) -> bool:
	if astar == null:
		return true
	if cell.x < 0 or cell.y < 0 or cell.x >= grid_w or cell.y >= grid_h:
		return false
	return not astar.is_point_solid(cell)


func is_point_walkable(world_pos: Vector2) -> bool:
	if world_pos.x < BORDER_MARGIN or world_pos.x > map_size.x - BORDER_MARGIN:
		return false
	if world_pos.y < maxf(BORDER_MARGIN, map_size.y * SKY_CUTOFF_FRAC) or world_pos.y > map_size.y - BORDER_MARGIN:
		return false
	var inside_walk: bool = false
	for wp: PackedVector2Array in walkable_polygons:
		if Geometry2D.is_point_in_polygon(world_pos, wp):
			inside_walk = true
			break
	if not inside_walk:
		return false
	for op: PackedVector2Array in obstacle_polygons:
		if Geometry2D.is_point_in_polygon(world_pos, op):
			return false
	return true


func get_sky_walkable_cell_count() -> int:
	if astar == null:
		return 0
	var max_sky_row: int = int(floorf(float(grid_h) * SKY_CUTOFF_FRAC))
	var cnt: int = 0
	for gy: int in range(max_sky_row):
		for gx: int in range(grid_w):
			if not astar.is_point_solid(Vector2i(gx, gy)):
				cnt += 1
	return cnt


func _snap_cell_walkable(world_pos: Vector2) -> Vector2i:
	var c: Vector2i = world_to_cell(world_pos)
	if is_cell_walkable(c):
		return c
	var best_cell: Vector2i = Vector2i(-1, -1)
	var best_d2: float = 1e18
	for r: int in range(1, maxi(grid_w, grid_h)):
		var found_in_ring: bool = false
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if abs(dx) != r and abs(dy) != r:
					continue
				var nc: Vector2i = Vector2i(c.x + dx, c.y + dy)
				if not is_cell_walkable(nc):
					continue
				var wp: Vector2 = cell_to_world(nc)
				var d2: float = wp.distance_squared_to(world_pos)
				if d2 < best_d2:
					best_d2 = d2
					best_cell = nc
					found_in_ring = true
		if found_in_ring:
			return best_cell
	return c


## Projects any world coordinate (e.g. click on cliff edge or console) to the nearest walkable floor tile.
## When reachable_from is supplied (x >= 0), guarantees the projected tile has a valid A* path from reachable_from!
func find_nearest_walkable(world_pos: Vector2, reachable_from: Vector2 = Vector2(-1.0, -1.0)) -> Vector2:
	if astar == null:
		return world_pos
	var start_cell: Vector2i = _snap_cell_walkable(reachable_from) if reachable_from.x >= 0.0 else Vector2i(-1, -1)
	if is_point_walkable(world_pos):
		var direct_cell: Vector2i = world_to_cell(world_pos)
		if start_cell.x < 0 or (is_cell_walkable(direct_cell) and not astar.get_id_path(start_cell, direct_cell).is_empty()):
			return world_pos

	var base_cell: Vector2i = world_to_cell(world_pos)
	var best_pos: Vector2 = world_pos
	var best_d2: float = 1e18
	var found: bool = false
	for r: int in range(0, maxi(grid_w, grid_h)):
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if r > 0 and abs(dx) != r and abs(dy) != r:
					continue
				var nc: Vector2i = Vector2i(base_cell.x + dx, base_cell.y + dy)
				if not is_cell_walkable(nc):
					continue
				if start_cell.x >= 0 and astar.get_id_path(start_cell, nc).is_empty():
					continue
				var wp: Vector2 = cell_to_world(nc)
				var d2: float = wp.distance_squared_to(world_pos)
				if d2 < best_d2:
					best_d2 = d2
					best_pos = wp
					found = true
		if found:
			return best_pos
	return cell_to_world(_snap_cell_walkable(world_pos))


func _has_line_of_sight(a: Vector2, b: Vector2) -> bool:
	var dist: float = a.distance_to(b)
	if dist <= 1.0:
		return is_point_walkable(b)
	var steps: int = maxi(2, int(ceilf(dist / 10.0)))
	for i: int in range(1, steps + 1):
		var t: float = float(i) / float(steps)
		if not is_point_walkable(a.lerp(b, t)):
			return false
	return true


## Computes a smooth, string-pulled A* waypoint path from from_pos to to_pos (auto-projecting blocked clicks).
func find_path(from_pos: Vector2, to_pos: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if astar == null:
		out.append(to_pos)
		return out
	var proj_to: Vector2 = find_nearest_walkable(to_pos, from_pos)
	if from_pos.distance_to(proj_to) <= 6.0:
		return out
	# Fast path: direct walkable line of sight needs only 1 waypoint!
	if is_point_walkable(from_pos) and _has_line_of_sight(from_pos, proj_to):
		out.append(proj_to)
		return out

	var s_cell: Vector2i = _snap_cell_walkable(from_pos)
	var g_cell: Vector2i = _snap_cell_walkable(proj_to)
	if not is_cell_walkable(s_cell) or not is_cell_walkable(g_cell):
		return out
	var raw_pts: PackedVector2Array = astar.get_point_path(s_cell, g_cell)
	if raw_pts.is_empty():
		return out
	if is_point_walkable(proj_to):
		raw_pts[raw_pts.size() - 1] = proj_to

	# Line-of-sight string-pulling to eliminate stair-step zigzags
	var smoothed: PackedVector2Array = PackedVector2Array()
	var anchor: Vector2 = from_pos if is_point_walkable(from_pos) else raw_pts[0]
	var idx: int = 0
	while idx < raw_pts.size():
		var furthest: int = idx
		var probe: int = raw_pts.size() - 1
		while probe > idx:
			if _has_line_of_sight(anchor, raw_pts[probe]):
				furthest = probe
				break
			probe -= 1
		var next_wp: Vector2 = raw_pts[furthest]
		if next_wp.distance_to(anchor) > 4.0:
			smoothed.append(next_wp)
		anchor = next_wp
		if furthest == raw_pts.size() - 1:
			break
		idx = furthest + 1
	return smoothed


## Tests whether from_pos can reach to_pos (or any floor tile within interact_radius - 16px).
## Supports bridge_links (e.g. p3_bridge rope hop) when allow_bridge_links is true.
func has_path(from_pos: Vector2, to_pos: Vector2, interact_radius: float = 0.0, allow_bridge_links: bool = true) -> bool:
	if astar == null:
		return true
	var start_cells: Array[Vector2i] = []
	var s0: Vector2i = _snap_cell_walkable(from_pos)
	if not is_cell_walkable(s0):
		return false
	start_cells.append(s0)

	# Expand reachable island starts via any bridge_links reachable from s0
	if allow_bridge_links and not bridge_links.is_empty():
		for lk: Array in bridge_links:
			var a: Vector2i = _snap_cell_walkable(lk[0] as Vector2)
			var b: Vector2i = _snap_cell_walkable(lk[1] as Vector2)
			if is_cell_walkable(a) and is_cell_walkable(b):
				if not astar.get_id_path(s0, a).is_empty():
					start_cells.append(b)
				if not astar.get_id_path(s0, b).is_empty():
					start_cells.append(a)

	var g_center: Vector2i = world_to_cell(to_pos)
	if is_cell_walkable(g_center):
		for sc: Vector2i in start_cells:
			if not astar.get_id_path(sc, g_center).is_empty():
				return true

	if interact_radius <= 0.0:
		return false
	var eff_rad: float = maxf(20.0, interact_radius - 16.0)
	var gr: int = int(ceilf(eff_rad / float(cell_size))) + 1
	for dy: int in range(-gr, gr + 1):
		for dx: int in range(-gr, gr + 1):
			var nc: Vector2i = Vector2i(g_center.x + dx, g_center.y + dy)
			if not is_cell_walkable(nc):
				continue
			if cell_to_world(nc).distance_to(to_pos) > eff_rad:
				continue
			for sc2: Vector2i in start_cells:
				if not astar.get_id_path(sc2, nc).is_empty():
					return true
	return false


## Smooth WASD curb-hugging movement solver:
## Tests full step -> independent X/Y slide -> angled tangent slides along diagonal painted curbs.
func resolve_wasd_step(current_pos: Vector2, desired_delta: Vector2) -> Vector2:
	if desired_delta.length_squared() <= 0.000001:
		return current_pos
	var full: Vector2 = current_pos + desired_delta
	if is_point_walkable(full):
		return full

	# Recovery if character somehow spawned/teleported slightly on the edge of unwalkable space
	if not is_point_walkable(current_pos):
		var safe: Vector2 = find_nearest_walkable(current_pos)
		var to_safe: Vector2 = safe - current_pos
		if to_safe.length() > 0.5:
			return current_pos + to_safe.normalized() * minf(to_safe.length(), desired_delta.length() * 1.2)
		return safe

	# Try independent X and Y axis slides first
	var try_x: Vector2 = current_pos + Vector2(desired_delta.x, 0.0)
	var try_y: Vector2 = current_pos + Vector2(0.0, desired_delta.y)
	var x_ok: bool = absf(desired_delta.x) > 0.05 and is_point_walkable(try_x)
	var y_ok: bool = absf(desired_delta.y) > 0.05 and is_point_walkable(try_y)
	if x_ok and not y_ok:
		return try_x
	if y_ok and not x_ok:
		return try_y
	if x_ok and y_ok:
		return try_x if absf(desired_delta.x) >= absf(desired_delta.y) else try_y

	# Diagonal curb tangent sliding: test rotated directions (±22°, ±42°, ±62°, ±78°)
	var step_len: float = desired_delta.length()
	var dir_n: Vector2 = desired_delta / step_len
	for deg: float in [22.0, 42.0, 62.0, 78.0]:
		var rad: float = deg_to_rad(deg)
		var slide_scale: float = maxf(0.32, cos(rad))
		var cand_a: Vector2 = current_pos + dir_n.rotated(rad) * step_len * slide_scale
		var cand_b: Vector2 = current_pos + dir_n.rotated(-rad) * step_len * slide_scale
		var a_ok: bool = is_point_walkable(cand_a)
		var b_ok: bool = is_point_walkable(cand_b)
		if a_ok and not b_ok:
			return cand_a
		if b_ok and not a_ok:
			return cand_b
		if a_ok and b_ok:
			# Pick candidate closest to desired target
			return cand_a if cand_a.distance_squared_to(full) <= cand_b.distance_squared_to(full) else cand_b

	# Fractional step up to the curb edge so there is zero gap before wall
	for frac: float in [0.6, 0.3]:
		var partial: Vector2 = current_pos + desired_delta * frac
		if is_point_walkable(partial):
			return partial

	return current_pos
