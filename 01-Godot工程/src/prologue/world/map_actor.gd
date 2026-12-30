class_name PrologueMapActor
extends Node2D

# Visual actor for NPCs, optional visible enemies, props, and POI ground markers.
# Marker kinds: "none" | "main" (gold) | "clue" (cyan) | "event" (amber) | "enemy" (red) | "exit" (green) | "npc" (soft gold)

const MATURE_NPC_PATHS: Dictionary = {
	"417": "res://assets/art/v3_flagship/actors/actor_417_mature.png",
	"418": "res://assets/art/v301_cast_a/actors/actor_418_mature.png",
	"chen": "res://assets/art/v301_cast_a/actors/actor_chen_mature.png",
	"ines": "res://assets/art/v301_cast_a/actors/actor_ines_mature.png",
	"toma": "res://assets/art/v301_cast_a/actors/actor_toma_mature.png",
	"miao": "res://assets/art/v301_cast_b/actors/actor_miao_mature.png",
	"qi": "res://assets/art/v301_cast_b/actors/actor_qi_mature.png",
	"seven": "res://assets/art/v301_cast_b/actors/actor_qi_mature.png",
	"linyan": "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png",
	"312": "res://assets/art/v301_cast_b/actors/actor_312_holo.png",
	"fann": "res://assets/art/v301_cast_b/portraits/fann_standing_default.png",
	"well_master": "res://assets/art/v301_cast_b/portraits/shepherd_standing_default.png",
	"shepherd": "res://assets/art/v301_cast_b/portraits/shepherd_standing_default.png",
	"warden": "res://assets/art/v301_cast_b/portraits/shepherd_standing_default.png",
	"keeper": "res://assets/art/v301_cast_b/portraits/keeper_standing_default.png",
	"worker": "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png",
	"guard": "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png",
	"survivor": "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png",
	"merchant": "res://assets/art/v3_flagship/actors/actor_toma_mature.png",
	"old_li": "res://assets/art/v3_flagship/actors/actor_chen_mature.png",
	"child": "res://assets/art/v3_flagship/actors/actor_qi_mature.png",
	"generic_adult": "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png",
}
const TARGET_NPC_MATURE_HEIGHT: float = 114.0

var actor_id: String = ""
var marker_kind: String = "none"
var marker_active: bool = true
var highlighted: bool = false
var alert_radius: float = 0.0
var steam_active: bool = false
var sprite_tex: Texture2D = null

var _anim_sprite: AnimatedSprite2D = null
var _static_sprite: Sprite2D = null
var _mature_npc_sprite: Sprite2D = null
var _using_mature_cutout: bool = false
var _use_seinen_npc_fallback: bool = false
var _seinen_npc_role: String = ""
var _npc_facing_left: bool = false
var _region_area_id: String = ""
var _is_hazard_region: bool = false
var active_mature_texture_path: String = ""
var _shadow_rx: float = 20.0
var _shadow_ry: float = 8.5
var _marker_y: float = -108.0
var _t: float = 0.0
var _steam_puffs: Array[Dictionary] = []
var _label_tag: String = ""
var _is_rope_anchor: bool = false
var _diegetic_kind: String = ""
var _diegetic_accent: Color = Color.WHITE
var _surge_vfx: bool = false
var _sealed_unlocked: bool = false
static var _steam_tex: GradientTexture2D = null


func setup_npc_sheet(
	id: String,
	sprite_file: String,
	cols: int = 2,
	rows: int = 1,
	frame_w: int = 96,
	frame_h: int = 128,
	anchor_y: int = 118,
	mkind: String = "npc",
	tag: String = ""
) -> void:
	actor_id = id
	marker_kind = mkind
	_label_tag = tag
	_clear_visuals()
	sprite_tex = PrologueTheme.load_sprite(sprite_file)
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 2.2)
	if sprite_tex != null:
		var use_cols: int = maxi(1, cols)
		var use_row: int = 0
		if rows >= 4:
			# 4x4 sheet (e.g. npc_418_sheet.png): row 0 = facing down; use frames 0 & 2 for gentle idle
			for fi: int in [0, 2]:
				var at: AtlasTexture = AtlasTexture.new()
				at.atlas = sprite_tex
				at.region = Rect2(float(fi * frame_w), float(use_row * frame_h), float(frame_w), float(frame_h))
				sf.add_frame("idle", at)
		else:
			for c: int in range(use_cols):
				var at2: AtlasTexture = AtlasTexture.new()
				at2.atlas = sprite_tex
				at2.region = Rect2(float(c * frame_w), 0.0, float(frame_w), float(frame_h))
				sf.add_frame("idle", at2)
	_anim_sprite = AnimatedSprite2D.new()
	_anim_sprite.centered = true
	_anim_sprite.offset = Vector2(0.0, float(frame_h) * 0.5 - float(anchor_y))
	_anim_sprite.sprite_frames = sf
	add_child(_anim_sprite)
	_anim_sprite.play("idle")

	# v3.0.1 Unified Full-Cast Region-Aware 6-Head-Tall Seinen Character Upgrade (for non-enemy NPCs):
	# Guard-binds v3_flagship + Track B v301_cast_a + Track C v301_cast_b cutouts with hub vs planetary hazard posture!
	_using_mature_cutout = false
	_use_seinen_npc_fallback = false
	_seinen_npc_role = _infer_mature_role(id, sprite_file, tag)
	if mkind != "enemy":
		var detected_area: String = _region_area_id
		if detected_area == "":
			detected_area = _detect_parent_area_id()
		if sprite_tex != null or _seinen_npc_role != "generic_adult":
			_apply_mature_npc_texture(detected_area)
		if not _using_mature_cutout and sprite_tex != null:
			_use_seinen_npc_fallback = true
		if _using_mature_cutout or _use_seinen_npc_fallback:
			# Hide Chibi 2.5-head legacy sheet in favor of mature 6-head-tall Seinen rendering
			_anim_sprite.visible = false
			_shadow_rx = 21.0
			_shadow_ry = 8.8
			_marker_y = -TARGET_NPC_MATURE_HEIGHT - 10.0
		else:
			# Preserve Batch 4 P2-1 empty-texture shadow guard when neither sprite_tex nor mature cutout exists
			_shadow_rx = 0.0
			_shadow_ry = 0.0
			_marker_y = -32.0
	elif sprite_tex != null:
		_shadow_rx = float(frame_w) * 0.24
		_shadow_ry = float(frame_w) * 0.10
		_marker_y = -float(anchor_y) - 6.0
	else:
		_shadow_rx = 0.0
		_shadow_ry = 0.0
		_marker_y = -32.0
	queue_redraw()


