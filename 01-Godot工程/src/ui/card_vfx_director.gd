class_name CardVfxDirector
extends Control
## 192-Card Data-Driven Unique VFX Choreography Engine.
## Consumes "card_vfx" visual events emitted by BattleEngine and renders bespoke
## multi-layered choreographies for all 26 vfx_profile style families PLUS deterministic
## per-card variations (vfx_id hash -> projectile count, curvature, rune vertices, spin,
## palette tint) and full theatrical spectacles for all 9 Mythic 11-14 EP Overcap Ultimates.

signal mythic_callout_started

const SUPPORTED_STYLES: Array[String] = [
	"acid_enzyme_dissolve",
	"adaptive_prism_slash",
	"arc_chain_overclock",
	"autonomous_deploy_drop",
	"bioluminescent_hive_bloom",
	"celestial_astrolabe_shift",
	"cryo_crystal_shatter",
	"cryo_frost_spear",
	"entropy_capacitor_charge",
	"event_horizon_implosion",
	"gamma_halflife_pulse",
	"graviton_aegis_dome",
	"hex_aegis_projection",
	"hyperbaric_vacuum_tear",
	"magnetic_vortex_gather",
	"mythic_timestop_burst",
	"negentropy_pulse_wave",
	"orbital_mass_crush",
	"parasitic_siphon_tendril",
	"phase_swap_afterimage",
	"plasma_ember_flare",
	"pneumatic_jet_surge",
	"radial_shockwave_scatter",
	"rail_pierce_streak",
	"thermobaric_detonation",
	"thermobaric_shock_fracture",
]

const SFX_V2_DIR: String = "res://assets/audio/sfx_v2/"
const SFX_V3_DIR: String = "res://assets/audio/sfx_v3/"

const SFX_V3_PROSTHETIC_MAP: Dictionary = {
	"kinetic": "prosthetic_kinetic_slam",
	"thermal": "prosthetic_plasma_torch",
	"gravity": "prosthetic_gravity_crush",
	"electromagnetic": "prosthetic_em_arc",
	"pressure": "prosthetic_pressure_cannon",
	"radiation": "prosthetic_rad_spike",
	"biochemical": "prosthetic_bio_blade",
}

var _effects: Array[Dictionary] = []
var _mythic_banner: Dictionary = {}
var _last_played: Dictionary = {}
var _played_count: int = 0
var _anim_t: float = 0.0
var _last_usec: int = 0
var _v2_sfx_player: AudioStreamPlayer = null
var _v2_sfx_cache: Dictionary[String, AudioStream] = {}
var _invalid_polygon_count: int = 0
var flipbook_player: FlipbookVfxPlayer = null


static func safe_draw_polygon(canvas: CanvasItem, pts: PackedVector2Array, colors: PackedColorArray) -> bool:
	return CommercialUiTheme.safe_draw_polygon_colors(canvas, pts, colors)


static func is_valid_triangulable_polygon(pts: PackedVector2Array) -> bool:
	if pts.size() < 3:
		return false
	var clean: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in pts:
		if not is_finite(pt.x) or not is_finite(pt.y):
			return false
		if clean.is_empty() or clean[clean.size() - 1].distance_squared_to(pt) >= 0.25:
			clean.append(pt)
	while clean.size() >= 2 and clean[0].distance_squared_to(clean[clean.size() - 1]) < 0.25:
		clean.remove_at(clean.size() - 1)
	if clean.size() < 3:
		return false
	var area2: float = 0.0
	for i: int in range(clean.size()):
		var a: Vector2 = clean[i]
		var b: Vector2 = clean[(i + 1) % clean.size()]
		area2 += a.x * b.y - b.x * a.y
	if absf(area2) < 2.0:
		return false
	return not Geometry2D.triangulate_polygon(clean).is_empty()


func _safe_poly(pts: PackedVector2Array, color: Color) -> void:
	if not safe_draw_polygon(self, pts, PackedColorArray([color])):
		# Degenerate/microscopic fades (< 1px) are skipped cleanly; only count if large & non-triangulable
		if pts.size() >= 3:
			var bb: Rect2 = Rect2(pts[0], Vector2.ZERO)
			for p: Vector2 in pts:
				bb = bb.expand(p)
			if bb.size.x >= 4.0 and bb.size.y >= 4.0:
				_invalid_polygon_count += 1


func get_invalid_polygon_count() -> int:
	return _invalid_polygon_count


func reset_invalid_polygon_count() -> void:
	_invalid_polygon_count = 0


func is_mythic_banner_active() -> bool:
	return not _mythic_banner.is_empty()


## Computes the sleek centered chamfered Overcap callout rect strictly inside the clear sky
## corridor BETWEEN Left Player HUD (x <= 382 at 720p / 570 at 1080p) and Right Enemy HUD.
func get_mythic_banner_rect() -> Rect2:
	var w: float = size.x if size.x > 100.0 else 1280.0
	var h: float = size.y if size.y > 100.0 else 720.0
	var side_guard: float = maxf(392.0, w * 0.308)
	var corridor_w: float = maxf(260.0, w - side_guard * 2.0)
	var banner_w: float = minf(680.0, corridor_w - 16.0)
	var banner_x: float = (w - banner_w) * 0.5
	var banner_h: float = clampf(h * 0.070, 50.0, 76.0)
	var banner_y: float = clampf(h * 0.137, 94.0, 148.0)
	return Rect2(banner_x, banner_y, banner_w, banner_h)


func _init() -> void:
	name = "CardVfxDirector"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = BattleScreen.Z_VFX_FLIPBOOK
	flipbook_player = FlipbookVfxPlayer.new()
	add_child(flipbook_player)


func _ready() -> void:
	_last_usec = Time.get_ticks_usec()


static func get_supported_styles() -> Array[String]:
	return SUPPORTED_STYLES.duplicate()


func get_active_effect_count() -> int:
	return _effects.size() + (1 if not _mythic_banner.is_empty() else 0) + (flipbook_player.get_active_count() if flipbook_player != null else 0)


func get_last_played_info() -> Dictionary:
	return _last_played.duplicate(true)


func clear_transient() -> void:
	_effects.clear()
	_mythic_banner.clear()
	if flipbook_player != null:
		flipbook_player.clear_all()
	queue_redraw()


