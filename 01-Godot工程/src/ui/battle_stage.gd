class_name BattleStage
extends Control

signal tile_clicked(tile_index: int)
signal tile_hovered(tile_index: int)

const GRID_W: int = 6
const GRID_H: int = 3
const GRID_SIZE: int = 18
const ROW_LABELS: Array[String] = ["后排", "中排", "前排"]
const SAFE_TOP_Y: float = 170.0 # below top bar (0..54) + unit info bar (58..166)
const SAFE_BOTTOM_PAD: float = 240.0 # bottom hand console is 236 px tall
const OCCLUDER_ALPHA: float = 0.32

# Explicit Stage Z-Index hierarchy (within _arena_panel.z_index = 0)
const Z_BG: int = 0
const Z_BACK_ATMO: int = 1
const Z_GRID: int = 2
const Z_GROUND_FX: int = 3
const Z_SUMMONS: int = 4
const Z_UNIT_BASE: int = 5 # rows y=0..2 -> 5, 6, 7
const Z_UNIT_ACTING: int = 8
const Z_UNIT_HOVER: int = 9
const Z_FRONT_ATMO: int = 10

## Per-backdrop floor calibration (normalised to screen-space after stage_atmosphere.gdshader bg_y_shift).
## Single source of truth lives in ArtRegistry.BACKDROP_FLOOR_META (29/29 PIL-verified backdrops).
const BG_GRID: Dictionary = ArtRegistry.BACKDROP_FLOOR_META
const BG_GRID_DEFAULT: Dictionary = ArtRegistry.BACKDROP_FLOOR_META_DEFAULT
const ROW_DEPTH_SCALES: Array[float] = [0.90, 0.98, 1.07]

const UNIT_HEIGHT_SCALE: Dictionary = {
	"barrel": 0.56,
	"force_wall": 0.74,
	"hound_unit": 0.58,
	"raider_unit": 0.84,
	"riot_unit": 0.86,
	"mortar_unit": 0.82,
	"417": 0.94,
	"rail_enforcer": 0.96,
	"steam_walker": 1.00,
	"boss_phase_hunter": 1.02,
	"boss_sweeper": 1.04,
	"boss_arbiter": 1.10,
	"boss_smelter": 1.12,
	"mars_sweeper": 0.86,
	"mars_maintenance": 0.94,
	"boss_mars_seeder": 1.24,
	"venus_pressure_valve": 0.90,
	"venus_furnace_unit": 0.96,
	"venus_recycler": 0.88,
	"boss_a1": 1.29,
	"proxima_day_guard": 0.92,
	"proxima_stalker": 0.88,
	"boss_b1": 1.28,
	"tauceti_sweeper": 0.88,
	"tauceti_reclaimer": 0.94,
	"boss_c1": 1.28,
	"teegarden_patrol": 0.90,
	"teegarden_recycler": 0.95,
	"boss_t1": 1.28,
	"trappist_mag_guard": 0.92,
	"trappist_reclaimer": 0.95,
	"boss_e1": 1.28,
	"lhs_ore_hauler": 0.90,
	"lhs_mine_guard": 0.95,
	"boss_l1": 1.28,
	"toi700_night_guard": 0.90,
	"toi700_reclaimer": 0.95,
	"boss_n1": 1.28,
	"k218b_diver": 0.92,
	"k218b_biomass": 0.90,
	"boss_d1": 1.28,
	"k186_coast_guard": 0.92,
	"k186_reclaimer": 0.95,
	"boss_furnace": 1.28,
	"k442_long_guard": 0.92,
	"k442_reclaimer": 0.95,
	"boss_k11": 1.28,
	"k452_guard": 0.92,
	"k452_reclaimer": 0.95,
	"boss_p12": 1.28,
	"earth_guard": 0.92,
	"earth_reclaimer": 0.95,
	"boss_fann": 1.26,
	"boss_shepherd": 1.30,
	"boss_keeper": 1.28,
	"warden_mars_digger": 1.16,
	"warden_venus_press": 1.18,
	"warden_proxima_flare": 1.16,
	"warden_toi700_crystal": 1.18,
	"warden_k218b_leviathan": 1.20,
	"warden_earth_sentinel": 1.20,
	"v3_mars_sand_skirmisher": 0.86,
	"v3_mars_rail_mortar": 0.84,
	"v3_venus_acid_condenser": 0.90,
	"v3_venus_steam_lancer": 0.94,
	"v3_proxima_flare_drone": 0.90,
	"v3_proxima_shadow_hound": 0.86,
	"v3_tauceti_shrapnel_ram": 0.88,
	"v3_tauceti_sling_turret": 0.92,
	"v3_teegarden_magma_strider": 0.90,
	"v3_teegarden_vent_blaster": 0.92,
	"v3_trappist_arc_pylon": 0.92,
	"v3_trappist_pulse_hound": 0.90,
	"v3_lhs_grav_crusher": 0.88,
	"v3_lhs_anchor_drone": 0.92,
	"v3_toi700_frost_blade": 0.90,
	"v3_toi700_crystal_turret": 0.92,
	"v3_k218_abyss_leech": 0.88,
	"v3_k218_hydro_turret": 0.92,
	"v3_k186_frost_sentinel": 0.92,
	"v3_k186_geyser_mortar": 0.92,
	"v3_k442_tide_lancer": 0.92,
	"v3_k442_prism_weaver": 0.92,
	"v3_k452_chrono_warden": 0.92,
	"v3_k452_void_reclaimer": 0.92,
	"v3_earth_dome_praetorian": 0.92,
	"v3_earth_relay_enforcer": 0.94,
	"v3_guichao_echo_sentinel": 0.94,
	"v3_guichao_amber_weaver": 0.96,
}

var _state: BattleState = null
var _bg_rect: TextureRect = null
var _bg_mat: ShaderMaterial = null
var _back_atmo: Control = null
var _stage_overlay: Control = null
var _front_fx_overlay: Control = null
var _front_atmo: Control = null
var _summon_holder: Control = null
var _tokens: Dictionary[String, UnitToken] = {}
var vfx_director: CardVfxDirector = null
var _legal_tiles: Array[int] = []
var _is_targeting: bool = false
var _hover_tile: int = -1
var _hovered_enemy_uid: int = -1
var _external_hovered_enemy_uid: int = -1
var _hovered_enemy_attack_tiles: Array[int] = []
var _hovered_enemy_attack_dmg: int = 0
var _hovered_enemy_intent_tag: String = ""
var _hovered_enemy_intent_col: Color = Color("#FF6B63")
var _preview_card_tiles: Array[int] = []
var _preview_card_kind: String = "" # move | push | attack | prosthetic | ""
var _preview_card_show_danger: bool = false
var grid_overlay_alpha: float = 0.0
var _grid_overlay_target: float = 0.0
var _grid_overlay_tween: Tween = null
var _danger_dmg_map: Dictionary[int, int] = {}
var _preview_push_delta: int = 0
var _preview_push_tile: int = -1
var _hover_unit_key: String = ""
var _layout_mode: String = ""

var _active_enemy_uid: int = -1
var _active_enemy_tiles: Array[int] = []
var _active_action_bubble: String = ""
var _active_is_pursuit: bool = false
var _active_move_dest: int = -1
var _preview_tile_overrides: Dictionary[int, Dictionary] = {}

var _anim_t: float = 0.0
var _combo_step: int = 0
var _intro_bg_tween: Tween = null
var _fx_glow_tex: GradientTexture2D = null
var _back_particles: Array[Dictionary] = []
var _front_particles: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(960.0, 360.0)

	_bg_rect = TextureRect.new()
	_bg_rect.z_index = Z_BG
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg_sh: Shader = load("res://src/shaders/stage_atmosphere.gdshader") as Shader
	if bg_sh != null:
		_bg_mat = ShaderMaterial.new()
		_bg_mat.shader = bg_sh
		_bg_rect.material = _bg_mat
	add_child(_bg_rect)

	# Depth layer 1: atmospheric haze, wind streaks & drifting dust BEHIND characters
	_back_atmo = Control.new()
	_back_atmo.name = "BackAtmosphere"
	_back_atmo.z_index = Z_BACK_ATMO
	_back_atmo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_back_atmo.draw.connect(_draw_back_atmosphere)
	add_child(_back_atmo)

	# Depth layer 2: seamless floor fade + diegetic brass deck seams & danger telegraphs
	var fx_bg: Control = Control.new()
	fx_bg.name = "StageDrawLayer"
	fx_bg.z_index = Z_GRID
	fx_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx_bg.draw.connect(_draw_stage_overlay)
	add_child(fx_bg)
	_stage_overlay = fx_bg

	_summon_holder = Control.new()
	_summon_holder.z_index = Z_SUMMONS
	_summon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_summon_holder.position = Vector2(28.0, 170.0)
	_summon_holder.size = Vector2(260.0, 92.0)
	add_child(_summon_holder)

	_rng.seed = 2026
	var fx_grad: Gradient = Gradient.new()
	fx_grad.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	fx_grad.offsets = PackedFloat32Array([0.0, 0.28, 0.62, 1.0])
	fx_grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.58),
		Color(1.0, 1.0, 1.0, 0.16),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	_fx_glow_tex = GradientTexture2D.new()
	_fx_glow_tex.width = 128
	_fx_glow_tex.height = 128
	_fx_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_fx_glow_tex.fill_from = Vector2(0.5, 0.5)
	_fx_glow_tex.fill_to = Vector2(0.5, 0.0)
	_fx_glow_tex.gradient = fx_grad
	for _i: int in range(64):
		_back_particles.append(_make_particle(true))
	for _j: int in range(48):
		_front_particles.append(_make_particle(false))
	mouse_exited.connect(_on_stage_mouse_exited)


func _make_particle(is_back: bool) -> Dictionary:
	return {
		"x": _rng.randf(),
		"y": _rng.randf(),
		"spd": _rng.randf_range(0.05, 0.22) if is_back else _rng.randf_range(0.11, 0.34),
		"sz": _rng.randf_range(1.4, 3.8) if is_back else _rng.randf_range(2.2, 5.2),
		"ph": _rng.randf_range(0.0, TAU),
		"kind": _rng.randi() % 3,
	}


func get_backdrop_texture() -> Texture2D:
	return _bg_rect.texture if _bg_rect != null else null


# ---------------------------------------------------------------------------
# Layout profile (CARD_ROGUE_LAYOUT = A | B | C, default C)
# ---------------------------------------------------------------------------

func get_layout_mode() -> String:
	if _layout_mode == "":
		var env: String = OS.get_environment("CARD_ROGUE_LAYOUT").strip_edges().to_upper()
		_layout_mode = env if env in ["A", "B", "C"] else "C"
	return _layout_mode


func _layout_profile() -> Dictionary:
	match get_layout_mode():
		"A":
			return { "id": "A", "token_scale": 0.94, "row_scale_min": 0.80, "body_frac": 0.30 }
		"B":
			return { "id": "B", "token_scale": 0.86, "row_scale_min": 0.75, "body_frac": 0.30 }
	return { "id": "C", "token_scale": 0.80, "row_scale_min": 0.70, "body_frac": 0.30 }


func get_row_label_texts() -> Array[String]:
	return ROW_LABELS.duplicate()


## Guard rect covering BattleScreen's bottom-left ProstheticArmHudWidget (x=10..236, y=size.y-314..size.y-240) with >= 6px margin.
func get_prosthetic_guard_rect() -> Rect2:
	return Rect2(4.0, maxf(0.0, size.y - 320.0), 238.0, 86.0)


## Exact stage-local rect of the centered "危 N" hazard pill for any of the 18 battlefield tiles.
## Centered at the exact 4-corner perspective centroid (tl + tr + br + bl) * 0.25 of the floor tile.
func get_tile_hazard_pill_rect(tile_idx: int) -> Rect2:
	var q: PackedVector2Array = get_tile_quad(tile_idx)
	var centroid: Vector2 = (q[0] + q[1] + q[2] + q[3]) * 0.25
	var dp_w: float = 58.0
	var dp_h: float = 18.0
	return Rect2(centroid.x - dp_w * 0.5, centroid.y - dp_h * 0.5, dp_w, dp_h)


## Exact stage-local rect of row badge ry (0=后排, 1=中排, 2=前排), guaranteed outside all 18 tile hazard pills
## and strictly clear of ProstheticArmHudWidget on every backdrop & aspect ratio.
func get_row_badge_rect(ry: int) -> Rect2:
	var vb: Array[float] = _row_bounds()
	var row_i: int = clampi(ry, 0, GRID_H - 1)
	var v_top: float = vb[row_i]
	var v_bot: float = vb[row_i + 1]
	var v_mid: float = (v_top + v_bot) * 0.5
	var lw: float = 34.0
	var lh: float = 16.0
	var prosthetic_guard: Rect2 = get_prosthetic_guard_rect()

	# Prefer left outer margin outside the slanted grid edge:
	# - Row 0 (后排): centered vertically on row 0 left edge
	# - Row 1 (中排): upper-half of row 1 left edge (strictly left of cell (0,1) and above ProstheticArmHudWidget)
	# - Row 2 (前排): sits cleanly on the right outer edge (away from bottom-left ProstheticArmHudWidget & cell (0,2))
	if row_i < GRID_H - 1:
		var v_left: float = lerpf(v_top, v_bot, 0.28) if row_i == 1 else v_mid
		var lp_pt: Vector2 = grid_point(0.0, v_left)
		var left_r: Rect2 = Rect2(lp_pt.x - lw - 6.0, lp_pt.y - lh * 0.5, lw, lh)
		if left_r.position.x >= 4.0 and not left_r.intersects(prosthetic_guard):
			var left_pill: Rect2 = get_tile_hazard_pill_rect(row_i * GRID_W)
			if not left_r.intersects(left_pill):
				return left_r

	# Clean right outer margin outside cell (5, ry)'s slanted edge (0 overlap with ProstheticArmHudWidget or any tile 危 pill)
	var rp_pt: Vector2 = grid_point(1.0, v_mid)
	var right_pill: Rect2 = get_tile_hazard_pill_rect(row_i * GRID_W + (GRID_W - 1))
	var rx: float = maxf(rp_pt.x + 6.0, right_pill.end.x + 6.0)
	rx = minf(size.x - lw - 4.0, rx)
	var right_r: Rect2 = Rect2(rx, rp_pt.y - lh * 0.5, lw, lh)
	if right_r.intersects(right_pill):
		right_r.position.y = maxf(right_r.position.y, right_pill.end.y + 3.0)
	return right_r


# ---------------------------------------------------------------------------
# Perspective grid geometry (per-backdrop BG_GRID mapped through the cover-fit backdrop)
# ---------------------------------------------------------------------------

func get_backdrop_key() -> String:
	var tex: Texture2D = _bg_rect.texture if _bg_rect != null else null
	if tex == null or tex.resource_path == "":
		return ""
	return tex.resource_path.get_file().get_basename()


func _bg_grid_cfg() -> Dictionary:
	return BG_GRID.get(get_backdrop_key(), BG_GRID_DEFAULT) as Dictionary


func get_backdrop_floor_meta() -> Dictionary:
	var tex: Texture2D = _bg_rect.texture if _bg_rect != null else null
	var rp: String = tex.resource_path if tex != null else ""
	return ArtRegistry.get_backdrop_floor_meta(rp)


## Maps a point normalised to the backdrop image into stage-local pixels (STRETCH_KEEP_ASPECT_COVERED).
func bg_norm_to_local(n: Vector2) -> Vector2:
	var tex: Texture2D = _bg_rect.texture if _bg_rect != null else null
	var ts: Vector2 = tex.get_size() if tex != null else Vector2(1672.0, 941.0)
	if ts.x <= 0.0 or ts.y <= 0.0 or size.x <= 0.0 or size.y <= 0.0:
		return n * size
	var sc: float = maxf(size.x / ts.x, size.y / ts.y)
	var drawn: Vector2 = ts * sc
	var off: Vector2 = (size - drawn) * 0.5
	return off + n * drawn


## Screen-space corners [tl, tr, bl, br] of the whole battlefield, squeezed into the HUD safe band.
func _grid_corners() -> Array[Vector2]:
	var cfg: Dictionary = _bg_grid_cfg()
	var tl: Vector2 = bg_norm_to_local(cfg["tl"] as Vector2)
	var c_tr: Vector2 = bg_norm_to_local(cfg["tr"] as Vector2)
	var bl: Vector2 = bg_norm_to_local(cfg["bl"] as Vector2)
	var br: Vector2 = bg_norm_to_local(cfg["br"] as Vector2)
	var safe_bot: float = maxf(SAFE_TOP_Y + 140.0, size.y - SAFE_BOTTOM_PAD)
	var top_y: float = minf(tl.y, c_tr.y)
	var bot_y: float = maxf(bl.y, br.y)
	if bot_y > safe_bot and bot_y > top_y + 1.0:
		# Ultra-wide viewports crop the backdrop vertically: compress depth so the front row stays visible.
		var k: float = maxf(0.35, (safe_bot - top_y) / (bot_y - top_y))
		bl.y = top_y + (bl.y - top_y) * k
		br.y = top_y + (br.y - top_y) * k
	return [tl, c_tr, bl, br]