func _detect_parent_area_id() -> String:
	var cur: Node = get_parent()
	while cur != null:
		if cur is PrologueAreaBase:
			return (cur as PrologueAreaBase).area_id
		cur = cur.get_parent()
	return ""


func apply_region_context(area_id: String) -> void:
	_region_area_id = area_id
	_is_hazard_region = PrologueTheme.is_hazard_field_area(area_id)
	if marker_kind != "enemy" and _seinen_npc_role != "":
		_apply_mature_npc_texture(area_id)


func _target_mature_height() -> float:
	if _seinen_npc_role == "child":
		return TARGET_NPC_MATURE_HEIGHT * 0.86
	return TARGET_NPC_MATURE_HEIGHT


func _apply_mature_npc_texture(area_id: String) -> void:
	_is_hazard_region = PrologueTheme.is_hazard_field_area(area_id)
	var mature_path: String = PrologueTheme.resolve_actor_texture_path(_seinen_npc_role, area_id)
	if mature_path == "":
		mature_path = str(MATURE_NPC_PATHS.get(_seinen_npc_role, ""))
	if mature_path == "":
		mature_path = str(MATURE_NPC_PATHS.get("generic_adult", ""))
	active_mature_texture_path = ""
	if mature_path != "" and ResourceLoader.exists(mature_path):
		var mtex: Texture2D = ResourceLoader.load(mature_path) as Texture2D
		if mtex != null and mtex.get_size().y > 0.0:
			if _mature_npc_sprite == null or not is_instance_valid(_mature_npc_sprite):
				_mature_npc_sprite = Sprite2D.new()
				_mature_npc_sprite.name = "MatureNpcSprite"
				_mature_npc_sprite.centered = true
				add_child(_mature_npc_sprite)
			_mature_npc_sprite.texture = mtex
			var mscale: float = _target_mature_height() / mtex.get_size().y
			_mature_npc_sprite.scale = Vector2(mscale, mscale)
			_mature_npc_sprite.offset = Vector2(0.0, -mtex.get_size().y * 0.48)
			_mature_npc_sprite.flip_h = _npc_facing_left
			_using_mature_cutout = true
			_use_seinen_npc_fallback = false
			active_mature_texture_path = mature_path


static func _infer_mature_role(id: String, sprite_file: String, tag: String) -> String:
	# 1. Exact sprite sheet filename matching first (prevents any id/tag substring collision!)
	var sf: String = sprite_file.get_file().get_basename().strip_edges().to_lower()
	match sf:
		"hero_417_sheet", "npc_417", "actor_417_mature":
			return "417"
		"npc_418", "npc_418_sheet", "actor_418_mature":
			return "418"
		"npc_chen", "actor_chen_mature":
			return "chen"
		"npc_ines", "actor_ines_mature":
			return "ines"
		"npc_toma", "actor_toma_mature":
			return "toma"
		"npc_miao", "actor_miao_mature":
			return "miao"
		"npc_seven", "npc_qi", "actor_qi_mature":
			return "qi"
		"npc_linyan", "npc_lin_yan", "actor_linyan_mature":
			return "linyan"
		"npc_312", "actor_312_holo":
			return "312"
		"npc_fann":
			return "fann"
		"npc_worker":
			return "worker"
		"npc_merchant":
			return "merchant"
		"npc_old_li":
			return "old_li"
		"npc_child":
			return "child"

	# 2. Semantic fallback across id / sprite_file / tag
	var joined: String = (id + " " + sprite_file + " " + tag).to_lower()
	if joined.contains("417") or joined.contains("jiangdu") or tag.contains("江渡"): return "417"
	if joined.contains("418") or joined.contains("suweixi") or tag.contains("苏未晞") or tag.contains("苏昧晞"): return "418"
	if joined.contains("fann") or joined.contains("fanen") or tag.contains("凡恩") or tag.contains("范恩"): return "fann"
	if joined.contains("well_master") or joined.contains("shepherd") or joined.contains("warden") or tag.contains("井主") or tag.contains("牧者"): return "well_master"
	if joined.contains("keeper") or tag.contains("守巢者"): return "keeper"
	if joined.contains("old_li") or joined.contains("oldli") or tag.contains("老李") or tag.contains("门房"): return "old_li"
	if joined.contains("child") or joined.contains("kid") or tag.contains("侧巷"): return "child"
	if joined.contains("merchant") or joined.contains("trader") or tag.contains("黑市") or tag.contains("行商"): return "merchant"
	if joined.contains("worker") or joined.contains("dockhand") or joined.contains("guard") or joined.contains("survivor") or tag.contains("空船") or tag.contains("平台偶遇"): return "worker"
	if joined.contains("chen") or tag.contains("老陈") or tag.contains("陈守义"): return "chen"
	if joined.contains("ines") or tag.contains("伊内斯"): return "ines"
	if joined.contains("toma") or joined.contains("thomas") or tag.contains("托马"): return "toma"
	if joined.contains("miao") or joined.contains("miaolan") or tag.contains("苗岚"): return "miao"
	if joined.contains("linyan") or joined.contains("lin_yan") or tag.contains("林砚"): return "linyan"
	if joined.contains("312"): return "312"
	if joined.contains("seven") or joined.contains("qi") or tag.contains("7") or tag.contains("七"): return "qi"
	return "generic_adult"


