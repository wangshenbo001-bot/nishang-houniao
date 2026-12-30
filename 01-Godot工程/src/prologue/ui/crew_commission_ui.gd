class_name CrewCommissionUI
extends Control
## 《候鸟号船员军需委托台》——接入 EconomyEngine 与 merchant_catalog.json 全部 8 项船员专长委托
## 支持独立船舱弹窗模式（open_commissions）或嵌入星际商人面板标签页模式（set_embedded_mode）。

signal closed
signal commission_completed(commission_id: String, reward_cards: Array[String], cores: int, skill_points: int)
signal planet_locate_requested(planet_id: String)

const CREW_PORTRAIT_MAP: Dictionary = {
	"chen": "chen",
	"toma": "toma",
	"linyan": "linyan",
	"seven": "seven",
	"ines": "ines",
	"miaolan": "miao",
	"418": "418",
	"v312": "312",
}

const CREW_PERK_FLAVOR: Dictionary = {
	"comm_chen_capacitor_weld": "老陈第三车间防松焊：蓄容阵列扩容 + 1 奇点母核 + 1 科技点",
	"comm_toma_riot_retrofit": "托马破阵改装：动量冲锋核心卡 + 1 奇点母核 + 1 科技点",
	"comm_linyan_cryo_optic": "林砚低温光学腔：双温热冲击破盾核心 + 1 奇点母核 + 1 科技点",
	"comm_seven_blueprint_decrypt": "7 旧网黑市破译：超导电容核心卡 + 1 奇点母核 + 1 科技点",
	"comm_ines_star_rations": "伊内斯星际热汤口粮：轨道战前补给卡 + 1 奇点母核 + 1 科技点",
	"comm_miao_bio_serum": "苗岚义体兼容血清：生化生态绽放核心 + 1 奇点母核 + 1 科技点",
	"comm_418_star_atlas": "418 《名字簿》校核：全系顶阶切态形态卡 + 1 奇点母核 + 1 科技点",
	"comm_312_beacon_archive": "312 遗留加密台：辐射超载炉心卡 + 2 奇点母核 + 2 科技点",
}

var _p_state: PrologueStateManager = null
var _gd: GameData = null
var _chapter_override: int = -1
var _embedded: bool = false

