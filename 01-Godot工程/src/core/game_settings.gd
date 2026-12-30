class_name GameSettings
extends RefCounted

## 统一设置管理器：显示模式 / 分辨率 / 画质预设 / VSync / FPS 上限 / 音频总线 / 体验与无障碍。
## 持久化到 user://settings.cfg；所有 DisplayServer 窗口/VSync 调用均保护 headless 环境。

const DEFAULT_SETTINGS_PATH: String = "user://settings.cfg"

const DISPLAY_WINDOWED: int = 0
const DISPLAY_BORDERLESS: int = 1
const DISPLAY_EXCLUSIVE: int = 2

const DISPLAY_MODE_LABELS: Array[String] = [
	"窗口化",
	"无边框全屏",
	"独占全屏",
]

const RESOLUTION_PRESETS: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
]

const RESOLUTION_LABELS: Array[String] = [
	"1280 × 720",
	"1600 × 900",
	"1920 × 1080",
	"2560 × 1440",
]

const QUALITY_LOW: int = 0
const QUALITY_MEDIUM: int = 1
const QUALITY_HIGH: int = 2
const QUALITY_ULTRA: int = 3

const QUALITY_LABELS: Array[String] = [
	"低",
	"中",
	"高",
	"极致",
]

const FPS_CAP_VALUES: Array[int] = [30, 60, 120, 0]
const FPS_CAP_LABELS: Array[String] = [
	"30 FPS",
	"60 FPS",
	"120 FPS",
	"无限制",
]

const TEXT_SPEED_RATES: Array[float] = [28.0, 48.0, 88.0, 999.0]
const TEXT_SPEED_LABELS: Array[String] = [
	"慢（28 字/秒）",
	"中（48 字/秒）",
	"快（88 字/秒）",
	"瞬显",
]

const BUS_VOICE: StringName = &"PrologueVoice"
const BUS_BGM: StringName = &"PrologueBgm"
const BUS_SFX: StringName = &"PrologueSfx"
const BUS_AMB: StringName = &"PrologueAmb"

static var _loaded: bool = false
static var _has_saved_file: bool = false
static var _settings_path: String = DEFAULT_SETTINGS_PATH

static var display_mode: int = DISPLAY_WINDOWED
static var resolution_index: int = 0
static var quality_preset: int = QUALITY_HIGH
static var vsync_enabled: bool = true
static var fps_cap_index: int = 1 # 60 FPS

static var master_volume: float = 0.85
static var bgm_volume: float = 0.80
static var sfx_volume: float = 0.85
static var voice_volume: float = 0.90
static var ambience_volume: float = 0.60
static var muted: bool = false

static var text_speed_index: int = 1
static var arrow_enabled: bool = true
static var reduce_shake: bool = false
static var reduce_flash: bool = false


static func reset_to_defaults() -> void:
	display_mode = DISPLAY_WINDOWED
	resolution_index = 0
	quality_preset = QUALITY_HIGH
	vsync_enabled = true
	fps_cap_index = 1
	master_volume = 0.85
	bgm_volume = 0.80
	sfx_volume = 0.85
	voice_volume = 0.90
	ambience_volume = 0.60
	muted = false
	text_speed_index = 1
	arrow_enabled = true
	reduce_shake = false
	reduce_flash = false


static func has_saved_settings(path: String = "") -> bool:
	var p: String = path if path != "" else _settings_path
	return FileAccess.file_exists(p)


static func ensure_loaded(path: String = "") -> void:
	if _loaded and (path == "" or path == _settings_path):
		return
	load_settings(path)


