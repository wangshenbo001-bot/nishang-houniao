class_name MatrixDuelView
extends Control

## 迷你游戏 2 视图：《逆熵矩阵博弈 · Negentropy Matrix Duel》（v2.1 宇宙×硬核科技×赛博朋克手绘漫画风）
## 发光赛博星盘 3×3 全息棋桌（旋转宇宙坐标环、霓虹激光电路迹线、倒角八边形芯片插槽）、
## 船员立绘全息扫描框、以及带 N/W/E/S 空间方位发光能量尖角徽章的赛博朋克元素芯片卡匣！

signal game_completed(summary: Dictionary)
signal back_requested

var core: MatrixDuelCore = MatrixDuelCore.new()
var sfx: MinigameSfx = null

var _opponent_id: String = "seven"
var _difficulty: String = MinigameRewards.DIFF_STANDARD
var _linyan_unlocked: bool = true
var _selected_hand_idx: int = 0
var _ai_think_timer: float = -1.0
var _emitted_completion: bool = false
var _match_elapsed: float = 0.0

var _board_canvas: _MatrixBoardCanvas = null
var _portrait_frame: _HoloPortraitFrame = null
var _hand_box: HBoxContainer = null
var _crew_btns: Dictionary = {}
var _opp_name_lbl: Label = null
var _opp_title_lbl: Label = null
var _opp_portrait: TextureRect = null
var _bark_lbl: Label = null
var _score_lbl: Label = null
var _turn_lbl: Label = null
var _result_bar: PanelContainer = null
var _result_lbl: Label = null

var _flash_cells: Dictionary = {} # cell_idx -> float life
var _resonance_beams: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MinigameCyberTheme.build_cyber_theme()
	_build_ui()


func set_linyan_unlocked(unlocked: bool) -> void:
	_linyan_unlocked = unlocked
	if not _linyan_unlocked and _opponent_id == "linyan":
		_opponent_id = "seven"
	_refresh_crew_buttons()


func get_available_opponent_ids() -> Array[String]:
	var out: Array[String] = []
	for cid: String in MatrixDuelCore.CREW_ORDER:
		if cid == "linyan" and not _linyan_unlocked:
			continue
		out.append(cid)
	return out


func start_session(p_opponent_id: String, p_difficulty: String, p_sfx: MinigameSfx) -> void:
	sfx = p_sfx
	var chosen: String = p_opponent_id if MatrixDuelCore.CREW_PROFILES.has(p_opponent_id) else "seven"
	if chosen == "linyan" and not _linyan_unlocked:
		chosen = "seven"
	_opponent_id = chosen
	_difficulty = p_difficulty
	_start_match()


func _start_match() -> void:
	_selected_hand_idx = 0
	_ai_think_timer = -1.0
	_emitted_completion = false
	_match_elapsed = 0.0
	_flash_cells.clear()
	_resonance_beams.clear()
	if _result_bar != null:
		_result_bar.visible = false
	core.start_match(_opponent_id, _difficulty, int(Time.get_ticks_msec() & 0x7FFFFFFF) + 31)
	_refresh_crew_buttons()
	_refresh_all()