## Main entry point for BattleEngine's "card_vfx" visual event.
func play_card_vfx(
	ev: Dictionary,
	caster_global: Vector2,
	target_global: Vector2,
	all_enemy_globals: Array[Vector2] = [],
	juice: ArenaJuice = null,
	sfx: SfxSynth = null,
	card_name: String = ""
) -> Dictionary:
	var prof: Dictionary = ev.get("vfx_profile", {}) as Dictionary
	var card_id: String = str(ev.get("card_id", ""))
	var elem: String = str(ev.get("element", "universal"))
	var vfx_id: String = str(prof.get("vfx_id", "vfx_" + card_id))
	var style: String = str(prof.get("style", "negentropy_pulse_wave"))
	var traj: String = str(prof.get("trajectory", "direct_energy_bolt"))
	var impact: String = str(prof.get("impact_pattern", "clean_vector_flash"))
	var motif: String = str(prof.get("particle_motif", "precision_sparks"))
	var intensity: float = clampf(float(prof.get("intensity", 0.65)), 0.35, 2.2)
	var hitstop_ms: int = int(roundf(float(prof.get("hitstop_ms", 30))))
	var shake: float = clampf(float(prof.get("shake", 0.25)), 0.0, 1.8)
	var pal_raw: Array = prof.get("palette", []) as Array
	var col_a: Color = _parse_hex(str(pal_raw[0]), UiTheme.element_color(elem)) if pal_raw.size() >= 1 else UiTheme.element_color(elem)
	var col_b: Color = _parse_hex(str(pal_raw[1]), Color("#FFF8EB")) if pal_raw.size() >= 2 else col_a.lightened(0.45)

	# Deterministic per-card seed so every one of the 192 cards has unique geometry/count/arc
	var h: int = absi(vfx_id.hash())
	var seed_count: int = 3 + (h % 5)
	var seed_sides: int = 4 + ((h >> 3) % 5)
	var seed_arc: float = (float((h >> 6) % 9) - 4.0) * 14.0
	var seed_spin: float = (1.0 if ((h >> 10) % 2 == 0) else -1.0) * (1.8 + float((h >> 11) % 6) * 0.45)

	var a_local: Vector2 = caster_global - global_position
	var b_local: Vector2 = target_global - global_position
	var extra_locals: Array[Vector2] = []
	for eg: Vector2 in all_enemy_globals:
		extra_locals.append(eg - global_position)
	if extra_locals.is_empty():
		extra_locals.append(b_local)

	var is_mythic: bool = (style == "mythic_timestop_burst" or card_id.begins_with("ult_"))
	var anim_spd: float = clampf(GameSettingsV3.battle_anim_speed, 0.5, 3.0)
	var dur: float = (0.95 if is_mythic else clampf(0.42 + intensity * 0.16, 0.40, 0.72)) / anim_spd

	# v3.0 Multi-Frame 2x2 Painted Flipbook + Shader + CPUParticles2D Primary Layer!
	var fb_key: String = FlipbookVfxPlayer.resolve_flipbook_key(style, elem, card_id, false)
	var fb_info: Dictionary = {}
	if flipbook_player != null:
		var use_shock: bool = is_mythic or intensity >= 0.85 or style in ["radial_shockwave_scatter", "orbital_mass_crush", "thermobaric_detonation", "thermobaric_shock_fracture", "event_horizon_implosion"]
		var scale_m: float = 1.45 if is_mythic else clampf(0.82 + intensity * 0.34, 0.85, 1.45)
		fb_info = flipbook_player.play_flipbook(fb_key, caster_global, target_global, col_a, scale_m, use_shock, 24.0 if is_mythic else 22.0)

	var fx: Dictionary = {
		"vfx_id": vfx_id,
		"card_id": card_id,
		"style": style,
		"trajectory": traj,
		"impact": impact,
		"motif": motif,
		"element": elem,
		"col_a": col_a,
		"col_b": col_b,
		"intensity": intensity,
		"a": a_local,
		"b": b_local,
		"targets": extra_locals,
		"seed_count": seed_count,
		"seed_sides": seed_sides,
		"seed_arc": seed_arc,
		"seed_spin": seed_spin,
		"hash": h,
		"is_mythic": is_mythic,
		"flipbook_key": fb_key,
		"t": 0.0,
		"dur": dur,
	}
	_effects.append(fx)
	if _effects.size() > 36:
		_effects.pop_front()

	if is_mythic:
		var title_txt: String = card_name if card_name != "" else card_id
		_mythic_banner = {
			"title": title_txt,
			"callout": "「突破熵限 · OVERCAP ULTIMATE」",
			"col_a": col_a,
			"col_b": col_b,
			"element": elem,
			"t": 0.0,
			"dur": 1.05 / anim_spd,
		}
		mythic_callout_started.emit()

	# Camera trauma (scaled by GameSettingsV3.screen_shake_scale) + hit-stop (guarded by GameSettingsV3.hitstop_enabled) + cue SFX
	if juice != null:
		var shake_scale: float = clampf(GameSettingsV3.screen_shake_scale, 0.0, 1.5)
		var trauma_add: float = clampf(shake * (0.48 if is_mythic else 0.36) * shake_scale, 0.0, 0.92)
		if trauma_add > 0.01:
			juice.add_trauma(trauma_add)
		if shake_scale > 0.1:
			if is_mythic:
				juice.punch_zoom(0.048 * minf(1.2, shake_scale), 0.34)
			elif intensity >= 0.85:
				juice.punch_zoom(0.024 * minf(1.2, shake_scale), 0.18)
		if GameSettingsV3.hitstop_enabled and hitstop_ms >= 15:
			var hs_sec: float = clampf(float(hitstop_ms) / 1000.0, 0.015, 0.070)
			juice.hit_stop(hs_sec, 0.08 if is_mythic else 0.14)

	var sfx_v2_id: String = _resolve_sfx_v2_id(style, is_mythic)
	if sfx_v2_id != "":
		_play_sfx_v2_stinger(sfx_v2_id, -4.5 if is_mythic else -6.5)
	if sfx != null:
		_trigger_sfx(sfx, style, elem, is_mythic)

	_played_count += 1
	_last_played = {
		"vfx_id": vfx_id,
		"card_id": card_id,
		"style": style,
		"flipbook_key": fb_key,
		"flipbook_info": fb_info,
		"is_mythic": is_mythic,
		"sfx_v2_id": sfx_v2_id,
		"active_layers": _effects.size(),
		"played_count": _played_count,
	}
	queue_redraw()
	return _last_played.duplicate(true)


## Dedicated v3.0 Right-Arm Prosthetic Elemental Cannon Flipbook + Supersonic Shockwave Spectacle.
func play_prosthetic_strike_vfx(
	ev: Dictionary,
	caster_global: Vector2,
	target_global: Vector2,
	juice: ArenaJuice = null,
	sfx: SfxSynth = null
) -> Dictionary:
	var elem: String = str(ev.get("element", "kinetic"))
	var is_overdrive: bool = bool(ev.get("overdrive", false))
	var el_col: Color = UiTheme.element_color(elem)
	var fb_info: Dictionary = {}
	if flipbook_player != null:
		# Primary prosthetic cannon blast + secondary elemental burst
		fb_info = flipbook_player.play_flipbook(
			"prosthetic",
			caster_global,
			target_global,
			Color("#FDE047") if is_overdrive else el_col,
			1.32 if is_overdrive else 1.08,
			true,
			26.0 if is_overdrive else 22.0
		)
		var sec_key: String = FlipbookVfxPlayer.resolve_flipbook_key("", elem, "", false)
		if sec_key != "prosthetic":
			flipbook_player.play_flipbook(sec_key, caster_global, target_global, el_col, 0.92 if is_overdrive else 0.78, false, 24.0)

	if juice != null:
		var shake_scale: float = clampf(GameSettingsV3.screen_shake_scale, 0.0, 1.5)
		if shake_scale > 0.02:
			juice.add_trauma(clampf((0.52 if is_overdrive else 0.34) * shake_scale, 0.0, 0.85))
			juice.punch_zoom((0.036 if is_overdrive else 0.020) * minf(1.2, shake_scale), 0.22)
		if GameSettingsV3.hitstop_enabled:
			juice.hit_stop(0.044 if is_overdrive else 0.028, 0.10)

	if sfx != null:
		if is_overdrive:
			sfx.play("heavy_hit", -4.5)
		if elem in ["kinetic", "thermal", "gravity"]:
			sfx.play("hit_" + elem, -5.5)
		else:
			sfx.play("hit_kinetic", -5.5)

	_played_count += 1
	_last_played = {
		"vfx_id": "vfx_prosthetic_" + elem,
		"card_id": str(ev.get("strike_id", "prosthetic_" + elem)),
		"style": "prosthetic_mecha_cannon",
		"flipbook_key": "prosthetic",
		"flipbook_info": fb_info,
		"is_mythic": false,
		"overdrive": is_overdrive,
		"played_count": _played_count,
	}
	queue_redraw()
	return _last_played.duplicate(true)