func is_using_procedural_silhouette() -> bool:
	return _use_seinen_npc_fallback


func has_npc_visual() -> bool:
	return _anim_sprite != null or _mature_npc_sprite != null or _use_seinen_npc_fallback


func get_active_npc_texture() -> Texture2D:
	if _using_mature_cutout and _mature_npc_sprite != null and is_instance_valid(_mature_npc_sprite):
		return _mature_npc_sprite.texture
	if _anim_sprite != null and is_instance_valid(_anim_sprite) and _anim_sprite.visible and _anim_sprite.sprite_frames != null:
		if _anim_sprite.sprite_frames.has_animation("idle") and _anim_sprite.sprite_frames.get_frame_count("idle") > 0:
			return _anim_sprite.sprite_frames.get_frame_texture("idle", 0)
	return null


func set_npc_facing_left(face_left: bool) -> void:
	_npc_facing_left = face_left
	if _mature_npc_sprite != null and is_instance_valid(_mature_npc_sprite):
		_mature_npc_sprite.flip_h = face_left
	queue_redraw()


func is_using_mature_seinen_visual() -> bool:
	return _using_mature_cutout or _use_seinen_npc_fallback


func setup_enemy_sprite(id: String, sprite_file: String, radius: float = 95.0, tag: String = "") -> void:
	setup_npc_sheet(id, sprite_file, 2, 1, 128, 128, 120, "enemy", tag)
	alert_radius = radius
	_shadow_rx = 34.0
	_shadow_ry = 13.0
	_marker_y = -126.0
	queue_redraw()


func setup_prop(
	id: String,
	prop_file: String,
	mkind: String = "clue",
	prop_scale: float = 0.72,
	foot_y_ratio: float = 0.88,
	tag: String = ""
) -> void:
	actor_id = id
	marker_kind = mkind
	_label_tag = tag
	_clear_visuals()
	sprite_tex = PrologueTheme.load_prop(prop_file)
	_static_sprite = Sprite2D.new()
	_static_sprite.texture = sprite_tex
	_static_sprite.centered = true
	_static_sprite.scale = Vector2(prop_scale, prop_scale)
	if sprite_tex != null:
		var sz: Vector2 = sprite_tex.get_size()
		_static_sprite.offset = Vector2(0.0, sz.y * (0.5 - foot_y_ratio))
		_shadow_rx = clampf(sz.x * prop_scale * 0.36, 18.0, 140.0)
		_shadow_ry = clampf(_shadow_rx * 0.38, 7.0, 46.0)
		_marker_y = -sz.y * prop_scale * foot_y_ratio - 12.0
	add_child(_static_sprite)
	queue_redraw()


func setup_marker_only(id: String, mkind: String, tag: String = "") -> void:
	actor_id = id
	marker_kind = mkind
	_label_tag = tag
	_is_rope_anchor = false
	_clear_visuals()
	_shadow_rx = 0.0
	_shadow_ry = 0.0
	_marker_y = -32.0
	queue_redraw()


func setup_rope_anchor(id: String, tag: String = "") -> void:
	actor_id = id
	marker_kind = "exit"
	_label_tag = tag
	_is_rope_anchor = true
	_diegetic_kind = ""
	_clear_visuals()
	_shadow_rx = 0.0
	_shadow_ry = 0.0
	_marker_y = -34.0
	queue_redraw()


