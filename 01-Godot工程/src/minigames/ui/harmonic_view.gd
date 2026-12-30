class_name HarmonicCoreView
extends Control

## 迷你游戏 3 视图：《炉心谐振调律 · Core Harmonic Calibration》（v2.1 宇宙×硬核科技×赛博朋克手绘漫画风）
## 深空逆熵反应炉室（径向宇宙星云核心、0°..360° 旋转星盘刻度盘、色差辉光谐振脉冲环、
## 赛博朋克 CRT 示波器网格与实时频率遥测读数、程序化科幻五声和弦合成）。

signal game_completed(summary: Dictionary)
signal back_requested

var core: HarmonicCore = HarmonicCore.new()
var sfx: MinigameSfx = null

var _difficulty: String = MinigameRewards.DIFF_STANDARD
var _canvas: _HarmonicCanvas = null
var _score_lbl: Label = null
var _combo_lbl: Label = null
var _fidelity_lbl: Label = null
var _stability_lbl: Label = null
var _time_lbl: Label = null
var _phase_slider: HSlider = null
var _result_overlay: PanelContainer = null
var _result_title: Label = null
var _result_body: Label = null

var _hit_rings: Array[Dictionary] = []
var _last_judge_text: String = ""
var _last_judge_color: Color = MinigameCyberTheme.COL_NEON_CYAN
var _last_judge_timer: float = 0.0
var _has_player_input: bool = false
var _emitted_completion: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MinigameCyberTheme.build_cyber_theme()
	_build_ui()


func start_session(p_difficulty: String, p_sfx: MinigameSfx) -> void:
	sfx = p_sfx
	_difficulty = p_difficulty
	_start_round()


func _start_round() -> void:
	_hit_rings.clear()
	_last_judge_text = ""
	_last_judge_timer = 0.0
	_has_player_input = false
	_emitted_completion = false
	if _result_overlay != null:
		_result_overlay.visible = false
	core.start_round(_difficulty, int(Time.get_ticks_msec() & 0x7FFFFFFF) + 53)
	if _phase_slider != null:
		_phase_slider.set_value_no_signal(core.phase_value)
	_refresh_hud()
	if _canvas != null:
		_canvas.queue_redraw()


