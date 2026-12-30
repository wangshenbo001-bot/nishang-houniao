class_name GameSettingsV3
extends RefCounted
## Commercial AAA Settings Schema & Engine Backend (v3.0).
## Persists atomically to user://settings_v3.json with strict validation,
## 5-bus audio mixer, supersampling clarity scale, gameplay/feel flags, and custom keybindings.
## All DisplayServer / window calls are safely guarded for headless test environments.

const DEFAULT_SETTINGS_PATH: String = "user://settings_v3.json"
const SCHEMA_VERSION: int = 3

const DISPLAY_MODES: Array[String] = [
	"windowed",
	"borderless",
	"exclusive_fullscreen",
]

const WINDOW_RESOLUTIONS: Array[String] = [
	"1280x720",
	"1600x900",
	"1920x1080",
	"2560x1440",
	"3840x2160",
]

const CLARITY_SCALES: Array[float] = [0.75, 1.00, 1.25, 1.50]
const PARTICLE_QUALITIES: Array[String] = ["low", "medium", "high", "ultra"]
const FPS_CAPS: Array[int] = [30, 60, 120, 144, 0]
const BATTLE_ANIM_SPEEDS: Array[float] = [1.0, 1.5, 2.0]
const TEXT_SPEEDS: Array[String] = ["normal", "fast", "instant"]
const BATTLE_GRID_MODES: Array[String] = ["smart_hover", "always_visible"]

const BUS_MASTER: StringName = &"Master"
const BUS_BGM: StringName = &"PrologueBgm"
const BUS_SFX: StringName = &"PrologueSfx"
const BUS_VOICE: StringName = &"PrologueVoice"
const BUS_UI: StringName = &"UI"

const DEFAULT_KEYBINDS: Dictionary = {
	"move_up": KEY_W,
	"move_down": KEY_S,
	"move_left": KEY_A,
	"move_right": KEY_D,
	"interact": KEY_E,
	"prosthetic_strike": KEY_F,
	"end_turn": KEY_SPACE,
	"open_armory": KEY_B,
	"open_tech": KEY_K,
	"open_map": KEY_M,
	"open_clues": KEY_TAB,
	"elem_1": KEY_1,
	"elem_2": KEY_2,
	"elem_3": KEY_3,
}

static var _loaded: bool = false
static var _settings_path: String = DEFAULT_SETTINGS_PATH

# 1. Graphics & Clarity
static var display_mode: String = "windowed"
static var window_resolution: String = "1280x720"
static var render_clarity_scale: float = 1.00
static var msaa_2d: int = 2
static var particle_quality: String = "high"
static var bloom_glow: bool = true
static var vsync: bool = true
static var fps_cap: int = 60
static var brightness: float = 1.0

# 2. Audio 5-Bus Mixer
static var master_vol: float = 0.85
static var bgm_vol: float = 0.80
static var sfx_vol: float = 0.85
static var voice_vol: float = 0.90
static var ui_vol: float = 0.80
static var mute_unfocused: bool = false

# 3. Gameplay & Feel
static var battle_anim_speed: float = 1.0
static var screen_shake_scale: float = 1.0
static var hitstop_enabled: bool = true
static var auto_element_shift: bool = true
static var damage_formula_detail: bool = false
static var text_speed: String = "normal"
static var battle_grid_mode: String = "smart_hover"

# 4. Custom Keybindings (action_name -> Key int)
static var keybinds: Dictionary = DEFAULT_KEYBINDS.duplicate(true)


static func reset_defaults() -> void:
	display_mode = "windowed"
	window_resolution = "1280x720"
	render_clarity_scale = 1.00
	msaa_2d = 2
	particle_quality = "high"
	bloom_glow = true
	vsync = true
	fps_cap = 60
	brightness = 1.0

	master_vol = 0.85
	bgm_vol = 0.80
	sfx_vol = 0.85
	voice_vol = 0.90
	ui_vol = 0.80
	mute_unfocused = false

	battle_anim_speed = 1.0
	screen_shake_scale = 1.0
	hitstop_enabled = true
	auto_element_shift = true
	damage_formula_detail = false
	text_speed = "normal"
	battle_grid_mode = "smart_hover"

	keybinds = DEFAULT_KEYBINDS.duplicate(true)