func _build_ui() -> void:
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 22)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 14)
	add_child(m)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 9)
	m.add_child(root_vb)

	# Asymmetric 45° Cut-Corner Cyberpunk Header
	var hdr_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	hdr_panel.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.032, 0.056, 0.092, 0.94),
		16.0,
		5.0,
		20.0,
		5.0,
		20,
		9,
		true,
		true
	)
	root_vb.add_child(hdr_panel)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_panel.add_child(hdr)

	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 2)
	hdr.add_child(tvb)

	var hdr_tag: Label = Label.new()
	hdr_tag.text = "// ARC.02 // QUANTUM.MATRIX.HOLOTABLE"
	MinigameCyberTheme.style_mono_label(hdr_tag, 10, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	tvb.add_child(hdr_tag)

	var title: Label = Label.new()
	title.text = "逆熵矩阵博弈 · NEGENTROPY MATRIX DUEL"
	MinigameCyberTheme.style_header_label(title, 20, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_MOLTEN_GOLD)
	tvb.add_child(title)

	var rule_sub: Label = Label.new()
	rule_sub.text = "选定手牌芯片点击空位落子：高通量边压制翻转邻格；3 格同元素触发「纯元谐振链翻」，3 格异元素触发「三元全边 +1」"
	MinigameCyberTheme.style_body_label(rule_sub, 12, MinigameCyberTheme.COL_TEXT_SUB, MinigameCyberTheme.COL_OUTLINE_INK)
	tvb.add_child(rule_sub)

	var restart_btn: Button = Button.new()
	restart_btn.text = "重开本局"
	restart_btn.custom_minimum_size = Vector2(98.0, 36.0)
	MinigameCyberTheme.style_cyber_button(restart_btn, MinigameCyberTheme.COL_MOLTEN_GOLD, false, false)
	restart_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		_start_match()
	)
	hdr.add_child(restart_btn)

	var back_btn: Button = Button.new()
	back_btn.text = "返回大厅 [Esc]"
	back_btn.custom_minimum_size = Vector2(130.0, 36.0)
	MinigameCyberTheme.style_cyber_button(back_btn, MinigameCyberTheme.COL_CRIMSON, false, true)
	back_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	hdr.add_child(back_btn)

	# Crew Selector Strip
	var crew_bar: HBoxContainer = HBoxContainer.new()
	crew_bar.add_theme_constant_override("separation", 8)
	crew_bar.alignment = BoxContainer.ALIGNMENT_BEGIN
	root_vb.add_child(crew_bar)

	var opp_lbl: Label = Label.new()
	opp_lbl.text = "// 选择船员对手："
	MinigameCyberTheme.style_mono_label(opp_lbl, 12, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD)
	crew_bar.add_child(opp_lbl)

	for cid: String in MatrixDuelCore.CREW_ORDER:
		var prof: Dictionary = MatrixDuelCore.CREW_PROFILES[cid] as Dictionary
		var cb: Button = Button.new()
		cb.text = str(prof["name"])
		cb.custom_minimum_size = Vector2(92.0, 32.0)
		var cid_cap: String = cid
		cb.pressed.connect(func() -> void:
			_opponent_id = cid_cap
			if sfx != null:
				sfx.play("ui_click")
			_start_match()
		)
		crew_bar.add_child(cb)
		_crew_btns[cid] = cb

	# Main Body: Left Illuminated Holo-Table + Right Opponent Scanner & Telemetry
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 16)
	root_vb.add_child(body_hb)

	# Board Container
	var board_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	board_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_panel.size_flags_stretch_ratio = 1.38
	board_panel.setup_cyber(
		MinigameCyberTheme.COL_NEON_CYAN,
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		Color(0.015, 0.030, 0.056, 0.98),
		16.0,
		6.0,
		20.0,
		6.0,
		8,
		8,
		true,
		false
	)
	body_hb.add_child(board_panel)

	_board_canvas = _MatrixBoardCanvas.new()
	_board_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board_canvas.owner_view = self
	_board_canvas.cell_clicked.connect(_on_board_cell_clicked)
	board_panel.add_child(_board_canvas)

	# Right Column: Holographic Scanner Portrait + Comms Bark + Flux Telemetry + Result Banner
	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_stretch_ratio = 0.84
	right_vb.add_theme_constant_override("separation", 10)
	body_hb.add_child(right_vb)

	var opp_card: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	opp_card.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.028, 0.054, 0.088, 0.95),
		14.0,
		4.0,
		18.0,
		4.0,
		14,
		12,
		true,
		true
	)
	right_vb.add_child(opp_card)

	var opp_hb: HBoxContainer = HBoxContainer.new()
	opp_hb.add_theme_constant_override("separation", 14)
	opp_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	opp_card.add_child(opp_hb)

	# Holographic Scanner Frame wrapping Crew Portrait
	_portrait_frame = _HoloPortraitFrame.new()
	_portrait_frame.custom_minimum_size = Vector2(92.0, 92.0)
	opp_hb.add_child(_portrait_frame)

	_opp_portrait = TextureRect.new()
	_opp_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opp_portrait.offset_left = 6.0
	_opp_portrait.offset_top = 6.0
	_opp_portrait.offset_right = -6.0
	_opp_portrait.offset_bottom = -6.0
	_opp_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_opp_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait_frame.add_child(_opp_portrait)
	_portrait_frame.move_child(_opp_portrait, 0)

	var opp_info: VBoxContainer = VBoxContainer.new()
	opp_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opp_info.add_theme_constant_override("separation", 4)
	opp_hb.add_child(opp_info)

	var opp_tag: Label = Label.new()
	opp_tag.text = "// OPPONENT.HOLO.SCAN"
	MinigameCyberTheme.style_mono_label(opp_tag, 10, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	opp_info.add_child(opp_tag)

	_opp_name_lbl = Label.new()
	MinigameCyberTheme.style_header_label(_opp_name_lbl, 22, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD)
	opp_info.add_child(_opp_name_lbl)

	_opp_title_lbl = Label.new()
	MinigameCyberTheme.style_body_label(_opp_title_lbl, 13, MinigameCyberTheme.COL_TEXT_SUB, MinigameCyberTheme.COL_NEON_CYAN)
	opp_info.add_child(_opp_title_lbl)

	# Dialogue Comms Box
	var bark_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	bark_panel.setup_cyber(
		MinigameCyberTheme.COL_NEON_CYAN,
		MinigameCyberTheme.COL_COSMIC_MAGENTA,
		Color(0.024, 0.048, 0.078, 0.94),
		12.0,
		4.0,
		16.0,
		4.0,
		14,
		10,
		false,
		true
	)
	right_vb.add_child(bark_panel)

	var bark_vb: VBoxContainer = VBoxContainer.new()
	bark_vb.add_theme_constant_override("separation", 4)
	bark_panel.add_child(bark_vb)

	var comms_tag: Label = Label.new()
	comms_tag.text = "// CREW.COMMS.FEED"
	MinigameCyberTheme.style_mono_label(comms_tag, 10, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	bark_vb.add_child(comms_tag)

	_bark_lbl = Label.new()
	_bark_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bark_lbl.custom_minimum_size = Vector2(0.0, 58.0)
	MinigameCyberTheme.style_body_label(_bark_lbl, 14, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_OUTLINE_INK)
	bark_vb.add_child(_bark_lbl)

	# Flux Telemetry Panel
	var stat_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	stat_panel.setup_cyber(
		MinigameCyberTheme.COL_COSMIC_MAGENTA,
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		Color(0.026, 0.048, 0.080, 0.93),
		12.0,
		4.0,
		16.0,
		4.0,
		14,
		10,
		true,
		false
	)
	right_vb.add_child(stat_panel)

	var stat_vb: VBoxContainer = VBoxContainer.new()
	stat_vb.add_theme_constant_override("separation", 5)
	stat_panel.add_child(stat_vb)

	var stat_tag: Label = Label.new()
	stat_tag.text = "// MATRIX.FLUX.TELEMETRY"
	MinigameCyberTheme.style_mono_label(stat_tag, 10, MinigameCyberTheme.COL_COSMIC_MAGENTA, MinigameCyberTheme.COL_COSMIC_MAGENTA)
	stat_vb.add_child(stat_tag)

	_turn_lbl = Label.new()
	MinigameCyberTheme.style_header_label(_turn_lbl, 15, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	stat_vb.add_child(_turn_lbl)

	_score_lbl = Label.new()
	MinigameCyberTheme.style_body_label(_score_lbl, 14, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_OUTLINE_INK)
	stat_vb.add_child(_score_lbl)

	# Match Result Banner (shown at match end)
	var res_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	res_panel.visible = false
	res_panel.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.042, 0.078, 0.112, 0.97),
		14.0,
		4.0,
		18.0,
		4.0,
		14,
		12,
		true,
		true
	)
	_result_bar = res_panel
	right_vb.add_child(_result_bar)

	var res_vb: VBoxContainer = VBoxContainer.new()
	res_vb.add_theme_constant_override("separation", 8)
	_result_bar.add_child(res_vb)

	_result_lbl = Label.new()
	_result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	MinigameCyberTheme.style_header_label(_result_lbl, 15, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD)
	res_vb.add_child(_result_lbl)

	var rematch_btn: MinigameCyberTheme.CyberEngageButton = MinigameCyberTheme.CyberEngageButton.new()
	rematch_btn.custom_minimum_size = Vector2(150.0, 38.0)
	rematch_btn.setup_engage("再来一局", MinigameCyberTheme.COL_MOLTEN_GOLD, MinigameCyberTheme.COL_NEON_CYAN)
	rematch_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_launch")
		_start_match()
	)
	res_vb.add_child(rematch_btn)

	# Bottom Sculpted Quantum Hand Chip Cartridge Dock
	var hand_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	hand_panel.custom_minimum_size = Vector2(0.0, 146.0)
	hand_panel.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.020, 0.038, 0.068, 0.95),
		16.0,
		5.0,
		20.0,
		5.0,
		14,
		10,
		true,
		false
	)
	root_vb.add_child(hand_panel)

	_hand_box = HBoxContainer.new()
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.add_theme_constant_override("separation", 12)
	hand_panel.add_child(_hand_box)


