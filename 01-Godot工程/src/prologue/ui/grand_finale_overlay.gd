class_name GrandFinaleOverlay
extends Control

## 第十四章 终章 · 第 13 颗「归巢」《候鸟》· 真结局与 8 人船员尾声 / 致谢界面
## 完整承载：
##  1. 真结局主题句（「候鸟不是找到了一块陆地。它们是学会了把整片天空带在身上。」）
##  2. 完整 8 人船员尾声卡（含林砚 / E-04）与逐人专属 BreezeBlue 尾声语音播放
##  3. CH13→CH14 凡恩命运延续镜（witness_sun / let_fall）+ 守巢者新园丁 + 全收集金字名字簿彩蛋
##  4. 制作致谢切换、[巡览全 14 星图] 与 [返回标题 / 二周目] 干净复位

signal open_starmap_pressed
signal return_to_title_pressed
signal epilogue_crew_changed(crew_id: String, index: int)

const COL_GOLD: Color = Color("#F0C975")
const COL_TEAL: Color = Color("#5EC7A8")
const COL_TEXT: Color = Color("#F6EFE0")
const COL_MUTED: Color = Color("#A8C5BE")

var _state: PrologueStateManager = null
var _epilogues: Array[Dictionary] = []
var _selected_idx: int = 0
var _showing_credits: bool = false
var _all_names_complete: bool = false
var _fann_fate_text: String = ""