## Sets up a bespoke procedural glowing vector emblem (no bare boxes, preserves empty-texture shadow guard).
## Supported node_kind: specialty_vein | sealed_vein | wild_patrol | elite_bounty | merchant_beacon | arcade_terminal | crew_commission | crew_quest
func setup_diegetic_node(id: String, node_kind: String, tag: String = "", accent_col: Color = Color.WHITE) -> void:
	actor_id = id
	_diegetic_kind = node_kind
	_diegetic_accent = accent_col
	_label_tag = tag
	_is_rope_anchor = false
	_surge_vfx = false
	_sealed_unlocked = false
	_clear_visuals()
	_shadow_rx = 0.0
	_shadow_ry = 0.0
	_marker_y = -48.0
	match node_kind:
		"specialty_vein":
			marker_kind = "clue"
		"sealed_vein":
			marker_kind = "event"
		"wild_patrol", "elite_bounty":
			marker_kind = "enemy"
			alert_radius = 68.0 if node_kind == "elite_bounty" else 52.0
		"merchant_beacon", "arcade_terminal", "crew_commission":
			marker_kind = "npc"
		"crew_quest":
			marker_kind = "main"
		_:
			marker_kind = "clue"
	queue_redraw()


func set_surge_vfx(active: bool) -> void:
	if _surge_vfx != active:
		_surge_vfx = active
		queue_redraw()


func set_sealed_unlocked(unlocked: bool) -> void:
	if _sealed_unlocked != unlocked:
		_sealed_unlocked = unlocked
		queue_redraw()


func get_diegetic_kind() -> String:
	return _diegetic_kind


static func _get_steam_tex() -> GradientTexture2D:
	if _steam_tex != null:
		return _steam_tex
	var g: Gradient = Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.70, 1.0])
	g.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.85),
		Color(1.0, 1.0, 1.0, 0.45),
		Color(1.0, 1.0, 1.0, 0.12),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	_steam_tex = GradientTexture2D.new()
	_steam_tex.width = 64
	_steam_tex.height = 64
	_steam_tex.fill = GradientTexture2D.FILL_RADIAL
	_steam_tex.fill_from = Vector2(0.5, 0.5)
	_steam_tex.fill_to = Vector2(0.5, 0.0)
	_steam_tex.gradient = g
	return _steam_tex


func enable_steam(enabled: bool) -> void:
	steam_active = enabled
	if enabled and _steam_puffs.is_empty():
		for i: int in range(8):
			_steam_puffs.append({
				"phase": float(i) / 8.0,
				"x_off": sin(float(i) * 2.1) * 14.0,
				"rad": 6.0 + float(i % 3) * 3.0,
			})
	queue_redraw()


func set_marker_state(active: bool, kind_override: String = "") -> void:
	marker_active = active
	if kind_override != "":
		marker_kind = kind_override
	queue_redraw()


func set_highlighted(is_hi: bool) -> void:
	if highlighted == is_hi:
		return
	highlighted = is_hi
	if _static_sprite != null:
		_static_sprite.modulate = Color(1.18, 1.14, 1.04, 1.0) if highlighted else Color.WHITE
	if _anim_sprite != null:
		_anim_sprite.modulate = Color(1.15, 1.12, 1.04, 1.0) if highlighted else Color.WHITE
	if _mature_npc_sprite != null:
		_mature_npc_sprite.modulate = Color(1.15, 1.12, 1.04, 1.0) if highlighted else Color.WHITE
	queue_redraw()


func _clear_visuals() -> void:
	if _anim_sprite != null and is_instance_valid(_anim_sprite):
		_anim_sprite.queue_free()
		_anim_sprite = null
	if _static_sprite != null and is_instance_valid(_static_sprite):
		_static_sprite.queue_free()
		_static_sprite = null
	if _mature_npc_sprite != null and is_instance_valid(_mature_npc_sprite):
		_mature_npc_sprite.queue_free()
		_mature_npc_sprite = null
	_using_mature_cutout = false
	_use_seinen_npc_fallback = false


func _process(delta: float) -> void:
	_t += delta
	var phase: float = float(actor_id.hash() % 17)
	var freq: float = 2.6
	var amp: float = 0.014
	var sway_rot: float = 0.0
	match _seinen_npc_role:
		"418":
			freq = 3.0 if _is_hazard_region else 2.2
			amp = 0.016 if _is_hazard_region else 0.012
			sway_rot = sin(_t * 2.8 + phase) * (0.018 if _is_hazard_region else 0.006)
		"chen":
			freq = 1.9
			amp = 0.010
		"toma":
			freq = 2.8
			amp = 0.015
			sway_rot = sin(_t * 2.0 + phase) * 0.010
		"ines":
			freq = 2.1
			amp = 0.011
		"miao":
			freq = 2.4
			amp = 0.012
			sway_rot = sin(_t * 1.7 + phase) * 0.007
		"qi", "seven":
			freq = 3.5
			amp = 0.017
			sway_rot = sin(_t * 3.2 + phase) * 0.012
		"linyan":
			freq = 2.9 if _is_hazard_region else 2.1
			amp = 0.014
			sway_rot = sin(_t * 2.5 + phase) * (0.016 if _is_hazard_region else 0.006)
		"312":
			freq = 2.2
			amp = 0.010
	var breathe: float = 1.0 + sin(_t * freq + phase) * amp
	if _anim_sprite != null and _anim_sprite.visible:
		_anim_sprite.scale = Vector2(1.0, breathe)
	if _mature_npc_sprite != null and _mature_npc_sprite.texture != null:
		var base_s: float = _target_mature_height() / maxf(1.0, _mature_npc_sprite.texture.get_size().y)
		_mature_npc_sprite.scale = Vector2(base_s, base_s * breathe)
		_mature_npc_sprite.rotation = sway_rot
		if _seinen_npc_role == "312":
			var holo_a: float = 0.78 + 0.14 * sin(_t * 5.2 + phase)
			_mature_npc_sprite.modulate = Color(0.76, 0.96, 1.0, holo_a)
	if marker_active or alert_radius > 0.0 or steam_active or highlighted or _diegetic_kind != "" or _use_seinen_npc_fallback:
		queue_redraw()


