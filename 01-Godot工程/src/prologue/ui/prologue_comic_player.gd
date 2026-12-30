class_name PrologueComicPlayer
extends Control

## 可复用的动态漫播放器。
## 数据格式（JSON）：{ id, title, subtitle, bm, scenes: [{ bg, lines: [{ text, voice, hold }] }] }
## 一个场景一行字幕；切换场景时背景叠化 + 缓慢推拉/平移，字幕淡入。
## 推进完全由 _process 驱动，不使用 await，因此 stop() 可以随时中断。
## 注意：stop() 不会自动隐藏节点，也不会发 finished；显示/隐藏由调用方控制。

signal finished

const DEFAULT_HOLD: float = 0.2
const BG_FADE_TIME: float = 0.55
const TITLE_FADE_TIME: float = 0.8
const BGM_FADE_IN_TIME: float = 0.8
const BGM_FADE_OUT_TIME: float = 0.45
const BGM_VOLUME_DB: float = -18.0
const BGM_SILENCE_DB: float = -50.0
const HEADLESS_STEP_TIME: float = 0.02
const READ_BASE_SECONDS: float = 0.6
const READ_SECONDS_PER_CHAR: float = 0.11
const MAX_READ_SECONDS: float = 9.0
const MIN_SHOT_SECONDS: float = 2.5
const MAX_SHOT_SECONDS: float = 16.0
const SHOT_MIN_ZOOM: float = 1.06
const PAN_SAFETY: float = 0.85
const HINT_TEXT: String = "点击 / 空格：继续"

const COLOR_TEXT: Color = Color("#F5F0E4")
const COLOR_TITLE: Color = Color("#F8F4E9")
const COLOR_SUBTITLE_TAG: Color = Color("#E4BD77")
const COLOR_HINT: Color = Color("#D9DEE8")
const COLOR_OUTLINE: Color = Color(0.012, 0.016, 0.026, 0.96)

# 每个场景的镜头参数。zoom 永远 >= 1.06，平移量被限制在放大余量内，绝不会露黑边。
const SHOT_PRESETS: Array[Dictionary] = [
	{"zoom_from": 1.09, "zoom_to": 1.15, "pan_from": Vector2(-0.45, -0.15), "pan_to": Vector2(0.35, 0.10)},
	{"zoom_from": 1.16, "zoom_to": 1.09, "pan_from": Vector2(0.35, 0.10), "pan_to": Vector2(-0.35, -0.05)},
	{"zoom_from": 1.10, "zoom_to": 1.14, "pan_from": Vector2(0.45, 0.05), "pan_to": Vector2(-0.30, -0.10)},
	{"zoom_from": 1.14, "zoom_to": 1.09, "pan_from": Vector2(-0.40, 0.15), "pan_to": Vector2(0.40, -0.10)},
	{"zoom_from": 1.08, "zoom_to": 1.14, "pan_from": Vector2(0.0, 0.35), "pan_to": Vector2(0.15, -0.30)},
	{"zoom_from": 1.14, "zoom_to": 1.08, "pan_from": Vector2(-0.20, -0.30), "pan_to": Vector2(0.25, 0.30)},
	{"zoom_from": 1.09, "zoom_to": 1.15, "pan_from": Vector2(0.30, -0.30), "pan_to": Vector2(-0.35, 0.25)},
	{"zoom_from": 1.15, "zoom_to": 1.10, "pan_from": Vector2(-0.30, 0.30), "pan_to": Vector2(0.35, -0.25)},
]

var _built: bool = false
var _playing: bool = false
var _finishing: bool = false
var _is_headless: bool = false

var _data: Dictionary = {}
var _scenes: Array[Dictionary] = []
var _current_lines: Array[Dictionary] = []
var _scene_index: int = 0
var _line_index: int = 0
var _shot: Dictionary = {}
var _shot_elapsed: float = 0.0
var _shot_duration: float = 6.0

var _headless_remaining: float = 0.0
var _current_hold: float = 0.0
var _current_text: String = ""
var _hold_remaining: float = 0.0
var _voice_active: bool = false
var _voice_finished: bool = true
var _voice_clock: float = 0.0
var _voice_length: float = 0.0
var _finish_elapsed: float = 0.0
var _bgm_gain: float = 0.0

