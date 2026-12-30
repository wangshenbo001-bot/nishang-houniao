class_name FlipbookVfxPlayer
extends Control
## v3.0 Next-Gen Painted Multi-Frame 2x2 Flipbook + Shader + CPUParticles2D Combat VFX Engine.
## Slices 1024x1024 (2x2 -> 4 frames of 512x512) painted flipbooks at 18-28 FPS scaled by
## GameSettingsV3.battle_anim_speed, drives HDR black-matte removal via vfx_additive_flipbook.gdshader,
## layers expanding vfx_shockwave_distortion.gdshader rings and CPUParticles2D bursts scaled by
## GameSettingsV3.particle_quality. Pre-Wave-3 merge, synthesizes genuine painterly radial
## multi-frame flipbook textures in-memory driven by the exact same additive shader.

const SHADER_FLIPBOOK_PATH: String = "res://assets/shaders/vfx_additive_flipbook.gdshader"
const SHADER_SHOCKWAVE_PATH: String = "res://assets/shaders/vfx_shockwave_distortion.gdshader"
const MAX_OVERCAP_FLIPBOOK_SIZE: float = 480.0
const MAX_STANDARD_FLIPBOOK_SIZE: float = 400.0

const FLIPBOOK_KEYS: Array[String] = [
	"prosthetic",
	"kinetic",
	"thermal",
	"cryo",
	"gravity",
	"electromagnetic",
	"pressure",
	"radiation",
	"biochemical",
	"overcap",
]

static var _flipbook_shader: Shader = null
static var _shockwave_shader: Shader = null
static var _fallback_sheets: Dictionary[String, Texture2D] = {}

var _instances: Array[Dictionary] = []
var _last_key: String = ""
var _played_total: int = 0
var _last_usec: int = 0


func _init() -> void:
	name = "FlipbookVfxPlayer"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	_ensure_shaders()
	_last_usec = Time.get_ticks_usec()


static func _ensure_shaders() -> void:
	if _flipbook_shader == null and ResourceLoader.exists(SHADER_FLIPBOOK_PATH):
		_flipbook_shader = ResourceLoader.load(SHADER_FLIPBOOK_PATH) as Shader
	if _shockwave_shader == null and ResourceLoader.exists(SHADER_SHOCKWAVE_PATH):
		_shockwave_shader = ResourceLoader.load(SHADER_SHOCKWAVE_PATH) as Shader


static func are_shaders_compiled() -> bool:
	_ensure_shaders()
	return _flipbook_shader != null and _shockwave_shader != null


static func get_quadrant_rect(frame_idx: int, sheet_size: Vector2 = Vector2(1024.0, 1024.0)) -> Rect2:
	var f: int = clampi(frame_idx, 0, 3)
	var col: int = f % 2
	var row: int = int(f / 2)
	var cell: Vector2 = sheet_size * 0.5
	return Rect2(Vector2(float(col) * cell.x, float(row) * cell.y), cell)


## Spawns a deterministic peak freeze-frame flipbook (+ optional shockwave ring) for GPU QA captures.
func play_flipbook_frozen(
	vfx_key: String,
	caster_global: Vector2,
	target_global: Vector2,
	freeze_frame_idx: int = 2,
	scale_mult: float = 1.35,
	with_shockwave: bool = true,
	shock_progress: float = 0.42
) -> Dictionary:
	var res: Dictionary = play_flipbook(vfx_key, caster_global, target_global, Color.TRANSPARENT, scale_mult, with_shockwave, 22.0)
	if not _instances.is_empty():
		var inst: Dictionary = _instances[_instances.size() - 1]
		var inst_key: String = str(inst.get("key", vfx_key))
		inst["frozen"] = true
		var fi: int = clampi(freeze_frame_idx, 0, 3)
		var flip_mat: ShaderMaterial = inst.get("flip_mat", null) as ShaderMaterial
		var flip_rect: TextureRect = inst.get("flip_rect", null) as TextureRect
		if flip_mat != null:
			flip_mat.set_shader_parameter("frame_index", fi)
			flip_mat.set_shader_parameter("alpha_mul", 0.78 if inst_key == "overcap" else 0.88)
		if flip_rect != null and is_instance_valid(flip_rect):
			flip_rect.visible = true
			flip_rect.scale = Vector2.ONE
		var beam_mat: ShaderMaterial = inst.get("beam_mat", null) as ShaderMaterial
		var beam_rect: TextureRect = inst.get("beam_rect", null) as TextureRect
		if beam_mat != null:
			beam_mat.set_shader_parameter("frame_index", 1)
			beam_mat.set_shader_parameter("alpha_mul", 0.72 if inst_key == "overcap" else 0.82)
		if beam_rect != null and is_instance_valid(beam_rect):
			beam_rect.visible = true
		var shock_mat: ShaderMaterial = inst.get("shock_mat", null) as ShaderMaterial
		var shock_rect: ColorRect = inst.get("shock_rect", null) as ColorRect
		if shock_mat != null:
			shock_mat.set_shader_parameter("progress", clampf(shock_progress, 0.05, 0.90))
			shock_mat.set_shader_parameter("alpha_mul", 0.76 if inst_key == "overcap" else 0.86)
		if shock_rect != null and is_instance_valid(shock_rect):
			shock_rect.visible = true
	res["frozen"] = true
	res["frame_index"] = clampi(freeze_frame_idx, 0, 3)
	return res


