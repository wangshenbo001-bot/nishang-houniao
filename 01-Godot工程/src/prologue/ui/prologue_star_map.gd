class_name PrologueStarMapOverlay
extends Control
## 星域总图（从 M 夜城地图切换）——沿用旧工程的星域球图：
## 拖动旋转、滚轮缩放、点星球选择；地球=夜城，火星=第一章后解锁（预留给后续章节）。

signal closed
signal world_enter_requested(world_id: String)
signal wild_sector_requested(planet_id: String)
signal deep_sector_requested(deep_area_id: String)
signal merchant_requested(planet_id: String)
signal commission_requested(planet_id: String)
signal arcade_requested(planet_id: String)

const STAR_BG: String = "res://assets/prologue/ui/star_bg_v07.png"
const STAR_BG_FALLBACK: String = "res://assets/prologue/star/starfield.png"
const WORLDS_PATH: String = "res://data/prologue/star_worlds.json"
const GLOBE_SCRIPT: Script = preload("res://src/prologue/ui/prologue_star_globe.gd")
const COL_TEXT: Color = Color("#EAF3F1")
const COL_TEAL: Color = Color("#55C7B8")
const COL_DIM: Color = Color("#8FB0AD")
const COL_AMBER: Color = Color("#F0C975")

var _worlds: Array = []
var _globe: Control = null
var _selected_id: String = ""
var _title_lbl: Label = null
var _sub_lbl: Label = null
var _desc_lbl: Label = null
var _status_lbl: Label = null
var _alert_pills_vb: VBoxContainer = null
var _wild_btn: Button = null
var _deep_btn: Button = null
var _action_btn: Button = null
var _back_btn: Button = null
var _bridge_bar: BoxContainer = null
var _info_panel: PanelContainer = null
var _p_state: PrologueStateManager = null
var _gd: GameData = null
var _t: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_worlds()
	_build_ui()
	_refresh_panel()


func _load_worlds() -> void:
	if not FileAccess.file_exists(WORLDS_PATH):
		_worlds = []
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORLDS_PATH))
	if typeof(parsed) == TYPE_DICTIONARY:
		_worlds = (parsed as Dictionary).get("worlds", []) as Array