var _bg_alpha: float = 0.0
var _bg_front_tint: Color = Color.WHITE
var _title_alpha: float = 0.0
var _ui_time: float = 0.0

var _tex_cache: Dictionary = {}
var _stream_cache: Dictionary = {}

var _bg_clip: Control = null
var _bg_a: TextureRect = null
var _bg_b: TextureRect = null
var _bg_front: TextureRect = null
var _bg_back: TextureRect = null
var _shade: TextureRect = null
var _subtitle_label: Label = null
var _title_box: VBoxContainer = null
var _title_label: Label = null
var _subtitle_tag_label: Label = null
var _hint_label: Label = null
var _voice_player: AudioStreamPlayer = null
var _bgm_player: AudioStreamPlayer = null
var _font_regular: Font = null
var _font_bold: Font = null


func _ready() -> void:
	_ensure_built()
	visible = _playing


func _exit_tree() -> void:
	_playing = false
	_stop_audio()


func _process(delta: float) -> void:
	if not _playing:
		return
	_ui_time += delta
	_update_fades(delta)
	_update_hint()
	_update_bgm(delta)

	if _finishing:
		_finish_elapsed += delta
		if _finish_elapsed >= BGM_FADE_OUT_TIME:
			_finish_playback()
		return

	_shot_elapsed += delta
	_apply_shot()

	if _is_headless:
		_headless_remaining -= delta
		if _headless_remaining <= 0.0:
			_advance_line()
		return

	if _voice_active:
		_voice_clock += delta
		# 字幕/切句节奏始终以音频流长度为准，不依赖 AudioStreamPlayer.playing：
		# 没有声卡或驱动异常时 playing 可能立刻变 false，按流长度计时能保证每句走满；
		# 句间等待只由 JSON 的小 hold 决定，不再用“文本阅读时长”兜底，避免凭空多出静默。
		if _voice_clock >= _voice_length + 0.05:
			_on_voice_finished()
	else:
		_hold_remaining -= delta
		if _hold_remaining <= 0.0:
			_advance_line()


func _input(event: InputEvent) -> void:
	if not _playing or _finishing:
		return
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			skip_current()
		return
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		if key_event.keycode == KEY_SPACE or key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			skip_current()
		# ESC 不处理，交给游戏自身的暂停/返回逻辑。


## 播放一份动态漫数据；重复调用会先停止当前播放。
func play_data(data_path: String) -> void:
	_ensure_built()
	stop()

	var parsed: Dictionary = _read_data(data_path)
	if parsed.is_empty():
		_abort_playback("PrologueComicPlayer: 无法读取动态漫数据: %s" % data_path)
		return
	_data = parsed

	var scenes_value: Variant = _data.get("scenes", [])
	if not (scenes_value is Array):
		_abort_playback("PrologueComicPlayer: 数据缺少 scenes 数组: %s" % data_path)
		return
	for scene_value: Variant in (scenes_value as Array):
		if not (scene_value is Dictionary):
			continue
		var scene: Dictionary = scene_value as Dictionary
		var lines_value: Variant = scene.get("lines", [])
		if not (lines_value is Array):
			continue
		var clean_lines: Array[Dictionary] = []
		for line_value: Variant in (lines_value as Array):
			if line_value is Dictionary:
				clean_lines.append(line_value as Dictionary)
		if clean_lines.is_empty():
			continue
		scene["lines"] = clean_lines
		_scenes.append(scene)

	if _scenes.is_empty():
		_abort_playback("PrologueComicPlayer: 数据里没有可播放的场景: %s" % data_path)
		return

	_playing = true
	_finishing = false
	_ui_time = 0.0
	_scene_index = 0
	_line_index = 0
	_apply_metadata()
	_start_bgm()
	set_process(true)
	visible = true
	_begin_scene(0)


