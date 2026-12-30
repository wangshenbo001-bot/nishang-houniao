class_name MinigameArcadeHub
extends Control

## 候鸟号船员休闲舱 / 前哨娱乐终端（v2.1 宇宙×硬核科技×赛博朋克手绘漫画风全息街机大厅）。
## 适配 1920×1080 与 1280×720 视口；支持动态加载 `minigame_lounge_bg.png`、Track D 三张 640×360 街机插画
## 与 `cyber_engage_button_plate.png`，独立运行时渲染多层宇宙星云 + 赛博网格 + 高精度矢量原画兜底。
## 信号契约：
##   - `reward_claimed(reward_payload: Dictionary)`：发放星际信用点、行星特产与 S 级纪念卡解锁 ID。
##   - `hub_closed()`：关闭娱乐终端，交还控制权给探索/星图。

signal reward_claimed(reward_payload: Dictionary)
signal hub_closed

const LOUNGE_BG_PATH: String = "res://assets/art/v2_commercial/ui/minigame_lounge_bg.png"

const GAME_CARDS_META: Array[Dictionary] = [
	{
		"id": MinigameRewards.GAME_STARDRIFT,
		"code": "// ARC.01 // SECTOR.SCAN",
		"title": "星轨跃迁勘探",
		"en": "STAR-DRIFT PULSE SCANNER",
		"accent": Color("#C75CFF"),
		"accent_alt": Color("#00E5FF"),
		"rules": "驾驶微型穿梭艇穿行小行星与粉紫晶簇星云带，施放「相位冲刺」无敌跃过离子雷与耀斑光束，开启「磁力牵引脉冲」成片回收逆熵晶簇！",
		"reward_hint": "特产：粉紫逆熵晶 / 赤铁晶簇 / 高压凝芯",
		"icon_kind": "stardrift",
	},
	{
		"id": MinigameRewards.GAME_MATRIX_DUEL,
		"code": "// ARC.02 // QUANTUM.MATRIX",
		"title": "逆熵矩阵博弈",
		"en": "NEGENTROPY MATRIX DUEL",
		"accent": Color("#FFB830"),
		"accent_alt": Color("#00E5FF"),
		"rules": "与 K-7 船员（七、托马、伊内斯、老陈、苗岚、林砚、312 留声模拟）展开 3×3 全息量子芯片对弈！高通量边压制翻转，三格同元素触发纯元链翻！",
		"reward_hint": "特产：旧电池组 · 船员牌桌趣味对白",
		"icon_kind": "matrix",
	},
	{
		"id": MinigameRewards.GAME_HARMONIC,
		"code": "// ARC.03 // CORE.HARMONIC",
		"title": "炉心谐振调律",
		"en": "CORE HARMONIC CALIBRATION",
		"accent": Color("#00E5FF"),
		"accent_alt": Color("#C75CFF"),
		"rules": "双环/三环同心星盘节拍调律！在脉冲收缩至锁区 ±45ms 精准击发，实时合成科幻五声和弦，并跟踪相位示波器叠满逆熵超频倍率！",
		"reward_hint": "特产：逆熵电容 · 高精度音律反馈",
		"icon_kind": "harmonic",
	},
]

var rewards: MinigameRewards = MinigameRewards.new()
var difficulty: String = MinigameRewards.DIFF_STANDARD
var sfx: MinigameSfx = null

var _bg_tex_rect: TextureRect = null
var _holo_backdrop: _ArcadeBackdropCanvas = null
var _hub_panel: Control = null
var _game_container: Control = null
var _stardrift_view: StarDriftView = null
var _matrix_view: MatrixDuelView = null
var _harmonic_view: HarmonicCoreView = null
var _active_game_id: String = ""

var _diff_std_btn: Button = null
var _diff_mst_btn: Button = null
var _best_labels: Dictionary = {}
var _bonus_badges: Dictionary = {}
var _rules_labels: Dictionary = {}
var _preview_canvases: Array[_GameCardArtCanvas] = []
var _story_chapter: int = 14
var _linyan_joined: bool = true
var _toast_lbl: Label = null
var _toast_timer: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MinigameCyberTheme.build_cyber_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	sfx = MinigameSfx.new()
	sfx.name = "MinigameSfx"
	add_child(sfx)
	_build_ui()
	_refresh_hub_cards()


func open_hub(planet_tag: String = "pink_nebula", bonus_game_id: String = "", chapter_num: int = 14, linyan_joined: bool = true) -> void:
	var chosen_bonus: String = bonus_game_id if MinigameRewards.ALL_GAMES.has(bonus_game_id) else rewards.bonus_game_id
	rewards.set_daily_bonus(chosen_bonus, planet_tag)
	_story_chapter = chapter_num
	_linyan_joined = (chapter_num >= 3) and linyan_joined
	if _matrix_view != null:
		_matrix_view.set_linyan_unlocked(_linyan_joined)
	_return_to_hub_menu()
	_refresh_hub_cards()
	visible = true


func is_linyan_unlocked_in_hub() -> bool:
	return _linyan_joined


func close_hub() -> void:
	_return_to_hub_menu()
	visible = false
	hub_closed.emit()


func set_difficulty(diff: String) -> void:
	difficulty = MinigameRewards.DIFF_MASTER if diff == MinigameRewards.DIFF_MASTER else MinigameRewards.DIFF_STANDARD
	_refresh_difficulty_buttons()


func launch_game(game_id: String) -> void:
	if not MinigameRewards.ALL_GAMES.has(game_id):
		return
	_active_game_id = game_id
	if sfx != null:
		sfx.play("ui_launch")
	_hub_panel.visible = false
	_game_container.visible = true
	_stardrift_view.visible = (game_id == MinigameRewards.GAME_STARDRIFT)
	_matrix_view.visible = (game_id == MinigameRewards.GAME_MATRIX_DUEL)
	_harmonic_view.visible = (game_id == MinigameRewards.GAME_HARMONIC)

	match game_id:
		MinigameRewards.GAME_STARDRIFT:
			_stardrift_view.start_session(rewards.current_planet_tag, difficulty, sfx)
		MinigameRewards.GAME_MATRIX_DUEL:
			_matrix_view.start_session("seven", difficulty, sfx)
		MinigameRewards.GAME_HARMONIC:
			_harmonic_view.start_session(difficulty, sfx)