func _build_ui() -> void:
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = PrologueTheme.load_tex_optional(STAR_BG)
	if bg.texture == null:
		bg.texture = PrologueTheme.load_tex_optional(STAR_BG_FALLBACK)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var veil: ColorRect = ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.006, 0.028, 0.040, 0.30)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	_globe = GLOBE_SCRIPT.new() as Control
	_globe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_globe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_globe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_globe)
	_globe.call("setup", _worlds, Callable(self, "_world_unlocked"), Callable(self, "_world_display_name"))
	_globe.connect("planet_picked", Callable(self, "_on_planet_picked"))

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.position = Vector2(40.0, 22.0)
	title_vb.z_index = 250
	title_vb.add_theme_constant_override("separation", 2)
	add_child(title_vb)

	var map_eye: Label = Label.new()
	map_eye.text = "// ASTRO.CHART.14 // ORBITAL TELEMETRY"
	V2MetaUiChrome.style_cyber_telemetry(map_eye, 11, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(map_eye)

	var top_title: Label = Label.new()
	top_title.text = "星域总图"
	V2MetaUiChrome.style_cyber_title(top_title, 34, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(top_title)

	_sub_lbl = Label.new()
	_sub_lbl.text = "拖动旋转 · 滚轮缩放 · 点击星球"
	V2MetaUiChrome.style_cyber_label(_sub_lbl, 13, Color("#9EC8DC"), false)
	title_vb.add_child(_sub_lbl)

	# Right-side asymmetric 45° cyber planet dossier (keeps the globe unobstructed).
	_info_panel = V2MetaUiChrome.CyberArmorPanel.new()
	_info_panel.z_index = 250
	_info_panel.anchor_left = 1.0
	_info_panel.anchor_right = 1.0
	_info_panel.anchor_top = 0.0
	_info_panel.anchor_bottom = 1.0
	_info_panel.offset_left = -350.0
	_info_panel.offset_right = -26.0
	_info_panel.offset_top = 136.0
	_info_panel.offset_bottom = -26.0
	(_info_panel as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		Color(0.020, 0.042, 0.082, 0.78),
		16, 14, 18.0, 22.0, "// ASTRO.NAV.DOSSIER", true, true
	)
	add_child(_info_panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_info_panel.add_child(vb)

	var eye: Label = Label.new()
	eye.text = "逆熵 · 星域航线总图"
	V2MetaUiChrome.style_cyber_telemetry(eye, 11, V2MetaUiChrome.COL_CYBER_CYAN)
	vb.add_child(eye)

	_title_lbl = Label.new()
	V2MetaUiChrome.style_cyber_title(_title_lbl, 25, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	vb.add_child(_title_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_desc_lbl, 14, Color("#ECF5FC"), false)
	vb.add_child(_desc_lbl)

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_status_lbl, 13, Color("#9CC0D4"), false)
	vb.add_child(_status_lbl)

	_alert_pills_vb = VBoxContainer.new()
	_alert_pills_vb.visible = false
	_alert_pills_vb.add_theme_constant_override("separation", 5)
	vb.add_child(_alert_pills_vb)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	_wild_btn = Button.new()
	_wild_btn.name = "StarMapWildSectorButton"
	_wild_btn.text = "前往野外勘探区（特产/巡猎）"
	_wild_btn.custom_minimum_size = Vector2(0.0, 38.0)
	_wild_btn.visible = false
	V2MetaUiChrome.style_cyber_button(_wild_btn, V2MetaUiChrome.COL_EMERALD_NEON, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.036, 0.110, 0.130, 0.94), 12, 6, 10.0, 12.0, false, V2MetaUiChrome.COL_EMERALD_NEON)
	_wild_btn.pressed.connect(_on_wild_sector_pressed)
	vb.add_child(_wild_btn)

	_deep_btn = Button.new()
	_deep_btn.name = "StarMapDeepSectorButton"
	_deep_btn.text = "深入纵深战区（Stage A/B · 副首领）"
	_deep_btn.custom_minimum_size = Vector2(0.0, 38.0)
	_deep_btn.visible = false
	V2MetaUiChrome.style_cyber_button(_deep_btn, V2MetaUiChrome.COL_COSMIC_VIOLET, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.068, 0.042, 0.118, 0.94), 12, 6, 10.0, 12.0, false, V2MetaUiChrome.COL_COSMIC_VIOLET)
	_deep_btn.pressed.connect(_on_deep_sector_pressed)
	vb.add_child(_deep_btn)

	_action_btn = Button.new()
	_action_btn.text = "返回夜城地图"
	_action_btn.custom_minimum_size = Vector2(0.0, 42.0)
	PrologueTheme.style_primary_button(_action_btn)
	_action_btn.pressed.connect(_on_action)
	vb.add_child(_action_btn)

	_back_btn = Button.new()
	_back_btn.text = "关闭星图 [M / Esc]"
	_back_btn.custom_minimum_size = Vector2(0.0, 40.0)
	V2MetaUiChrome.style_cyber_button(_back_btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.032, 0.068, 0.122, 0.92), 12, 6, 10.0, 12.0, false)
	_back_btn.pressed.connect(close_map)
	vb.add_child(_back_btn)

	# Upper-left Ship Bridge Quick-Access Rack directly beneath title/subtitle (strictly outside globe & 14 planet labels!)
	_bridge_bar = VBoxContainer.new()
	_bridge_bar.name = "ShipBridgeQuickBar"
	_bridge_bar.z_index = 250
	_bridge_bar.anchor_left = 0.0
	_bridge_bar.anchor_top = 0.0
	_bridge_bar.anchor_right = 0.0
	_bridge_bar.anchor_bottom = 0.0
	_bridge_bar.offset_left = 36.0
	_bridge_bar.offset_right = 178.0
	_bridge_bar.offset_top = 112.0
	_bridge_bar.offset_bottom = 242.0
	_bridge_bar.add_theme_constant_override("separation", 8)
	add_child(_bridge_bar)

	var btn_merch: Button = Button.new()
	btn_merch.name = "BridgeMerchantButton"
	btn_merch.text = "◆ 行商军需"
	btn_merch.custom_minimum_size = Vector2(138.0, 36.0)
	V2MetaUiChrome.style_cyber_button(btn_merch, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN, Color(0.044, 0.088, 0.148, 0.92), 10, 5, 9.0, 10.0, false, V2MetaUiChrome.COL_ENTROPY_GOLD)
	btn_merch.pressed.connect(func() -> void:
		var pid: String = _selected_id if _selected_id != "" else "earth"
		visible = false
		closed.emit()
		merchant_requested.emit(pid)
	)
	_bridge_bar.add_child(btn_merch)

	var btn_comm: Button = Button.new()
	btn_comm.name = "BridgeCommissionButton"
	btn_comm.text = "★ 舰内委托"
	btn_comm.custom_minimum_size = Vector2(138.0, 36.0)
	V2MetaUiChrome.style_cyber_button(btn_comm, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.036, 0.084, 0.148, 0.92), 10, 5, 9.0, 10.0, false, V2MetaUiChrome.COL_CYBER_CYAN)
	btn_comm.pressed.connect(func() -> void:
		var pid: String = _selected_id if _selected_id != "" else "earth"
		visible = false
		closed.emit()
		commission_requested.emit(pid)
	)
	_bridge_bar.add_child(btn_comm)

	var btn_arc: Button = Button.new()
	btn_arc.name = "BridgeArcadeButton"
	btn_arc.text = "◆ 娱乐舱"
	btn_arc.custom_minimum_size = Vector2(138.0, 36.0)
	V2MetaUiChrome.style_cyber_button(btn_arc, V2MetaUiChrome.COL_COSMIC_VIOLET, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.056, 0.068, 0.150, 0.92), 10, 5, 9.0, 10.0, false, V2MetaUiChrome.COL_COSMIC_VIOLET)
	btn_arc.pressed.connect(func() -> void:
		var pid: String = _selected_id if _selected_id != "" else "toi_700_d"
		visible = false
		closed.emit()
		arcade_requested.emit(pid)
	)
	_bridge_bar.add_child(btn_arc)
	_sync_globe_exclusions()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _globe != null:
		_sync_globe_exclusions()