static func _resolve_sfx_v2_id(style: String, is_mythic: bool) -> String:
	if is_mythic or style == "mythic_timestop_burst":
		return "overcap_ultimate_awaken"
	match style:
		"thermobaric_shock_fracture", "thermobaric_detonation", "cryo_crystal_shatter":
			return "thermal_shock_shatter"
		"event_horizon_implosion", "orbital_mass_crush":
			return "singularity_implode"
		"magnetic_vortex_gather", "radial_shockwave_scatter", "rail_pierce_streak":
			return "kinetic_gather_vortex"
		_:
			return ""


func _play_sfx_v2_stinger(sfx_id: String, vol_db: float = -6.0) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var path: String = SFX_V2_DIR + sfx_id + ".ogg"
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = _v2_sfx_cache.get(sfx_id, null) as AudioStream
	if stream == null:
		stream = ResourceLoader.load(path) as AudioStream
		if stream != null:
			_v2_sfx_cache[sfx_id] = stream
	if stream == null:
		return
	if _v2_sfx_player == null:
		_v2_sfx_player = AudioStreamPlayer.new()
		_v2_sfx_player.bus = &"SFX"
		add_child(_v2_sfx_player)
	_v2_sfx_player.stream = stream
	_v2_sfx_player.volume_db = vol_db
	_v2_sfx_player.play()


static func resolve_prosthetic_sfx_v3_id(element_id: String) -> String:
	return str(SFX_V3_PROSTHETIC_MAP.get(element_id, "prosthetic_kinetic_slam"))


func play_sfx_v3(sfx_id: String, vol_db: float = -4.5) -> bool:
	if sfx_id == "":
		return false
	var path: String = SFX_V3_DIR + sfx_id + ".wav"
	var stream: AudioStream = _v2_sfx_cache.get("v3:" + sfx_id, null) as AudioStream
	if stream == null:
		if ResourceLoader.exists(path):
			stream = ResourceLoader.load(path) as AudioStream
		elif FileAccess.file_exists(path):
			stream = AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(path))
		if stream != null:
			_v2_sfx_cache["v3:" + sfx_id] = stream
	if stream == null:
		return false
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return true
	if _v2_sfx_player == null:
		_v2_sfx_player = AudioStreamPlayer.new()
		_v2_sfx_player.bus = &"SFX"
		add_child(_v2_sfx_player)
	_v2_sfx_player.stream = stream
	_v2_sfx_player.volume_db = vol_db
	_v2_sfx_player.play()
	return true


func play_prosthetic_strike_sfx(element_id: String, vol_db: float = -4.0) -> bool:
	return play_sfx_v3(resolve_prosthetic_sfx_v3_id(element_id), vol_db)


func _trigger_sfx(sfx: SfxSynth, style: String, elem: String, is_mythic: bool) -> void:
	if is_mythic:
		sfx.play("overdrive", -5.0)
		sfx.play("explosion", -5.5)
		return
	match style:
		"rail_pierce_streak", "radial_shockwave_scatter", "phase_swap_afterimage":
			sfx.play("hit_kinetic", -7.5)
		"magnetic_vortex_gather", "event_horizon_implosion", "orbital_mass_crush", "graviton_aegis_dome":
			sfx.play("hit_gravity", -7.5)
		"plasma_ember_flare", "thermobaric_detonation", "thermobaric_shock_fracture", "cryo_crystal_shatter", "cryo_frost_spear":
			sfx.play("hit_thermal", -7.5)
		"hex_aegis_projection":
			sfx.play("shield_gain", -8.0)
		"entropy_capacitor_charge":
			sfx.play("shift", -8.0)
		"celestial_astrolabe_shift":
			sfx.play("weather_change", -7.5)
		_:
			if elem in ["kinetic", "thermal", "gravity"]:
				sfx.play("hit_" + elem, -8.0)
			else:
				sfx.play("card_play", -8.5)


static func _parse_hex(hex_str: String, fallback: Color) -> Color:
	if hex_str.begins_with("#") and (hex_str.length() == 7 or hex_str.length() == 9):
		return Color.html(hex_str)
	return fallback