func _refresh_crew_buttons() -> void:
	for cid_var: Variant in _crew_btns.keys():
		var cid: String = str(cid_var)
		var b: Button = _crew_btns[cid_var] as Button
		if cid == "linyan":
			b.visible = _linyan_unlocked
			b.disabled = not _linyan_unlocked
		var prof: Dictionary = MatrixDuelCore.CREW_PROFILES[cid] as Dictionary
		var acc: Color = prof["accent"] as Color
		MinigameCyberTheme.style_cyber_button(b, acc, cid == _opponent_id, false)


func _process(delta: float) -> void:
	if not visible:
		return
	if not core.finished:
		_match_elapsed += delta
	if _ai_think_timer >= 0.0:
		_ai_think_timer -= delta
		if _ai_think_timer <= 0.0:
			_ai_think_timer = -1.0
			_run_ai_move()

	var next_fl: Dictionary = {}
	for k_var: Variant in _flash_cells.keys():
		var nl: float = float(_flash_cells[k_var]) - delta
		if nl > 0.0:
			next_fl[k_var] = nl
	_flash_cells = next_fl

	var next_beams: Array[Dictionary] = []
	for bm: Dictionary in _resonance_beams:
		var bl: float = float(bm["life"]) - delta
		if bl > 0.0:
			bm["life"] = bl
			next_beams.append(bm)
	_resonance_beams = next_beams

	if DisplayServer.get_name() != "headless":
		if _board_canvas != null:
			_board_canvas.anim_t += delta
			_board_canvas.queue_redraw()
		if _portrait_frame != null:
			_portrait_frame.scan_t += delta
			_portrait_frame.redraw_scanner()


func _on_board_cell_clicked(cell_idx: int) -> void:
	if core.finished or core.turn_owner != MatrixDuelCore.OWNER_PLAYER:
		return
	if _selected_hand_idx < 0 or _selected_hand_idx >= core.player_hand.size():
		_selected_hand_idx = 0
	if not core.can_place(MatrixDuelCore.OWNER_PLAYER, _selected_hand_idx, cell_idx):
		return
	var res: Dictionary = core.place_chip(MatrixDuelCore.OWNER_PLAYER, _selected_hand_idx, cell_idx)
	_handle_move_result(res)
	if _selected_hand_idx >= core.player_hand.size():
		_selected_hand_idx = maxi(0, core.player_hand.size() - 1)
	if not core.finished and core.turn_owner == MatrixDuelCore.OWNER_AI:
		_ai_think_timer = 0.42
	_refresh_all()


func _run_ai_move() -> void:
	if core.finished or core.turn_owner != MatrixDuelCore.OWNER_AI:
		return
	var res: Dictionary = core.execute_ai_turn()
	_handle_move_result(res)
	_refresh_all()


func _handle_move_result(res: Dictionary) -> void:
	if not bool(res.get("ok", false)):
		return
	if sfx != null:
		sfx.play("chip_place")
	_flash_cells[int(res["cell"])] = 0.55
	var flips: Array = res.get("flipped", []) as Array
	var cflips: Array = res.get("chain_flips", []) as Array
	if not flips.is_empty() or not cflips.is_empty():
		if sfx != null:
			sfx.play("chip_flip")
		for fi: Variant in flips:
			_flash_cells[int(fi)] = 0.72
		for cfi: Variant in cflips:
			_flash_cells[int(cfi)] = 0.90
	var resos: Array = res.get("resonances", []) as Array
	if not resos.is_empty():
		if sfx != null:
			sfx.play("resonance")
		for r: Variant in resos:
			var rd: Dictionary = r as Dictionary
			_resonance_beams.append({
				"cells": rd.get("cells", []),
				"owner": int(res["owner"]),
				"label": str(rd.get("label", "谐振线")),
				"life": 1.35,
			})
	if core.finished and not _emitted_completion:
		_emitted_completion = true
		if sfx != null:
			sfx.play("victory")
		var summary: Dictionary = core.get_summary()
		summary["elapsed"] = maxf(5.0, _match_elapsed)
		var win_txt: String = "胜利！" if core.winner == MatrixDuelCore.OWNER_PLAYER else ("平局！" if core.winner == MatrixDuelCore.OWNER_NONE else "惜败")
		_result_lbl.text = "%s　评级 %s　总积分 %d（占格 %d:%d · 翻转 %d · 谐振 %d）" % [
			win_txt,
			str(summary["rank"]),
			int(summary["score"]),
			int(summary["player_cells"]),
			int(summary["ai_cells"]),
			int(summary["flips"]),
			int(summary["resonances"]),
		]
		_result_bar.visible = true
		game_completed.emit(summary)