func _sync_globe_exclusions() -> void:
	if _globe == null or _bridge_bar == null:
		return
	var r: Rect2 = Rect2(
		_bridge_bar.offset_left,
		_bridge_bar.offset_top,
		maxf(142.0, _bridge_bar.offset_right - _bridge_bar.offset_left),
		maxf(130.0, _bridge_bar.offset_bottom - _bridge_bar.offset_top)
	)
	var rects: Array[Rect2] = [r]
	_globe.call("set_exclusion_rects", rects)


func get_bridge_quick_bar_rect() -> Rect2:
	if _bridge_bar != null and is_instance_valid(_bridge_bar):
		return _bridge_bar.get_global_rect()
	return Rect2()


func open_map() -> void:
	visible = true
	_selected_id = ""
	if _globe != null:
		_sync_globe_exclusions()
		_globe.call("reset_view")
	_refresh_panel()
	if _back_btn != null and _back_btn.is_inside_tree():
		_back_btn.grab_focus()


func close_map() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_map_open() -> bool:
	return visible


func _world_by_id(id: String) -> Dictionary:
	for w_raw: Variant in _worlds:
		if typeof(w_raw) == TYPE_DICTIONARY and str((w_raw as Dictionary).get("id", "")) == id:
			return w_raw as Dictionary
	return {}


var _unlock_flags: Dictionary = {}


## 由主场景在打开星图前注入章节完成旗标（chapter1_done / m5_complete …）
func set_unlocked_flags(flags: Dictionary) -> void:
	_unlock_flags = flags.duplicate(true)


## v2.0 注入经济与回访状态（星象丰产潮 / 异变精英悬赏 / 深层封锁矿脉可破障）
func set_economy_context(p_state: PrologueStateManager, gd: GameData = null) -> void:
	_p_state = p_state
	_gd = V2MetaUiChrome.ensure_game_data(gd)
	_sync_globe_alerts()
	_refresh_panel()


func focus_planet_by_id(planet_id: String) -> void:
	var w: Dictionary = _world_by_id(planet_id)
	if w.is_empty():
		return
	_selected_id = planet_id
	if _globe != null:
		_sync_globe_exclusions()
		_globe.call("focus_world", w)
		_globe.call("snap_to_target")
	_refresh_panel()