func _row_bounds() -> Array[float]:
	var out: Array[float] = []
	for vv: Variant in (_bg_grid_cfg().get("v", [0.0, 0.30, 0.63, 1.0]) as Array):
		out.append(float(vv))
	while out.size() < GRID_H + 1:
		out.append(1.0)
	return out


## u = 0..1 across the battlefield (left to right), v = 0..1 in depth (back to front).
func grid_point(u: float, v: float) -> Vector2:
	var c: Array[Vector2] = _grid_corners()
	var left: Vector2 = c[0].lerp(c[2], v)
	var right: Vector2 = c[1].lerp(c[3], v)
	return left.lerp(right, u)


func _tile_xy(tile_idx: int) -> Vector2i:
	var t: int = clampi(tile_idx, 0, GRID_SIZE - 1)
	var x: int = t % GRID_W
	return Vector2i(x, int(float(t - x) / float(GRID_W)))


## Tile quad corners in stage-local space: [top-left, top-right, bottom-right, bottom-left].
func get_tile_quad(tile_idx: int) -> PackedVector2Array:
	var p: Vector2i = _tile_xy(tile_idx)
	var vb: Array[float] = _row_bounds()
	var u0: float = float(p.x) / float(GRID_W)
	var u1: float = float(p.x + 1) / float(GRID_W)
	return PackedVector2Array([
		grid_point(u0, vb[p.y]), grid_point(u1, vb[p.y]),
		grid_point(u1, vb[p.y + 1]), grid_point(u0, vb[p.y + 1]),
	])


func get_tile_rect(tile_idx: int) -> Rect2:
	var q: PackedVector2Array = get_tile_quad(tile_idx)
	var r: Rect2 = Rect2(q[0], Vector2.ZERO)
	for pt: Vector2 in q:
		r = r.expand(pt)
	return r


## Foot anchor (floor centre) of a tile in stage-local space.
func get_tile_foot_local(tile_idx: int) -> Vector2:
	var p: Vector2i = _tile_xy(tile_idx)
	var vb: Array[float] = _row_bounds()
	return grid_point((float(p.x) + 0.5) / float(GRID_W), (vb[p.y] + vb[p.y + 1]) * 0.5)


func get_tile_floor_global(tile_idx: int) -> Vector2:
	return global_position + get_tile_foot_local(tile_idx)


## Body-centre point above a tile (used by VFX, aim arrows and card launch targets).
func get_tile_center_global(tile_idx: int) -> Vector2:
	var t: int = clampi(tile_idx, 0, GRID_SIZE - 1)
	return global_position + get_tile_foot_local(t) - Vector2(0.0, _body_h_for(t, "") * 0.45)


func _row_scale(tile_idx: int) -> float:
	var p: Vector2i = _tile_xy(tile_idx)
	return ROW_DEPTH_SCALES[clampi(p.y, 0, ROW_DEPTH_SCALES.size() - 1)]


func _body_h_for(tile_idx: int, def_id: String) -> float:
	var prof: Dictionary = _layout_profile()
	var scale_h: float = float(UNIT_HEIGHT_SCALE.get(def_id, 0.90))
	var base_h: float = clampf(size.y * float(prof["body_frac"]), 150.0, 290.0)
	return maxf(70.0, base_h * float(prof["token_scale"]) * scale_h * _row_scale(tile_idx))


func get_tile_at_local_pos(pos: Vector2) -> int:
	# Character art sits ABOVE the floor, so unit sprites win the hit test before floor tiles.
	var tok_tile: int = _token_hit_tile(pos)
	if tok_tile >= 0:
		return tok_tile
	for i: int in range(GRID_SIZE):
		if Geometry2D.is_point_in_polygon(pos, get_tile_quad(i)):
			return i
	return -1


func _token_hit_tile(pos: Vector2) -> int:
	var best_tile: int = -1
	var best_z: int = -999
	for k: String in _tokens.keys():
		var tok: UnitToken = _tokens[k]
		if not is_instance_valid(tok) or not tok.visible or tok.is_dying():
			continue
		if not tok.get_hit_rect_local().has_point(pos):
			continue
		var z: int = tok.z_index * 100 + (50 if k == _hover_unit_key else 0) + _tile_xy(tok.current_tile).y
		if z > best_z:
			best_z = z
			best_tile = tok.current_tile
	return best_tile


func get_unit_token_count() -> int:
	return _tokens.size()


func get_token_for_tile(tile_idx: int) -> UnitToken:
	var k: String = _token_key_at_tile(tile_idx)
	return _tokens[k] if (k != "" and _tokens.has(k)) else null


func _token_key_at_tile(tile_idx: int) -> String:
	if _state == null or tile_idx < 0 or tile_idx >= GRID_SIZE:
		return ""
	var occ: Dictionary = _state.get_entity_at_tile(tile_idx)
	match str(occ.get("kind", "")):
		"player":
			return "player"
		"enemy":
			return "e_%d" % int(occ.get("uid", -1))
		"obstacle":
			return "o_%d" % int(occ.get("uid", -1))
	return ""


## Global anchor rect for a hover tooltip: the unit art when a unit stands there, else the tile.
func get_tooltip_anchor_rect(tile_idx: int) -> Rect2:
	var tok: UnitToken = get_token_for_tile(tile_idx)
	if tok != null:
		var hr: Rect2 = tok.get_hit_rect_local()
		return Rect2(global_position + hr.position, hr.size)
	var tile_r: Rect2 = get_tile_rect(tile_idx)
	return Rect2(global_position + tile_r.position, tile_r.size)


func get_tooltip_at_tile(tile_idx: int) -> Dictionary:
	if _state == null or tile_idx < 0 or tile_idx >= GRID_SIZE:
		return {}
	var tk: String = _token_key_at_tile(tile_idx)
	if tk != "" and _tokens.has(tk):
		return _tokens[tk].get_tooltip_data(_state)
	var te: Dictionary = _state.tile_effects[tile_idx]
	var tkind: String = str(te.get("kind", ""))
	var xy: Vector2i = _tile_xy(tile_idx)
	if tkind != "":
		var tdef: Dictionary = _state.gd.get_tile(tkind)
		return {
			"title": UiTheme.tile_badge_text(te),
			"color": UiTheme.tile_badge_color(te),
			"body": "%s\n站位 (%d, %d) · %s · 剩 %dT" % [str(tdef.get("desc", "")), xy.x, xy.y, ROW_LABELS[xy.y], int(te.get("turns", 0))],
		}
	return {}


func _weather_shader_idx(wid: String) -> int:
	match wid:
		"heatwave", "solar_storm", "high_pressure", "hyper_pressure", "eternal_day", "hyper_day", "flare", "hyper_flare":
			return 1
		"rich_oxygen":
			return 2
		"gale", "tempest", "wind_band", "hyper_wind_band":
			return 3
		"heavy_gravity", "event_horizon", "eternal_night", "hyper_night", "high_gravity", "hyper_high_gravity":
			return 4
		"cold_snap", "absolute_zero", "eternal_frost", "hyper_eternal_frost":
			return 5
		"aurora", "prism_aurora":
			return 6
		_:
			return 0


func _zone_lighting(zone: int, wid: String) -> Dictionary:
	var rim: Color = Color(1.0, 0.76, 0.42)
	var rim_dir: float = 1.0
	var bounce: Color = Color(0.85, 0.46, 0.18)
	var ray: Color = Color(1.0, 0.80, 0.46)
	var wind: float = 0.35
	if zone == 2:
		rim = Color(1.0, 0.56, 0.24)
		bounce = Color(1.0, 0.42, 0.12)
		ray = Color(1.0, 0.62, 0.28)
	elif zone == 3:
		rim = Color(0.95, 0.84, 0.56)
		bounce = Color(0.45, 0.50, 0.78)
		ray = Color(1.0, 0.90, 0.62)

	match wid:
		"high_pressure", "hyper_pressure":
			# 金星高压：琥珀黄铜蒸汽光
			rim = Color(1.0, 0.78, 0.36)
			bounce = Color(0.95, 0.62, 0.20)
			ray = Color(1.10, 0.82, 0.38)
			wind = 0.45
		"heatwave", "solar_storm":
			rim = Color(1.0, 0.50, 0.18)
			bounce = Color(1.25, 0.42, 0.12)
			ray = Color(1.25, 0.58, 0.22)
			wind = 0.65
		"gale", "tempest", "wind_band", "hyper_wind_band":
			rim = Color(0.56, 0.88, 1.0)
			bounce = Color(0.28, 0.58, 0.82)
			ray = Color(0.62, 0.90, 1.0)
			wind = 2.65
		"heavy_gravity", "event_horizon", "high_gravity", "hyper_high_gravity":
			rim = Color(0.76, 0.52, 1.0)
			bounce = Color(0.42, 0.22, 0.76)
			ray = Color(0.74, 0.48, 1.0)
			wind = 0.20
		"cold_snap", "absolute_zero", "eternal_frost", "hyper_eternal_frost":
			rim = Color(0.66, 0.88, 1.0)
			bounce = Color(0.32, 0.62, 0.95)
			ray = Color(0.70, 0.90, 1.0)
			wind = 0.85
		"aurora", "prism_aurora":
			rim = Color(0.55, 1.0, 0.86)
			bounce = Color(0.72, 0.36, 0.78)
			ray = Color(0.58, 1.0, 0.86)
			wind = 0.50
		"rich_oxygen":
			rim = Color(0.45, 0.92, 1.0)
			bounce = Color(0.20, 0.68, 0.88)
			ray = Color(0.48, 0.90, 1.0)
			wind = 0.55
	return { "rim": rim, "rim_dir": rim_dir, "bounce": bounce, "ray": ray, "wind": wind }


func sync_from_state(
	state: BattleState,
	is_targeting: bool,
	legal_tiles: Array[int],
	hover_tile: int,
	preview_push_delta: int = 0,
	animate: bool = true
) -> void:
	_state = state
	_is_targeting = is_targeting
	_legal_tiles = legal_tiles.duplicate()
	_hover_tile = hover_tile
	_preview_push_delta = preview_push_delta
	_preview_push_tile = hover_tile if (is_targeting and legal_tiles.has(hover_tile) and preview_push_delta != 0) else -1

	var edef_cur: Dictionary = state.gd.get_encounter(state.encounter_id)
	var zone_num: int = int(roundf(float(edef_cur.get("zone", 1))))
	var wid: String = state.current_weather_id
	var w_idx: int = _weather_shader_idx(wid)
	var lighting: Dictionary = _zone_lighting(zone_num, wid)

	if _bg_rect != null:
		_bg_rect.texture = ArtRegistry.get_backdrop_for_encounter(state.gd, state.encounter_id, state.backdrop_override)
	var floor_meta: Dictionary = get_backdrop_floor_meta()
	if _bg_mat != null:
		_bg_mat.set_shader_parameter("bg_y_shift", float(floor_meta.get("bg_y_shift", 0.0)))
		var w_tint: Color = Color.WHITE
		var w_mix: float = 0.0
		match w_idx:
			1:
				w_tint = Color(1.0, 0.68, 0.48)
				w_mix = 0.30
				if wid == "high_pressure" or wid == "hyper_pressure":
					# 琥珀-黄铜高压蒸汽氛围
					w_tint = Color(1.0, 0.80, 0.42)
					w_mix = 0.34
			2:
				w_tint = Color(0.68, 0.92, 1.0)
				w_mix = 0.22
			3:
				w_tint = Color(0.64, 0.86, 1.0)
				w_mix = 0.28
			4:
				w_tint = Color(0.76, 0.60, 1.0)
				w_mix = 0.30
			5:
				w_tint = Color(0.68, 0.88, 1.0)
				w_mix = 0.30
			6:
				w_tint = Color(0.90, 0.78, 1.0)
				w_mix = 0.22
		_bg_mat.set_shader_parameter("weather_tint", w_tint)
		_bg_mat.set_shader_parameter("weather_mix", w_mix)
		_bg_mat.set_shader_parameter("weather_idx", w_idx)
		_bg_mat.set_shader_parameter("weather_overclock", 1.0 if state.weather_overclock_turns > 0 else 0.0)
		_bg_mat.set_shader_parameter("overdrive_vig", 1.0 if state.in_overdrive else 0.0)
		_bg_mat.set_shader_parameter("zone_idx", zone_num)
		_bg_mat.set_shader_parameter("ray_color", lighting["ray"] as Color)

	_sync_summons(state)
	_ensure_front_layers()

	_danger_dmg_map.clear()
	_hovered_enemy_uid = -1
	_hover_unit_key = _token_key_at_tile(_hover_tile)
	if _hover_tile >= 0 and _hover_tile < GRID_SIZE:
		var h_occ: Dictionary = state.get_entity_at_tile(_hover_tile)
		if str(h_occ.get("kind", "")) == "enemy":
			_hovered_enemy_uid = int(h_occ.get("uid", -1))

	for e: Dictionary in state.get_alive_enemies():
		if bool(e.get("planned_pursuit", false)):
			continue
		var acts: Array = state.get_enemy_actions(e)
		if acts.is_empty():
			continue
		var act: Dictionary = acts[int(e.get("action_index", 0)) % acts.size()] as Dictionary
		var dmg: int = int(roundf(float(act.get("damage", 0))))
		if dmg > 0:
			dmg = int(floor(float(dmg * state.enemy_dmg_mult_pct) / 100.0))
			if (e.get("statuses", {}) as Dictionary).has("weaken"):
				dmg = int(floor(float(dmg * 70) / 100.0))
			if state.in_overdrive:
				dmg = int(floor(float(dmg * 200) / 100.0))
			for t: int in GridSystem.compute_enemy_intent_tiles(state, e, act):
				_danger_dmg_map[t] = int(_danger_dmg_map.get(t, 0)) + dmg

	var alive_keys: Dictionary[String, bool] = {}
	var wind_val: float = float(lighting["wind"])
	var rim_col: Color = lighting["rim"] as Color
	var rim_dir: float = float(lighting["rim_dir"])
	var bounce_col: Color = lighting["bounce"] as Color
	var amb_tint: Color = floor_meta.get("ambient_tint", Color(0.92, 0.88, 0.84)) as Color
	var sh_col: Color = floor_meta.get("shadow_color", Color(0.04, 0.04, 0.06)) as Color
	var l_dir_x: float = float(floor_meta.get("light_dir_x", 0.12))

	var p_key: String = "player"
	alive_keys[p_key] = true
	var p_tok: UnitToken = _get_or_create_token(p_key)
	p_tok.base_z_index = _depth_z(state.player_tile)
	p_tok.z_index = p_tok.base_z_index
	p_tok.set_environment_context(wind_val, rim_col, rim_dir, bounce_col)
	p_tok.set_grounding_context(amb_tint, sh_col, l_dir_x, _tile_xy(state.player_tile).y)
	p_tok.sync_player(state)
	var p_rect: Rect2 = _token_rect(state.player_tile, 1, "417")
	if animate and p_tok.visible:
		p_tok.tween_to_rect(p_rect, 0.18)
	else:
		p_tok.position = p_rect.position
		p_tok.size = p_rect.size
		p_tok._layout_children()
	p_tok.visible = true

	for e: Dictionary in state.get_alive_enemies():
		var euid: int = int(e.get("uid", -1))
		var eid: String = str(e.get("enemy_id", ""))
		var ek: String = "e_%d" % euid
		alive_keys[ek] = true
		var etok: UnitToken = _get_or_create_token(ek)
		var etile: int = int(e.get("tile", 0))
		etok.base_z_index = _depth_z(etile)
		etok.z_index = etok.base_z_index
		etok.set_environment_context(wind_val, rim_col, -rim_dir, bounce_col)
		etok.set_grounding_context(amb_tint, sh_col, l_dir_x, _tile_xy(etile).y)
		etok.sync_enemy(state, e)
		var erect: Rect2 = _token_rect(etile, int(e.get("size_tiles", 1)), eid)
		if animate:
			etok.tween_to_rect(erect, 0.18)
		else:
			etok.position = erect.position
			etok.size = erect.size
			etok._layout_children()
		etok.visible = true

	for o: Dictionary in state.obstacles:
		if not bool(o.get("alive", false)):
			continue
		var ouid: int = int(o.get("uid", -1))
		var oid: String = str(o.get("obstacle_id", ""))
		var ok: String = "o_%d" % ouid
		alive_keys[ok] = true
		var otok: UnitToken = _get_or_create_token(ok)
		var otile: int = int(o.get("tile", 0))
		otok.base_z_index = _depth_z(otile)
		otok.z_index = otok.base_z_index
		otok.set_environment_context(wind_val, rim_col, -rim_dir, bounce_col)
		otok.set_grounding_context(amb_tint, sh_col, l_dir_x, _tile_xy(otile).y)
		otok.sync_obstacle(state, o)
		var orect: Rect2 = _token_rect(otile, 1, oid)
		if animate:
			otok.tween_to_rect(orect, 0.16)
		else:
			otok.position = orect.position
			otok.size = orect.size
			otok._layout_children()
		otok.visible = true

	var dead_keys: Array[String] = []
	for k: String in _tokens.keys():
		if not alive_keys.has(k):
			dead_keys.append(k)
	for dk: String in dead_keys:
		var dt: UnitToken = _tokens[dk]
		_tokens.erase(dk)
		if animate:
			var is_boss_tok: bool = (dt.size_tiles >= 2 or dt.unit_def_id.begins_with("boss_"))
			dt.play_death_pop(is_boss_tok, null)
		else:
			dt.queue_free()

	_sort_token_draw_order()
	_recompute_hovered_enemy_intent()
	_update_grid_overlay_visibility(not animate)
	_apply_hover_occlusion()
	_queue_all_redraws()