func _refresh_all() -> void:
	var prof: Dictionary = MatrixDuelCore.CREW_PROFILES[_opponent_id] as Dictionary
	var acc: Color = prof["accent"] as Color
	_opp_name_lbl.text = str(prof["name"])
	_opp_title_lbl.text = str(prof["title"])
	if _portrait_frame != null:
		_portrait_frame.accent_color = acc
		_portrait_frame.redraw_scanner()
	var opp_pid: String = str(prof.get("portrait_id", ""))
	var ptex: Texture2D = PrologueTheme.load_avatar(opp_pid)
	if ptex == null:
		ptex = PrologueTheme.load_portrait(opp_pid)
	_opp_portrait.texture = ptex
	_opp_portrait.visible = (ptex != null)
	var fmt_bark: String = PrologueStateManager.format_from_tree(self, core.last_bark, "", true)
	_bark_lbl.text = UiTheme.wrap_cjk_kinsoku("「%s」" % fmt_bark, UiTheme.get_ui_font_bold(), 14, 330.0)

	var counts: Dictionary = core.get_control_counts()
	if core.finished:
		_turn_lbl.text = "对局已结束"
	elif core.turn_owner == MatrixDuelCore.OWNER_PLAYER:
		_turn_lbl.text = "你的回合 · 选定下方芯片卡匣落子"
	else:
		_turn_lbl.text = "%s 正在推演矩阵通量……" % str(prof["name"])
	_score_lbl.text = "占格：我方 %d  vs  %s %d\n当前战绩积分：%d（翻转 %d · 谐振 %d）" % [
		int(counts["player"]),
		str(prof["name"]),
		int(counts["ai"]),
		core.compute_final_score(),
		core.player_flips_total,
		core.player_resonances,
	]
	_rebuild_hand_buttons()
	if _board_canvas != null:
		_board_canvas.queue_redraw()


func _rebuild_hand_buttons() -> void:
	if _hand_box == null:
		return
	for ch: Node in _hand_box.get_children():
		ch.queue_free()
	for i: int in range(core.player_hand.size()):
		var chip: Dictionary = core.player_hand[i] as Dictionary
		var is_sel: bool = (i == _selected_hand_idx)
		var cart: _CyberChipCartridge = _CyberChipCartridge.new()
		cart.custom_minimum_size = Vector2(186.0, 122.0)
		cart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cart.setup_chip(chip, is_sel)
		var idx_cap: int = i
		cart.pressed.connect(func() -> void:
			_selected_hand_idx = idx_cap
			if sfx != null:
				sfx.play("ui_click")
			_rebuild_hand_buttons()
		)
		_hand_box.add_child(cart)


## Holographic Scanner Frame around the crew opponent portrait.
class _HoloPortraitFrame extends Control:
	var accent_color: Color = MinigameCyberTheme.COL_NEON_CYAN
	var scan_t: float = 0.0
	var _scan_overlay: _HoloScanOverlay = null

	func _ready() -> void:
		clip_contents = true

	func redraw_scanner() -> void:
		queue_redraw()
		if _scan_overlay != null:
			_scan_overlay.queue_redraw()

	func _draw() -> void:
		if size.x < 16.0 or size.y < 16.0:
			return
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		var poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r, 12.0, 4.0, 12.0, 4.0)
		MinigameCyberTheme.safe_poly(self, poly, Color(0.02, 0.05, 0.08, 0.96))

	func _enter_tree() -> void:
		# Add an overlay scanner pass drawn above the child TextureRect
		if _scan_overlay == null:
			_scan_overlay = _HoloScanOverlay.new()
			_scan_overlay.name = "HoloScanOverlay"
			_scan_overlay.owner_frame = self
			_scan_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_scan_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_scan_overlay)


class _HoloScanOverlay extends Control:
	var owner_frame: _HoloPortraitFrame = null

	func _draw() -> void:
		if owner_frame == null or size.x < 16.0 or size.y < 16.0:
			return
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		var ac: Color = owner_frame.accent_color
		# Subtle horizontal holo-scanlines + travelling scan beam
		var sy: float = 6.0
		while sy < size.y - 6.0:
			draw_line(Vector2(5.0, sy), Vector2(size.x - 5.0, sy), Color(ac.r, ac.g, ac.b, 0.06), 1.0)
			sy += 5.0
		var beam_y: float = 8.0 + fposmod(owner_frame.scan_t * 34.0, maxf(10.0, size.y - 16.0))
		draw_rect(Rect2(5.0, beam_y - 4.0, size.x - 10.0, 8.0), Color(ac.r, ac.g, ac.b, 0.14), true)
		draw_line(Vector2(5.0, beam_y), Vector2(size.x - 5.0, beam_y), Color(ac.r, ac.g, ac.b, 0.65), 1.4, true)
		# Heavy dark ink contour + neon chamfer rim + corner scanner L-brackets
		var poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r, 12.0, 4.0, 12.0, 4.0)
		MinigameCyberTheme.draw_closed_poly(self, poly, MinigameCyberTheme.COL_INK, 3.6)
		var inner_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r.grow(-1.6), 11.0, 3.0, 11.0, 3.0)
		MinigameCyberTheme.draw_closed_poly(self, inner_p, Color(ac.r, ac.g, ac.b, 0.90), 1.8)
		MinigameCyberTheme.draw_corner_brackets(self, r.grow(-5.0), 10.0, MinigameCyberTheme.COL_GOLD_BRIGHT, 1.8)
		# Live feed status dot
		draw_circle(Vector2(size.x - 11.0, 11.0), 3.0, MinigameCyberTheme.COL_EMERALD)