static func get_particle_quality_multiplier() -> float:
	match GameSettingsV3.particle_quality:
		"low":
			return 0.40
		"medium":
			return 0.75
		"ultra":
			return 1.40
		_:
			return 1.00


static func resolve_flipbook_key(style: String, elem: String, card_id: String = "", is_prosthetic: bool = false) -> String:
	if is_prosthetic or card_id.begins_with("uni_arm_") or card_id.begins_with("prosthetic_"):
		return "prosthetic"
	if style == "mythic_timestop_burst" or card_id.begins_with("ult_"):
		return "overcap"
	match style:
		"cryo_frost_spear", "cryo_crystal_shatter", "thermobaric_shock_fracture":
			return "cryo"
		"plasma_ember_flare", "thermobaric_detonation":
			return "thermal"
		"event_horizon_implosion", "orbital_mass_crush", "graviton_aegis_dome":
			return "gravity"
		"arc_chain_overclock":
			return "electromagnetic"
		"pneumatic_jet_surge", "hyperbaric_vacuum_tear":
			return "pressure"
		"gamma_halflife_pulse":
			return "radiation"
		"acid_enzyme_dissolve", "parasitic_siphon_tendril", "bioluminescent_hive_bloom":
			return "biochemical"
		"rail_pierce_streak", "radial_shockwave_scatter", "adaptive_prism_slash", "phase_swap_afterimage":
			return "kinetic"
	if elem in ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]:
		return elem
	return "kinetic"


static func _palette_for_key(vfx_key: String) -> Array[Color]:
	match vfx_key:
		"prosthetic":
			return [Color("#38BDF8"), Color("#FDE047")]
		"thermal":
			return [Color("#FF5A2A"), Color("#FFF3B0")]
		"cryo":
			return [Color("#38E8FF"), Color("#F0FDFF")]
		"gravity":
			return [Color("#A855F7"), Color("#F5D0FE")]
		"electromagnetic":
			return [Color("#60A5FA"), Color("#E0F2FE")]
		"pressure":
			return [Color("#2DD4BF"), Color("#CCFBF1")]
		"radiation":
			return [Color("#84CC16"), Color("#ECFCCB")]
		"biochemical":
			return [Color("#EC4899"), Color("#A7F3D0")]
		"overcap":
			return [Color("#F59E0B"), Color("#E879F9")]
		_:
			return [Color("#38BDF8"), Color("#FFFBEB")]