func _return_to_hub_menu() -> void:
	_active_game_id = ""
	if _stardrift_view != null:
		_stardrift_view.visible = false
		_stardrift_view.core.running = false
	if _matrix_view != null:
		_matrix_view.visible = false
	if _harmonic_view != null:
		_harmonic_view.visible = false
		_harmonic_view.core.running = false
	if _game_container != null:
		_game_container.visible = false
	if _hub_panel != null:
		_hub_panel.visible = true
	_refresh_hub_cards()


func _build_ui() -> void:
	# 1. Procedural cosmic-cyberpunk holographic lounge backdrop
	_holo_backdrop = _ArcadeBackdropCanvas.new()
	_holo_backdrop.name = "HoloBackdrop"
	_holo_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_holo_backdrop)

	# 2. Optional high-craft lounge illustration (loaded dynamically if present)
	_bg_tex_rect = TextureRect.new()
	_bg_tex_rect.name = "LoungeBgOptional"
	_bg_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex_rect.modulate = Color(0.85, 0.90, 1.0, 0.56)
	_bg_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(LOUNGE_BG_PATH):
		_bg_tex_rect.texture = ResourceLoader.load(LOUNGE_BG_PATH) as Texture2D
		_bg_tex_rect.visible = (_bg_tex_rect.texture != null)
	else:
		_bg_tex_rect.visible = false
	add_child(_bg_tex_rect)

	# 3. Hub Menu Layer
	_hub_panel = MarginContainer.new()
	_hub_panel.name = "HubMenu"
	_hub_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hub_panel.add_theme_constant_override("margin_left", 34)
	_hub_panel.add_theme_constant_override("margin_right", 34)
	_hub_panel.add_theme_constant_override("margin_top", 22)
	_hub_panel.add_theme_constant_override("margin_bottom", 20)
	add_child(_hub_panel)

	var hub_vb: VBoxContainer = VBoxContainer.new()
	hub_vb.add_theme_constant_override("separation", 14)
	_hub_panel.add_child(hub_vb)

	# Top Cyberpunk Command Header Deck
	var top_bar: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	top_bar.setup_cyber(
		MinigameCyberTheme.COL_NEON_CYAN,
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		Color(0.032, 0.056, 0.098, 0.90),
		20.0,
		6.0,
		22.0,
		6.0,
		24,
		12,
		true,
		true
	)
	hub_vb.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 16)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(top_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	top_hb.add_child(title_vb)

	var deck_tag: Label = Label.new()
	deck_tag.text = "// ARK.RECREATION.DECK // K-7.HOLOCABINET.NET  ·  SYS.ONLINE"
	MinigameCyberTheme.style_mono_label(deck_tag, 11, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	title_vb.add_child(deck_tag)

	var main_title: Label = Label.new()
	main_title.text = "K-7 候鸟号 · 船员休闲舱全息娱乐终端"
	MinigameCyberTheme.style_header_label(main_title, 25, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_MOLTEN_GOLD)
	title_vb.add_child(main_title)

	var sub_title: Label = Label.new()
	sub_title.text = "星际航行间歇的精工战术与音律演练 · 赢取星际信用点、行星特产与 S 级里程碑纪念卡"
	MinigameCyberTheme.style_body_label(sub_title, 13, MinigameCyberTheme.COL_TEXT_SUB, MinigameCyberTheme.COL_NEON_CYAN)
	title_vb.add_child(sub_title)

	# Difficulty Switcher
	var diff_hb: HBoxContainer = HBoxContainer.new()
	diff_hb.add_theme_constant_override("separation", 10)
	top_hb.add_child(diff_hb)

	_diff_std_btn = Button.new()
	_diff_std_btn.text = "标准勘探"
	_diff_std_btn.custom_minimum_size = Vector2(118.0, 40.0)
	_diff_std_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		set_difficulty(MinigameRewards.DIFF_STANDARD)
	)
	diff_hb.add_child(_diff_std_btn)

	_diff_mst_btn = Button.new()
	_diff_mst_btn.text = "深空大师 (+35%)"
	_diff_mst_btn.custom_minimum_size = Vector2(154.0, 40.0)
	_diff_mst_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		set_difficulty(MinigameRewards.DIFF_MASTER)
	)
	diff_hb.add_child(_diff_mst_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "离开终端 [Esc]"
	close_btn.custom_minimum_size = Vector2(142.0, 40.0)
	MinigameCyberTheme.style_cyber_button(close_btn, MinigameCyberTheme.COL_CRIMSON, false, true)
	close_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		close_hub()
	)
	top_hb.add_child(close_btn)

	# 3 Asymmetric 45° Cut-Corner Cyberpunk Arcade Holocabinets
	var cards_hb: HBoxContainer = HBoxContainer.new()
	cards_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_hb.add_theme_constant_override("separation", 18)
	hub_vb.add_child(cards_hb)

	_preview_canvases.clear()
	for meta: Dictionary in GAME_CARDS_META:
		cards_hb.add_child(_build_game_card(meta))

	# Footer Reward Telemetry Strip
	var foot_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	foot_panel.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.028, 0.048, 0.084, 0.90),
		12.0,
		4.0,
		14.0,
		4.0,
		18,
		9,
		true,
		false
	)
	hub_vb.add_child(foot_panel)

	var foot_hb: HBoxContainer = HBoxContainer.new()
	foot_hb.add_theme_constant_override("separation", 12)
	foot_panel.add_child(foot_hb)

	var foot_tag: Label = Label.new()
	foot_tag.text = "// DECK.TELEMETRY"
	MinigameCyberTheme.style_mono_label(foot_tag, 11, MinigameCyberTheme.COL_MOLTEN_GOLD, MinigameCyberTheme.COL_MOLTEN_GOLD)
	foot_hb.add_child(foot_tag)

	_toast_lbl = Label.new()
	_toast_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_toast_lbl.text = "提示：每款终端每日享行星加成轮换；首次达成 S 级评级可解锁专属纪念卡牌并获额外 100 星际信用点！"
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MinigameCyberTheme.style_body_label(_toast_lbl, 13, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_NEON_CYAN)
	foot_hb.add_child(_toast_lbl)

	# 4. Active Mini-Game Views Container
	_game_container = Control.new()
	_game_container.name = "ActiveGameContainer"
	_game_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game_container.visible = false
	add_child(_game_container)

	_stardrift_view = StarDriftView.new()
	_stardrift_view.name = "StarDriftView"
	_stardrift_view.visible = false
	_stardrift_view.game_completed.connect(_on_minigame_completed)
	_stardrift_view.back_requested.connect(_return_to_hub_menu)
	_game_container.add_child(_stardrift_view)

	_matrix_view = MatrixDuelView.new()
	_matrix_view.name = "MatrixDuelView"
	_matrix_view.visible = false
	_matrix_view.game_completed.connect(_on_minigame_completed)
	_matrix_view.back_requested.connect(_return_to_hub_menu)
	_game_container.add_child(_matrix_view)
	_matrix_view.set_linyan_unlocked(_linyan_joined)

	_harmonic_view = HarmonicCoreView.new()
	_harmonic_view.name = "HarmonicCoreView"
	_harmonic_view.visible = false
	_harmonic_view.game_completed.connect(_on_minigame_completed)
	_harmonic_view.back_requested.connect(_return_to_hub_menu)
	_game_container.add_child(_harmonic_view)

	_refresh_difficulty_buttons()