## Sculpted Cyberpunk Elemental Chip Cartridge (Bottom Hand Rack).
## Features 45° cut corners, dark metallic inner bezel, elemental neon rim glow,
## and spatially positioned N / W / E / S glowing edge power chevrons (Top/Left/Right/Bottom).
class _CyberChipCartridge extends Button:
	var chip_data: Dictionary = {}
	var is_selected: bool = false

	func setup_chip(p_chip: Dictionary, p_selected: bool) -> void:
		chip_data = p_chip
		is_selected = p_selected
		text = ""
		flat = true
		var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
		for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, empty_sb)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		queue_redraw()

	func _draw() -> void:
		if chip_data.is_empty() or size.x < 40.0 or size.y < 40.0:
			return
		var elem: String = str(chip_data.get("element", "kinetic"))
		var ecol: Color = UiTheme.element_color(elem)
		var hovered: bool = is_hovered()
		var lift: float = -4.0 if is_selected else (-2.0 if hovered else 0.0)
		var r: Rect2 = Rect2(Vector2(0.0, maxf(0.0, 4.0 + lift)), Vector2(size.x, size.y - 4.0))
		var rim_col: Color = MinigameCyberTheme.COL_GOLD_BRIGHT if is_selected else (ecol.lerp(Color.WHITE, 0.25) if hovered else ecol)

		# 1. Outer Asymmetric/Octagonal 45° Cut-Corner Cartridge Body
		var outer_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r, 15.0, 15.0, 15.0, 15.0)
		var shadow_p: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in outer_p:
			shadow_p.append(pt + Vector2(2.0, 3.0))
		MinigameCyberTheme.safe_poly(self, shadow_p, Color(0.01, 0.01, 0.03, 0.72))

		var body_bg: Color = Color(ecol.r * 0.16 + 0.03, ecol.g * 0.16 + 0.04, ecol.b * 0.18 + 0.07, 0.98) if is_selected else Color(0.038, 0.064, 0.102, 0.96)
		MinigameCyberTheme.safe_poly(self, outer_p, body_bg)

		# 2. Dark Metallic Inner Bezel + Subtle Circuit Traces
		var inner_r: Rect2 = r.grow(-6.0)
		var inner_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(inner_r, 10.0, 10.0, 10.0, 10.0)
		MinigameCyberTheme.safe_poly(self, inner_p, Color(0.022, 0.040, 0.066, 0.94))
		# Upper brushed sheen
		var sheen_r: Rect2 = Rect2(inner_r.position.x + 2.0, inner_r.position.y + 2.0, inner_r.size.x - 4.0, inner_r.size.y * 0.34)
		MinigameCyberTheme.safe_poly(self, MinigameCyberTheme.make_cut_rect_poly(sheen_r, 8.0, 8.0, 0.0, 0.0), Color(ecol.r, ecol.g, ecol.b, 0.14 if is_selected else 0.08))

		# Subtle internal cyber circuit lines radiating from center toward N/E/S/W
		var c: Vector2 = r.get_center()
		var circ_col: Color = Color(ecol.r, ecol.g, ecol.b, 0.28 if is_selected else 0.18)
		draw_line(Vector2(c.x, inner_r.position.y + 18.0), Vector2(c.x, inner_r.end.y - 18.0), circ_col, 1.2)
		draw_line(Vector2(inner_r.position.x + 26.0, c.y), Vector2(inner_r.end.x - 26.0, c.y), circ_col, 1.2)
		# Center elemental aura disc
		draw_circle(c, minf(r.size.x, r.size.y) * 0.28, Color(ecol.r, ecol.g, ecol.b, 0.16 if is_selected else 0.10))
		var e_tex: Texture2D = ArtRegistry.get_element_icon(elem)
		if e_tex != null:
			var isz: float = 28.0
			draw_texture_rect(e_tex, Rect2(c - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false, Color(1.0, 1.0, 1.0, 0.22))

		# 3. Hand-Inked #05070D Outer Contour + Elemental Neon Rim Glow
		MinigameCyberTheme.draw_closed_poly(self, outer_p, MinigameCyberTheme.COL_INK, 3.6)
		var rim_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r.grow(-1.8), 14.0, 14.0, 14.0, 14.0)
		MinigameCyberTheme.draw_closed_poly(self, rim_p, rim_col, 2.6 if is_selected else 1.8)
		MinigameCyberTheme.draw_closed_poly(self, inner_p, Color(ecol.r, ecol.g, ecol.b, 0.52), 1.2)

		if is_selected:
			MinigameCyberTheme.draw_corner_brackets(self, r.grow(1.5), 11.0, MinigameCyberTheme.COL_GOLD_BRIGHT, 2.2)

		# 4. Center Chip Name + Element Tag + Tactical Tag
		var f_hdr: Font = MinigameCyberTheme.get_header_font()
		var f_body: Font = MinigameCyberTheme.get_body_font()
		var f_mono: Font = MinigameCyberTheme.get_mono_font()
		var txt_w: float = maxf(60.0, r.size.x - 68.0)
		var txt_x: float = c.x - txt_w * 0.5
		MinigameCyberTheme.draw_inked_string(self, f_hdr, Vector2(txt_x, c.y - 6.0), str(chip_data.get("name", "")), HORIZONTAL_ALIGNMENT_CENTER, txt_w, 14, Color("#FFF9EE"), rim_col, 3)
		MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(txt_x, c.y + 9.0), "[%s]" % UiTheme.element_cn(elem), HORIZONTAL_ALIGNMENT_CENTER, txt_w, 11, ecol.lerp(Color.WHITE, 0.25), ecol, 3)
		MinigameCyberTheme.draw_inked_string(self, f_body, Vector2(txt_x, c.y + 23.0), str(chip_data.get("tag", "")), HORIZONTAL_ALIGNMENT_CENTER, txt_w, 10, MinigameCyberTheme.COL_TEXT_SUB, Color(0, 0, 0, 0), 2)

		# 5. Spatially Positioned N / W / E / S Glowing Edge Power Chevrons (Top / Left / Right / Bottom)
		_draw_edge_chevron(Vector2(c.x, r.position.y + 13.0), Vector2(0.0, -1.0), int(chip_data.get("n", 1)), ecol, f_hdr)
		_draw_edge_chevron(Vector2(c.x, r.end.y - 13.0), Vector2(0.0, 1.0), int(chip_data.get("s", 1)), ecol, f_hdr)
		_draw_edge_chevron(Vector2(r.position.x + 17.0, c.y), Vector2(-1.0, 0.0), int(chip_data.get("w", 1)), ecol, f_hdr)
		_draw_edge_chevron(Vector2(r.end.x - 17.0, c.y), Vector2(1.0, 0.0), int(chip_data.get("e", 1)), ecol, f_hdr)

	func _draw_edge_chevron(pos: Vector2, dir: Vector2, val: int, ecol: Color, fnt: Font) -> void:
		var high: bool = (val >= 7)
		var pod_col: Color = MinigameCyberTheme.COL_MOLTEN_GOLD if high else ecol.lerp(MinigameCyberTheme.COL_NEON_CYAN, 0.35)
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		# Sculpted directional pentagon/chevron badge pointing outward toward the chip edge
		var pts: PackedVector2Array = PackedVector2Array([
			pos + dir * 13.0,
			pos + dir * 3.0 + perp * 12.0,
			pos - dir * 10.0 + perp * 9.0,
			pos - dir * 10.0 - perp * 9.0,
			pos + dir * 3.0 - perp * 12.0,
		])
		MinigameCyberTheme.safe_poly(self, pts, Color(0.03, 0.06, 0.11, 0.96))
		MinigameCyberTheme.draw_closed_poly(self, pts, MinigameCyberTheme.COL_INK, 2.8)
		MinigameCyberTheme.draw_closed_poly(self, pts, pod_col, 1.6)
		var num_col: Color = MinigameCyberTheme.COL_GOLD_BRIGHT if high else Color("#FFFFFF")
		MinigameCyberTheme.draw_inked_string(self, fnt, pos + Vector2(-12.0, 5.0), str(val), HORIZONTAL_ALIGNMENT_CENTER, 24.0, 14, num_col, pod_col, 3)