static func _get_or_synthesize_sheet(vfx_key: String) -> Texture2D:
	var real_tex: Texture2D = ArtRegistry.get_v3_vfx_flipbook(vfx_key)
	if real_tex != null:
		return real_tex
	if _fallback_sheets.has(vfx_key):
		return _fallback_sheets[vfx_key]
	# Synthesize a rich 256x256 (2x2 -> 4 progressive frames of 128x128) radial plasma/lightning
	# spritesheet on pure #000000 matte so vfx_additive_flipbook.gdshader drives genuine HDR VFX!
	var img: Image = Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 1.0))
	var pal: Array[Color] = _palette_for_key(vfx_key)
	var ca: Color = pal[0]
	var cb: Color = pal[1]
	var seed_h: int = absi(vfx_key.hash())
	var spokes: float = float(5 + (seed_h % 6))
	var twist: float = 2.4 if (vfx_key in ["gravity", "pressure", "overcap"]) else 0.7

	for f_idx: int in range(4):
		var ox: int = (f_idx % 2) * 128
		var oy: int = int(f_idx / 2) * 128
		var prog: float = float(f_idx) / 3.0
		var ring_r: float = lerpf(0.16, 0.76, prog)
		var core_r: float = lerpf(0.30, 0.10, prog)
		for py: int in range(128):
			var ny: float = (float(py) + 0.5) / 64.0 - 1.0
			for px: int in range(128):
				var nx: float = (float(px) + 0.5) / 64.0 - 1.0
				var r: float = sqrt(nx * nx + ny * ny)
				if r >= 0.98:
					continue
				var ang: float = atan2(ny, nx)
				var core: float = exp(-pow(r / maxf(0.05, core_r), 2.0))
				var ring: float = exp(-pow((r - ring_r) / 0.12, 2.0))
				var wave: float = pow(0.5 + 0.5 * sin(ang * spokes + r * twist * 4.0 + prog * 3.14), 3.0)
				var flare: float = wave * exp(-r * 2.1) * (1.15 - prog * 0.35)
				var edge_fade: float = clampf(1.0 - smoothstep(0.76, 0.98, r), 0.0, 1.0)
				var lum: float = clampf((core * 1.15 + ring * 0.95 + flare * 0.85) * edge_fade, 0.0, 1.0)
				if lum <= 0.02:
					continue
				var mix_c: Color = ca.lerp(cb, clampf(core * 0.85 + ring * 0.35, 0.0, 1.0))
				img.set_pixel(ox + px, oy + py, Color(
					clampf(mix_c.r * lum, 0.0, 1.0),
					clampf(mix_c.g * lum, 0.0, 1.0),
					clampf(mix_c.b * lum, 0.0, 1.0),
					1.0
				))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_fallback_sheets[vfx_key] = tex
	return tex


static func clear_fallback_cache() -> void:
	_fallback_sheets.clear()


func get_active_count() -> int:
	return _instances.size()


func get_last_flipbook_key() -> String:
	return _last_key


func get_played_total() -> int:
	return _played_total


func clear_all() -> void:
	for inst: Dictionary in _instances:
		for n_key: String in ["flip_rect", "beam_rect", "shock_rect", "particles"]:
			var n: Node = inst.get(n_key, null) as Node
			if n != null and is_instance_valid(n):
				n.queue_free()
	_instances.clear()