## 停止播放并释放音频/贴图缓存。不会隐藏节点，也不会发 finished。
func stop() -> void:
	_playing = false
	_finishing = false
	set_process(false)
	_voice_active = false
	_voice_finished = true
	_hold_remaining = 0.0
	_headless_remaining = 0.0
	_stop_audio()
	_scenes.clear()
	_current_lines.clear()
	_data = {}
	_tex_cache.clear()
	_bg_alpha = 0.0
	_bg_front_tint = Color.WHITE
	_title_alpha = 0.0
	_shot_elapsed = 0.0
	_shot_duration = 6.0
	_shot = {}
	if _built:
		_bg_a.texture = null
		_bg_b.texture = null
		_bg_a.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_bg_b.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_bg_front = _bg_a
		_bg_back = _bg_b
		_bg_a.z_index = 1
		_bg_b.z_index = 0
		_subtitle_label.text = ""
		_subtitle_label.modulate.a = 0.0
		_title_label.text = ""
		_subtitle_tag_label.text = ""
		_title_box.visible = false
		_title_box.modulate.a = 0.0
		_hint_label.visible = false


func is_playing() -> bool:
	return _playing


## 跳过当前行。正在播放的旁白会被立刻切断，然后直接进入下一行/下一场景。
func skip_current() -> void:
	if not _playing or _finishing:
		return
	_advance_line()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	_is_headless = DisplayServer.get_name() == "headless"
	_font_regular = UiTheme.get_ui_font()
	_font_bold = UiTheme.get_ui_font_bold()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_build_audio()
	resized.connect(_refresh_layout)
	_refresh_layout()
	set_process(false)
	visible = _playing


func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	_bg_clip = Control.new()
	_bg_clip.name = "BackgroundClip"
	_bg_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_clip.clip_contents = true
	_bg_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg_clip)

	_bg_a = _make_bg_rect("BackgroundA")
	_bg_b = _make_bg_rect("BackgroundB")
	_bg_clip.add_child(_bg_a)
	_bg_clip.add_child(_bg_b)
	_bg_front = _bg_a
	_bg_back = _bg_b

	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.0, 0.0, 0.0, 0.38),
		Color(0.0, 0.0, 0.0, 0.92),
	])
	var gradient_tex: GradientTexture2D = GradientTexture2D.new()
	gradient_tex.gradient = gradient
	gradient_tex.width = 8
	gradient_tex.height = 256
	gradient_tex.fill = GradientTexture2D.FILL_LINEAR
	gradient_tex.fill_from = Vector2(0.0, 0.0)
	gradient_tex.fill_to = Vector2(0.0, 1.0)
	_shade = TextureRect.new()
	_shade.name = "SubtitleBand"
	_shade.texture = gradient_tex
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.anchor_left = 0.0
	_shade.anchor_top = 1.0
	_shade.anchor_right = 1.0
	_shade.anchor_bottom = 1.0
	_shade.offset_left = 0.0
	_shade.offset_right = 0.0
	_shade.offset_top = -260.0
	_shade.offset_bottom = 0.0
	# 背景层在 _begin_background 里用 z_index=1 做叠化；UI 必须显式抬高，否则会被背景整层盖住，
	# 表现就是“字幕一闪而过/只剩画面没有字”。这里统一把遮罩、字幕、标题、提示放到最上层。
	_shade.z_index = 10
	add_child(_shade)

	_subtitle_label = Label.new()
	_subtitle_label.name = "SubtitleLabel"
	_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_label.anchor_left = 0.0
	_subtitle_label.anchor_top = 1.0
	_subtitle_label.anchor_right = 1.0
	_subtitle_label.anchor_bottom = 1.0
	_subtitle_label.offset_left = 96.0
	_subtitle_label.offset_top = -210.0
	_subtitle_label.offset_right = -96.0
	_subtitle_label.offset_bottom = -34.0
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_override("font", _font_regular)
	_subtitle_label.add_theme_color_override("font_color", COLOR_TEXT)
	_subtitle_label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	_subtitle_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	_subtitle_label.z_index = 11
	add_child(_subtitle_label)

	_title_box = VBoxContainer.new()
	_title_box.name = "ChapterTitleBox"
	_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_box.visible = false
	_title_box.modulate.a = 0.0
	_title_box.z_index = 11
	add_child(_title_box)

	_subtitle_tag_label = Label.new()
	_subtitle_tag_label.name = "ChapterSubtitle"
	_subtitle_tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_subtitle_tag_label.add_theme_font_override("font", _font_bold)
	_subtitle_tag_label.add_theme_color_override("font_color", COLOR_SUBTITLE_TAG)
	_subtitle_tag_label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	_subtitle_tag_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	_title_box.add_child(_subtitle_tag_label)

	_title_label = Label.new()
	_title_label.name = "ChapterTitle"
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_title_label.add_theme_font_override("font", _font_bold)
	_title_label.add_theme_color_override("font_color", COLOR_TITLE)
	_title_label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	_title_box.add_child(_title_label)

	_hint_label = Label.new()
	_hint_label.name = "ContinueHint"
	_hint_label.text = HINT_TEXT
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_override("font", _font_regular)
	_hint_label.add_theme_color_override("font_color", COLOR_HINT)
	_hint_label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	_hint_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.6))
	var hint_pill: StyleBoxFlat = StyleBoxFlat.new()
	hint_pill.bg_color = Color(0.06, 0.08, 0.11, 0.74)
	hint_pill.border_color = Color(0.85, 0.78, 0.62, 0.36)
	hint_pill.set_border_width_all(1)
	hint_pill.set_corner_radius_all(8)
	hint_pill.content_margin_left = 14.0
	hint_pill.content_margin_right = 14.0
	hint_pill.content_margin_top = 6.0
	hint_pill.content_margin_bottom = 6.0
	_hint_label.add_theme_stylebox_override("normal", hint_pill)
	_hint_label.anchor_left = 1.0
	_hint_label.anchor_top = 0.0
	_hint_label.anchor_right = 1.0
	_hint_label.anchor_bottom = 0.0
	_hint_label.offset_left = -280.0
	_hint_label.offset_top = 36.0
	_hint_label.offset_right = -64.0
	_hint_label.offset_bottom = 76.0
	_hint_label.visible = false
	_hint_label.z_index = 11
	add_child(_hint_label)


