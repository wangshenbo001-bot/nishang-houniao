class_name PrologueDialogueBox
extends Control

signal node_event_triggered(node_data: Dictionary)
signal dialogue_finished(dialogue_id: String, choice_id: String)
signal blip_requested

var chars_per_sec: float = 48.0

var _is_open: bool = false
var _dialogue_id: String = ""
var _nodes: Array[Dictionary] = []
var _node_idx: int = 0
var _choices: Array[Dictionary] = []
var _selected_choice_id: String = ""
var _full_text: String = ""
var _display_text: String = ""
var _shown_chars: float = 0.0
var _typing_done: bool = false
var _paused_for_modal: bool = false
var _blip_accum: float = 0.0

var _left_portrait: TextureRect = null
var _right_portrait: TextureRect = null
var _box_panel: PanelContainer = null
var _avatar_frame: PanelContainer = null
var _avatar_rect: TextureRect = null
var _speaker_lbl: Label = null
var _text_lbl: Label = null
var _hint_lbl: Label = null
var _choices_box: HBoxContainer = null
var _voice_player: AudioStreamPlayer = null
var _has_voice_line: bool = false
var _left_pid: String = ""
var _right_pid: String = ""
var _fit_token: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	# Subtle bottom gradient scrim so portraits & text pop crisply
	var scrim: ColorRect = ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.012, 0.040, 0.045, 0.44)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(scrim)

	# Left & right 896px transparent half-body portraits
	_left_portrait = TextureRect.new()
	_left_portrait.anchor_left = 0.0
	_left_portrait.anchor_bottom = 1.0
	_left_portrait.anchor_top = 1.0
	_left_portrait.offset_left = 36.0
	_left_portrait.offset_right = 386.0
	_left_portrait.offset_top = -610.0
	_left_portrait.offset_bottom = -165.0
	_left_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_left_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_left_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_left_portrait)

	_right_portrait = TextureRect.new()
	_right_portrait.anchor_left = 1.0
	_right_portrait.anchor_right = 1.0
	_right_portrait.anchor_bottom = 1.0
	_right_portrait.anchor_top = 1.0
	_right_portrait.offset_left = -386.0
	_right_portrait.offset_right = -36.0
	_right_portrait.offset_top = -610.0
	_right_portrait.offset_bottom = -165.0
	_right_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_right_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_right_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_right_portrait)

	# Bottom dark old-paper dialogue panel (warm brass-and-leather, matches line-art portraits)
	_box_panel = PanelContainer.new()
	_box_panel.anchor_left = 0.0
	_box_panel.anchor_right = 1.0
	_box_panel.anchor_top = 1.0
	_box_panel.anchor_bottom = 1.0
	_box_panel.offset_left = 44.0
	_box_panel.offset_right = -44.0
	_box_panel.offset_top = -208.0
	_box_panel.offset_bottom = -20.0
	_box_panel.add_theme_stylebox_override("panel", PrologueTheme.make_paper_panel(18, 14))
	_box_panel.gui_input.connect(_on_scrim_gui_input)
	add_child(_box_panel)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	_box_panel.add_child(hb)

	# Bottom-left 256x256 avatar box in gold frame
	_avatar_frame = PanelContainer.new()
	_avatar_frame.custom_minimum_size = Vector2(142.0, 142.0)
	_avatar_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_avatar_frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.035, 0.125, 0.135, 0.97), PrologueTheme.COL_GOLD, 2, 8, 4, 4))
	hb.add_child(_avatar_frame)

	_avatar_rect = TextureRect.new()
	_avatar_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_avatar_frame.add_child(_avatar_rect)

	# Right side: speaker nameplate + typewriter text + choices + continue prompt
	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	hb.add_child(vb)

	var top_row: HBoxContainer = HBoxContainer.new()
	vb.add_child(top_row)

	_speaker_lbl = Label.new()
	_speaker_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_speaker_lbl.add_theme_font_size_override("font_size", 20)
	_speaker_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	top_row.add_child(_speaker_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(sp)

	_hint_lbl = Label.new()
	_hint_lbl.text = "点击 / Space / Enter 继续 ▶"
	_hint_lbl.add_theme_font_size_override("font_size", 13)
	_hint_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	top_row.add_child(_hint_lbl)

	_text_lbl = Label.new()
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.add_theme_font_size_override("font_size", 21)
	_text_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_text_lbl)

	_choices_box = HBoxContainer.new()
	_choices_box.alignment = BoxContainer.ALIGNMENT_END
	_choices_box.add_theme_constant_override("separation", 12)
	_choices_box.visible = false
	vb.add_child(_choices_box)

	# Full-sentence character voice (per dialogue node). Absent files fall back to a short bank line.
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "DialogueVoice"
	_voice_player.volume_db = -6.0
	add_child(_voice_player)