func _build_game_card(meta: Dictionary) -> PanelContainer:
	var gid: String = str(meta["id"])
	var acc: Color = meta["accent"] as Color
	var acc2: Color = meta["accent_alt"] as Color

	var card: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.setup_cyber(
		acc,
		acc2,
		Color(0.032, 0.056, 0.096, 0.92),
		18.0,
		6.0,
		24.0,
		6.0,
		18,
		14,
		true,
		true
	)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	card.add_child(vb)

	# Telemetry code + Daily Bonus Pill
	var code_hb: HBoxContainer = HBoxContainer.new()
	code_hb.add_theme_constant_override("separation", 8)
	vb.add_child(code_hb)

	var code_lbl: Label = Label.new()
	code_lbl.text = str(meta["code"])
	code_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	MinigameCyberTheme.style_mono_label(code_lbl, 11, acc2, acc2)
	code_hb.add_child(code_lbl)

	var bonus_lbl: Label = Label.new()
	bonus_lbl.text = "★ 今日行星加成 +25%"
	bonus_lbl.add_theme_font_override("font", MinigameCyberTheme.get_body_font())
	bonus_lbl.add_theme_font_size_override("font_size", 12)
	bonus_lbl.add_theme_color_override("font_color", Color("#FFE082"))
	bonus_lbl.add_theme_color_override("font_outline_color", Color("#05070E"))
	bonus_lbl.add_theme_constant_override("outline_size", 1)
	var bonus_sb: StyleBoxFlat = MinigameCyberTheme.make_cut_stylebox(Color(0.10, 0.08, 0.03, 0.92), Color("#FFB830"), 7, 2, 7, 2, 9, 3)
	bonus_sb.border_width_left = 2
	bonus_sb.border_width_right = 2
	bonus_sb.border_width_top = 1
	bonus_sb.border_width_bottom = 2
	bonus_sb.shadow_color = Color(1.0, 0.72, 0.19, 0.28)
	bonus_sb.shadow_size = 4
	bonus_lbl.add_theme_stylebox_override("normal", bonus_sb)
	code_hb.add_child(bonus_lbl)
	_bonus_badges[gid] = bonus_lbl

	# Title + English subtitle
	var t_lbl: Label = Label.new()
	t_lbl.text = str(meta["title"])
	MinigameCyberTheme.style_header_label(t_lbl, 22, MinigameCyberTheme.COL_TEXT_MAIN, acc)
	vb.add_child(t_lbl)

	var en_lbl: Label = Label.new()
	en_lbl.text = str(meta["en"])
	MinigameCyberTheme.style_mono_label(en_lbl, 11, acc.lerp(Color.WHITE, 0.18), acc)
	vb.add_child(en_lbl)

	# Chamfered Painted Banner / High-Craft Procedural Holographic Viewport
	var preview: _GameCardArtCanvas = _GameCardArtCanvas.new()
	preview.game_id = gid
	preview.icon_kind = str(meta["icon_kind"])
	preview.col_primary = acc
	preview.col_secondary = acc2
	preview.banner_tex = MinigameCyberTheme.get_banner_texture(gid)
	preview.custom_minimum_size = Vector2(0.0, 168.0)
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(preview)
	_preview_canvases.append(preview)

	# Rules summary (CJK Kinsoku wrapped cleanly)
	var rules_lbl: Label = Label.new()
	rules_lbl.text = UiTheme.wrap_cjk_kinsoku(str(meta["rules"]), UiTheme.get_ui_font_bold(), 13, 330.0)
	rules_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_lbl.custom_minimum_size = Vector2(0.0, 62.0)
	MinigameCyberTheme.style_body_label(rules_lbl, 13, Color("#E4F2F7"), MinigameCyberTheme.COL_OUTLINE_INK)
	vb.add_child(rules_lbl)
	_rules_labels[gid] = rules_lbl

	# Reward & Record Telemetry Strip
	var info_box: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	info_box.setup_cyber(
		Color(acc2.r, acc2.g, acc2.b, 0.65),
		acc,
		Color(0.020, 0.038, 0.068, 0.88),
		10.0,
		3.0,
		10.0,
		3.0,
		12,
		7,
		false,
		false
	)
	vb.add_child(info_box)

	var info_vb: VBoxContainer = VBoxContainer.new()
	info_vb.add_theme_constant_override("separation", 3)
	info_box.add_child(info_vb)

	var rew_lbl: Label = Label.new()
	rew_lbl.text = str(meta["reward_hint"])
	MinigameCyberTheme.style_body_label(rew_lbl, 12, acc2.lerp(Color.WHITE, 0.12), acc2)
	info_vb.add_child(rew_lbl)

	var best_lbl: Label = Label.new()
	MinigameCyberTheme.style_body_label(best_lbl, 12, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD)
	info_vb.add_child(best_lbl)
	_best_labels[gid] = best_lbl

	# Asymmetric 45° Cyberpunk Engage Button
	var launch_btn: MinigameCyberTheme.CyberEngageButton = MinigameCyberTheme.CyberEngageButton.new()
	launch_btn.custom_minimum_size = Vector2(0.0, 46.0)
	launch_btn.setup_engage("启动终端 // ENGAGE", acc, MinigameCyberTheme.COL_MOLTEN_GOLD)
	launch_btn.pressed.connect(func() -> void:
		launch_game(gid)
	)
	vb.add_child(launch_btn)
	return card


func _refresh_difficulty_buttons() -> void:
	if _diff_std_btn == null or _diff_mst_btn == null:
		return
	var is_std: bool = (difficulty == MinigameRewards.DIFF_STANDARD)
	MinigameCyberTheme.style_cyber_button(_diff_std_btn, MinigameCyberTheme.COL_NEON_CYAN, is_std, false)
	MinigameCyberTheme.style_cyber_button(_diff_mst_btn, MinigameCyberTheme.COL_COSMIC_MAGENTA, not is_std, false)


