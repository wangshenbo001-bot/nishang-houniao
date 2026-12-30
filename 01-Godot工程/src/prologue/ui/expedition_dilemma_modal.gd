class_name ExpeditionDilemmaModal
extends Control

## v3.0 Mature Hard-Sci-Fi Tactical Expedition Dilemma Modal (28 Events across CH01-CH14).
## - Driven by ExpeditionEventEngine & res://data/chapter_deep_campaigns.json.
## - Plays 100% live character voice audio for every intro line on GameSettingsV3.BUS_VOICE.
## - Displays risk/reward choices with affordability guards, applies deltas cleanly to PrologueStateManager,
##   and respects the zero-freeze is_world_movement_blocked() invariant!

signal dilemma_resolved(event_id: String, choice_id: String, result: Dictionary)
signal closed

var _event_engine: ExpeditionEventEngine = null
var _p_state: PrologueStateManager = null
var _wild_spawner: PeriodicWildSpawner = null
var _gd: GameData = null

var _event_data: Dictionary = {}
var _intro_lines: Array[Dictionary] = []
var _intro_voice_idx: int = 0
var _resolved: bool = false

var _voice_player: AudioStreamPlayer = null
var last_voice_path: String = ""
var last_voice_stream: AudioStream = null
var last_resolved_portrait_mood: String = "default"
var last_resolved_portrait_path: String = ""

var _chapter_lbl: Label = null
var _title_lbl: Label = null
var _portrait_rect: TextureRect = null
var _narrative_lbl: Label = null
var _voice_btn: Button = null
var _choices_vb: VBoxContainer = null
var _outcome_panel: PanelContainer = null
var _outcome_lbl: Label = null
var _continue_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.022, 0.044, 0.84)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	panel.custom_minimum_size = Vector2(880.0, 540.0)
	panel.header_plate_enabled = true
	panel.configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.022, 0.046, 0.088, 0.92),
		22, 18, 20.0, 24.0, "// EXPEDITION.DILEMMA", true, true
	)
	center.add_child(panel)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 12)
	panel.add_child(root_vb)

	var hdr_hb: HBoxContainer = HBoxContainer.new()
	hdr_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(hdr_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr_hb.add_child(title_vb)

	_chapter_lbl = Label.new()
	_chapter_lbl.text = "DEEP SECTOR // 纵深探险抉择终端"
	V2MetaUiChrome.style_cyber_telemetry(_chapter_lbl, 11, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(_chapter_lbl)

	_title_lbl = Label.new()
	_title_lbl.text = "深空战术抉择"
	V2MetaUiChrome.style_cyber_title(_title_lbl, 24, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(_title_lbl)

	_voice_btn = Button.new()
	_voice_btn.text = "▶ 下一段语音"
	_voice_btn.custom_minimum_size = Vector2(132.0, 34.0)
	V2MetaUiChrome.style_cyber_button(_voice_btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD)
	_voice_btn.pressed.connect(_play_next_intro_voice)
	hdr_hb.add_child(_voice_btn)

	# Body row: Speaker portrait + narrative panel
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.add_theme_constant_override("separation", 16)
	root_vb.add_child(body_hb)

	var port_frame: PanelContainer = PanelContainer.new()
	port_frame.custom_minimum_size = Vector2(168.0, 214.0)
	port_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.020, 0.044, 0.078, 0.56), Color(0.84, 0.68, 0.34, 0.58), 1, 8, 2, 2))
	body_hb.add_child(port_frame)

	_portrait_rect = TextureRect.new()
	_portrait_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	port_frame.add_child(_portrait_rect)

	var narr_scroll: ScrollContainer = ScrollContainer.new()
	narr_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	narr_scroll.custom_minimum_size = Vector2(0.0, 178.0)
	narr_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_hb.add_child(narr_scroll)

	_narrative_lbl = Label.new()
	_narrative_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_narrative_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_narrative_lbl, 16, Color("#F2F8FF"), false)
	narr_scroll.add_child(_narrative_lbl)

	# Choices container
	_choices_vb = VBoxContainer.new()
	_choices_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_choices_vb.add_theme_constant_override("separation", 8)
	root_vb.add_child(_choices_vb)

	# Outcome container (shown after resolving a choice)
	_outcome_panel = V2MetaUiChrome.CyberArmorPanel.new()
	_outcome_panel.visible = false
	(_outcome_panel as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_EMERALD_NEON,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.022, 0.068, 0.084, 0.90),
		16, 12, 12.0, 14.0, "// OUTCOME", false, false
	)
	root_vb.add_child(_outcome_panel)

	var out_vb: VBoxContainer = VBoxContainer.new()
	out_vb.add_theme_constant_override("separation", 10)
	_outcome_panel.add_child(out_vb)

	_outcome_lbl = Label.new()
	_outcome_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_outcome_lbl, 15, Color("#ECFFF6"), false)
	out_vb.add_child(_outcome_lbl)

	_continue_btn = Button.new()
	_continue_btn.text = "确认并继续推进 [Space / Esc]"
	_continue_btn.custom_minimum_size = Vector2(240.0, 40.0)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	PrologueTheme.style_primary_button(_continue_btn)
	_continue_btn.pressed.connect(close_modal)
	out_vb.add_child(_continue_btn)

	GameSettingsV3.ensure_audio_buses()
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "DilemmaVoicePlayer"
	_voice_player.bus = GameSettingsV3.BUS_VOICE
	_voice_player.volume_db = -4.0
	_voice_player.finished.connect(_on_voice_finished)
	add_child(_voice_player)


