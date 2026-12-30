class_name StarDriftView
extends Control

## 迷你游戏 1 视图：《星轨跃迁勘探 · Star-Drift Pulse Scanner》（v2.1 宇宙×硬核科技×赛博朋克手绘漫画风）
## 60fps 全矢量程序化渲染：多层视差星云带与星尘、全息 HUD 雷达网格与晶簇目标锁定框、
## 多面体高光逆熵晶簇、墨线锯齿金属小行星与发光裂隙、多部件赛博穿梭艇与等离子尾焰、电弧牵引光束。

signal game_completed(summary: Dictionary)
signal back_requested

var core: StarDriftCore = StarDriftCore.new()
var sfx: MinigameSfx = null

var _sector_id: String = "pink_nebula"
var _difficulty: String = MinigameRewards.DIFF_STANDARD
var _canvas: _StarDriftCanvas = null
var _score_lbl: Label = null
var _timer_lbl: Label = null
var _combo_lbl: Label = null
var _hull_lbl: Label = null
var _dash_lbl: Label = null
var _tractor_lbl: Label = null
var _sector_btns: Dictionary = {}
var _result_overlay: PanelContainer = null
var _result_title: Label = null
var _result_body: Label = null
var _mouse_steer_active: bool = false
var _pending_dash: bool = false
var _pending_tractor: bool = false
var _popups: Array[Dictionary] = []
var _blasts: Array[Dictionary] = []
var _shake_time: float = 0.0
var _emitted_completion: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MinigameCyberTheme.build_cyber_theme()
	_build_ui()


func start_session(p_sector_id: String, p_difficulty: String, p_sfx: MinigameSfx) -> void:
	sfx = p_sfx
	_sector_id = p_sector_id if StarDriftCore.SECTOR_THEMES.has(p_sector_id) else "pink_nebula"
	_difficulty = p_difficulty
	_start_round()


func _start_round() -> void:
	_popups.clear()
	_blasts.clear()
	_shake_time = 0.0
	_emitted_completion = false
	_pending_dash = false
	_pending_tractor = false
	if _result_overlay != null:
		_result_overlay.visible = false
	core.start_round(_sector_id, _difficulty, int(Time.get_ticks_msec() & 0x7FFFFFFF) + 17)
	_refresh_sector_buttons()
	_refresh_hud()
	if _canvas != null:
		_canvas.queue_redraw()


func _build_ui() -> void:
	var root_margin: MarginContainer = MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 22)
	root_margin.add_theme_constant_override("margin_right", 22)
	root_margin.add_theme_constant_override("margin_top", 14)
	root_margin.add_theme_constant_override("margin_bottom", 14)
	add_child(root_margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	root_margin.add_child(vb)

	# Top Asymmetric 45° Cut-Corner Cyberpunk Header Bar
	var hdr_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	hdr_panel.setup_cyber(
		MinigameCyberTheme.COL_COSMIC_MAGENTA,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.032, 0.052, 0.095, 0.94),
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

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var tag_lbl: Label = Label.new()
	tag_lbl.text = "// ARC.01 // ORBITAL.DRIFT.SCANNER"
	MinigameCyberTheme.style_mono_label(tag_lbl, 10, MinigameCyberTheme.COL_NEON_CYAN, MinigameCyberTheme.COL_NEON_CYAN)
	title_vb.add_child(tag_lbl)

	var title: Label = Label.new()
	title.text = "星轨跃迁勘探 · STAR-DRIFT PULSE SCANNER"
	MinigameCyberTheme.style_header_label(title, 20, MinigameCyberTheme.COL_TEXT_MAIN, MinigameCyberTheme.COL_COSMIC_MAGENTA)
	title_vb.add_child(title)

	var ctrl_hint: Label = Label.new()
	ctrl_hint.text = "WASD/鼠标牵引航向 · [Space/Shift/右键] 相位冲刺(无敌穿障) · [E/左键] 磁力牵引脉冲"
	MinigameCyberTheme.style_body_label(ctrl_hint, 12, MinigameCyberTheme.COL_TEXT_SUB, MinigameCyberTheme.COL_OUTLINE_INK)
	title_vb.add_child(ctrl_hint)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	# Sector Selector Chamfered Tabs
	for sid: String in ["mars_belt", "venus_storm", "pink_nebula"]:
		var td: Dictionary = StarDriftCore.SECTOR_THEMES[sid] as Dictionary
		var b: Button = Button.new()
		b.text = str(td["name"]).left(4)
		b.custom_minimum_size = Vector2(92.0, 36.0)
		var sid_cap: String = sid
		b.pressed.connect(func() -> void:
			_sector_id = sid_cap
			if sfx != null:
				sfx.play("ui_click")
			_start_round()
		)
		hdr.add_child(b)
		_sector_btns[sid] = b

	var retry_btn: Button = Button.new()
	retry_btn.text = "重开"
	retry_btn.custom_minimum_size = Vector2(78.0, 36.0)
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

	# 45° Cut-Corner Cyberpunk Telemetry HUD Pods
	var hud_hb: HBoxContainer = HBoxContainer.new()
	hud_hb.add_theme_constant_override("separation", 10)
	vb.add_child(hud_hb)

	_score_lbl = _make_hud_pill(hud_hb, "积分：0", MinigameCyberTheme.COL_MOLTEN_GOLD)
	_timer_lbl = _make_hud_pill(hud_hb, "剩余：45.0s", MinigameCyberTheme.COL_NEON_CYAN)
	_combo_lbl = _make_hud_pill(hud_hb, "连击：×1.00", MinigameCyberTheme.COL_COSMIC_MAGENTA)
	_hull_lbl = _make_hud_pill(hud_hb, "护盾：●●●●", MinigameCyberTheme.COL_EMERALD)
	_dash_lbl = _make_hud_pill(hud_hb, "相位冲刺：就绪", Color("#7DD3FC"))
	_tractor_lbl = _make_hud_pill(hud_hb, "牵引脉冲：就绪", MinigameCyberTheme.COL_GOLD_BRIGHT)

	# Cosmic Sector Arena Frame
	var arena_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	arena_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_panel.setup_cyber(
		MinigameCyberTheme.COL_NEON_CYAN,
		MinigameCyberTheme.COL_COSMIC_MAGENTA,
		Color(0.014, 0.020, 0.042, 0.98),
		16.0,
		6.0,
		20.0,
		6.0,
		5,
		5,
		false,
		false
	)
	vb.add_child(arena_panel)

	var arena_host: Control = Control.new()
	arena_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_host.clip_contents = true
	arena_panel.add_child(arena_host)

	_canvas = _StarDriftCanvas.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.owner_view = self
	arena_host.add_child(_canvas)

	# End-of-Round Evaluation Overlay (Asymmetric Cut-Corner Cyber Holo-Card)
	var res_center: CenterContainer = CenterContainer.new()
	res_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	res_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_host.add_child(res_center)

	var res_panel: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	res_panel.visible = false
	res_panel.custom_minimum_size = Vector2(560.0, 290.0)
	res_panel.setup_cyber(
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		MinigameCyberTheme.COL_NEON_CYAN,
		Color(0.026, 0.048, 0.088, 0.97),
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
	res_center.add_child(_result_overlay)

	var rvb: VBoxContainer = VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 12)
	_result_overlay.add_child(rvb)

	var rtag: Label = Label.new()
	rtag.text = "// MISSION.TELEMETRY.REPORT"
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
	rbtns.add_theme_constant_override("separation", 16)
	rvb.add_child(rbtns)

	var again_btn: MinigameCyberTheme.CyberEngageButton = MinigameCyberTheme.CyberEngageButton.new()
	again_btn.custom_minimum_size = Vector2(170.0, 44.0)
	again_btn.setup_engage("再次出航", MinigameCyberTheme.COL_COSMIC_MAGENTA, MinigameCyberTheme.COL_MOLTEN_GOLD)
	again_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_launch")
		_start_round()
	)
	rbtns.add_child(again_btn)

	var done_btn: Button = Button.new()
	done_btn.text = "返回娱乐终端"
	done_btn.custom_minimum_size = Vector2(156.0, 44.0)
	MinigameCyberTheme.style_cyber_button(done_btn, MinigameCyberTheme.COL_NEON_CYAN, false, false)
	done_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	rbtns.add_child(done_btn)