func _refresh_hub_cards() -> void:
	for gid: String in MinigameRewards.ALL_GAMES:
		if _best_labels.has(gid):
			var bl: Label = _best_labels[gid] as Label
			var bscore: int = int(rewards.best_scores.get(gid, 0))
			var brank: String = str(rewards.best_ranks.get(gid, ""))
			var dim_pct: int = int(roundf(rewards.get_diminishing_factor(gid) * 100.0))
			if bscore > 0:
				bl.text = "最佳纪录：%d（评级 %s）｜收益倍率 %d%%" % [bscore, brank, dim_pct]
			else:
				bl.text = "尚未挑战 · 首次 S 级解锁里程碑纪念卡"
		if _bonus_badges.has(gid):
			var bb: Label = _bonus_badges[gid] as Label
			bb.visible = (gid == rewards.bonus_game_id)
	if _rules_labels.has(MinigameRewards.GAME_MATRIX_DUEL):
		var mlbl: Label = _rules_labels[MinigameRewards.GAME_MATRIX_DUEL] as Label
		var m_rules: String = "与 K-7 船员（7、托马、伊内斯、老陈、苗岚、林砚、312 留声模拟）展开 3×3 全息量子芯片对弈！高通量边压制翻转，三格同元素触发纯元链翻！" if _linyan_joined else "与 K-7 船员（7、托马、伊内斯、老陈、苗岚、312 留声模拟）展开 3×3 全息量子芯片对弈！高通量边压制翻转，三格同元素触发纯元链翻！"
		mlbl.text = UiTheme.wrap_cjk_kinsoku(m_rules, UiTheme.get_ui_font_bold(), 13, 330.0)


func _on_minigame_completed(summary: Dictionary) -> void:
	var gid: String = str(summary.get("game_id", _active_game_id))
	var score_v: int = int(summary.get("score", 0))
	var rank_v: String = str(summary.get("rank", "C"))
	var diff_v: String = str(summary.get("difficulty", difficulty))
	var elapsed_v: float = float(summary.get("elapsed", 10.0))
	var tag_v: String = str(summary.get("sector_id", rewards.current_planet_tag))
	var payload: Dictionary = rewards.settle_run(gid, score_v, rank_v, diff_v, elapsed_v, tag_v, false)
	_refresh_hub_cards()

	var credits: int = int(payload.get("star_credits", 0))
	var cards: Array = payload.get("unlock_card_ids", []) as Array
	var unlock_note: String = (" · 解锁纪念卡：%s！" % ", ".join(PackedStringArray(cards))) if not cards.is_empty() else ""
	if _toast_lbl != null:
		_toast_lbl.text = "奖励已发放：+%d 星际信用点（评级 %s · 得分 %d）%s" % [credits, rank_v, score_v, unlock_note]
		_toast_timer = 8.0
	reward_claimed.emit(payload)


func _process(delta: float) -> void:
	if not visible:
		return
	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - delta)
	if DisplayServer.get_name() != "headless":
		if _holo_backdrop != null:
			_holo_backdrop.t += delta
			_holo_backdrop.queue_redraw()
		if _hub_panel != null and _hub_panel.visible:
			for pv: _GameCardArtCanvas in _preview_canvases:
				pv.anim_t += delta
				pv.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	var ke: InputEventKey = event as InputEventKey
	if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _active_game_id != "":
			_return_to_hub_menu()
		else:
			close_hub()


class _ArcadeBackdropCanvas extends Control:
	var t: float = 0.0
	var _stars: Array[Dictionary] = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r: RandomNumberGenerator = RandomNumberGenerator.new()
		r.seed = 20260417
		for _i: int in range(120):
			_stars.append({
				"x": r.randf(),
				"y": r.randf(),
				"sz": r.randf_range(0.8, 2.5),
				"sp": r.randf_range(0.003, 0.012),
				"ph": r.randf_range(0.0, TAU),
				"hero": r.randf() < 0.14,
				"tint": r.randi_range(0, 2),
			})

	func _draw() -> void:
		if size.x < 10.0 or size.y < 10.0:
			return
		var w: float = size.x
		var h: float = size.y

		# Layered deep cosmic gradient (midnight indigo -> void obsidian -> deep teal deck floor)
		var bands: int = 12
		for bi: int in range(bands):
			var u0: float = float(bi) / float(bands)
			var u1: float = float(bi + 1) / float(bands)
			var mid: float = (u0 + u1) * 0.5
			var col: Color = Color(
				lerpf(0.020, 0.042, sin(mid * PI)),
				lerpf(0.024, 0.068, mid),
				lerpf(0.065, 0.115, sin(mid * PI * 0.85)),
				1.0
			)
			draw_rect(Rect2(0.0, h * u0, w, h * (u1 - u0) + 1.0), col, true)

		# Volumetric cosmic nebula clouds (magenta + cyan + warm gold wisps)
		var neb_specs: Array[Dictionary] = [
			{ "p": Vector2(0.18, 0.28), "r": 0.40, "c": MinigameCyberTheme.COL_COSMIC_MAGENTA },
			{ "p": Vector2(0.82, 0.24), "r": 0.36, "c": MinigameCyberTheme.COL_NEON_CYAN },
			{ "p": Vector2(0.50, 0.68), "r": 0.42, "c": MinigameCyberTheme.COL_MOLTEN_GOLD },
			{ "p": Vector2(0.76, 0.78), "r": 0.34, "c": MinigameCyberTheme.COL_COSMIC_MAGENTA },
		]
		for ns: Dictionary in neb_specs:
			var cp: Vector2 = ns["p"] as Vector2
			var center: Vector2 = Vector2(cp.x * w, cp.y * h)
			var base_r: float = float(ns["r"]) * minf(w, h)
			var nc: Color = ns["c"] as Color
			for k: int in range(4):
				var rr: float = base_r * (1.0 - float(k) * 0.22)
				draw_circle(center, rr, Color(nc.r, nc.g, nc.b, 0.026 + float(k) * 0.010))

		# Distant rotating orbital astrolabe rings behind the arcade deck
		var astro_c: Vector2 = Vector2(w * 0.50, h * 0.46)
		var astro_r: float = minf(w, h) * 0.44
		draw_arc(astro_c, astro_r, 0.0, TAU, 84, Color(0.0, 0.90, 1.0, 0.075), 1.5, true)
		draw_arc(astro_c, astro_r * 0.76, t * 0.08, t * 0.08 + PI * 1.4, 64, Color(0.78, 0.36, 1.0, 0.095), 1.6, true)
		draw_arc(astro_c, astro_r * 0.56, -t * 0.12, -t * 0.12 + PI * 1.15, 48, Color(1.0, 0.72, 0.19, 0.085), 1.4, true)

		# Perspective cyber-grid deck floor along lower third
		var horizon_y: float = h * 0.68
		var grid_col: Color = Color(0.0, 0.90, 1.0, 0.075)
		for gi: int in range(1, 8):
			var u: float = float(gi) / 8.0
			var gy: float = lerpf(horizon_y, h, u * u)
			draw_line(Vector2(0.0, gy), Vector2(w, gy), Color(grid_col.r, grid_col.g, grid_col.b, 0.04 + 0.06 * u), 1.0)
		var vx: float = w * 0.5
		for vi: int in range(-9, 10):
			var bx: float = vx + float(vi) * (w * 0.095)
			var tx: float = vx + float(vi) * (w * 0.028)
			draw_line(Vector2(tx, horizon_y), Vector2(bx, h), Color(0.0, 0.90, 1.0, 0.055), 1.0)

		# Multi-layer twinkling starfield with diffraction cross-flares on hero stars
		for s: Dictionary in _stars:
			var px: float = fposmod(float(s["x"]) - t * float(s["sp"]), 1.0) * w
			var py: float = float(s["y"]) * h
			var al: float = 0.36 + 0.54 * (0.5 + 0.5 * sin(t * 2.1 + float(s["ph"])))
			var tint_idx: int = int(s["tint"])
			var scol: Color = Color(0.76, 0.96, 1.0, al) if tint_idx == 0 else (Color(0.96, 0.80, 1.0, al) if tint_idx == 1 else Color(1.0, 0.94, 0.80, al))
			var sz: float = float(s["sz"])
			draw_circle(Vector2(px, py), sz, scol)
			if bool(s["hero"]):
				var flare: float = sz * 3.4
				draw_line(Vector2(px - flare, py), Vector2(px + flare, py), Color(scol.r, scol.g, scol.b, al * 0.55), 1.1, true)
				draw_line(Vector2(px, py - flare), Vector2(px, py + flare), Color(scol.r, scol.g, scol.b, al * 0.55), 1.1, true)

		# Subtle holographic CRT scanlines
		var step_y: float = 24.0
		var y: float = fposmod(t * 14.0, step_y)
		while y < h:
			draw_line(Vector2(0.0, y), Vector2(w, y), Color(0.0, 0.90, 1.0, 0.025), 1.0)
			y += step_y