## Spawns a multi-layered painted flipbook impact + directional beam + shockwave + CPUParticles2D burst.
func play_flipbook(
	vfx_key: String,
	caster_global: Vector2,
	target_global: Vector2,
	tint_override: Color = Color.TRANSPARENT,
	scale_mult: float = 1.0,
	with_shockwave: bool = false,
	fps_base: float = 22.0
) -> Dictionary:
	_ensure_shaders()
	var key: String = vfx_key if FLIPBOOK_KEYS.has(vfx_key) else "kinetic"
	var tex: Texture2D = _get_or_synthesize_sheet(key)
	var pal: Array[Color] = _palette_for_key(key)
	var tint_c: Color = tint_override if tint_override.a > 0.05 else pal[0]
	var core_c: Color = pal[1]
	var spd: float = clampf(GameSettingsV3.battle_anim_speed, 0.5, 3.0)
	var fps: float = clampf(fps_base, 18.0, 28.0) * spd
	var dur: float = clampf(4.0 / maxf(8.0, fps) * (1.45 if key == "overcap" else 1.20), 0.18, 0.95)

	var a_local: Vector2 = caster_global - global_position
	var b_local: Vector2 = target_global - global_position
	var max_sz: float = MAX_OVERCAP_FLIPBOOK_SIZE if key == "overcap" else MAX_STANDARD_FLIPBOOK_SIZE
	var raw_sz: float = (312.0 if key == "overcap" else (240.0 if key == "prosthetic" else 196.0)) * clampf(scale_mult, 0.65, 2.2)
	var base_sz: float = minf(raw_sz, max_sz)

	# 1. Primary 2x2 Flipbook Sprite with HDR Additive Luminance-Glow Shader
	var flip_rect: TextureRect = TextureRect.new()
	flip_rect.name = "Flipbook_%s_%d" % [key, _played_total]
	flip_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flip_rect.texture = tex
	flip_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flip_rect.stretch_mode = TextureRect.STRETCH_SCALE
	flip_rect.size = Vector2(base_sz, base_sz)
	flip_rect.position = b_local - flip_rect.size * 0.5
	flip_rect.pivot_offset = flip_rect.size * 0.5
	var flip_mat: ShaderMaterial = null
	if _flipbook_shader != null:
		flip_mat = ShaderMaterial.new()
		flip_mat.shader = _flipbook_shader
		flip_mat.set_shader_parameter("cols", 2)
		flip_mat.set_shader_parameter("rows", 2)
		flip_mat.set_shader_parameter("frame_index", 0)
		flip_mat.set_shader_parameter("tint_color", tint_c)
		flip_mat.set_shader_parameter("core_color", core_c)
		flip_mat.set_shader_parameter("intensity", 1.32 if key == "overcap" else (1.55 if key == "prosthetic" else 1.42))
		flip_mat.set_shader_parameter("alpha_mul", 0.82 if key == "overcap" else 0.94)
		flip_mat.set_shader_parameter("pulse_phase", float(_played_total) * 1.13)
		flip_rect.material = flip_mat
	add_child(flip_rect)

	# 2. Directional sweep beam from 417's right mechanical arm to target tile
	var beam_rect: TextureRect = null
	var beam_mat: ShaderMaterial = null
	var dist_ab: float = a_local.distance_to(b_local)
	if dist_ab > 36.0 and key != "gravity":
		beam_rect = TextureRect.new()
		beam_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		beam_rect.texture = tex
		beam_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		beam_rect.stretch_mode = TextureRect.STRETCH_SCALE
		var beam_h: float = clampf(base_sz * 0.36, 56.0, 112.0)
		beam_rect.size = Vector2(dist_ab + 36.0, beam_h)
		beam_rect.pivot_offset = Vector2(0.0, beam_h * 0.5)
		beam_rect.position = a_local - Vector2(0.0, beam_h * 0.5)
		beam_rect.rotation = (b_local - a_local).angle()
		if _flipbook_shader != null:
			beam_mat = ShaderMaterial.new()
			beam_mat.shader = _flipbook_shader
			beam_mat.set_shader_parameter("cols", 2)
			beam_mat.set_shader_parameter("rows", 2)
			beam_mat.set_shader_parameter("frame_index", 1)
			beam_mat.set_shader_parameter("tint_color", tint_c)
			beam_mat.set_shader_parameter("core_color", core_c)
			beam_mat.set_shader_parameter("intensity", 1.25)
			beam_mat.set_shader_parameter("alpha_mul", 0.78)
			beam_rect.material = beam_mat
		add_child(beam_rect)

	# 3. Expanding radial shockwave distortion ring (heavy hits / Prosthetic Cannon / Overcap)
	var shock_rect: ColorRect = null
	var shock_mat: ShaderMaterial = null
	if with_shockwave or key == "prosthetic" or key == "overcap":
		shock_rect = ColorRect.new()
		shock_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shock_rect.color = Color.WHITE
		var sh_cap: float = 520.0 if key == "overcap" else 460.0
		var sh_sz: float = minf(base_sz * (1.24 if key == "overcap" else 1.28), sh_cap)
		shock_rect.size = Vector2(sh_sz, sh_sz)
		shock_rect.position = b_local - shock_rect.size * 0.5
		if _shockwave_shader != null:
			shock_mat = ShaderMaterial.new()
			shock_mat.shader = _shockwave_shader
			shock_mat.set_shader_parameter("progress", 0.0)
			shock_mat.set_shader_parameter("ring_color", tint_c)
			shock_mat.set_shader_parameter("core_color", core_c)
			shock_mat.set_shader_parameter("ring_width", 0.14 if key == "overcap" else 0.11)
			shock_mat.set_shader_parameter("alpha_mul", 0.80 if key == "overcap" else 0.90)
			shock_rect.material = shock_mat
		add_child(shock_rect)

	# 4. High-velocity CPUParticles2D burst scaled by GameSettingsV3.particle_quality
	var particles: CPUParticles2D = null
	var p_mult: float = get_particle_quality_multiplier()
	var base_amt: int = 34 if key == "overcap" else (24 if key == "prosthetic" else 16)
	var final_amt: int = maxi(4, int(roundf(float(base_amt) * p_mult)))
	particles = CPUParticles2D.new()
	particles.position = b_local
	particles.one_shot = true
	particles.explosiveness = 0.88
	particles.lifetime = clampf(dur * 1.15, 0.22, 0.85)
	particles.amount = final_amt
	particles.direction = (b_local - a_local).normalized() if dist_ab > 8.0 else Vector2.RIGHT
	particles.spread = 180.0 if (key == "overcap" or key == "gravity") else 95.0
	particles.initial_velocity_min = 140.0 * spd
	particles.initial_velocity_max = (420.0 if key == "overcap" else 310.0) * spd
	particles.gravity = Vector2(0.0, 220.0) if key != "gravity" else Vector2.ZERO
	particles.scale_amount_min = 2.4
	particles.scale_amount_max = 6.2 if key == "overcap" else 4.6
	particles.color = core_c.lerp(tint_c, 0.45)
	var cmat: CanvasItemMaterial = CanvasItemMaterial.new()
	cmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	particles.material = cmat
	add_child(particles)
	if DisplayServer.get_name() != "headless":
		particles.emitting = true

	var inst: Dictionary = {
		"key": key,
		"t": 0.0,
		"dur": dur,
		"fps": fps,
		"flip_rect": flip_rect,
		"flip_mat": flip_mat,
		"beam_rect": beam_rect,
		"beam_mat": beam_mat,
		"shock_rect": shock_rect,
		"shock_mat": shock_mat,
		"particles": particles,
	}
	_instances.append(inst)
	while _instances.size() > 24:
		var old: Dictionary = _instances.pop_front() as Dictionary
		for nk: String in ["flip_rect", "beam_rect", "shock_rect", "particles"]:
			var old_n: Node = old.get(nk, null) as Node
			if old_n != null and is_instance_valid(old_n):
				old_n.queue_free()

	_last_key = key
	_played_total += 1
	return {
		"key": key,
		"using_painted_png": ArtRegistry.get_v3_vfx_flipbook(key) != null,
		"rendered_size": base_sz,
		"particle_count": final_amt,
		"fps": fps,
		"has_shockwave": shock_rect != null,
		"shader_ready": flip_mat != null,
	}