func start_dialogue(dialogue_id: String, nodes_raw: Array, choices_raw: Array = []) -> void:
	_dialogue_id = dialogue_id
	_nodes = []
	for n_var: Variant in nodes_raw:
		if typeof(n_var) == TYPE_DICTIONARY:
			_nodes.append((n_var as Dictionary).duplicate(true))
	_choices = []
	for c_var: Variant in choices_raw:
		if typeof(c_var) == TYPE_DICTIONARY:
			_choices.append((c_var as Dictionary).duplicate(true))
	_selected_choice_id = ""
	_node_idx = 0
	_left_pid = ""
	_right_pid = ""
	_left_portrait.texture = null
	_right_portrait.texture = null
	_paused_for_modal = false
	if _voice_player != null:
		_voice_player.stop()
	if _nodes.is_empty():
		_finish()
		return
	_is_open = true
	visible = true
	_show_current_node()


func set_paused_for_modal(paused: bool) -> void:
	_paused_for_modal = paused
	if _voice_player != null and _voice_player.stream != null:
		_voice_player.stream_paused = paused


func is_dialogue_open() -> bool:
	return _is_open


func advance_or_skip() -> void:
	if not _is_open or _paused_for_modal:
		return
	if not _typing_done:
		var shown_src: String = _display_text if _display_text != "" else _full_text
		_shown_chars = float(shown_src.length())
		_typing_done = true
		_text_lbl.text = shown_src
		_refresh_choices_visibility()
		return
	if _node_idx == _nodes.size() - 1 and not _choices.is_empty():
		return
	_node_idx += 1
	if _node_idx >= _nodes.size():
		_finish()
	else:
		_show_current_node()


func _show_current_node() -> void:
	var nd: Dictionary = _nodes[_node_idx]
	var ps: PrologueStateManager = get_node_or_null("/root/PrologueState") as PrologueStateManager
	var raw_speaker: String = str(nd.get("speaker", "系统"))
	var speaker: String = ps.display_speaker_name(raw_speaker) if ps != null else raw_speaker
	var pid: String = str(nd.get("portrait_id", ""))
	if pid == "":
		pid = _infer_portrait_id(raw_speaker)
	var raw_txt: String = str(nd.get("text", ""))
	_full_text = ps.format_text(raw_txt) if ps != null else raw_txt

	var is_system: bool = (pid == "" or raw_speaker == "系统" or raw_speaker == "逆熵核心")
	_speaker_lbl.text = speaker
	_speaker_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN if is_system else PrologueTheme.COL_GOLD_BRIGHT)
	_box_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_paper_panel(18, 14, Color(0.80, 0.98, 0.94, 1.0) if is_system else Color(1.0, 1.0, 1.0, 1.0))
	)

	# Portrait + Avatar display (417 on left, everyone else on right)
	# When a large half-body portrait is shown, hide the duplicate bottom-left square avatar (only show avatar for radio / portrait-less speakers!)
	if pid != "":
		var ptex: Texture2D = PrologueTheme.load_portrait(pid)
		var atex: Texture2D = PrologueTheme.load_avatar(pid)
		_avatar_frame.visible = (ptex == null and atex != null)
		_avatar_rect.texture = atex
		if pid == "417":
			_left_pid = pid
			_left_portrait.texture = ptex
			_left_portrait.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_right_portrait.modulate = Color(0.58, 0.62, 0.72, 0.85)
		else:
			_right_pid = pid
			_right_portrait.texture = ptex
			_right_portrait.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_left_portrait.modulate = Color(0.58, 0.62, 0.72, 0.85)
	else:
		_avatar_frame.visible = false
		_left_portrait.modulate = Color(0.55, 0.60, 0.70, 0.70)
		_right_portrait.modulate = Color(0.55, 0.60, 0.70, 0.70)

	_left_portrait.visible = (_left_portrait.texture != null)
	_right_portrait.visible = (_right_portrait.texture != null)

	_shown_chars = 0.0
	_display_text = _full_text
	_typing_done = (DisplayServer.get_name() == "headless" or chars_per_sec >= 999.0)
	_text_lbl.text = _display_text if _typing_done else ""
	_refresh_choices_visibility()
	_fit_box_to_text()
	_play_line_voice(raw_speaker, pid, bool(nd.get("bank_fallback", true)))
	node_event_triggered.emit(nd)