func _make_bg_rect(node_name: String) -> TextureRect:
	var rect: TextureRect = TextureRect.new()
	rect.name = node_name
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	return rect


func _build_audio() -> void:
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.bus = GameSettings.BUS_VOICE if AudioServer.get_bus_index(GameSettings.BUS_VOICE) >= 0 else &"Master"
	_voice_player.volume_db = 0.0
	add_child(_voice_player)
	_voice_player.finished.connect(_on_voice_finished)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BgmPlayer"
	_bgm_player.bus = GameSettings.BUS_BGM if AudioServer.get_bus_index(GameSettings.BUS_BGM) >= 0 else &"Master"
	_bgm_player.volume_db = BGM_SILENCE_DB
	add_child(_bgm_player)


func _refresh_layout() -> void:
	if _subtitle_label == null:
		return
	var w: float = maxf(size.x, 1.0)
	var h: float = maxf(size.y, 1.0)
	var margin_x: float = clampf(w * 0.055, 24.0, 140.0)
	var margin_y: float = clampf(h * 0.055, 20.0, 120.0)
	var line_size: int = int(clampf(roundf(h * 0.044), 20.0, 64.0))
	var title_size: int = int(clampf(roundf(h * 0.050), 24.0, 72.0))
	var tag_size: int = int(clampf(roundf(h * 0.022), 13.0, 30.0))
	var hint_size: int = int(clampf(roundf(h * 0.021), 12.0, 30.0))

	_subtitle_label.add_theme_font_size_override("font_size", line_size)
	_subtitle_label.add_theme_constant_override("outline_size", maxi(2, int(roundf(float(line_size) * 0.16))))
	_subtitle_label.add_theme_constant_override("shadow_offset_y", maxi(1, int(roundf(float(line_size) * 0.08))))
	_subtitle_label.add_theme_constant_override("line_spacing", int(roundf(float(line_size) * 0.30)))
	_subtitle_label.offset_left = margin_x
	_subtitle_label.offset_right = -margin_x
	_subtitle_label.offset_top = -roundf(h * 0.29)
	_subtitle_label.offset_bottom = -roundf(h * 0.05)

	_shade.offset_top = -roundf(h * 0.36)

	_title_label.add_theme_font_size_override("font_size", title_size)
	_title_label.add_theme_constant_override("outline_size", maxi(2, int(roundf(float(title_size) * 0.15))))
	_title_label.add_theme_constant_override("shadow_offset_y", maxi(1, int(roundf(float(title_size) * 0.08))))
	_subtitle_tag_label.add_theme_font_size_override("font_size", tag_size)
	_subtitle_tag_label.add_theme_constant_override("outline_size", maxi(2, int(roundf(float(tag_size) * 0.20))))
	_subtitle_tag_label.add_theme_constant_override("shadow_offset_y", maxi(1, int(roundf(float(tag_size) * 0.12))))
	_title_box.add_theme_constant_override("separation", maxi(2, int(roundf(float(tag_size) * 0.30))))
	var title_width: float = minf(w - margin_x * 2.0, 760.0)
	_title_box.position = Vector2(margin_x, margin_y)
	_title_box.size = Vector2(title_width, float(tag_size + title_size) * 1.5)

	_hint_label.add_theme_font_size_override("font_size", hint_size)
	_hint_label.add_theme_constant_override("outline_size", maxi(2, int(roundf(float(hint_size) * 0.22))))
	_hint_label.add_theme_constant_override("shadow_offset_y", maxi(1, int(roundf(float(hint_size) * 0.10))))
	var hint_width: float = clampf(float(hint_size) * 11.2 + 28.0, 180.0, 320.0)
	_hint_label.offset_left = -margin_x - hint_width
	_hint_label.offset_right = -margin_x
	_hint_label.offset_top = margin_y
	_hint_label.offset_bottom = margin_y + roundf(float(hint_size) * 1.9 + 12.0)
	if _current_text != "":
		_apply_subtitle_text(_current_text)