static func load_settings(path: String = "") -> bool:
	var p: String = path if path != "" else _settings_path
	_settings_path = p
	_loaded = true
	reset_to_defaults()
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(p)
	if err != OK:
		_has_saved_file = false
		return false
	_has_saved_file = true
	display_mode = clampi(int(cfg.get_value("display", "mode", DISPLAY_WINDOWED)), DISPLAY_WINDOWED, DISPLAY_EXCLUSIVE)
	resolution_index = clampi(int(cfg.get_value("display", "resolution_index", 0)), 0, RESOLUTION_PRESETS.size() - 1)
	quality_preset = clampi(int(cfg.get_value("graphics", "quality_preset", QUALITY_HIGH)), QUALITY_LOW, QUALITY_ULTRA)
	vsync_enabled = bool(cfg.get_value("graphics", "vsync", true))
	fps_cap_index = clampi(int(cfg.get_value("graphics", "fps_cap_index", 1)), 0, FPS_CAP_VALUES.size() - 1)

	master_volume = clampf(float(cfg.get_value("audio", "master", 0.85)), 0.0, 1.0)
	bgm_volume = clampf(float(cfg.get_value("audio", "bgm", 0.80)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx", 0.85)), 0.0, 1.0)
	voice_volume = clampf(float(cfg.get_value("audio", "voice", 0.90)), 0.0, 1.0)
	ambience_volume = clampf(float(cfg.get_value("audio", "ambience", 0.60)), 0.0, 1.0)
	muted = bool(cfg.get_value("audio", "muted", false))

	text_speed_index = clampi(int(cfg.get_value("gameplay", "text_speed_index", 1)), 0, TEXT_SPEED_RATES.size() - 1)
	arrow_enabled = bool(cfg.get_value("gameplay", "arrow_enabled", true))
	reduce_shake = bool(cfg.get_value("accessibility", "reduce_shake", false))
	reduce_flash = bool(cfg.get_value("accessibility", "reduce_flash", false))
	return true


static func save_settings(path: String = "") -> Error:
	var p: String = path if path != "" else _settings_path
	_settings_path = p
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("display", "mode", display_mode)
	cfg.set_value("display", "resolution_index", resolution_index)
	cfg.set_value("graphics", "quality_preset", quality_preset)
	cfg.set_value("graphics", "vsync", vsync_enabled)
	cfg.set_value("graphics", "fps_cap_index", fps_cap_index)

	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "bgm", bgm_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "voice", voice_volume)
	cfg.set_value("audio", "ambience", ambience_volume)
	cfg.set_value("audio", "muted", muted)

	cfg.set_value("gameplay", "text_speed_index", text_speed_index)
	cfg.set_value("gameplay", "arrow_enabled", arrow_enabled)
	cfg.set_value("accessibility", "reduce_shake", reduce_shake)
	cfg.set_value("accessibility", "reduce_flash", reduce_flash)
	var err: Error = cfg.save(p)
	if err == OK:
		_has_saved_file = true
	return err


static func get_resolution_vector(idx: int = -1) -> Vector2i:
	var i: int = clampi(idx if idx >= 0 else resolution_index, 0, RESOLUTION_PRESETS.size() - 1)
	return RESOLUTION_PRESETS[i]


static func get_fps_cap_value(idx: int = -1) -> int:
	var i: int = clampi(idx if idx >= 0 else fps_cap_index, 0, FPS_CAP_VALUES.size() - 1)
	return FPS_CAP_VALUES[i]


static func get_text_speed_rate(idx: int = -1) -> float:
	var i: int = clampi(idx if idx >= 0 else text_speed_index, 0, TEXT_SPEED_RATES.size() - 1)
	return TEXT_SPEED_RATES[i]


static func get_quality_profile(preset: int = -1) -> Dictionary:
	var q: int = clampi(preset if preset >= 0 else quality_preset, QUALITY_LOW, QUALITY_ULTRA)
	match q:
		QUALITY_LOW:
			return {
				"id": "low",
				"label": "低",
				"msaa_2d": Viewport.MSAA_DISABLED,
				"vfx_particle_scale": 0.35,
				"glow_enabled": false,
				"glow_scale": 0.0,
				"atmosphere_enabled": false,
				"summary": "关闭抗锯齿与辉光，精简粒子，优先流畅",
			}
		QUALITY_MEDIUM:
			return {
				"id": "medium",
				"label": "中",
				"msaa_2d": Viewport.MSAA_2X,
				"vfx_particle_scale": 0.65,
				"glow_enabled": true,
				"glow_scale": 0.65,
				"atmosphere_enabled": true,
				"summary": "2× 抗锯齿 · 适中粒子与环境光效",
			}
		QUALITY_ULTRA:
			return {
				"id": "ultra",
				"label": "极致",
				"msaa_2d": Viewport.MSAA_8X,
				"vfx_particle_scale": 1.35,
				"glow_enabled": true,
				"glow_scale": 1.30,
				"atmosphere_enabled": true,
				"summary": "8× 抗锯齿 · 全特效粒子与高动态辉光",
			}
		_:
			return {
				"id": "high",
				"label": "高",
				"msaa_2d": Viewport.MSAA_4X,
				"vfx_particle_scale": 1.0,
				"glow_enabled": true,
				"glow_scale": 1.0,
				"atmosphere_enabled": true,
				"summary": "4× 抗锯齿 · 标准粒子与完整大气表现",
			}


static func get_vfx_particle_scale() -> float:
	return float(get_quality_profile().get("vfx_particle_scale", 1.0))


static func is_atmosphere_enabled() -> bool:
	return bool(get_quality_profile().get("atmosphere_enabled", true))


static func ensure_audio_buses() -> void:
	for bname: StringName in [BUS_BGM, BUS_AMB, BUS_SFX, BUS_VOICE]:
		if AudioServer.get_bus_index(bname) == -1:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, &"Master")