func _voice_for_node(raw_speaker: String, pid: String, allow_bank: bool = true) -> AudioStream:
	# 1. Per-line recording generated from dialogues.json: lines/<dialogue>_<node_index>.mp3
	var line_path: String = "res://assets/prologue/voice/lines/%s_%d.mp3" % [_dialogue_id, _node_idx]
	if _dialogue_id != "" and ResourceLoader.exists(line_path):
		var s: AudioStream = load(line_path) as AudioStream
		if s != null:
			return s
	if not allow_bank:
		return null
	# 2. Fallback: short fixed voice bank for this character (for lines added later or missings)
	var bank_id: String = _voice_bank_id(raw_speaker, pid)
	if bank_id != "":
		for i: int in range(3):
			var p: String = "res://assets/prologue/voice/banks/%s_%d.mp3" % [bank_id, i]
			if ResourceLoader.exists(p):
				var s2: AudioStream = load(p) as AudioStream
				if s2 != null:
					return s2
	return null


func _voice_bank_id(raw_speaker: String, pid: String) -> String:
	if pid != "":
		return pid
	if raw_speaker.begins_with("418"):
		return "418"
	if raw_speaker.begins_with("417"):
		return "417"
	return ""


func _play_line_voice(raw_speaker: String, pid: String, allow_bank: bool = true) -> void:
	_has_voice_line = false
	if _voice_player == null:
		return
	_voice_player.stop()
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStream = _voice_for_node(raw_speaker, pid, allow_bank)
	if stream == null:
		return
	_has_voice_line = true
	_voice_player.stream = stream
	_voice_player.play()


func _fit_box_to_text() -> void:
	# 动态高度：长句（含显式换行）必须把面板撑高，不能把最后一行裁掉。
	# 在无头模式下也计算同一套高度，保证测试可断言。
	_fit_token += 1
	var tok: int = _fit_token
	call_deferred("_apply_box_fit", tok)


func _apply_box_fit(tok: int) -> void:
	if tok != _fit_token or not _is_open or _box_panel == null or _text_lbl == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return
	var panel_w: float = maxf(_box_panel.size.x, vp.x - 88.0)
	var pad_h: float = 18.0
	var inner_w: float = panel_w - pad_h * 2.0
	if _avatar_frame != null and _avatar_frame.visible:
		inner_w -= 142.0 + 18.0
	inner_w = maxf(inner_w, 200.0)

	var font: Font = _text_lbl.get_theme_font("font")
	var fs: int = _text_lbl.get_theme_font_size("font_size")
	var wrapped: String = UiTheme.wrap_cjk_kinsoku(_full_text, font, fs, maxf(inner_w - 8.0, 180.0)) if font != null else _full_text
	_display_text = wrapped
	if _typing_done:
		_text_lbl.text = _display_text
	else:
		var cur_count: int = mini(_display_text.length(), int(floor(_shown_chars)))
		_text_lbl.text = _display_text.left(cur_count)
	var text_h: float = 0.0
	if font != null:
		text_h = font.get_multiline_string_size(_display_text, HORIZONTAL_ALIGNMENT_LEFT, inner_w, fs).y
		# Label includes line spacing; get_multiline_string_size may not. Reserve one line gap for safety.
		text_h += float(maxi(0, _text_lbl.get_line_count() - 1)) * float(_text_lbl.get_theme_constant("line_spacing"))
	else:
		text_h = float(_text_lbl.get_line_count()) * 31.0
	text_h = maxf(text_h, 30.0)

	var top_row_h: float = 31.0
	if _speaker_lbl != null:
		top_row_h = maxf(top_row_h, _speaker_lbl.get_minimum_size().y)
	var needs_choices: bool = (not _choices.is_empty() and _node_idx == _nodes.size() - 1)
	var choices_h: float = 56.0 if needs_choices else 0.0
	# content margins 28 + speaker row + 8 + text + optional choices row + bottom breathing room
	var needed: float = 28.0 + top_row_h + 8.0 + text_h + choices_h + 18.0
	needed = maxf(188.0, needed)
	needed = minf(needed, vp.y - 70.0)
	_box_panel.offset_top = -needed
	_box_panel.offset_bottom = -20.0
	_text_lbl.custom_minimum_size = Vector2(0.0, text_h + 6.0)


