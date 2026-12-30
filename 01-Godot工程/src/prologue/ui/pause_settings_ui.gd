class_name ProloguePauseSettingsModal
extends Control

signal closed
signal return_to_title_requested
signal text_speed_changed(chars_per_sec: float)
signal arrow_toggled(enabled: bool)
signal save_slot_requested(slot_idx: int)
signal load_slot_requested(slot_idx: int)
signal keybinds_changed

var _audio: PrologueAudio = null
var _show_pause_section: bool = true

var _panel: PanelContainer = null
var _title_lbl: Label = null
var _close_btn: Button = null
var _status_panel: PanelContainer = null
var _core_lbl: Label = null
var _supplies_lbl: Label = null
var _deck_lbl: Label = null
var _return_btn: Button = null
var settings_content: SettingsPanelContent = null
var _master_pct_lbl: Label = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()
	if _audio != null:
		bind_audio(_audio)


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.010, 0.018, 0.038, 0.82)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = V2MetaUiChrome.CyberArmorPanel.new()
	_panel.custom_minimum_size = Vector2(930.0, 570.0)
	(_panel as V2MetaUiChrome.CyberArmorPanel).header_plate_enabled = true
	(_panel as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		Color(0.022, 0.044, 0.084, 0.86),
		22, 18, 20.0, 24.0, "// ARK.SYS.PAUSE", true, true
	)
	center.add_child(_panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_panel.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.text = "暂停菜单 · 状态与设置"
	V2MetaUiChrome.style_cyber_title(_title_lbl, 23, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	hdr.add_child(_title_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	_close_btn = Button.new()
	_close_btn.text = "继续 [Esc]"
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(_close)
	hdr.add_child(_close_btn)

	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 14)
	vb.add_child(body_hb)

	# Left: Deck / Core / Modules / Supplies status panel (shown during Exploration pause)
	_status_panel = V2MetaUiChrome.CyberArmorPanel.new()
	_status_panel.custom_minimum_size = Vector2(316.0, 0.0)
	_status_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_panel.size_flags_stretch_ratio = 0.78
	(_status_panel as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.024, 0.050, 0.096, 0.84),
		14, 12, 14.0, 16.0, "// LOADOUT.STATUS", false, false
	)
	body_hb.add_child(_status_panel)

	var st_vb: VBoxContainer = VBoxContainer.new()
	st_vb.add_theme_constant_override("separation", 8)
	_status_panel.add_child(st_vb)

	var st_hdr: Label = Label.new()
	st_hdr.text = "当前携带状态"
	V2MetaUiChrome.style_cyber_title(st_hdr, 16, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	st_vb.add_child(st_hdr)

	_core_lbl = Label.new()
	_core_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_core_lbl, 13, Color("#EFF7FF"), false)
	st_vb.add_child(_core_lbl)

	_supplies_lbl = Label.new()
	_supplies_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_supplies_lbl, 13, V2MetaUiChrome.COL_CYBER_CYAN, true)
	st_vb.add_child(_supplies_lbl)

	var deck_scroll: ScrollContainer = ScrollContainer.new()
	deck_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	st_vb.add_child(deck_scroll)

	_deck_lbl = Label.new()
	_deck_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_deck_lbl, 13, Color("#E4F2FC"), false)
	deck_scroll.add_child(_deck_lbl)

	# Right: Full unified Display / Quality / VSync / FPS / Audio / Gameplay Settings
	var set_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	set_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_panel.size_flags_stretch_ratio = 1.22
	set_panel.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		Color(0.024, 0.050, 0.096, 0.84),
		16, 12, 14.0, 16.0, "// SYS.CONFIG", false, false
	)
	body_hb.add_child(set_panel)

	settings_content = SettingsPanelContent.new(true, true)
	settings_content.name = "SettingsPanelContent"
	settings_content.text_speed_changed.connect(func(rate: float) -> void: text_speed_changed.emit(rate))
	settings_content.arrow_toggled.connect(func(en: bool) -> void: arrow_toggled.emit(en))
	settings_content.save_slot_requested.connect(func(slot_idx: int) -> void: save_slot_requested.emit(slot_idx))
	settings_content.load_slot_requested.connect(func(slot_idx: int) -> void: load_slot_requested.emit(slot_idx))
	settings_content.keybinds_changed.connect(func() -> void: keybinds_changed.emit())
	set_panel.add_child(settings_content)
	_master_pct_lbl = settings_content._pct_lbls.get("master", null) as Label

	var foot: HBoxContainer = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var key_pill: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	key_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	key_pill.configure(V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.024, 0.052, 0.096, 0.82), 14, 6, 9.0, 10.0, "", false, false)
	foot.add_child(key_pill)

	var key_lbl: Label = Label.new()
	key_lbl.text = "WASD 移动 / E 交互 / B 军需库 / K 科技树 / M 星图 / Tab 线索 / Alt+Enter 全屏 / Esc 菜单"
	key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	V2MetaUiChrome.style_cyber_telemetry(key_lbl, 12, Color("#A4C6DC"))
	key_pill.add_child(key_lbl)

	_return_btn = Button.new()
	_return_btn.text = "保存并返回标题"
	PrologueTheme.style_danger_button(_return_btn)
	_return_btn.pressed.connect(func() -> void:
		visible = false
		return_to_title_requested.emit()
	)
	foot.add_child(_return_btn)


func bind_audio(audio: PrologueAudio) -> void:
	_audio = audio
	if settings_content != null:
		settings_content.bind_targets(_audio, null, null)