static func _set_bus_gain(bus_name: StringName, slider01: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var s: float = clampf(slider01, 0.0, 1.0)
	var g: float = s * s
	AudioServer.set_bus_mute(idx, muted or s <= 0.001)
	if g > 0.0001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(g))


static func apply_audio_buses(prologue_audio: PrologueAudio = null, battle_sfx: SfxSynth = null) -> void:
	ensure_audio_buses()
	_set_bus_gain(&"Master", master_volume)
	_set_bus_gain(BUS_BGM, bgm_volume)
	_set_bus_gain(BUS_SFX, sfx_volume)
	_set_bus_gain(BUS_VOICE, voice_volume)
	_set_bus_gain(BUS_AMB, ambience_volume)
	_set_bus_gain(&"SFX", sfx_volume)
	_set_bus_gain(&"UI", sfx_volume * 0.88)
	_set_bus_gain(&"Ambience", ambience_volume)

	if prologue_audio != null:
		prologue_audio.master_volume = master_volume
		prologue_audio.bgm_volume = bgm_volume
		prologue_audio.sfx_volume = sfx_volume
		prologue_audio.ambience_volume = ambience_volume
		prologue_audio.muted = muted
		prologue_audio._apply_bus_volumes()
	if battle_sfx != null:
		battle_sfx.muted = muted
		battle_sfx.set_bus_slider(&"Master", master_volume)
		battle_sfx.set_bus_slider(&"SFX", sfx_volume)
		battle_sfx.set_bus_slider(&"UI", sfx_volume * 0.88)
		battle_sfx.set_bus_slider(&"Ambience", ambience_volume)


static func apply_fps_and_vsync() -> void:
	Engine.max_fps = get_fps_cap_value()
	if DisplayServer.get_name() == "headless":
		return
	var vs_mode: DisplayServer.VSyncMode = DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(vs_mode)


static func apply_quality(viewport: Viewport = null, env: Environment = null) -> Dictionary:
	var prof: Dictionary = get_quality_profile()
	if viewport != null:
		viewport.msaa_2d = int(prof["msaa_2d"]) as Viewport.MSAA
	if env != null:
		var glow_on: bool = bool(prof["glow_enabled"])
		var g_scale: float = float(prof["glow_scale"])
		env.glow_enabled = glow_on
		env.glow_intensity = 0.36 * g_scale
		env.glow_bloom = 0.08 * g_scale
	return prof


static func clamp_windowed_size(requested: Vector2i, usable: Rect2i) -> Vector2i:
	if usable.size.x <= 0 or usable.size.y <= 0:
		return requested
	var max_w: int = maxi(640, usable.size.x)
	var max_h: int = maxi(360, usable.size.y)
	if requested.x <= max_w and requested.y <= max_h:
		return requested
	var scale: float = minf(float(max_w) / float(maxi(1, requested.x)), float(max_h) / float(maxi(1, requested.y)))
	return Vector2i(maxi(640, int(floor(float(requested.x) * scale))), maxi(360, int(floor(float(requested.y) * scale))))