func _infer_portrait_id(speaker: String) -> String:
	if speaker.begins_with("417"):
		return "417"
	if speaker.begins_with("418"):
		return "418"
	if speaker.begins_with("凡恩"):
		return "fann"
	if speaker.begins_with("门房老李") or speaker == "老李":
		return "old_li"
	if speaker == "老陈":
		return "chen"
	if speaker == "托马":
		return "toma"
	if speaker == "伊内斯":
		return "ines"
	if speaker == "苗岚":
		return "miao"
	if speaker == "7" or speaker == "7 号":
		return "seven"
	if speaker.begins_with("林砚"):
		return "linyan"
	if speaker == "老板" or speaker == "情报商":
		return "merchant"
	if speaker == "孩子":
		return "child"
	if speaker == "维修工" or speaker == "船工":
		return "worker"
	# 第一章：园丁（旧环境控制主机）
	if speaker == "园丁" or speaker.begins_with("园丁"):
		return "gardener"
	return ""


## 第一章：园丁/旧主机这类“不是人”的说话人，用右侧立绘位显示（而非 417 的左侧）
func _speaker_is_machine(speaker: String) -> bool:
	return speaker == "园丁" or speaker.begins_with("园丁")


func _refresh_choices_visibility() -> void:
	for ch: Node in _choices_box.get_children():
		ch.queue_free()
	var show_choices: bool = (_typing_done and _node_idx == _nodes.size() - 1 and not _choices.is_empty())
	_choices_box.visible = show_choices
	_hint_lbl.visible = not show_choices
	if show_choices:
		for c: Dictionary in _choices:
			var cid: String = str(c.get("id", ""))
			var btn: Button = Button.new()
			btn.text = str(c.get("label", cid))
			PrologueTheme.style_primary_button(btn)
			btn.pressed.connect(func() -> void:
				_selected_choice_id = cid
				_finish()
			)
			_choices_box.add_child(btn)


func _finish() -> void:
	var did: String = _dialogue_id
	var cid: String = _selected_choice_id
	_is_open = false
	visible = false
	if _voice_player != null:
		_voice_player.stop()
	dialogue_finished.emit(did, cid)


func _process(delta: float) -> void:
	if not _is_open or _paused_for_modal or _typing_done:
		return
	_shown_chars += chars_per_sec * delta
	_blip_accum += delta
	if _blip_accum >= 0.08:
		_blip_accum = 0.0
		# Full-voice lines don't need the mechanical typewriter blip layered on top.
		if not _has_voice_line:
			blip_requested.emit()
	var src: String = _display_text if _display_text != "" else _full_text
	var count: int = mini(src.length(), int(floor(_shown_chars)))
	_text_lbl.text = src.left(count)
	if count >= src.length():
		_typing_done = true
		_refresh_choices_visibility()


func _on_scrim_gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			advance_or_skip()


func _unhandled_input(ev: InputEvent) -> void:
	if not _is_open or _paused_for_modal:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER or ke.keycode == KEY_E):
			get_viewport().set_input_as_handled()
			advance_or_skip()