func _process(_delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var now: int = Time.get_ticks_usec()
	var dt: float = clampf(float(now - _last_usec) / 1000000.0, 0.0, 0.05) if _last_usec > 0 else 0.016
	_last_usec = now
	_anim_t += dt

	var dirty: bool = false
	for i: int in range(_effects.size() - 1, -1, -1):
		var fx: Dictionary = _effects[i]
		var nt: float = float(fx["t"]) + dt
		if nt >= float(fx["dur"]):
			_effects.remove_at(i)
		else:
			fx["t"] = nt
		dirty = true

	if not _mythic_banner.is_empty():
		var mt: float = float(_mythic_banner["t"]) + dt
		if mt >= float(_mythic_banner["dur"]):
			_mythic_banner.clear()
		else:
			_mythic_banner["t"] = mt
		dirty = true

	if dirty:
		queue_redraw()


func _draw() -> void:
	if not _mythic_banner.is_empty():
		_draw_mythic_overlay(_mythic_banner)
	for fx: Dictionary in _effects:
		_draw_effect(fx)


func _draw_mythic_overlay(mb: Dictionary) -> void:
	var w: float = size.x
	var h: float = size.y
	var u: float = clampf(float(mb["t"]) / maxf(0.1, float(mb["dur"])), 0.0, 1.0)
	var dim_env: float = sin(minf(1.0, u / 0.42) * PI) if u < 0.42 else maxf(0.0, 1.0 - (u - 0.42) / 0.58) * 0.45
	var col_a: Color = mb["col_a"] as Color
	var col_b: Color = mb["col_b"] as Color

	# Theatrical 0.4s dark obsidian-violet dim + cosmic rim
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.015, 0.07, 0.66 * dim_env))
	var c: Vector2 = size * 0.5
	var r_ast: float = minf(w, h) * (0.28 + 0.14 * u)
	draw_arc(c, r_ast, u * 4.0, u * 4.0 + TAU * 0.78, 56, Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, 0.75 * dim_env), 3.0, true)
	draw_arc(c, r_ast * 0.76, -u * 5.2, -u * 5.2 + TAU * 0.66, 48, Color(col_a.r * 1.4, col_a.g * 1.4, col_a.b * 1.4, 0.80 * dim_env), 2.4, true)

	# Sleek centered chamfered golden-violet callout plaque (strictly between Left Player HUD & Right Enemy HUD)
	var rib_a: float = smoothstep(0.0, 0.14, u) * (1.0 - smoothstep(0.72, 1.0, u))
	if rib_a > 0.02:
		var br: Rect2 = get_mythic_banner_rect()
		var ch: float = 12.0
		var x0: float = br.position.x
		var y0: float = br.position.y
		var x1: float = br.end.x
		var y1: float = br.end.y
		var band: PackedVector2Array = PackedVector2Array([
			Vector2(x0 + ch, y0),
			Vector2(x1 - ch, y0),
			Vector2(x1, y0 + ch),
			Vector2(x1, y1 - ch),
			Vector2(x1 - ch, y1),
			Vector2(x0 + ch, y1),
			Vector2(x0, y1 - ch),
			Vector2(x0, y0 + ch),
		])
		_safe_poly(band, Color(0.06, 0.02, 0.14, 0.90 * rib_a))
		var rim_closed: PackedVector2Array = band.duplicate()
		rim_closed.append(band[0])
		draw_polyline(rim_closed, Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, 0.92 * rib_a), 2.2, true)
		draw_line(Vector2(x0 + ch, y0), Vector2(x1 - ch, y0), Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, rib_a), 2.8, true)
		draw_line(Vector2(x0 + ch, y1), Vector2(x1 - ch, y1), Color(col_b.r, col_b.g, col_b.b, rib_a), 2.0, true)
		var font: Font = UiTheme.get_ui_font_bold()
		if font != null:
			var callout_fs: int = clampi(int(roundf(br.size.y * 0.21)), 10, 14)
			var title_fs: int = clampi(int(roundf(br.size.y * 0.42)), 19, 26)
			draw_string(font, Vector2(x0, y0 + br.size.y * 0.34), str(mb["callout"]), HORIZONTAL_ALIGNMENT_CENTER, br.size.x, callout_fs, Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, rib_a))
			draw_string(font, Vector2(x0, y0 + br.size.y * 0.80), str(mb["title"]), HORIZONTAL_ALIGNMENT_CENTER, br.size.x, title_fs, Color(1.0, 0.97, 0.90, rib_a))


func _draw_effect(fx: Dictionary) -> void:
	var u: float = clampf(float(fx["t"]) / maxf(0.05, float(fx["dur"])), 0.0, 1.0)
	var alpha: float = (1.0 - u * u)
	var style: String = str(fx["style"])
	var col_a: Color = fx["col_a"] as Color
	var col_b: Color = fx["col_b"] as Color
	var a: Vector2 = fx["a"] as Vector2
	var b: Vector2 = fx["b"] as Vector2
	var targets: Array = fx["targets"] as Array
	var cnt: int = int(fx["seed_count"])
	var sides: int = int(fx["seed_sides"])
	var arc_h: float = float(fx["seed_arc"])
	var spin: float = float(fx["seed_spin"])
	var inten: float = float(fx["intensity"])

	match style:
		"rail_pierce_streak":
			_draw_rail_pierce(a, b, col_a, col_b, u, alpha, cnt, inten)
		"magnetic_vortex_gather":
			_draw_vortex_pull(b, targets, col_a, col_b, u, alpha, cnt, spin, false)
		"radial_shockwave_scatter":
			_draw_radial_scatter(b, col_a, col_b, u, alpha, cnt, inten)
		"phase_swap_afterimage":
			_draw_phase_swap(a, b, col_a, col_b, u, alpha, arc_h)
		"plasma_ember_flare":
			_draw_plasma_ember(a, b, col_a, col_b, u, alpha, cnt, arc_h, inten)
		"thermobaric_detonation":
			_draw_cross_pillar(a, b, col_a, col_b, u, alpha, inten)
		"cryo_frost_spear":
			_draw_cryo_spear(a, b, col_a, col_b, u, alpha, cnt, inten)
		"cryo_crystal_shatter", "thermobaric_shock_fracture":
			_draw_thermal_shock(a, b, col_a, col_b, u, alpha, cnt, style == "thermobaric_shock_fracture", inten)
		"event_horizon_implosion":
			_draw_vortex_pull(b, targets, col_a, col_b, u, alpha, cnt + 2, spin, true)
		"orbital_mass_crush":
			_draw_orbital_crush(b, col_a, col_b, u, alpha, sides, inten)
		"graviton_aegis_dome":
			_draw_hex_dome(a, col_a, col_b, u, alpha, 6, spin, inten)
		"hex_aegis_projection":
			_draw_hex_dome(a, col_a, col_b, u, alpha, sides, spin * 0.6, inten)
		"arc_chain_overclock":
			_draw_lightning_chain(a, b, targets, col_a, col_b, u, alpha, cnt, int(fx["hash"]), inten)
		"pneumatic_jet_surge":
			_draw_pneumatic_sweep(a, b, col_a, col_b, u, alpha, cnt, inten)
		"hyperbaric_vacuum_tear":
			_draw_vacuum_implosion(a, b, col_a, col_b, u, alpha, cnt, inten)
		"gamma_halflife_pulse":
			_draw_gamma_fission(a, b, targets, col_a, col_b, u, alpha, cnt, inten)
		"acid_enzyme_dissolve":
			_draw_acid_melt(a, b, col_a, col_b, u, alpha, cnt, inten)
		"parasitic_siphon_tendril":
			_draw_siphon_tendril(a, b, col_a, col_b, u, alpha, cnt, arc_h)
		"bioluminescent_hive_bloom":
			_draw_spore_bloom(b, col_a, col_b, u, alpha, cnt + 3, spin)
		"adaptive_prism_slash":
			_draw_prism_slash(a, b, col_a, col_b, u, alpha, sides, spin, inten)
		"entropy_capacitor_charge":
			_draw_capacitor_charge(a, col_a, col_b, u, alpha, cnt + 2, spin)
		"celestial_astrolabe_shift":
			_draw_celestial_astrolabe(col_a, col_b, u, alpha, sides, spin)
		"autonomous_deploy_drop":
			_draw_deploy_pod(b, col_a, col_b, u, alpha, inten)
		"mythic_timestop_burst":
			_draw_mythic_finisher(a, b, targets, str(fx["element"]), col_a, col_b, u, alpha, cnt, spin)
		_:
			_draw_negentropy_pulse(a, b, col_a, col_b, u, alpha, sides, arc_h, inten)