static func format_subtitle_text(raw_text: String, font: Font, line_size: int, max_w: float) -> String:
	if raw_text == "" or font == null or max_w <= 40.0:
		return raw_text
	return UiTheme.wrap_cjk_kinsoku_balanced(raw_text, font, line_size, max_w)


func _apply_subtitle_text(raw_text: String) -> void:
	if _subtitle_label == null:
		return
	var fmt_text: String = PrologueStateManager.format_from_tree(self, raw_text, "", true)
	if _is_headless or size.x <= 100.0 or _font_regular == null:
		_subtitle_label.text = fmt_text
		return
	var w: float = maxf(size.x, 1.0)
	var h: float = maxf(size.y, 1.0)
	var margin_x: float = clampf(w * 0.055, 24.0, 140.0)
	var line_size: int = int(clampf(roundf(h * 0.044), 20.0, 64.0))
	var max_w: float = maxf(w - margin_x * 2.0 - 8.0, 200.0)
	_subtitle_label.text = format_subtitle_text(fmt_text, _font_regular, line_size, max_w)


func _read_data(data_path: String) -> Dictionary:
	if data_path == "":
		return {}
	if not FileAccess.file_exists(data_path):
		push_error("PrologueComicPlayer: 数据文件不存在: %s" % data_path)
		return {}
	var file: FileAccess = FileAccess.open(data_path, FileAccess.READ)
	if file == null:
		push_error("PrologueComicPlayer: 数据文件无法打开: %s" % data_path)
		return {}
	var raw_text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if parsed == null or not (parsed is Dictionary):
		push_error("PrologueComicPlayer: 数据不是合法 JSON 对象: %s" % data_path)
		return {}
	return parsed as Dictionary


func _abort_playback(message: String) -> void:
	push_error(message)
	_playing = false
	_finishing = false
	set_process(false)
	_voice_active = false
	_voice_finished = true
	_scenes.clear()
	_current_lines.clear()
	_data = {}
	_stop_audio()
	if _built:
		_hint_label.visible = false
	visible = false
	finished.emit()


func _apply_metadata() -> void:
	var title: String = str(_data.get("title", ""))
	var tag: String = str(_data.get("subtitle", ""))
	_title_label.text = title
	_title_label.visible = title != ""
	_subtitle_tag_label.text = tag
	_subtitle_tag_label.visible = tag != ""
	_title_box.visible = _title_label.visible or _subtitle_tag_label.visible
	_title_alpha = 1.0 if _is_headless else 0.0
	_title_box.modulate.a = _title_alpha


