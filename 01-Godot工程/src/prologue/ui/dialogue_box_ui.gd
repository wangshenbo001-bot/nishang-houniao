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
var last_resolved_voice_path: String = ""
var last_resolved_voice_stream: AudioStream = null
var _left_pid: String = ""
var _right_pid: String = ""
var _fit_token: int = 0
var _active_side: String = ""
var _portrait_anim_t: float = 0.0
var _portrait_enter_t: float = 1.0
var last_resolved_portrait_mood: String = "default"
var last_resolved_portrait_path: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _exit_tree() -> void:
	if _voice_player != null:
		_voice_player.stop()
		_voice_player.stream = null
	last_resolved_voice_stream = null


func _build_ui() -> void:
	# Subtle bottom gradient scrim so portraits & text pop crisply
	var scrim: ColorRect = ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.012, 0.040, 0.045, 0.44)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(scrim)

	# Left & right 896x1152 transparent standing cutouts (v3.0.1 unified full-cast, zero box border, crisp aspect)
	_left_portrait = TextureRect.new()
	_left_portrait.anchor_left = 0.0
	_left_portrait.anchor_bottom = 1.0
	_left_portrait.anchor_top = 1.0
	_left_portrait.offset_left = 28.0
	_left_portrait.offset_right = 418.0
	_left_portrait.offset_top = -658.0
	_left_portrait.offset_bottom = -162.0
	_left_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_left_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_left_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_left_portrait)

	_right_portrait = TextureRect.new()
	_right_portrait.anchor_left = 1.0
	_right_portrait.anchor_right = 1.0
	_right_portrait.anchor_bottom = 1.0
	_right_portrait.anchor_top = 1.0
	_right_portrait.offset_left = -418.0
	_right_portrait.offset_right = -28.0
	_right_portrait.offset_top = -658.0
	_right_portrait.offset_bottom = -162.0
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

	# Full-sentence character voice (per dialogue node).
	# Routes through GameSettingsV3 5-channel audio buses so Voice volume works everywhere.
	GameSettings.ensure_audio_buses()
	GameSettingsV3.ensure_audio_buses()
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "DialogueVoice"
	_voice_player.bus = GameSettingsV3.BUS_VOICE
	_voice_player.volume_db = -5.0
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
	var speaker: String = ps.resolve_speaker_title(raw_speaker) if ps != null else raw_speaker
	var pid: String = str(nd.get("portrait_id", ""))
	if pid == "":
		pid = _infer_portrait_id(raw_speaker)
	var raw_txt: String = str(nd.get("text", ""))
	_full_text = ps.format_display_text(raw_txt, raw_speaker) if ps != null else raw_txt

	var is_system: bool = (pid == "" or raw_speaker == "系统" or raw_speaker == "逆熵核心")
	_speaker_lbl.text = speaker
	_speaker_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN if is_system else PrologueTheme.COL_GOLD_BRIGHT)
	_box_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_paper_panel(18, 14, Color(0.80, 0.98, 0.94, 1.0) if is_system else Color(1.0, 1.0, 1.0, 1.0))
	)

	# Portrait + Avatar display (417 on left, everyone else on right) with Region + Context Expression Director
	# When a large standing cutout portrait is shown, hide the duplicate bottom-left square avatar (only show avatar for portrait-less radio lines!)
	var area_id_ctx: String = ps.current_area if ps != null else ""
	var weak_ctx: int = ps.weakness_stacks if ps != null else 0
	var ch_ctx: int = ps.get_current_chapter_num() if (ps != null and ps.has_method("get_current_chapter_num")) else 0
	var explicit_mood: String = str(nd.get("portrait_mood", ""))
	last_resolved_portrait_mood = "default"
	last_resolved_portrait_path = ""
	if pid != "":
		var norm_pid: String = PrologueTheme.normalize_character_id(pid)
		var mood: String = PrologueTheme.infer_dialogue_mood(norm_pid, _full_text, area_id_ctx, weak_ctx, explicit_mood, ch_ctx)
		last_resolved_portrait_mood = mood
		last_resolved_portrait_path = PrologueTheme.resolve_portrait_path(norm_pid, mood)
		var ptex: Texture2D = PrologueTheme.load_portrait_for_mood(norm_pid, mood)
		var atex: Texture2D = PrologueTheme.load_avatar(norm_pid)
		_avatar_frame.visible = (ptex == null and atex != null)
		_avatar_rect.texture = atex
		if norm_pid == "417":
			var changed_l: bool = (_left_pid != norm_pid or _left_portrait.texture != ptex)
			_left_pid = norm_pid
			_active_side = "left"
			_left_portrait.texture = ptex
			_left_portrait.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_right_portrait.modulate = Color(0.58, 0.62, 0.72, 0.85)
			if changed_l:
				_portrait_enter_t = 1.0 if DisplayServer.get_name() == "headless" else 0.0
		else:
			var changed_r: bool = (_right_pid != norm_pid or _right_portrait.texture != ptex)
			_right_pid = norm_pid
			_active_side = "right"
			_right_portrait.texture = ptex
			_right_portrait.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_left_portrait.modulate = Color(0.58, 0.62, 0.72, 0.85)
			if changed_r:
				_portrait_enter_t = 1.0 if DisplayServer.get_name() == "headless" else 0.0
	else:
		_active_side = ""
		_avatar_frame.visible = false
		_left_portrait.modulate = Color(0.55, 0.60, 0.70, 0.70)
		_right_portrait.modulate = Color(0.55, 0.60, 0.70, 0.70)

	_left_portrait.visible = (_left_portrait.texture != null)
	_right_portrait.visible = (_right_portrait.texture != null)
	_update_portrait_presence(0.0)

	_shown_chars = 0.0
	_display_text = _full_text
	_typing_done = (DisplayServer.get_name() == "headless" or chars_per_sec >= 999.0)
	_text_lbl.text = _display_text if _typing_done else ""
	_refresh_choices_visibility()
	_fit_box_to_text()
	_play_line_voice(nd, raw_speaker, pid, bool(nd.get("bank_fallback", true)))
	node_event_triggered.emit(nd)