var _crew_tabs: Array[Button] = []
var _portrait_rect: TextureRect = null
var _crew_name_lbl: Label = null
var _crew_meta_lbl: Label = null
var _crew_story_lbl: Label = null
var _crew_quote_lbl: Label = null
var _epilogue_card_box: HBoxContainer = null
var _credits_scroll: VBoxContainer = null
var _credits_lbl: Label = null
var _fann_lbl: Label = null
var _namebook_lbl: Label = null
var _stats_lbl: Label = null
var _credits_btn: Button = null
var _title_btn: Button = null
var _voice_player: AudioStreamPlayer = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var coast_tex: Texture2D = PrologueTheme.load_tex_optional("map/home_coast/background.png")
	if coast_tex == null:
		coast_tex = PrologueTheme.load_tex_optional("map/k442_plateau/background.png")
	bg.texture = coast_tex
	bg.modulate = Color(0.54, 0.72, 0.68, 1.0)
	add_child(bg)

	var veil: ColorRect = ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.012, 0.036, 0.042, 0.84)
	add_child(veil)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(1040.0, 648.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.020, 0.058, 0.064, 0.97), COL_GOLD, 2, 12, 26, 20)
	)
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	# Eyebrow + True Ending Title + Theme Quote
	var eyebrow: Label = Label.new()
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.text = "TRUE ENDING // MIGRATORY BIRDS // 新历 404 年 · 夏"
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", COL_TEAL)
	vb.add_child(eyebrow)

	var title_lbl: Label = Label.new()
	title_lbl.name = "FinaleTitleLabel"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = "真结局 · 《候鸟》"
	title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title_lbl.add_theme_font_size_override("font_size", 30)
	title_lbl.add_theme_color_override("font_color", COL_GOLD)
	vb.add_child(title_lbl)

	var theme_quote: Label = Label.new()
	theme_quote.name = "ThemeQuoteLabel"
	theme_quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	theme_quote.text = "「候鸟不是找到了一块陆地。它们是学会了把整片天空带在身上。」"
	theme_quote.add_theme_font_size_override("font_size", 16)
	theme_quote.add_theme_color_override("font_color", COL_TEXT)
	vb.add_child(theme_quote)

	# 8-Crew Tab Strip
	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.name = "CrewTabBar"
	tab_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_hb.add_theme_constant_override("separation", 8)
	vb.add_child(tab_hb)

	_crew_tabs.clear()
	var short_names: Array[String] = ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚"]
	for idx: int in range(short_names.size()):
		var tb: Button = Button.new()
		tb.name = "CrewTab_%d" % idx
		tb.text = short_names[idx]
		tb.custom_minimum_size = Vector2(106.0, 34.0)
		var cap_idx: int = idx
		tb.pressed.connect(func() -> void: select_crew(cap_idx, true))
		tab_hb.add_child(tb)
		_crew_tabs.append(tb)

	# Main Showcase Card (either 8-Crew Epilogue OR Credits view)
	var card_panel: PanelContainer = PanelContainer.new()
	card_panel.custom_minimum_size = Vector2(0.0, 272.0)
	card_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.016, 0.044, 0.050, 0.96), Color("#5B8E80"), 1, 10, 18, 14)
	)
	vb.add_child(card_panel)

	var card_stack: VBoxContainer = VBoxContainer.new()
	card_stack.add_theme_constant_override("separation", 6)
	card_panel.add_child(card_stack)

	_epilogue_card_box = HBoxContainer.new()
	_epilogue_card_box.name = "EpilogueCardBox"
	_epilogue_card_box.add_theme_constant_override("separation", 20)
	_epilogue_card_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_stack.add_child(_epilogue_card_box)

	var port_frame: PanelContainer = PanelContainer.new()
	port_frame.custom_minimum_size = Vector2(204.0, 236.0)
	port_frame.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.024, 0.068, 0.074, 0.96), COL_GOLD, 1, 8, 6, 6)
	)
	_epilogue_card_box.add_child(port_frame)

	_portrait_rect = TextureRect.new()
	_portrait_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	port_frame.add_child(_portrait_rect)

	var info_vb: VBoxContainer = VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 8)
	_epilogue_card_box.add_child(info_vb)

	var name_row: HBoxContainer = HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 12)
	info_vb.add_child(name_row)

	_crew_name_lbl = Label.new()
	_crew_name_lbl.name = "CrewNameLabel"
	_crew_name_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_crew_name_lbl.add_theme_font_size_override("font_size", 22)
	_crew_name_lbl.add_theme_color_override("font_color", COL_GOLD)
	name_row.add_child(_crew_name_lbl)

	_crew_meta_lbl = Label.new()
	_crew_meta_lbl.add_theme_font_size_override("font_size", 14)
	_crew_meta_lbl.add_theme_color_override("font_color", COL_TEAL)
	_crew_meta_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_row.add_child(_crew_meta_lbl)

	var sp_nr: Control = Control.new()
	sp_nr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(sp_nr)

	var voice_btn: Button = Button.new()
	voice_btn.name = "ReplayVoiceButton"
	voice_btn.text = "播放尾声语音"
	voice_btn.custom_minimum_size = Vector2(126.0, 32.0)
	voice_btn.pressed.connect(_play_selected_voice)
	name_row.add_child(voice_btn)

	_crew_story_lbl = Label.new()
	_crew_story_lbl.name = "CrewStoryLabel"
	_crew_story_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_crew_story_lbl.add_theme_font_size_override("font_size", 15)
	_crew_story_lbl.add_theme_color_override("font_color", COL_TEXT)
	info_vb.add_child(_crew_story_lbl)

	var quote_box: PanelContainer = PanelContainer.new()
	quote_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.022, 0.062, 0.068, 0.94), Color("#7F6A46"), 1, 6, 12, 8)
	)
	info_vb.add_child(quote_box)

	_crew_quote_lbl = Label.new()
	_crew_quote_lbl.name = "CrewQuoteLabel"
	_crew_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_crew_quote_lbl.add_theme_font_size_override("font_size", 15)
	_crew_quote_lbl.add_theme_color_override("font_color", Color("#FAF0D6"))
	quote_box.add_child(_crew_quote_lbl)

	var nav_hb: HBoxContainer = HBoxContainer.new()
	nav_hb.alignment = BoxContainer.ALIGNMENT_END
	nav_hb.add_theme_constant_override("separation", 10)
	info_vb.add_child(nav_hb)

	var prev_btn: Button = Button.new()
	prev_btn.name = "PrevCrewButton"
	prev_btn.text = "上一位船员"
	prev_btn.custom_minimum_size = Vector2(116.0, 32.0)
	prev_btn.pressed.connect(func() -> void: select_crew((_selected_idx + _epilogues.size() - 1) % maxi(1, _epilogues.size()), true))
	nav_hb.add_child(prev_btn)

	var next_btn: Button = Button.new()
	next_btn.name = "NextCrewButton"
	next_btn.text = "下一位船员"
	next_btn.custom_minimum_size = Vector2(116.0, 32.0)
	next_btn.pressed.connect(func() -> void: select_crew((_selected_idx + 1) % maxi(1, _epilogues.size()), true))
	nav_hb.add_child(next_btn)

	# Credits View (toggled inside same card)
	_credits_scroll = VBoxContainer.new()
	_credits_scroll.name = "CreditsView"
	_credits_scroll.visible = false
	_credits_scroll.add_theme_constant_override("separation", 8)
	card_stack.add_child(_credits_scroll)

	var cred_title: Label = Label.new()
	cred_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cred_title.text = "《逆熵：候鸟》· 全十五章完结致谢"
	cred_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	cred_title.add_theme_font_size_override("font_size", 20)
	cred_title.add_theme_color_override("font_color", COL_GOLD)
	_credits_scroll.add_child(cred_title)

	_credits_lbl = Label.new()
	_credits_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_credits_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_credits_lbl.add_theme_font_size_override("font_size", 14)
	_credits_lbl.add_theme_color_override("font_color", COL_TEXT)
	_credits_scroll.add_child(_credits_lbl)

	# Fann Continuity + Keeper Gardener + Optional Golden NameBook Banner
	var cont_panel: PanelContainer = PanelContainer.new()
	cont_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.020, 0.054, 0.060, 0.95), Color("#6E5A36"), 1, 8, 16, 10)
	)
	vb.add_child(cont_panel)

	var cont_vb: VBoxContainer = VBoxContainer.new()
	cont_vb.add_theme_constant_override("separation", 4)
	cont_panel.add_child(cont_vb)

	_fann_lbl = Label.new()
	_fann_lbl.name = "FannContinuityLabel"
	_fann_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fann_lbl.add_theme_font_size_override("font_size", 13)
	_fann_lbl.add_theme_color_override("font_color", COL_TEXT)
	cont_vb.add_child(_fann_lbl)

	_namebook_lbl = Label.new()
	_namebook_lbl.name = "NameBookFooterLabel"
	_namebook_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_namebook_lbl.add_theme_font_size_override("font_size", 13)
	_namebook_lbl.add_theme_color_override("font_color", COL_GOLD)
	cont_vb.add_child(_namebook_lbl)

	_stats_lbl = Label.new()
	_stats_lbl.name = "FinaleStatsLabel"
	_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_lbl.add_theme_font_size_override("font_size", 13)
	_stats_lbl.add_theme_color_override("font_color", COL_MUTED)
	vb.add_child(_stats_lbl)

	# Bottom Actions
	var btn_hb: HBoxContainer = HBoxContainer.new()
	btn_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hb.add_theme_constant_override("separation", 14)
	vb.add_child(btn_hb)

	var rewatch_btn: Button = Button.new()
	rewatch_btn.name = "RewatchEpiloguesButton"
	rewatch_btn.text = "重温 8 人尾声"
	rewatch_btn.custom_minimum_size = Vector2(180.0, 42.0)
	PrologueTheme.style_primary_button(rewatch_btn)
	rewatch_btn.pressed.connect(func() -> void:
		_set_credits_visible(false)
		select_crew(0, true)
	)
	btn_hb.add_child(rewatch_btn)

	_credits_btn = Button.new()
	_credits_btn.name = "ToggleCreditsButton"
	_credits_btn.text = "制作与致谢"
	_credits_btn.custom_minimum_size = Vector2(160.0, 42.0)
	_credits_btn.pressed.connect(func() -> void: _set_credits_visible(not _showing_credits))
	btn_hb.add_child(_credits_btn)

	var star_btn: Button = Button.new()
	star_btn.name = "InspectStarMap14Button"
	star_btn.text = "巡览全 14 星图"
	star_btn.custom_minimum_size = Vector2(180.0, 42.0)
	PrologueTheme.style_primary_button(star_btn)
	star_btn.pressed.connect(func() -> void: open_starmap_pressed.emit())
	btn_hb.add_child(star_btn)

	_title_btn = Button.new()
	_title_btn.name = "ReturnTitleButton"
	_title_btn.text = "返回标题 / 二周目"
	_title_btn.custom_minimum_size = Vector2(190.0, 42.0)
	_title_btn.pressed.connect(func() -> void:
		if _voice_player != null:
			_voice_player.stop()
		return_to_title_pressed.emit()
	)
	btn_hb.add_child(_title_btn)

	GameSettings.ensure_audio_buses()
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "EpilogueVoicePlayer"
	_voice_player.bus = GameSettings.BUS_VOICE
	_voice_player.volume_db = -5.0
	add_child(_voice_player)