func _sync_summons(state: BattleState) -> void:
	if _summon_holder == null:
		return
	for ch: Node in _summon_holder.get_children():
		ch.queue_free()
	var idx: int = 0
	for s: Dictionary in state.summons:
		var sid: String = str(s.get("summon_id", ""))
		var turns: int = int(s.get("turns", 0))
		var card: Control = Control.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.position = Vector2(float(idx) * 90.0, 0.0)
		card.size = Vector2(82.0, 82.0)
		card.draw.connect(func() -> void:
			var sc_col: Color = UiTheme.COL_THERMAL if sid == "ember_furnace" else (UiTheme.COL_GRAVITY if sid == "gravity_beacon" else UiTheme.COL_KINETIC)
			card.draw_circle(Vector2(41.0, 33.0), 34.0, Color(sc_col.r * 1.2, sc_col.g * 1.2, sc_col.b * 1.2, 0.16))
		)
		_summon_holder.add_child(card)

		var icon_rect: TextureRect = TextureRect.new()
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.position = Vector2(5.0, 0.0)
		icon_rect.size = Vector2(72.0, 66.0)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture = ArtRegistry.get_unit_texture("summon", sid)
		card.add_child(icon_rect)

		var badge: PanelContainer = PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = Vector2(8.0, 62.0)
		badge.size = Vector2(66.0, 18.0)
		badge.add_theme_stylebox_override("panel", UiTheme.make_pill_badge(Color(0.03, 0.09, 0.10, 0.88), UiTheme.COL_GOLD, 4, 1))
		card.add_child(badge)

		var lbl: Label = Label.new()
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.text = "%s %dT" % [UiTheme.summon_cn(sid), turns]
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.add_theme_color_override("font_color", UiTheme.COL_GOLD)
		badge.add_child(lbl)
		idx += 1


func _ensure_front_layers() -> void:
	if _front_fx_overlay == null:
		_front_fx_overlay = Control.new()
		_front_fx_overlay.name = "FrontTerrainFx"
		_front_fx_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_front_fx_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_front_fx_overlay.z_index = Z_GROUND_FX
		_front_fx_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_front_fx_overlay.draw.connect(_draw_front_terrain_fx)
		add_child(_front_fx_overlay)
	if _front_atmo == null:
		_front_atmo = Control.new()
		_front_atmo.name = "FrontAtmosphere"
		_front_atmo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_front_atmo.z_index = Z_FRONT_ATMO
		_front_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_front_atmo.draw.connect(_draw_front_atmosphere)
		add_child(_front_atmo)


func _get_or_create_token(key: String) -> UnitToken:
	if _tokens.has(key):
		return _tokens[key]
	var tok: UnitToken = UnitToken.new()
	add_child(tok)
	_tokens[key] = tok
	return tok


## Depth sort: front rows draw over back rows (z 5..7); sibling order sorted by row * 100 + col.
func _depth_z(tile_idx: int) -> int:
	return Z_UNIT_BASE + _tile_xy(tile_idx).y


func _sort_token_draw_order() -> void:
	var sortable: Array[Dictionary] = []
	for k: String in _tokens.keys():
		var tok: UnitToken = _tokens[k]
		if not is_instance_valid(tok) or tok.get_parent() != self:
			continue
		var xy: Vector2i = _tile_xy(tok.current_tile)
		sortable.append({ "tok": tok, "order": xy.y * 100 + xy.x })
	sortable.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["order"]) < int(b["order"]))
	for entry: Dictionary in sortable:
		var tok_c: UnitToken = entry["tok"] as UnitToken
		move_child(tok_c, -1)
	if _front_fx_overlay != null and _front_fx_overlay.get_parent() == self:
		move_child(_front_fx_overlay, -1)
	if _front_atmo != null and _front_atmo.get_parent() == self:
		move_child(_front_atmo, -1)


func _effective_hovered_enemy_uid() -> int:
	if _external_hovered_enemy_uid >= 0:
		return _external_hovered_enemy_uid
	return _hovered_enemy_uid


func get_hovered_enemy_uid() -> int:
	return _effective_hovered_enemy_uid()


func get_hovered_enemy_attack_tiles() -> Array[int]:
	return _hovered_enemy_attack_tiles.duplicate()


func is_grid_overlay_visible() -> bool:
	return grid_overlay_alpha > 0.02


func _should_show_grid_overlay() -> bool:
	if GameSettingsV3.battle_grid_mode == "always_visible":
		return true
	if _is_targeting:
		return true
	if _effective_hovered_enemy_uid() >= 0:
		return true
	if not _preview_card_tiles.is_empty():
		return true
	if _active_enemy_uid != -1:
		return true
	return false


func _recompute_hovered_enemy_intent() -> void:
	_hovered_enemy_attack_tiles.clear()
	_hovered_enemy_attack_dmg = 0
	_hovered_enemy_intent_tag = ""
	_hovered_enemy_intent_col = Color("#FF6B63")
	var euid: int = _effective_hovered_enemy_uid()
	if euid < 0 or _state == null:
		return
	var he: Dictionary = _state.get_enemy_by_uid(euid)
	if he.is_empty() or not bool(he.get("alive", true)):
		if _external_hovered_enemy_uid == euid:
			_external_hovered_enemy_uid = -1
		if _hovered_enemy_uid == euid:
			_hovered_enemy_uid = -1
		return
	var sts: Dictionary = he.get("statuses", {}) as Dictionary
	if sts.has("stun"):
		_hovered_enemy_intent_tag = "眩晕"
		_hovered_enemy_intent_col = Color("#93C5FD")
		return
	if bool(he.get("planned_pursuit", false)):
		var p_dest: int = int(he.get("planned_pursuit_dest", -1))
		_hovered_enemy_intent_tag = "前压追击"
		_hovered_enemy_intent_col = UiTheme.COL_GOLD
		if p_dest >= 0 and p_dest < GRID_SIZE:
			_hovered_enemy_attack_tiles = [p_dest]
		return
	var acts: Array = _state.get_enemy_actions(he)
	if acts.is_empty():
		_hovered_enemy_intent_tag = "蓄力"
		_hovered_enemy_intent_col = UiTheme.COL_GOLD
		return
	var act: Dictionary = acts[int(he.get("action_index", 0)) % acts.size()] as Dictionary
	var dmg: int = int(roundf(float(act.get("damage", 0))))
	if dmg > 0:
		dmg = int(floor(float(dmg * _state.enemy_dmg_mult_pct) / 100.0))
		if sts.has("weaken"):
			dmg = int(floor(float(dmg * 70) / 100.0))
		if _state.in_overdrive:
			dmg = int(floor(float(dmg * 200) / 100.0))
	var tiles: Array[int] = GridSystem.compute_enemy_intent_tiles(_state, he, act)
	_hovered_enemy_attack_dmg = dmg
	if not tiles.is_empty():
		_hovered_enemy_attack_tiles = tiles
		if str(act.get("range_pattern", "")) == "all":
			_hovered_enemy_intent_tag = "全场 %d" % dmg if dmg > 0 else "全场"
			_hovered_enemy_intent_col = Color("#FF6B63") if dmg > 0 else UiTheme.COL_GOLD
		elif dmg <= 0:
			_hovered_enemy_intent_tag = str(act.get("name", "地形")).left(4)
			_hovered_enemy_intent_col = Color("#F59E0B")
	else:
		var ash: int = int(roundf(float(act.get("self_shield", 0))))
		if ash > 0:
			_hovered_enemy_intent_tag = "护盾 +%d" % ash
			_hovered_enemy_intent_col = UiTheme.COL_KINETIC
		else:
			_hovered_enemy_intent_tag = "蓄力 · %s" % str(act.get("name", "技能")).left(4)
			_hovered_enemy_intent_col = UiTheme.COL_GOLD