static func load_audio_stream_from_path(res_path: String) -> AudioStream:
	if res_path == "":
		return null
	if ResourceLoader.exists(res_path):
		var s: AudioStream = ResourceLoader.load(res_path) as AudioStream
		if s != null:
			return s
	if FileAccess.file_exists(res_path):
		var abs_p: String = ProjectSettings.globalize_path(res_path)
		if res_path.ends_with(".wav"):
			return AudioStreamWAV.load_from_file(abs_p)
		if res_path.ends_with(".mp3"):
			return AudioStreamMP3.load_from_file(abs_p)
		if res_path.ends_with(".ogg"):
			return AudioStreamOggVorbis.load_from_file(abs_p)
	return null


static func resolve_voice_path_for_node(dialogue_id: String, node_index: int, nd: Dictionary = {}) -> String:
	# 1. Direct "voice" / "voice_path" field on the dialogue line dictionary
	var explicit_v: String = str(nd.get("voice", nd.get("voice_path", ""))).strip_edges()
	if explicit_v != "" and (FileAccess.file_exists(explicit_v) or ResourceLoader.exists(explicit_v)):
		return explicit_v
	# 2. voice_manifest.json v3_index / voices_v3 / legacy lines lookup via ChapterCampaignDirector
	if dialogue_id != "":
		var resolved_v3: String = ChapterCampaignDirector.resolve_voice_path(dialogue_id, node_index, explicit_v)
		if resolved_v3 != "":
			return resolved_v3
	# 3. Direct legacy MP3 path check
	if dialogue_id != "":
		var line_path: String = "res://assets/prologue/voice/lines/%s_%d.mp3" % [dialogue_id, node_index]
		if ResourceLoader.exists(line_path) or FileAccess.file_exists(line_path):
			return line_path
	return ""


func resolve_voice_stream_for_node(
	dialogue_id: String,
	node_index: int,
	nd: Dictionary = {},
	allow_bank: bool = true
) -> AudioStream:
	var vpath: String = resolve_voice_path_for_node(dialogue_id, node_index, nd)
	if vpath != "":
		var st: AudioStream = load_audio_stream_from_path(vpath)
		if st != null:
			return st
	if not allow_bank:
		return null
	var raw_speaker: String = str(nd.get("speaker", ""))
	var pid: String = str(nd.get("portrait_id", ""))
	if pid == "" and raw_speaker != "":
		pid = _infer_portrait_id(raw_speaker)
	var bank_id: String = _voice_bank_id(raw_speaker, pid)
	if bank_id != "":
		for i: int in range(3):
			var p: String = "res://assets/prologue/voice/banks/%s_%d.mp3" % [bank_id, i]
			if ResourceLoader.exists(p) or FileAccess.file_exists(p):
				var s2: AudioStream = load_audio_stream_from_path(p)
				if s2 != null:
					return s2
	return null


func _voice_for_node(raw_speaker: String, pid: String, allow_bank: bool = true) -> AudioStream:
	var nd: Dictionary = _nodes[_node_idx] if (_node_idx >= 0 and _node_idx < _nodes.size()) else { "speaker": raw_speaker, "portrait_id": pid }
	return resolve_voice_stream_for_node(_dialogue_id, _node_idx, nd, allow_bank)


func _voice_bank_id(raw_speaker: String, pid: String) -> String:
	if pid != "":
		return pid
	if raw_speaker.begins_with("418"):
		return "418"
	if raw_speaker.begins_with("417"):
		return "417"
	return ""


func stop_voice() -> void:
	if _voice_player != null:
		_voice_player.stop()