static func reset_keybinds() -> void:
	keybinds = DEFAULT_KEYBINDS.duplicate(true)


static func ensure_loaded(path: String = "") -> void:
	if _loaded and (path == "" or path == _settings_path):
		return
	load_settings(path)


static func to_dict() -> Dictionary:
	return {
		"version": SCHEMA_VERSION,
		"graphics": {
			"display_mode": display_mode,
			"window_resolution": window_resolution,
			"render_clarity_scale": render_clarity_scale,
			"msaa_2d": msaa_2d,
			"particle_quality": particle_quality,
			"bloom_glow": bloom_glow,
			"vsync": vsync,
			"fps_cap": fps_cap,
			"brightness": brightness,
		},
		"audio": {
			"master_vol": master_vol,
			"bgm_vol": bgm_vol,
			"sfx_vol": sfx_vol,
			"voice_vol": voice_vol,
			"ui_vol": ui_vol,
			"mute_unfocused": mute_unfocused,
		},
		"gameplay": {
			"battle_anim_speed": battle_anim_speed,
			"screen_shake_scale": screen_shake_scale,
			"hitstop_enabled": hitstop_enabled,
			"auto_element_shift": auto_element_shift,
			"damage_formula_detail": damage_formula_detail,
			"text_speed": text_speed,
			"battle_grid_mode": battle_grid_mode,
		},
		"keybinds": keybinds.duplicate(true),
	}


static func _snap_float(val: float, allowed: Array[float], fallback: float) -> float:
	var best: float = fallback
	var best_d: float = 99999.0
	for a: float in allowed:
		var d: float = absf(val - a)
		if d < best_d:
			best_d = d
			best = a
	return best


static func _snap_int(val: int, allowed: Array[int], fallback: int) -> int:
	if allowed.has(val):
		return val
	return fallback


static func apply_dict(raw: Dictionary) -> bool:
	reset_defaults()
	if raw.is_empty():
		return false

	var g: Dictionary = raw.get("graphics", {}) as Dictionary if typeof(raw.get("graphics", {})) == TYPE_DICTIONARY else {}
	var dm: String = str(g.get("display_mode", display_mode))
	display_mode = dm if DISPLAY_MODES.has(dm) else "windowed"
	var wr: String = str(g.get("window_resolution", window_resolution))
	window_resolution = wr if WINDOW_RESOLUTIONS.has(wr) else "1280x720"
	render_clarity_scale = _snap_float(float(g.get("render_clarity_scale", 1.00)), CLARITY_SCALES, 1.00)
	msaa_2d = clampi(int(roundf(float(g.get("msaa_2d", 2)))), 0, 3)
	var pq: String = str(g.get("particle_quality", "high"))
	particle_quality = pq if PARTICLE_QUALITIES.has(pq) else "high"
	bloom_glow = bool(g.get("bloom_glow", true))
	vsync = bool(g.get("vsync", true))
	fps_cap = _snap_int(int(roundf(float(g.get("fps_cap", 60)))), FPS_CAPS, 60)
	brightness = clampf(float(g.get("brightness", 1.0)), 0.8, 1.3)

	var a: Dictionary = raw.get("audio", {}) as Dictionary if typeof(raw.get("audio", {})) == TYPE_DICTIONARY else {}
	master_vol = clampf(float(a.get("master_vol", 0.85)), 0.0, 1.0)
	bgm_vol = clampf(float(a.get("bgm_vol", 0.80)), 0.0, 1.0)
	sfx_vol = clampf(float(a.get("sfx_vol", 0.85)), 0.0, 1.0)
	voice_vol = clampf(float(a.get("voice_vol", 0.90)), 0.0, 1.0)
	ui_vol = clampf(float(a.get("ui_vol", 0.80)), 0.0, 1.0)
	mute_unfocused = bool(a.get("mute_unfocused", false))

	var gp: Dictionary = raw.get("gameplay", {}) as Dictionary if typeof(raw.get("gameplay", {})) == TYPE_DICTIONARY else {}
	battle_anim_speed = _snap_float(float(gp.get("battle_anim_speed", 1.0)), BATTLE_ANIM_SPEEDS, 1.0)
	screen_shake_scale = clampf(float(gp.get("screen_shake_scale", 1.0)), 0.0, 1.5)
	hitstop_enabled = bool(gp.get("hitstop_enabled", true))
	auto_element_shift = bool(gp.get("auto_element_shift", true))
	damage_formula_detail = bool(gp.get("damage_formula_detail", false))
	var ts: String = str(gp.get("text_speed", "normal"))
	text_speed = ts if TEXT_SPEEDS.has(ts) else "normal"
	var bgm_mode: String = str(gp.get("battle_grid_mode", "smart_hover"))
	battle_grid_mode = bgm_mode if BATTLE_GRID_MODES.has(bgm_mode) else "smart_hover"

	var kb: Dictionary = raw.get("keybinds", {}) as Dictionary if typeof(raw.get("keybinds", {})) == TYPE_DICTIONARY else {}
	keybinds = DEFAULT_KEYBINDS.duplicate(true)
	for action_k: Variant in DEFAULT_KEYBINDS.keys():
		var act: String = str(action_k)
		if kb.has(act):
			var kc: int = int(roundf(float(kb[act])))
			if kc > 0:
				keybinds[act] = kc
	return true