func _make_hud_pill(parent: HBoxContainer, initial_text: String, col: Color) -> Label:
	var pc: MinigameCyberTheme.CyberCutPanel = MinigameCyberTheme.CyberCutPanel.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.setup_cyber(
		col,
		MinigameCyberTheme.COL_MOLTEN_GOLD,
		Color(0.028, 0.052, 0.088, 0.92),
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
	var lbl: Label = Label.new()
	lbl.text = initial_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MinigameCyberTheme.style_header_label(lbl, 14, col.lerp(Color.WHITE, 0.15), col)
	pc.add_child(lbl)
	return lbl


func _refresh_sector_buttons() -> void:
	for sid_var: Variant in _sector_btns.keys():
		var sid: String = str(sid_var)
		var btn: Button = _sector_btns[sid_var] as Button
		var td: Dictionary = StarDriftCore.SECTOR_THEMES[sid] as Dictionary
		var col: Color = td["primary_color"] as Color
		MinigameCyberTheme.style_cyber_button(btn, col, sid == _sector_id, false)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_SPACE or ke.keycode == KEY_SHIFT:
				_pending_dash = true
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_E or ke.keycode == KEY_F:
				_pending_tractor = true
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and _canvas != null and _canvas.get_global_rect().has_point(mb.global_position):
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_mouse_steer_active = true
				_pending_tractor = true
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_pending_dash = true
		elif not mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_mouse_steer_active = false


func _process(delta: float) -> void:
	if not visible:
		return
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
	_update_vfx(delta)
	if core.running and not core.finished:
		var mv: Vector2 = _read_move_input()
		core.step(delta, mv, _pending_dash, _pending_tractor)
		_pending_dash = false
		_pending_tractor = false
		_process_core_events()
		_refresh_hud()
	if _canvas != null and DisplayServer.get_name() != "headless":
		_canvas.star_time += delta
		_canvas.queue_redraw()


func _read_move_input() -> Vector2:
	var mv: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		mv.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		mv.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		mv.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		mv.x += 1.0
	if mv.length_squared() > 0.01:
		return mv.normalized()
	if _mouse_steer_active and _canvas != null and _canvas.size.x > 10.0 and _canvas.size.y > 10.0:
		var mlocal: Vector2 = _canvas.get_local_mouse_position()
		var logical_m: Vector2 = Vector2(
			mlocal.x / _canvas.size.x * StarDriftCore.ARENA_W,
			mlocal.y / _canvas.size.y * StarDriftCore.ARENA_H
		)
		var diff: Vector2 = logical_m - core.ship_pos
		if diff.length() > 14.0:
			return diff.normalized()
	return Vector2.ZERO


func _process_core_events() -> void:
	var evs: Array[Dictionary] = core.consume_events()
	for ev: Dictionary in evs:
		var t: String = str(ev.get("type", ""))
		match t:
			"dash":
				if sfx != null:
					sfx.play("dash")
			"tractor":
				if sfx != null:
					sfx.play("tractor")
			"collect":
				var kind: String = str(ev.get("kind", "crystal"))
				var pts: int = int(ev.get("points", 100))
				if sfx != null:
					sfx.play("entropy" if kind == "entropy_shard" else "crystal", -7.0, 1.0 + minf(0.28, float(core.combo) * 0.02))
				_popups.append({
					"pos": ev["pos"],
					"text": "+%d" % pts,
					"color": MinigameCyberTheme.COL_COSMIC_MAGENTA if kind == "entropy_shard" else MinigameCyberTheme.COL_NEON_CYAN,
					"life": 0.85,
				})
			"near_miss":
				if sfx != null:
					sfx.play("near_miss")
				_popups.append({
					"pos": ev["pos"],
					"text": "擦身跃迁 +%d" % int(ev.get("points", 120)),
					"color": MinigameCyberTheme.COL_GOLD_BRIGHT,
					"life": 1.0,
				})
			"mine_blast":
				_blasts.append({ "pos": ev["pos"], "radius": float(ev.get("radius", 78.0)), "life": 0.42 })
				if sfx != null:
					sfx.play("hit", -9.0, 1.2)
			"hit":
				_shake_time = 0.35
				if sfx != null:
					sfx.play("hit")
				_popups.append({
					"pos": core.ship_pos,
					"text": str(ev.get("reason", "护盾受损")),
					"color": MinigameCyberTheme.COL_CRIMSON,
					"life": 1.1,
				})
			"round_end":
				_show_result()


func _update_vfx(delta: float) -> void:
	var kp: Array[Dictionary] = []
	for p: Dictionary in _popups:
		var nl: float = float(p["life"]) - delta
		if nl > 0.0:
			p["life"] = nl
			var pos: Vector2 = p["pos"] as Vector2
			p["pos"] = pos + Vector2(0.0, -36.0 * delta)
			kp.append(p)
	_popups = kp

	var kb: Array[Dictionary] = []
	for b: Dictionary in _blasts:
		var nl2: float = float(b["life"]) - delta
		if nl2 > 0.0:
			b["life"] = nl2
			kb.append(b)
	_blasts = kb


func _refresh_hud() -> void:
	if _score_lbl == null:
		return
	_score_lbl.text = "积分：%d" % core.score
	_timer_lbl.text = "剩余：%.1fs" % core.time_left
	_combo_lbl.text = "连击：%d（×%.2f）" % [core.combo, core.multiplier]
	var dots: String = ""
	for i: int in range(core.max_hull):
		dots += "●" if i < core.hull else "○"
	_hull_lbl.text = "护盾：%s" % dots
	_dash_lbl.text = "相位冲刺：就绪" if core.dash_cd <= 0.01 else ("冲刺冷却：%.1fs" % core.dash_cd)
	_tractor_lbl.text = "牵引脉冲：就绪" if core.tractor_cd <= 0.01 else ("牵引冷却：%.1fs" % core.tractor_cd)


func _show_result() -> void:
	if _emitted_completion:
		return
	_emitted_completion = true
	if sfx != null:
		sfx.play("victory")
	var summary: Dictionary = core.get_summary()
	var rank: String = str(summary["rank"])
	_result_title.text = "勘探结算 · 评级 %s" % rank
	var body_raw: String = "总积分：%d　｜　最高连击：%d　｜　晶簇：%d　｜　逆熵碎片：%d　｜　擦身跃迁：%d" % [
		int(summary["score"]),
		int(summary["max_combo"]),
		int(summary["crystals"]),
		int(summary["entropy_shards"]),
		int(summary["near_misses"]),
	]
	_result_body.text = UiTheme.wrap_cjk_kinsoku(body_raw, UiTheme.get_ui_font_bold(), 15, 490.0)
	_result_overlay.visible = true
	game_completed.emit(summary)


class _StarDriftCanvas extends Control:
	var owner_view: StarDriftView = null
	var star_time: float = 0.0
	var _stars: Array[Dictionary] = []
	var _dust_motes: Array[Dictionary] = []

	func _init() -> void:
		var srng: RandomNumberGenerator = RandomNumberGenerator.new()
		srng.seed = 417418
		for _i: int in range(135):
			_stars.append({
				"x": srng.randf(),
				"y": srng.randf(),
				"size": srng.randf_range(0.8, 2.7),
				"layer": srng.randi_range(1, 3),
				"phase": srng.randf_range(0.0, TAU),
				"hero": srng.randf() < 0.12,
				"tint": srng.randi_range(0, 2),
			})
		for _j: int in range(28):
			_dust_motes.append({
				"x": srng.randf(),
				"y": srng.randf(),
				"r": srng.randf_range(26.0, 74.0),
				"sp": srng.randf_range(0.004, 0.012),
				"alt": srng.randf() < 0.5,
			})

	func _draw() -> void:
		if owner_view == null or size.x < 20.0 or size.y < 20.0:
			return
		var core: StarDriftCore = owner_view.core
		var td: Dictionary = StarDriftCore.SECTOR_THEMES.get(core.sector_id, StarDriftCore.SECTOR_THEMES["pink_nebula"]) as Dictionary
		var bg_tint: Color = td["bg_tint"] as Color
		var p_col: Color = td["primary_color"] as Color
		var a_col: Color = td["accent_color"] as Color
		var w: float = size.x
		var h: float = size.y
		var sx: float = w / StarDriftCore.ARENA_W
		var sy: float = h / StarDriftCore.ARENA_H
		var scale_u: float = minf(sx, sy)
		var shake_off: Vector2 = Vector2.ZERO
		if owner_view._shake_time > 0.0:
			shake_off = Vector2(sin(star_time * 95.0), cos(star_time * 83.0)) * 7.5 * (owner_view._shake_time / 0.35)

		# 1. Lush Multi-Band Cosmic Space Gradient
		var bands: int = 12
		for bi: int in range(bands):
			var u0: float = float(bi) / float(bands)
			var u1: float = float(bi + 1) / float(bands)
			var mid: float = (u0 + u1) * 0.5
			var band_c: Color = bg_tint.lerp(Color(p_col.r * 0.14, p_col.g * 0.09, p_col.b * 0.22, 1.0), sin(mid * PI) * 0.55)
			band_c = band_c.lerp(Color(0.016, 0.028, 0.068, 1.0), u0 * 0.38)
			draw_rect(Rect2(0.0, h * u0, w, h * (u1 - u0) + 1.0), band_c, true)

		# 2. Distant Cosmic Ringed Planet Silhouette (Upper-Right Atmospheric Depth)
		var pl_c: Vector2 = Vector2(w * 0.84, h * 0.22)
		var pl_r: float = minf(w, h) * 0.16
		draw_circle(pl_c, pl_r * 1.45, Color(p_col.r, p_col.g, p_col.b, 0.07))
		draw_circle(pl_c, pl_r, Color(0.04, 0.05, 0.10, 0.72))
		draw_arc(pl_c, pl_r, -2.4, -0.35, 32, Color(a_col.r, a_col.g, a_col.b, 0.34), 3.0, true)
		var ring_pts: PackedVector2Array = PackedVector2Array()
		for ri: int in range(37):
			var ra: float = -0.3 + float(ri) / 36.0 * (PI + 0.6)
			ring_pts.append(pl_c + Vector2(cos(ra) * pl_r * 1.72, sin(ra) * pl_r * 0.38).rotated(-0.28))
		draw_polyline(ring_pts, Color(p_col.r, p_col.g, p_col.b, 0.26), 2.4, true)

		# 3. Glowing Magenta-Cyan Volumetric Cosmic Nebula Dust Clouds
		var neb_centers: Array[Vector2] = [
			Vector2(w * 0.20, h * 0.30),
			Vector2(w * 0.70, h * 0.66),
			Vector2(w * 0.48, h * 0.22),
			Vector2(w * 0.32, h * 0.76),
		]
		for ni: int in range(neb_centers.size()):
			var nc: Vector2 = neb_centers[ni] + Vector2(sin(star_time * 0.26 + float(ni)) * 20.0, cos(star_time * 0.21 + float(ni)) * 14.0)
			var ncol: Color = p_col if ni % 2 == 0 else a_col
			for ring: int in range(4):
				var rad: float = (210.0 - float(ring) * 40.0) * scale_u
				draw_circle(nc, rad, Color(ncol.r, ncol.g, ncol.b, 0.032 + float(ring) * 0.013))
		for dm: Dictionary in _dust_motes:
			var dx: float = fposmod(float(dm["x"]) - star_time * float(dm["sp"]), 1.0) * w
			var dy: float = float(dm["y"]) * h
			var dcol: Color = p_col if bool(dm["alt"]) else a_col
			draw_circle(Vector2(dx, dy), float(dm["r"]) * scale_u, Color(dcol.r, dcol.g, dcol.b, 0.030))

		# 4. Multi-Layer Parallax Starfield + Diffraction Flares
		for st: Dictionary in _stars:
			var layer: int = int(st["layer"])
			var px: float = fposmod(float(st["x"]) - star_time * 0.008 * float(layer), 1.0) * w
			var py: float = float(st["y"]) * h
			var tw: float = 0.55 + 0.45 * sin(star_time * 2.4 + float(st["phase"]))
			var tint_i: int = int(st["tint"])
			var scol: Color = Color(0.84, 0.96, 1.0) if tint_i == 0 else (Color(0.98, 0.84, 1.0) if tint_i == 1 else Color(1.0, 0.95, 0.82))
			var al: float = tw * (0.30 + 0.20 * float(layer))
			var ssz: float = float(st["size"])
			draw_circle(Vector2(px, py), ssz, Color(scol.r, scol.g, scol.b, al))
			if bool(st["hero"]):
				var fl: float = ssz * 3.2
				draw_line(Vector2(px - fl, py), Vector2(px + fl, py), Color(scol.r, scol.g, scol.b, al * 0.55), 1.1, true)
				draw_line(Vector2(px, py - fl), Vector2(px, py + fl), Color(scol.r, scol.g, scol.b, al * 0.55), 1.1, true)

		# 5. Holographic HUD Radar Grid + Sweeping Range Rings + Coordinate Ticks
		var grid_col: Color = Color(a_col.r, a_col.g, a_col.b, 0.075)
		var f_mono: Font = MinigameCyberTheme.get_mono_font()
		for gx: int in range(1, 12):
			var xline: float = float(gx) * w / 12.0
			draw_line(Vector2(xline, 0.0), Vector2(xline, h), grid_col, 1.0)
			if gx % 2 == 0:
				draw_line(Vector2(xline, 0.0), Vector2(xline, 8.0), Color(a_col.r, a_col.g, a_col.b, 0.42), 1.4)
				draw_string(f_mono, Vector2(xline - 10.0, 18.0), "%02d" % gx, HORIZONTAL_ALIGNMENT_CENTER, 20.0, 9, Color(a_col.r, a_col.g, a_col.b, 0.36))
		for gy: int in range(1, 7):
			var yline: float = float(gy) * h / 7.0
			draw_line(Vector2(0.0, yline), Vector2(w, yline), grid_col, 1.0)
			draw_line(Vector2(0.0, yline), Vector2(8.0, yline), Color(a_col.r, a_col.g, a_col.b, 0.38), 1.4)

		var radar_c: Vector2 = Vector2(w * 0.5, h * 0.5)
		draw_arc(radar_c, minf(w, h) * 0.38, 0.0, TAU, 64, Color(a_col.r, a_col.g, a_col.b, 0.09), 1.2, true)
		draw_arc(radar_c, minf(w, h) * 0.22, star_time * 0.22, star_time * 0.22 + PI * 1.2, 42, Color(p_col.r, p_col.g, p_col.b, 0.12), 1.2, true)
		var sweep_ang: float = fposmod(star_time * 0.45, TAU)
		draw_line(radar_c, radar_c + Vector2(cos(sweep_ang), sin(sweep_ang)) * minf(w, h) * 0.38, Color(a_col.r, a_col.g, a_col.b, 0.11), 1.4, true)
		MinigameCyberTheme.draw_corner_brackets(self, Rect2(10.0, 10.0, w - 20.0, h - 20.0), 18.0, Color(a_col.r, a_col.g, a_col.b, 0.45), 1.8)
		draw_string(f_mono, Vector2(22.0, h - 14.0), "// SECTOR: %s  // RADAR.LOCK: ACTIVE" % str(td["name"]), HORIZONTAL_ALIGNMENT_LEFT, 420.0, 10, Color(a_col.r, a_col.g, a_col.b, 0.48))

		# 6. Solar Flares (Hazard Chevrons during Warning + Layered Plasma Beam)
		for fl: Dictionary in core.flares:
			var horiz: bool = bool(fl["horizontal"])
			var coord: float = float(fl["coord"])
			var hw: float = float(fl["half_width"])
			var warn: float = float(fl["warn_timer"])
			if warn > 0.0:
				var pulse: float = 0.20 + 0.18 * sin(star_time * 22.0)
				if horiz:
					var y0: float = (coord - hw) * sy + shake_off.y
					draw_rect(Rect2(0.0, y0, w, hw * 2.0 * sy), Color(1.0, 0.36, 0.24, pulse), true)
					draw_line(Vector2(0.0, y0), Vector2(w, y0), Color(1.0, 0.78, 0.36, 0.75), 1.6)
					draw_line(Vector2(0.0, y0 + hw * 2.0 * sy), Vector2(w, y0 + hw * 2.0 * sy), Color(1.0, 0.78, 0.36, 0.75), 1.6)
					draw_line(Vector2(0.0, coord * sy + shake_off.y), Vector2(w, coord * sy + shake_off.y), Color(1.0, 0.88, 0.50, 0.88), 2.0)
				else:
					var x0: float = (coord - hw) * sx + shake_off.x
					draw_rect(Rect2(x0, 0.0, hw * 2.0 * sx, h), Color(1.0, 0.36, 0.24, pulse), true)
					draw_line(Vector2(x0, 0.0), Vector2(x0, h), Color(1.0, 0.78, 0.36, 0.75), 1.6)
					draw_line(Vector2(x0 + hw * 2.0 * sx, 0.0), Vector2(x0 + hw * 2.0 * sx, h), Color(1.0, 0.78, 0.36, 0.75), 1.6)
					draw_line(Vector2(coord * sx + shake_off.x, 0.0), Vector2(coord * sx + shake_off.x, h), Color(1.0, 0.88, 0.50, 0.88), 2.0)
			else:
				if horiz:
					var y1: float = (coord - hw) * sy + shake_off.y
					draw_rect(Rect2(0.0, y1 - 8.0, w, hw * 2.0 * sy + 16.0), Color(1.0, 0.36, 0.16, 0.26), true)
					draw_rect(Rect2(0.0, y1, w, hw * 2.0 * sy), Color(1.0, 0.58, 0.20, 0.55), true)
					draw_rect(Rect2(0.0, (coord - hw * 0.42) * sy + shake_off.y, w, hw * 0.84 * sy), Color(1.0, 0.96, 0.82, 0.94), true)
				else:
					var x1: float = (coord - hw) * sx + shake_off.x
					draw_rect(Rect2(x1 - 8.0, 0.0, hw * 2.0 * sx + 16.0, h), Color(1.0, 0.36, 0.16, 0.26), true)
					draw_rect(Rect2(x1, 0.0, hw * 2.0 * sx, h), Color(1.0, 0.58, 0.20, 0.55), true)
					draw_rect(Rect2((coord - hw * 0.42) * sx + shake_off.x, 0.0, hw * 0.84 * sx, h), Color(1.0, 0.96, 0.82, 0.94), true)

		# 7. Holographic Hex Tractor Pulse Wave
		var ship_screen: Vector2 = Vector2(core.ship_pos.x * sx, core.ship_pos.y * sy) + shake_off
		if core.tractor_wave_radius > 1.0:
			var rad_s: float = core.tractor_wave_radius * scale_u
			var alpha: float = clampf(core.tractor_timer / StarDriftCore.TRACTOR_DURATION, 0.0, 1.0)
			draw_arc(ship_screen, rad_s, 0.0, TAU, 56, Color(a_col.r, a_col.g, a_col.b, alpha * 0.35), 9.0, true)
			draw_arc(ship_screen, rad_s, 0.0, TAU, 56, Color(a_col.r, a_col.g, a_col.b, alpha * 0.88), 2.6, true)
			var hex_wave: PackedVector2Array = MinigameCyberTheme.make_regular_poly(ship_screen, rad_s * 0.78, 6, star_time * 1.6)
			MinigameCyberTheme.draw_closed_poly(self, hex_wave, Color(p_col.r, p_col.g, p_col.b, alpha * 0.55), 1.8)

		# 8. Faceted Multi-Layer Crystalline Gems + Target-Lock HUD Brackets + Lightning Tethers
		for nd: Dictionary in core.nodes:
			var np: Vector2 = nd["pos"] as Vector2
			var sp_n: Vector2 = Vector2(np.x * sx, np.y * sy) + shake_off
			var is_ent: bool = str(nd["kind"]) == "entropy_shard"
			var col_n: Color = MinigameCyberTheme.COL_MAGENTA_HOT if is_ent else a_col
			var is_tethered: bool = bool(nd.get("tethered", false))
			if is_tethered:
				_draw_lightning_arc(ship_screen, sp_n, col_n, int(nd.get("id", 1)))
			var r_n: float = float(nd["radius"]) * scale_u
			var rot_n: float = float(nd["rot"])
			# Multi-ring radiant aura
			draw_circle(sp_n, r_n * 1.85, Color(col_n.r, col_n.g, col_n.b, 0.14))
			draw_circle(sp_n, r_n * 1.25, Color(col_n.r, col_n.g, col_n.b, 0.22))
			# Outer crystal body (6-pt prismatic hex for entropy, 4-pt faceted diamond for crystal)
			var poly: PackedVector2Array = PackedVector2Array()
			var inner_poly: PackedVector2Array = PackedVector2Array()
			var spec_poly: PackedVector2Array = PackedVector2Array()
			var pts_cnt: int = 6 if is_ent else 4
			for k: int in range(pts_cnt):
				var ang: float = rot_n + float(k) * TAU / float(pts_cnt)
				var rr: float = r_n * (1.24 if k % 2 == 0 else 0.78)
				poly.append(sp_n + Vector2(cos(ang) * rr, sin(ang) * rr))
				inner_poly.append(sp_n + Vector2(cos(ang) * rr * 0.56, sin(ang) * rr * 0.56))
			MinigameCyberTheme.safe_poly(self, poly, col_n.darkened(0.18))
			MinigameCyberTheme.safe_poly(self, inner_poly, col_n.lerp(Color.WHITE, 0.45))
			# Crisp top specular highlight facet
			if poly.size() >= 3:
				spec_poly = PackedVector2Array([sp_n, poly[0], poly[1]])
				MinigameCyberTheme.safe_poly(self, spec_poly, Color(1.0, 0.99, 1.0, 0.52))
			# Heavy hand-inked #05070D outline + glowing rim highlight
			MinigameCyberTheme.draw_closed_poly(self, poly, MinigameCyberTheme.COL_INK, 2.8)
			MinigameCyberTheme.draw_closed_poly(self, inner_poly, Color(1.0, 0.98, 1.0, 0.85), 1.3)
			# Target-lock HUD brackets around entropy shards & tethered/nearby crystals
			var near_ship: bool = np.distance_to(core.ship_pos) < 250.0
			if is_ent or is_tethered or near_ship:
				var brk_r: float = r_n * (1.72 if is_tethered else 1.56)
				var brk_col: Color = MinigameCyberTheme.COL_GOLD_BRIGHT if is_tethered else Color(col_n.r, col_n.g, col_n.b, 0.68)
				MinigameCyberTheme.draw_corner_brackets(self, Rect2(sp_n - Vector2(brk_r, brk_r), Vector2(brk_r * 2.0, brk_r * 2.0)), maxf(5.0, r_n * 0.48), brk_col, 1.6)
				if is_ent:
					draw_arc(sp_n, r_n * 1.45, star_time * 2.2, star_time * 2.2 + PI * 0.8, 18, Color(a_col.r, a_col.g, a_col.b, 0.62), 1.4, true)

		# 9. Inked Jagged Metallic-Rock Asteroids with Sculpted Bevels & Glowing Crater Fissures
		for ast: Dictionary in core.asteroids:
			_draw_asteroid(ast, sx, sy, scale_u, shake_off, p_col, a_col)

		# 10. Armored Ion Mines with Prongs & Hazard Rings
		for mn: Dictionary in core.mines:
			var mp: Vector2 = mn["pos"] as Vector2
			var sp_m: Vector2 = Vector2(mp.x * sx, mp.y * sy) + shake_off
			var det: float = float(mn["detonate_timer"])
			var trig_r: float = float(mn["trigger_radius"]) * scale_u
			var mcol: Color = MinigameCyberTheme.COL_CRIMSON if det >= 0.0 else MinigameCyberTheme.COL_MOLTEN_GOLD
			var mr: float = 11.5 * scale_u
			# Proximity lock arcs
			draw_arc(sp_m, trig_r * (0.48 if det < 0.0 else 0.88), star_time * 1.8, star_time * 1.8 + PI * 1.4, 28, Color(mcol.r, mcol.g, mcol.b, 0.48), 1.6, true)
			# 4 protruding sensor prongs
			for pi: int in range(4):
				var pa: float = float(pi) * PI * 0.5 + star_time * (2.6 if det >= 0.0 else 0.8)
				draw_line(sp_m + Vector2(cos(pa), sin(pa)) * mr * 0.85, sp_m + Vector2(cos(pa), sin(pa)) * mr * 1.65, MinigameCyberTheme.COL_INK, 4.2, true)
				draw_line(sp_m + Vector2(cos(pa), sin(pa)) * mr * 0.85, sp_m + Vector2(cos(pa), sin(pa)) * mr * 1.62, mcol, 1.8, true)
			var mpoly: PackedVector2Array = MinigameCyberTheme.make_regular_poly(sp_m, mr, 8, PI / 8.0)
			MinigameCyberTheme.safe_poly(self, mpoly, Color("#1A1324"))
			MinigameCyberTheme.draw_closed_poly(self, mpoly, MinigameCyberTheme.COL_INK, 3.0)
			MinigameCyberTheme.draw_closed_poly(self, MinigameCyberTheme.make_regular_poly(sp_m, mr * 0.82, 8, PI / 8.0), mcol, 1.8)
			draw_circle(sp_m, 4.5 * scale_u, mcol.lerp(Color.WHITE, 0.35 if det >= 0.0 else 0.1))

		# 11. Mine Blasts
		for bl: Dictionary in owner_view._blasts:
			var bp: Vector2 = bl["pos"] as Vector2
			var sp_b: Vector2 = Vector2(bp.x * sx, bp.y * sy) + shake_off
			var prog: float = 1.0 - (float(bl["life"]) / 0.42)
			var brad: float = float(bl["radius"]) * scale_u * lerpf(0.35, 1.15, prog)
			draw_circle(sp_b, brad, Color(1.0, 0.32, 0.44, (1.0 - prog) * 0.32))
			draw_arc(sp_b, brad, 0.0, TAU, 36, Color(1.0, 0.84, 0.52, (1.0 - prog) * 0.90), 3.4, true)
			draw_arc(sp_b, brad * 0.68, 0.0, TAU, 24, Color(MinigameCyberTheme.COL_NEON_CYAN.r, MinigameCyberTheme.COL_NEON_CYAN.g, MinigameCyberTheme.COL_NEON_CYAN.b, (1.0 - prog) * 0.65), 2.0, true)

		# 12. Shuttle Plasma Exhaust Trail & Phase-Dash Holo Afterimages
		for tr: Dictionary in core.trail:
			var tp: Vector2 = tr["pos"] as Vector2
			var sp_t: Vector2 = Vector2(tp.x * sx, tp.y * sy) + shake_off
			var is_d: bool = bool(tr["dash"])
			var a_t: float = clampf(float(tr["life"]) / (0.28 if is_d else 0.16), 0.0, 1.0)
			if is_d:
				var tang: float = float(tr.get("angle", core.ship_angle))
				var ghost_pts: PackedVector2Array = PackedVector2Array([
					sp_t + Vector2(20.0, 0.0).rotated(tang) * scale_u,
					sp_t + Vector2(-13.0, -14.0).rotated(tang) * scale_u,
					sp_t + Vector2(-8.0, 0.0).rotated(tang) * scale_u,
					sp_t + Vector2(-13.0, 14.0).rotated(tang) * scale_u,
				])
				MinigameCyberTheme.safe_poly(self, ghost_pts, Color(0.0, 0.90, 1.0, a_t * 0.30))
				MinigameCyberTheme.draw_closed_poly(self, ghost_pts, Color(0.78, 0.36, 1.0, a_t * 0.55), 1.4)
			else:
				var tcol: Color = Color(a_col.r, a_col.g, a_col.b, a_t * 0.38)
				draw_circle(sp_t, 6.5 * scale_u * a_t, tcol)
				draw_circle(sp_t, 3.0 * scale_u * a_t, Color(1.0, 0.94, 0.78, a_t * 0.45))

		# 13. Sleek Multi-Part Hand-Inked Cyber-Shuttle Sprite
		var blink_hide: bool = (core.invuln_timer > 0.0 and core.dash_timer <= 0.0 and int(star_time * 18.0) % 2 == 0)
		if not blink_hide:
			_draw_cyber_shuttle(ship_screen, core.ship_angle, scale_u, core.dash_timer > 0.0, p_col, a_col)

		# 14. Outlined Neon Floating Score / Near-Miss Popups
		var fnt: Font = MinigameCyberTheme.get_header_font()
		for pop: Dictionary in owner_view._popups:
			var pp: Vector2 = pop["pos"] as Vector2
			var sp_p: Vector2 = Vector2(pp.x * sx, pp.y * sy)
			var pcol: Color = pop["color"] as Color
			var al: float = clampf(float(pop["life"]) * 1.4, 0.0, 1.0)
			MinigameCyberTheme.draw_inked_string(
				self,
				fnt,
				sp_p - Vector2(65.0, 0.0),
				str(pop["text"]),
				HORIZONTAL_ALIGNMENT_CENTER,
				130.0,
				16,
				Color(pcol.r, pcol.g, pcol.b, al),
				Color(pcol.r, pcol.g, pcol.b, al * 0.65),
				4
			)

	func _draw_asteroid(ast: Dictionary, sx: float, sy: float, scale_u: float, shake_off: Vector2, p_col: Color, a_col: Color) -> void:
		var ap: Vector2 = ast["pos"] as Vector2
		var sp_a: Vector2 = Vector2(ap.x * sx, ap.y * sy) + shake_off
		var rot_a: float = float(ast["rot"])
		var aid: int = int(ast.get("id", 1))
		var raw_v: PackedVector2Array = ast["verts"] as PackedVector2Array
		var xform_v: PackedVector2Array = PackedVector2Array()
		var inner_v: PackedVector2Array = PackedVector2Array()
		for v: Vector2 in raw_v:
			var rv: Vector2 = v.rotated(rot_a)
			xform_v.append(sp_a + Vector2(rv.x * sx, rv.y * sy))
			inner_v.append(sp_a + Vector2(rv.x * 0.62 * sx, rv.y * 0.62 * sy))
		if xform_v.size() < 3:
			return
		# Subtle dark drop glow + slate-metallic body
		var body_col: Color = Color(0.16, 0.19, 0.27, 0.98).lerp(Color(p_col.r * 0.25, p_col.g * 0.18, p_col.b * 0.30, 0.98), 0.22)
		MinigameCyberTheme.safe_poly(self, xform_v, body_col)
		# Sculpted upper-left metallic bevel facet (two guaranteed-convex triangles) & inner recessed face
		var bevel_col: Color = body_col.lightened(0.22)
		MinigameCyberTheme.safe_poly(self, PackedVector2Array([sp_a, xform_v[0], xform_v[1]]), bevel_col)
		if xform_v.size() >= 3:
			MinigameCyberTheme.safe_poly(self, PackedVector2Array([sp_a, xform_v[1], xform_v[2]]), bevel_col.darkened(0.08))
		MinigameCyberTheme.safe_poly(self, inner_v, body_col.darkened(0.24))

		# Glowing crater fissures radiating from interior
		var fiss_col: Color = p_col if aid % 2 == 0 else MinigameCyberTheme.COL_MOLTEN_GOLD
		var r_est: float = float(ast.get("radius", 26.0)) * scale_u
		var f0: Vector2 = sp_a + Vector2(cos(rot_a + 0.5), sin(rot_a + 0.5)) * r_est * 0.55
		var f1: Vector2 = sp_a + Vector2(cos(rot_a + 2.4), sin(rot_a + 2.4)) * r_est * 0.48
		var f2: Vector2 = sp_a + Vector2(cos(rot_a + 4.3), sin(rot_a + 4.3)) * r_est * 0.50
		draw_line(sp_a, f0, Color(fiss_col.r, fiss_col.g, fiss_col.b, 0.38), 4.6, true)
		draw_line(sp_a, f0, fiss_col.lerp(Color.WHITE, 0.35), 1.6, true)
		draw_line(sp_a, f1, Color(fiss_col.r, fiss_col.g, fiss_col.b, 0.35), 4.0, true)
		draw_line(sp_a, f1, fiss_col, 1.4, true)
		draw_line(sp_a, f2, Color(a_col.r, a_col.g, a_col.b, 0.30), 3.4, true)
		# Sculpted crater pocket
		var cr_p: Vector2 = sp_a + Vector2(cos(rot_a + 1.5), sin(rot_a + 1.5)) * r_est * 0.28
		var crater_poly: PackedVector2Array = MinigameCyberTheme.make_regular_poly(cr_p, maxf(3.0, r_est * 0.20), 6, rot_a)
		MinigameCyberTheme.safe_poly(self, crater_poly, Color(0.06, 0.08, 0.13, 0.92))
		MinigameCyberTheme.draw_closed_poly(self, crater_poly, Color(fiss_col.r, fiss_col.g, fiss_col.b, 0.65), 1.2)
		# Heavy hand-inked comic outer contour + faint nebula rim catchlight
		MinigameCyberTheme.draw_closed_poly(self, xform_v, MinigameCyberTheme.COL_INK, 3.4)
		draw_line(xform_v[0], xform_v[1], Color(a_col.r, a_col.g, a_col.b, 0.65), 1.8, true)

	func _draw_cyber_shuttle(pos: Vector2, ang: float, scale_u: float, dashing: bool, p_col: Color, a_col: Color) -> void:
		# Twin Plasma Thruster Plumes (outer neon cone + white-hot core)
		var flame_len: float = (42.0 if dashing else 22.0 + sin(star_time * 42.0) * 5.0) * scale_u
		var flame_col: Color = MinigameCyberTheme.COL_NEON_CYAN if dashing else MinigameCyberTheme.COL_MOLTEN_GOLD
		for side: float in [-1.0, 1.0]:
			var nozzle: Vector2 = pos + Vector2(-11.0, side * 5.8).rotated(ang) * scale_u
			var outer_plume: PackedVector2Array = PackedVector2Array([
				nozzle + Vector2(0.0, -3.8).rotated(ang) * scale_u,
				nozzle + Vector2(-flame_len, side * 1.4 * scale_u).rotated(ang),
				nozzle + Vector2(0.0, 3.8).rotated(ang) * scale_u,
			])
			var core_plume: PackedVector2Array = PackedVector2Array([
				nozzle + Vector2(0.0, -1.8).rotated(ang) * scale_u,
				nozzle + Vector2(-flame_len * 0.62, 0.0).rotated(ang),
				nozzle + Vector2(0.0, 1.8).rotated(ang) * scale_u,
			])
			MinigameCyberTheme.safe_poly(self, outer_plume, Color(flame_col.r, flame_col.g, flame_col.b, 0.85))
			MinigameCyberTheme.safe_poly(self, core_plume, Color("#FFFDF5"))

		# Swept Delta Wings (gunmetal titanium + heavy #05070D ink outline)
		var wings: PackedVector2Array = PackedVector2Array([
			pos + Vector2(18.0, 0.0).rotated(ang) * scale_u,
			pos + Vector2(-10.0, -18.5).rotated(ang) * scale_u,
			pos + Vector2(-16.0, -15.5).rotated(ang) * scale_u,
			pos + Vector2(-11.0, -5.0).rotated(ang) * scale_u,
			pos + Vector2(-11.0, 5.0).rotated(ang) * scale_u,
			pos + Vector2(-16.0, 15.5).rotated(ang) * scale_u,
			pos + Vector2(-10.0, 18.5).rotated(ang) * scale_u,
		])
		MinigameCyberTheme.safe_poly(self, wings, Color("#5F7C94") if not dashing else Color("#7AE7FF"))
		MinigameCyberTheme.draw_closed_poly(self, wings, MinigameCyberTheme.COL_INK, 3.0)

		# Brushed Titanium Central Fuselage
		var hull: PackedVector2Array = PackedVector2Array([
			pos + Vector2(25.0, 0.0).rotated(ang) * scale_u,
			pos + Vector2(3.0, -7.8).rotated(ang) * scale_u,
			pos + Vector2(-14.0, -6.2).rotated(ang) * scale_u,
			pos + Vector2(-12.0, 0.0).rotated(ang) * scale_u,
			pos + Vector2(-14.0, 6.2).rotated(ang) * scale_u,
			pos + Vector2(3.0, 7.8).rotated(ang) * scale_u,
		])
		MinigameCyberTheme.safe_poly(self, hull, Color("#EBF6FF") if dashing else Color("#D5E4F0"))
		MinigameCyberTheme.draw_closed_poly(self, hull, MinigameCyberTheme.COL_INK, 2.8)
		# Neon conduit trim along fuselage edges
		var trim_col: Color = MinigameCyberTheme.COL_NEON_CYAN if dashing else MinigameCyberTheme.COL_MOLTEN_GOLD
		draw_line(pos + Vector2(22.0, 0.0).rotated(ang) * scale_u, pos + Vector2(-11.0, -6.0).rotated(ang) * scale_u, trim_col, 1.6, true)
		draw_line(pos + Vector2(22.0, 0.0).rotated(ang) * scale_u, pos + Vector2(-11.0, 6.0).rotated(ang) * scale_u, trim_col, 1.6, true)

		# Glowing Cockpit Visor
		var canopy: PackedVector2Array = PackedVector2Array([
			pos + Vector2(13.5, 0.0).rotated(ang) * scale_u,
			pos + Vector2(2.5, -4.0).rotated(ang) * scale_u,
			pos + Vector2(-3.5, 0.0).rotated(ang) * scale_u,
			pos + Vector2(2.5, 4.0).rotated(ang) * scale_u,
		])
		MinigameCyberTheme.safe_poly(self, canopy, MinigameCyberTheme.COL_NEON_CYAN)
		MinigameCyberTheme.draw_closed_poly(self, canopy, MinigameCyberTheme.COL_INK, 1.8)
		# Wingtip navigation strobes
		draw_circle(pos + Vector2(-13.0, -16.8).rotated(ang) * scale_u, 2.4 * scale_u, a_col)
		draw_circle(pos + Vector2(-13.0, 16.8).rotated(ang) * scale_u, 2.4 * scale_u, p_col)

		# Phase-Dash Energy Barrier Arc ahead of nose
		if dashing:
			draw_arc(pos, 29.0 * scale_u, ang - 0.95, ang + 0.95, 24, Color(0.0, 0.90, 1.0, 0.45), 7.0, true)
			draw_arc(pos, 29.0 * scale_u, ang - 0.95, ang + 0.95, 24, Color("#FFFDF5"), 2.4, true)

	func _draw_lightning_arc(from_p: Vector2, to_p: Vector2, col: Color, seed_id: int) -> void:
		var segs: int = 5
		var dir: Vector2 = to_p - from_p
		var dist: float = dir.length()
		if dist < 4.0:
			return
		var perp: Vector2 = Vector2(-dir.y, dir.x) / dist
		var pts: PackedVector2Array = PackedVector2Array([from_p])
		for i: int in range(1, segs):
			var u: float = float(i) / float(segs)
			var jitter: float = sin(star_time * 38.0 + float(seed_id * 7 + i * 13)) * minf(16.0, dist * 0.12)
			pts.append(from_p.lerp(to_p, u) + perp * jitter)
		pts.append(to_p)
		draw_polyline(pts, Color(col.r, col.g, col.b, 0.42), 6.5, true)
		draw_polyline(pts, Color("#EBFBFF"), 2.0, true)