func sync_from_settings() -> void:
	if settings_content != null:
		settings_content.sync_from_settings()


func open_menu(p_state: PrologueStateManager, gd: GameData, in_game: bool) -> void:
	_show_pause_section = in_game
	_status_panel.visible = in_game
	_return_btn.visible = in_game
	if _panel != null:
		_panel.custom_minimum_size = Vector2(920.0, 560.0) if in_game else Vector2(680.0, 520.0)
	_title_lbl.text = "暂停菜单 · 状态与设置" if in_game else "系统设置"
	if _close_btn != null:
		_close_btn.text = "继续 [Esc]" if in_game else "返回 [Esc]"
	if in_game and p_state != null:
		var core_name: String = _resolve_core_cn_name(p_state.core_id, gd)
		var ch_now: int = V2MetaUiChrome.infer_chapter_num(p_state)
		var ep_max_now: int = EpProgression.compute_ep_max("ch%02d" % ch_now, p_state.flags, p_state.modules, p_state.skills, gd)
		var mods_str: String = "无"
		if not p_state.modules.is_empty():
			var mod_names: Array[String] = []
			for mid: String in p_state.modules:
				var mdef: Dictionary = gd.get_module(mid) if gd != null else {}
				mod_names.append(str(mdef.get("name", mid)))
			mods_str = "、".join(mod_names)
		_core_lbl.text = "核心：%s · 熵值上限：%d EP\n模块：%s\n主角：%s · 同伴：%s" % [core_name, ep_max_now, mods_str, p_state.get_hero_display_name(), p_state.get_companion_display_name()]

		# v2.0 3-Tier Resources + Active 3 Equipped Elements
		var preset: Dictionary = p_state.get_active_preset(gd) if gd != null else {}
		var eq_elems: Array = preset.get("elements", []) as Array
		if eq_elems.is_empty():
			eq_elems = p_state.get_unlocked_elements().slice(0, 3)
		var el_cn_list: Array[String] = []
		for ev: Variant in eq_elems:
			el_cn_list.append(V2MetaUiChrome.get_element_name(str(ev)))
		var res_line: String = "星际信用点：%d ｜ 逆熵晶尘：%d ｜ 奇点母核：%d" % [
			p_state.shards,
			p_state.entropy_dust,
			p_state.singularity_cores,
		]
		var elem_line: String = "已挂载三元素：%s" % (" / ".join(el_cn_list) if not el_cn_list.is_empty() else "动能 / 热能 / 重力")
		_supplies_lbl.text = "%s\n%s" % [res_line, elem_line]

		# v2.0 Active 30-Card Tactical Preset & 192-Card Codex Progress
		var preset_cards: Array = preset.get("cards", []) as Array
		var preset_name: String = str(preset.get("name", "战术预设 I"))
		var owned_unique: int = 0
		var total_codex: int = gd.cards.size() if gd != null else 192
		if gd != null:
			for cid_k: String in gd.card_order:
				if int(p_state.card_collection.get(cid_k, 0)) > 0:
					owned_unique += 1
		var counts: Dictionary[String, int] = {}
		var lines: Array[String] = []
		if not preset_cards.is_empty():
			for cv: Variant in preset_cards:
				var cid: String = str(cv)
				counts[cid] = int(counts.get(cid, 0)) + 1
			lines.append("当前战术预设「%s」（%d/30 张 · 图鉴收集 %d/%d）：" % [preset_name, preset_cards.size(), owned_unique, total_codex])
		else:
			for entry: Dictionary in p_state.deck_entries:
				var cid2: String = str(entry.get("card_id", ""))
				counts[cid2] = int(counts.get(cid2, 0)) + 1
			lines.append("当前战术牌组（共 %d 张 · 图鉴收集 %d/%d）：" % [p_state.deck_entries.size(), owned_unique, total_codex])
		var sorted_cids: Array[String] = []
		for ck: String in counts.keys():
			sorted_cids.append(ck)
		sorted_cids.sort_custom(func(a: String, b: String) -> bool:
			var ca: int = int(roundf(float(gd.get_card(a).get("cost", 0)))) if gd != null else 0
			var cb: int = int(roundf(float(gd.get_card(b).get("cost", 0)))) if gd != null else 0
			return ca < cb if ca != cb else a < b
		)
		for cid3: String in sorted_cids:
			var cdef: Dictionary = gd.get_card(cid3) if gd != null else {}
			lines.append(" · %s ×%d" % [str(cdef.get("name", cid3)), int(counts[cid3])])
		_deck_lbl.text = "\n".join(lines)
	if settings_content != null:
		settings_content.set_context(false, p_state, p_state.weakness_stacks if p_state != null else 0)
	sync_from_settings()
	visible = true


static func _resolve_core_cn_name(core_id: String, gd: GameData) -> String:
	if gd != null:
		var cdef: Dictionary = gd.get_starter_core(core_id)
		var nm: String = str(cdef.get("name", ""))
		if nm != "":
			return "逆熵" + nm if not nm.begins_with("逆熵") else nm
	match core_id:
		"furnace":
			return "逆熵熔炉核心"
		"capacitor":
			return "逆熵蓄容核心"
		"prism":
			return "逆熵棱镜核心"
		_:
			return "逆熵熔炉核心"


func _close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if GameSettings.is_fullscreen_toggle_event(ev):
		get_viewport().set_input_as_handled()
		GameSettings.toggle_fullscreen(get_window())
		sync_from_settings()
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close()