func _build_epilogues_for_state(p_state: PrologueStateManager) -> Array[Dictionary]:
	var hero_n: String = p_state.get_hero_display_name() if p_state != null else "417"
	var guide_n: String = p_state.get_companion_display_name() if p_state != null else "418"
	var arr: Array[Dictionary] = [
		{
			"id": "417",
			"name": hero_n,
			"meta": "23 岁 · 逆熵核心第七号载体 · 锚门者",
			"portrait_id": "417",
			"story": "以右臂逆熵核心稳住迁徙巨门整整十二小时，直到最后一名夜城居民踏过门槛才收回手掌；回头望了一眼太阳后，晚一步跨入归巢。",
			"quote": "「门撑住了。爸爸，我把他们全带来了——以后再也没有编号，只有活在阳光下的名字。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_417_0.mp3",
		},
		{
			"id": "418",
			"name": guide_n,
			"meta": "23 岁 · 导航解码员 · 《名字簿》记录者",
			"portrait_id": "418",
			"story": "站在迁徙门旁把《名字簿》从第一页念到最后一页，第一个念出「顾长明」，把本子最后一页留给将在新天空下出生的孩子。",
			"quote": "「顾长明、老陈的女儿、还有没来得及领号的人——名字都带过来了，本子最后一页留给新生的孩子。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_418_0.mp3",
		},
		{
			"id": "chen",
			"name": "老陈 · 陈守义",
			"meta": "66 岁 · 船体总工程师 · 第三车间防松焊",
			"portrait_id": "chen",
			"story": "亲手用第三车间防松焊焊牢归巢第一座净水塔与海岸码头，终于把十年前没送出去的女儿名字牌挂在了有风与阳光的廊柱上。",
			"quote": "「这回不用再拿废铁凑合了。三道并排，最后一道往回勾，这排码头和净水塔能用一百年。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_chen_0.mp3",
		},
		{
			"id": "toma",
			"name": "托马",
			"meta": "41 岁 · 机械师 · 新海岸木屋建造者",
			"portrait_id": "toma",
			"story": "卸下旧治安队配枪与臂章，在白色古树林外缘替大家搭起第一排木屋梁架——不再替别人守锁，只替所有人留门。",
			"quote": "「以后这儿不需要封锁线了。谁想推门出去看海，就尽管推。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_toma_0.mp3",
		},
		{
			"id": "ines",
			"name": "伊内斯",
			"meta": "56 岁 · 后勤主厨 · 日常宜居度见证者",
			"portrait_id": "ines",
			"story": "在归巢海岸真正温热的黑土里埋下从 K-7 带了一路的青菜种子，架起一口烧着柴火与海风的热汤大锅，兑现十二颗星的底线。",
			"quote": "「泥是温的，水是甜的，葱芽冒头了——这回，总算能热热乎乎开饭了。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_ines_0.mp3",
		},
		{
			"id": "miao",
			"name": "苗岚",
			"meta": "46 岁 · 阳光诊所医生 · 神经义体专家",
			"portrait_id": "miao",
			"story": "合上记满核心读数的厚病历本，在归巢建起第一座不做排异筛选、只给人治病的阳光诊所，确认 417 义体在静区彻底平稳。",
			"quote": "「排异曲线归零了。从今天起，你不用再当谁的载体，只要当个普通人。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_miao_0.mp3",
		},
		{
			"id": "seven",
			"name": "7",
			"meta": "25 岁 · 公共碑林档案员 · 旧网破译者",
			"portrait_id": "seven",
			"story": "把装满历代探索队与被划掉编号的记忆卡接入守巢者塔公共碑林，将所有曾被抹零的名字刻在阳光照得到的石面上。",
			"quote": "「这回谁也删不掉了。所有名字都刻在太阳照得到的石头上——叫我 7 就行，这是我自己挑的名字。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_seven_0.mp3",
		},
		{
			"id": "linyan",
			"name": "林砚（E-04）",
			"meta": "生理 32 岁 · 行星地质勘测员 · K-7 第八人",
			"portrait_id": "linyan",
			"story": "从比邻星 b 地下十八米低温舱走出、陪 K-7 走完十颗星的勘测员，在白树林边缘插下全作最后一把无警报标尺，写下《归巢地质志》。",
			"quote": "「大气氧氮比合格，辐射本底接近地球海平面，宜居度——这一次，是百分之百。」",
			"voice": "res://assets/prologue/voice/lines/d_h14_epilogue_linyan_0.mp3",
		},
	]
	return arr