func _start_bgm() -> void:
	_bgm_gain = 0.0
	_bgm_player.stop()
	_bgm_player.stream = null
	if _is_headless:
		return
	var bgm_path: String = str(_data.get("bm", ""))
	if bgm_path == "":
		bgm_path = str(_data.get("bgm", ""))
	if bgm_path == "":
		bgm_path = str(_data.get("music", ""))
	if bgm_path == "":
		return
	var stream: AudioStream = _get_audio_stream(bgm_path)
	if stream == null:
		push_warning("PrologueComicPlayer: BGM 无法加载: %s" % bgm_path)
		return
	var loop_stream: AudioStream = stream.duplicate() as AudioStream
	if loop_stream == null:
		loop_stream = stream
	_enable_loop(loop_stream)
	_bgm_player.stream = loop_stream
	_bgm_player.volume_db = BGM_SILENCE_DB
	_bgm_player.play()


func _enable_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var frame_count: int = int(floor(wav.get_length() * float(maxi(1, wav.mix_rate))))
		if frame_count > 0:
			wav.loop_end = frame_count


func _get_audio_stream(path: String) -> AudioStream:
	if path == "":
		return null
	if _stream_cache.has(path):
		return _stream_cache.get(path, null) as AudioStream
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = ResourceLoader.load(path) as AudioStream
	if stream == null and FileAccess.file_exists(path):
		# 尚未被 Godot 导入的新音频也能直接读取（旁白稍后才生成时有用）。
		var absolute_path: String = ProjectSettings.globalize_path(path)
		var lower_path: String = path.to_lower()
		if lower_path.ends_with(".mp3"):
			stream = AudioStreamMP3.load_from_file(absolute_path)
		elif lower_path.ends_with(".ogg"):
			stream = AudioStreamOggVorbis.load_from_file(absolute_path)
		elif lower_path.ends_with(".wav"):
			stream = AudioStreamWAV.load_from_file(absolute_path)
	_stream_cache[path] = stream
	return stream


func _get_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if _tex_cache.has(path):
		return _tex_cache.get(path, null) as Texture2D
	var texture: Texture2D = null
	if ResourceLoader.exists(path):
		texture = ResourceLoader.load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			texture = ImageTexture.create_from_image(img)
	if texture == null:
		push_warning("PrologueComicPlayer: 背景图无法加载: %s" % path)
	_tex_cache[path] = texture
	return texture


func _resolve_scene_bg(scene: Dictionary) -> Dictionary:
	var primary: String = str(scene.get("bg", ""))
	if primary != "" and (ResourceLoader.exists(primary) or FileAccess.file_exists(primary)):
		return { "path": primary, "tint": Color.WHITE }
	var fallback: String = str(scene.get("bg_fallback", ""))
	if fallback != "" and (ResourceLoader.exists(fallback) or FileAccess.file_exists(fallback)):
		var tint_hex: String = str(scene.get("bg_fallback_tint", ""))
		var tint_col: Color = Color.html(tint_hex) if tint_hex != "" else Color.WHITE
		return { "path": fallback, "tint": tint_col }
	return { "path": primary, "tint": Color.WHITE }


func _begin_scene(index: int) -> void:
	if index < 0 or index >= _scenes.size():
		_start_finish()
		return
	_scene_index = index
	_line_index = 0
	var scene: Dictionary = _scenes[index]
	_current_lines.clear()
	var lines_value: Variant = scene.get("lines", [])
	if lines_value is Array:
		for line_value: Variant in (lines_value as Array):
			if line_value is Dictionary:
				_current_lines.append(line_value as Dictionary)
	if _current_lines.is_empty():
		if index + 1 < _scenes.size():
			_begin_scene(index + 1)
		else:
			_start_finish()
		return

	var resolved_bg: Dictionary = _resolve_scene_bg(scene)
	_begin_background(str(resolved_bg.get("path", "")), resolved_bg.get("tint", Color.WHITE) as Color)
	_shot = SHOT_PRESETS[index % SHOT_PRESETS.size()]
	_shot_elapsed = 0.0
	_shot_duration = 1.0
	_apply_shot()
	# 先把第一句语音放出去，再统计本场总时长给镜头运动用；
	# 否则加载整场音频会阻塞在语音起播之前，换场时就会出现额外静默。
	_begin_line()
	_shot_duration = _estimate_scene_duration()
	_apply_shot()