func step_for_test(dt: float) -> void:
	_advance_instances(dt)


func _process(_delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var now: int = Time.get_ticks_usec()
	var dt: float = clampf(float(now - _last_usec) / 1000000.0, 0.0, 0.05) if _last_usec > 0 else 0.016
	_last_usec = now
	if not _instances.is_empty():
		_advance_instances(dt)


func _advance_instances(dt: float) -> void:
	for i: int in range(_instances.size() - 1, -1, -1):
		var inst: Dictionary = _instances[i]
		if bool(inst.get("frozen", false)):
			continue
		var nt: float = float(inst["t"]) + dt
		var dur: float = maxf(0.05, float(inst["dur"]))
		if nt >= dur + 0.18:
			for nk: String in ["flip_rect", "beam_rect", "shock_rect", "particles"]:
				var n: Node = inst.get(nk, null) as Node
				if n != null and is_instance_valid(n):
					n.queue_free()
			_instances.remove_at(i)
			continue
		inst["t"] = nt
		var u: float = clampf(nt / dur, 0.0, 1.0)
		var frame_idx: int = clampi(int(floor(u * 4.0)), 0, 3)
		var fade_a: float = clampf(1.0 - smoothstep(0.72, 1.0, u), 0.0, 1.0)

		var flip_mat: ShaderMaterial = inst.get("flip_mat", null) as ShaderMaterial
		var flip_rect: TextureRect = inst.get("flip_rect", null) as TextureRect
		if flip_mat != null:
			flip_mat.set_shader_parameter("frame_index", frame_idx)
			flip_mat.set_shader_parameter("alpha_mul", fade_a * (0.82 if str(inst.get("key", "")) == "overcap" else 0.94))
		if flip_rect != null and is_instance_valid(flip_rect):
			var sc: float = lerpf(0.84, 1.0, u)
			flip_rect.scale = Vector2(sc, sc)
			flip_rect.visible = (u < 1.0)

		var beam_mat: ShaderMaterial = inst.get("beam_mat", null) as ShaderMaterial
		var beam_rect: TextureRect = inst.get("beam_rect", null) as TextureRect
		if beam_mat != null:
			var bu: float = clampf(u * 1.8, 0.0, 1.0)
			beam_mat.set_shader_parameter("frame_index", clampi(int(floor(bu * 4.0)), 0, 3))
			beam_mat.set_shader_parameter("alpha_mul", maxf(0.0, 1.0 - bu) * 0.85)
		if beam_rect != null and is_instance_valid(beam_rect):
			beam_rect.visible = (u < 0.62)

		var shock_mat: ShaderMaterial = inst.get("shock_mat", null) as ShaderMaterial
		var shock_rect: ColorRect = inst.get("shock_rect", null) as ColorRect
		if shock_mat != null:
			shock_mat.set_shader_parameter("progress", u)
			shock_mat.set_shader_parameter("alpha_mul", 1.0 - u * u)
		if shock_rect != null and is_instance_valid(shock_rect):
			shock_rect.visible = (u < 1.0)