func open_finale(p_state: PrologueStateManager) -> void:
	_state = p_state
	_epilogues = _build_epilogues_for_state(p_state)
	if p_state != null and _crew_tabs.size() >= 2:
		_crew_tabs[0].text = p_state.get_hero_display_name()
		_crew_tabs[1].text = p_state.get_companion_display_name()
	_selected_idx = 0
	_showing_credits = false
	var fann_fate: String = str(p_state.get_flag("ch13_fann_fate", "witness_sun")) if p_state != null else "witness_sun"
	if fann_fate == "let_fall":
		_fann_fate_text = "凡恩延续：迁徙门边的无字纪念石旁，留着一把空椅子和一件旧深灰大衣。守巢者成为新海岸的园丁，三环迁徙门常亮不设名单门槛。"
	else:
		_fann_fate_text = "凡恩延续：失去换体系统的老人凡恩远远站在迁徙门外侧的日光里，望着人群走进归巢，一言不发。守巢者成为新海岸的园丁，三环迁徙门常亮不设名单门槛。"

	_all_names_complete = (p_state != null and p_state.is_all_names_complete())
	var f: Font = UiTheme.get_ui_font()
	_fann_lbl.text = UiTheme.wrap_cjk_kinsoku(_fann_fate_text, f, 13, 950.0) if f != null else _fann_fate_text
	if _all_names_complete:
		_namebook_lbl.text = "《名字簿》全收集金字尾声：没有一个编号被留在黑暗里。"
		_namebook_lbl.visible = true
	else:
		_namebook_lbl.text = "《名字簿》尾声：顾长明与夜城所有人的名字，都已带进归巢的晴空之下。"
		_namebook_lbl.visible = true

	var credits_raw: String = "航程跨越：新历 398 年冬（夜城·断光）→ 新历 404 年夏（第 13 颗·归巢）\n" \
		+ "全 14 颗星域节点：地球 · 火星 · 金星 · 比邻星 b · Tau Ceti e · 蒂加登星 b · TRAPPIST-1e · LHS 1140 b · TOI-700 d · K2-18b · Kepler-186f · Kepler-442b · Kepler-452b · 归巢\n" \
		+ "K-7 全体八人船员：417 · 418 · 老陈 · 托马 · 伊内斯 · 苗岚 · 7 · 林砚（E-04）\n" \
		+ "铭记：顾长明（312）与所有在黑夜里替后来者留过灯的人\n" \
		+ "开源许可声明：Godot Engine (MIT) · FreeType (FTL) · Noto Sans SC (SIL OFL-1.1) — 详见 THIRD_PARTY_LICENSES.md\n\n" \
		+ "「名单不是命。名字才是。」 —— 感谢游玩《逆熵：候鸟》"
	if p_state != null:
		credits_raw = p_state.format_display_text(credits_raw, "", true)
	_credits_lbl.text = UiTheme.wrap_cjk_kinsoku(credits_raw, f, 14, 920.0) if f != null else credits_raw

	if p_state != null:
		var mins: int = int(floor(p_state.playtime_seconds / 60.0))
		var secs: int = int(floor(p_state.playtime_seconds)) % 60
		var prog: Dictionary = p_state.get_clue_progress()
		_stats_lbl.text = "终局档案 — 主角：%s · 同伴：%s | 航程用时：%02d:%02d | 线索：%d/%d | 牌组：%d 张 | 14 星全解锁" % [
			p_state.get_hero_display_name(),
			p_state.get_companion_display_name(),
			mins,
			secs,
			int(prog.get("total_found", 0)),
			int(prog.get("total", 12)),
			p_state.deck_entries.size(),
		]
	_set_credits_visible(false)
	select_crew(0, false)
	visible = true
	if _title_btn != null and _title_btn.is_inside_tree():
		_title_btn.grab_focus()