static func compute_window_pixel_size(
	logical_size: Vector2i,
	screen_scale: float,
	usable_size: Vector2i,
	is_macos: bool
) -> Vector2i:
	var req_w: int = maxi(1, logical_size.x)
	var req_h: int = maxi(1, logical_size.y)
	var factor: float = screen_scale if (is_macos and screen_scale > 1.0) else 1.0
	var scaled_w: int = maxi(1, roundi(float(req_w) * factor))
	var scaled_h: int = maxi(1, roundi(float(req_h) * factor))
	if usable_size.x <= 0 or usable_size.y <= 0:
		return Vector2i(scaled_w, scaled_h)
	if scaled_w <= usable_size.x and scaled_h <= usable_size.y:
		return Vector2i(scaled_w, scaled_h)
	var k: float = minf(float(usable_size.x) / float(scaled_w), float(usable_size.y) / float(scaled_h))
	return Vector2i(
		clampi(int(floor(float(scaled_w) * k)), 1, usable_size.x),
		clampi(int(floor(float(scaled_h) * k)), 1, usable_size.y)
	)


static func apply_display(win: Window = null) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if OS.has_feature("web") or OS.has_feature("mobile"):
		return
	if win == null:
		return
	match display_mode:
		DISPLAY_BORDERLESS:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		DISPLAY_EXCLUSIVE:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			var screen: int = win.current_screen
			var usable: Rect2i = DisplayServer.screen_get_usable_rect(screen)
			var screen_scale: float = maxf(1.0, DisplayServer.screen_get_scale(screen))
			var is_macos: bool = OS.has_feature("macos")
			var req: Vector2i = get_resolution_vector()
			var target: Vector2i = compute_window_pixel_size(req, screen_scale, usable.size, is_macos)
			win.size = target
			if usable.size.x > 0 and usable.size.y > 0:
				win.position = usable.position + (usable.size - target) / 2


static func apply_all(
	viewport: Viewport = null,
	win: Window = null,
	env: Environment = null,
	prologue_audio: PrologueAudio = null,
	battle_sfx: SfxSynth = null,
	respect_cmdline_window: bool = false
) -> void:
	ensure_loaded()
	apply_fps_and_vsync()
	apply_quality(viewport, env)
	apply_audio_buses(prologue_audio, battle_sfx)
	if respect_cmdline_window:
		for a: String in OS.get_cmdline_args():
			if a == "--resolution" or a.begins_with("--resolution=") or a == "--fullscreen" or a == "-f" or a == "--maximized" or a == "-m":
				return
		if not _has_saved_file and display_mode == DISPLAY_WINDOWED and resolution_index == 0:
			WindowFit.fit_main_window(win)
			return
	apply_display(win)


static func toggle_fullscreen(win: Window = null) -> int:
	ensure_loaded()
	if display_mode == DISPLAY_WINDOWED:
		display_mode = DISPLAY_BORDERLESS
	else:
		display_mode = DISPLAY_WINDOWED
	apply_display(win)
	save_settings()
	return display_mode


static func is_fullscreen_toggle_event(ev: InputEvent) -> bool:
	if not (ev is InputEventKey):
		return false
	var ke: InputEventKey = ev as InputEventKey
	if not ke.pressed or ke.echo:
		return false
	if ke.keycode == KEY_F11:
		return true
	if (ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER) and ke.alt_pressed:
		return true
	return false


static func to_snapshot() -> Dictionary:
	return {
		"display_mode": display_mode,
		"resolution_index": resolution_index,
		"resolution": get_resolution_vector(),
		"quality_preset": quality_preset,
		"vsync_enabled": vsync_enabled,
		"fps_cap_index": fps_cap_index,
		"fps_cap": get_fps_cap_value(),
		"master_volume": master_volume,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"voice_volume": voice_volume,
		"ambience_volume": ambience_volume,
		"muted": muted,
		"text_speed_index": text_speed_index,
		"arrow_enabled": arrow_enabled,
		"reduce_shake": reduce_shake,
		"reduce_flash": reduce_flash,
	}