func _begin_background(path: String, tint: Color = Color.WHITE) -> void:
	var texture: Texture2D = _get_texture(path)
	var new_front: TextureRect = _bg_back
	var old_front: TextureRect = _bg_front
	_bg_front_tint = tint
	new_front.texture = texture
	new_front.modulate = Color(tint.r, tint.g, tint.b, 0.0)
	new_front.z_index = 1
	old_front.z_index = 0
	old_front.modulate.a = 1.0
	_bg_front = new_front
	_bg_back = old_front
	_bg_alpha = 0.0


func _begin_line() -> void:
	var line: Dictionary = _current_lines[_line_index]
	var text: String = str(line.get("text", ""))
	var voice_path: String = str(line.get("voice", ""))
	var hold: float = maxf(float(line.get("hold", DEFAULT_HOLD)), 0.0)

	_apply_subtitle_text(text)
	# 字幕与语音同帧出现：不再做淡入，避免“声音已经起来、字还没出来”的错位。
	_subtitle_label.modulate.a = 1.0

	_voice_player.stop()
	_voice_player.stream = null
	_voice_active = false
	_voice_finished = true
	_voice_clock = 0.0
	_voice_length = 0.0
	_current_hold = hold
	_current_text = text
	_hold_remaining = 0.0

	if _is_headless:
		_headless_remaining = HEADLESS_STEP_TIME
		return

	var stream: AudioStream = _get_audio_stream(voice_path)
	if stream != null and stream.get_length() > 0.0001:
		_voice_player.stream = stream
		_voice_active = true
		_voice_finished = false
		_voice_length = stream.get_length()
		_voice_player.play()
	else:
		# 没有旁白文件时按文本长度兜底，避免只有 hold 的瞬间闪字。
		_hold_remaining = _fallback_line_seconds(text, hold)

	# 在当前句播放期间预取下一句语音（跨场景时连同下一场背景），
	# 避免换句/换场时才同步加载，挤占句间本就很短的停顿。
	_preload_upcoming_assets()


func _preload_upcoming_assets() -> void:
	if _is_headless:
		return
	var next_voice: String = _peek_next_voice_path()
	if next_voice != "":
		_get_audio_stream(next_voice)
	if _line_index + 1 >= _current_lines.size() and _scene_index + 1 < _scenes.size():
		var next_bg: Dictionary = _resolve_scene_bg(_scenes[_scene_index + 1])
		_get_texture(str(next_bg.get("path", "")))


func _peek_next_voice_path() -> String:
	if _line_index + 1 < _current_lines.size():
		return str(_current_lines[_line_index + 1].get("voice", ""))
	if _scene_index + 1 < _scenes.size():
		var next_lines_value: Variant = _scenes[_scene_index + 1].get("lines", [])
		if next_lines_value is Array and not (next_lines_value as Array).is_empty():
			var first_value: Variant = (next_lines_value as Array)[0]
			if first_value is Dictionary:
				return str((first_value as Dictionary).get("voice", ""))
	return ""


func _estimate_scene_duration() -> float:
	if _is_headless:
		return 1.0
	var total: float = 0.0
	for line: Dictionary in _current_lines:
		var hold: float = maxf(float(line.get("hold", DEFAULT_HOLD)), 0.0)
		var stream: AudioStream = _get_audio_stream(str(line.get("voice", "")))
		if stream != null and stream.get_length() > 0.0001:
			total += stream.get_length() + hold
		else:
			total += _fallback_line_seconds(str(line.get("text", "")), hold)
	return clampf(total, MIN_SHOT_SECONDS, MAX_SHOT_SECONDS)


func _fallback_line_seconds(text: String, hold: float) -> float:
	var read_seconds: float = READ_BASE_SECONDS + float(text.length()) * READ_SECONDS_PER_CHAR
	return minf(maxf(hold, read_seconds), MAX_READ_SECONDS)