func _draw_rail_pierce(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	var dir: Vector2 = (b - a).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var head: Vector2 = a.lerp(b + dir * 48.0, minf(1.0, u * 2.2))
	for i: int in range(cnt):
		var off: float = (float(i) - float(cnt - 1) * 0.5) * 9.5
		var w: float = (4.6 if i == cnt / 2 else 2.2) * (1.0 - u * 0.6) * inten
		draw_line(a + perp * off * 0.25, head + perp * off, Color(ca.r * 1.4, ca.g * 1.4, ca.b * 1.4, alpha * 0.85), w * 1.8, true)
		draw_line(a + perp * off * 0.25, head + perp * off, Color(cb.r, cb.g, cb.b, alpha), w * 0.7, true)
	# Supersonic Mach cones along beam
	for k: int in range(3):
		var p_m: Vector2 = a.lerp(b, 0.28 + float(k) * 0.28)
		var r_m: float = (18.0 + u * 34.0) * (1.0 - float(k) * 0.14)
		draw_polyline(PackedVector2Array([
			p_m - dir * r_m * 0.65 + perp * r_m,
			p_m + dir * r_m * 0.45,
			p_m - dir * r_m * 0.65 - perp * r_m,
		]), Color(cb.r, cb.g, cb.b, alpha * 0.78), 2.2, true)
	draw_arc(b, (28.0 + u * 78.0) * inten, 0.0, TAU, 32, Color(ca.r * 1.4, ca.g * 1.4, ca.b * 1.4, alpha * 0.8), 3.0 * alpha, true)


func _draw_vortex_pull(center: Vector2, targets: Array, ca: Color, cb: Color, u: float, alpha: float, cnt: int, spin: float, is_blackhole: bool) -> void:
	var r_max: float = 124.0 if is_blackhole else 96.0
	var shrink: float = maxf(0.14, 1.0 - u * 0.86)
	if is_blackhole:
		draw_circle(center, r_max * 0.42 * shrink, Color(0.03, 0.01, 0.08, 0.86 * alpha))
		draw_arc(center, r_max * 0.46 * shrink, 0.0, TAU, 32, Color(cb.r, cb.g, cb.b, alpha), 3.4, true)
	for i: int in range(cnt + 2):
		var a0: float = float(i) * TAU / float(cnt + 2) + u * spin * 3.2
		var pts: PackedVector2Array = PackedVector2Array()
		for s: int in range(10):
			var su: float = float(s) / 9.0
			var rr: float = lerpf(r_max * shrink, 8.0, su)
			var ang: float = a0 + su * 2.2 * signf(spin)
			pts.append(center + Vector2(cos(ang) * rr, sin(ang) * rr * 0.62))
		draw_polyline(pts, Color(ca.r * 1.35, ca.g * 1.35, ca.b * 1.35, alpha * 0.82), 2.4, true)
	for tv: Variant in targets:
		var tp: Vector2 = tv as Vector2
		if tp.distance_to(center) > 12.0:
			draw_line(tp.lerp(center, u * 0.7), center, Color(cb.r, cb.g, cb.b, alpha * 0.65), 2.2, true)


func _draw_radial_scatter(center: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	var ease_u: float = 1.0 - pow(1.0 - u, 2.5)
	for ri: int in range(3):
		var rad: float = (36.0 + float(ri) * 32.0 + ease_u * 135.0) * inten
		draw_arc(center, rad, 0.0, TAU, 40, Color(ca.r * 1.4, ca.g * 1.4, ca.b * 1.4, alpha * (0.9 - float(ri) * 0.22)), (4.5 - float(ri)) * alpha, true)
	for i: int in range(cnt * 2):
		var ang: float = float(i) * TAU / float(cnt * 2)
		var d: Vector2 = Vector2(cos(ang), sin(ang))
		var p0: Vector2 = center + d * (24.0 + ease_u * 68.0)
		var p1: Vector2 = center + d * (52.0 + ease_u * 140.0)
		draw_line(p0, p1, Color(cb.r, cb.g, cb.b, alpha * 0.9), 2.8 * alpha, true)


func _draw_phase_swap(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, arc_h: float) -> void:
	var mid1: Vector2 = (a + b) * 0.5 + Vector2(0.0, -56.0 + arc_h * 0.4)
	var mid2: Vector2 = (a + b) * 0.5 + Vector2(0.0, 42.0 - arc_h * 0.3)
	var p1: PackedVector2Array = _bezier_samples(a, mid1, b, 16)
	var p2: PackedVector2Array = _bezier_samples(b, mid2, a, 16)
	draw_polyline(p1, Color(ca.r * 1.45, ca.g * 1.45, ca.b * 1.45, alpha * 0.9), 4.2 * alpha, true)
	draw_polyline(p2, Color(cb.r * 1.35, cb.g * 1.35, cb.b * 1.35, alpha * 0.85), 3.4 * alpha, true)
	for gi: int in range(3):
		var gu: float = clampf(u - float(gi) * 0.14, 0.0, 1.0)
		var gpos: Vector2 = a.lerp(b, gu)
		draw_circle(gpos, 18.0 * (1.0 - float(gi) * 0.2), Color(ca.r, ca.g, ca.b, alpha * 0.35))
	_draw_star_flash(a, 34.0 * (1.0 - u * 0.4), cb, alpha)
	_draw_star_flash(b, 44.0 * (1.0 - u * 0.4), ca, alpha)


func _draw_plasma_ember(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, arc_h: float, inten: float) -> void:
	var ctrl: Vector2 = (a + b) * 0.5 + Vector2(0.0, -68.0 + arc_h * 0.5)
	var pts: PackedVector2Array = _bezier_samples(a, ctrl, b, 16)
	draw_polyline(pts, Color(ca.r * 1.5, ca.g * 1.2, ca.b * 0.9, alpha * 0.85), 6.0 * alpha * inten, true)
	draw_polyline(pts, Color(cb.r * 1.5, cb.g * 1.5, cb.b * 1.2, alpha), 2.4 * alpha, true)
	draw_arc(b, (24.0 + u * 92.0) * inten, 0.0, TAU, 32, Color(ca.r * 1.5, ca.g * 1.2, ca.b, alpha * 0.85), 3.6 * alpha, true)
	for i: int in range(cnt * 2):
		var ang: float = -PI * 0.88 + float(i) * (PI * 0.76 / float(maxi(1, cnt * 2 - 1)))
		var dist: float = (18.0 + u * 96.0) * (0.7 + float(i % 3) * 0.2)
		var ep: Vector2 = b + Vector2(cos(ang) * dist, sin(ang) * dist - u * 28.0)
		draw_circle(ep, 4.2 * alpha, cb)


func _draw_cross_pillar(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, inten: float) -> void:
	var pillar_w: float = (44.0 * inten) * (1.0 - u * 0.55)
	var pillar_h: float = 280.0 * minf(1.0, u * 3.0)
	draw_rect(Rect2(b.x - pillar_w * 0.5, b.y - pillar_h * 0.78, pillar_w, pillar_h), Color(ca.r * 1.5, ca.g * 1.1, ca.b * 0.7, alpha * 0.62))
	draw_rect(Rect2(b.x - pillar_w * 0.22, b.y - pillar_h * 0.78, pillar_w * 0.44, pillar_h), Color(cb.r * 1.5, cb.g * 1.5, cb.b * 1.2, alpha * 0.90))
	var cross_w: float = 160.0 * inten * u
	draw_line(b - Vector2(cross_w, 0.0), b + Vector2(cross_w, 0.0), Color(ca.r * 1.6, ca.g * 1.2, ca.b, alpha * 0.85), 10.0 * alpha, true)
	draw_line(a, b, Color(cb.r, cb.g, cb.b, alpha * 0.45), 2.5, true)


func _draw_cryo_spear(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	var dir: Vector2 = (b - a).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var tip: Vector2 = a.lerp(b + dir * 24.0, minf(1.0, u * 2.4))
	var lance: PackedVector2Array = PackedVector2Array([
		tip,
		tip - dir * 68.0 + perp * 11.0,
		tip - dir * 88.0,
		tip - dir * 68.0 - perp * 11.0,
	])
	_safe_poly(lance, Color(ca.r * 1.3, ca.g * 1.4, ca.b * 1.5, alpha * 0.86))
	# Jagged hexagonal frost spikes around impact
	for i: int in range(cnt + 3):
		var ang: float = float(i) * TAU / float(cnt + 3) + 0.2
		var dv: Vector2 = Vector2(cos(ang), sin(ang))
		var pv: Vector2 = Vector2(-dv.y, dv.x)
		var l_sp: float = (34.0 + u * 54.0) * inten
		_safe_poly(PackedVector2Array([
			b + dv * 10.0 + pv * 4.5,
			b + dv * l_sp,
			b + dv * 10.0 - pv * 4.5,
		]), Color(cb.r, cb.g, cb.b, alpha * 0.88))


func _draw_thermal_shock(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, heavy: bool, inten: float) -> void:
	# Dual crimson + cyan intertwined helix beam + brittle glass-shatter shards!
	var hot_col: Color = Color("#FF4D4D")
	var cold_col: Color = Color("#5CEEFF")
	var pts_hot: PackedVector2Array = PackedVector2Array()
	var pts_cold: PackedVector2Array = PackedVector2Array()
	var dir: Vector2 = (b - a).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var amp: float = 22.0 if heavy else 14.0
	for s: int in range(18):
		var su: float = float(s) / 17.0
		var base_p: Vector2 = a.lerp(b, su)
		var wave: float = sin(su * TAU * 2.5 + u * 10.0) * amp * sin(su * PI)
		pts_hot.append(base_p + perp * wave)
		pts_cold.append(base_p - perp * wave)
	draw_polyline(pts_hot, Color(hot_col.r * 1.4, hot_col.g * 1.2, hot_col.b, alpha * 0.92), 4.4 if heavy else 3.2, true)
	draw_polyline(pts_cold, Color(cold_col.r, cold_col.g * 1.4, cold_col.b * 1.5, alpha * 0.92), 4.4 if heavy else 3.2, true)
	# Brittle shatter diamond shards alternating crimson & ice-cyan
	var n_shards: int = (cnt + 5) * (2 if heavy else 1)
	for i: int in range(n_shards):
		var ang: float = float(i) * TAU / float(n_shards) + u * 1.2
		var dist: float = (20.0 + u * (112.0 if heavy else 76.0)) * inten
		var sp: Vector2 = b + Vector2(cos(ang) * dist, sin(ang) * dist)
		var sc: Color = hot_col if (i % 2 == 0) else cold_col
		_draw_diamond(sp, (10.0 if heavy else 7.0) * alpha, ang, sc, alpha)
	draw_arc(b, (32.0 + u * 88.0) * inten, 0.0, PI, 20, Color(hot_col.r * 1.4, hot_col.g, hot_col.b, alpha), 3.4, true)
	draw_arc(b, (32.0 + u * 88.0) * inten, PI, TAU, 20, Color(cold_col.r, cold_col.g * 1.4, cold_col.b * 1.5, alpha), 3.4, true)


func _draw_orbital_crush(b: Vector2, ca: Color, cb: Color, u: float, alpha: float, sides: int, inten: float) -> void:
	var drop_y: float = lerpf(b.y - 260.0, b.y, minf(1.0, u * 2.6))
	var col_w: float = 48.0 * inten * (1.0 - u * 0.45)
	draw_rect(Rect2(b.x - col_w * 0.5, drop_y - 180.0, col_w, 180.0), Color(ca.r * 1.3, ca.g, ca.b * 1.4, alpha * 0.62))
	draw_circle(Vector2(b.x, drop_y), col_w * 0.45, Color(cb.r, cb.g, cb.b, alpha * 0.85))
	# Ground crater concentric ellipses
	for ri: int in range(3):
		var rx: float = (34.0 + u * 105.0 + float(ri) * 24.0) * inten
		draw_set_transform(b + Vector2(0.0, 14.0), 0.0, Vector2(1.0, 0.36))
		draw_arc(Vector2.ZERO, rx, 0.0, TAU, sides * 5, Color(ca.r * 1.35, ca.g * 1.1, ca.b * 1.45, alpha * (0.85 - float(ri) * 0.2)), 3.2 * alpha, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_hex_dome(center: Vector2, ca: Color, cb: Color, u: float, alpha: float, sides: int, spin: float, inten: float) -> void:
	var r_base: float = (58.0 + u * 28.0) * inten
	var poly: PackedVector2Array = PackedVector2Array()
	for i: int in range(sides):
		var a: float = float(i) * TAU / float(sides) + u * spin
		poly.append(center + Vector2(cos(a) * r_base, sin(a) * r_base * 0.92))
	_safe_poly(poly, Color(ca.r, ca.g, ca.b, alpha * 0.16))
	var closed: PackedVector2Array = poly.duplicate()
	closed.append(poly[0])
	draw_polyline(closed, Color(ca.r * 1.35, ca.g * 1.35, ca.b * 1.35, alpha * 0.92), 2.8, true)
	draw_arc(center, r_base * 1.18, u * spin * 2.0, u * spin * 2.0 + PI * 1.2, 24, Color(cb.r, cb.g, cb.b, alpha * 0.72), 2.0, true)


func _draw_lightning_chain(a: Vector2, b: Vector2, targets: Array, ca: Color, cb: Color, u: float, alpha: float, cnt: int, h: int, inten: float) -> void:
	var chain: Array[Vector2] = [a, b]
	for tv: Variant in targets:
		var tp: Vector2 = tv as Vector2
		if tp.distance_to(b) > 16.0 and chain.size() < 4:
			chain.append(tp)
	for seg_i: int in range(chain.size() - 1):
		var p0: Vector2 = chain[seg_i]
		var p1: Vector2 = chain[seg_i + 1]
		var jagged: PackedVector2Array = _jagged_bolt(p0, p1, 7 + (cnt % 4), 18.0 * inten, h + seg_i * 31 + int(u * 20.0))
		draw_polyline(jagged, Color(ca.r * 1.4, ca.g * 1.5, ca.b * 1.5, alpha * 0.85), 5.6 * alpha, true)
		draw_polyline(jagged, Color(cb.r * 1.6, cb.g * 1.6, cb.b * 1.6, alpha), 2.2 * alpha, true)
	# EMP hex disruption ring & overclock coil at target
	_draw_hex_dome(b, ca, cb, u, alpha * 0.85, 6, 3.6, inten * 0.75)


func _draw_pneumatic_sweep(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	var y_center: float = b.y
	var x0: float = minf(a.x, b.x) - 60.0
	var x1: float = maxf(b.x + 160.0, size.x * 0.86)
	for i: int in range(cnt + 1):
		var yo: float = (float(i) - float(cnt) * 0.5) * 16.0
		var cur_x0: float = lerpf(x0, x1 - 120.0, u * 0.7)
		var cur_x1: float = lerpf(x0 + 180.0, x1, minf(1.0, u * 1.4))
		draw_line(Vector2(cur_x0, y_center + yo), Vector2(cur_x1, y_center + yo), Color(ca.r * 1.35, ca.g * 1.35, ca.b * 1.35, alpha * 0.80), 3.6 * inten * alpha, true)
		draw_line(Vector2(cur_x0 + 24.0, y_center + yo), Vector2(cur_x1, y_center + yo), Color(cb.r, cb.g, cb.b, alpha * 0.90), 1.4, true)
	draw_arc(Vector2(lerpf(a.x, b.x, u), y_center), 38.0 * inten, -PI * 0.45, PI * 0.45, 16, Color(cb.r, cb.g, cb.b, alpha * 0.85), 3.0, true)


func _draw_vacuum_implosion(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	var r: float = lerpf(118.0 * inten, 16.0, u)
	draw_circle(b, r * 0.52, Color(0.02, 0.08, 0.14, 0.48 * alpha))
	draw_arc(b, r, 0.0, TAU, 32, Color(ca.r * 1.4, ca.g * 1.4, ca.b * 1.4, alpha * 0.90), 3.2, true)
	for i: int in range(cnt + 4):
		var ang: float = float(i) * TAU / float(cnt + 4) + u * 2.5
		var p_out: Vector2 = b + Vector2(cos(ang), sin(ang)) * (r + 36.0)
		var p_in: Vector2 = b + Vector2(cos(ang), sin(ang)) * maxf(8.0, r * 0.4)
		draw_line(p_out, p_in, Color(cb.r, cb.g, cb.b, alpha * 0.78), 2.0, true)
	draw_line(a, b, Color(ca.r, ca.g, ca.b, alpha * 0.30), 2.0, true)


func _draw_gamma_fission(a: Vector2, b: Vector2, targets: Array, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	# Cherenkov penetrating ray + hex contagion ripples across targets
	draw_line(a, b, Color(ca.r * 1.4, ca.g * 1.5, ca.b * 1.2, alpha * 0.85), 7.5 * alpha * inten, true)
	draw_line(a, b, Color(cb.r * 1.5, cb.g * 1.5, cb.b, alpha), 2.4 * alpha, true)
	for ti: int in range(mini(4, targets.size())):
		var tp: Vector2 = targets[ti] as Vector2
		_draw_hex_dome(tp, ca, cb, u, alpha * 0.82, 6, 1.8 + float(ti) * 0.5, inten * 0.72)
		if tp.distance_to(b) > 12.0:
			draw_line(b, tp, Color(ca.r * 1.3, ca.g * 1.4, ca.b, alpha * 0.55), 2.2, true)
	for k: int in range(cnt):
		var ang: float = float(k) * TAU / float(cnt) + u * 2.0
		draw_circle(b + Vector2(cos(ang), sin(ang)) * (26.0 + u * 54.0), 4.0 * alpha, cb)


func _draw_acid_melt(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, inten: float) -> void:
	var ctrl: Vector2 = (a + b) * 0.5 + Vector2(0.0, -54.0)
	draw_polyline(_bezier_samples(a, ctrl, b, 14), Color(ca.r * 1.3, ca.g * 1.2, ca.b * 1.3, alpha * 0.82), 4.0 * alpha, true)
	for i: int in range(cnt + 4):
		var ang: float = float(i) * TAU / float(cnt + 4)
		var dist: float = (14.0 + u * 64.0) * inten
		var pos: Vector2 = b + Vector2(cos(ang) * dist, sin(ang) * dist * 0.55 - u * 18.0)
		var br: float = (5.0 + float(i % 3) * 3.2) * (1.0 - u * 0.35)
		draw_circle(pos, br, Color(ca.r, ca.g, ca.b, alpha * 0.45))
		draw_arc(pos, br, 0.0, TAU, 12, Color(cb.r, cb.g, cb.b, alpha * 0.90), 1.6, true)


func _draw_siphon_tendril(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, arc_h: float) -> void:
	# Organic bioluminescent tendrils looping from enemy back to caster (lifesteal)
	for i: int in range(mini(4, cnt)):
		var off_y: float = (float(i) - 1.5) * 34.0 + arc_h * 0.35
		var ctrl: Vector2 = (a + b) * 0.5 + Vector2(0.0, off_y)
		var pts: PackedVector2Array = _bezier_samples(b, ctrl, a, 16)
		draw_polyline(pts, Color(ca.r * 1.35, ca.g * 1.1, ca.b * 1.2, alpha * 0.86), 3.4 * alpha, true)
		var orb_p: Vector2 = _quad_bezier(b, ctrl, a, u)
		draw_circle(orb_p, 6.2 * alpha, cb)
		draw_circle(orb_p, 3.0 * alpha, Color.WHITE)


func _draw_spore_bloom(b: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, spin: float) -> void:
	draw_arc(b, 20.0 + u * 86.0, 0.0, TAU, 32, Color(ca.r * 1.3, ca.g * 1.3, ca.b * 1.3, alpha * 0.85), 3.0, true)
	draw_arc(b, 12.0 + u * 54.0, 0.0, TAU, 24, Color(cb.r, cb.g, cb.b, alpha * 0.78), 2.2, true)
	for i: int in range(cnt):
		var ang: float = float(i) * TAU / float(cnt) + u * spin
		var rr: float = 16.0 + u * (64.0 + float(i % 3) * 18.0)
		var sp: Vector2 = b + Vector2(cos(ang) * rr, sin(ang) * rr * 0.7 - u * 24.0)
		draw_circle(sp, 5.2 * alpha, Color(cb.r, cb.g, cb.b, alpha * 0.82))
		draw_circle(sp, 2.4 * alpha, Color.WHITE)


func _draw_prism_slash(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, sides: int, spin: float, inten: float) -> void:
	var rad: float = (56.0 + u * 44.0) * inten
	var ang0: float = -1.4 + u * spin * 0.8
	draw_arc(b, rad, ang0, ang0 + 2.4, 24, Color(ca.r * 1.5, ca.g * 1.4, ca.b * 1.3, alpha * 0.90), 8.0 * alpha, true)
	draw_arc(b, rad * 0.82, ang0 + 0.15, ang0 + 2.2, 20, Color(cb.r, cb.g, cb.b, alpha), 3.4 * alpha, true)
	for i: int in range(sides):
		var a_s: float = float(i) * TAU / float(sides) + u * 2.4
		_draw_diamond(b + Vector2(cos(a_s), sin(a_s)) * (rad * 0.75), 7.0 * alpha, a_s, cb, alpha)
	draw_line(a, b, Color(ca.r, ca.g, ca.b, alpha * 0.32), 2.2, true)


func _draw_capacitor_charge(a: Vector2, ca: Color, cb: Color, u: float, alpha: float, cnt: int, spin: float) -> void:
	var r: float = lerpf(104.0, 22.0, u)
	draw_arc(a, r, u * spin * 2.0, u * spin * 2.0 + TAU * 0.8, 32, Color(ca.r * 1.4, ca.g * 1.4, ca.b * 1.2, alpha * 0.9), 3.0, true)
	draw_arc(a, r * 0.65, -u * spin * 3.0, -u * spin * 3.0 + TAU * 0.7, 24, Color(cb.r * 1.3, cb.g * 1.3, cb.b * 1.5, alpha * 0.85), 2.2, true)
	for i: int in range(cnt):
		var ang: float = float(i) * TAU / float(cnt) + u * spin
		var orb: Vector2 = a + Vector2(cos(ang) * r, sin(ang) * r)
		draw_circle(orb, 5.4 * alpha, ca)
		draw_line(orb, a, Color(cb.r, cb.g, cb.b, alpha * 0.45), 1.6, true)


func _draw_celestial_astrolabe(ca: Color, cb: Color, u: float, alpha: float, sides: int, spin: float) -> void:
	var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.34)
	var r: float = minf(size.x, size.y) * (0.18 + u * 0.24)
	draw_arc(c, r, u * spin, u * spin + TAU * 0.85, 48, Color(ca.r * 1.4, ca.g * 1.4, ca.b * 1.4, alpha * 0.88), 3.0, true)
	draw_arc(c, r * 0.68, -u * spin * 1.4, -u * spin * 1.4 + TAU * 0.75, 36, Color(cb.r, cb.g, cb.b, alpha * 0.75), 2.0, true)
	for i: int in range(sides):
		var a: float = float(i) * TAU / float(sides) + u * spin
		_draw_star_flash(c + Vector2(cos(a) * r, sin(a) * r), 12.0 * alpha, cb, alpha)


func _draw_deploy_pod(b: Vector2, ca: Color, cb: Color, u: float, alpha: float, inten: float) -> void:
	var pod_y: float = lerpf(b.y - 240.0, b.y, minf(1.0, u * 2.5))
	draw_line(Vector2(b.x, pod_y - 110.0), Vector2(b.x, pod_y), Color(ca.r * 1.5, ca.g * 1.3, ca.b, alpha * 0.90), 8.0 * alpha, true)
	draw_arc(b, (24.0 + u * 72.0) * inten, 0.0, TAU, 28, Color(cb.r, cb.g, cb.b, alpha * 0.85), 3.2 * alpha, true)


func _draw_negentropy_pulse(a: Vector2, b: Vector2, ca: Color, cb: Color, u: float, alpha: float, sides: int, arc_h: float, inten: float) -> void:
	var ctrl: Vector2 = (a + b) * 0.5 + Vector2(0.0, arc_h * 0.5)
	draw_polyline(_bezier_samples(a, ctrl, b, 14), Color(ca.r * 1.35, ca.g * 1.35, ca.b * 1.45, alpha * 0.85), 4.2 * alpha * inten, true)
	draw_polyline(_bezier_samples(a, ctrl, b, 14), Color(cb.r, cb.g, cb.b, alpha), 1.6 * alpha, true)
	_draw_hex_dome(b, ca, cb, u, alpha * 0.78, sides, 2.2, inten * 0.68)


func _draw_mythic_finisher(a: Vector2, b: Vector2, targets: Array, elem: String, ca: Color, cb: Color, u: float, alpha: float, cnt: int, spin: float) -> void:
	var c: Vector2 = size * 0.5
	# Expanding cosmic overcap nova rings filling the arena
	var max_r: float = maxf(size.x, size.y) * 0.55
	draw_arc(c, max_r * u, 0.0, TAU, 64, Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, alpha * 0.85), 5.0 * alpha, true)
	draw_arc(c, max_r * u * 0.78, 0.0, TAU, 56, Color(ca.r * 1.5, ca.g * 1.5, ca.b * 1.5, alpha * 0.90), 3.8 * alpha, true)
	# Element-specific arena-filling spectacle
	match elem:
		"kinetic":
			for tv: Variant in targets:
				_draw_orbital_crush(tv as Vector2, ca, cb, u, alpha, 6, 1.4)
			_draw_radial_scatter(b, ca, cb, u, alpha, cnt + 3, 1.4)
		"thermal":
			_draw_thermal_shock(a, b, ca, cb, u, alpha, cnt + 2, true, 1.5)
			_draw_cross_pillar(a, b, ca, cb, u, alpha, 1.45)
		"gravity":
			_draw_vortex_pull(c, targets, ca, cb, u, alpha, cnt + 4, spin * 1.4, true)
		"electromagnetic":
			_draw_lightning_chain(a, b, targets, ca, cb, u, alpha, cnt + 3, 991, 1.5)
		"pressure":
			_draw_pneumatic_sweep(a, b, ca, cb, u, alpha, cnt + 3, 1.45)
			_draw_vacuum_implosion(a, b, ca, cb, u, alpha, cnt + 2, 1.35)
		"radiation":
			_draw_gamma_fission(a, b, targets, ca, cb, u, alpha, cnt + 4, 1.45)
		"biochemical":
			for tv2: Variant in targets:
				_draw_spore_bloom(tv2 as Vector2, ca, cb, u, alpha, cnt + 4, spin)
			_draw_siphon_tendril(a, b, ca, cb, u, alpha, cnt + 2, 24.0)
		_:
			_draw_celestial_astrolabe(CommercialUiTheme.COL_OVERCAP_GOLD, cb, u, alpha, 8, spin * 1.5)
			for tv3: Variant in targets:
				_draw_star_flash(tv3 as Vector2, 56.0 * (1.0 - u * 0.3), CommercialUiTheme.COL_OVERCAP_GOLD, alpha)


func _draw_star_flash(pos: Vector2, arm: float, col: Color, alpha: float) -> void:
	draw_line(pos - Vector2(arm, 0.0), pos + Vector2(arm, 0.0), Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, alpha), 3.0, true)
	draw_line(pos - Vector2(0.0, arm), pos + Vector2(0.0, arm), Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, alpha), 3.0, true)
	draw_circle(pos, arm * 0.22, Color(1.0, 0.98, 0.92, alpha))


func _draw_diamond(pos: Vector2, rad: float, rot: float, col: Color, alpha: float) -> void:
	if rad < 1.5 or alpha < 0.02:
		return
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(4):
		var a: float = rot + float(i) * PI * 0.5
		var s: float = 1.0 if (i % 2 == 0) else 0.52
		pts.append(pos + Vector2(cos(a) * rad * s, sin(a) * rad * s))
	_safe_poly(pts, Color(col.r, col.g, col.b, alpha * 0.88))


func _bezier_samples(p0: Vector2, p1: Vector2, p2: Vector2, steps: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(steps + 1):
		out.append(_quad_bezier(p0, p1, p2, float(i) / float(steps)))
	return out


func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var inv: float = 1.0 - t
	return p0 * (inv * inv) + p1 * (2.0 * inv * t) + p2 * (t * t)


func _jagged_bolt(a: Vector2, b: Vector2, segs: int, jitter: float, seed_val: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var dir: Vector2 = (b - a).normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var st: int = seed_val
	for i: int in range(segs + 1):
		var u: float = float(i) / float(segs)
		var p: Vector2 = a.lerp(b, u)
		if i > 0 and i < segs:
			st = (st * 1103515245 + 12345) & 0x7FFFFFFF
			var j: float = (float(st % 200) / 100.0 - 1.0) * jitter
			p += perp * j
		pts.append(p)
	return pts