var _backdrop: V2MetaUiChrome.TitaniumAstrolabeBackdrop = null
var _frame: PanelContainer = null
var _header_bar: HBoxContainer = null
var _progress_lbl: Label = null
var _wallet_lbl: Label = null
var _feedback_lbl: Label = null
var _grid: GridContainer = null
var _close_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	_backdrop = V2MetaUiChrome.TitaniumAstrolabeBackdrop.new()
	_backdrop.setup(V2MetaUiChrome.BG_MERCHANT, V2MetaUiChrome.COL_ENTROPY_GOLD)
	add_child(_backdrop)

	_frame = V2MetaUiChrome.CyberArmorPanel.new()
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame.offset_left = 20.0
	_frame.offset_right = -20.0
	_frame.offset_top = 16.0
	_frame.offset_bottom = -16.0
	(_frame as V2MetaUiChrome.CyberArmorPanel).header_plate_enabled = true
	(_frame as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.022, 0.044, 0.084, 0.68),
		16, 12, 20.0, 24.0, "// CREW.COMMISSIONS.08", true, true
	)
	add_child(_frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	_frame.add_child(root_vb)

	_header_bar = HBoxContainer.new()
	_header_bar.add_theme_constant_override("separation", 12)
	root_vb.add_child(_header_bar)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 1)
	_header_bar.add_child(title_vb)

	var eye: Label = Label.new()
	eye.text = "QUARTERMASTER COMMISSIONS // 舰内 8 项船员专长委托"
	V2MetaUiChrome.style_cyber_telemetry(eye, 11, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(eye)

	var title_l: Label = Label.new()
	title_l.text = "候鸟号船员军需委托"
	V2MetaUiChrome.style_cyber_title(title_l, 24, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(title_l)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_bar.add_child(sp)

	_progress_lbl = Label.new()
	_progress_lbl.text = "已完成：0 / 8"
	V2MetaUiChrome.style_cyber_title(_progress_lbl, 14, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_COSMIC_VIOLET)
	_header_bar.add_child(_progress_lbl)

	_wallet_lbl = Label.new()
	_wallet_lbl.text = "信用点 0 · 晶尘 0 · 母核 0"
	V2MetaUiChrome.style_cyber_label(_wallet_lbl, 13, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	_header_bar.add_child(_wallet_lbl)

	_close_btn = Button.new()
	_close_btn.text = "关闭 [Esc]"
	_close_btn.custom_minimum_size = Vector2(110.0, 36.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(close_commissions)
	_header_bar.add_child(_close_btn)

	_feedback_lbl = Label.new()
	_feedback_lbl.text = "交付各星特产与通货，协助船员完成专属研发，赢取羁绊核心卡、奇点母核与科技点。"
	V2MetaUiChrome.style_cyber_label(_feedback_lbl, 12, Color("#A2C4D8"), false)
	root_vb.add_child(_feedback_lbl)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(scroll)

	var g_margin: MarginContainer = MarginContainer.new()
	g_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_margin.add_theme_constant_override("margin_right", 6)
	g_margin.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(g_margin)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	g_margin.add_child(_grid)


func set_embedded_mode(embedded: bool) -> void:
	_embedded = embedded
	if _backdrop != null:
		_backdrop.visible = not embedded
	if _header_bar != null:
		_close_btn.visible = not embedded
	if _frame != null:
		var cp: V2MetaUiChrome.CyberArmorPanel = _frame as V2MetaUiChrome.CyberArmorPanel
		if embedded:
			_frame.offset_left = 0.0
			_frame.offset_right = 0.0
			_frame.offset_top = 0.0
			_frame.offset_bottom = 0.0
			if cp != null:
				cp.header_plate_enabled = false
				cp.configure(V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.018, 0.038, 0.074, 0.72), 10, 8, 12.0, 14.0, "", false, false)
		else:
			_frame.offset_left = 20.0
			_frame.offset_right = -20.0
			_frame.offset_top = 16.0
			_frame.offset_bottom = -16.0
			if cp != null:
				cp.header_plate_enabled = true
				cp.configure(V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN, Color(0.022, 0.044, 0.084, 0.68), 16, 12, 20.0, 24.0, "// CREW.COMMISSIONS.08", true, true)


func open_commissions(p_state: PrologueStateManager, gd: GameData = null, chapter_override: int = -1) -> void:
	_p_state = p_state
	_gd = V2MetaUiChrome.ensure_game_data(gd)
	_chapter_override = chapter_override
	visible = true
	refresh_view()


func close_commissions() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_displayed_commission_count() -> int:
	return _grid.get_child_count() if _grid != null else 0


func _effective_chapter() -> int:
	if _chapter_override >= 0:
		return _chapter_override
	return V2MetaUiChrome.infer_chapter_num(_p_state)


func execute_commission_by_id(comm_id: String) -> Dictionary:
	if _p_state == null or _gd == null:
		return { "ok": false, "reason": "no_state" }
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var ch: int = _effective_chapter()
	var res: Dictionary = EconomyEngine.execute_commission(_gd, comm_id, wallet, _p_state.commissions_done, _p_state.card_collection, ch)
	if bool(res.get("ok", false)):
		_p_state.apply_v2_wallet(wallet)
		var sp_gain: int = int(res.get("skill_points", 0))
		if sp_gain > 0:
			_p_state.add_skill_points(sp_gain)
		_p_state.deck_changed.emit()
		_p_state.save_game()
		var rcards: Array[String] = []
		for cv: Variant in (res.get("cards", []) as Array):
			rcards.append(str(cv))
		var comm: Dictionary = _gd.get_crew_commission(comm_id)
		var fmt_crew_fb: String = _p_state.resolve_speaker_title(str(comm.get("crew_name", "")))
		var fmt_title_fb: String = _p_state.format_display_text(str(comm.get("title", "")), "", true)
		_feedback_lbl.text = "委托完成：%s《%s》！获得核心卡 %s + 奇点母核×%d + 科技点×%d。" % [
			fmt_crew_fb,
			fmt_title_fb,
			", ".join(rcards),
			int(res.get("singularity_cores", 0)),
			sp_gain,
		]
		_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		commission_completed.emit(comm_id, rcards, int(res.get("singularity_cores", 0)), sp_gain)
	else:
		_feedback_lbl.text = "暂无法交付：%s" % _format_reason(res)
		_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
	refresh_view()
	return res


func refresh_view() -> void:
	if _grid == null or _p_state == null or _gd == null:
		return
	for ch_node: Node in _grid.get_children():
		_grid.remove_child(ch_node)
		ch_node.queue_free()

	var ch_now: int = _effective_chapter()
	var wallet: Dictionary = _p_state.get_v2_wallet()
	_progress_lbl.text = "已完成：%d / %d" % [_p_state.commissions_done.size(), _gd.crew_commission_order.size()]
	_wallet_lbl.text = "信用点 %d · 晶尘 %d · 母核 %d" % [
		int(wallet.get("star_credits", 0)),
		int(wallet.get("entropy_dust", 0)),
		int(wallet.get("singularity_cores", 0)),
	]

	for comm_id: String in _gd.crew_commission_order:
		var comm: Dictionary = _gd.get_crew_commission(comm_id)
		var chk: Dictionary = EconomyEngine.can_complete_commission(_gd, comm_id, wallet, _p_state.commissions_done, ch_now)
		var done: bool = _p_state.commissions_done.has(comm_id)
		var uch: int = int(roundf(float(comm.get("unlock_chapter", 0))))
		var unlocked: bool = ch_now >= uch
		var card: PanelContainer = _make_commission_card(comm_id, comm, chk, done, unlocked, wallet, ch_now)
		_grid.add_child(card)


func _make_commission_card(
	comm_id: String,
	comm: Dictionary,
	chk: Dictionary,
	done: bool,
	unlocked: bool,
	wallet: Dictionary,
	ch_now: int
) -> PanelContainer:
	var accent_col: Color = V2MetaUiChrome.COL_EMERALD_NEON if done else (V2MetaUiChrome.COL_ENTROPY_GOLD if bool(chk.get("ok", false)) else (V2MetaUiChrome.COL_CYBER_CYAN if unlocked else Color("#304258")))
	var sec_col: Color = V2MetaUiChrome.COL_CYBER_CYAN if done else V2MetaUiChrome.COL_COSMIC_VIOLET
	var bg_col: Color = Color(0.022, 0.068, 0.088, 0.84) if done else (Color(0.024, 0.050, 0.096, 0.84) if unlocked else Color(0.018, 0.032, 0.058, 0.76))
	var pc: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.configure(accent_col, sec_col, bg_col, 14, 10, 14.0, 16.0, "", bool(chk.get("ok", false)), false)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	pc.add_child(vb)

	# Top row: Cyber-Scanner Portrait Badge + Crew Name & Title
	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var crew_id_c: String = str(comm.get("crew_id", ""))
	var linyan_masked: bool = (
		crew_id_c == "linyan"
		and ch_now < 3
		and (_p_state == null or (not _p_state.is_flag_true("ch3_linyan_rescued") and not _p_state.is_flag_true("crew_linyan_joined") and not _p_state.is_flag_true("ch3_proxima_complete")))
	)
	var p_key: String = "" if linyan_masked else str(CREW_PORTRAIT_MAP.get(crew_id_c, ""))

	var pt_wrap: Control = Control.new()
	pt_wrap.custom_minimum_size = Vector2(66.0, 66.0)
	pt_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pt_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(pt_wrap)

	var pt: TextureRect = TextureRect.new()
	pt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pt.offset_left = 3.0
	pt.offset_right = -3.0
	pt.offset_top = 3.0
	pt.offset_bottom = -3.0
	pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if p_key != "":
		var c_av: Texture2D = PrologueTheme.load_avatar(p_key)
		pt.texture = c_av if c_av != null else PrologueTheme.load_portrait(p_key)
	else:
		pt.texture = PrologueTheme.load_tex_optional("res://assets/icons/map_clue.png")
	pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pt_wrap.add_child(pt)

	var pt_ov: Control = Control.new()
	pt_ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pt_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pcol_b: Color = accent_col
	pt_ov.draw.connect(func() -> void:
		var ar: Rect2 = Rect2(Vector2.ZERO, pt_ov.size)
		pt_ov.draw_rect(ar, V2MetaUiChrome.COL_INK_DEEP, false, 2.4)
		pt_ov.draw_rect(ar.grow(-1.0), Color(pcol_b.r, pcol_b.g, pcol_b.b, 0.72), false, 1.2)
		var bl: float = 10.0
		pt_ov.draw_polyline(PackedVector2Array([Vector2(0.0, bl), Vector2.ZERO, Vector2(bl, 0.0)]), pcol_b, 2.0)
		pt_ov.draw_polyline(PackedVector2Array([Vector2(ar.size.x - bl, 0.0), Vector2(ar.size.x, 0.0), Vector2(ar.size.x, bl)]), pcol_b, 2.0)
		pt_ov.draw_polyline(PackedVector2Array([Vector2(0.0, ar.size.y - bl), Vector2(0.0, ar.size.y), Vector2(bl, ar.size.y)]), pcol_b, 2.0)
		pt_ov.draw_polyline(PackedVector2Array([Vector2(ar.size.x - bl, ar.size.y), Vector2(ar.size.x, ar.size.y), Vector2(ar.size.x, ar.size.y - bl)]), pcol_b, 2.0)
	)
	pt_wrap.add_child(pt_ov)

	var hvb: VBoxContainer = VBoxContainer.new()
	hvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hvb.alignment = BoxContainer.ALIGNMENT_CENTER
	hvb.add_theme_constant_override("separation", 2)
	hdr.add_child(hvb)

	var crew_lbl: Label = Label.new()
	var uch: int = int(roundf(float(comm.get("unlock_chapter", 0))))
	var raw_crew_n: String = "待入队船员" if linyan_masked else str(comm.get("crew_name", ""))
	var fmt_crew_n: String = _p_state.resolve_speaker_title(raw_crew_n) if (_p_state != null and not linyan_masked) else raw_crew_n
	crew_lbl.text = "%s  ·  CH%02d+" % [fmt_crew_n, uch]
	V2MetaUiChrome.style_cyber_telemetry(crew_lbl, 12, V2MetaUiChrome.COL_CYBER_CYAN)
	hvb.add_child(crew_lbl)

	var t_lbl: Label = Label.new()
	var raw_title_c: String = "【未入队船员专长委托】" if linyan_masked else str(comm.get("title", comm_id))
	t_lbl.text = _p_state.format_display_text(raw_title_c, "", true) if _p_state != null else raw_title_c
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_title(t_lbl, 16, V2MetaUiChrome.COL_ENTROPY_GOLD if unlocked else Color("#7A90A4"), accent_col)
	hvb.add_child(t_lbl)

	# Story dialogue vignette
	var story_l: Label = Label.new()
	var raw_story_c: String = str(comm.get("story_note", "")) if unlocked else "航程推进至 CH%02d 后由船员发起该项专长委托。" % uch
	story_l.text = _p_state.format_display_text(raw_story_c, "", true) if _p_state != null else raw_story_c
	story_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(story_l, 12, Color("#FFF7E4") if unlocked else Color("#788DA2"), false)
	vb.add_child(story_l)

	# Glowing Required Cost Chips
	var cost_flow: HFlowContainer = HFlowContainer.new()
	cost_flow.add_theme_constant_override("h_separation", 5)
	cost_flow.add_theme_constant_override("v_separation", 4)
	vb.add_child(cost_flow)

	var c_cred: int = int(roundf(float(comm.get("cost_credits", 0))))
	var c_dust: int = int(roundf(float(comm.get("cost_dust", 0))))
	_add_comm_chip(cost_flow, "信用点 %d/%d" % [int(wallet.get("star_credits", 0)), c_cred], V2MetaUiChrome.COL_ENTROPY_GOLD, int(wallet.get("star_credits", 0)) >= c_cred)
	_add_comm_chip(cost_flow, "晶尘 %d/%d" % [int(wallet.get("entropy_dust", 0)), c_dust], V2MetaUiChrome.COL_CYBER_CYAN, int(wallet.get("entropy_dust", 0)) >= c_dust)
	var cmats: Dictionary = comm.get("cost_materials", {}) as Dictionary
	var first_short_planet: String = ""
	for mid_var: Variant in cmats.keys():
		var mid: String = str(mid_var)
		var need: int = int(roundf(float(cmats[mid_var])))
		var owned: int = EconomyEngine.get_material_qty(wallet, mid)
		var mdef: Dictionary = _gd.get_planet_material(mid)
		var mcol: Color = Color(str(mdef.get("color", "#00E5FF")))
		_add_comm_chip(cost_flow, "%s %d/%d" % [str(mdef.get("name", mid)), owned, need], mcol, owned >= need)
		if owned < need and first_short_planet == "":
			first_short_planet = str(mdef.get("planet_id", ""))

	# Permanent reward preview
	var rew_cards: Array[String] = []
	for rc: Variant in (comm.get("reward_cards", []) as Array):
		var cdef: Dictionary = _gd.get_card(str(rc))
		rew_cards.append("《%s》" % str(cdef.get("name", str(rc))))
	var rew_l: Label = Label.new()
	rew_l.text = "★ 永久回报：%s · 奇点母核×%d · 科技点×%d" % [
		", ".join(rew_cards),
		int(roundf(float(comm.get("reward_singularity_cores", 0)))),
		int(roundf(float(comm.get("reward_skill_points", 0)))),
	]
	rew_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(rew_l, 12, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	vb.add_child(rew_l)

	# Action row
	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 8)
	vb.add_child(act_hb)

	if first_short_planet != "" and not done:
		var loc_b: Button = Button.new()
		loc_b.text = "定位 %s" % V2MetaUiChrome.get_planet_display_name(first_short_planet, ch_now)
		loc_b.add_theme_font_size_override("font_size", 11)
		V2MetaUiChrome.style_cyber_button(loc_b, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.032, 0.068, 0.122, 0.90), 8, 3, 7.0, 7.0, false)
		var pid_local: String = first_short_planet
		loc_b.pressed.connect(func() -> void: planet_locate_requested.emit(pid_local))
		act_hb.add_child(loc_b)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_hb.add_child(sp)

	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(138.0, 34.0)
	if done:
		btn.text = "✓ 已完成委托"
		btn.disabled = true
		V2MetaUiChrome.style_cyber_button(btn, V2MetaUiChrome.COL_EMERALD_NEON, V2MetaUiChrome.COL_EMERALD_NEON)
	elif bool(chk.get("ok", false)):
		btn.text = "交付委托"
		PrologueTheme.style_primary_button(btn)
		var cid_local: String = comm_id
		btn.pressed.connect(func() -> void: execute_commission_by_id(cid_local))
	else:
		btn.text = _format_reason(chk)
		btn.disabled = true
		V2MetaUiChrome.style_cyber_button(btn, Color("#34465C"), Color("#687B90"))
	act_hb.add_child(btn)
	return pc


func _add_comm_chip(parent: Container, txt: String, col: Color, ok: bool) -> void:
	var chip: PanelContainer = PanelContainer.new()
	var bd: Color = col if ok else V2MetaUiChrome.COL_CRIMSON_NEON
	chip.add_theme_stylebox_override("panel", PrologueTheme.make_pill(Color(bd.r * 0.14, bd.g * 0.16, bd.b * 0.22, 0.88), bd, 8, 2))
	var l: Label = Label.new()
	l.text = txt
	V2MetaUiChrome.style_cyber_label(l, 11, col.lightened(0.22) if ok else Color("#FF8EA8"), true)
	chip.add_child(l)
	parent.add_child(chip)


func _format_reason(chk: Dictionary) -> String:
	match str(chk.get("reason", "")):
		"already_completed":
			return "已完成"
		"chapter_locked":
			return "需 CH%02d+" % int(chk.get("unlock_chapter", 0))
		"insufficient_credits":
			return "信用点不足"
		"insufficient_dust":
			return "晶尘不足"
		"insufficient_material":
			var mid: String = str(chk.get("material_id", ""))
			var mname: String = str(_gd.get_planet_material(mid).get("name", mid)) if _gd != null else mid
			return "缺 %s" % mname
		_:
			return "暂不可交付"


func _unhandled_input(ev: InputEvent) -> void:
	if not visible or _embedded:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			close_commissions()
