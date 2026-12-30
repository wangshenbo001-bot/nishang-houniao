class_name PrologueBattleTransition
extends Control
## Reusable full-screen battle lead-in / victory outro.
## - intro: "遭遇战 / 最终阻截" + one short line explaining why the fight starts (~3s)
## - outro: "暂时安全了" + optional 417 sigh/safe voice clip (~3s)
## The real game shows the full 3 seconds; headless runs finish immediately so E2E tests stay fast.

signal finished

const NORMAL_DURATION: float = 3.0
const LEDGER_LINE_C: Color = Color(0.96, 0.73, 0.36, 1.0)
const LEDGER_CYAN_C: Color = Color(0.35, 0.78, 0.96, 1.0)
const LEDGER_RED_C: Color = Color(0.88, 0.30, 0.26, 1.0)

var _active: bool = false
var _elapsed: float = 0.0
var _duration: float = NORMAL_DURATION
var _fade_in: float = 0.35
var _fade_out: float = 0.55
var _boss: bool = false
var _outro: bool = false
var _eyebrow_text: String = ""
var _title_text: String = ""
var _line_text: String = ""
var _hint_text: String = ""
var _accent: Color = LEDGER_LINE_C
var _voice: AudioStreamPlayer = null
var _content: VBoxContainer = null
var _eyebrow: Label = null
var _title_lbl: Label = null
var _line_lbl: Label = null
var _hint_lbl: Label = null
var _bar_top: ColorRect = null
var _bar_bottom: ColorRect = null
var _frame: Panel = null
var _built: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	# Dark full-screen scrim; catches input so gameplay cannot leak through.
	var scrim: ColorRect = ColorRect.new()
	scrim.name = "Scrim"
	scrim.color = Color(0.01, 0.012, 0.018, 0.0)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)

	# Thin cinematic top/bottom letterbox bars that slide in.
	_bar_top = ColorRect.new()
	_bar_top.color = Color(0.02, 0.025, 0.04, 0.88)
	_bar_top.anchor_left = 0.0
	_bar_top.anchor_right = 1.0
	_bar_top.anchor_top = 0.0
	_bar_top.anchor_bottom = 0.0
	_bar_top.offset_top = 0.0
	_bar_top.offset_bottom = 14.0
	_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_top)

	_bar_bottom = ColorRect.new()
	_bar_bottom.color = Color(0.02, 0.025, 0.04, 0.88)
	_bar_bottom.anchor_left = 0.0
	_bar_bottom.anchor_right = 1.0
	_bar_bottom.anchor_top = 1.0
	_bar_bottom.anchor_bottom = 1.0
	_bar_bottom.offset_top = -14.0
	_bar_bottom.offset_bottom = 0.0
	_bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_bottom)

	var center: CenterContainer = CenterContainer.new()
	center.name = "Center"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_frame = Panel.new()
	_frame.name = "Plate"
	_frame.custom_minimum_size = Vector2(980.0, 270.0)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_theme_stylebox_override("panel", PrologueTheme.make_paper_panel(30, 22, Color(0.72, 0.74, 0.80, 1.0)))
	center.add_child(_frame)

	_content = VBoxContainer.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.offset_left = 44.0
	_content.offset_right = -44.0
	_content.offset_top = 28.0
	_content.offset_bottom = -28.0
	_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_theme_constant_override("separation", 8)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_content)

	_eyebrow = Label.new()
	_eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eyebrow.add_theme_font_size_override("font_size", 14)
	_eyebrow.add_theme_color_override("font_color", LEDGER_CYAN_C)
	_content.add_child(_eyebrow)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 54)
	_title_lbl.add_theme_color_override("font_color", LEDGER_LINE_C)
	_content.add_child(_title_lbl)

	var rule: ColorRect = ColorRect.new()
	rule.color = Color(0.85, 0.64, 0.31, 0.62)
	rule.custom_minimum_size = Vector2(0.0, 2.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(rule)

	_line_lbl = Label.new()
	_line_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line_lbl.add_theme_font_size_override("font_size", 21)
	_line_lbl.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85, 1.0))
	_line_lbl.custom_minimum_size = Vector2(0.0, 64.0)
	_content.add_child(_line_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_lbl.add_theme_font_size_override("font_size", 14)
	_hint_lbl.add_theme_color_override("font_color", Color(0.62, 0.66, 0.72, 1.0))
	_content.add_child(_hint_lbl)

	GameSettings.ensure_audio_buses()
	_voice = AudioStreamPlayer.new()
	_voice.name = "TransitionVoice"
	_voice.bus = GameSettings.BUS_VOICE
	_voice.volume_db = -5.0
	add_child(_voice)
	# Soft opening whoosh / closing bell; generated procedurally to avoid extra asset deps.
	visible = false


func play_intro(data: Dictionary, headless_fast: bool = false) -> void:
	_outro = false
	_boss = bool(data.get("boss", false))
	_eyebrow_text = str(data.get("eyebrow", "HOSTILE CONTACT"))
	_title_text = str(data.get("title", "遭遇战"))
	_line_text = str(data.get("line", ""))
	_hint_text = "战斗即将开始"
	_accent = LEDGER_RED_C if _boss else LEDGER_LINE_C
	var voice_path: String = str(data.get("voice", ""))
	_begin(voice_path, headless_fast)


func play_outro(line_text: String, voice_path: String = "", headless_fast: bool = false) -> void:
	_outro = true
	_boss = false
	_eyebrow_text = "AREA SECURED // RESUME ADVANCE"
	_title_text = line_text if line_text != "" else "暂时安全了"
	_line_text = "战斗结束 · 继续推进剧情"
	_hint_text = ""
	_accent = LEDGER_CYAN_C
	_begin(voice_path, headless_fast)


func _begin(voice_path: String, headless_fast: bool) -> void:
	# Headless tests: no animation delay; still emits finished so callers can await.
	if headless_fast or DisplayServer.get_name() == "headless":
		_apply_text()
		visible = false
		_active = false
		if _voice != null:
			_voice.stop()
		# Deferred so a code path awaiting finished can connect first.
		call_deferred("_emit_fast_finished")
		return
	_apply_text()
	_elapsed = 0.0
	_duration = NORMAL_DURATION
	_active = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	if _voice != null:
		_voice.stop()
		_voice.stream_paused = false
		if voice_path != "" and ResourceLoader.exists(voice_path):
			var st: AudioStream = load(voice_path) as AudioStream
			if st != null:
				_voice.stream = st
				_duration = clampf(maxf(NORMAL_DURATION, st.get_length() + 0.55), NORMAL_DURATION, 4.6)
				_voice.play()
	# Start transparent; _process eases it in.
	modulate.a = 0.0
	_apply_animation(0.0)


func _emit_fast_finished() -> void:
	finished.emit()


func _apply_text() -> void:
	if not _built:
		_build()
	_eyebrow.text = _eyebrow_text
	_title_lbl.text = _title_text
	_title_lbl.add_theme_color_override("font_color", _accent)
	_line_lbl.text = _line_text
	_line_lbl.visible = _line_text != ""
	_hint_lbl.text = _hint_text
	_hint_lbl.visible = _hint_text != ""
	_frame.add_theme_stylebox_override("panel", PrologueTheme.make_paper_panel(30, 22, Color(0.72, 0.78, 0.92, 1.0)))
	_content.modulate = Color(1, 1, 1, 1)


func _apply_animation(t: float) -> void:
	if not _built:
		return
	var p_in: float = clampf(t / maxf(_fade_in, 0.01), 0.0, 1.0)
	var p_out: float = clampf((_duration - t) / maxf(_fade_out, 0.01), 0.0, 1.0)
	var vis: float = minf(p_in, p_out)
	var scrim: ColorRect = get_node_or_null("Scrim") as ColorRect
	if scrim != null:
		scrim.color = Color(0.01, 0.012, 0.018, 0.86 * vis)
	modulate.a = vis
	var ease_in: float = 1.0 - pow(1.0 - p_in, 3.0)
	_frame.scale = Vector2.ONE * lerpf(0.965, 1.0, ease_in)
	_frame.pivot_offset = _frame.size * 0.5
	_title_lbl.modulate = Color(1, 1, 1, clampf((t - 0.10) / 0.38, 0.0, 1.0))
	_line_lbl.modulate = Color(1, 1, 1, clampf((t - 0.28) / 0.42, 0.0, 1.0))
	_hint_lbl.modulate = Color(1, 1, 1, clampf((t - 0.55) / 0.30, 0.0, 1.0))
	_bar_top.offset_bottom = lerpf(0.0, 18.0, ease_in)
	_bar_bottom.offset_top = lerpf(0.0, -18.0, ease_in)
	queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	_apply_animation(_elapsed)
	if _elapsed >= _duration:
		_finish()


func _draw() -> void:
	if not visible:
		return
	var w: float = size.x
	var h: float = size.y
	if w <= 1.0 or h <= 1.0:
		return
	# Moving diagonal hazard stripes behind the plate (clipped to full-screen area).
	var stripe_w: float = 62.0
	var phase: float = fposmod(_elapsed * 110.0, stripe_w)
	for i: int in range(-2, int((w + h) / stripe_w) + 3):
		var x: float = float(i) * stripe_w + phase - h * 0.25
		var col: Color = Color(_accent.r, _accent.g, _accent.b, 0.085 if _outro else 0.12)
		if _boss and not _outro:
			col = Color(0.78, 0.18, 0.16, 0.10)
		draw_line(Vector2(x, 0.0), Vector2(x + h * 0.25, h), col, 26.0)
	# Thin brass frame corners around centre plate.
	var rect: Rect2 = _frame.get_global_rect()
	var local: Rect2 = Rect2(rect.position - global_position, rect.size)
	draw_rect(local.grow(5.0), Color(_accent.r, _accent.g, _accent.b, 0.55), false, 2.0)
	draw_line(Vector2(local.position.x, local.position.y - 1.0), Vector2(local.position.x + 96.0, local.position.y - 1.0), _accent, 4.0)
	draw_line(Vector2(local.end.x - 96.0, local.end.y + 1.0), Vector2(local.end.x, local.end.y + 1.0), _accent, 4.0)


func _finish() -> void:
	if not _active:
		return
	_active = false
	visible = false
	if _voice != null:
		_voice.stop()
	finished.emit()


func stop() -> void:
	_active = false
	visible = false
	if _voice != null:
		_voice.stop()


func is_playing() -> bool:
	return _active