func open_dilemma(
	event_id: String,
	event_engine: ExpeditionEventEngine,
	p_state: PrologueStateManager,
	gd: GameData = null,
	wild_spawner: PeriodicWildSpawner = null
) -> bool:
	_event_engine = event_engine
	_p_state = p_state
	_gd = gd
	_wild_spawner = wild_spawner
	if _event_engine == null:
		return false
	_event_data = _event_engine.get_event(event_id)
	if _event_data.is_empty():
		return false
	_resolved = false
	_intro_lines.clear()
	var paragraphs: Array[String] = []
	for ln_raw: Variant in (_event_data.get("intro", []) as Array):
		if typeof(ln_raw) != TYPE_DICTIONARY:
			continue
		var ln: Dictionary = (ln_raw as Dictionary).duplicate(true)
		_intro_lines.append(ln)
		var raw_sp: String = str(ln.get("speaker", "系统"))
		var sp: String = _p_state.resolve_speaker_title(raw_sp) if _p_state != null else raw_sp
		var txt: String = str(ln.get("text", ""))
		if _p_state != null:
			txt = _p_state.format_display_text(txt, raw_sp)
		paragraphs.append("【%s】%s" % [sp, txt])

	var ch_num: int = int(_event_data.get("chapter_num", 1))
	_chapter_lbl.text = "CH%02d DEEP SECTOR // 纵深硬科幻战术抉择" % ch_num
	var raw_title: String = str(_event_data.get("title", event_id))
	_title_lbl.text = _p_state.format_display_text(raw_title, "", true) if _p_state != null else raw_title
	_narrative_lbl.text = "\n\n".join(paragraphs)

	var main_sp: String = str(_event_data.get("speaker", "417"))
	var pid: String = _infer_pid(main_sp)
	var area_ctx: String = _p_state.current_area if _p_state != null else "deep_sector"
	var weak_ctx: int = _p_state.weakness_stacks if _p_state != null else 0
	var explicit_mood: String = str(_event_data.get("portrait_mood", ""))
	var mood: String = PrologueTheme.infer_dialogue_mood(pid, _narrative_lbl.text, area_ctx, weak_ctx, explicit_mood, ch_num)
	last_resolved_portrait_mood = mood
	last_resolved_portrait_path = PrologueTheme.resolve_portrait_path(pid, mood)
	var ptex: Texture2D = PrologueTheme.load_portrait_for_mood(pid, mood) if pid != "" else null
	if ptex == null and pid != "":
		ptex = PrologueTheme.load_avatar(pid)
	_portrait_rect.texture = ptex

	_outcome_panel.visible = false
	_choices_vb.visible = true
	_rebuild_choice_buttons()

	visible = true
	_intro_voice_idx = 0
	_play_intro_voice_at(0)
	return true