func _play_line_voice(nd: Dictionary, raw_speaker: String, pid: String, allow_bank: bool = true) -> void:
	_has_voice_line = false
	last_resolved_voice_path = ""
	last_resolved_voice_stream = null
	if _voice_player == null:
		return
	_voice_player.stop()
	var vpath: String = resolve_voice_path_for_node(_dialogue_id, _node_idx, nd)
	var stream: AudioStream = resolve_voice_stream_for_node(_dialogue_id, _node_idx, nd, allow_bank)
	if stream == null:
		var _unused_sp: String = raw_speaker + pid
		return
	_has_voice_line = true
	last_resolved_voice_path = vpath
	last_resolved_voice_stream = stream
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
	if speaker.begins_with("417") or speaker.begins_with("江渡"):
		return "417"
	if speaker.begins_with("418") or speaker.begins_with("苏未晞") or speaker.begins_with("苏昧晞"):
		return "418"
	if speaker.begins_with("凡恩") or speaker.begins_with("范恩"):
		return "fann"
	if speaker.begins_with("门房老李") or speaker == "老李":
		return "old_li"
	if speaker.begins_with("老陈") or speaker.begins_with("陈守义"):
		return "chen"
	if speaker.begins_with("托马"):
		return "toma"
	if speaker.begins_with("伊内斯"):
		return "ines"
	if speaker.begins_with("苗岚"):
		return "miao"
	if speaker == "7" or speaker == "7 号" or speaker == "7号" or speaker == "七" or speaker.begins_with("7（") or speaker.begins_with("七（"):
		return "seven"
	if speaker.begins_with("林砚"):
		return "linyan"
	if speaker.begins_with("312"):
		return "312"
	if speaker == "老板" or speaker == "情报商":
		return "merchant"
	if speaker == "孩子":
		return "child"
	if speaker == "维修工" or speaker == "船工":
		return "worker"
	# 第一章：园丁（旧环境控制主机）
	if speaker == "园丁" or speaker.begins_with("园丁"):
		return "gardener"
	# 第十二/十三章：井主 / 天幕·牧者
	if speaker == "井主" or speaker.begins_with("井主") or speaker.begins_with("天幕·牧者") or speaker.begins_with("牧者"):
		return "well_master"
	# 第十四章：守巢者
	if speaker == "守巢者" or speaker.begins_with("守巢者"):
		return "keeper"
	return ""


## 非人/机关类说话人，用右侧立绘位显示（而非 417 的左侧）
func _speaker_is_machine(speaker: String) -> bool:
	return speaker == "园丁" or speaker.begins_with("园丁") \
		or speaker == "井主" or speaker.begins_with("井主") or speaker.begins_with("天幕·牧者") \
		or speaker == "守巢者" or speaker.begins_with("守巢者")


func _refresh_choices_visibility() -> void:
	for ch: Node in _choices_box.get_children():
		ch.queue_free()
	var show_choices: bool = (_typing_done and _node_idx == _nodes.size() - 1 and not _choices.is_empty())
	_choices_box.visible = show_choices
	_hint_lbl.visible = not show_choices
	if show_choices:
		var ps_c: PrologueStateManager = get_node_or_null("/root/PrologueState") as PrologueStateManager
		for c: Dictionary in _choices:
			var cid: String = str(c.get("id", ""))
			var btn: Button = Button.new()
			var raw_lbl: String = str(c.get("label", cid))
			btn.text = ps_c.format_display_text(raw_lbl, "417", true) if ps_c != null else raw_lbl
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


func _update_portrait_presence(delta: float) -> void:
	if _left_portrait == null or _right_portrait == null:
		return
	if DisplayServer.get_name() == "headless":
		_portrait_enter_t = 1.0
		_left_portrait.offset_left = 28.0
		_left_portrait.offset_right = 418.0
		_left_portrait.offset_top = -658.0
		_left_portrait.offset_bottom = -162.0
		_right_portrait.offset_left = -418.0
		_right_portrait.offset_right = -28.0
		_right_portrait.offset_top = -658.0
		_right_portrait.offset_bottom = -162.0
		return
	_portrait_anim_t += delta
	_portrait_enter_t = minf(1.0, _portrait_enter_t + delta * 5.2)
	var ease_out: float = 1.0 - pow(1.0 - _portrait_enter_t, 3.0)
	var slide_px: float = (1.0 - ease_out) * 26.0
	var breathe_px: float = sin(_portrait_anim_t * 2.1) * 2.8
	var l_slide: float = -slide_px if _active_side == "left" else 0.0
	var l_bob: float = breathe_px if _active_side == "left" else 0.0
	_left_portrait.offset_left = 28.0 + l_slide
	_left_portrait.offset_right = 418.0 + l_slide
	_left_portrait.offset_top = -658.0 + l_bob
	_left_portrait.offset_bottom = -162.0 + l_bob
	var r_slide: float = slide_px if _active_side == "right" else 0.0
	var r_bob: float = breathe_px if _active_side == "right" else 0.0
	_right_portrait.offset_left = -418.0 + r_slide
	_right_portrait.offset_right = -28.0 + r_slide
	_right_portrait.offset_top = -658.0 + r_bob
	_right_portrait.offset_bottom = -162.0 + r_bob


func _process(delta: float) -> void:
	if not _is_open or _paused_for_modal:
		return
	_update_portrait_presence(delta)
	if _typing_done:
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