class _GameCardArtCanvas extends Control:
	var game_id: String = ""
	var icon_kind: String = "stardrift"
	var col_primary: Color = Color("#C75CFF")
	var col_secondary: Color = Color("#00E5FF")
	var banner_tex: Texture2D = null
	var anim_t: float = 0.0

	func _draw() -> void:
		if size.x < 24.0 or size.y < 24.0:
			return
		var rect: Rect2 = Rect2(Vector2.ZERO, size)
		var frame_poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(rect, 14.0, 5.0, 16.0, 5.0)
		MinigameCyberTheme.safe_poly(self, frame_poly, Color(0.016, 0.024, 0.048, 0.98))

		var inner: Rect2 = rect.grow(-3.0)
		if banner_tex != null:
			_draw_banner_cover(banner_tex, inner)
			# Subtle holographic vignette + CRT scanline overlay so painted art sits seamlessly inside the cabinet
			draw_rect(Rect2(inner.position.x, inner.end.y - inner.size.y * 0.28, inner.size.x, inner.size.y * 0.28), Color(0.02, 0.03, 0.07, 0.46), true)
			var sy: float = inner.position.y + 4.0
			while sy < inner.end.y - 2.0:
				draw_line(Vector2(inner.position.x, sy), Vector2(inner.end.x, sy), Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.04), 1.0)
				sy += 5.0
		else:
			_draw_procedural_artwork(inner)

		# Mask 45° chamfer corners cleanly against cabinet interior so banners & procedural art stay flush inside the cut-corner frame
		var mask_col: Color = Color(0.032, 0.056, 0.096, 1.0)
		MinigameCyberTheme.safe_poly(self, PackedVector2Array([Vector2(0.0, 0.0), Vector2(14.0, 0.0), Vector2(0.0, 14.0)]), mask_col)
		MinigameCyberTheme.safe_poly(self, PackedVector2Array([Vector2(size.x, 0.0), Vector2(size.x - 5.0, 0.0), Vector2(size.x, 5.0)]), mask_col)
		MinigameCyberTheme.safe_poly(self, PackedVector2Array([Vector2(size.x, size.y), Vector2(size.x - 16.0, size.y), Vector2(size.x, size.y - 16.0)]), mask_col)
		MinigameCyberTheme.safe_poly(self, PackedVector2Array([Vector2(0.0, size.y), Vector2(5.0, size.y), Vector2(0.0, size.y - 5.0)]), mask_col)

		# Corner HUD targeting brackets inside viewport + chamfered ink/neon bezel
		MinigameCyberTheme.draw_corner_brackets(self, inner.grow(-6.0), 12.0, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.72), 1.8)
		MinigameCyberTheme.draw_closed_poly(self, frame_poly, MinigameCyberTheme.COL_INK, 3.4)
		var rim_poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(rect.grow(-1.5), 13.0, 4.0, 15.0, 4.0)
		MinigameCyberTheme.draw_closed_poly(self, rim_poly, Color(col_primary.r, col_primary.g, col_primary.b, 0.85), 1.6)
		# Top-right LIVE feed pip
		var pip_pos: Vector2 = Vector2(inner.end.x - 14.0, inner.position.y + 12.0)
		draw_circle(pip_pos, 4.2, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.35))
		draw_circle(pip_pos, 2.2, col_secondary.lerp(Color.WHITE, 0.3))

	func _draw_banner_cover(tex: Texture2D, target: Rect2) -> void:
		var tsz: Vector2 = tex.get_size()
		if tsz.x <= 1.0 or tsz.y <= 1.0:
			draw_texture_rect(tex, target, false)
			return
		var target_aspect: float = target.size.x / maxf(1.0, target.size.y)
		var tex_aspect: float = tsz.x / tsz.y
		var src: Rect2 = Rect2(Vector2.ZERO, tsz)
		if tex_aspect > target_aspect:
			var crop_w: float = tsz.y * target_aspect
			src = Rect2((tsz.x - crop_w) * 0.5, 0.0, crop_w, tsz.y)
		else:
			var crop_h: float = tsz.x / target_aspect
			src = Rect2(0.0, (tsz.y - crop_h) * 0.5, tsz.x, crop_h)
		draw_texture_rect_region(tex, target, src, Color.WHITE)

	func _draw_procedural_artwork(r: Rect2) -> void:
		var c: Vector2 = r.get_center()
		var w: float = r.size.x
		var h: float = r.size.y
		var rad: float = minf(w, h) * 0.38

		# Multi-band cosmic gradient backdrop + volumetric nebula glow
		for bi: int in range(6):
			var u0: float = float(bi) / 6.0
			var u1: float = float(bi + 1) / 6.0
			var gcol: Color = Color(
				lerpf(0.025, 0.065, u0),
				lerpf(0.020, 0.048, sin(u0 * PI)),
				lerpf(0.075, 0.135, 1.0 - u0 * 0.4),
				1.0
			)
			draw_rect(Rect2(r.position.x, r.position.y + h * u0, w, h * (u1 - u0) + 1.0), gcol, true)

		# Nebula clouds
		draw_circle(c + Vector2(-w * 0.24, -h * 0.12), rad * 1.45, Color(col_primary.r, col_primary.g, col_primary.b, 0.14))
		draw_circle(c + Vector2(w * 0.22, h * 0.16), rad * 1.30, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.14))
		draw_circle(c, rad * 0.85, Color(col_primary.r, col_primary.g, col_primary.b, 0.12))

		# Deterministic sparkling dust stars
		for si: int in range(28):
			var sx: float = r.position.x + fposmod(float(si) * 0.371 + 0.13, 0.94) * w + w * 0.03
			var sy: float = r.position.y + fposmod(float(si) * 0.617 + 0.09, 0.88) * h + h * 0.06
			var s_al: float = 0.35 + 0.45 * (0.5 + 0.5 * sin(anim_t * 2.5 + float(si)))
			draw_circle(Vector2(sx, sy), 1.0 + float(si % 3) * 0.45, Color(0.90, 0.97, 1.0, s_al))

		# Perspective cyber-grid along lower horizon
		var hy: float = r.position.y + h * 0.64
		for gi: int in range(1, 5):
			var u: float = float(gi) / 5.0
			var gy: float = lerpf(hy, r.end.y, u * u)
			draw_line(Vector2(r.position.x, gy), Vector2(r.end.x, gy), Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.12), 1.0)
		for vi: int in range(-5, 6):
			var tx: float = c.x + float(vi) * w * 0.06
			var bx: float = c.x + float(vi) * w * 0.16
			draw_line(Vector2(tx, hy), Vector2(bx, r.end.y), Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.10), 1.0)

		if icon_kind == "stardrift":
			_draw_art_stardrift(r, c, rad)
		elif icon_kind == "matrix":
			_draw_art_matrix(r, c, rad)
		else:
			_draw_art_harmonic(r, c, rad)

	func _draw_art_stardrift(r: Rect2, c: Vector2, rad: float) -> void:
		# Jagged inked asteroid silhouette with glowing magenta fissures (upper-left)
		var ast_c: Vector2 = c + Vector2(-rad * 1.38, -rad * 0.32)
		var ast_r: float = rad * 0.46
		var ast_pts: PackedVector2Array = PackedVector2Array()
		var scales: Array[float] = [1.05, 0.82, 1.12, 0.78, 1.0, 0.88, 1.08, 0.84]
		for i: int in range(scales.size()):
			var a: float = float(i) * TAU / float(scales.size()) + 0.25
			ast_pts.append(ast_c + Vector2(cos(a), sin(a)) * ast_r * scales[i])
		MinigameCyberTheme.safe_poly(self, ast_pts, Color("#242D40"))
		MinigameCyberTheme.draw_closed_poly(self, ast_pts, MinigameCyberTheme.COL_INK, 2.8)
		draw_line(ast_c + Vector2(-ast_r * 0.45, -ast_r * 0.1), ast_c + Vector2(ast_r * 0.35, ast_r * 0.28), col_primary, 2.0, true)
		draw_line(ast_c + Vector2(-ast_r * 0.1, ast_r * 0.35), ast_c + Vector2(ast_r * 0.2, -ast_r * 0.32), col_primary.lerp(Color.WHITE, 0.3), 1.4, true)

		# Faceted multi-layer crystalline cluster (right) with target-lock HUD brackets
		var crys_c: Vector2 = c + Vector2(rad * 1.18, rad * 0.14)
		draw_circle(crys_c, rad * 0.72, Color(col_primary.r, col_primary.g, col_primary.b, 0.20))
		var cr_outer: PackedVector2Array = PackedVector2Array([
			crys_c + Vector2(0.0, -rad * 0.56),
			crys_c + Vector2(rad * 0.36, -rad * 0.16),
			crys_c + Vector2(rad * 0.28, rad * 0.44),
			crys_c + Vector2(0.0, rad * 0.56),
			crys_c + Vector2(-rad * 0.34, rad * 0.20),
			crys_c + Vector2(-rad * 0.30, -rad * 0.26),
		])
		var cr_inner: PackedVector2Array = PackedVector2Array([
			crys_c + Vector2(0.0, -rad * 0.34),
			crys_c + Vector2(rad * 0.18, 0.0),
			crys_c + Vector2(0.0, rad * 0.30),
			crys_c + Vector2(-rad * 0.16, -rad * 0.04),
		])
		MinigameCyberTheme.safe_poly(self, cr_outer, col_primary)
		MinigameCyberTheme.safe_poly(self, cr_inner, Color("#FCE7FF"))
		MinigameCyberTheme.draw_closed_poly(self, cr_outer, MinigameCyberTheme.COL_INK, 2.8)
		MinigameCyberTheme.draw_corner_brackets(self, Rect2(crys_c - Vector2(rad * 0.58, rad * 0.62), Vector2(rad * 1.16, rad * 1.24)), 9.0, col_secondary, 1.8)

		# Tractor-beam lightning arc from shuttle to crystal
		var ship_c: Vector2 = c + Vector2(-rad * 0.32, rad * 0.08)
		var arc_pts: PackedVector2Array = PackedVector2Array([
			ship_c + Vector2(rad * 0.52, -rad * 0.12),
			ship_c.lerp(crys_c, 0.42) + Vector2(0.0, -10.0),
			ship_c.lerp(crys_c, 0.68) + Vector2(0.0, 9.0),
			crys_c,
		])
		draw_polyline(arc_pts, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.42), 6.0, true)
		draw_polyline(arc_pts, Color("#E8FDFF"), 2.0, true)

		# Twin plasma thruster plumes + sweeping motion ribbon
		var ang: float = -0.22
		var tail_p: Vector2 = ship_c + Vector2(-rad * 0.52, 0.0).rotated(ang)
		var plume_outer: PackedVector2Array = PackedVector2Array([
			tail_p + Vector2(0.0, -rad * 0.22).rotated(ang),
			tail_p + Vector2(-rad * 1.25, 0.0).rotated(ang),
			tail_p + Vector2(0.0, rad * 0.22).rotated(ang),
		])
		var plume_core: PackedVector2Array = PackedVector2Array([
			tail_p + Vector2(0.0, -rad * 0.11).rotated(ang),
			tail_p + Vector2(-rad * 0.78, 0.0).rotated(ang),
			tail_p + Vector2(0.0, rad * 0.11).rotated(ang),
		])
		MinigameCyberTheme.safe_poly(self, plume_outer, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.65))
		MinigameCyberTheme.safe_poly(self, plume_core, Color("#FFFFFF"))

		# Sleek multi-part hand-inked cyber-shuttle
		var wings: PackedVector2Array = PackedVector2Array([
			ship_c + Vector2(rad * 0.76, 0.0).rotated(ang),
			ship_c + Vector2(-rad * 0.42, -rad * 0.56).rotated(ang),
			ship_c + Vector2(-rad * 0.24, -rad * 0.14).rotated(ang),
			ship_c + Vector2(-rad * 0.48, 0.0).rotated(ang),
			ship_c + Vector2(-rad * 0.24, rad * 0.14).rotated(ang),
			ship_c + Vector2(-rad * 0.42, rad * 0.56).rotated(ang),
		])
		var fuselage: PackedVector2Array = PackedVector2Array([
			ship_c + Vector2(rad * 0.82, 0.0).rotated(ang),
			ship_c + Vector2(rad * 0.06, -rad * 0.22).rotated(ang),
			ship_c + Vector2(-rad * 0.44, -rad * 0.14).rotated(ang),
			ship_c + Vector2(-rad * 0.44, rad * 0.14).rotated(ang),
			ship_c + Vector2(rad * 0.06, rad * 0.22).rotated(ang),
		])
		MinigameCyberTheme.safe_poly(self, wings, Color("#8BA4BC"))
		MinigameCyberTheme.draw_closed_poly(self, wings, MinigameCyberTheme.COL_INK, 2.8)
		MinigameCyberTheme.safe_poly(self, fuselage, Color("#EBF5FC"))
		MinigameCyberTheme.draw_closed_poly(self, fuselage, MinigameCyberTheme.COL_INK, 2.4)
		var canopy: PackedVector2Array = PackedVector2Array([
			ship_c + Vector2(rad * 0.44, 0.0).rotated(ang),
			ship_c + Vector2(rad * 0.08, -rad * 0.11).rotated(ang),
			ship_c + Vector2(-rad * 0.08, 0.0).rotated(ang),
			ship_c + Vector2(rad * 0.08, rad * 0.11).rotated(ang),
		])
		MinigameCyberTheme.safe_poly(self, canopy, col_secondary)
		MinigameCyberTheme.draw_closed_poly(self, canopy, MinigameCyberTheme.COL_INK, 1.6)

		# Orbit radar arc framing the scene
		draw_arc(c, rad * 1.18, -0.7 + anim_t * 0.2, 1.6 + anim_t * 0.2, 32, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.35), 1.6, true)

	func _draw_art_matrix(r: Rect2, c: Vector2, rad: float) -> void:
		# Rotating astrolabe coordinate rings behind the 3x3 holo-matrix
		draw_arc(c, rad * 1.24, 0.0, TAU, 56, Color(col_primary.r, col_primary.g, col_primary.b, 0.25), 1.6, true)
		draw_arc(c, rad * 1.04, anim_t * 0.3, anim_t * 0.3 + PI * 1.35, 42, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.36), 1.8, true)
		for ti: int in range(16):
			var a: float = float(ti) * TAU / 16.0 - anim_t * 0.15
			draw_line(c + Vector2(cos(a), sin(a)) * rad * 1.18, c + Vector2(cos(a), sin(a)) * rad * 1.28, Color(col_primary.r, col_primary.g, col_primary.b, 0.45), 1.4, true)

		var cell: float = rad * 0.66
		var ox: float = c.x - cell * 1.5
		var oy: float = c.y - cell * 1.5

		# Glowing circuit traces linking adjacent sockets
		for row: int in range(3):
			var ly: float = oy + (float(row) + 0.5) * cell
			draw_line(Vector2(ox + cell * 0.5, ly), Vector2(ox + cell * 2.5, ly), Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.38), 2.0, true)
		for col_i: int in range(3):
			var lx: float = ox + (float(col_i) + 0.5) * cell
			draw_line(Vector2(lx, oy + cell * 0.5), Vector2(lx, oy + cell * 2.5), Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.38), 2.0, true)

		# 9 chamfered octagonal sockets with 5 populated quantum chips
		var f_mono: Font = MinigameCyberTheme.get_mono_font()
		for row2: int in range(3):
			for col2: int in range(3):
				var cr: Rect2 = Rect2(ox + float(col2) * cell + 3.5, oy + float(row2) * cell + 3.5, cell - 7.0, cell - 7.0)
				var spoly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(cr, 7.0, 7.0, 7.0, 7.0)
				var idx: int = row2 * 3 + col2
				var is_diag: bool = (row2 == col2)
				var is_enemy: bool = (idx == 2 or idx == 6)
				if is_diag:
					MinigameCyberTheme.safe_poly(self, spoly, Color(0.05, 0.24, 0.30, 0.96))
					MinigameCyberTheme.draw_closed_poly(self, spoly, MinigameCyberTheme.COL_INK, 2.4)
					MinigameCyberTheme.draw_closed_poly(self, MinigameCyberTheme.make_cut_rect_poly(cr.grow(-1.5), 6.0, 6.0, 6.0, 6.0), col_primary, 1.8)
					draw_circle(cr.get_center(), cell * 0.16, Color(col_primary.r, col_primary.g, col_primary.b, 0.85))
					MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(cr.position.x, cr.position.y + 11.0), "8", HORIZONTAL_ALIGNMENT_CENTER, cr.size.x, 9, Color("#FFF7E6"), col_primary, 2)
				elif is_enemy:
					MinigameCyberTheme.safe_poly(self, spoly, Color(0.28, 0.06, 0.16, 0.94))
					MinigameCyberTheme.draw_closed_poly(self, spoly, MinigameCyberTheme.COL_INK, 2.4)
					MinigameCyberTheme.draw_closed_poly(self, MinigameCyberTheme.make_cut_rect_poly(cr.grow(-1.5), 6.0, 6.0, 6.0, 6.0), MinigameCyberTheme.COL_COSMIC_MAGENTA, 1.6)
					draw_circle(cr.get_center(), cell * 0.14, Color(0.95, 0.35, 0.65, 0.80))
				else:
					MinigameCyberTheme.safe_poly(self, spoly, Color(0.03, 0.07, 0.11, 0.88))
					MinigameCyberTheme.draw_closed_poly(self, spoly, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.42), 1.2)
					draw_arc(cr.get_center(), 5.0, 0.0, TAU, 12, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.30), 1.0, true)

		# Blazing diagonal pure-resonance laser beam
		var p0: Vector2 = Vector2(ox + cell * 0.5, oy + cell * 0.5)
		var p2: Vector2 = Vector2(ox + cell * 2.5, oy + cell * 2.5)
		draw_line(p0, p2, Color(col_primary.r, col_primary.g, col_primary.b, 0.36), 12.0, true)
		draw_line(p0, p2, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.72), 5.0, true)
		draw_line(p0, p2, Color("#FFFDF2"), 2.2, true)
		for k: int in range(3):
			var node_p: Vector2 = p0.lerp(p2, float(k) * 0.5)
			var dia: PackedVector2Array = MinigameCyberTheme.make_regular_poly(node_p, 6.5, 4, 0.0)
			MinigameCyberTheme.safe_poly(self, dia, Color("#FFF9E0"))

	func _draw_art_harmonic(r: Rect2, c: Vector2, rad: float) -> void:
		var astro_c: Vector2 = Vector2(r.position.x + r.size.x * 0.36, c.y)
		var rr: float = rad * 0.96

		# Radial reverse-entropy nebula core
		draw_circle(astro_c, rr * 1.25, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.16))
		draw_circle(astro_c, rr * 0.85, Color(col_primary.r, col_primary.g, col_primary.b, 0.18))
		draw_circle(astro_c, rr * 0.45, Color(1.0, 0.72, 0.19, 0.22))

		# Rotating degree dial ticks
		for ti: int in range(24):
			var a: float = float(ti) * TAU / 24.0 + anim_t * 0.25
			var maj: bool = (ti % 3 == 0)
			draw_line(
				astro_c + Vector2(cos(a), sin(a)) * rr * (0.98 if maj else 1.04),
				astro_c + Vector2(cos(a), sin(a)) * rr * 1.14,
				Color(MinigameCyberTheme.COL_MOLTEN_GOLD.r, MinigameCyberTheme.COL_MOLTEN_GOLD.g, MinigameCyberTheme.COL_MOLTEN_GOLD.b, 0.75 if maj else 0.35),
				1.8 if maj else 1.1,
				true
			)

		# Chromatic-bloom concentric harmonic pulse rings
		draw_arc(astro_c, rr * 0.92, 0.0, TAU, 48, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.32), 7.0, true)
		draw_arc(astro_c, rr * 0.92, 0.0, TAU, 48, col_secondary, 2.2, true)
		draw_arc(astro_c, rr * 0.62, 0.0, TAU, 42, Color(1.0, 0.72, 0.19, 0.36), 6.0, true)
		draw_arc(astro_c, rr * 0.62, 0.0, TAU, 42, MinigameCyberTheme.COL_MOLTEN_GOLD, 2.4, true)
		draw_arc(astro_c, rr * 0.32, 0.0, TAU, 32, Color(col_primary.r, col_primary.g, col_primary.b, 0.42), 5.0, true)
		draw_arc(astro_c, rr * 0.32, 0.0, TAU, 32, col_primary, 2.2, true)
		# Faceted center reactor core jewel
		var jewel: PackedVector2Array = MinigameCyberTheme.make_regular_poly(astro_c, rr * 0.18, 8, PI / 8.0)
		MinigameCyberTheme.safe_poly(self, jewel, Color("#0A1D2C"))
		MinigameCyberTheme.draw_closed_poly(self, jewel, MinigameCyberTheme.COL_GOLD_BRIGHT, 2.0)

		# Right-side miniature cyberpunk CRT oscilloscope preview
		var sc: Rect2 = Rect2(r.position.x + r.size.x * 0.62, r.position.y + r.size.y * 0.18, r.size.x * 0.32, r.size.y * 0.64)
		var sc_poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(sc, 8.0, 3.0, 8.0, 3.0)
		MinigameCyberTheme.safe_poly(self, sc_poly, Color(0.02, 0.045, 0.08, 0.92))
		MinigameCyberTheme.draw_closed_poly(self, sc_poly, Color(col_primary.r, col_primary.g, col_primary.b, 0.65), 1.4)
		var w1: PackedVector2Array = PackedVector2Array()
		var w2: PackedVector2Array = PackedVector2Array()
		for i: int in range(25):
			var u: float = float(i) / 24.0
			var wx: float = lerpf(sc.position.x + 6.0, sc.end.x - 6.0, u)
			w1.append(Vector2(wx, sc.get_center().y + sin(u * TAU * 2.5 - anim_t * 3.0) * sc.size.y * 0.24))
			w2.append(Vector2(wx, sc.get_center().y + sin(u * TAU * 2.8 - anim_t * 3.0 + 0.5) * sc.size.y * 0.20))
		draw_polyline(w1, Color(1.0, 0.72, 0.19, 0.85), 2.4, true)
		draw_polyline(w2, col_primary, 2.2, true)
		# Mini spectral equalizer bars
		for bi: int in range(7):
			var bx: float = sc.position.x + 8.0 + float(bi) * ((sc.size.x - 16.0) / 7.0)
			var bh: float = (0.35 + 0.55 * absf(sin(anim_t * 3.2 + float(bi) * 0.9))) * 14.0
			draw_rect(Rect2(bx, sc.end.y - 6.0 - bh, 5.0, bh), Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.78), true)