func _build_ui() -> void:
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 22)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 14)
	add_child(m)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	m.add_child(vb)

	# Asymmetric 45° Cut-Corner Cyberpunk Header
	var hdr_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	hdr_panel.setup_cyber(
		MinigameCyberTheme.COL_NEON_CYAN,
		MinigameCyberTheme.COL_COSMIC_MAGENTA,
		Color(0.028, 0.048, 0.094, 0.94),
		16.0,
		5.0,
		20.0,
		5.0,
		20,
		9,
		true,
		true
	)
	vb.add_child(hdr_panel)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_panel.add_child(hdr)

	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 2)
	hdr.add_child(tvb)

	var tag_lbl: Label = Label.new()
	tag_lbl.text = "// ARC.03 // REVERSE.ENTROPY.HARMONIC.CORE"
	MinigameCyberTheme.style_mono_label(tag_lbl, 10, MinigameCyberTheme.COL_COSMIC_MAGENTA, MinigameCyberTheme.COL_COSMIC_MAGENTA)
	tvb.add_child(tag_lbl)

	var title: Label = Label.new()
	title.text = "炉心谐振调律 · CORE HARMONIC CALIBRATION"
	MinigameCyberTheme.style_header_label(title, 20, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_NEON_CYAN)
	tvb.add_child(title)

	var sub: Label = Label.new()
	sub.text = "脉冲环收缩至金色锁区时按 [Space / 左键 / J·K·L] 精准调律（±45ms PERFECT），用 [A/D 或滑块] 跟踪相位锁定高倍率"
	MinigameCyberTheme.style_body_label(sub, 12, MinigameCyberTheme.COL_TEXT_SUB, MinigameCyberTheme.COL_OUTLINE_INK)
	tvb.add_child(sub)

	var retry_btn: Button = Button.new()
	retry_btn.text = "重新调律"
	retry_btn.custom_minimum_size = Vector2(98.0, 36.0)
	MinigameCyberTheme.style_cyber_button(retry_btn, MinigameCyberTheme.COL_MOLTEN_GOLD, false, false)
	retry_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		_start_round()
	)
	hdr.add_child(retry_btn)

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

	# 45° Cut-Corner HUD Telemetry Pods
	var hud_hb: HBoxContainer = HBoxContainer.new()
	hud_hb.add_theme_constant_override("separation", 10)
	vb.add_child(hud_hb)

	_score_lbl = _make_pill(hud_hb, "积分：0", MinigameCyberTheme.COL_MOLTEN_GOLD)
	_combo_lbl = _make_pill(hud_hb, "连击：0 · 超频 0/4", MinigameCyberTheme.COL_COSMIC_MAGENTA)
	_fidelity_lbl = _make_pill(hud_hb, "相位保真：×1.50", MinigameCyberTheme.COL_NEON_CYAN)
	_stability_lbl = _make_pill(hud_hb, "炉心稳定：100%", MinigameCyberTheme.COL_EMERALD)
	_time_lbl = _make_pill(hud_hb, "剩余：36.0s", Color("#E2E8F0"))

	# Reverse-Entropy Reactor Chamber + CRT Oscilloscope Stage
	var stage_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	stage_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_panel.setup_cyber(
		MinigameCyberTheme.COL_COSMIC_MAGENTA,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.014, 0.020, 0.044, 0.98),
		16.0,
		6.0,
		20.0,
		6.0,
		5,
		5,
		false,
		false
	)
	vb.add_child(stage_panel)

	var host: Control = Control.new()
	host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.clip_contents = true
	stage_panel.add_child(host)

	_canvas = _HarmonicCanvas.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.owner_view = self
	host.add_child(_canvas)

	# End Overlay (Asymmetric Cut-Corner Cyberpunk Holo-Report)
	var rc: CenterContainer = CenterContainer.new()
	rc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(rc)

	var res_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	res_panel.visible = false
	res_panel.custom_minimum_size = Vector2(560.0, 276.0)
	res_panel.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.024, 0.042, 0.088, 0.97),
		20.0,
		6.0,
		24.0,
		6.0,
		28,
		22,
		true,
		true
	)
	_result_overlay = res_panel
	rc.add_child(_result_overlay)

	var rvb: VBoxContainer = VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 12)
	_result_overlay.add_child(rvb)

	var rtag: Label = Label.new()
	rtag.text = "// HARMONIC.CALIBRATION.COMPLETE"
	rtag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MinigameCyberTheme.style_mono_label(rtag, 11, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	rvb.add_child(rtag)

	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MinigameCyberTheme.style_header_label(_result_title, 28, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD)
	rvb.add_child(_result_title)

	_result_body = Label.new()
	_result_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	MinigameCyberTheme.style_body_label(_result_body, 15, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_OUTLINE_INK)
	rvb.add_child(_result_body)

	var rbtns: HBoxContainer = HBoxContainer.new()
	rbtns.alignment = BoxContainer.ALIGNMENT_CENTER
	rbtns.add_theme_constant_override("separation", 14)
	rvb.add_child(rbtns)

	var again_btn: MinigameCyberTheme.CyberEngageButton = MinigameCyberTheme.CyberEngageButton.new()
	again_btn.custom_minimum_size = Vector2(166.0, 42.0)
	again_btn.setup_engage("再次调律", MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_MOLTEN_GOLD)
	again_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_launch")
		_start_round()
	)
	rbtns.add_child(again_btn)

	var exit_btn: Button = Button.new()
	exit_btn.text = "返回终端"
	exit_btn.custom_minimum_size = Vector2(148.0, 42.0)
	MinigameCyberTheme.style_cyber_button(exit_btn, MinigameCyberTheme.COL_COSMIC_MAGENTA, false, false)
	exit_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	rbtns.add_child(exit_btn)

	# Bottom Phase Tuner Console + Pulse Engage Button
	var foot_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	foot_panel.setup_cyber(
		MinigameCyberTheme.COL_NEON_CYAN,
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		Color(0.024, 0.048, 0.084, 0.95),
		14.0,
		4.0,
		18.0,
		4.0,
		18,
		10,
		true,
		false
	)
	vb.add_child(foot_panel)

	var fhb: HBoxContainer = HBoxContainer.new()
	fhb.add_theme_constant_override("separation", 16)
	fhb.alignment = BoxContainer.ALIGNMENT_CENTER
	foot_panel.add_child(fhb)

	var ph_lbl: Label = Label.new()
	ph_lbl.text = "// 频率相位对齐 [A / D]："
	MinigameCyberTheme.style_header_label(ph_lbl, 14, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	fhb.add_child(ph_lbl)

	_phase_slider = HSlider.new()
	_phase_slider.min_value = 0.0
	_phase_slider.max_value = 1.0
	_phase_slider.step = 0.005
	_phase_slider.value = 0.5
	_phase_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_phase_slider.value_changed.connect(func(v: float) -> void:
		core.set_phase_value(v)
	)
	fhb.add_child(_phase_slider)

	var hit_btn: MinigameCyberTheme.CyberEngageButton = MinigameCyberTheme.CyberEngageButton.new()
	hit_btn.custom_minimum_size = Vector2(236.0, 44.0)
	hit_btn.setup_engage("击发谐振脉冲 [Space]", MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_MOLTEN_GOLD)
	hit_btn.pressed.connect(func() -> void:
		_trigger_lane(-1)
	)
	fhb.add_child(hit_btn)


func _make_pill(parent: HBoxContainer, txt: String, col: Color) -> Label:
	var pc: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.setup_cyber(
		col,
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		Color(0.024, 0.044, 0.082, 0.92),
		10.0,
		3.0,
		12.0,
		3.0,
		10,
		6,
		false,
		false
	)
	parent.add_child(pc)
	var l: Label = Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MinigameCyberTheme.style_header_label(l, 14, col.lerp(Color.WHITE, 0.14), col)
	pc.add_child(l)
	return l


func _unhandled_input(event: InputEvent) -> void:
	if not visible or core.finished:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_SPACE:
				_trigger_lane(-1)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_J:
				_trigger_lane(0)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_K:
				_trigger_lane(1)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_L and core.lane_count >= 3:
				_trigger_lane(2)
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _canvas != null and _canvas.get_global_rect().has_point(mb.global_position):
			_trigger_lane(-1)


func _trigger_lane(lane: int) -> void:
	_has_player_input = true
	core.trigger_pulse(lane)
	_process_events()
	_refresh_hud()


func _process(delta: float) -> void:
	if not visible:
		return
	if _last_judge_timer > 0.0:
		_last_judge_timer = maxf(0.0, _last_judge_timer - delta)
	var kept_r: Array[Dictionary] = []
	for hr: Dictionary in _hit_rings:
		var nl: float = float(hr["life"]) - delta
		if nl > 0.0:
			hr["life"] = nl
			kept_r.append(hr)
	_hit_rings = kept_r

	if core.running and not core.finished:
		var p_in: float = 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			p_in -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			p_in += 1.0
		core.step(delta, p_in)
		if _phase_slider != null and absf(p_in) > 0.01:
			_phase_slider.set_value_no_signal(core.phase_value)
		_process_events()
		_refresh_hud()

	if _canvas != null and DisplayServer.get_name() != "headless":
		_canvas.wave_t += delta
		_canvas.queue_redraw()


func _process_events() -> void:
	var evs: Array[Dictionary] = core.consume_events()
	for ev: Dictionary in evs:
		var t: String = str(ev.get("type", ""))
		match t:
			"hit":
				var j: String = str(ev.get("judgement", "GOOD"))
				var nidx: int = int(ev.get("note_idx", 0))
				var oc: int = int(ev.get("overcharge", 0))
				if sfx != null:
					sfx.play_harmonic_note(nidx, oc, j == "PERFECT")
				var col: Color = MinigameCyberTheme.COL_MOLTEN_GOLD if j == "PERFECT" else (MinigameCyberTheme.COL_NEON_CYAN if j == "GREAT" else MinigameCyberTheme.COL_EMERALD)
				_last_judge_text = "%s +%d" % [j, int(ev.get("points", 0))]
				_last_judge_color = col
				_last_judge_timer = 0.72
				_hit_rings.append({ "lane": int(ev.get("lane", 0)), "color": col, "life": 0.45 })
			"miss":
				if _has_player_input:
					if sfx != null:
						sfx.play("harmonic_miss")
					_last_judge_text = "MISS"
					_last_judge_color = MinigameCyberTheme.COL_CRIMSON
					_last_judge_timer = 0.65
			"round_end":
				_show_result()


func _refresh_hud() -> void:
	if _score_lbl == null:
		return
	_score_lbl.text = "积分：%d" % core.score
	_combo_lbl.text = "连击：%d · 超频 %d/4" % [core.combo, core.overcharge_stacks]
	_fidelity_lbl.text = "相位保真：×%.2f" % core.phase_fidelity
	_stability_lbl.text = "炉心稳定：%d%%" % int(roundf(core.stability))
	_time_lbl.text = "剩余：%.1fs" % maxf(0.0, core.duration - core.elapsed)


func _show_result() -> void:
	if _emitted_completion:
		return
	_emitted_completion = true
	if sfx != null:
		sfx.play("victory")
	var summary: Dictionary = core.get_summary()
	_result_title.text = "谐振调律完成 · 评级 %s" % str(summary["rank"])
	var body_raw: String = "总积分：%d　｜　准确度：%.1f%%　｜　最高连击：%d\nPERFECT：%d　｜　GREAT：%d　｜　GOOD：%d　｜　MISS：%d" % [
		int(summary["score"]),
		float(summary["accuracy"]),
		int(summary["max_combo"]),
		int(summary["perfect"]),
		int(summary["great"]),
		int(summary["good"]),
		int(summary["miss"]),
	]
	_result_body.text = UiTheme.wrap_cjk_kinsoku(body_raw, UiTheme.get_ui_font_bold(), 15, 490.0)
	_result_overlay.visible = true
	game_completed.emit(summary)


class _HarmonicCanvas extends Control:
	var owner_view: HarmonicCoreView = null
	var wave_t: float = 0.0
	var _motes: Array[Dictionary] = []

	const LANE_COLORS: Array[Color] = [
		Color("#00E5FF"), # Inner Electric Cyan
		Color("#FFB830"), # Mid Molten Gold
		Color("#C75CFF"), # Outer Cosmic Magenta
	]

	func _init() -> void:
		var r: RandomNumberGenerator = RandomNumberGenerator.new()
		r.seed = 90312
		for _i: int in range(64):
			_motes.append({
				"x": r.randf(),
				"y": r.randf(),
				"sz": r.randf_range(0.8, 2.2),
				"ph": r.randf_range(0.0, TAU),
				"tint": r.randi_range(0, 2),
			})

	func _draw() -> void:
		if owner_view == null or size.x < 40.0 or size.y < 40.0:
			return
		var core: HarmonicCore = owner_view.core
		var w: float = size.x
		var h: float = size.y
		var f_hdr: Font = MinigameCyberTheme.get_header_font()
		var f_mono: Font = MinigameCyberTheme.get_mono_font()

		# 1. Deep-Space Reverse-Entropy Reactor Chamber Gradient Backdrop
		var bands: int = 12
		for bi: int in range(bands):
			var u0: float = float(bi) / float(bands)
			var u1: float = float(bi + 1) / float(bands)
			var mid: float = (u0 + u1) * 0.5
			var bcol: Color = Color(
				lerpf(0.022, 0.052, sin(mid * PI)),
				lerpf(0.024, 0.056, mid * 0.8),
				lerpf(0.068, 0.128, sin(mid * PI * 0.9)),
				1.0
			)
			draw_rect(Rect2(0.0, h * u0, w, h * (u1 - u0) + 1.0), bcol, true)

		# Subtle holographic chamber grid + diagonal reactor bulkhead structural struts
		var grid_step: float = 42.0
		var gx: float = 0.0
		while gx < w:
			draw_line(Vector2(gx, 0.0), Vector2(gx, h), Color(0.0, 0.88, 1.0, 0.040), 1.0)
			gx += grid_step
		var gy: float = 0.0
		while gy < h:
			draw_line(Vector2(0.0, gy), Vector2(w, gy), Color(0.0, 0.88, 1.0, 0.040), 1.0)
			gy += grid_step

		# Corner bulkhead armor trusses
		for strut: PackedVector2Array in [
			PackedVector2Array([Vector2(0.0, 0.0), Vector2(110.0, 0.0), Vector2(0.0, 86.0)]),
			PackedVector2Array([Vector2(w, 0.0), Vector2(w - 110.0, 0.0), Vector2(w, 86.0)]),
			PackedVector2Array([Vector2(0.0, h), Vector2(110.0, h), Vector2(0.0, h - 86.0)]),
			PackedVector2Array([Vector2(w, h), Vector2(w - 110.0, h), Vector2(w, h - 86.0)]),
		]:
			MinigameCyberTheme.safe_poly(self, strut, Color(0.02, 0.036, 0.068, 0.72))
			MinigameCyberTheme.draw_closed_poly(self, strut, Color(0.0, 0.86, 1.0, 0.24), 1.4)

		# Ambient cosmic dust motes
		for m: Dictionary in _motes:
			var mx: float = float(m["x"]) * w
			var my: float = float(m["y"]) * h
			var al: float = 0.25 + 0.45 * (0.5 + 0.5 * sin(wave_t * 1.9 + float(m["ph"])))
			var ti: int = int(m["tint"])
			var mc: Color = MinigameCyberTheme.COL_NEON_CYAN if ti == 0 else (MinigameCyberTheme.COL_COSMIC_MAGENTA if ti == 1 else MinigameCyberTheme.COL_GOLD_BRIGHT)
			draw_circle(Vector2(mx, my), float(m["sz"]), Color(mc.r, mc.g, mc.b, al * 0.65))

		# Telemetry Chamber Watermark
		draw_string(f_mono, Vector2(20.0, 24.0), "// CHAMBER.03 // REVERSE-ENTROPY REACTOR CORE", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 10, Color(0.0, 0.90, 1.0, 0.55))

		# 2. Glowing Radial Cosmic Nebula Core behind Astrolabe
		var astro_c: Vector2 = Vector2(w * 0.32, h * 0.51)
		var max_r: float = minf(w * 0.27, h * 0.42)
		var oc_boost: float = float(core.overcharge_stacks) * 0.025
		draw_circle(astro_c, max_r * 1.42, Color(0.45, 0.16, 0.82, 0.11 + oc_boost))
		draw_circle(astro_c, max_r * 1.12, Color(0.78, 0.36, 1.0, 0.10 + oc_boost))
		draw_circle(astro_c, max_r * 0.82, Color(0.0, 0.86, 1.0, 0.12 + oc_boost * 0.8))
		draw_circle(astro_c, max_r * 0.48, Color(1.0, 0.72, 0.19, 0.14 + oc_boost))

		# 4 Magnetic Containment Clamp Pylons framing the Reactor Astrolabe
		for pi: int in range(4):
			var pa: float = float(pi) * PI * 0.5 + PI * 0.25
			var dir: Vector2 = Vector2(cos(pa), sin(pa))
			var perp: Vector2 = Vector2(-dir.y, dir.x)
			var p_in: Vector2 = astro_c + dir * (max_r * 1.05)
			var p_out: Vector2 = astro_c + dir * (max_r * 1.26)
			var pylon: PackedVector2Array = PackedVector2Array([
				p_in + perp * 6.0,
				p_out + perp * 12.0,
				p_out - perp * 12.0,
				p_in - perp * 6.0,
			])
			MinigameCyberTheme.safe_poly(self, pylon, Color(0.06, 0.11, 0.19, 0.94))
			MinigameCyberTheme.draw_closed_poly(self, pylon, MinigameCyberTheme.COL_INK, 2.4)
			draw_line(p_in, p_out, MinigameCyberTheme.COL_MOLTEN_GOLD, 2.0, true)

		# 3. Rotating Astrolabe Degree Dial (0°..360°)
		draw_arc(astro_c, max_r * 1.12, 0.0, TAU, 72, Color(0.0, 0.90, 1.0, 0.34), 1.8, true)
		draw_arc(astro_c, max_r * 1.04, -wave_t * 0.20, -wave_t * 0.20 + PI * 1.45, 56, Color(0.78, 0.36, 1.0, 0.42), 2.0, true)
		for ti: int in range(72):
			var deg: int = ti * 5
			var ang: float = deg_to_rad(float(deg)) + wave_t * 0.12
			var cardinal: bool = (deg % 90 == 0)
			var major: bool = (deg % 30 == 0)
			var r0: float = max_r * (1.00 if cardinal else (1.04 if major else 1.07))
			var r1: float = max_r * (1.16 if cardinal else 1.12)
			var tcol: Color = MinigameCyberTheme.COL_GOLD_BRIGHT if cardinal else (Color(0.0, 0.90, 1.0, 0.65) if major else Color(0.55, 0.78, 0.95, 0.28))
			draw_line(astro_c + Vector2(cos(ang) * r0, sin(ang) * r0), astro_c + Vector2(cos(ang) * r1, sin(ang) * r1), tcol, 2.2 if cardinal else (1.5 if major else 1.0), true)
			if cardinal:
				var lbl_p: Vector2 = astro_c + Vector2(cos(ang), sin(ang)) * (max_r * 1.24)
				MinigameCyberTheme.draw_inked_string(self, f_mono, lbl_p + Vector2(-18.0, 4.0), "%03d°" % deg, HORIZONTAL_ALIGNMENT_CENTER, 36.0, 10, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD, 2)

		# 4. Target Lock Rings with Chromatic Bloom (1 per lane)
		var lane_radii: Array[float] = []
		for l: int in range(core.lane_count):
			var frac: float = 0.40 + float(l) * (0.48 / float(maxi(1, core.lane_count - 1))) if core.lane_count > 1 else 0.62
			var rr: float = max_r * frac
			lane_radii.append(rr)
			var lcol: Color = LANE_COLORS[l % LANE_COLORS.size()]
			# Chromatic bloom passes (cyan/magenta split + core glow)
			draw_arc(astro_c + Vector2(-1.8, 0.0), rr, 0.0, TAU, 64, Color(0.0, 0.90, 1.0, 0.20), 9.0, true)
			draw_arc(astro_c + Vector2(1.8, 0.0), rr, 0.0, TAU, 64, Color(0.78, 0.36, 1.0, 0.20), 9.0, true)
			draw_arc(astro_c, rr, 0.0, TAU, 64, Color(lcol.r, lcol.g, lcol.b, 0.36), 6.0, true)
			draw_arc(astro_c, rr, 0.0, TAU, 64, lcol.lerp(Color.WHITE, 0.25), 2.4, true)
			# Orbiting lock node pips
			var pip_a: float = wave_t * (0.9 + float(l) * 0.4) * (1.0 if l % 2 == 0 else -1.0)
			for p_i: int in range(2):
				var pa2: float = pip_a + float(p_i) * PI
				draw_circle(astro_c + Vector2(cos(pa2), sin(pa2)) * rr, 4.2, lcol.lerp(Color.WHITE, 0.45))

		# 5. Active Contracting Harmonic Pulse Rings with Chromatic Bloom
		var active_notes: Array[Dictionary] = core.get_active_notes()
		for nd: Dictionary in active_notes:
			var l: int = clampi(int(nd["lane"]), 0, lane_radii.size() - 1)
			var target_r: float = lane_radii[l]
			var prog: float = float(nd["progress"])
			var cur_r: float = maxf(10.0, lerpf(target_r + max_r * 0.42, target_r, prog))
			var lcol: Color = LANE_COLORS[l % LANE_COLORS.size()]
			var near_lock: bool = absf(float(nd["time_to_hit"])) <= HarmonicCore.GREAT_WINDOW
			var ring_col: Color = Color("#FFF7D6") if near_lock else lcol
			draw_arc(astro_c + Vector2(-2.2, 0.0), cur_r, 0.0, TAU, 56, Color(0.0, 0.90, 1.0, 0.28), 9.0, true)
			draw_arc(astro_c + Vector2(2.2, 0.0), cur_r, 0.0, TAU, 56, Color(0.78, 0.36, 1.0, 0.28), 9.0, true)
			draw_arc(astro_c, cur_r, 0.0, TAU, 56, Color(ring_col.r, ring_col.g, ring_col.b, 0.42), 6.5, true)
			draw_arc(astro_c, cur_r, 0.0, TAU, 56, ring_col, 3.0, true)

		# 6. Hit Burst Shockwave Rings
		for hr: Dictionary in owner_view._hit_rings:
			var l2: int = clampi(int(hr["lane"]), 0, lane_radii.size() - 1)
			var rr2: float = lane_radii[l2]
			var al: float = clampf(float(hr["life"]) / 0.45, 0.0, 1.0)
			var hc: Color = hr["color"] as Color
			draw_arc(astro_c, rr2 * (1.0 + (1.0 - al) * 0.18), 0.0, TAU, 52, Color(hc.r, hc.g, hc.b, al * 0.50), 9.0 * al + 2.0, true)
			draw_arc(astro_c, rr2 * (1.0 + (1.0 - al) * 0.18), 0.0, TAU, 52, Color(1.0, 0.98, 0.92, al), 2.8 * al + 1.0, true)

		# 7. Faceted Center Reactor Core Jewel + Ready / Judgement Readout
		var core_r: float = max_r * 0.22
		var core_oct: PackedVector2Array = MinigameCyberTheme.make_regular_poly(astro_c, core_r, 8, PI / 8.0)
		var core_in: PackedVector2Array = MinigameCyberTheme.make_regular_poly(astro_c, core_r * 0.80, 8, PI / 8.0)
		MinigameCyberTheme.safe_poly(self, core_oct, Color(0.03, 0.08, 0.15, 0.96))
		MinigameCyberTheme.safe_poly(self, core_in, Color(0.05, 0.14, 0.24, 0.90))
		MinigameCyberTheme.draw_closed_poly(self, core_oct, MinigameCyberTheme.COL_INK, 3.2)
		MinigameCyberTheme.draw_closed_poly(self, core_in, MinigameCyberTheme.COL_MOLTEN_GOLD, 2.0)

		if owner_view._has_player_input and owner_view._last_judge_timer > 0.0:
			var jc: Color = owner_view._last_judge_color
			var ja: float = clampf(owner_view._last_judge_timer * 2.0, 0.0, 1.0)
			MinigameCyberTheme.draw_inked_string(self, f_hdr, astro_c + Vector2(-95.0, 6.0), owner_view._last_judge_text, HORIZONTAL_ALIGNMENT_CENTER, 190.0, 18, Color(jc.r, jc.g, jc.b, ja), Color(jc.r, jc.g, jc.b, ja), 4)
		else:
			# Preserve initial cyan-gold ready state (`待调律 // READY`)
			MinigameCyberTheme.draw_inked_string(self, f_hdr, astro_c + Vector2(-70.0, 0.0), "待调律", HORIZONTAL_ALIGNMENT_CENTER, 140.0, 16, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN, 3)
			MinigameCyberTheme.draw_inked_string(self, f_mono, astro_c + Vector2(-70.0, 16.0), "// READY", HORIZONTAL_ALIGNMENT_CENTER, 140.0, 11, MinigameCyberTheme.COL_GOLD_BRIGHT, MinigameCyberTheme.COL_MOLTEN_GOLD, 3)

		# 8. Right-Side Cyberpunk CRT Oscilloscope Grid + Live Frequency Telemetry
		var scope: Rect2 = Rect2(w * 0.59, h * 0.09, w * 0.37, h * 0.82)
		MinigameCyberTheme.draw_cyber_panel_surface(
			self,
			scope,
			MinigameCyberTheme.COL_NEON_CYAN,
			MinigameCyberTheme.COL_MOLTEN_GOLD,
			Color(0.016, 0.032, 0.058, 0.95),
			16.0,
			5.0,
			20.0,
			5.0,
			true,
			true,
			true
		)

		var crt_r: Rect2 = Rect2(scope.position.x + 14.0, scope.position.y + 44.0, scope.size.x - 28.0, scope.size.y - 118.0)
		if crt_r.size.x > 30.0 and crt_r.size.y > 40.0:
			draw_rect(crt_r, Color(0.010, 0.025, 0.044, 0.96), true)
			# CRT Phosphor Grid (8×6 divisions + center cross reticle ticks)
			for gx_i: int in range(1, 8):
				var lx: float = crt_r.position.x + float(gx_i) * crt_r.size.x / 8.0
				draw_line(Vector2(lx, crt_r.position.y), Vector2(lx, crt_r.end.y), Color(0.0, 0.90, 1.0, 0.14 if gx_i == 4 else 0.07), 1.2 if gx_i == 4 else 1.0)
			for gy_i: int in range(1, 6):
				var ly: float = crt_r.position.y + float(gy_i) * crt_r.size.y / 6.0
				draw_line(Vector2(crt_r.position.x, ly), Vector2(crt_r.end.x, ly), Color(0.0, 0.90, 1.0, 0.16 if gy_i == 3 else 0.07), 1.2 if gy_i == 3 else 1.0)
			# Horizontal scanlines inside CRT glass
			var scy: float = crt_r.position.y + 3.0
			while scy < crt_r.end.y:
				draw_line(Vector2(crt_r.position.x, scy), Vector2(crt_r.end.x, scy), Color(0.0, 0.95, 1.0, 0.032), 1.0)
				scy += 4.0

			# Dual-Oscillator Phosphor Bloom Waveforms
			var sc_cy: float = crt_r.get_center().y
			var amp: float = crt_r.size.y * 0.34
			var steps: int = 64
			var pts_target: PackedVector2Array = PackedVector2Array()
			var pts_player: PackedVector2Array = PackedVector2Array()
			var freq_t: float = 2.2 + core.target_phase * 2.8
			var freq_p: float = 2.2 + core.phase_value * 2.8
			for i: int in range(steps + 1):
				var u: float = float(i) / float(steps)
				var px: float = lerpf(crt_r.position.x + 8.0, crt_r.end.x - 8.0, u)
				var env_w: float = sin(u * PI)
				var yt: float = sc_cy + sin(u * TAU * freq_t - wave_t * 3.8) * amp * (0.35 + 0.65 * env_w)
				var yp: float = sc_cy + sin(u * TAU * freq_p - wave_t * 3.8) * amp * (0.35 + 0.65 * env_w)
				pts_target.append(Vector2(px, yt))
				pts_player.append(Vector2(px, yp))

			var locked: bool = absf(core.phase_value - core.target_phase) <= 0.10
			var p_wave_col: Color = MinigameCyberTheme.COL_EMERALD if locked else MinigameCyberTheme.COL_NEON_CYAN
			# Target wave (molten gold phosphor bloom)
			draw_polyline(pts_target, Color(1.0, 0.72, 0.19, 0.28), 8.0, true)
			draw_polyline(pts_target, Color(1.0, 0.84, 0.42, 0.85), 2.8, true)
			# Player wave (emerald / electric cyan phosphor bloom)
			draw_polyline(pts_player, Color(p_wave_col.r, p_wave_col.g, p_wave_col.b, 0.30), 8.5, true)
			draw_polyline(pts_player, p_wave_col.lerp(Color.WHITE, 0.22), 2.6, true)

			# Mini harmonic spectral bars along bottom inside CRT
			var bar_cnt: int = 16
			var bw_step: float = (crt_r.size.x - 16.0) / float(bar_cnt)
			for bi2: int in range(bar_cnt):
				var bx: float = crt_r.position.x + 8.0 + float(bi2) * bw_step
				var energy: float = 0.25 + 0.75 * absf(sin(wave_t * 4.5 + float(bi2) * 0.65 + core.phase_value * 5.0))
				var bh: float = energy * (16.0 + float(core.overcharge_stacks) * 4.5)
				var bar_c: Color = p_wave_col if bi2 % 2 == 0 else MinigameCyberTheme.COL_COSMIC_MAGENTA
				draw_rect(Rect2(bx, crt_r.end.y - 3.0 - bh, maxf(3.0, bw_step - 4.0), bh), Color(bar_c.r, bar_c.g, bar_c.b, 0.55), true)

			draw_rect(crt_r, Color(0.0, 0.88, 1.0, 0.55), false, 1.6)
			MinigameCyberTheme.draw_corner_brackets(self, crt_r.grow(-4.0), 10.0, MinigameCyberTheme.COL_GOLD_BRIGHT, 1.6)

		# Live Frequency Telemetry Header Readouts
		var tgt_hz: int = int(roundf(293.6 + core.target_phase * 490.0))
		var cur_hz: int = int(roundf(293.6 + core.phase_value * 490.0))
		var sync_pct: int = clampi(int(roundf((1.0 - absf(core.phase_value - core.target_phase) / 0.42) * 100.0)), 0, 100)
		var locked_now: bool = absf(core.phase_value - core.target_phase) <= 0.10
		MinigameCyberTheme.draw_inked_string(self, f_hdr, Vector2(scope.position.x + 16.0, scope.position.y + 24.0), "相位干涉示波器", HORIZONTAL_ALIGNMENT_LEFT, scope.size.x * 0.52, 14, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_NEON_CYAN, 3)
		MinigameCyberTheme.draw_inked_string(self, f_mono, Vector2(scope.position.x + 14.0, scope.position.y + 38.0), "TGT:%dHz  CUR:%dHz  SYNC:%d%%" % [tgt_hz, cur_hz, sync_pct], HORIZONTAL_ALIGNMENT_LEFT, scope.size.x - 28.0, 10, MinigameCyberTheme.COL_EMERALD if locked_now else MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN, 2)

		# Phase Lock Track Bar inside Oscilloscope Footer
		var bar_y: float = scope.end.y - 46.0
		var bx0: float = scope.position.x + 22.0
		var bw: float = scope.size.x - 44.0
		draw_rect(Rect2(bx0, bar_y - 3.0, bw, 6.0), Color(0.08, 0.16, 0.24, 0.90), true)
		var tx: float = bx0 + bw * core.target_phase
		var px_m: float = bx0 + bw * core.phase_value
		var lock_box: Rect2 = Rect2(tx - 18.0, bar_y - 11.0, 36.0, 22.0)
		var lock_poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(lock_box, 5.0, 5.0, 5.0, 5.0)
		MinigameCyberTheme.safe_poly(self, lock_poly, Color(1.0, 0.72, 0.19, 0.30))
		MinigameCyberTheme.draw_closed_poly(self, lock_poly, MinigameCyberTheme.COL_MOLTEN_GOLD, 1.8)
		var cursor_dia: PackedVector2Array = MinigameCyberTheme.make_regular_poly(Vector2(px_m, bar_y), 9.0, 4, 0.0)
		MinigameCyberTheme.safe_poly(self, cursor_dia, MinigameCyberTheme.COL_EMERALD if locked_now else MinigameCyberTheme.COL_NEON_CYAN)
		MinigameCyberTheme.draw_closed_poly(self, cursor_dia, MinigameCyberTheme.COL_INK, 2.0)
		var lock_status: String = "PHASE LOCKED · 保真锁定 ×%.2f" % core.phase_fidelity if locked_now else "TUNING · 相位保真 ×%.2f" % core.phase_fidelity
		MinigameCyberTheme.draw_inked_string(self, f_hdr, Vector2(scope.position.x + 14.0, scope.end.y - 13.0), lock_status, HORIZONTAL_ALIGNMENT_CENTER, scope.size.x - 28.0, 13, MinigameCyberTheme.COL_EMERALD if locked_now else MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_EMERALD if locked_now else MinigameCyberTheme.COL_NEON_CYAN, 3)