class _MatrixBoardCanvas extends Control:
	signal cell_clicked(cell_idx: int)

	var owner_view: MatrixDuelView = null
	var anim_t: float = 0.0
	var _hover_cell: int = -1

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			var nc: int = _cell_at(mm.position)
			if nc != _hover_cell:
				_hover_cell = nc
				queue_redraw()
		elif event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				var ci: int = _cell_at(mb.position)
				if ci >= 0:
					cell_clicked.emit(ci)

	func _board_rect() -> Rect2:
		var side: float = minf(size.x, size.y) - 34.0
		var ox: float = (size.x - side) * 0.5
		var oy: float = (size.y - side) * 0.5
		return Rect2(ox, oy, side, side)

	func _cell_at(p: Vector2) -> int:
		var br: Rect2 = _board_rect()
		if not br.has_point(p) or br.size.x <= 10.0:
			return -1
		var cw: float = br.size.x / 3.0
		var col: int = clampi(int((p.x - br.position.x) / cw), 0, 2)
		var row: int = clampi(int((p.y - br.position.y) / cw), 0, 2)
		return row * 3 + col

	func _draw() -> void:
		if owner_view == null or size.x < 40.0 or size.y < 40.0:
			return
		var core: MatrixDuelCore = owner_view.core
		var br: Rect2 = _board_rect()
		var cw: float = br.size.x / 3.0
		var f_bold: Font = MinigameCyberTheme.get_header_font()
		var f_mono: Font = MinigameCyberTheme.get_mono_font()
		var w: float = size.x
		var h: float = size.y
		var table_c: Vector2 = br.get_center()

		# 1. Illuminated Deep-Space Quantum Holo-Table Surface
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.044, 0.98), true)
		draw_circle(table_c, br.size.x * 0.72, Color(0.0, 0.85, 1.0, 0.06))
		draw_circle(table_c, br.size.x * 0.46, Color(0.78, 0.36, 1.0, 0.07))
		draw_circle(table_c, br.size.x * 0.28, Color(1.0, 0.72, 0.19, 0.06))

		# Subtle holographic table grid
		var step: float = 34.0
		var gx: float = fmod(table_c.x, step)
		while gx < w:
			draw_line(Vector2(gx, 0.0), Vector2(gx, h), Color(0.0, 0.90, 1.0, 0.042), 1.0)
			gx += step
		var gy: float = fmod(table_c.y, step)
		while gy < h:
			draw_line(Vector2(0.0, gy), Vector2(w, gy), Color(0.0, 0.90, 1.0, 0.042), 1.0)
			gy += step

		# 2. Rotating Cosmic Coordinate Astrolabe Rings behind the 3×3 Matrix
		var r_outer: float = br.size.x * 0.61
		var r_mid: float = br.size.x * 0.54
		draw_arc(table_c, r_outer, 0.0, TAU, 72, Color(0.0, 0.90, 1.0, 0.22), 1.8, true)
		draw_arc(table_c, r_mid, anim_t * 0.18, anim_t * 0.18 + PI * 1.45, 56, Color(1.0, 0.72, 0.19, 0.24), 1.8, true)
		draw_arc(table_c, r_mid * 0.82, -anim_t * 0.24, -anim_t * 0.24 + PI * 1.25, 48, Color(0.78, 0.36, 1.0, 0.18), 1.5, true)
		for ti: int in range(36):
			var a: float = float(ti) * TAU / 36.0 + anim_t * 0.08
			var maj: bool = (ti % 3 == 0)
			var p0: Vector2 = table_c + Vector2(cos(a), sin(a)) * (r_outer - (8.0 if maj else 3.0))
			var p1: Vector2 = table_c + Vector2(cos(a), sin(a)) * (r_outer + (5.0 if maj else 2.0))
			draw_line(p0, p1, Color(1.0, 0.76, 0.28, 0.42 if maj else 0.20), 1.6 if maj else 1.0, true)

		# Cardinal compass coordinate markers
		MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(table_c.x - 16.0, br.position.y - 4.0), "N", HORIZONTAL_ALIGNMENT_CENTER, 32.0, 11, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN, 2)
		MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(table_c.x - 16.0, br.end.y + 13.0), "S", HORIZONTAL_ALIGNMENT_CENTER, 32.0, 11, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN, 2)
		MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(br.position.x - 24.0, table_c.y + 4.0), "W", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 11, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN, 2)
		MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(br.end.x + 4.0, table_c.y + 4.0), "E", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 11, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN, 2)

		# 3. Neon Laser Circuit Traces Connecting Adjacent Cells
		for r_i: int in range(3):
			for c_i: int in range(3):
				var idx: int = r_i * 3 + c_i
				var cp: Vector2 = Vector2(br.position.x + (float(c_i) + 0.5) * cw, br.position.y + (float(r_i) + 0.5) * cw)
				var me: Dictionary = core.board[idx] as Dictionary
				if c_i < 2:
					var cp_r: Vector2 = Vector2(br.position.x + (float(c_i + 1) + 0.5) * cw, cp.y)
					var nbr: Dictionary = core.board[idx + 1] as Dictionary
					_draw_circuit_trace(cp, cp_r, me, nbr)
				if r_i < 2:
					var cp_d: Vector2 = Vector2(cp.x, br.position.y + (float(r_i + 1) + 0.5) * cw)
					var nbd: Dictionary = core.board[idx + 3] as Dictionary
					_draw_circuit_trace(cp, cp_d, me, nbd)

		# 4. Chamfered Octagonal Cell Sockets + Sculpted Placed Chips
		var chamf: float = clampf(cw * 0.14, 10.0, 18.0)
		for idx2: int in range(MatrixDuelCore.BOARD_SIZE):
			var r: int = idx2 / 3
			var c: int = idx2 % 3
			var cell_rect: Rect2 = Rect2(br.position.x + float(c) * cw + 8.0, br.position.y + float(r) * cw + 8.0, cw - 16.0, cw - 16.0)
			var sock_poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(cell_rect, chamf, chamf, chamf, chamf)
			var chip: Dictionary = core.board[idx2] as Dictionary
			var is_hover: bool = (idx2 == _hover_cell and chip.is_empty() and not core.finished and core.turn_owner == MatrixDuelCore.OWNER_PLAYER)
			var fl: float = float(owner_view._flash_cells.get(idx2, 0.0))

			if chip.is_empty():
				var bg_e: Color = Color(0.055, 0.155, 0.215, 0.92) if is_hover else Color(0.022, 0.048, 0.078, 0.90)
				var bd_e: Color = MinigameCyberTheme.COL_GOLD_BRIGHT if is_hover else Color(0.0, 0.78, 0.90, 0.55)
				MinigameCyberTheme.safe_poly(self, sock_poly, bg_e)
				var inner_e: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(cell_rect.grow(-5.0), chamf * 0.72, chamf * 0.72, chamf * 0.72, chamf * 0.72)
				MinigameCyberTheme.draw_closed_poly(self, inner_e, Color(bd_e.r, bd_e.g, bd_e.b, 0.24), 1.2)
				MinigameCyberTheme.draw_closed_poly(self, sock_poly, MinigameCyberTheme.COL_INK, 3.2)
				MinigameCyberTheme.draw_closed_poly(self, MinigameCyberTheme.make_cut_rect_poly(cell_rect.grow(-1.6), chamf - 1.2, chamf - 1.2, chamf - 1.2, chamf - 1.2), bd_e, 2.2 if is_hover else 1.4)
				# Center hex socket reticle
				var cc: Vector2 = cell_rect.get_center()
				var hex_ret: PackedVector2Array = MinigameCyberTheme.make_regular_poly(cc, clampf(cw * 0.12, 10.0, 18.0), 6, anim_t * 0.5 if is_hover else 0.0)
				MinigameCyberTheme.draw_closed_poly(self, hex_ret, Color(bd_e.r, bd_e.g, bd_e.b, 0.55 if is_hover else 0.28), 1.4)
				if is_hover:
					MinigameCyberTheme.draw_corner_brackets(self, cell_rect.grow(-3.0), 12.0, MinigameCyberTheme.COL_GOLD_BRIGHT, 2.2)
			else:
				var owner: int = int(chip["owner"])
				var elem: String = str(chip["element"])
				var ecol: Color = UiTheme.element_color(elem)
				var base_col: Color = Color(0.036, 0.165, 0.225, 0.98) if owner == MatrixDuelCore.OWNER_PLAYER else Color(0.245, 0.048, 0.135, 0.98)
				var rim_col: Color = MinigameCyberTheme.COL_NEON_CYAN if owner == MatrixDuelCore.OWNER_PLAYER else Color("#FF4D8D")
				if fl > 0.0:
					base_col = base_col.lerp(Color("#FFF5D1"), clampf(fl * 0.58, 0.0, 0.58))
				MinigameCyberTheme.safe_poly(self, sock_poly, base_col)
				# Inner metallic elemental bezel
				var inner_r: Rect2 = cell_rect.grow(-5.5)
				var inner_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(inner_r, chamf * 0.72, chamf * 0.72, chamf * 0.72, chamf * 0.72)
				MinigameCyberTheme.safe_poly(self, inner_p, base_col.darkened(0.28))
				MinigameCyberTheme.draw_closed_poly(self, inner_p, Color(ecol.r, ecol.g, ecol.b, 0.72), 1.6)
				# Hand-inked #05070D contour + faction neon rim
				MinigameCyberTheme.draw_closed_poly(self, sock_poly, MinigameCyberTheme.COL_INK, 3.6)
				MinigameCyberTheme.draw_closed_poly(self, MinigameCyberTheme.make_cut_rect_poly(cell_rect.grow(-1.6), chamf - 1.2, chamf - 1.2, chamf - 1.2, chamf - 1.2), rim_col, 2.6)

				var cc2: Vector2 = cell_rect.get_center()
				draw_circle(cc2, minf(cell_rect.size.x, cell_rect.size.y) * 0.24, Color(ecol.r, ecol.g, ecol.b, 0.22))
				var etex: Texture2D = ArtRegistry.get_element_icon(elem)
				if etex != null:
					var esz: float = clampf(cw * 0.24, 22.0, 34.0)
					draw_texture_rect(etex, Rect2(cc2 - Vector2(esz * 0.5, esz * 0.5), Vector2(esz, esz)), false, Color(1.0, 1.0, 1.0, 0.24))
				if bool(chip.get("boosted", false)):
					draw_arc(cc2, minf(cell_rect.size.x, cell_rect.size.y) * 0.30, 0.0, TAU, 24, MinigameCyberTheme.COL_GOLD_BRIGHT, 1.8, true)

				MinigameCyberTheme.draw_inked_string(self, f_bold, Vector2(cell_rect.position.x + 12.0, cc2.y - 2.0), str(chip["name"]), HORIZONTAL_ALIGNMENT_CENTER, cell_rect.size.x - 24.0, 13, Color("#FFF8EB"), rim_col, 3)
				MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(cell_rect.position.x + 12.0, cc2.y + 13.0), "[%s]" % UiTheme.element_cn(elem), HORIZONTAL_ALIGNMENT_CENTER, cell_rect.size.x - 24.0, 11, ecol.lerp(Color.WHITE, 0.28), ecol, 2)

				# Directional N/E/S/W sculpted flux chevrons
				var pad_n: float = 15.0
				_draw_flux_chevron(Vector2(cc2.x, cell_rect.position.y + pad_n), Vector2(0.0, -1.0), int(chip["n"]), rim_col, f_bold)
				_draw_flux_chevron(Vector2(cc2.x, cell_rect.end.y - pad_n), Vector2(0.0, 1.0), int(chip["s"]), rim_col, f_bold)
				_draw_flux_chevron(Vector2(cell_rect.position.x + pad_n, cc2.y), Vector2(-1.0, 0.0), int(chip["w"]), rim_col, f_bold)
				_draw_flux_chevron(Vector2(cell_rect.end.x - pad_n, cc2.y), Vector2(1.0, 0.0), int(chip["e"]), rim_col, f_bold)

		# 5. Multi-Layer Chromatic Resonance Line Beams
		for bm: Dictionary in owner_view._resonance_beams:
			var cells: Array = bm.get("cells", []) as Array
			if cells.size() < 3:
				continue
			var c0: int = int(cells[0])
			var c1: int = int(cells[1])
			var c2: int = int(cells[2])
			var p0: Vector2 = Vector2(br.position.x + (float(c0 % 3) + 0.5) * cw, br.position.y + (float(c0 / 3) + 0.5) * cw)
			var p1: Vector2 = Vector2(br.position.x + (float(c1 % 3) + 0.5) * cw, br.position.y + (float(c1 / 3) + 0.5) * cw)
			var p2: Vector2 = Vector2(br.position.x + (float(c2 % 3) + 0.5) * cw, br.position.y + (float(c2 / 3) + 0.5) * cw)
			var al: float = clampf(float(bm["life"]) / 1.35, 0.0, 1.0)
			var bcol: Color = Color(0.0, 0.92, 1.0, al) if int(bm["owner"]) == MatrixDuelCore.OWNER_PLAYER else Color(1.0, 0.32, 0.62, al)
			draw_line(p0, p2, Color(bcol.r, bcol.g, bcol.b, al * 0.36), 18.0, true)
			draw_line(p0, p2, Color(1.0, 0.78, 0.25, al * 0.75), 8.0, true)
			draw_line(p0, p2, Color(1.0, 0.99, 0.92, al), 3.2, true)
			for np: Vector2 in [p0, p1, p2]:
				var dia: PackedVector2Array = MinigameCyberTheme.make_regular_poly(np, 10.0, 4, 0.0)
				MinigameCyberTheme.safe_poly(self, dia, Color(1.0, 0.98, 0.88, al))

	func _draw_circuit_trace(p0: Vector2, p1: Vector2, c0: Dictionary, c1: Dictionary) -> void:
		var linked_owner: int = MatrixDuelCore.OWNER_NONE
		if not c0.is_empty() and not c1.is_empty() and int(c0.get("owner", 0)) == int(c1.get("owner", -1)):
			linked_owner = int(c0.get("owner", 0))
		var col: Color = MinigameCyberTheme.COL_NEON_CYAN if linked_owner == MatrixDuelCore.OWNER_PLAYER else (Color("#FF4D8D") if linked_owner == MatrixDuelCore.OWNER_AI else Color(0.0, 0.78, 0.90, 0.32))
		var w_glow: float = 7.0 if linked_owner != MatrixDuelCore.OWNER_NONE else 3.5
		draw_line(p0, p1, Color(col.r, col.g, col.b, 0.28 if linked_owner != MatrixDuelCore.OWNER_NONE else 0.16), w_glow, true)
		draw_line(p0, p1, Color(col.r, col.g, col.b, 0.85 if linked_owner != MatrixDuelCore.OWNER_NONE else 0.42), 1.8, true)
		var mid: Vector2 = p0.lerp(p1, 0.5)
		var dia: PackedVector2Array = MinigameCyberTheme.make_regular_poly(mid, 4.5 if linked_owner != MatrixDuelCore.OWNER_NONE else 3.2, 4, 0.0)
		MinigameCyberTheme.safe_poly(self, dia, col.lerp(Color.WHITE, 0.35))

	func _draw_flux_chevron(pos: Vector2, dir: Vector2, val: int, rim_col: Color, fnt: Font) -> void:
		var high: bool = (val >= 7)
		var badge_col: Color = MinigameCyberTheme.COL_MOLTEN_GOLD if high else rim_col
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		var pts: PackedVector2Array = PackedVector2Array([
			pos + dir * 11.5,
			pos + dir * 2.5 + perp * 11.0,
			pos - dir * 9.0 + perp * 8.5,
			pos - dir * 9.0 - perp * 8.5,
			pos + dir * 2.5 - perp * 11.0,
		])
		MinigameCyberTheme.safe_poly(self, pts, Color(0.025, 0.052, 0.095, 0.95))
		MinigameCyberTheme.draw_closed_poly(self, pts, MinigameCyberTheme.COL_INK, 2.4)
		MinigameCyberTheme.draw_closed_poly(self, pts, badge_col, 1.5)
		MinigameCyberTheme.draw_inked_string(self, fnt, pos + Vector2(-12.0, 4.5), str(val), HORIZONTAL_ALIGNMENT_CENTER, 24.0, 13, MinigameCyberTheme.COL_GOLD_BRIGHT if high else Color("#FFF9EC"), badge_col, 3)