func _advance_line() -> void:
	_voice_player.stop()
	_voice_player.stream = null
	_voice_active = false
	_voice_finished = true
	if _line_index + 1 < _current_lines.size():
		_line_index += 1
		_begin_line()
		return
	if _scene_index + 1 < _scenes.size():
		_begin_scene(_scene_index + 1)
		return
	_start_finish()


func _on_voice_finished() -> void:
	if not _playing or _is_headless or _finishing:
		return
	if not _voice_active or _voice_finished:
		return
	# 音频设备异常时 finished 可能在刚开始就触发；此时以流长度时钟为准，避免整句被闪过去。
	# 正常播放时 finished 会在流末尾前几十毫秒到达，这个门槛不会影响正常切句。
	if _voice_clock < _voice_length - 0.25:
		return
	_voice_finished = true
	_voice_active = false
	_hold_remaining = _current_hold


func _start_finish() -> void:
	if not _playing or _finishing:
		return
	_voice_player.stop()
	_voice_player.stream = null
	_voice_active = false
	_voice_finished = true
	if _is_headless or _bgm_player == null or not _bgm_player.playing:
		_finish_playback()
		return
	_finishing = true
	_finish_elapsed = 0.0
	_hint_label.visible = false


func _finish_playback() -> void:
	if not _playing:
		return
	_playing = false
	_finishing = false
	set_process(false)
	_stop_audio()
	if _built:
		_hint_label.visible = false
	finished.emit()


func _stop_audio() -> void:
	_voice_active = false
	_voice_finished = true
	if _voice_player != null:
		_voice_player.stop()
		_voice_player.stream = null
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	_stream_cache.clear()
	_bgm_gain = 0.0


func _update_fades(delta: float) -> void:
	if _bg_alpha < 1.0:
		_bg_alpha = minf(1.0, _bg_alpha + delta / BG_FADE_TIME)
		_bg_front.modulate = Color(_bg_front_tint.r, _bg_front_tint.g, _bg_front_tint.b, _bg_alpha)
	if _title_alpha < 1.0:
		_title_alpha = minf(1.0, _title_alpha + delta / TITLE_FADE_TIME)
		_title_box.modulate.a = _title_alpha


func _update_hint() -> void:
	if _finishing:
		return
	_hint_label.visible = true
	_hint_label.modulate.a = 0.60 + 0.22 * (0.5 + 0.5 * sin(_ui_time * 2.2))


func _update_bgm(delta: float) -> void:
	if _is_headless or _bgm_player == null:
		return
	if _finishing:
		_bgm_gain = clampf(_bgm_gain - delta / BGM_FADE_OUT_TIME, 0.0, 1.0)
	elif _bgm_player.playing:
		_bgm_gain = clampf(_bgm_gain + delta / BGM_FADE_IN_TIME, 0.0, 1.0)
	_bgm_player.volume_db = lerpf(BGM_SILENCE_DB, BGM_VOLUME_DB, _bgm_gain)


func _apply_shot() -> void:
	if _shot.is_empty() or _bg_clip == null:
		return
	var clip_size: Vector2 = _bg_clip.size
	if clip_size.x < 1.0 or clip_size.y < 1.0:
		return
	var t: float = clampf(_shot_elapsed / maxf(_shot_duration, 0.001), 0.0, 1.0)
	var k: float = t * t * (3.0 - 2.0 * t)
	var zoom_from: float = float(_shot.get("zoom_from", 1.09))
	var zoom_to: float = float(_shot.get("zoom_to", 1.13))
	var pan_from: Vector2 = _shot.get("pan_from", Vector2.ZERO) as Vector2
	var pan_to: Vector2 = _shot.get("pan_to", Vector2.ZERO) as Vector2
	var zoom: float = maxf(lerpf(zoom_from, zoom_to, k), SHOT_MIN_ZOOM)
	var pan: Vector2 = pan_from.lerp(pan_to, k)
	var safe: Vector2 = (zoom - 1.0) * clip_size * 0.5 * PAN_SAFETY
	var offset: Vector2 = Vector2(pan.x * safe.x, pan.y * safe.y)
	for rect: TextureRect in [_bg_a, _bg_b]:
		if rect == null:
			continue
		rect.position = offset
		rect.size = clip_size
		rect.pivot_offset = clip_size * 0.5
		rect.scale = Vector2(zoom, zoom)