func get_active_planet_badge_texts(planet_id: String) -> Array[String]:
	var out: Array[String] = []
	if _p_state == null or _gd == null or planet_id == "":
		return out
	for al_raw: Variant in _p_state.sector_alerts:
		if typeof(al_raw) != TYPE_DICTIONARY:
			continue
		var al: Dictionary = al_raw as Dictionary
		if bool(al.get("completed", false)) or str(al.get("planet_id", "")) != planet_id:
			continue
		var atype: String = str(al.get("alert_type", ""))
		if atype == "star_tide_surge":
			out.append("◆ 星象丰产潮 (特产掉落 ×2)")
		elif atype == "elite_bounty":
			out.append("★ 异变精英悬赏 (必掉逆熵奇点母核)")
	var vchk: Dictionary = EconomyEngine.can_harvest_sealed_vein(
		_gd, planet_id, _p_state.get_unlocked_elements(), _p_state.skills, _p_state.sealed_veins_harvested
	)
	if bool(vchk.get("ok", false)):
		out.append("◆ 深层封锁矿脉可破障")
	return out


func _sync_globe_alerts() -> void:
	if _globe == null:
		return
	var map_alerts: Dictionary = {}
	if _p_state != null and _gd != null:
		var unlocked_elems: Array[String] = _p_state.get_unlocked_elements()
		for w_raw: Variant in _worlds:
			if typeof(w_raw) != TYPE_DICTIONARY:
				continue
			var pid: String = str((w_raw as Dictionary).get("id", ""))
			var info: Dictionary = { "star_tide_surge": false, "elite_bounty": false, "vein_ready": false }
			for al_raw: Variant in _p_state.sector_alerts:
				if typeof(al_raw) == TYPE_DICTIONARY:
					var al: Dictionary = al_raw as Dictionary
					if not bool(al.get("completed", false)) and str(al.get("planet_id", "")) == pid:
						if str(al.get("alert_type", "")) == "star_tide_surge":
							info["star_tide_surge"] = true
						elif str(al.get("alert_type", "")) == "elite_bounty":
							info["elite_bounty"] = true
			var vchk: Dictionary = EconomyEngine.can_harvest_sealed_vein(
				_gd, pid, unlocked_elems, _p_state.skills, _p_state.sealed_veins_harvested
			)
			if bool(vchk.get("ok", false)):
				info["vein_ready"] = true
			if bool(info["star_tide_surge"]) or bool(info["elite_bounty"]) or bool(info["vein_ready"]):
				map_alerts[pid] = info
	_globe.call("set_planet_alerts", map_alerts)


func _refresh_alert_pills() -> void:
	if _alert_pills_vb == null:
		return
	for ch: Node in _alert_pills_vb.get_children():
		_alert_pills_vb.remove_child(ch)
		ch.queue_free()
	if _p_state == null or _gd == null:
		_alert_pills_vb.visible = false
		return
	var pills: Array[Dictionary] = []
	if _selected_id == "":
		var ch_now: int = V2MetaUiChrome.infer_chapter_num(_p_state)
		for al_raw: Variant in _p_state.sector_alerts:
			if typeof(al_raw) != TYPE_DICTIONARY:
				continue
			var al: Dictionary = al_raw as Dictionary
			if bool(al.get("completed", false)):
				continue
			var pid: String = str(al.get("planet_id", ""))
			var pname: String = V2MetaUiChrome.get_planet_display_name(pid, ch_now)
			if str(al.get("alert_type", "")) == "star_tide_surge":
				pills.append({ "text": "◆ %s · 星象丰产潮 (特产 ×2)" % pname, "color": COL_TEAL })
			elif str(al.get("alert_type", "")) == "elite_bounty":
				pills.append({ "text": "★ %s · 异变精英悬赏 (必掉母核)" % pname, "color": PrologueTheme.COL_RED })
	else:
		var mdef: Dictionary = _gd.get_planet_material_for_planet(_selected_id)
		if not mdef.is_empty():
			var mid: String = str(mdef.get("id", ""))
			var qty: int = int(_p_state.planet_materials.get(mid, 0))
			pills.append({ "text": "● 特产：%s（持有 ×%d）" % [str(mdef.get("name", mid)), qty], "color": COL_AMBER })
		for btxt: String in get_active_planet_badge_texts(_selected_id):
			var bcol: Color = COL_TEAL if btxt.contains("星象丰产潮") else (PrologueTheme.COL_RED if btxt.contains("异变精英悬赏") else PrologueTheme.COL_GREEN)
			pills.append({ "text": btxt, "color": bcol })

	_alert_pills_vb.visible = not pills.is_empty()
	for p: Dictionary in pills:
		var pcol: Color = p["color"] as Color
		var box: PanelContainer = PanelContainer.new()
		box.add_theme_stylebox_override("panel", PrologueTheme.make_pill(Color(pcol.r * 0.14, pcol.g * 0.16, pcol.b * 0.22, 0.90), pcol, 10, 4))
		var lbl: Label = Label.new()
		lbl.text = str(p["text"])
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		V2MetaUiChrome.style_cyber_label(lbl, 12, pcol.lightened(0.18), true)
		box.add_child(lbl)
		_alert_pills_vb.add_child(box)