func _update_grid_overlay_visibility(immediate: bool = false) -> void:
	var want: float = 1.0 if _should_show_grid_overlay() else 0.0
	if is_equal_approx(want, _grid_overlay_target) and (immediate or is_equal_approx(grid_overlay_alpha, want)):
		if immediate:
			grid_overlay_alpha = want
		return
	_grid_overlay_target = want
	if _grid_overlay_tween != null and _grid_overlay_tween.is_valid():
		_grid_overlay_tween.kill()
	if immediate or not is_inside_tree() or DisplayServer.get_name() == "headless":
		grid_overlay_alpha = want
		_queue_all_redraws()
		return
	var dur: float = 0.12 if want > 0.5 else 0.16
	_grid_overlay_tween = create_tween()
	_grid_overlay_tween.set_ignore_time_scale(true)
	_grid_overlay_tween.tween_method(func(v: float) -> void:
		grid_overlay_alpha = v
		_queue_all_redraws()
	, grid_overlay_alpha, want, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func set_external_hovered_enemy(euid: int, immediate: bool = false) -> void:
	_external_hovered_enemy_uid = euid
	if euid >= 0:
		_hover_unit_key = "e_%d" % euid
	else:
		_hover_unit_key = _token_key_at_tile(_hover_tile)
	_recompute_hovered_enemy_intent()
	_update_grid_overlay_visibility(immediate)
	_apply_hover_occlusion()
	_queue_all_redraws()


func clear_external_hovered_enemy(immediate: bool = false) -> void:
	set_external_hovered_enemy(-1, immediate)


func set_hovered_enemy_by_index(enemy_idx: int, immediate: bool = false) -> int:
	if _state == null:
		return -1
	var alive: Array[Dictionary] = _state.get_alive_enemies()
	if enemy_idx < 0 or enemy_idx >= alive.size():
		clear_external_hovered_enemy(immediate)
		return -1
	var euid: int = int(alive[enemy_idx].get("uid", -1))
	set_external_hovered_enemy(euid, immediate)
	return euid


func set_card_preview_tiles(tiles: Array[int], kind: String, show_danger: bool = false, immediate: bool = false) -> void:
	_preview_card_tiles = tiles.duplicate()
	_preview_card_kind = kind
	_preview_card_show_danger = show_danger
	_update_grid_overlay_visibility(immediate)
	_queue_all_redraws()


func clear_card_preview_tiles(immediate: bool = false) -> void:
	if _preview_card_tiles.is_empty() and _preview_card_kind == "":
		return
	_preview_card_tiles.clear()
	_preview_card_kind = ""
	_preview_card_show_danger = false
	_update_grid_overlay_visibility(immediate)
	_queue_all_redraws()


func refresh_grid_visibility(immediate: bool = false) -> void:
	_recompute_hovered_enemy_intent()
	_update_grid_overlay_visibility(immediate)
	_queue_all_redraws()


func _token_columns(tok: UnitToken) -> Array[int]:
	var cols: Array[int] = []
	var x0: int = _tile_xy(tok.current_tile).x
	for i: int in range(maxi(1, tok.size_tiles)):
		cols.append(x0 + i)
	return cols


## Hovering a unit strictly preserves z_index = 5 + row (never overlaps front-row units),
## adds golden contour highlight + breathing focus, and fades units IN FRONT of it in the same column.
func _apply_hover_occlusion() -> void:
	var hov: UnitToken = _tokens[_hover_unit_key] if (_hover_unit_key != "" and _tokens.has(_hover_unit_key)) else null
	var hov_cols: Array[int] = []
	if hov != null:
		hov_cols = _token_columns(hov)
	var hov_row: int = _tile_xy(hov.current_tile).y if hov != null else -1
	var active_key: String = "e_%d" % _active_enemy_uid if _active_enemy_uid != -1 else ""
	for k: String in _tokens.keys():
		var tok: UnitToken = _tokens[k]
		if not is_instance_valid(tok) or tok.is_dying():
			continue
		tok.base_z_index = _depth_z(tok.current_tile)
		tok.z_index = Z_UNIT_ACTING if k == active_key else tok.base_z_index
		var fade: bool = false
		if hov != null and tok != hov and _tile_xy(tok.current_tile).y > hov_row:
			for c: int in _token_columns(tok):
				if hov_cols.has(c):
					fade = true
					break
		tok.set_occlusion_fade(OCCLUDER_ALPHA if fade else 1.0)
		tok.set_hover_highlight(tok == hov)
	if hov != null:
		hov.set_occlusion_fade(1.0)


func set_active_enemy_highlight(euid: int, intent_tiles: Array[int], bubble_text: String, is_pursuit: bool = false, move_dest: int = -1) -> void:
	clear_active_enemy_highlight()
	_active_enemy_uid = euid
	_active_enemy_tiles = intent_tiles.duplicate()
	_active_action_bubble = bubble_text
	_active_is_pursuit = is_pursuit
	_active_move_dest = move_dest
	var ek: String = "e_%d" % euid
	if _tokens.has(ek) and is_instance_valid(_tokens[ek]):
		_tokens[ek].set_acting_highlight(true)
	_apply_hover_occlusion()
	_queue_all_redraws()


func clear_active_enemy_highlight() -> void:
	if _active_enemy_uid != -1:
		var ek: String = "e_%d" % _active_enemy_uid
		if _tokens.has(ek) and is_instance_valid(_tokens[ek]):
			_tokens[ek].set_acting_highlight(false)
	_active_enemy_uid = -1
	_active_enemy_tiles.clear()
	_active_action_bubble = ""
	_active_is_pursuit = false
	_active_move_dest = -1
	_apply_hover_occlusion()
	_queue_all_redraws()


func clear_hover_and_effects() -> void:
	_hover_tile = -1
	_hovered_enemy_uid = -1
	_external_hovered_enemy_uid = -1
	_hovered_enemy_attack_tiles.clear()
	_hovered_enemy_attack_dmg = 0
	_hovered_enemy_intent_tag = ""
	_preview_card_tiles.clear()
	_preview_card_kind = ""
	_preview_card_show_danger = false
	_hover_unit_key = ""
	_preview_push_tile = -1
	_preview_push_delta = 0
	_preview_tile_overrides.clear()
	clear_active_enemy_highlight()
	_update_grid_overlay_visibility(true)


func animate_token_move_to_tile(token_key: String, to_tile: int, duration: float = 0.22) -> void:
	if not _tokens.has(token_key) or not is_instance_valid(_tokens[token_key]):
		return
	var tok: UnitToken = _tokens[token_key]
	tok.current_tile = clampi(to_tile, 0, GRID_SIZE - 1)
	var target_r: Rect2 = _token_rect(tok.current_tile, tok.size_tiles, tok.unit_def_id)
	tok.tween_to_rect(target_r, duration)
	_apply_hover_occlusion()
	_queue_all_redraws()


func apply_preview_tile_effect(tile_idx: int, tile_id: String, turns: int) -> void:
	if tile_idx < 0 or tile_idx >= GRID_SIZE or tile_id == "":
		return
	_preview_tile_overrides[tile_idx] = {
		"kind": tile_id,
		"turns": maxi(1, turns),
		"tier": 1,
		"molten_cage": false,
		"cage_bonus_dmg": 0,
	}
	_queue_all_redraws()


func clear_preview_tile_effects() -> void:
	_preview_tile_overrides.clear()
	_queue_all_redraws()


func play_single_visual_event(ev: Dictionary, vfx: VfxLayer, juice: ArenaJuice, sfx: SfxSynth, combo_step: int = 0) -> void:
	_dispatch_single_event(ev, vfx, juice, sfx, combo_step)


func get_hover_unit_key() -> String:
	return _hover_unit_key


func _token_rect(tile_idx: int, sz_tiles: int, def_id: String = "") -> Rect2:
	var t0: int = clampi(tile_idx, 0, GRID_SIZE - 1)
	var t1: int = clampi(tile_idx + sz_tiles - 1, 0, GRID_SIZE - 1)
	if _tile_xy(t1).y != _tile_xy(t0).y:
		t1 = t0
	# Feet stand on the tile centre (2-wide units: midpoint of both tiles); no pedestal under the boots.
	var foot: Vector2 = (get_tile_foot_local(t0) + get_tile_foot_local(t1)) * 0.5
	var q0: PackedVector2Array = get_tile_quad(t0)
	var q1: PackedVector2Array = get_tile_quad(t1)
	var span_w: float = maxf(40.0, q1[2].x - q0[3].x)
	var body_h: float = _body_h_for(t0, def_id)
	var w: float = maxf(span_w * 0.92, body_h * 1.02)
	var tok_h: float = body_h + UnitToken.FOOT_PAD
	var x: float = clampf(foot.x - w * 0.5, 2.0, maxf(2.0, size.x - w - 2.0))
	var y: float = foot.y - body_h
	return Rect2(x, y, w, tok_h)


func play_battle_intro(state: BattleState, vfx: VfxLayer, juice: ArenaJuice, sfx: SfxSynth) -> void:
	if state == null or DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var edef: Dictionary = state.gd.get_encounter(state.encounter_id)
	var is_boss: bool = (str(edef.get("tier", "")) == "boss")
	var zone_num: int = int(roundf(float(edef.get("zone", 1))))
	var enc_name: String = str(edef.get("name", state.encounter_id))
	var clean_name: String = enc_name.get_slice("·", 1) if (is_boss and enc_name.contains("首领·")) else enc_name
	var wdef: Dictionary = state.gd.get_weather(state.current_weather_id)
	var title: String = ("【区域%d首领】%s" % [zone_num, clean_name]) if is_boss else enc_name
	var subtitle: String = "星象 · %s" % str(wdef.get("name", ""))
	var accent: Color = UiTheme.COL_OVERDRIVE if is_boss else UiTheme.COL_GOLD

	if _bg_rect != null:
		if _intro_bg_tween != null and _intro_bg_tween.is_valid():
			_intro_bg_tween.kill()
		_bg_rect.pivot_offset_ratio = Vector2(0.5, 0.5)
		_bg_rect.scale = Vector2(1.06, 1.06)
		_intro_bg_tween = create_tween()
		_intro_bg_tween.set_ignore_time_scale(true)
		_intro_bg_tween.tween_property(_bg_rect, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if vfx != null:
		vfx.play_intro_overlay(title, subtitle, accent, is_boss)
	if sfx != null:
		sfx.play("battle_intro_boss" if is_boss else "battle_intro_normal", -5.0 if is_boss else -6.5)

	if _tokens.has("player"):
		_tokens["player"].play_entry_dash(-135.0, false, 0.04, vfx, juice, sfx)

	var e_idx: int = 0
	for k: String in _tokens.keys():
		if k == "player":
			continue
		var tok: UnitToken = _tokens[k]
		if k.begins_with("o_"):
			tok.play_entry_dash(0.0, false, 0.16, vfx, juice, sfx)
		else:
			var drop_boss: bool = (tok.size_tiles >= 2 or tok.unit_def_id.begins_with("boss_"))
			tok.play_entry_dash(105.0, drop_boss, 0.12 + float(e_idx) * 0.08, vfx, juice, sfx)
			e_idx += 1


func play_visual_events(events: Array[Dictionary], vfx: VfxLayer, juice: ArenaJuice, sfx: SfxSynth) -> void:
	if events.is_empty():
		return
	_combo_step = 0
	var is_headless: bool = (DisplayServer.get_name() == "headless" or not is_inside_tree())
	var beat: int = 0
	for ev: Dictionary in events:
		var ev_copy: Dictionary = ev.duplicate(true)
		var step_snap: int = _combo_step
		if is_headless or beat == 0:
			_dispatch_single_event(ev_copy, vfx, juice, sfx, step_snap)
		else:
			var anim_spd: float = clampf(GameSettingsV3.battle_anim_speed, 0.5, 3.0)
			var delay: float = minf(0.46, float(beat) * 0.072) / anim_spd
			var timer: SceneTreeTimer = get_tree().create_timer(delay, true, false, true)
			timer.timeout.connect(func() -> void:
				if is_instance_valid(self) and is_instance_valid(vfx) and is_instance_valid(juice) and is_instance_valid(sfx):
					_dispatch_single_event(ev_copy, vfx, juice, sfx, step_snap)
			)
		var t: String = str(ev.get("type", ""))
		if t in ["card_vfx", "prosthetic_strike", "damage", "collision", "barrel_explode", "reaction", "overdrive", "enemy_attack", "shift", "dodge", "enemy_dead"]:
			beat += 1
		if t in ["damage", "collision", "barrel_explode", "reaction", "enemy_dead", "prosthetic_strike"]:
			_combo_step += 1


func _dispatch_single_event(ev: Dictionary, vfx: VfxLayer, juice: ArenaJuice, sfx: SfxSynth, combo_step: int = 0) -> void:
	var t: String = str(ev.get("type", ""))
	if t == "prosthetic_strike":
		var caster_t_p: int = _state.player_tile if _state != null else 7
		var caster_g_p: Vector2 = get_tile_center_global(caster_t_p)
		var tgt_t_p: int = int(ev.get("target_tile", 9))
		var target_g_p: Vector2 = get_tile_center_global(tgt_t_p)
		var p_elem: String = str(ev.get("element", "kinetic"))
		var p_od: bool = bool(ev.get("overdrive", false))
		var p_name: String = str(ev.get("strike_name", "义体普攻"))
		if _tokens.has("player") and is_instance_valid(_tokens["player"]):
			_tokens["player"].play_lunge(1.35 if p_od else 1.15, vfx)
		if vfx_director != null and is_instance_valid(vfx_director):
			vfx_director.play_prosthetic_strike_vfx(ev, caster_g_p, target_g_p, juice, sfx)
		if vfx != null:
			var p_col: Color = CommercialUiTheme.COL_GOLD_BRIGHT if p_od else UiTheme.element_color(p_elem)
			vfx.spawn_number(target_g_p + Vector2(0.0, -34.0), "%s%s" % [p_name, " 超载!" if p_od else ""], p_col, 1.32 if p_od else 1.12)
		return
	if t == "card_vfx":
		if vfx_director != null and is_instance_valid(vfx_director):
			var caster_t: int = _state.player_tile if _state != null else 7
			var caster_g: Vector2 = get_tile_center_global(caster_t)
			var tgt_t: int = int(ev.get("target_tile", -1))
			var tgt_uid: int = int(ev.get("target_enemy_uid", -1))
			if tgt_t < 0 and tgt_uid >= 0 and _state != null:
				var te_e: Dictionary = _state.get_enemy_by_uid(tgt_uid)
				if not te_e.is_empty():
					tgt_t = int(te_e.get("tile", -1))
			var all_en_g: Array[Vector2] = []
			if _state != null:
				for ae_v: Dictionary in _state.get_alive_enemies():
					all_en_g.append(get_tile_center_global(int(ae_v.get("tile", 9))))
			var target_g: Vector2 = get_tile_center_global(tgt_t) if tgt_t >= 0 else (all_en_g[0] if not all_en_g.is_empty() else caster_g + Vector2(220.0, 0.0))
			var card_id_s: String = str(ev.get("card_id", ""))
			var card_nm: String = str(_state.gd.get_card(card_id_s).get("name", card_id_s)) if (_state != null and _state.gd != null) else card_id_s
			vfx_director.play_card_vfx(ev, caster_g, target_g, all_en_g, juice, sfx, card_nm)
		return
	if t == "shift":
		var to_el: String = str(ev.get("to", "kinetic"))
		var ppos: Vector2 = get_tile_center_global(int(ev.get("tile", 1)))
		var col: Color = UiTheme.element_color(to_el)
		vfx.spawn_ring(ppos, 130.0, col, 0.36)
		vfx.spawn_burst(ppos, 24, col, 290.0)
		vfx.show_phase_banner("相变 · %s" % UiTheme.element_cn(to_el), col)
		sfx.play("shift_%s" % to_el if to_el in ["kinetic", "thermal", "gravity"] else "shift", -7.0)
		juice.add_trauma(0.22)
	elif t == "dodge":
		var dg_pos: Vector2 = get_tile_center_global(int(ev.get("tile", 1)))
		vfx.spawn_number(dg_pos + Vector2(0, -18), "闪避!", UiTheme.COL_KINETIC, 1.08)
		vfx.spawn_ring(dg_pos, 72.0, UiTheme.COL_KINETIC, 0.24)
		if _tokens.has("player"):
			_tokens["player"].play_dodge_evade()
		sfx.play("dodge_blink", -7.5)
	elif t == "move":
		var f_pos: Vector2 = get_tile_floor_global(int(ev.get("from_tile", 0)))
		var to_t: int = int(ev.get("to_tile", 0))
		var t_pos: Vector2 = get_tile_floor_global(to_t)
		var dir_x: float = signf(t_pos.x - f_pos.x)
		vfx.spawn_dust_puff(f_pos - Vector2(0.0, 4.0), dir_x, 7)
		vfx.spawn_dust_puff(t_pos - Vector2(0.0, 4.0), -dir_x, 5)
	elif t == "tile_place":
		var tp_pos: Vector2 = get_tile_floor_global(int(ev.get("tile", 0))) - Vector2(0.0, 4.0)
		var tid: String = str(ev.get("tile_id", ""))
		var tc: Color = UiTheme.COL_THERMAL if (tid == "fire" or tid == "lava") else (UiTheme.COL_GRAVITY if tid.contains("well") else UiTheme.COL_KINETIC)
		vfx.spawn_ring(tp_pos, 96.0 if bool(ev.get("upgraded", false)) else 70.0, tc, 0.30)
		vfx.spawn_burst(tp_pos, 12, tc, 210.0, Vector2.UP)
	elif t == "damage":
		var dmg: int = int(ev.get("amount", 0))
		var sh: int = int(ev.get("shield_absorbed", 0))
		var sh_broken: bool = bool(ev.get("shield_broken", false))
		var is_player: bool = (str(ev.get("kind", "")) == "player")
		var tile_i: int = int(ev.get("tile", 0))
		var dpos: Vector2 = get_tile_center_global(tile_i)
		var elem_s: String = str(ev.get("element", ""))
		var is_weak: bool = bool(ev.get("weak", false))
		var heavy: bool = (dmg >= 900 or is_weak or sh_broken)
		var col: Color = UiTheme.COL_DANGER if is_player else (UiTheme.COL_GOLD if is_weak else UiTheme.element_color(elem_s))
		var tk: String = "player" if is_player else "e_%d" % int(ev.get("uid", -1))

		if is_player:
			if sh > 0:
				vfx.spawn_shield_ripple(dpos, sh_broken)
				if _tokens.has("player"):
					if sh_broken:
						_tokens["player"].play_shield_break()
					else:
						_tokens["player"].play_shield_block()
				if sh_broken:
					vfx.spawn_number(dpos + Vector2(0, -48), "破盾!", Color("#7DD3FC"), 1.30)
					sfx.play("shield_break", -4.5)
				else:
					sfx.play("shield_block", -7.0)
			if dmg > 0:
				vfx.spawn_player_hurt_vignette(heavy, juice.reduce_flash)
				vfx.spawn_number(dpos, "-%d" % dmg, UiTheme.COL_DANGER, 1.34 if heavy else 1.08)
				vfx.spawn_burst(dpos, 22 if heavy else 12, UiTheme.COL_DANGER, 320.0, Vector2(-1.0, -0.35))
				if _tokens.has("player"):
					_tokens["player"].play_hit_react(heavy, Color(1.85, 0.36, 0.28), -1.0)
				juice.add_kick(Vector2(-15.0 if heavy else -8.0, 4.0))
				juice.add_trauma(0.55 if heavy else 0.28)
				if heavy:
					juice.hit_stop(0.055, 0.12)
				sfx.play("player_hurt", -4.5 if heavy else -7.0)
			elif sh > 0 and not sh_broken:
				vfx.spawn_number(dpos, "格挡 -%d" % sh, Color("#7DD3FC"), 0.94)
			return

		if sh > 0:
			vfx.spawn_shield_ripple(dpos, sh_broken)
			if _tokens.has(tk):
				if sh_broken:
					_tokens[tk].play_shield_break()
				else:
					_tokens[tk].play_shield_block()
			if sh_broken:
				vfx.spawn_number(dpos + Vector2(0, -52), "破盾!", Color("#93C5FD"), 1.34)
				sfx.play("shield_break", -4.5)
			elif dmg == 0:
				vfx.spawn_number(dpos, "格挡 -%d" % sh, Color("#7DD3FC"), 0.94)
				sfx.play("shield_block", -7.5)

		if _state != null:
			var hero_p: Vector2 = get_tile_center_global(_state.player_tile)
			if elem_s == "kinetic":
				vfx.spawn_kinetic_pierce(hero_p, dpos, heavy)
			elif elem_s == "thermal":
				vfx.spawn_thermal_blast(hero_p, dpos, heavy)
			elif elem_s == "gravity":
				vfx.spawn_gravity_implosion(dpos, 118.0 if heavy else 88.0, heavy)
			else:
				vfx.spawn_beam(hero_p, dpos, col, 0.20)
				vfx.spawn_slash(dpos, _rng.randf_range(-0.55, 0.55), 104.0 if heavy else 76.0, col, heavy)
			if _tokens.has("player"):
				_tokens["player"].play_lunge(1.0, vfx)

		if is_weak:
			vfx.spawn_cross_slash(dpos, 118.0, Color(1.98, 1.44, 0.36))
			vfx.spawn_crit_lines(dpos, 134.0, UiTheme.COL_GOLD)
			vfx.spawn_slash(dpos, 0.72, 112.0, Color(1.95, 1.35, 0.35), true)
			juice.punch_zoom(0.032, 0.22)

		if dmg > 0:
			vfx.spawn_number(dpos, "-%d%s" % [dmg, " 弱点!" if is_weak else ""], col, 1.44 if is_weak else (1.28 if heavy else 1.06))
			vfx.spawn_burst(dpos, 30 if heavy else 16, col, 380.0 if heavy else 260.0, Vector2(1.0, -0.35))
			vfx.spawn_dust_puff(get_tile_floor_global(tile_i) - Vector2(0.0, 4.0), 1.0, 6 if heavy else 3)

		if _tokens.has(tk):
			var flash_c: Color = Color(2.0, 1.65, 0.65) if is_weak else Color(1.65, 1.52, 1.30)
			_tokens[tk].play_hit_react(heavy, flash_c, 1.0)

		juice.add_kick(Vector2(12.0 if heavy else 6.0, 2.0))
		if is_weak:
			juice.add_trauma(0.58)
			juice.hit_stop(0.068, 0.08)
			sfx.play_combo("hit_weak_crit", combo_step, -4.5)
		elif sh_broken:
			juice.add_trauma(0.52)
			juice.hit_stop(0.055, 0.10)
		elif heavy:
			juice.add_trauma(0.46)
			juice.hit_stop(0.048, 0.10)
			var h_key: String = "hit_%s" % elem_s if elem_s in ["kinetic", "thermal", "gravity"] else "heavy_hit"
			sfx.play_combo(h_key, combo_step, -5.5)
		else:
			juice.add_trauma(0.20)
			var n_key: String = "hit_%s" % elem_s if elem_s in ["kinetic", "thermal", "gravity"] else "hit"
			sfx.play_combo(n_key, combo_step, -7.5)
	elif t == "shield":
		var spos: Vector2 = get_tile_center_global(int(ev.get("tile", 1)))
		vfx.spawn_ring(spos, 84.0, Color("#68B5E8"), 0.30)
		vfx.spawn_number(spos + Vector2(0, -18), "+盾 %d" % int(ev.get("amount", 0)), Color("#7DD3FC"), 0.96)
		sfx.play("shield", -8.0)
	elif t == "heal":
		var hpos: Vector2 = get_tile_center_global(int(ev.get("tile", 1)))
		vfx.spawn_ring(hpos, 78.0, UiTheme.COL_BIOCHEMICAL, 0.30)
		vfx.spawn_number(hpos + Vector2(0, -30), "+血 %d" % int(ev.get("amount", 0)), Color("#6EE7B7"), 0.96)
		sfx.play("shield", -10.0)
	elif t == "shield_crush":
		var cpos2: Vector2 = get_tile_center_global(int(ev.get("tile", 1)))
		vfx.spawn_ring(cpos2, 92.0, UiTheme.COL_PRESSURE, 0.34)
		vfx.spawn_number(cpos2 + Vector2(0, -18), "护盾被压碎 -%d" % int(ev.get("amount", 0)), UiTheme.COL_PRESSURE, 0.96)
		sfx.play("shield", -6.0)
	elif t == "collision":
		var cpos: Vector2 = get_tile_center_global(int(ev.get("tile", 0)))
		if vfx_director != null and is_instance_valid(vfx_director) and vfx_director.flipbook_player != null:
			vfx_director.flipbook_player.play_flipbook("kinetic", cpos, cpos, UiTheme.COL_KINETIC, 0.95, true, 24.0)
		vfx.spawn_ring(cpos, 114.0, UiTheme.COL_KINETIC, 0.34)
		vfx.spawn_slash(cpos, 0.0, 92.0, Color("#E0F2FE"), true)
		vfx.spawn_burst(cpos, 28, Color("#E0F2FE"), 410.0)
		vfx.spawn_dust_puff(get_tile_floor_global(int(ev.get("tile", 0))) - Vector2(0.0, 4.0), 0.0, 9)
		vfx.spawn_number(cpos + Vector2(0, -24), "撞击 %d!" % int(ev.get("amount", 0)), UiTheme.COL_KINETIC, 1.28)
		juice.add_trauma(0.54)
		juice.punch_zoom(0.024, 0.18)
		juice.hit_stop(0.048, 0.12)
		sfx.play_combo("collision", combo_step, -5.5)
	elif t == "barrel_explode":
		var bpos: Vector2 = get_tile_center_global(int(ev.get("tile", 0)))
		vfx.spawn_ring(bpos, 178.0, Color("#FB923C"), 0.48)
		vfx.spawn_impact_flash(bpos, 120.0, Color("#FF7A3D"), 0.24)
		vfx.spawn_burst(bpos, 42, UiTheme.COL_THERMAL, 460.0)
		vfx.spawn_dust_puff(get_tile_floor_global(int(ev.get("tile", 0))) - Vector2(0.0, 4.0), 0.0, 12)
		vfx.spawn_number(bpos, "爆炸!", UiTheme.COL_GOLD, 1.52)
		juice.add_trauma(0.78)
		juice.punch_zoom(0.036, 0.26)
		juice.hit_stop(0.064, 0.08)
		sfx.play("explosion", -3.5)
	elif t == "reaction":
		var rpos: Vector2 = get_tile_center_global(int(ev.get("tile", 0)))
		var rid: String = str(ev.get("id", ""))
		var rtxt: String = "爆燃!" if rid == "deflagration" else ("熔核囚笼!" if rid == "molten_cage" else ("超重弹珠!" if rid == "heavy_pinball" else ("引力聚拢!" if rid == "gravity_gather" else ("裂变播种!" if rid == "fission_seed" else "火势助推!"))))
		var rcol: Color = UiTheme.COL_GRAVITY if (rid == "heavy_pinball" or rid == "gravity_gather") else (UiTheme.COL_RADIATION if rid == "fission_seed" else UiTheme.COL_THERMAL)
		vfx.spawn_ring(rpos, 152.0, rcol, 0.44)
		vfx.spawn_impact_flash(rpos, 102.0, rcol, 0.20)
		vfx.spawn_burst(rpos, 34, rcol, 400.0)
		vfx.spawn_number(rpos + Vector2(0, -22), rtxt, UiTheme.COL_GOLD, 1.40)
		juice.add_trauma(0.60)
		juice.punch_zoom(0.028, 0.22)
		juice.hit_stop(0.052, 0.12)
		sfx.play("explosion", -5.0)
	elif t == "overdrive":
		var opos: Vector2 = get_tile_center_global(int(ev.get("tile", 1)))
		vfx.spawn_ring(opos, 270.0, UiTheme.COL_OVERDRIVE, 0.56)
		vfx.spawn_ring(opos, 185.0, UiTheme.COL_GOLD, 0.46)
		vfx.spawn_burst(opos, 42, UiTheme.COL_OVERDRIVE, 470.0)
		vfx.show_phase_banner("失控狂暴！全伤 ×2 · 全牌 -1 费", UiTheme.COL_OVERDRIVE)
		juice.add_trauma(0.92)
		juice.punch_zoom(0.042, 0.30)
		juice.hit_stop(0.08, 0.06)
		sfx.play("overdrive", -3.0)
	elif t == "weather_overclock":
		vfx.show_phase_banner("星象超频！", UiTheme.COL_GOLD)
		sfx.play("shift", -4.0)
	elif t == "enemy_dead":
		var d_pos: Vector2 = get_tile_center_global(int(ev.get("tile", 0)))
		var ek_d: String = "e_%d" % int(ev.get("uid", -1))
		var is_b: bool = false
		if _tokens.has(ek_d):
			is_b = (_tokens[ek_d].size_tiles >= 2 or _tokens[ek_d].unit_def_id.begins_with("boss_"))
			_tokens[ek_d].play_death_pop(is_b, vfx)
			_tokens.erase(ek_d)
		else:
			vfx.spawn_death_shatter(d_pos, UiTheme.COL_DANGER, false)
		juice.punch_zoom(0.032 if is_b else 0.018, 0.24)
		sfx.play("explosion", -5.0 if is_b else -6.5, 0.85 if is_b else 1.12)
	elif t == "enemy_attack":
		var ek: String = "e_%d" % int(ev.get("uid", -1))
		sfx.play("enemy_windup", -7.5)
		if _tokens.has(ek):
			_tokens[ek].play_windup_telegraph(-1.0, vfx)
		var from_p: Vector2 = get_tile_center_global(int(ev.get("from_tile", 3)))
		for tg_var: Variant in (ev.get("tiles", []) as Array):
			vfx.spawn_beam(from_p, get_tile_center_global(int(tg_var)), UiTheme.COL_DANGER, 0.20)
		if bool(ev.get("dodged", false)) and not bool(ev.get("evaded_by_dodge", false)):
			var p_tile_ev: int = int(ev.get("player_tile", _state.player_tile if _state != null else 7))
			var miss_pos: Vector2 = get_tile_center_global(p_tile_ev)
			vfx.spawn_number(miss_pos + Vector2(0.0, -24.0), "落空 / 闪避", UiTheme.COL_KINETIC, 1.02)
	elif t == "enemy_move":
		var e_mv_key: String = "e_%d" % int(ev.get("uid", -1))
		var from_t_mv: int = int(ev.get("from_tile", 0))
		var to_t_mv: int = int(ev.get("to_tile", from_t_mv))
		animate_token_move_to_tile(e_mv_key, to_t_mv, 0.22)
		var f_pos_mv: Vector2 = get_tile_floor_global(from_t_mv)
		var t_pos_mv: Vector2 = get_tile_floor_global(to_t_mv)
		var dir_x_mv: float = signf(t_pos_mv.x - f_pos_mv.x)
		vfx.spawn_dust_puff(f_pos_mv - Vector2(0.0, 4.0), dir_x_mv, 7)
		vfx.spawn_dust_puff(t_pos_mv - Vector2(0.0, 4.0), -dir_x_mv, 6)
	elif t == "enemy_shield":
		var e_sh_uid: int = int(ev.get("uid", -1))
		var e_sh_key: String = "e_%d" % e_sh_uid
		var sh_pos: Vector2 = get_tile_center_global(int(ev.get("tile", 3)))
		var sh_amt: int = int(ev.get("amount", 0))
		vfx.spawn_ring(sh_pos, 84.0, Color("#68B5E8"), 0.30)
		vfx.spawn_number(sh_pos + Vector2(0.0, -22.0), "+盾 %d" % sh_amt, Color("#7DD3FC"), 0.96)
		if _tokens.has(e_sh_key) and is_instance_valid(_tokens[e_sh_key]):
			_tokens[e_sh_key].set_shield_preview(int(ev.get("enemy_shield", sh_amt)))
		sfx.play("shield", -8.0)
	elif t == "tile_placed":
		var tp_t: int = int(ev.get("tile", 0))
		var tp_id: String = str(ev.get("tile_id", ""))
		var tp_turns: int = int(ev.get("turns", 2))
		apply_preview_tile_effect(tp_t, tp_id, tp_turns)
		var tp_pos2: Vector2 = get_tile_floor_global(tp_t) - Vector2(0.0, 4.0)
		var tc2: Color = UiTheme.COL_THERMAL if (tp_id == "fire" or tp_id == "lava") else (UiTheme.COL_BIOCHEMICAL if tp_id == "blight_mat" else (UiTheme.COL_RADIATION if tp_id == "radiation_field" else (Color("#7C6EF8") if tp_id == "emp_field" else (UiTheme.COL_GRAVITY if tp_id.contains("well") else UiTheme.COL_KINETIC))))
		vfx.spawn_ring(tp_pos2, 74.0, tc2, 0.28)
		vfx.spawn_burst(tp_pos2, 12, tc2, 210.0, Vector2.UP)
	elif t == "emp_debuff":
		var ep_pos: Vector2 = get_tile_center_global(int(ev.get("tile", 7)))
		vfx.spawn_ring(ep_pos, 90.0, Color("#7C6EF8"), 0.34)
		vfx.spawn_number(ep_pos + Vector2(0.0, -24.0), "干扰 EP-%d · 易伤+20%%" % int(ev.get("ep_penalty", 1)), Color("#C4B5FD"), 1.06)
	elif t == "forward_bonus":
		var fb_pos: Vector2 = get_tile_center_global(int(ev.get("tile", 7)))
		vfx.spawn_ring(fb_pos, 86.0, UiTheme.COL_GOLD, 0.30)
		vfx.spawn_number(fb_pos + Vector2(0.0, -24.0), "前压 +%d%% 伤!" % int(ev.get("pct", 25)), UiTheme.COL_GOLD, 1.08)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var idx: int = get_tile_at_local_pos(mm.position)
		if idx != _hover_tile:
			set_hover_tile(idx)
			tile_hovered.emit(idx)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var idx: int = get_tile_at_local_pos(mb.position)
			if idx >= 0:
				tile_clicked.emit(idx)
				accept_event()


func _on_stage_mouse_exited() -> void:
	if _hover_tile != -1:
		set_hover_tile(-1)
		tile_hovered.emit(-1)


func set_hover_tile(idx: int) -> void:
	_hover_tile = idx
	_hovered_enemy_uid = -1
	if _state != null and idx >= 0 and idx < GRID_SIZE:
		var h_occ: Dictionary = _state.get_entity_at_tile(idx)
		if str(h_occ.get("kind", "")) == "enemy":
			_hovered_enemy_uid = int(h_occ.get("uid", -1))
	_hover_unit_key = ("e_%d" % _external_hovered_enemy_uid) if _external_hovered_enemy_uid >= 0 else _token_key_at_tile(idx)
	_recompute_hovered_enemy_intent()
	_update_grid_overlay_visibility(false)
	_apply_hover_occlusion()
	_queue_all_redraws()


func _queue_all_redraws() -> void:
	if _back_atmo != null:
		_back_atmo.queue_redraw()
	if _stage_overlay != null:
		_stage_overlay.queue_redraw()
	if _front_fx_overlay != null:
		_front_fx_overlay.queue_redraw()
	if _front_atmo != null:
		_front_atmo.queue_redraw()


func _step_particles(arr: Array[Dictionary], delta: float, wid: String) -> void:
	for p: Dictionary in arr:
		var ny: float = float(p["y"])
		var nx: float = float(p["x"])
		var spd: float = float(p["spd"])
		if wid == "gale" or wid == "tempest" or wid == "wind_band" or wid == "hyper_wind_band":
			nx += spd * 4.2 * delta
			ny += sin(_anim_t * 2.5 + float(p["ph"])) * 0.04 * delta
			if nx > 1.05:
				nx -= 1.10
		elif wid == "heatwave" or wid == "solar_storm" or wid == "rich_oxygen" or wid == "high_pressure" or wid == "hyper_pressure":
			ny -= spd * 1.45 * delta
			nx += sin(_anim_t * 2.2 + float(p["ph"])) * 0.03 * delta
			if ny < -0.04:
				ny += 1.04
		elif wid == "heavy_gravity" or wid == "event_horizon":
			ny += spd * 1.8 * delta
			if ny > 1.04:
				ny -= 1.08
		elif wid == "high_gravity" or wid == "hyper_high_gravity":
			# LHS 1140 b 稠密大气：斯托克斯阻力让细火山尘缓慢沉降
			ny += spd * 0.22 * delta
			nx += sin(_anim_t * 0.6 + float(p["ph"])) * 0.006 * delta
			if ny > 1.04:
				ny -= 1.08
		elif wid == "cold_snap" or wid == "absolute_zero" or wid == "eternal_frost" or wid == "hyper_eternal_frost":
			ny += spd * 0.72 * delta
			nx += sin(_anim_t * 1.6 + float(p["ph"])) * 0.045 * delta
			if ny > 1.04:
				ny -= 1.08
		else:
			ny += spd * 0.28 * delta
			nx += sin(_anim_t * 0.9 + float(p["ph"])) * 0.015 * delta
			if ny > 1.04:
				ny -= 1.08
		p["x"] = nx
		p["y"] = ny


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	if _bg_mat != null:
		_bg_mat.set_shader_parameter("camera_breath", Vector2(sin(_anim_t * 0.35), cos(_anim_t * 0.27)))
	if _summon_holder != null:
		var s_idx: int = 0
		for ch: Node in _summon_holder.get_children():
			if ch is Control:
				var c: Control = ch as Control
				c.position = Vector2(float(s_idx) * 90.0 + cos(_anim_t * 1.4 + float(s_idx)) * 4.0, sin(_anim_t * 2.6 + float(s_idx) * 1.8) * 6.0)
			s_idx += 1
	var wid: String = _state.current_weather_id if _state != null else "calm"
	_step_particles(_back_particles, delta, wid)
	_step_particles(_front_particles, delta, wid)
	_queue_all_redraws()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _state != null:
		_relayout_all_tokens()


func _relayout_all_tokens() -> void:
	if size.x <= 10.0 or size.y <= 10.0:
		return
	for k: String in _tokens.keys():
		var tok: UnitToken = _tokens[k]
		if not is_instance_valid(tok) or tok.is_dying():
			continue
		var def_id: String = "417" if tok.entity_kind == "player" else tok.unit_def_id
		var tr: Rect2 = _token_rect(tok.current_tile, tok.size_tiles, def_id)
		tok.position = tr.position
		tok.size = tr.size
		tok._layout_children()
	_queue_all_redraws()


func _draw_weather_particles(canvas: Control, arr: Array[Dictionary], is_front: bool) -> void:
	if not GameSettings.is_atmosphere_enabled():
		return
	var w: float = size.x
	var h: float = size.y
	var wid: String = _state.current_weather_id if _state != null else "calm"
	var a_scale: float = 0.72 if is_front else 0.45
	var p_scale: float = clampf(GameSettings.get_vfx_particle_scale(), 0.25, 1.5)
	var limit: int = maxi(1, int(roundf(float(arr.size()) * minf(1.0, p_scale))))
	for idx_p: int in range(mini(limit, arr.size())):
		var p: Dictionary = arr[idx_p]
		var px: float = float(p["x"]) * w
		var py: float = float(p["y"]) * (h - 40.0)
		var sz: float = float(p["sz"])
		var ph: float = float(p["ph"])
		var k: int = int(p["kind"])
		match wid:
			"high_pressure", "hyper_pressure":
				# 升腾的黄铜色蒸汽团
				var steam_a: float = a_scale * (0.30 + 0.20 * sin(_anim_t * 1.8 + ph))
				canvas.draw_circle(Vector2(px, py), sz * 1.6, Color(1.35, 1.05, 0.55, steam_a * 0.55))
				if k == 0:
					canvas.draw_arc(Vector2(px, py), sz * 2.1, PI * 1.1, PI * 1.9, 8, Color(1.55, 1.18, 0.62, steam_a), 1.2, true)
			"heatwave", "solar_storm":
				var c_em: Color = Color(1.75, 0.56, 0.14, a_scale) if k != 0 else Color(1.95, 1.05, 0.26, a_scale * 0.9)
				var tail: Vector2 = Vector2(sin(_anim_t * 3.0 + ph) * 6.0, sz * 3.4)
				canvas.draw_line(Vector2(px, py), Vector2(px, py) + tail, c_em, maxf(1.2, sz * 0.65), true)
				canvas.draw_circle(Vector2(px, py), sz * 0.52, Color(2.0, 1.6, 0.85, a_scale))
			"gale", "tempest", "wind_band", "hyper_wind_band":
				if k == 0:
					var streak: float = 54.0 + sz * 14.0
					canvas.draw_line(Vector2(px - streak, py), Vector2(px, py - 4.0), Color(0.75, 1.25, 1.65, a_scale * 0.52), 1.6 if is_front else 1.2, true)
				else:
					canvas.draw_line(Vector2(px - 26.0, py), Vector2(px, py - 2.0), Color(0.55, 1.38, 1.18, a_scale * 0.75) if wid.begins_with("wind_band") or wid.begins_with("hyper_wind") else Color(1.45, 1.15, 0.65, a_scale * 0.75), 1.8, true)
			"heavy_gravity", "event_horizon":
				if k == 0 and is_front:
					# Levitating dark metallic debris shard shuddering in mid-air
					var dy: float = sin(_anim_t * 4.5 + ph) * 4.0
					var dc: Vector2 = Vector2(px, clampf(py, 90.0, h - 250.0) + dy)
					canvas.draw_colored_polygon(PackedVector2Array([
						dc + Vector2(-sz, -sz * 0.6), dc + Vector2(sz * 1.1, -sz * 0.2), dc + Vector2(sz * 0.3, sz),
					]), Color(0.16, 0.12, 0.22, 0.78))
					canvas.draw_circle(dc, sz * 0.8, Color(1.1, 0.58, 1.7, 0.18))
				else:
					canvas.draw_line(Vector2(px, py - 22.0), Vector2(px, py), Color(1.15, 0.62, 1.75, a_scale * 0.62), 1.8, true)
			"high_gravity", "hyper_high_gravity":
				# 稠密大气中缓慢下坠的灰紫玄武岩微尘
				var dust_a: float = a_scale * (0.36 + 0.14 * sin(_anim_t * 0.8 + ph))
				canvas.draw_circle(Vector2(px, py), sz * 0.62, Color(0.78, 0.70, 0.92, dust_a))
				if k == 0 and is_front:
					canvas.draw_line(Vector2(px, py - sz * 2.2), Vector2(px, py), Color(0.92, 0.66, 1.35, dust_a * 0.45), 1.0, true)
			"rich_oxygen":
				canvas.draw_circle(Vector2(px, py), sz * 1.2, Color(0.32, 0.92, 1.25, a_scale * 0.28))
				canvas.draw_arc(Vector2(px, py), sz * 1.2, 0.0, TAU, 10, Color(0.62, 1.35, 1.65, a_scale * 0.68), 1.2, true)
			"deep_sea", "hyper_deep_sea":
				var bio_c: Color = Color(0.76, 0.36, 0.60, a_scale * 0.72) if k == 0 else Color(0.32, 0.88, 0.84, a_scale * 0.62)
				canvas.draw_circle(Vector2(px, py), sz * 1.05, Color(bio_c.r, bio_c.g, bio_c.b, bio_c.a * 0.34))
				canvas.draw_arc(Vector2(px, py), sz * 1.05, 0.0, TAU, 10, bio_c, 1.2, true)
			"cold_snap", "absolute_zero", "eternal_frost", "hyper_eternal_frost":
				var c_ice: Color = Color(0.85, 1.18, 1.45, a_scale * 0.85)
				canvas.draw_circle(Vector2(px, py), sz * 0.75, c_ice)
				if is_front and k == 0:
					canvas.draw_line(Vector2(px - sz, py), Vector2(px + sz, py), c_ice, 1.1)
					canvas.draw_line(Vector2(px, py - sz), Vector2(px, py + sz), c_ice, 1.1)
			"cold_shore", "hyper_cold_shore":
				var cs_col: Color = Color(0.76, 1.08, 1.38, a_scale * 0.84) if k == 0 else Color(1.18, 0.44, 0.36, a_scale * 0.56)
				canvas.draw_circle(Vector2(px, py), sz * 0.80, cs_col)
				if is_front and k == 0:
					canvas.draw_line(Vector2(px - sz, py), Vector2(px + sz, py), cs_col, 1.1)
					canvas.draw_line(Vector2(px, py - sz), Vector2(px, py + sz), cs_col, 1.1)
			"long_dusk", "hyper_long_dusk":
				var ld_col: Color = Color(0.74, 0.48, 1.12, a_scale * 0.78) if k == 0 else Color(1.12, 0.68, 0.36, a_scale * 0.62)
				canvas.draw_arc(Vector2(px, py), sz * 1.15, 0.0, TAU, 12, ld_col, 1.3, true)
				canvas.draw_circle(Vector2(px, py), sz * 0.45, Color(ld_col.r, ld_col.g, ld_col.b, ld_col.a * 0.65))
			"ancient_sun", "hyper_ancient_sun":
				var as_col: Color = Color(1.18, 0.94, 0.56, a_scale * 0.78) if k == 0 else Color(0.86, 0.78, 1.08, a_scale * 0.58)
				canvas.draw_circle(Vector2(px, py), sz * 0.82, as_col)
				if is_front and k == 0:
					canvas.draw_arc(Vector2(px, py), sz * 1.45, 0.0, TAU, 10, Color(as_col.r, as_col.g, as_col.b, as_col.a * 0.45), 1.1, true)
			"receiver_veil", "hyper_receiver_veil":
				var rv_col: Color = Color(0.46, 0.72, 0.98, a_scale * 0.68) if k == 0 else Color(0.82, 0.88, 1.08, a_scale * 0.50)
				canvas.draw_line(Vector2(px, py - sz * 2.2), Vector2(px, py + sz * 2.2), rv_col, 1.4, true)
				canvas.draw_circle(Vector2(px, py), sz * 0.55, rv_col)
			"solar_wind", "hyper_solar_wind":
				var sw_col: Color = Color(1.38, 1.06, 0.50, a_scale * 0.85) if k == 0 else Color(1.18, 0.84, 0.38, a_scale * 0.68)
				canvas.draw_circle(Vector2(px, py), sz * 0.92, sw_col)
				if is_front:
					canvas.draw_line(Vector2(px - sz * 2.4, py - sz * 1.0), Vector2(px + sz * 2.4, py + sz * 1.0), Color(sw_col.r, sw_col.g, sw_col.b, sw_col.a * 0.55), 1.5, true)
			"homecoming", "hyper_homecoming":
				var hc_col: Color = Color(0.55, 1.28, 1.08, a_scale * 0.78) if k == 0 else Color(1.32, 1.12, 0.64, a_scale * 0.72)
				canvas.draw_circle(Vector2(px, py), sz * 0.86, hc_col)
				if is_front:
					canvas.draw_arc(Vector2(px, py), sz * 1.55, 0.0, TAU, 10, Color(hc_col.r, hc_col.g, hc_col.b, hc_col.a * 0.42), 1.1, true)
			"aurora", "prism_aurora":
				var ca: Color = Color(0.45, 1.55, 1.15, a_scale * 0.8) if k == 0 else (Color(1.55, 0.52, 1.35, a_scale * 0.75) if k == 1 else Color(1.65, 1.32, 0.55, a_scale * 0.70))
				canvas.draw_circle(Vector2(px, py), sz * 0.72, ca)
			_:
				# Calm golden foundry dust motes + occasional soft distant steam puff
				var glow: float = 0.5 + 0.5 * sin(_anim_t * 2.0 + ph)
				canvas.draw_circle(Vector2(px, py), sz * 0.68, Color(1.0, 0.82, 0.52, a_scale * 0.42 * glow))


func _draw_back_atmosphere() -> void:
	if _back_atmo == null:
		return
	_draw_weather_particles(_back_atmo, _back_particles, false)


func _draw_front_atmosphere() -> void:
	if _front_atmo == null:
		return
	_draw_weather_particles(_front_atmo, _front_particles, true)


func _draw_stage_overlay() -> void:
	if _stage_overlay == null:
		return
	var w: float = size.x
	var h: float = size.y
	var oc_active: bool = (_state != null and _state.weather_overclock_turns > 0)

	# Seamless multi-stop atmospheric gradient softening floor into bottom dock (NO hard box bar!)
	var grad_steps: int = 10
	var g_top: float = h - 252.0
	var g_h: float = 252.0 / float(grad_steps)
	for gi: int in range(grad_steps):
		var u: float = float(gi + 1) / float(grad_steps)
		var alpha: float = u * u * 0.66
		_stage_overlay.draw_rect(Rect2(0.0, g_top + float(gi) * g_h, w, g_h + 1.0), Color(0.02, 0.03, 0.06, alpha))

	if oc_active:
		var pulse_oc: float = 0.55 + 0.45 * sin(_anim_t * 4.5)
		var corners: Array[Vector2] = _grid_corners()
		_stage_overlay.draw_polyline(PackedVector2Array([corners[0], corners[1], corners[3], corners[2], corners[0]]), Color(1.35, 0.88, 0.24, 0.40 * pulse_oc), 2.5, true)

	var font: Font = theme.default_font if (theme != null and theme.default_font != null) else UiTheme.get_ui_font()

	# v3.0.2 Default Idle State = 100% Clean Painted Battlefield (0 wireframe grid lines, 0 row pills, 0 red 危 clutter!)
	var ov_a: float = clampf(grid_overlay_alpha, 0.0, 1.0)
	if ov_a <= 0.005:
		return

	var always_on: bool = (GameSettingsV3.battle_grid_mode == "always_visible")
	var eff_enemy_uid: int = _effective_hovered_enemy_uid()
	var is_enemy_hover_mode: bool = (eff_enemy_uid >= 0 and not _is_targeting)
	var is_preview_mode: bool = (not _preview_card_tiles.is_empty() and not _is_targeting)
	var show_all_danger: bool = always_on or (_is_targeting and _preview_card_show_danger) or (is_preview_mode and _preview_card_show_danger)
	var player_tile_i: int = _state.player_tile if _state != null else -1

	# Perspective floor tactical hologram (drawn ONLY on enemy hover, positional card preview, targeting, or always_visible mode!)
	for i: int in range(GRID_SIZE):
		var q: PackedVector2Array = get_tile_quad(i)
		var outline: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		var is_legal: bool = (_is_targeting and _legal_tiles.has(i))
		var is_preview_tile: bool = (is_preview_mode and _preview_card_tiles.has(i))
		var is_hover: bool = (i == _hover_tile)
		var is_enemy_atk_tile: bool = (is_enemy_hover_mode and _hovered_enemy_attack_tiles.has(i))
		var is_danger: bool = is_enemy_atk_tile or (show_all_danger and _danger_dmg_map.has(i))
		var danger_val: int = _hovered_enemy_attack_dmg if is_enemy_atk_tile else int(_danger_dmg_map.get(i, 0))
		var enemy_side: bool = (i % GRID_W) >= 3

		if is_enemy_atk_tile and _hovered_enemy_attack_dmg <= 0 and _hovered_enemy_intent_tag == "前压追击":
			# Hovered enemy's pursuit landing tile (clean perspective amber-gold floor quad)
			var pp_p: float = (0.76 + 0.24 * sin(_anim_t * 5.6)) * ov_a
			var p_cent: Vector2 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			var p_in: PackedVector2Array = PackedVector2Array([
				q[0].lerp(p_cent, 0.055), q[1].lerp(p_cent, 0.055),
				q[2].lerp(p_cent, 0.055), q[3].lerp(p_cent, 0.055),
				q[0].lerp(p_cent, 0.055),
			])
			CommercialUiTheme.safe_draw_polygon(_stage_overlay, q, Color(0.95, 0.62, 0.16, 0.24 * pp_p))
			_stage_overlay.draw_polyline(p_in, Color(1.55, 0.92, 0.28, 0.90 * pp_p), 2.0, true)
		elif is_danger and not is_legal:
			# v3.0.2 Clean ground-hugged 1-point-perspective floor quad (zero air spiderweb lines, zero hatching clutter!)
			var dp: float = (0.82 + 0.18 * sin(_anim_t * 5.4)) * ov_a
			var soft_k: float = 0.72 if (not is_enemy_atk_tile and not always_on) else 1.0
			var cent: Vector2 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			var iq: PackedVector2Array = PackedVector2Array([
				q[0].lerp(cent, 0.055), q[1].lerp(cent, 0.055),
				q[2].lerp(cent, 0.055), q[3].lerp(cent, 0.055),
				q[0].lerp(cent, 0.055),
			])
			CommercialUiTheme.safe_draw_polygon(_stage_overlay, q, Color(0.88, 0.18, 0.16, 0.24 * dp * soft_k))
			_stage_overlay.draw_polyline(iq, Color(1.52, 0.34, 0.26, 0.88 * dp * soft_k), 1.8, true)
			# 4 tactical corner ticks lying flat on the perspective floor deck
			var br_t: float = 0.18
			var br_c: Color = Color(1.68, 0.56, 0.32, 0.94 * dp * soft_k)
			_stage_overlay.draw_line(q[0], q[0].lerp(q[1], br_t), br_c, 2.2)
			_stage_overlay.draw_line(q[0], q[0].lerp(q[3], br_t * 1.4), br_c, 2.2)
			_stage_overlay.draw_line(q[1], q[1].lerp(q[0], br_t), br_c, 2.2)
			_stage_overlay.draw_line(q[1], q[1].lerp(q[2], br_t * 1.4), br_c, 2.2)
			_stage_overlay.draw_line(q[2], q[2].lerp(q[3], br_t), br_c, 2.4)
			_stage_overlay.draw_line(q[2], q[2].lerp(q[1], br_t * 1.4), br_c, 2.4)
			_stage_overlay.draw_line(q[3], q[3].lerp(q[2], br_t), br_c, 2.4)
			_stage_overlay.draw_line(q[3], q[3].lerp(q[0], br_t * 1.4), br_c, 2.4)
			if font != null and danger_val > 0:
				var dp_r: Rect2 = get_tile_hazard_pill_rect(i)
				var dp_sb: StyleBoxFlat = UiTheme.make_box(Color(0.16, 0.03, 0.05, 0.92 * ov_a), Color(1.0, 0.38, 0.32, 0.94 * ov_a), 1, 5, 0, 0)
				_stage_overlay.draw_style_box(dp_sb, dp_r)
				_stage_overlay.draw_string(font, Vector2(dp_r.position.x, dp_r.position.y + 13.0), "危 %d" % danger_val, HORIZONTAL_ALIGNMENT_CENTER, dp_r.size.x, 10, Color(0.996, 0.955, 0.945, ov_a))
		elif is_legal or is_preview_tile:
			var lp: float = (0.74 + 0.26 * sin(_anim_t * 5.2)) * ov_a
			var is_cyan_mv: bool = (_preview_card_kind == "move" or (is_legal and _preview_card_show_danger))
			var is_gold_act: bool = (_preview_card_kind == "prosthetic" or _preview_card_kind == "push")
			var base_fill: Color = Color(0.10, 0.46, 0.56, 0.30 * ov_a) if is_cyan_mv else (Color(0.50, 0.36, 0.08, 0.28 * ov_a) if is_gold_act else Color(0.10, 0.42, 0.28, (0.36 if is_hover else 0.24) * ov_a))
			var lcol: Color = Color(0.32, 1.48, 1.65, 0.92 * lp) if is_cyan_mv else (Color(1.52, 1.12, 0.32, 0.94 * lp) if (is_hover or is_gold_act) else Color(0.28, 1.38, 0.86, 0.88 * lp))
			if is_danger:
				# Legal landing tile that is ALSO currently under threat -> dual cyan/amber warning tint
				base_fill = Color(0.58, 0.18, 0.16, 0.26 * ov_a)
			CommercialUiTheme.safe_draw_polygon(_stage_overlay, q, base_fill)
			_stage_overlay.draw_polyline(outline, lcol, 2.2, true)
			var tick: float = 0.18
			_stage_overlay.draw_line(q[3], q[3].lerp(q[2], tick), lcol, 2.8)
			_stage_overlay.draw_line(q[3], q[3].lerp(q[0], tick * 1.8), lcol, 2.8)
			_stage_overlay.draw_line(q[2], q[2].lerp(q[3], tick), lcol, 2.8)
			_stage_overlay.draw_line(q[2], q[2].lerp(q[1], tick * 1.8), lcol, 2.8)
		elif is_enemy_hover_mode and not always_on:
			# Subtle white/cyan floor corner dots on non-targeted tiles (alpha ~ 0.14) so the 6x3 layout stays effortlessly readable without wireframe clutter!
			var dot_col: Color = Color(0.76, 0.92, 0.98, 0.15 * ov_a)
			if i == player_tile_i:
				CommercialUiTheme.safe_draw_polygon(_stage_overlay, q, Color(0.20, 0.78, 0.92, 0.12 * ov_a))
				_stage_overlay.draw_polyline(outline, Color(0.42, 0.92, 1.0, 0.45 * ov_a), 1.4, true)
			for ci_d: int in range(4):
				_stage_overlay.draw_circle(q[ci_d], 2.0, dot_col)
		else:
			# Subtle low-profile perspective floor hologram brackets hugging the deck
			var base_a: float = (0.18 if always_on else 0.11) * ov_a
			var side_tint: Color = Color(0.30, 0.55, 0.95, 0.04 * ov_a) if not enemy_side else Color(0.95, 0.35, 0.30, 0.04 * ov_a)
			if i == player_tile_i:
				side_tint = Color(0.22, 0.78, 0.92, 0.14 * ov_a)
			elif _state != null and _state.day_night_zones:
				var in_day: bool = _state.is_tile_in_day_zone(i)
				side_tint = Color(0.96, 0.28, 0.18, 0.12 * ov_a) if in_day else Color(0.18, 0.44, 0.94, 0.12 * ov_a)
			CommercialUiTheme.safe_draw_polygon(_stage_overlay, q, side_tint)
			if is_hover:
				CommercialUiTheme.safe_draw_polygon(_stage_overlay, q, Color(1.0, 0.86, 0.50, 0.12 * ov_a))
			var edge_col: Color = Color(0.42, 0.92, 1.0, 0.65 * ov_a) if i == player_tile_i else (Color(0.95, 0.82, 0.52, 0.70 * ov_a) if is_hover else Color(0.56, 0.78, 0.84, base_a))
			_stage_overlay.draw_polyline(outline, edge_col, 1.6 if (is_hover or i == player_tile_i) else 0.9, true)
			var ch_t: float = 0.14
			var ch_col: Color = Color(CommercialUiTheme.COL_GOLD_BRIGHT.r, CommercialUiTheme.COL_GOLD_BRIGHT.g, CommercialUiTheme.COL_GOLD_BRIGHT.b, (0.65 if is_hover else 0.24) * ov_a)
			_stage_overlay.draw_line(q[3], q[3].lerp(q[2], ch_t), ch_col, 1.6 if is_hover else 1.0)
			_stage_overlay.draw_line(q[2], q[2].lerp(q[3], ch_t), ch_col, 1.6 if is_hover else 1.0)
			_stage_overlay.draw_line(q[0], q[0].lerp(q[1], ch_t), ch_col, 1.2 if is_hover else 0.85)
			_stage_overlay.draw_line(q[1], q[1].lerp(q[0], ch_t), ch_col, 1.2 if is_hover else 0.85)

	# Centre seam between player & enemy halves (scaled smoothly by ov_a)
	var seam_col: Color = Color(0.98, 0.78, 0.36, 0.68 * ov_a) if (_state != null and _state.day_night_zones) else Color(0.95, 0.76, 0.42, 0.34 * ov_a)
	_stage_overlay.draw_line(grid_point(0.5, 0.0), grid_point(0.5, 1.0), seam_col, 2.2, true)

	# Row badges (后排 / 中排 / 前排) ONLY shown when grid overlay is active (always_visible / targeting / preview / hover)
	if font != null and ov_a > 0.08:
		for ry: int in range(GRID_H):
			var lr: Rect2 = get_row_badge_rect(ry)
			CommercialUiTheme.draw_chamfered_frame(_stage_overlay, lr, Color(0.84, 0.66, 0.38, 0.82 * ov_a), Color(0.035, 0.075, 0.105, 0.84 * ov_a), 4.0, false, false, _anim_t)
			_stage_overlay.draw_string(font, Vector2(lr.position.x, lr.position.y + 12.0), ROW_LABELS[ry], HORIZONTAL_ALIGNMENT_CENTER, lr.size.x, 10, Color(0.98, 0.88, 0.68, 0.94 * ov_a))


func _draw_front_terrain_fx() -> void:
	if _front_fx_overlay == null:
		return
	var font: Font = theme.default_font if (theme != null and theme.default_font != null) else UiTheme.get_ui_font()
	if _state != null:
		for i: int in range(GRID_SIZE):
			var te: Dictionary = _preview_tile_overrides[i] if _preview_tile_overrides.has(i) else (_state.tile_effects[i] if i < _state.tile_effects.size() else {})
			if str(te.get("kind", "")) == "":
				continue
			_draw_ground_fx_on(_front_fx_overlay, i, te, font)

	# Arena-wide mechanic banners (CH03 Day/Night split & CH04 Debris collision bonus):
	# Drawn on front overlay in the clear upper air corridor below _headline_pill (y=60..84)
	# and above back-row unit silhouettes so sprites never clip or occlude them.
	if font != null and _state != null:
		var cx: float = size.x * 0.5
		var corr_w: float = size.x - 388.0 - 382.0
		if _state.day_night_zones:
			var left_day: bool = (_state.day_side == "left")
			var left_lbl: String = "◀ ☀ 永昼区 · 辐/热+30%" if left_day else "◀ ★ 永夜区 · 回合末+200血"
			var right_lbl: String = "★ 永夜区 · 回合末+200血 ▶" if left_day else "☀ 永昼区 · 辐/热+30% ▶"
			var pill_w: float = 176.0
			var pill_h: float = 22.0
			var gap: float = 12.0
			var banner_y: float = 90.0 if corr_w >= (pill_w * 2.0 + gap + 8.0) else 164.0
			var lp_r: Rect2 = Rect2(cx - pill_w - gap * 0.5, banner_y, pill_w, pill_h)
			var rp_r: Rect2 = Rect2(cx + gap * 0.5, banner_y, pill_w, pill_h)
			var day_col: Color = Color("#FF9A76")
			var night_col: Color = Color("#93C5FD")
			var l_col: Color = day_col if left_day else night_col
			var r_col: Color = night_col if left_day else day_col
			var l_sb: StyleBoxFlat = UiTheme.make_box(Color(0.04, 0.05, 0.09, 0.88), Color(l_col.r, l_col.g, l_col.b, 0.82), 1, 5, 0, 0)
			var r_sb: StyleBoxFlat = UiTheme.make_box(Color(0.04, 0.05, 0.09, 0.88), Color(r_col.r, r_col.g, r_col.b, 0.82), 1, 5, 0, 0)
			_front_fx_overlay.draw_style_box(l_sb, lp_r)
			_front_fx_overlay.draw_style_box(r_sb, rp_r)
			_front_fx_overlay.draw_string(font, lp_r.position + Vector2(0.0, 15.0), left_lbl, HORIZONTAL_ALIGNMENT_CENTER, pill_w, 10, l_col)
			_front_fx_overlay.draw_string(font, rp_r.position + Vector2(0.0, 15.0), right_lbl, HORIZONTAL_ALIGNMENT_CENTER, pill_w, 10, r_col)
		elif _state.collision_bonus_pct > 100:
			var cb_lbl: String = "◆ 碎环碰撞伤害 ×%d%%" % _state.collision_bonus_pct
			var cb_w: float = 188.0
			var cb_h: float = 22.0
			var cb_y: float = 90.0 if corr_w >= (cb_w + 12.0) else 164.0
			var cb_r: Rect2 = Rect2(cx - cb_w * 0.5, cb_y, cb_w, cb_h)
			var cb_sb: StyleBoxFlat = UiTheme.make_box(Color(0.04, 0.06, 0.10, 0.88), Color(0.84, 0.65, 0.35, 0.84), 1, 5, 0, 0)
			_front_fx_overlay.draw_style_box(cb_sb, cb_r)
			_front_fx_overlay.draw_string(font, cb_r.position + Vector2(0.0, 15.0), cb_lbl, HORIZONTAL_ALIGNMENT_CENTER, cb_w, 10, Color("#F3D58D"))

	# Active enemy spotlight telegraph & action bubble during sequential enemy turn playback
	if _active_enemy_uid != -1:
		var pulse_act: float = 0.65 + 0.35 * sin(_anim_t * 10.0)
		for at_tile: int in _active_enemy_tiles:
			if at_tile >= 0 and at_tile < GRID_SIZE:
				var aq: PackedVector2Array = get_tile_quad(at_tile)
				var aout: PackedVector2Array = PackedVector2Array([aq[0], aq[1], aq[2], aq[3], aq[0]])
				_front_fx_overlay.draw_colored_polygon(aq, Color(1.0, 0.20, 0.16, 0.26 * pulse_act))
				_front_fx_overlay.draw_polyline(aout, Color(1.65, 0.42, 0.28, 0.95 * pulse_act), 3.0, true)
		var act_tok_key: String = "e_%d" % _active_enemy_uid
		if _tokens.has(act_tok_key) and is_instance_valid(_tokens[act_tok_key]):
			var act_tok: UnitToken = _tokens[act_tok_key]
			if _active_is_pursuit and _active_move_dest >= 0 and _active_move_dest < GRID_SIZE:
				var p_from: Vector2 = get_tile_foot_local(act_tok.current_tile) - Vector2(0.0, 12.0)
				var p_to: Vector2 = get_tile_foot_local(_active_move_dest) - Vector2(0.0, 12.0)
				_front_fx_overlay.draw_line(p_from, p_to, Color(1.55, 0.78, 0.24, 0.92), 4.0, true)
				var p_dir: Vector2 = (p_to - p_from).normalized()
				if p_dir.length() > 0.1:
					var p_perp: Vector2 = Vector2(-p_dir.y, p_dir.x)
					_front_fx_overlay.draw_colored_polygon(PackedVector2Array([p_to, p_to - p_dir * 14.0 + p_perp * 8.0, p_to - p_dir * 14.0 - p_perp * 8.0]), Color("#FDE68A"))
			if _active_action_bubble != "" and font != null:
				var hr_act: Rect2 = act_tok.get_hit_rect_local()
				var b_sz: Vector2 = font.get_string_size(_active_action_bubble, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
				var bw: float = clampf(b_sz.x + 22.0, 110.0, 260.0)
				var bh: float = 24.0
				var bx: float = clampf(hr_act.get_center().x - bw * 0.5, 8.0, maxf(8.0, size.x - bw - 8.0))
				var by: float = maxf(172.0, hr_act.position.y - bh - 8.0)
				var br: Rect2 = Rect2(bx, by, bw, bh)
				var b_accent: Color = UiTheme.COL_GOLD if _active_is_pursuit else UiTheme.COL_DANGER
				CommercialUiTheme.draw_chamfered_frame(_front_fx_overlay, br, b_accent, Color(0.03, 0.08, 0.10, 0.94), 6.0, false, false, _anim_t)
				_front_fx_overlay.draw_string(font, Vector2(bx, by + 16.5), _active_action_bubble, HORIZONTAL_ALIGNMENT_CENTER, bw, 12, Color("#FFF8EB"))

	# Planned melee pursuit arrows: ONLY shown when hovering that enemy OR in always_visible grid mode!
	var eff_hov_uid: int = _effective_hovered_enemy_uid()
	var ov_fx_a: float = clampf(grid_overlay_alpha, 0.0, 1.0)
	if _active_enemy_uid == -1 and _state != null and ov_fx_a > 0.02:
		var always_grid: bool = (GameSettingsV3.battle_grid_mode == "always_visible")
		for pe: Dictionary in _state.get_alive_enemies():
			if not bool(pe.get("planned_pursuit", false)):
				continue
			var pe_uid: int = int(pe.get("uid", -1))
			var is_hov_p: bool = (pe_uid == eff_hov_uid)
			if not is_hov_p and not always_grid:
				continue
			var p_dest: int = int(pe.get("planned_pursuit_dest", -1))
			if p_dest < 0 or p_dest >= GRID_SIZE:
				continue
			var p_alpha: float = (0.92 if is_hov_p else 0.54) * ov_fx_a
			var p_a: Vector2 = get_tile_foot_local(int(pe.get("tile", 0))) - Vector2(0.0, 10.0)
			var p_b: Vector2 = get_tile_foot_local(p_dest) - Vector2(0.0, 10.0)
			var p_col: Color = Color(1.45, 0.85, 0.26, p_alpha)
			_front_fx_overlay.draw_line(p_a, p_b, p_col, 3.2 if is_hov_p else 2.2, true)
			var pv: Vector2 = (p_b - p_a).normalized()
			if pv.length() > 0.1:
				var pp: Vector2 = Vector2(-pv.y, pv.x)
				_front_fx_overlay.draw_colored_polygon(PackedVector2Array([p_b, p_b - pv * 12.0 + pp * 6.5, p_b - pv * 12.0 - pp * 6.5]), p_col)
			var dq: PackedVector2Array = get_tile_quad(p_dest)
			_front_fx_overlay.draw_polyline(PackedVector2Array([dq[0], dq[1], dq[2], dq[3], dq[0]]), Color(1.45, 0.85, 0.26, p_alpha * 0.85), 2.0, true)

	# Hovered enemy crisp ground target ring under its feet (NO messy criss-crossing air trajectory lines!)
	if eff_hov_uid != -1 and _state != null and ov_fx_a > 0.02:
		var he: Dictionary = _state.get_enemy_by_uid(eff_hov_uid)
		if not he.is_empty():
			var h_tile: int = int(he.get("tile", 0))
			var h_sz: int = maxi(1, int(he.get("size_tiles", 1)))
			var h_tile_end: int = clampi(h_tile + h_sz - 1, 0, GRID_SIZE - 1)
			if _tile_xy(h_tile_end).y != _tile_xy(h_tile).y:
				h_tile_end = h_tile
			var h_foot: Vector2 = (get_tile_foot_local(h_tile) + get_tile_foot_local(h_tile_end)) * 0.5
			var ic: Color = _hovered_enemy_intent_col
			var ring_r: float = 54.0 if h_sz <= 1 else 78.0
			var pulse_r: float = 1.0 + 0.03 * sin(_anim_t * 5.0)
			_front_fx_overlay.draw_set_transform(h_foot, 0.0, Vector2(1.0, 0.27))
			_front_fx_overlay.draw_circle(Vector2.ZERO, ring_r * pulse_r, Color(ic.r, ic.g, ic.b, 0.14 * ov_fx_a))
			_front_fx_overlay.draw_arc(Vector2.ZERO, ring_r * pulse_r, 0.0, TAU, 36, Color(ic.r * 1.25, ic.g * 1.25, ic.b * 1.25, 0.90 * ov_fx_a), 2.6, true)
			_front_fx_overlay.draw_arc(Vector2.ZERO, ring_r * 0.78, _anim_t * 1.4, _anim_t * 1.4 + PI * 1.4, 24, Color(1.0, 0.88, 0.52, 0.72 * ov_fx_a), 1.6, true)
			_front_fx_overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if _hovered_enemy_intent_tag != "" and font != null:
				var tag_w: float = clampf(font.get_string_size(_hovered_enemy_intent_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 18.0, 62.0, 128.0)
				var tag_r: Rect2 = Rect2(h_foot.x - tag_w * 0.5, h_foot.y + 8.0, tag_w, 18.0)
				var tag_sb: StyleBoxFlat = UiTheme.make_box(Color(0.04, 0.07, 0.11, 0.90 * ov_fx_a), Color(ic.r, ic.g, ic.b, 0.90 * ov_fx_a), 1, 5, 0, 0)
				_front_fx_overlay.draw_style_box(tag_sb, tag_r)
				_front_fx_overlay.draw_string(font, Vector2(tag_r.position.x, tag_r.position.y + 13.0), _hovered_enemy_intent_tag, HORIZONTAL_ALIGNMENT_CENTER, tag_w, 10, Color(1.0, 0.96, 0.88, ov_fx_a))

	# Push / pull trajectory preview arrow (2D: away from / toward the player)
	if _preview_push_tile >= 0 and _preview_push_delta != 0 and _state != null:
		var src: int = _preview_push_tile
		var dir: Vector2i = GridSystem.direction_away(_state, _state.player_tile, src) if _preview_push_delta > 0 else GridSystem.direction_toward(_state, src, _state.player_tile)
		var dst: int = src
		var hit_wall: bool = false
		for _k: int in range(absi(_preview_push_delta)):
			var n: int = GridSystem.step(_state, dst, dir)
			if n < 0:
				hit_wall = true
				break
			dst = n
		var lift: Vector2 = Vector2(0.0, -34.0)
		var p_a: Vector2 = get_tile_foot_local(src) + lift
		var p_b: Vector2 = get_tile_foot_local(dst) + lift
		if dst == src:
			p_b = p_a + Vector2(float(dir.x), float(dir.y) * 0.5) * 46.0
		_front_fx_overlay.draw_line(p_a, p_b, Color(0.52, 1.15, 1.65, 0.90), 5.0, true)
		var adir: Vector2 = (p_b - p_a).normalized()
		if adir.length() > 0.1:
			var perp: Vector2 = Vector2(-adir.y, adir.x)
			_front_fx_overlay.draw_colored_polygon(PackedVector2Array([p_b, p_b - adir * 16.0 + perp * 9.0, p_b - adir * 16.0 - perp * 9.0]), Color("#BAE6FD"))
			if hit_wall:
				_front_fx_overlay.draw_line(p_b + perp * 14.0, p_b - perp * 14.0, Color(1.6, 0.6, 0.4, 0.9), 3.0)


func _draw_ground_fx_on(canvas: Control, tile_idx: int, te: Dictionary, font: Font) -> void:
	var kind: String = str(te.get("kind", ""))
	if kind == "":
		return
	var q: PackedVector2Array = get_tile_quad(tile_idx)
	var col: Color = UiTheme.tile_badge_color(te)
	var c: Vector2 = get_tile_foot_local(tile_idx)
	var tw: float = maxf(30.0, q[2].x - q[3].x)
	var th: float = maxf(12.0, q[3].y - q[0].y)
	var rs: float = clampf(tw / 200.0, 0.55, 1.2)
	var base_y: float = c.y + th * 0.18
	# Soft tint so the marked tile reads on the painted floor
	canvas.draw_colored_polygon(q, Color(col.r, col.g, col.b, 0.12))
	var glow_rect: Rect2 = Rect2(c - Vector2(tw * 0.48, th * 0.56), Vector2(tw * 0.96, th * 1.12))
	if kind == "fire" or kind == "lava" or bool(te.get("molten_cage", false)):
		# Smooth GradientTexture2D radial fire/lava light (zero concentric banding!)
		if _fx_glow_tex != null:
			var glow_col: Color = Color(1.65, 0.36, 0.10, 0.46) if kind == "lava" else Color(1.75, 0.62, 0.18, 0.38)
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, glow_col)
		if kind == "lava":
			# Cracked basalt crust + pulsing incandescent magma fissures + rising crimson heat haze
			var lp_pulse: float = 0.72 + 0.28 * sin(_anim_t * 4.6 + float(tile_idx))
			var crack_a: PackedVector2Array = PackedVector2Array([
				q[3].lerp(q[0], 0.25).lerp(c, 0.18),
				c + Vector2(-tw * 0.14, -th * 0.08),
				c + Vector2(tw * 0.08, th * 0.10),
				q[2].lerp(q[1], 0.42).lerp(c, 0.16),
			])
			var crack_b: PackedVector2Array = PackedVector2Array([
				c + Vector2(-tw * 0.06, -th * 0.22),
				c + Vector2(tw * 0.02, th * 0.02),
				c + Vector2(-tw * 0.10, th * 0.22),
			])
			canvas.draw_polyline(crack_a, Color(1.85, 0.42, 0.10, 0.82 * lp_pulse), 3.4, true)
			canvas.draw_polyline(crack_a, Color(2.0, 1.48, 0.48, 0.92 * lp_pulse), 1.4, true)
			canvas.draw_polyline(crack_b, Color(1.85, 0.52, 0.14, 0.78 * lp_pulse), 2.4, true)
			for hm: int in range(4):
				var hy: float = base_y - fmod(_anim_t * 24.0 + float(hm) * 16.0, 48.0 * rs)
				var hx: float = c.x + sin(_anim_t * 2.5 + float(hm) * 1.9) * tw * 0.24
				canvas.draw_circle(Vector2(hx, hy), 7.0 * rs, Color(0.55, 0.12, 0.08, 0.22))
		# Smooth layered glowing flame ribbons + rising gradient ember sparks (zero sharp spikes!)
		var n_ribbons: int = 6 if kind == "lava" else 5
		var segs: int = 5
		for f_i: int in range(n_ribbons):
			var u_x: float = float(f_i) / float(maxi(1, n_ribbons - 1))
			var fx: float = lerpf(c.x - tw * 0.33, c.x + tw * 0.33, u_x)
			var ph: float = float(f_i) * 1.65 + float(tile_idx) * 0.9
			var fh: float = ((38.0 if kind == "lava" else 30.0) + sin(_anim_t * 6.2 + ph) * 6.5) * rs
			var base_w: float = (12.0 if kind == "lava" else 10.0) * rs
			if _fx_glow_tex != null:
				var br_g: float = base_w * 1.9
				canvas.draw_texture_rect(_fx_glow_tex, Rect2(Vector2(fx - br_g, base_y - br_g * 0.72), Vector2(br_g * 2.0, br_g * 1.25)), false, Color(1.75, 0.52, 0.14, 0.32))
			for s_i: int in range(segs):
				var v0: float = float(s_i) / float(segs)
				var v1: float = float(s_i + 1) / float(segs)
				var sw0: float = sin(_anim_t * 6.8 + ph + v0 * 2.8) * 5.0 * rs * v0
				var sw1: float = sin(_anim_t * 6.8 + ph + v1 * 2.8) * 5.0 * rs * v1
				var w0: float = base_w * sin((1.0 - v0 * 0.88) * PI * 0.5)
				var w1: float = base_w * sin((1.0 - v1 * 0.88) * PI * 0.5) * 0.78
				var p0: Vector2 = Vector2(fx + sw0, base_y - fh * v0)
				var p1: Vector2 = Vector2(fx + sw1, base_y - fh * v1)
				var a_out: float = (1.0 - v0 * 0.65) * 0.52
				var col_out: Color = Color(1.65, 0.36, 0.10, a_out).lerp(Color(1.90, 0.72, 0.18, a_out * 0.85), v0)
				canvas.draw_colored_polygon(PackedVector2Array([
					p0 + Vector2(-w0, 0.0), p1 + Vector2(-w1, 0.0), p1 + Vector2(w1, 0.0), p0 + Vector2(w0, 0.0),
				]), col_out)
				if v1 <= 0.82:
					var iw0: float = w0 * 0.48
					var iw1: float = w1 * 0.42
					var a_in: float = (1.0 - v0 * 0.72) * 0.74
					canvas.draw_colored_polygon(PackedVector2Array([
						p0 + Vector2(-iw0, 0.0), p1 + Vector2(-iw1, 0.0), p1 + Vector2(iw1, 0.0), p0 + Vector2(iw0, 0.0),
					]), Color(2.0, 1.42, 0.52, a_in))
		# Rising glowing ember sparks with smooth sinusoidal fade
		for em_i: int in range(8):
			var e_ph: float = fmod(_anim_t * (0.68 + float(em_i % 3) * 0.14) + float(em_i) * 0.17 + float(tile_idx) * 0.13, 1.0)
			var ex: float = lerpf(c.x - tw * 0.34, c.x + tw * 0.34, float(em_i) / 7.0) + sin(_anim_t * 3.8 + float(em_i) * 2.1) * 6.0 * rs
			var ey: float = base_y - e_ph * 54.0 * rs
			var ea: float = sin(e_ph * PI)
			var er: float = (2.6 - e_ph * 1.1) * rs
			if _fx_glow_tex != null:
				canvas.draw_texture_rect(_fx_glow_tex, Rect2(Vector2(ex - er * 2.6, ey - er * 2.6), Vector2(er * 5.2, er * 5.2)), false, Color(1.95, 0.78, 0.20, ea * 0.55))
			canvas.draw_circle(Vector2(ex, ey), maxf(1.0, er), Color(2.0, 1.56, 0.68, ea * 0.92))
	if kind == "gravity_well" or kind == "singularity_well" or bool(te.get("molten_cage", false)):
		# Smooth GradientTexture2D gravity accretion halo (0 concentric ring banding!) + swirling arcs + icon
		if _fx_glow_tex != null:
			var g_pulse: float = 0.82 + 0.18 * sin(_anim_t * 3.8 + float(tile_idx))
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.56, 0.26, 1.35, 0.44 * g_pulse))
		canvas.draw_set_transform(c, 0.0, Vector2(1.0, th / tw * 1.22))
		var rad: float = tw * 0.32 + sin(_anim_t * 4.4) * 3.5 * rs
		var warp_r: float = rad * (1.18 - fmod(_anim_t * 0.65 + float(tile_idx) * 0.2, 0.65))
		canvas.draw_circle(Vector2.ZERO, rad * 0.42, Color(0.04, 0.01, 0.10, 0.65))
		canvas.draw_arc(Vector2.ZERO, warp_r, 0.0, TAU, 28, Color(0.66, 0.32, 1.55, 0.46), 1.8, true)
		canvas.draw_arc(Vector2.ZERO, rad, _anim_t * 1.4, _anim_t * 1.4 + PI * 1.45, 28, Color(1.15, 0.62, 1.92, 0.82), 3.4, true)
		canvas.draw_arc(Vector2.ZERO, rad * 0.70, -_anim_t * 2.3, -_anim_t * 2.3 + PI * 1.35, 24, Color(1.68, 1.24, 2.0, 0.88), 2.4, true)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var gw_tex: Texture2D = ArtRegistry.get_icon_texture("tile_gravity_well")
		if gw_tex != null:
			var gsz: float = clampf(26.0 * rs, 18.0, 28.0)
			canvas.draw_texture_rect(gw_tex, Rect2(c - Vector2(gsz * 0.5, gsz * 0.55), Vector2(gsz, gsz)), false, Color(1.0, 1.0, 1.0, 0.86))
	if kind == "oxygen":
		# Soft cyan pressurized mist swirl + gently rising translucent bubbles with specular highlights + tile_oxygen icon
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.26, 0.84, 1.15, 0.34))
		canvas.draw_set_transform(c, 0.0, Vector2(1.0, th / tw * 1.15))
		canvas.draw_arc(Vector2.ZERO, tw * 0.28, _anim_t * 2.1, _anim_t * 2.1 + PI * 1.3, 24, Color(0.45, 1.32, 1.65, 0.52), 2.0, true)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for b_i: int in range(7):
			var b_phase: float = fmod(_anim_t * 0.62 + float(b_i) * 0.19 + float(tile_idx) * 0.11, 1.0)
			var by: float = base_y - b_phase * 58.0 * rs
			var bx: float = c.x - tw * 0.34 + float(b_i) * (tw * 0.68 / 6.0) + sin(_anim_t * 2.8 + float(b_i) * 1.5) * 4.5 * rs
			var br: float = (4.2 + sin(float(b_i) * 2.1) * 1.6) * rs
			var ba: float = sin(b_phase * PI) * 0.72
			canvas.draw_circle(Vector2(bx, by), br, Color(0.42, 1.18, 1.55, ba * 0.34))
			canvas.draw_arc(Vector2(bx, by), br, 0.0, TAU, 12, Color(0.75, 1.48, 1.85, ba * 0.88), 1.2, true)
			canvas.draw_circle(Vector2(bx - br * 0.32, by - br * 0.32), br * 0.25, Color(1.9, 2.0, 2.0, ba * 0.9))
		var ox_tex: Texture2D = ArtRegistry.get_icon_texture("tile_oxygen")
		if ox_tex != null:
			var osz: float = clampf(24.0 * rs, 18.0, 26.0)
			canvas.draw_texture_rect(ox_tex, Rect2(c - Vector2(osz * 0.5, osz * 0.55), Vector2(osz, osz)), false, Color(1.0, 1.0, 1.0, 0.86))
	if kind == "accel_rail":
		var la: Vector2 = q[3].lerp(q[0], 0.30)
		var lb: Vector2 = q[2].lerp(q[1], 0.30)
		var ua: Vector2 = q[3].lerp(q[0], 0.70)
		var ub: Vector2 = q[2].lerp(q[1], 0.70)
		canvas.draw_line(la.lerp(lb, 0.06), la.lerp(lb, 0.94), Color(0.48, 1.22, 1.65, 0.55), 2.5)
		canvas.draw_line(ua.lerp(ub, 0.06), ua.lerp(ub, 0.94), Color(0.48, 1.22, 1.65, 0.55), 2.5)
		var shift_t: float = fmod(_anim_t * 0.6, 0.25)
		for a_i: int in range(4):
			var at: float = 0.12 + float(a_i) * 0.22 + shift_t
			if at > 0.92:
				continue
			var mid_l: Vector2 = q[3].lerp(q[0], 0.5)
			var mid_r: Vector2 = q[2].lerp(q[1], 0.5)
			var ap: Vector2 = mid_l.lerp(mid_r, at)
			canvas.draw_polyline(PackedVector2Array([
				ap + Vector2(-6.0, -th * 0.18), ap + Vector2(6.0, 0.0), ap + Vector2(-6.0, th * 0.18),
			]), Color(0.82, 1.48, 1.85, 0.90), 2.6, true)
	if kind == "emp_field":
		var ep_pulse: float = 0.68 + 0.32 * sin(_anim_t * 7.2 + float(tile_idx))
		var e_out: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.46, 0.32, 1.25, 0.32 * ep_pulse))
		canvas.draw_colored_polygon(q, Color(0.32, 0.20, 0.72, 0.18 * ep_pulse))
		canvas.draw_polyline(e_out, Color(0.45, 0.96, 1.55, 0.90 * ep_pulse), 2.4, true)
		# Internal electromagnetic mesh grid lines
		for gi_e: int in range(1, 3):
			var gu: float = float(gi_e) / 3.0
			canvas.draw_line(q[0].lerp(q[1], gu), q[3].lerp(q[2], gu), Color(0.55, 0.78, 1.45, 0.36 * ep_pulse), 1.1)
			canvas.draw_line(q[0].lerp(q[3], gu), q[1].lerp(q[2], gu), Color(0.75, 0.52, 1.55, 0.36 * ep_pulse), 1.1)
		# Dual jumping jagged electric arcs
		for arc_i: int in range(2):
			var v_off: float = 0.32 if arc_i == 0 else 0.68
			var lx0: Vector2 = q[3].lerp(q[0], v_off).lerp(c, 0.12)
			var lx1: Vector2 = q[2].lerp(q[1], v_off).lerp(c, 0.12)
			var zig: PackedVector2Array = PackedVector2Array()
			for zi: int in range(7):
				var u: float = float(zi) / 6.0
				var zp: Vector2 = lx0.lerp(lx1, u)
				if zi > 0 and zi < 6:
					var jag: float = sin(_anim_t * 21.0 + float(zi) * 2.9 + float(arc_i) * 3.7 + float(tile_idx))
					zp.y += jag * th * 0.24
				zig.append(zp)
			canvas.draw_polyline(zig, Color(0.50, 1.38, 1.95, 0.90 * ep_pulse), 2.2, true)
			canvas.draw_polyline(zig, Color(1.65, 1.15, 2.0, 0.80 * ep_pulse), 1.0, true)
	if kind == "radiation_field":
		var rf_pulse: float = 0.68 + 0.32 * sin(_anim_t * 6.4 + float(tile_idx))
		var rf_out: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.65, 1.15, 0.28, 0.30 * rf_pulse))
		canvas.draw_colored_polygon(q, Color(0.46, 0.72, 0.16, 0.20 * rf_pulse))
		canvas.draw_polyline(rf_out, Color(0.72, 0.92, 0.30, 0.92 * rf_pulse), 2.4, true)
	if kind == "debris_field":
		var df_pulse: float = 0.72 + 0.28 * sin(_anim_t * 5.6 + float(tile_idx))
		var df_out: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.86, 0.66, 0.34, 0.26 * df_pulse))
		canvas.draw_colored_polygon(q, Color(0.42, 0.34, 0.22, 0.24 * df_pulse))
		canvas.draw_polyline(df_out, Color(0.88, 0.68, 0.38, 0.92 * df_pulse), 2.3, true)
		# Jagged floating rock/metal shards
		var shard1: PackedVector2Array = PackedVector2Array([
			c + Vector2(-tw * 0.22, -th * 0.10), c + Vector2(-tw * 0.06, -th * 0.24),
			c + Vector2(tw * 0.04, -th * 0.06), c + Vector2(-tw * 0.12, th * 0.06),
		])
		var shard2: PackedVector2Array = PackedVector2Array([
			c + Vector2(tw * 0.06, th * 0.02), c + Vector2(tw * 0.22, -th * 0.14),
			c + Vector2(tw * 0.26, th * 0.10), c + Vector2(tw * 0.10, th * 0.18),
		])
		canvas.draw_colored_polygon(shard1, Color(0.72, 0.64, 0.54, 0.85))
		canvas.draw_colored_polygon(shard2, Color(0.56, 0.66, 0.76, 0.82))
	if kind == "thermal_fissure":
		var tf_pulse: float = 0.72 + 0.28 * sin(_anim_t * 6.2 + float(tile_idx))
		var tf_out: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(1.0, 0.38, 0.14, 0.34 * tf_pulse))
		canvas.draw_colored_polygon(q, Color(0.45, 0.12, 0.05, 0.28 * tf_pulse))
		canvas.draw_polyline(tf_out, Color(1.0, 0.44, 0.22, 0.94 * tf_pulse), 2.4, true)
		var crack: PackedVector2Array = PackedVector2Array([
			c + Vector2(-tw * 0.28, -th * 0.12),
			c + Vector2(-tw * 0.08, th * 0.06),
			c + Vector2(tw * 0.06, -th * 0.08),
			c + Vector2(tw * 0.26, th * 0.14),
		])
		canvas.draw_polyline(crack, Color(1.0, 0.76, 0.34, 0.96 * tf_pulse), 2.6, true)
	if kind == "charged_field":
		var cf_pulse: float = 0.70 + 0.30 * sin(_anim_t * 7.8 + float(tile_idx))
		var cf_out: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.36, 0.74, 1.0, 0.34 * cf_pulse))
		canvas.draw_colored_polygon(q, Color(0.10, 0.24, 0.44, 0.28 * cf_pulse))
		canvas.draw_polyline(cf_out, Color(0.52, 0.86, 1.0, 0.95 * cf_pulse), 2.4, true)
		var bolt: PackedVector2Array = PackedVector2Array([
			c + Vector2(-tw * 0.26, -th * 0.14),
			c + Vector2(-tw * 0.04, th * 0.04),
			c + Vector2(tw * 0.04, -th * 0.10),
			c + Vector2(tw * 0.26, th * 0.12),
		])
		canvas.draw_polyline(bolt, Color(0.84, 0.96, 1.0, 0.96 * cf_pulse), 2.4, true)
	if kind == "blight_mat":
		var bm_pulse: float = 0.70 + 0.30 * sin(_anim_t * 5.2 + float(tile_idx))
		var bm_out: PackedVector2Array = PackedVector2Array([q[0], q[1], q[2], q[3], q[0]])
		if _fx_glow_tex != null:
			canvas.draw_texture_rect(_fx_glow_tex, glow_rect, false, Color(0.78, 0.34, 0.56, 0.34 * bm_pulse))
		canvas.draw_colored_polygon(q, Color(0.38, 0.14, 0.28, 0.28 * bm_pulse))
		canvas.draw_polyline(bm_out, Color(0.86, 0.44, 0.66, 0.94 * bm_pulse), 2.4, true)
		canvas.draw_circle(c + Vector2(-tw * 0.16, -th * 0.06), maxf(3.0, th * 0.14), Color(0.42, 0.92, 0.78, 0.68 * bm_pulse))
		canvas.draw_circle(c + Vector2(tw * 0.14, th * 0.08), maxf(2.5, th * 0.11), Color(0.92, 0.50, 0.74, 0.74 * bm_pulse))

	# Compact rounded terrain badge fixed to BOTTOM-LEFT corner (never overlaps top-right 危 XXX or center unit feet!)
	if font != null:
		var lbl: String = UiTheme.tile_badge_text(te)
		var pill_icon: Texture2D = ArtRegistry.get_status_icon(kind)
		var icon_sz: float = 12.0 if pill_icon != null else 0.0
		var txt_w: float = font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var pill_w: float = clampf(txt_w + icon_sz + 14.0, 56.0, minf(108.0, tw * 0.78))
		var pill_x: float = clampf(q[3].x + 4.0, q[3].x + 2.0, q[2].x - pill_w - 3.0)
		var pill_r: Rect2 = Rect2(pill_x, q[3].y - 17.5, pill_w, 15.5)
		var pill_sb: StyleBoxFlat = UiTheme.make_box(Color(0.025, 0.08, 0.09, 0.90), Color(col.r, col.g, col.b, 0.92), 1, 4, 0, 0)
		canvas.draw_style_box(pill_sb, pill_r)
		if pill_icon != null:
			canvas.draw_texture_rect(pill_icon, Rect2(pill_r.position.x + 3.0, pill_r.position.y + 1.8, icon_sz, icon_sz), false)
		canvas.draw_string(font, Vector2(pill_r.position.x + 3.0 + icon_sz, pill_r.position.y + 11.2), lbl, HORIZONTAL_ALIGNMENT_CENTER, pill_r.size.x - 6.0 - icon_sz, 8, col.lerp(Color.WHITE, 0.30))


func _exit_tree() -> void:
	if _grid_overlay_tween != null and _grid_overlay_tween.is_valid():
		_grid_overlay_tween.kill()
	if _intro_bg_tween != null and _intro_bg_tween.is_valid():
		_intro_bg_tween.kill()