func _rebuild_choice_buttons() -> void:
	for ch: Node in _choices_vb.get_children():
		_choices_vb.remove_child(ch)
		ch.queue_free()
	var evid: String = str(_event_data.get("id", ""))
	var player_snap: Dictionary = _build_player_state_snapshot()
	for c_raw: Variant in (_event_data.get("choices", []) as Array):
		if typeof(c_raw) != TYPE_DICTIONARY:
			continue
		var c: Dictionary = c_raw as Dictionary
		var cid: String = str(c.get("id", ""))
		var check: Dictionary = _event_engine.can_select_choice(evid, cid, player_snap)
		var can_pick: bool = bool(check.get("ok", false))
		var raw_clbl: String = str(c.get("label", cid))
		var fmt_clbl: String = _p_state.format_display_text(raw_clbl, "417", true) if _p_state != null else raw_clbl
		var btn: Button = Button.new()
		btn.text = fmt_clbl if can_pick else ("%s（信用点不足）" % fmt_clbl)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0.0, 48.0)
		btn.disabled = not can_pick
		if can_pick:
			V2MetaUiChrome.style_cyber_button(btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.032, 0.068, 0.124, 0.92), 14, 8, 10.0, 12.0, false)
			var cid_local: String = cid
			btn.pressed.connect(func() -> void: select_choice(cid_local))
		else:
			V2MetaUiChrome.style_cyber_button(btn, Color("#3A4C5E"), Color("#687B90"), Color(0.025, 0.04, 0.07, 0.72), 14, 8, 10.0, 12.0, false)
		_choices_vb.add_child(btn)


func _build_player_state_snapshot() -> Dictionary:
	if _p_state == null:
		return { "hp": 6500, "max_hp": 6500, "star_credits": 9999 }
	var hp_info: Dictionary = _p_state.get_effective_battle_hp_params(6500)
	return {
		"hp": int(hp_info.get("player_hp", 6500)),
		"max_hp": int(hp_info.get("player_max_hp", 6500)),
		"star_credits": _p_state.shards,
	}


func select_choice(choice_id: String) -> Dictionary:
	if _resolved or _event_engine == null or _event_data.is_empty():
		return { "ok": false, "reason": "not_ready" }
	var evid: String = str(_event_data.get("id", ""))
	var snap: Dictionary = _build_player_state_snapshot()
	var res: Dictionary = _event_engine.resolve_choice(evid, choice_id, snap)
	if not bool(res.get("ok", false)):
		return res
	_resolved = true

	var summary_parts: Array[String] = []
	if _p_state != null:
		var cred_d: int = int(res.get("credits_delta", 0))
		if cred_d > 0:
			_p_state.add_shards(cred_d)
			summary_parts.append("星际信用点 +%d" % cred_d)
		elif cred_d < 0:
			_p_state.shards = maxi(0, _p_state.shards + cred_d)
			_p_state.shards_changed.emit(_p_state.shards)
			summary_parts.append("星际信用点 %d" % cred_d)

		var dust_d: int = int(res.get("dust_delta", 0))
		if dust_d != 0:
			_p_state.entropy_dust = maxi(0, _p_state.entropy_dust + dust_d)
			summary_parts.append("逆熵晶尘 %+d" % dust_d)

		var mat_id: String = str(res.get("material_id", ""))
		var mat_qty: int = int(res.get("material_qty", 0))
		if mat_id != "" and mat_qty > 0:
			_p_state.add_planet_material(mat_id, mat_qty)
			var mname: String = str(_gd.get_planet_material(mat_id).get("name", mat_id)) if _gd != null else mat_id
			summary_parts.append("%s ×%d" % [mname, mat_qty])

		var hp_d: int = int(res.get("hp_delta", 0))
		if hp_d != 0:
			var delta_permille: int = int(roundf(float(hp_d) / 6500.0 * 1000.0))
			_p_state.current_hp_ratio_permille = clampi(_p_state.current_hp_ratio_permille + delta_permille, 250, 1000)
			_p_state.weakness_changed.emit(_p_state.weakness_stacks, _p_state.current_hp_ratio_permille)
			summary_parts.append("生命状态 %+d%%" % int(roundf(float(delta_permille) / 10.0)))

		var bp_shards: int = int(res.get("blueprint_shards", 0))
		if bp_shards > 0:
			summary_parts.append("卡牌蓝图碎片 +%d" % bp_shards)
			var cur_bp: int = int(_p_state.get_flag("v3_dilemma_blueprint_shards", 0)) + bp_shards
			if cur_bp >= 3 and _gd != null:
				cur_bp -= 3
				var ch_d: Dictionary = ChapterCampaignDirector.get_chapter(int(res.get("chapter_num", 1)))
				var w_pool: Array = (ch_d.get("wild_encounter_ids", {}) as Dictionary).get("blueprint_shard_pool", []) as Array
				for cid_v: Variant in w_pool:
					var cid_s: String = str(cid_v)
					if cid_s != "" and _gd.cards.has(cid_s) and int(_p_state.card_collection.get(cid_s, 0)) == 0:
						_p_state.grant_collection_card(cid_s, 1)
						summary_parts.append("蓝图重组解锁新卡《%s》" % str(_gd.get_card(cid_s).get("name", cid_s)))
						break
			_p_state.set_flag("v3_dilemma_blueprint_shards", cur_bp)

		var buff_flag: String = str(res.get("buff_flag", ""))
		if buff_flag != "":
			_p_state.set_flag(buff_flag, true)
			summary_parts.append("战术增益已写入航行记录")

		_p_state.save_game()

	var out_txt: String = str(res.get("outcome", ""))
	if _p_state != null:
		out_txt = _p_state.format_display_text(out_txt, "", true)
	if not summary_parts.is_empty():
		out_txt += "\n\n【结算收益】" + " ｜ ".join(summary_parts)
	_outcome_lbl.text = out_txt
	_choices_vb.visible = false
	_outcome_panel.visible = true
	dilemma_resolved.emit(evid, choice_id, res)
	return res