static func save_settings(path: String = "") -> Error:
	var p: String = path if path != "" else _settings_path
	_settings_path = p
	var tmp_p: String = p + ".tmp"
	var abs_p: String = ProjectSettings.globalize_path(p)
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_p)
	var parent_dir: String = abs_p.get_base_dir()
	if parent_dir != "":
		DirAccess.make_dir_recursive_absolute(parent_dir)
	var f: FileAccess = FileAccess.open(tmp_p, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	var json_str: String = JSON.stringify(to_dict(), "  ")
	if not f.store_string(json_str):
		f.close()
		return ERR_FILE_CANT_WRITE
	f.flush()
	f.close()
	return DirAccess.rename_absolute(abs_tmp, abs_p)


static func load_settings(path: String = "") -> bool:
	var p: String = path if path != "" else _settings_path
	_settings_path = p
	_loaded = true
	reset_defaults()
	if not FileAccess.file_exists(p):
		return false
	var txt: String = FileAccess.get_file_as_string(p)
	var parser: JSON = JSON.new()
	if parser.parse(txt) != OK:
		return false
	if typeof(parser.data) != TYPE_DICTIONARY:
		return false
	return apply_dict(parser.data as Dictionary)


static func parse_resolution(res_str: String = "") -> Vector2i:
	var s: String = res_str if res_str != "" else window_resolution
	var parts: PackedStringArray = s.split("x")
	if parts.size() == 2:
		var w: int = maxi(640, int(parts[0]))
		var h: int = maxi(360, int(parts[1]))
		return Vector2i(w, h)
	return Vector2i(1280, 720)


static func get_particle_scale() -> float:
	match particle_quality:
		"low":
			return 0.35
		"medium":
			return 0.65
		"ultra":
			return 1.35
		_:
			return 1.0


static func get_text_speed_chars_per_sec() -> float:
	match text_speed:
		"fast":
			return 88.0
		"instant":
			return 999.0
		_:
			return 48.0


static func find_key_conflict(action_name: String, keycode: int) -> String:
	for k_var: Variant in keybinds.keys():
		var act: String = str(k_var)
		if act != action_name and int(keybinds[k_var]) == keycode:
			return act
	return ""


static func rebind_key(action_name: String, keycode: int, allow_swap: bool = false) -> Dictionary:
	if not DEFAULT_KEYBINDS.has(action_name):
		return { "ok": false, "reason": "unknown_action" }
	if keycode <= 0:
		return { "ok": false, "reason": "invalid_keycode" }
	var conflict: String = find_key_conflict(action_name, keycode)
	if conflict != "":
		if not allow_swap:
			return { "ok": false, "reason": "key_conflict", "conflict_action": conflict }
		var prev_kc: int = int(keybinds.get(action_name, DEFAULT_KEYBINDS[action_name]))
		keybinds[conflict] = prev_kc
		keybinds[action_name] = keycode
		return { "ok": true, "swapped_with": conflict, "keycode": keycode }
	keybinds[action_name] = keycode
	return { "ok": true, "keycode": keycode }


static func get_keybind(action_name: String) -> int:
	return int(keybinds.get(action_name, DEFAULT_KEYBINDS.get(action_name, 0)))


static func ensure_audio_buses() -> void:
	for bname: StringName in [BUS_BGM, BUS_SFX, BUS_VOICE, BUS_UI]:
		if AudioServer.get_bus_index(bname) == -1:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, BUS_MASTER)