func select_crew(index: int, play_voice: bool = false) -> void:
	if _epilogues.is_empty():
		return
	_selected_idx = clampi(index, 0, _epilogues.size() - 1)
	_set_credits_visible(false)
	var item: Dictionary = _epilogues[_selected_idx]
	var f: Font = UiTheme.get_ui_font()
	_crew_name_lbl.text = str(item.get("name", ""))
	_crew_meta_lbl.text = str(item.get("meta", ""))
	var st_raw: String = PrologueStateManager.format_from_tree(self, str(item.get("story", "")), "", true)
	var qt_raw: String = PrologueStateManager.format_from_tree(self, str(item.get("quote", "")), "", true)
	_crew_story_lbl.text = UiTheme.wrap_cjk_kinsoku(st_raw, f, 15, 700.0) if f != null else st_raw
	_crew_quote_lbl.text = UiTheme.wrap_cjk_kinsoku(qt_raw, f, 15, 680.0) if f != null else qt_raw
	var pid: String = str(item.get("portrait_id", ""))
	_portrait_rect.texture = PrologueTheme.load_portrait(pid)
	for i: int in range(_crew_tabs.size()):
		var b: Button = _crew_tabs[i]
		b.modulate = Color(1.12, 1.06, 0.90, 1.0) if i == _selected_idx else Color(0.76, 0.86, 0.84, 0.86)
	epilogue_crew_changed.emit(str(item.get("id", "")), _selected_idx)
	if play_voice:
		_play_selected_voice()


func _play_selected_voice() -> void:
	if _voice_player == null or _epilogues.is_empty():
		return
	_voice_player.stop()
	if DisplayServer.get_name() == "headless":
		return
	var vpath: String = str(_epilogues[_selected_idx].get("voice", ""))
	if vpath != "" and ResourceLoader.exists(vpath):
		var st: AudioStream = load(vpath) as AudioStream
		if st != null:
			_voice_player.stream = st
			_voice_player.play()


func _set_credits_visible(show_credits: bool) -> void:
	_showing_credits = show_credits
	if _epilogue_card_box != null:
		_epilogue_card_box.visible = not show_credits
	if _credits_scroll != null:
		_credits_scroll.visible = show_credits
	if _credits_btn != null:
		_credits_btn.text = "返回船员尾声" if show_credits else "制作与致谢"


func get_crew_epilogues() -> Array[Dictionary]:
	return _epilogues.duplicate(true)


func get_selected_crew_index() -> int:
	return _selected_idx


func get_fann_continuity_text() -> String:
	return _fann_fate_text


func is_all_names_complete() -> bool:
	return _all_names_complete


func is_credits_visible() -> bool:
	return _showing_credits


func get_credits_text() -> String:
	return _credits_lbl.text if _credits_lbl != null else ""