func is_voice_stream_active() -> bool:
	if not visible or _voice_player == null:
		return false
	return _voice_player.playing or (_voice_player.stream != null and last_voice_stream != null)


func _play_intro_voice_at(idx: int) -> void:
	last_voice_path = ""
	last_voice_stream = null
	if _voice_player == null or idx < 0 or idx >= _intro_lines.size():
		return
	var ln: Dictionary = _intro_lines[idx]
	var evid: String = str(_event_data.get("id", ""))
	var vpath: String = PrologueDialogueBox.resolve_voice_path_for_node(evid, idx, ln)
	var st: AudioStream = PrologueDialogueBox.load_audio_stream_from_path(vpath)
	if st == null:
		var sp_id: String = _infer_pid(str(ln.get("speaker", _event_data.get("speaker", "417"))))
		var bank_p: String = "res://assets/prologue/voice/banks/%s_0.mp3" % sp_id
		st = PrologueDialogueBox.load_audio_stream_from_path(bank_p)
		if st != null:
			vpath = bank_p
	if st == null:
		return
	GameSettingsV3.ensure_audio_buses()
	_voice_player.bus = GameSettingsV3.BUS_VOICE
	last_voice_path = vpath
	last_voice_stream = st
	_voice_player.stop()
	_voice_player.stream = st
	_voice_player.play()


func _play_next_intro_voice() -> void:
	if _intro_lines.is_empty():
		return
	_intro_voice_idx = (_intro_voice_idx + 1) % _intro_lines.size()
	_play_intro_voice_at(_intro_voice_idx)


func _on_voice_finished() -> void:
	if not visible or _resolved:
		return
	if _intro_voice_idx + 1 < _intro_lines.size():
		_intro_voice_idx += 1
		_play_intro_voice_at(_intro_voice_idx)


func close_modal() -> void:
	if _voice_player != null:
		_voice_player.stop()
	if not visible:
		return
	visible = false
	closed.emit()


func _infer_pid(sp: String) -> String:
	if sp.begins_with("417") or sp.begins_with("江渡"): return "417"
	if sp.begins_with("418") or sp.begins_with("苏未晞") or sp.begins_with("苏昧晞"): return "418"
	if sp.begins_with("老陈") or sp.begins_with("陈守义"): return "chen"
	if sp.begins_with("托马"): return "toma"
	if sp.begins_with("伊内斯"): return "ines"
	if sp.begins_with("苗岚"): return "miao"
	if sp == "7" or sp == "7 号" or sp == "7号" or sp == "七" or sp.begins_with("7（") or sp.begins_with("七（"): return "seven"
	if sp.begins_with("林砚"): return "linyan"
	if sp.begins_with("312"): return "312"
	if sp.begins_with("凡恩") or sp.begins_with("范恩"): return "fann"
	if sp.begins_with("井主") or sp.begins_with("天幕·牧者") or sp.begins_with("牧者"): return "well_master"
	if sp.begins_with("守巢者"): return "keeper"
	return "417"


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				close_modal()
			elif _resolved and (ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER):
				get_viewport().set_input_as_handled()
				close_modal()