static func _set_bus_gain(bus_name: StringName, slider01: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var s: float = clampf(slider01, 0.0, 1.0)
	var g: float = s * s
	AudioServer.set_bus_mute(idx, s <= 0.001)
	if g > 0.0001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(g))


static func apply_audio() -> void:
	ensure_audio_buses()
	_set_bus_gain(BUS_MASTER, master_vol)
	_set_bus_gain(BUS_BGM, bgm_vol)
	_set_bus_gain(BUS_SFX, sfx_vol)
	_set_bus_gain(BUS_VOICE, voice_vol)
	_set_bus_gain(BUS_UI, ui_vol)
	_set_bus_gain(&"SFX", sfx_vol)


static func apply_graphics(viewport: Viewport = null, win: Window = null, env: Environment = null) -> Dictionary:
	Engine.max_fps = fps_cap
	if viewport != null:
		var msaa_enum: Viewport.MSAA = Viewport.MSAA_DISABLED
		match msaa_2d:
			1:
				msaa_enum = Viewport.MSAA_2X
			2:
				msaa_enum = Viewport.MSAA_4X
			3:
				msaa_enum = Viewport.MSAA_8X
		viewport.msaa_2d = msaa_enum
		viewport.scaling_3d_scale = clampf(render_clarity_scale, 0.75, 1.50)
	if env != null:
		env.glow_enabled = bloom_glow
		env.adjustment_enabled = not is_equal_approx(brightness, 1.0)
		env.adjustment_brightness = brightness
	if DisplayServer.get_name() != "headless" and not OS.has_feature("web") and not OS.has_feature("mobile"):
		var vs_mode: DisplayServer.VSyncMode = DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
		DisplayServer.window_set_vsync_mode(vs_mode)
		if win != null:
			win.content_scale_factor = clampf(render_clarity_scale, 0.75, 1.50)
			match display_mode:
				"borderless":
					DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				"exclusive_fullscreen":
					DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
				_:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
					DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
					var req: Vector2i = parse_resolution()
					var screen: int = win.current_screen
					var usable: Rect2i = DisplayServer.screen_get_usable_rect(screen)
					var s_scale: float = maxf(1.0, DisplayServer.screen_get_scale(screen))
					var target: Vector2i = GameSettings.compute_window_pixel_size(req, s_scale, usable.size, OS.has_feature("macos"))
					win.size = target
					if usable.size.x > 0 and usable.size.y > 0:
						win.position = usable.position + (usable.size - target) / 2
	return {
		"display_mode": display_mode,
		"resolution": parse_resolution(),
		"render_clarity_scale": render_clarity_scale,
		"msaa_2d": msaa_2d,
		"particle_scale": get_particle_scale(),
		"bloom_glow": bloom_glow,
		"fps_cap": fps_cap,
		"brightness": brightness,
	}


static func sync_to_legacy_game_settings() -> void:
	match display_mode:
		"borderless":
			GameSettings.display_mode = GameSettings.DISPLAY_BORDERLESS
		"exclusive_fullscreen":
			GameSettings.display_mode = GameSettings.DISPLAY_EXCLUSIVE
		_:
			GameSettings.display_mode = GameSettings.DISPLAY_WINDOWED
	var res_idx: int = clampi(WINDOW_RESOLUTIONS.find(window_resolution), 0, GameSettings.RESOLUTION_PRESETS.size() - 1)
	GameSettings.resolution_index = res_idx
	GameSettings.quality_preset = clampi(PARTICLE_QUALITIES.find(particle_quality), 0, 3)
	GameSettings.vsync_enabled = vsync
	GameSettings.master_volume = master_vol
	GameSettings.bgm_volume = bgm_vol
	GameSettings.sfx_volume = sfx_vol
	GameSettings.voice_volume = voice_vol
	GameSettings.reduce_shake = screen_shake_scale <= 0.15


static func apply_all(viewport: Viewport = null, win: Window = null, env: Environment = null) -> Dictionary:
	ensure_loaded()
	apply_audio()
	var g_res: Dictionary = apply_graphics(viewport, win, env)
	sync_to_legacy_game_settings()
	return g_res