func _marker_color() -> Color:
	match marker_kind:
		"main":
			return PrologueTheme.COL_GOLD_BRIGHT
		"clue":
			return PrologueTheme.COL_CYAN
		"event":
			return PrologueTheme.COL_AMBER
		"enemy":
			return PrologueTheme.COL_RED
		"exit":
			return PrologueTheme.COL_GREEN
		"npc":
			return Color("#D6C295")
		_:
			return PrologueTheme.COL_GOLD


func _draw() -> void:
	# 1. Soft ground shadow + warm-gold breathing proximity halo when highlighted ([E] range)
	if highlighted:
		var h_tex: GradientTexture2D = _get_steam_tex()
		var h_p: float = 0.60 + 0.40 * sin(_t * 4.2)
		var h_rx: float = maxf(32.0, _shadow_rx * 1.65) + 4.0 * h_p
		if h_tex != null:
			draw_texture_rect(h_tex, Rect2(Vector2(-h_rx, -h_rx * 0.52), Vector2(h_rx * 2.0, h_rx * 1.04)), false, Color(1.0, 0.84, 0.44, 0.26 + 0.16 * h_p))
	if _shadow_rx > 1.0:
		var pts: PackedVector2Array = PackedVector2Array()
		for i: int in range(20):
			var a: float = float(i) * TAU / 20.0
			pts.append(Vector2(cos(a) * _shadow_rx, sin(a) * _shadow_ry + 2.0))
		draw_colored_polygon(pts, Color(0.02, 0.04, 0.08, 0.50))

	# 2. Optional enemy dynamic red alert circle
	if alert_radius > 0.0 and marker_active:
		var pulse: float = 0.65 + 0.35 * sin(_t * 4.2)
		var ring_pts: PackedVector2Array = PackedVector2Array()
		for i: int in range(33):
			var a: float = float(i) * TAU / 32.0
			ring_pts.append(Vector2(cos(a) * alert_radius, sin(a) * alert_radius * 0.56))
		draw_colored_polygon(ring_pts, Color(0.88, 0.22, 0.24, 0.12 * pulse))
		draw_polyline(ring_pts, Color(0.95, 0.36, 0.36, 0.72 * pulse), 2.0, true)

	# 2b. Soft radial-gradient steam puffs drawn BEHIND the floating quest diamond (offset toward pipe nozzle so zero marker occlusion!)
	if steam_active:
		var stex: GradientTexture2D = _get_steam_tex()
		for pf: Dictionary in _steam_puffs:
			var u: float = fposmod(_t * 0.48 + float(pf["phase"]), 1.0)
			var px: float = 16.0 + float(pf["x_off"]) * 0.55 + u * 16.0 + sin(u * 4.5 + float(pf["phase"]) * TAU) * 5.0
			var py: float = -26.0 - u * 44.0
			var rr: float = float(pf["rad"]) * (1.2 + u * 1.9)
			var a: float = sin(u * PI) * (1.0 - u * 0.35) * 0.42
			if stex != null:
				draw_texture_rect(stex, Rect2(Vector2(px - rr, py - rr), Vector2(rr * 2.0, rr * 2.0)), false, Color(0.84, 0.92, 0.98, a))

	# 2c. Bespoke high-craft diegetic vector emblems for v2.0 Wild Expedition & Quest nodes
	if _diegetic_kind != "":
		_draw_diegetic_emblem()

	# 2d. Crisp 6-head-tall adult hard-sci-fi Seinen NPC silhouette (when Track 1D cutout not yet merged)
	if _use_seinen_npc_fallback:
		_draw_seinen_npc_silhouette()

	# 3. Ground POI halo + floating beacon (or bespoke warm-brass + cool-cyan coiled-rope anchor decal!)
	if marker_active and marker_kind != "none":
		var col: Color = _marker_color()
		var p: float = 0.70 + 0.30 * sin(_t * 3.4)
		if _is_rope_anchor:
			# Refined warm-copper anchor iron plate + coiled rope loop + subtle cool-cyan floor glow
			var glow_tex: GradientTexture2D = _get_steam_tex()
			if glow_tex != null:
				var gr: float = 34.0 if highlighted else 28.0
				draw_texture_rect(glow_tex, Rect2(Vector2(-gr, -gr * 0.50), Vector2(gr * 2.0, gr * 1.0)), false, Color(0.24, 0.80, 0.95, (0.34 if highlighted else 0.22) * p))
			# Coiled braided rope ring (perspective ellipse)
			var rope_outer: PackedVector2Array = PackedVector2Array()
			var rope_inner: PackedVector2Array = PackedVector2Array()
			for ri: int in range(25):
				var ra: float = float(ri) * TAU / 24.0
				rope_outer.append(Vector2(cos(ra) * 20.0, sin(ra) * 9.5))
				rope_inner.append(Vector2(cos(ra) * 14.5, sin(ra) * 6.8))
			draw_colored_polygon(rope_outer, Color(0.10, 0.08, 0.07, 0.58))
			draw_polyline(rope_outer, Color("#C68B46", 0.92), 3.2, true)
			draw_polyline(rope_inner, Color("#96612C", 0.90), 2.4, true)
			draw_polyline(rope_outer, Color("#F4D08A", 0.55 * p), 1.0, true)
			# Forged iron anchor bolt & warm brass shackle ring in center
			draw_circle(Vector2.ZERO, 5.2, Color("#242B36"))
			draw_arc(Vector2.ZERO, 5.4, 0.0, TAU, 16, Color("#E8B860"), 1.8, true)
			draw_arc(Vector2(0.0, -3.5), 4.6, PI * 0.1, PI * 0.9, 12, Color("#68D8F0", 0.85 * p), 1.6, true)
		else:
			var hr: float = (28.0 if highlighted else 22.0) * (0.94 + 0.08 * p)
			var halo: PackedVector2Array = PackedVector2Array()
			for i: int in range(25):
				var a: float = float(i) * TAU / 24.0
				halo.append(Vector2(cos(a) * hr, sin(a) * hr * 0.48))
			draw_colored_polygon(halo, Color(col.r, col.g, col.b, (0.24 if highlighted else 0.14) * p))
			draw_polyline(halo, Color(col.r, col.g, col.b, (0.92 if highlighted else 0.65) * p), 2.0 if highlighted else 1.4, true)

		# For marker-only event anchors (e.g. P4 D1), render a tasteful pulsing diamond core inside the ring
		if _anim_sprite == null and _static_sprite == null and marker_kind == "event":
			var core_r: float = (9.5 if highlighted else 7.5) * (0.92 + 0.14 * p)
			var core_pts: PackedVector2Array = PackedVector2Array([
				Vector2(0.0, -core_r * 0.52),
				Vector2(core_r, 0.0),
				Vector2(0.0, core_r * 0.52),
				Vector2(-core_r, 0.0),
			])
			draw_colored_polygon(core_pts, Color(col.r, col.g, col.b, 0.78 * p))
			draw_polyline(PackedVector2Array([core_pts[0], core_pts[1], core_pts[2], core_pts[3], core_pts[0]]), Color("#FFFDF5", 0.85 * p), 1.3, true)

		# Floating diamond beacon above actor
		var bob: float = sin(_t * 3.0) * 4.0
		var bc: Vector2 = Vector2(0.0, _marker_y + bob)
		var dr: float = 8.5 if highlighted else 6.8
		var dia: PackedVector2Array = PackedVector2Array([
			bc + Vector2(0.0, -dr),
			bc + Vector2(dr * 0.78, 0.0),
			bc + Vector2(0.0, dr),
			bc + Vector2(-dr * 0.78, 0.0),
		])
		var beacon_col: Color = PrologueTheme.COL_CYAN if _is_rope_anchor else col
		draw_colored_polygon(dia, Color(beacon_col.r, beacon_col.g, beacon_col.b, 0.94))
		draw_polyline(PackedVector2Array([dia[0], dia[1], dia[2], dia[3], dia[0]]), Color("#FFFDF5"), 1.3, true)
		if _anim_sprite == null and _static_sprite == null and marker_kind == "event":
			var outer_dr: float = dr + 4.5 + 1.8 * p
			var odia: PackedVector2Array = PackedVector2Array([
				bc + Vector2(0.0, -outer_dr),
				bc + Vector2(outer_dr * 0.78, 0.0),
				bc + Vector2(0.0, outer_dr),
				bc + Vector2(-outer_dr * 0.78, 0.0),
				bc + Vector2(0.0, -outer_dr),
			])
			draw_polyline(odia, Color(col.r, col.g, col.b, 0.55 * p), 1.2, true)

		if highlighted and _label_tag != "":
			var font: Font = UiTheme.get_ui_font()
			if font != null:
				var fsz: int = 13
				var disp_tag: String = PrologueStateManager.format_from_tree(self, _label_tag, "", true)
				var tsz: Vector2 = font.get_string_size(disp_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
				var pill: Rect2 = Rect2(-tsz.x * 0.5 - 10.0, bc.y - 30.0, tsz.x + 20.0, 22.0)
				draw_rect(pill, Color(0.05, 0.08, 0.14, 0.92))
				draw_rect(pill, beacon_col, false, 1.4)
				draw_string(font, Vector2(pill.position.x + 10.0, pill.position.y + 15.5), disp_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, PrologueTheme.COL_TEXT_WARM)


func _draw_diegetic_emblem() -> void:
	var pulse: float = 0.65 + 0.35 * sin(_t * 3.4 + float(actor_id.hash() % 13))
	var glow_tex: GradientTexture2D = _get_steam_tex()
	var acc: Color = _diegetic_accent
	var dim_alpha: float = 0.36 if (not marker_active and _diegetic_kind == "specialty_vein") else 1.0

	if glow_tex != null:
		var gr: float = 42.0 if _surge_vfx or _diegetic_kind == "elite_bounty" else 32.0
		var gcol: Color = Color(0.32, 0.94, 0.96, 0.42 * pulse) if _surge_vfx else Color(acc.r, acc.g, acc.b, 0.28 * pulse * dim_alpha)
		draw_texture_rect(glow_tex, Rect2(Vector2(-gr, -gr * 0.56 - 10.0), Vector2(gr * 2.0, gr * 1.12)), false, gcol)

	match _diegetic_kind:
		"specialty_vein":
			# Faceted crystalline mineral cluster (3 angled crystal shards)
			var shards: Array = [
				PackedVector2Array([Vector2(-16.0, 2.0), Vector2(-11.0, -24.0), Vector2(-4.0, -18.0), Vector2(-4.0, 4.0)]),
				PackedVector2Array([Vector2(-5.0, 4.0), Vector2(1.0, -34.0), Vector2(9.0, -22.0), Vector2(7.0, 4.0)]),
				PackedVector2Array([Vector2(6.0, 3.0), Vector2(14.0, -19.0), Vector2(18.0, -8.0), Vector2(14.0, 4.0)]),
			]
			for s_pts: PackedVector2Array in shards:
				draw_colored_polygon(s_pts, Color(acc.r, acc.g, acc.b, 0.72 * dim_alpha))
				var rim: PackedVector2Array = s_pts.duplicate()
				rim.append(s_pts[0])
				draw_polyline(rim, Color(1.0, 0.96, 0.98, 0.86 * dim_alpha), 1.5, true)
			if _surge_vfx:
				# Golden-cyan Star-Tide Surge double orbital arc
				var rot: float = _t * 2.2
				draw_arc(Vector2(0.0, -14.0), 26.0, rot, rot + PI * 0.75, 18, Color("#5CF2F5", 0.92), 2.2, true)
				draw_arc(Vector2(0.0, -14.0), 26.0, rot + PI, rot + PI * 1.75, 18, Color("#FFD466", 0.92), 2.2, true)
		"sealed_vein":
			# Interlocking Metroidvania hex-seal crystal fissure
			var hex: PackedVector2Array = PackedVector2Array()
			for hi: int in range(6):
				var ha: float = float(hi) * TAU / 6.0 - PI * 0.5
				hex.append(Vector2(cos(ha) * 18.0, -16.0 + sin(ha) * 18.0))
			var fill_a: float = 0.16 if _sealed_unlocked else (0.42 + 0.18 * pulse)
			draw_colored_polygon(hex, Color(acc.r, acc.g, acc.b, fill_a))
			var hrim: PackedVector2Array = hex.duplicate()
			hrim.append(hex[0])
			draw_polyline(hrim, Color(1.0, 0.85, 0.98, 0.45 if _sealed_unlocked else 0.92), 2.0, true)
			if not _sealed_unlocked:
				var rot2: float = -_t * 1.5
				draw_arc(Vector2(0.0, -16.0), 11.0, rot2, rot2 + PI * 1.4, 16, Color("#F8C46B", 0.92), 1.8, true)
				draw_circle(Vector2(0.0, -16.0), 4.0, Color("#FFF3D4", 0.95))
		"wild_patrol", "elite_bounty":
			# Tactical radar chevron ring + radiant crown for elite bounty
			var r_main: float = 20.0 if _diegetic_kind == "elite_bounty" else 16.0
			var c_col: Color = Color("#FFBE4F") if _diegetic_kind == "elite_bounty" else Color("#F25C64")
			draw_arc(Vector2(0.0, -16.0), r_main, 0.0, TAU, 24, Color(c_col.r, c_col.g, c_col.b, 0.85 * pulse), 2.0, true)
			if _diegetic_kind == "elite_bounty":
				draw_arc(Vector2(0.0, -16.0), r_main + 6.5, _t * 1.8, _t * 1.8 + PI * 1.35, 22, Color("#E48CFF", 0.90), 2.2, true)
			var chev: PackedVector2Array = PackedVector2Array([
				Vector2(-9.0, -10.0), Vector2(0.0, -25.0), Vector2(9.0, -10.0),
			])
			draw_polyline(chev, Color("#FFF7E8", 0.95), 2.4, true)
		"merchant_beacon":
			# Holographic Interstellar Trade Pylon + warm amber orbital rings
			var pylon: PackedVector2Array = PackedVector2Array([
				Vector2(-7.0, 2.0), Vector2(-4.0, -28.0), Vector2(0.0, -34.0),
				Vector2(4.0, -28.0), Vector2(7.0, 2.0),
			])
			draw_colored_polygon(pylon, Color(0.16, 0.22, 0.30, 0.92))
			var prim: PackedVector2Array = pylon.duplicate()
			prim.append(pylon[0])
			draw_polyline(prim, Color(acc.r, acc.g, acc.b, 0.92), 1.8, true)
			draw_arc(Vector2(0.0, -24.0), 14.0, _t * 1.6, _t * 1.6 + PI * 1.2, 18, Color("#FFE08A", 0.88), 1.8, true)
		"arcade_terminal":
			# Holographic Migrant Star-Bird Console + cyan scan arc
			var body: PackedVector2Array = PackedVector2Array([
				Vector2(-11.0, 2.0), Vector2(-13.0, -24.0), Vector2(13.0, -24.0), Vector2(11.0, 2.0),
			])
			draw_colored_polygon(body, Color(0.10, 0.16, 0.26, 0.92))
			var brim: PackedVector2Array = body.duplicate()
			brim.append(body[0])
			draw_polyline(brim, Color(acc.r, acc.g, acc.b, 0.92), 1.8, true)
			var wing: PackedVector2Array = PackedVector2Array([
				Vector2(-8.0, -14.0), Vector2(0.0, -19.0), Vector2(8.0, -14.0),
			])
			draw_polyline(wing, Color("#96F4FF", 0.95 * pulse), 2.0, true)
			draw_arc(Vector2(0.0, -16.0), 19.0, -PI * 0.85, -PI * 0.15, 16, Color("#C48CFF", 0.72 * pulse), 1.6, true)
		"crew_commission", "crew_quest":
			# Luminous orbital compass emblem
			var orb_r: float = 15.0 if _diegetic_kind == "crew_quest" else 13.0
			draw_arc(Vector2(0.0, -18.0), orb_r, 0.0, TAU, 24, Color(acc.r, acc.g, acc.b, 0.82 * pulse), 1.8, true)
			var star_pts: PackedVector2Array = PackedVector2Array([
				Vector2(0.0, -30.0), Vector2(4.5, -21.5), Vector2(12.0, -18.0),
				Vector2(4.5, -14.5), Vector2(0.0, -6.0), Vector2(-4.5, -14.5),
				Vector2(-12.0, -18.0), Vector2(-4.5, -21.5),
			])
			draw_colored_polygon(star_pts, Color(acc.r, acc.g, acc.b, 0.88))
			var srim: PackedVector2Array = star_pts.duplicate()
			srim.append(star_pts[0])
			draw_polyline(srim, Color("#FFFDF5", 0.92), 1.2, true)


func _draw_seinen_npc_silhouette() -> void:
	var sx: float = -1.0 if _npc_facing_left else 1.0
	var breathe_y: float = sin(_t * 2.4 + float(actor_id.hash() % 11)) * 1.4
	var h: float = TARGET_NPC_MATURE_HEIGHT # 114px total height; head = 15% (~17px)
	var coat_col: Color = Color("#202D3E")
	var accent_col: Color = Color("#6CE6F0")
	match _seinen_npc_role:
		"418":
			coat_col = Color("#1B2D3C")
			accent_col = Color("#6EE7F8")
		"chen":
			coat_col = Color("#342A24")
			accent_col = Color("#E8A852")
		"ines", "toma":
			coat_col = Color("#2B2632")
			accent_col = Color("#F0B866")
		"miao":
			coat_col = Color("#243640")
			accent_col = Color("#72F0C8")
		"qi":
			coat_col = Color("#1C1D2A")
			accent_col = Color("#C47CFF")
		_:
			coat_col = Color("#25303D")
			accent_col = Color("#B8C8D8")
	if highlighted:
		coat_col = coat_col.lightened(0.16)
	# Adult legs (y = -50..0)
	draw_line(Vector2(-5.0 * sx, -48.0 - breathe_y), Vector2(-5.5 * sx, -1.0), Color("#111822"), 5.5, true)
	draw_line(Vector2(5.0 * sx, -48.0 - breathe_y), Vector2(5.5 * sx, -1.0), Color("#17212E"), 5.5, true)
	# Tailored sci-fi jacket / coat torso (y = -93..-38)
	var coat: PackedVector2Array = PackedVector2Array([
		Vector2(-11.5 * sx, -92.0 - breathe_y),
		Vector2(11.5 * sx, -92.0 - breathe_y),
		Vector2(14.0 * sx, -38.0 - breathe_y),
		Vector2(-13.5 * sx, -38.0 - breathe_y),
	])
	draw_colored_polygon(coat, coat_col)
	var rim: PackedVector2Array = coat.duplicate()
	rim.append(coat[0])
	draw_polyline(rim, accent_col.darkened(0.15), 1.6, true)
	draw_line(Vector2(-11.0 * sx, -88.0 - breathe_y), Vector2(-14.0 * sx, -56.0 - breathe_y), coat_col.lightened(0.08), 4.2, true)
	draw_line(Vector2(11.0 * sx, -88.0 - breathe_y), Vector2(14.0 * sx, -56.0 - breathe_y), coat_col.lightened(0.08), 4.2, true)
	draw_line(Vector2(-8.0 * sx, -84.0 - breathe_y), Vector2(8.0 * sx, -66.0 - breathe_y), accent_col, 1.8, true)
	# Head (15% of 114px = 17.1px -> radius 8.4px)
	var head_c: Vector2 = Vector2(0.0, -h + 8.6 - breathe_y)
	draw_circle(head_c, 8.2, Color("#E2C2A8"))
	var hair: PackedVector2Array = PackedVector2Array([
		head_c + Vector2(-8.6 * sx, -1.0),
		head_c + Vector2(-6.5 * sx, -9.0),
		head_c + Vector2(5.5 * sx, -9.2),
		head_c + Vector2(8.8 * sx, -2.0),
		head_c + Vector2(2.0 * sx, -4.0),
	])
	draw_colored_polygon(hair, Color("#1D2430"))