func _world_unlocked(w: Dictionary) -> bool:
	var by: String = str(w.get("unlocked_by", ""))
	if by == "":
		return true
	if by == "chapter1_done":
		return true
	return bool(_unlock_flags.get(by, false))


func _on_planet_picked(id: String) -> void:
	var w: Dictionary = _world_by_id(id)
	if w.is_empty():
		return
	_selected_id = id
	if _globe != null:
		_globe.call("focus_world", w)
	_refresh_panel()


func _world_display_name(w: Dictionary) -> String:
	var rev_flag: String = str(w.get("revealed_by", ""))
	if rev_flag != "" and bool(_unlock_flags.get(rev_flag, false)):
		return str(w.get("revealed_name", w.get("name", w.get("id", ""))))
	return str(w.get("name", w.get("id", "")))


func _world_display_sub(w: Dictionary) -> String:
	var rev_flag: String = str(w.get("revealed_by", ""))
	if rev_flag != "" and bool(_unlock_flags.get(rev_flag, false)):
		return str(w.get("revealed_sub", w.get("sub", "")))
	return str(w.get("sub", ""))


func _unlocked_world_names() -> Array[String]:
	var names: Array[String] = []
	for w_raw: Variant in _worlds:
		if typeof(w_raw) != TYPE_DICTIONARY:
			continue
		var w: Dictionary = w_raw as Dictionary
		if _world_unlocked(w):
			names.append(_world_display_name(w))
	return names


func _wrap_panel_text(raw: String, font_size: int) -> String:
	var f: Font = UiTheme.get_ui_font()
	if f == null:
		return raw
	var panel_w: float = _info_panel.size.x if (_info_panel != null and _info_panel.size.x > 120.0) else 324.0
	var max_w: float = maxf(220.0, panel_w - 40.0)
	return UiTheme.wrap_cjk_kinsoku_balanced(raw, f, font_size, max_w)


func _refresh_panel() -> void:
	if _title_lbl == null:
		return
	if _selected_id == "":
		_title_lbl.text = "星域总图"
		_desc_lbl.text = _wrap_panel_text("点击一颗星球。拖动可以旋转星图，滚轮缩放。点亮的星球可以进入；暗着的还没有抵达。", 14)
		var unlocked_names: Array[String] = _unlocked_world_names()
		var unlocked_str: String = " / ".join(unlocked_names) if not unlocked_names.is_empty() else "地球"
		_status_lbl.text = _wrap_panel_text("已解锁：%s。\n按航线逐站解锁：火星 → 金星 → 比邻星 b → Tau Ceti e → 蒂加登星 b → TRAPPIST-1e → LHS 1140 b → TOI-700 d → K2-18b → Kepler-186f → Kepler-442b → Kepler-452b → 回航地球 → 第 13 颗坐标。" % unlocked_str, 13)
		_action_btn.text = "返回"
		if _wild_btn != null:
			_wild_btn.visible = false
		if _deep_btn != null:
			_deep_btn.visible = false
		_refresh_alert_pills()
		return
	var w: Dictionary = _world_by_id(_selected_id)
	var earth_return_ready: bool = (_selected_id == "earth" and bool(_unlock_flags.get("ch12_kepler452_complete", false)))
	_title_lbl.text = "地球 · 逆潮回航" if earth_return_ready else _world_display_name(w)
	var desc_src: String = str(w.get("return_desc", w.get("desc", ""))) if earth_return_ready else str(w.get("desc", ""))
	_desc_lbl.text = _wrap_panel_text(desc_src, 14)
	var unlocked: bool = _world_unlocked(w)
	var status: String = "未抵达"
	if earth_return_ready:
		status = "回航航线已解锁"
	elif bool(w.get("current", false)):
		status = "当前所在"
	elif unlocked:
		status = "已解锁 · 可前往"
	var sites_text: String = ""
	var sites: Array = w.get("landing_sites", []) as Array
	var rev_flag_sites: String = str(w.get("revealed_by", ""))
	var rev_unlocked: bool = (rev_flag_sites == "" or bool(_unlock_flags.get(rev_flag_sites, false)))
	if unlocked and not sites.is_empty():
		if rev_unlocked:
			var site_names: Array[String] = []
			for sr: Variant in sites:
				if typeof(sr) == TYPE_DICTIONARY:
					site_names.append(str((sr as Dictionary).get("name", "")))
			if not site_names.is_empty():
				sites_text = "\n落点：%s" % " / ".join(site_names)
		else:
			sites_text = "\n落点：逆熵静区海岸着陆带"
	var note: String = "尚未抵达 —— 后续章节会到达这里。"
	if unlocked:
		if earth_return_ready:
			note = "第十三章《逆潮》已就绪，点击下方按钮回航夜城，拆掉寂光穹顶与接收层。"
		elif _selected_id == "guichao":
			if rev_unlocked:
				note = "终章《候鸟》已就绪，点击下方按钮降落归巢海岸，迎接全城迁徙。"
			else:
				note = "已从接收层冷库夺回第 13 颗逆熵静区完整坐标，点击下方按钮开启终章航程。"
		elif _selected_id == "venus":
			note = "第二章《熔压》已就绪，点击下方按钮启程。"
		elif _selected_id == "proxima_b":
			note = "第三章《永昼》已就绪，点击下方按钮执行首次虫洞跃迁。"
		elif _selected_id == "tau_ceti_e":
			note = "第四章《碎环》已就绪，点击下方按钮前往天仓五碎屑带。"
		elif _selected_id == "teegarden_b":
			note = "第五章《灼缘》已就绪，点击下方按钮前往蒂加登星热边。"
		elif _selected_id == "trappist_1e":
			note = "第六章《磁暴》已就绪，点击下方按钮前往 TRAPPIST-1e 磁暴原野。"
		elif _selected_id == "lhs_1140_b":
			note = "第七章《高重》已就绪，点击下方按钮前往 LHS 1140 b 高重峡谷。"
		elif _selected_id == "toi_700_d":
			note = "第八章《长夜》已就绪，点击下方按钮前往 TOI-700 d 永夜冰海。"
		elif _selected_id == "k2_18b":
			note = "第九章《深蓝》已就绪，点击下方按钮前往 K2-18b 漂浮前哨。"
		elif _selected_id == "kepler_186f":
			note = "第十章《寒岸》已就绪，点击下方按钮前往 Kepler-186f 旧热力站。"
		elif _selected_id == "kepler_442b":
			note = "第十一章《长庚》已就绪，点击下方按钮前往 Kepler-442b 环形引力观测台。"
		elif _selected_id == "kepler_452b":
			note = "第十二章《古表》已就绪，点击下方按钮前往 Kepler-452b 古表平原与相位井。"
		else:
			note = "地球：夜城。火星：第一章《赤沙》。金星：第二章《熔压》。比邻星 b：第三章《永昼》。Tau Ceti e：第四章《碎环》。蒂加登星 b：第五章《灼缘》。TRAPPIST-1e：第六章《磁暴》。LHS 1140 b：第七章《高重》。TOI-700 d：第八章《长夜》。K2-18b：第九章《深蓝》。Kepler-186f：第十章《寒岸》。Kepler-442b：第十一章《长庚》。Kepler-452b：第十二章《古表》。"
	var sub_src: String = str(w.get("return_sub", w.get("sub", ""))) if earth_return_ready else _world_display_sub(w)
	_status_lbl.text = _wrap_panel_text("%s · %s%s\n%s" % [sub_src, status, sites_text, note], 13)
	if earth_return_ready:
		_action_btn.text = "回航地球 · 《逆潮》"
	elif _selected_id == "earth" and unlocked:
		_action_btn.text = "重返地球 · 夜城"
	elif _selected_id == "mars" and unlocked:
		_action_btn.text = "前往火星 · 《赤沙》"
	elif _selected_id == "venus" and unlocked:
		_action_btn.text = "前往金星 · 《熔压》"
	elif _selected_id == "proxima_b" and unlocked:
		_action_btn.text = "跃迁至比邻星 b · 《永昼》"
	elif _selected_id == "tau_ceti_e" and unlocked:
		_action_btn.text = "前往 Tau Ceti e · 《碎环》"
	elif _selected_id == "teegarden_b" and unlocked:
		_action_btn.text = "前往蒂加登星 b · 《灼缘》"
	elif _selected_id == "trappist_1e" and unlocked:
		_action_btn.text = "前往 TRAPPIST-1e · 《磁暴》"
	elif _selected_id == "lhs_1140_b" and unlocked:
		_action_btn.text = "前往 LHS 1140 b · 《高重》"
	elif _selected_id == "toi_700_d" and unlocked:
		_action_btn.text = "前往 TOI-700 d · 《长夜》"
	elif _selected_id == "k2_18b" and unlocked:
		_action_btn.text = "前往 K2-18b · 《深蓝》"
	elif _selected_id == "kepler_186f" and unlocked:
		_action_btn.text = "前往 Kepler-186f · 《寒岸》"
	elif _selected_id == "kepler_442b" and unlocked:
		_action_btn.text = "前往 Kepler-442b · 《长庚》"
	elif _selected_id == "kepler_452b" and unlocked:
		_action_btn.text = "前往 Kepler-452b · 《古表》"
	elif _selected_id == "guichao" and unlocked:
		_action_btn.text = "前往归巢 · 《候鸟》" if rev_unlocked else "前往第 13 颗 · 《候鸟》"
	else:
		_action_btn.text = "返回"
	if _wild_btn != null:
		var has_wild: bool = unlocked and not WorldExpansionRegistry.get_sector_for_planet(_selected_id).is_empty()
		_wild_btn.visible = has_wild
	if _deep_btn != null:
		var deep_ch: Dictionary = ChapterCampaignDirector.get_chapter_by_planet(_selected_id)
		var show_deep: bool = unlocked and not deep_ch.is_empty() and (_selected_id != "earth" or earth_return_ready)
		_deep_btn.visible = show_deep
	_refresh_alert_pills()


func _on_deep_sector_pressed() -> void:
	if _selected_id == "" or not _world_unlocked(_world_by_id(_selected_id)):
		return
	var deep_ch: Dictionary = ChapterCampaignDirector.get_chapter_by_planet(_selected_id)
	if deep_ch.is_empty():
		return
	var ch_num: int = int(deep_ch.get("chapter_num", 1))
	var deep_id: String = DeepCampaignSectorArea.make_area_id(ch_num, "a")
	visible = false
	closed.emit()
	deep_sector_requested.emit(deep_id)


func _on_wild_sector_pressed() -> void:
	if _selected_id == "" or not _world_unlocked(_world_by_id(_selected_id)):
		return
	var pid: String = _selected_id
	visible = false
	closed.emit()
	wild_sector_requested.emit(pid)


func _on_action() -> void:
	if _selected_id == "earth" and bool(_unlock_flags.get("ch12_kepler452_complete", false)):
		visible = false
		closed.emit()
		world_enter_requested.emit("earth_return")
		return
	if (_selected_id == "earth" or _selected_id == "mars" or _selected_id == "venus" or _selected_id == "proxima_b" or _selected_id == "tau_ceti_e" or _selected_id == "teegarden_b" or _selected_id == "trappist_1e" or _selected_id == "lhs_1140_b" or _selected_id == "toi_700_d" or _selected_id == "k2_18b" or _selected_id == "kepler_186f" or _selected_id == "kepler_442b" or _selected_id == "kepler_452b" or _selected_id == "guichao") and _world_unlocked(_world_by_id(_selected_id)):
		var wid: String = _selected_id
		visible = false
		closed.emit()
		world_enter_requested.emit(wid)
		return
	close_map()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible or not (ev is InputEventKey):
		return
	var ke: InputEventKey = ev as InputEventKey
	if ke.pressed and not ke.echo and (ke.keycode == KEY_M or ke.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		close_map()
