class_name CommercialUiTheme
extends RefCounted
## Commercial v2.1 Design System: Cosmic × Hard-Tech × Cyberpunk × Hand-Inked Graphic-Novel
## Visual Engine. Combines SIL OFL-1.1 sci-fi composite typography (Orbitron / Chakra Petch /
## Share Tech Mono + emboldened Noto Sans SC with crisp ink outlines) with asymmetric 45°
## cut-corner dark-titanium armor plates, translucent deep-nebula glass, glowing neon conduits,
## celestial astrolabe arcs, and optional Track D painted v2.1 plate textures.

const COL_OBSIDIAN_DEEP: Color = Color("#05070D")
const COL_OBSIDIAN: Color = Color("#080E1C")
const COL_TITANIUM: Color = Color("#111D30")
const COL_TITANIUM_HOVER: Color = Color("#182B46")
const COL_TITANIUM_BRIGHT: Color = Color("#213B5E")

const COL_INK_OUTLINE: Color = Color("#05070E")
const COL_GUNMETAL_BEVEL: Color = Color("#2B3B55")
const COL_NEBULA_GLASS: Color = Color("#070D1B")

const COL_GOLD_CORE: Color = Color("#FFB830")
const COL_GOLD_BRIGHT: Color = Color("#FFE49E")
const COL_GOLD_DIM: Color = Color("#7A5E35")
const COL_ENTROPY_GOLD: Color = Color("#FFB830")

const COL_CYAN_HOLO: Color = Color("#00E5FF")
const COL_CYAN_BRIGHT: Color = Color("#8AF6FF")
const COL_CYAN_DIM: Color = Color("#145C73")
const COL_CYBER_CYAN: Color = Color("#00E5FF")

const COL_OVERCAP_VIOLET: Color = Color("#C75CFF")
const COL_COSMIC_VIOLET: Color = Color("#C75CFF")
const COL_OVERCAP_GOLD: Color = Color("#FFE055")
const COL_OVERCAP_DEEP: Color = Color("#34135E")
const COL_CYBER_MAGENTA: Color = Color("#FF2E88")

const COL_TEXT_PRIMARY: Color = Color("#F5F2EA")
const COL_TEXT_SECONDARY: Color = Color("#B7C8DC")
const COL_TEXT_MUTED: Color = Color("#7C90AB")
const COL_EMERALD: Color = Color("#2CF0A4")
const COL_CRIMSON: Color = Color("#FF3B6B")

const V2_ART_ROOT: String = "res://assets/art/v2_commercial/"
const V21_CYBER_UI_ROOT: String = "res://assets/art/v21_cyber_ui/"

const FONT_ORBITRON_BOLD: String = "res://assets/fonts/Orbitron-Bold.ttf"
const FONT_CHAKRA_BOLD: String = "res://assets/fonts/ChakraPetch-Bold.ttf"
const FONT_CHAKRA_SEMIBOLD: String = "res://assets/fonts/ChakraPetch-SemiBold.ttf"
const FONT_SHARETECH_MONO: String = "res://assets/fonts/ShareTechMono-Regular.ttf"

const ELEMENT_TAGLINES: Dictionary = {
	"kinetic": "动能 · 全方位位移碰撞",
	"thermal": "热能 · 高热爆燃 / 低温霜灼",
	"gravity": "重力 · 禁锢质量碾压",
	"electromagnetic": "电磁 · 连锁瘫痪超频",
	"pressure": "气压 · 富氧助燃 / 真空剥离",
	"radiation": "辐射 · 半衰裂变蓄能",
	"biochemical": "生化 · 孢子增殖融甲",
}

const ELEMENT_SHORT_ROLES: Dictionary = {
	"kinetic": "位移 · 聚散 · 撞击",
	"thermal": "灼烧 · 霜灼 · 热震",
	"gravity": "重力井 · 质量碾压",
	"electromagnetic": "连锁 · 瘫痪 · 超频",
	"pressure": "富氧 · 风压 · 真空",
	"radiation": "污染 · 裂变 · 蓄能",
	"biochemical": "酸蚀 · 吸血 · 孢子",
}

const ELEMENT_EN_CODES: Dictionary = {
	"kinetic": "KIN",
	"thermal": "THM",
	"gravity": "GRV",
	"electromagnetic": "EMP",
	"pressure": "BAR",
	"radiation": "RAD",
	"biochemical": "BIO",
}

const TRIAD_SYNERGY_HINTS: Array[Dictionary] = [
	{
		"pair": ["kinetic", "thermal"],
		"name": "聚怪爆燃阵",
		"desc": "动能聚怪 + 热能高热铺火与双温热冲击，触发连环范围爆发。",
	},
	{
		"pair": ["thermal", "pressure"],
		"name": "富氧热爆链",
		"desc": "气压富氧格 + 热能火格与引爆，触发双倍真伤爆燃与回能。",
	},
	{
		"pair": ["kinetic", "gravity"],
		"name": "奇点弹珠网",
		"desc": "重力井锚定增伤 + 动能强力推拉碰撞，打出高频撞击追伤。",
	},
	{
		"pair": ["gravity", "radiation"],
		"name": "视界衰变阱",
		"desc": "重力奇点封锁位移 + 辐射污染裂变翻倍，持续穿盾溶解重甲。",
	},
	{
		"pair": ["electromagnetic", "biochemical"],
		"name": "破盾融甲组",
		"desc": "电磁破盾瘫痪打断高危意图 + 生化酸蚀抵消机械抗性并吸血续航。",
	},
	{
		"pair": ["electromagnetic", "radiation"],
		"name": "超频蓄容炉",
		"desc": "电磁电荷超频回能 + 辐射反应堆存熵，快速蓄满 11–14 EP 超限终极卡。",
	},
	{
		"pair": ["pressure", "kinetic"],
		"name": "风洞穿墙流",
		"desc": "气压全排风压推波 + 动能动量叠层，最大化长距撞墙与连环击退。",
	},
	{
		"pair": ["thermal", "biochemical"],
		"name": "双蚀过载核",
		"desc": "热能高过载爆发 + 生化吸血续航，稳态驾驭 60% 临界与失控狂暴。",
	},
]

static var _v2_tex_cache: Dictionary[String, Texture2D] = {}
static var _font_display: Font = null
static var _font_tactical: Font = null
static var _font_tactical_bold: Font = null
static var _font_telemetry: Font = null


# ============================================================================
# COMPOSITE SCI-FI / CYBERPUNK TYPOGRAPHY ENGINE (SIL OFL-1.1)
# ============================================================================

static func _load_font_file_safe(path: String) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var f: Font = ResourceLoader.load(path) as Font
	if f is FontFile:
		(f as FontFile).allow_system_fallback = false
	return f


static func _make_cjk_fallback(embolden: float, glyph_spacing: int, use_bold: bool) -> FontVariation:
	var cjk: FontVariation = FontVariation.new()
	cjk.base_font = UiTheme.get_ui_font_bold() if use_bold else UiTheme.get_ui_font()
	cjk.variation_embolden = embolden
	cjk.spacing_glyph = glyph_spacing
	return cjk


## Display / Headline Composite Font:
## Primary = Orbitron-Bold (+1 spacing), Fallback = emboldened NotoSansSC (+0.48 weight, +2 spacing).
static func get_display_font() -> Font:
	if _font_display != null:
		return _font_display
	var cjk_fb: FontVariation = _make_cjk_fallback(0.48, 2, true)
	var primary: Font = _load_font_file_safe(FONT_ORBITRON_BOLD)
	if primary == null:
		_font_display = cjk_fb
		return _font_display
	var fv: FontVariation = FontVariation.new()
	fv.base_font = primary
	fv.spacing_glyph = 1
	var fbs: Array[Font] = [cjk_fb]
	fv.fallbacks = fbs
	_font_display = fv
	return _font_display


## Tactical HUD / Body Composite Font:
## Primary = ChakraPetch-SemiBold (or Bold), Fallback = emboldened NotoSansSC (+0.24 weight, +1 spacing).
static func get_tactical_font(bold: bool = false) -> Font:
	if bold:
		if _font_tactical_bold != null:
			return _font_tactical_bold
		var cjk_b: FontVariation = _make_cjk_fallback(0.24, 1, true)
		var prim_b: Font = _load_font_file_safe(FONT_CHAKRA_BOLD)
		if prim_b == null:
			_font_tactical_bold = cjk_b
			return _font_tactical_bold
		var fv_b: FontVariation = FontVariation.new()
		fv_b.base_font = prim_b
		var fbs_b: Array[Font] = [cjk_b]
		fv_b.fallbacks = fbs_b
		_font_tactical_bold = fv_b
		return _font_tactical_bold
	if _font_tactical != null:
		return _font_tactical
	var cjk_r: FontVariation = _make_cjk_fallback(0.24, 1, false)
	var prim_r: Font = _load_font_file_safe(FONT_CHAKRA_SEMIBOLD)
	if prim_r == null:
		_font_tactical = cjk_r
		return _font_tactical
	var fv_r: FontVariation = FontVariation.new()
	fv_r.base_font = prim_r
	var fbs_r: Array[Font] = [cjk_r]
	fv_r.fallbacks = fbs_r
	_font_tactical = fv_r
	return _font_tactical


## Telemetry Mono Composite Font:
## Primary = ShareTechMono-Regular, Fallback = NotoSansSC.
static func get_telemetry_font() -> Font:
	if _font_telemetry != null:
		return _font_telemetry
	var prim: Font = _load_font_file_safe(FONT_SHARETECH_MONO)
	if prim == null:
		_font_telemetry = UiTheme.get_ui_font()
		return _font_telemetry
	var fv: FontVariation = FontVariation.new()
	fv.base_font = prim
	var fbs: Array[Font] = [UiTheme.get_ui_font()]
	fv.fallbacks = fbs
	_font_telemetry = fv
	return _font_telemetry


## Applies composite cyberpunk font + crisp 2px-3px deep-ink outline (#05070E) +
## atmospheric neon/gold drop-shadow so every label looks bold, sculpted, and razor-sharp.
static func apply_cyber_label_style(
	lbl: Label,
	tier: String = "tactical",
	accent_color: Color = COL_TEXT_PRIMARY,
	font_size: int = -1
) -> void:
	if lbl == null:
		return
	var f: Font = get_tactical_font(false)
	var out_sz: int = 2
	var sh_off: Vector2 = Vector2(0.0, 2.0)
	var sh_col: Color = Color(0.015, 0.025, 0.065, 0.82)
	match tier:
		"display", "headline", "numeral":
			f = get_display_font()
			out_sz = 4 if font_size >= 24 else 3
			sh_col = Color(accent_color.r * 0.24, accent_color.g * 0.24, accent_color.b * 0.34, 0.78)
			sh_off = Vector2(0.0, 2.0)
		"header", "bold", "tactical_bold":
			f = get_tactical_font(true)
			out_sz = 3
			sh_col = Color(accent_color.r * 0.16, accent_color.g * 0.18, accent_color.b * 0.24, 0.78)
		"telemetry", "mono", "micro":
			f = get_telemetry_font()
			out_sz = 2
			sh_off = Vector2(0.0, 1.0)
		_:
			f = get_tactical_font(false)
			out_sz = 2
	lbl.add_theme_font_override("font", f)
	if font_size > 0:
		lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", accent_color)
	lbl.add_theme_color_override("font_outline_color", COL_INK_OUTLINE)
	lbl.add_theme_constant_override("outline_size", out_sz)
	lbl.add_theme_color_override("font_shadow_color", sh_col)
	lbl.add_theme_constant_override("shadow_offset_x", int(sh_off.x))
	lbl.add_theme_constant_override("shadow_offset_y", int(sh_off.y))
	lbl.add_theme_constant_override("shadow_outline_size", 1)


# ============================================================================
# SAFE OPTIONAL TEXTURE LOADERS (v2.0 + v2.1 Track D CYBER UI PLATES)
# ============================================================================

## Safely loads an optional v2 commercial texture under res://assets/art/v2_commercial/.
static func load_v2_texture_safe(rel_path: String) -> Texture2D:
	if rel_path == "":
		return null
	var full: String = rel_path if rel_path.begins_with("res://") else (V2_ART_ROOT + rel_path)
	if _v2_tex_cache.has(full):
		return _v2_tex_cache[full]
	if not ResourceLoader.exists(full):
		return null
	var tex: Texture2D = ResourceLoader.load(full) as Texture2D
	if tex != null:
		_v2_tex_cache[full] = tex
	return tex


## Safely loads an optional v2.1 painted cyber UI plate under res://assets/art/v21_cyber_ui/.
## Always guards with ResourceLoader.exists so parallel Track D art never causes missing-file errors.
static func load_v21_texture_safe(rel_path: String) -> Texture2D:
	if rel_path == "":
		return null
	var full: String = rel_path if rel_path.begins_with("res://") else (V21_CYBER_UI_ROOT + rel_path)
	if _v2_tex_cache.has(full):
		return _v2_tex_cache[full]
	if not ResourceLoader.exists(full):
		return null
	var tex: Texture2D = ResourceLoader.load(full) as Texture2D
	if tex != null:
		_v2_tex_cache[full] = tex
	return tex


## Manifest-calibrated 9-patch / 3-slice margins (L, T, R, B in native texture pixels)
## matching `docs/V2_1_CYBER_UI_ART_MANIFEST.md` so ornate brass/neon end-caps never stretch.
const V21_PLATE_NINEPATCH: Dictionary = {
	"cyber_engage_button_plate.png": [136.0, 44.0, 136.0, 44.0],
	"cyber_header_banner_plate.png": [180.0, 32.0, 180.0, 32.0],
	"cyber_hud_unit_frame.png": [140.0, 48.0, 140.0, 48.0],
}


## Draws a Track D modular UI plate using proportional 9-patch slicing so corner end-caps keep
## exact 1:1 aspect ratio and only straight horizontal/vertical center rails stretch.
static func draw_nine_patch_plate(
	canvas: CanvasItem,
	tex: Texture2D,
	dst_rect: Rect2,
	src_ml: float,
	src_mt: float,
	src_mr: float,
	src_mb: float,
	modulate: Color = Color.WHITE
) -> void:
	if canvas == null or tex == null or dst_rect.size.x < 4.0 or dst_rect.size.y < 4.0:
		return
	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	if tw < 4.0 or th < 4.0:
		return
	var ml: float = clampf(src_ml, 0.0, tw * 0.45)
	var mr: float = clampf(src_mr, 0.0, tw * 0.45)
	var mt: float = clampf(src_mt, 0.0, th * 0.45)
	var mb: float = clampf(src_mb, 0.0, th * 0.45)
	var src_cw: float = maxf(1.0, tw - ml - mr)
	var src_ch: float = maxf(1.0, th - mt - mb)

	# Uniform scale for end-caps/corners bounded so center rail stays non-negative
	var scale_h: float = dst_rect.size.y / th
	var scale_w_cap: float = dst_rect.size.x / maxf(1.0, ml + mr + 2.0)
	var scale_h_cap: float = dst_rect.size.y / maxf(1.0, mt + mb + 2.0)
	var cap_s: float = minf(scale_h, minf(scale_w_cap, scale_h_cap))
	cap_s = clampf(cap_s, 0.05, 1.0)

	var d_ml: float = ml * cap_s
	var d_mr: float = mr * cap_s
	var d_mt: float = mt * cap_s
	var d_mb: float = mb * cap_s
	var d_cw: float = maxf(0.0, dst_rect.size.x - d_ml - d_mr)
	var d_ch: float = maxf(0.0, dst_rect.size.y - d_mt - d_mb)

	var sx: Array[float] = [0.0, ml, tw - mr]
	var sw: Array[float] = [ml, src_cw, mr]
	var sy: Array[float] = [0.0, mt, th - mb]
	var sh: Array[float] = [mt, src_ch, mb]

	var dx: Array[float] = [dst_rect.position.x, dst_rect.position.x + d_ml, dst_rect.position.x + d_ml + d_cw]
	var dw: Array[float] = [d_ml, d_cw, d_mr]
	var dy: Array[float] = [dst_rect.position.y, dst_rect.position.y + d_mt, dst_rect.position.y + d_mt + d_ch]
	var dh: Array[float] = [d_mt, d_ch, d_mb]

	for row: int in range(3):
		if dh[row] <= 0.1 or sh[row] <= 0.1:
			continue
		for col: int in range(3):
			if dw[col] <= 0.1 or sw[col] <= 0.1:
				continue
			canvas.draw_texture_rect_region(
				tex,
				Rect2(dx[col], dy[row], dw[col], dh[row]),
				Rect2(sx[col], sy[row], sw[col], sh[row]),
				modulate
			)


static func draw_nine_patch_plate_by_name(
	canvas: CanvasItem,
	rel_path: String,
	dst_rect: Rect2,
	modulate: Color = Color.WHITE
) -> bool:
	var tex: Texture2D = load_v21_texture_safe(rel_path)
	if tex == null:
		return false
	var fname: String = rel_path.get_file()
	if V21_PLATE_NINEPATCH.has(fname):
		var m: Array = V21_PLATE_NINEPATCH[fname] as Array
		draw_nine_patch_plate(canvas, tex, dst_rect, float(m[0]), float(m[1]), float(m[2]), float(m[3]), modulate)
	else:
		canvas.draw_texture_rect(tex, dst_rect, false, modulate)
	return true


static func clear_v2_cache() -> void:
	_v2_tex_cache.clear()
	_font_display = null
	_font_tactical = null
	_font_tactical_bold = null
	_font_telemetry = null


static func element_tagline(elem_id: String) -> String:
	return str(ELEMENT_TAGLINES.get(elem_id, UiTheme.element_cn(elem_id)))


static func element_short_role(elem_id: String) -> String:
	return str(ELEMENT_SHORT_ROLES.get(elem_id, ""))


static func element_en_code(elem_id: String) -> String:
	return str(ELEMENT_EN_CODES.get(elem_id, "UNI"))


static func describe_triad_resonance(elements: Array[String]) -> String:
	if elements.is_empty():
		return "请选择 1–3 种已解锁元素以激活三元共鸣链路。"
	var matched: Array[String] = []
	for syn: Dictionary in TRIAD_SYNERGY_HINTS:
		var pair: Array = syn.get("pair", []) as Array
		if pair.size() == 2 and elements.has(str(pair[0])) and elements.has(str(pair[1])):
			matched.append("【%s】%s" % [str(syn["name"]), str(syn["desc"])])
	if not matched.is_empty():
		return matched[0]
	var names: Array[String] = []
	for el: String in elements:
		names.append(UiTheme.element_cn(el))
	return "【三元相位矩阵】%s 自由轮转切态，连续触发相变红利并协同蓄容。" % " × ".join(names)


static func has_triad_synergy(elements: Array[String]) -> bool:
	for syn: Dictionary in TRIAD_SYNERGY_HINTS:
		var pair: Array = syn.get("pair", []) as Array
		if pair.size() == 2 and elements.has(str(pair[0])) and elements.has(str(pair[1])):
			return true
	return false


# ============================================================================
# ASYMMETRIC 45° CHAMFERED CYBERPUNK STYLEBOXES & BUTTONS (corner_detail = 1)
# ============================================================================

## Asymmetric 45° chamfered nebula-glass panel StyleBoxFlat (corner_detail = 1 cuts true 45° bevels!).
## When paired with attach_beveled_chrome / attach_cyber_plate, the flat fill becomes transparent
## while preserving exact content_margins so the custom polygon armor plate renders cleanly behind children.
static func make_beveled_panel(
	accent: Color = COL_CYBER_CYAN,
	alpha: float = 0.74,
	radius: int = 10,
	pad_h: int = 12,
	pad_v: int = 10
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(COL_NEBULA_GLASS.r, COL_NEBULA_GLASS.g, COL_NEBULA_GLASS.b, clampf(alpha, 0.56, 0.96))
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.82)
	sb.border_width_left = 2
	sb.border_width_right = 1
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.corner_detail = 1
	sb.corner_radius_top_left = clampi(radius + 6, 8, 18)
	sb.corner_radius_top_right = clampi(radius / 2, 2, 6)
	sb.corner_radius_bottom_right = clampi(radius + 8, 10, 22)
	sb.corner_radius_bottom_left = clampi(radius / 2, 2, 6)
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.68)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


static func make_glass_card(
	accent: Color = COL_CYAN_DIM,
	bg_tint: Color = COL_TITANIUM,
	alpha: float = 0.78,
	radius: int = 7,
	pad_h: int = 10,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(bg_tint.r, bg_tint.g, bg_tint.b, clampf(alpha, 0.52, 0.96))
	sb.border_color = accent
	sb.border_width_left = 2
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.corner_detail = 1
	sb.corner_radius_top_left = clampi(radius + 3, 5, 14)
	sb.corner_radius_top_right = 2
	sb.corner_radius_bottom_right = clampi(radius + 4, 6, 16)
	sb.corner_radius_bottom_left = 2
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.52)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


static func make_badge_pill(bg: Color, border: Color, pad_h: int = 8, pad_v: int = 2) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_left = 2
	sb.border_width_bottom = 2
	sb.corner_detail = 1
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 2
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_bottom_left = 2
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func style_cta_button(btn: Button, primary_col: Color = COL_ENTROPY_GOLD, fill_col: Color = Color("#10293D")) -> void:
	if btn == null:
		return
	var normal_sb: StyleBoxFlat = make_glass_card(primary_col, fill_col, 0.92, 9, 14, 7)
	normal_sb.border_width_left = 3
	normal_sb.border_width_top = 2
	normal_sb.border_width_bottom = 3
	normal_sb.shadow_color = Color(primary_col.r * 0.25, primary_col.g * 0.25, primary_col.b * 0.25, 0.45)
	normal_sb.shadow_size = 8
	var hover_sb: StyleBoxFlat = make_glass_card(primary_col.lightened(0.28), fill_col.lightened(0.16), 0.96, 9, 14, 7)
	hover_sb.border_width_left = 3
	hover_sb.border_width_top = 2
	hover_sb.border_width_bottom = 3
	hover_sb.shadow_color = Color(primary_col.r, primary_col.g, primary_col.b, 0.42)
	hover_sb.shadow_size = 12
	var press_sb: StyleBoxFlat = make_glass_card(COL_GOLD_BRIGHT, fill_col.lightened(0.24), 1.0, 9, 14, 7)
	var dis_sb: StyleBoxFlat = make_glass_card(Color("#2D3A4E"), Color("#09101D"), 0.76, 9, 14, 7)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", press_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)
	btn.add_theme_font_override("font", get_tactical_font(true))
	btn.add_theme_color_override("font_color", Color("#FFFBF0"))
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_disabled_color", Color("#64768E"))
	btn.add_theme_color_override("font_outline_color", COL_INK_OUTLINE)
	btn.add_theme_constant_override("outline_size", 3)


## Sculptural Mecha Ignition ENGAGE trigger with painted plate auto-support, neon rim glow,
## and angled hazard chevrons drawn cleanly behind the Orbitron/bold CJK label.
static func style_cyber_engage_button(btn: Button, accent: Color = COL_ENTROPY_GOLD) -> void:
	if btn == null:
		return
	var empty_pad: StyleBoxEmpty = StyleBoxEmpty.new()
	empty_pad.content_margin_left = 26.0
	empty_pad.content_margin_right = 26.0
	empty_pad.content_margin_top = 10.0
	empty_pad.content_margin_bottom = 10.0
	btn.add_theme_stylebox_override("normal", empty_pad)
	btn.add_theme_stylebox_override("hover", empty_pad)
	btn.add_theme_stylebox_override("pressed", empty_pad)
	btn.add_theme_stylebox_override("focus", empty_pad)
	btn.add_theme_stylebox_override("disabled", empty_pad)
	btn.add_theme_font_override("font", get_display_font())
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", Color("#FFFDF4"))
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_disabled_color", Color("#687B94"))
	btn.add_theme_color_override("font_outline_color", COL_INK_OUTLINE)
	btn.add_theme_constant_override("outline_size", 4)

	var bg_node: Control = btn.find_child("CyberEngageBackdrop", false, false) as Control
	if bg_node == null:
		bg_node = Control.new()
		bg_node.name = "CyberEngageBackdrop"
		bg_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg_node.show_behind_parent = true
		bg_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.add_child(bg_node)
		bg_node.draw.connect(func() -> void:
			var r: Rect2 = Rect2(Vector2.ZERO, bg_node.size)
			if r.size.x < 16.0 or r.size.y < 16.0:
				return
			var is_dis: bool = btn.disabled
			var is_hov: bool = btn.is_hovered() and not is_dis
			var is_prs: bool = btn.button_pressed and not is_dis
			var ac: Color = Color("#3A4960") if is_dis else (accent.lightened(0.24) if is_hov else accent)
			var fill_base: Color = Color(0.05, 0.08, 0.14, 0.88) if is_dis else (Color(0.09, 0.28, 0.34, 0.96) if is_hov else Color(0.06, 0.19, 0.25, 0.94))
			if is_prs:
				fill_base = fill_base.lightened(0.12)
			# Optional Track D painted engage button plate (manifest 3-slice 136/44/136/44 preserves 1:1 brass clasps)
			var plate: Texture2D = load_v21_texture_safe("cyber_engage_button_plate.png")
			if plate != null:
				var pmod: Color = Color(0.55, 0.58, 0.64, 0.62) if is_dis else (Color(1.16, 1.12, 1.04, 1.0) if is_hov else (Color(1.22, 1.15, 0.98, 1.0) if is_prs else Color(0.98, 0.98, 1.0, 0.98)))
				draw_nine_patch_plate_by_name(bg_node, "cyber_engage_button_plate.png", r.grow(-1.0), pmod)
				return

			var poly: PackedVector2Array = build_asymmetric_cyber_poly(r.grow(-1.0), 16.0, 5.0, 16.0, 5.0, false)
			var sh_poly: PackedVector2Array = PackedVector2Array()
			for p: Vector2 in poly:
				sh_poly.append(p + Vector2(0.0, 3.0))
			safe_draw_polygon(bg_node, sh_poly, Color(0.0, 0.0, 0.0, 0.62))
			safe_draw_polygon(bg_node, poly, fill_base)

			# Molten gold-cyan top ignition energy band
			var glow_band: PackedVector2Array = PackedVector2Array([
				Vector2(r.position.x + 17.0, r.position.y + 3.0),
				Vector2(r.end.x - 6.0, r.position.y + 3.0),
				Vector2(r.end.x - 3.0, r.position.y + 14.0),
				Vector2(r.position.x + 6.0, r.position.y + 14.0),
			])
			safe_draw_polygon(bg_node, glow_band, Color(ac.r, ac.g, ac.b, 0.24 if is_hov else 0.14))

			# Angled 45° hazard chevrons on left & right wings
			var chev_col: Color = Color(ac.r, ac.g, ac.b, 0.18 if is_dis else (0.48 if is_hov else 0.30))
			for ci: int in range(3):
				var lx: float = r.position.x + 12.0 + float(ci) * 8.0
				bg_node.draw_line(Vector2(lx, r.end.y - 6.0), Vector2(lx + 7.0, r.position.y + 8.0), chev_col, 2.2, true)
				var rx: float = r.end.x - 26.0 + float(ci) * 8.0
				bg_node.draw_line(Vector2(rx, r.end.y - 8.0), Vector2(rx + 7.0, r.position.y + 6.0), chev_col, 2.2, true)

			# Inner gunmetal bevel + 2.5px hand-inked outer contour + neon rim
			var inner_poly: PackedVector2Array = build_asymmetric_cyber_poly(r.grow(-3.5), 14.0, 3.5, 14.0, 3.5, false)
			var inner_loop: PackedVector2Array = inner_poly.duplicate()
			inner_loop.append(inner_poly[0])
			bg_node.draw_polyline(inner_loop, Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.38 if not is_dis else 0.12), 1.3, true)

			var outer_loop: PackedVector2Array = poly.duplicate()
			outer_loop.append(poly[0])
			bg_node.draw_polyline(outer_loop, COL_INK_OUTLINE, 3.6, true)
			bg_node.draw_polyline(outer_loop, ac, 2.2 if is_hov else 1.8, true)

			# Bottom electric cyan plasma rail
			if not is_dis:
				bg_node.draw_line(Vector2(r.position.x + 10.0, r.end.y - 2.0), Vector2(r.end.x - 18.0, r.end.y - 2.0), COL_CYBER_CYAN if is_hov else ac.lightened(0.25), 2.4, true)
		)
		btn.mouse_entered.connect(func() -> void: bg_node.queue_redraw())
		btn.mouse_exited.connect(func() -> void: bg_node.queue_redraw())
		btn.button_down.connect(func() -> void: bg_node.queue_redraw())
		btn.button_up.connect(func() -> void: bg_node.queue_redraw())
	bg_node.queue_redraw()


static func style_tab_button(btn: Button, active: bool, accent: Color = COL_CYBER_CYAN) -> void:
	if btn == null:
		return
	var bg: Color = Color(accent.r * 0.22 + 0.04, accent.g * 0.22 + 0.06, accent.b * 0.26 + 0.10, 0.92) if active else Color(0.04, 0.075, 0.145, 0.82)
	var bd: Color = accent.lightened(0.22) if active else Color(COL_GUNMETAL_BEVEL.r, COL_GUNMETAL_BEVEL.g, COL_GUNMETAL_BEVEL.b, 0.90)
	var sb_n: StyleBoxFlat = make_glass_card(bd, bg, 0.94, 6, 10, 5)
	if active:
		sb_n.border_width_left = 3
		sb_n.border_width_top = 2
		sb_n.border_width_bottom = 2
	var sb_h: StyleBoxFlat = make_glass_card(accent.lightened(0.30), bg.lightened(0.10), 0.98, 6, 10, 5)
	sb_h.border_width_left = 3
	var sb_dis: StyleBoxFlat = make_glass_card(Color("#253042"), Color(0.03, 0.05, 0.09, 0.72), 0.76, 6, 10, 5)
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_dis)
	btn.add_theme_font_override("font", get_tactical_font(active))
	var tc: Color = Color("#FFFDF5") if active else COL_TEXT_SECONDARY
	btn.add_theme_color_override("font_color", tc)
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_disabled_color", Color("#516075"))
	btn.add_theme_color_override("font_outline_color", COL_INK_OUTLINE)
	btn.add_theme_constant_override("outline_size", 2)


static func apply_specular_bar_styles(bar: ProgressBar, fill_col: Color, border_col: Color = COL_GUNMETAL_BEVEL) -> void:
	if bar == null:
		return
	var bg_sb: StyleBoxFlat = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.025, 0.045, 0.095, 0.94)
	bg_sb.border_color = border_col
	bg_sb.set_border_width_all(1)
	bg_sb.corner_detail = 1
	bg_sb.corner_radius_top_left = 5
	bg_sb.corner_radius_bottom_right = 5
	bg_sb.corner_radius_top_right = 1
	bg_sb.corner_radius_bottom_left = 1
	var fill_sb: StyleBoxFlat = StyleBoxFlat.new()
	fill_sb.bg_color = fill_col
	fill_sb.border_color = fill_col.lightened(0.38)
	fill_sb.border_width_top = 2
	fill_sb.border_width_bottom = 1
	fill_sb.corner_detail = 1
	fill_sb.corner_radius_top_left = 4
	fill_sb.corner_radius_bottom_right = 4
	fill_sb.corner_radius_top_right = 1
	fill_sb.corner_radius_bottom_left = 1
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)


# ============================================================================
# SAFE POLYGON TRIANGULATION & ASYMMETRIC CYBER ARMOR PLATE RENDERER
# ============================================================================

## Safely draws a filled polygon with deduplication, area validation, and triangulation guard
## so Metal/Vulkan never logs "Invalid polygon data, triangulation failed.".
static func safe_draw_polygon(
	canvas: CanvasItem,
	pts: PackedVector2Array,
	color: Color
) -> bool:
	return safe_draw_polygon_colors(canvas, pts, PackedColorArray([color]))


static func safe_draw_polygon_colors(
	canvas: CanvasItem,
	pts: PackedVector2Array,
	colors: PackedColorArray
) -> bool:
	if canvas == null or pts.size() < 3 or colors.is_empty():
		return false
	var clean: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in pts:
		if not is_finite(pt.x) or not is_finite(pt.y):
			continue
		if clean.is_empty() or clean[clean.size() - 1].distance_squared_to(pt) >= 0.25:
			clean.append(pt)
	while clean.size() >= 2 and clean[0].distance_squared_to(clean[clean.size() - 1]) < 0.25:
		clean.remove_at(clean.size() - 1)
	if clean.size() < 3:
		return false
	var area2: float = 0.0
	for i: int in range(clean.size()):
		var a: Vector2 = clean[i]
		var b: Vector2 = clean[(i + 1) % clean.size()]
		area2 += a.x * b.y - b.x * a.y
	if absf(area2) < 2.0:
		return false
	var base_col: Color = colors[0]
	var tris: PackedInt32Array = Geometry2D.triangulate_polygon(clean)
	if not tris.is_empty():
		if colors.size() == clean.size():
			canvas.draw_polygon(clean, colors)
		else:
			canvas.draw_colored_polygon(clean, base_col)
		return true
	# Fallback for self-intersecting polygons: triangle fan from centroid, then polyline
	var centroid: Vector2 = Vector2.ZERO
	for p: Vector2 in clean:
		centroid += p
	centroid /= float(clean.size())
	var drew_fan: bool = false
	for i: int in range(clean.size()):
		var tri: PackedVector2Array = PackedVector2Array([centroid, clean[i], clean[(i + 1) % clean.size()]])
		var ta2: float = (tri[1].x - tri[0].x) * (tri[2].y - tri[0].y) - (tri[2].x - tri[0].x) * (tri[1].y - tri[0].y)
		if absf(ta2) >= 2.0 and not Geometry2D.triangulate_polygon(tri).is_empty():
			canvas.draw_colored_polygon(tri, base_col)
			drew_fan = true
	if not drew_fan:
		var closed: PackedVector2Array = clean.duplicate()
		closed.append(clean[0])
		canvas.draw_polyline(closed, base_col, 2.0, true)
	return drew_fan


## Builds a guaranteed-triangulable asymmetric 45° cut-corner cyberpunk polygon silhouette
## with optional stepped tech notch on the top edge.
static func build_asymmetric_cyber_poly(
	rect: Rect2,
	cut_tl: float = 18.0,
	cut_tr: float = 5.0,
	cut_br: float = 22.0,
	cut_bl: float = 5.0,
	top_notch: bool = false
) -> PackedVector2Array:
	var w: float = rect.size.x
	var h: float = rect.size.y
	var max_c: float = minf(w, h) * 0.32
	var tl: float = clampf(cut_tl, 2.0, max_c)
	var tr: float = clampf(cut_tr, 2.0, max_c)
	var br: float = clampf(cut_br, 2.0, max_c)
	var bl: float = clampf(cut_bl, 2.0, max_c)
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = rect.end.x
	var y1: float = rect.end.y
	var pts: PackedVector2Array = PackedVector2Array()
	pts.append(Vector2(x0 + tl, y0))
	if top_notch and w >= 200.0 and h >= 72.0:
		var n0: float = x0 + tl + (w - tl - tr) * 0.56
		var n1: float = minf(x1 - tr - 18.0, n0 + clampf(w * 0.16, 26.0, 74.0))
		if n1 > n0 + 14.0:
			pts.append(Vector2(n0, y0))
			pts.append(Vector2(n0 + 5.0, y0 + 4.0))
			pts.append(Vector2(n1 - 5.0, y0 + 4.0))
			pts.append(Vector2(n1, y0))
	pts.append(Vector2(x1 - tr, y0))
	pts.append(Vector2(x1, y0 + tr))
	pts.append(Vector2(x1, y1 - br))
	pts.append(Vector2(x1 - br, y1))
	pts.append(Vector2(x0 + bl, y1))
	pts.append(Vector2(x0, y1 - bl))
	pts.append(Vector2(x0, y0 + tl))
	return pts


## Draws a flagship Cosmic × Hard-Tech × Cyberpunk × Hand-Inked Armor Plate:
## - Asymmetric 45° cut-corner silhouette + stepped top tech notch
## - Translucent deep-nebula glass (alpha 0.68..0.76) so painted backdrops shine through
## - Radial cosmic violet/cyan corner glow + concentric celestial astrolabe arcs + star crosshairs
## - 45° cyberpunk hazard chevron ticks (///) in the top trim
## - 1.5px gunmetal inner bevel (#2B3B55) + 2.5px hand-inked pitch-black contour (#05070D)
## - Glowing neon edge conduit bars along primary chamfers + optional Track D painted plate overlay
static func draw_cyber_armor_plate(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_CYBER_CYAN,
	bg_alpha: float = 0.72,
	cut_tl: float = 18.0,
	cut_br: float = 22.0,
	show_astrolabe: bool = true,
	show_chevrons: bool = true,
	plate_tex_rel: String = "",
	anim_t: float = 0.0
) -> void:
	if canvas == null or rect.size.x < 12.0 or rect.size.y < 12.0:
		return
	var r: Rect2 = rect.grow(-1.0)
	var tl: float = minf(cut_tl, minf(r.size.x, r.size.y) * 0.28)
	var br: float = minf(cut_br, minf(r.size.x, r.size.y) * 0.30)
	var tr: float = clampf(tl * 0.34, 3.0, 8.0)
	var bl: float = clampf(br * 0.30, 3.0, 8.0)
	var use_notch: bool = (r.size.x >= 220.0 and r.size.y >= 80.0)
	var poly: PackedVector2Array = build_asymmetric_cyber_poly(r, tl, tr, br, bl, use_notch)

	# 1. Grounded drop shadow
	var sh_poly: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in poly:
		sh_poly.append(p + Vector2(0.0, 4.0))
	safe_draw_polygon(canvas, sh_poly, Color(0.0, 0.0, 0.0, 0.54))

	# 2. Translucent deep-nebula glass core
	var glass_col: Color = Color(COL_NEBULA_GLASS.r, COL_NEBULA_GLASS.g, COL_NEBULA_GLASS.b, clampf(bg_alpha, 0.54, 0.92))
	safe_draw_polygon(canvas, poly, glass_col)

	# 3. Optional Track D painted plate texture overlay (manifest-calibrated 9-patch preserves 1:1 end-caps)
	if plate_tex_rel != "":
		draw_nine_patch_plate_by_name(canvas, plate_tex_rel, r.grow(-2.0), Color(1.0, 1.0, 1.0, 0.46))

	# 4. Cosmic nebula corner glow & upper glass catchlight
	var cx_tl: Vector2 = Vector2(r.position.x + minf(r.size.x * 0.28, 96.0), r.position.y + minf(r.size.y * 0.25, 68.0))
	var cx_br: Vector2 = Vector2(r.end.x - minf(r.size.x * 0.24, 88.0), r.end.y - minf(r.size.y * 0.24, 68.0))
	var glow_r: float = clampf(minf(r.size.x, r.size.y) * 0.42, 18.0, 110.0)
	canvas.draw_circle(cx_tl, glow_r, Color(accent.r, accent.g, accent.b, 0.065))
	canvas.draw_circle(cx_br, glow_r * 0.92, Color(COL_COSMIC_VIOLET.r, COL_COSMIC_VIOLET.g, COL_COSMIC_VIOLET.b, 0.072))

	var band_h: float = clampf(r.size.y * 0.14, 6.0, 22.0)
	if band_h > tr + 2.0 and r.size.x > tl + tr + 16.0:
		var sheen: PackedVector2Array = PackedVector2Array([
			Vector2(r.position.x + tl + 1.0, r.position.y + 2.0),
			Vector2(r.end.x - tr - 1.0, r.position.y + 2.0),
			Vector2(r.end.x - 2.0, r.position.y + tr + 1.0),
			Vector2(r.end.x - 2.0, r.position.y + band_h),
			Vector2(r.position.x + 2.0, r.position.y + band_h),
			Vector2(r.position.x + 2.0, r.position.y + tl + 1.0),
		])
		safe_draw_polygon(canvas, sheen, Color(accent.r * 0.35 + 0.12, accent.g * 0.42 + 0.16, accent.b * 0.52 + 0.24, 0.085))

	# 5. Faint celestial astrolabe arcs & star-coordinate crosshairs (+)
	if show_astrolabe and r.size.x >= 120.0 and r.size.y >= 88.0:
		var astro_c: Vector2 = Vector2(r.end.x - minf(r.size.x * 0.22, 74.0), r.position.y + minf(r.size.y * 0.30, 82.0))
		var ar1: float = clampf(minf(r.size.x, r.size.y) * 0.34, 24.0, 74.0)
		var ar2: float = ar1 * 0.68
		canvas.draw_arc(astro_c, ar1, PI * 0.55 + anim_t * 0.08, PI * 1.42 + anim_t * 0.08, 28, Color(COL_ENTROPY_GOLD.r, COL_ENTROPY_GOLD.g, COL_ENTROPY_GOLD.b, 0.09), 1.2, true)
		canvas.draw_arc(astro_c, ar2, PI * 0.72 - anim_t * 0.12, PI * 1.65 - anim_t * 0.12, 22, Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.10), 1.1, true)
		# Subtle star-coordinate micro-crosshairs
		var star_pts: Array[Vector2] = [
			Vector2(r.position.x + 12.0, r.end.y - 14.0),
			Vector2(r.end.x - 14.0, r.position.y + 12.0),
		]
		for sp: Vector2 in star_pts:
			canvas.draw_line(sp + Vector2(-3.5, 0.0), sp + Vector2(3.5, 0.0), Color(COL_CYAN_BRIGHT.r, COL_CYAN_BRIGHT.g, COL_CYAN_BRIGHT.b, 0.28), 1.0)
			canvas.draw_line(sp + Vector2(0.0, -3.5), sp + Vector2(0.0, 3.5), Color(COL_CYAN_BRIGHT.r, COL_CYAN_BRIGHT.g, COL_CYAN_BRIGHT.b, 0.28), 1.0)

	# 6. 45° cyberpunk hazard chevron ticks (///) along top-right trim
	if show_chevrons and r.size.x >= 160.0 and r.size.y >= 34.0:
		var ch_col: Color = Color(accent.r, accent.g, accent.b, 0.26)
		var start_x: float = r.end.x - tr - 38.0
		for ci: int in range(4):
			var cx: float = start_x + float(ci) * 7.5
			canvas.draw_line(Vector2(cx, r.position.y + 10.0), Vector2(cx + 5.0, r.position.y + 3.5), ch_col, 1.8, true)

	# 7. 1.5px gunmetal inner bevel (#2B3B55)
	var inner_poly: PackedVector2Array = build_asymmetric_cyber_poly(r.grow(-3.2), maxf(2.0, tl - 2.2), maxf(2.0, tr - 1.0), maxf(2.0, br - 2.2), maxf(2.0, bl - 1.0), false)
	var inner_loop: PackedVector2Array = inner_poly.duplicate()
	inner_loop.append(inner_poly[0])
	canvas.draw_polyline(inner_loop, Color(COL_GUNMETAL_BEVEL.r, COL_GUNMETAL_BEVEL.g, COL_GUNMETAL_BEVEL.b, 0.88), 1.5, true)

	# 8. 2.5px hand-inked pitch-black outer contour (#05070D) + crisp metallic rim
	var outer_loop: PackedVector2Array = poly.duplicate()
	outer_loop.append(poly[0])
	canvas.draw_polyline(outer_loop, COL_INK_OUTLINE, 3.4, true)
	canvas.draw_polyline(outer_loop, Color(accent.r, accent.g, accent.b, 0.62), 1.5, true)

	# 9. Glowing neon edge conduit bars along primary TL & BR chamfers
	var neon_hi: Color = accent.lerp(Color.WHITE, 0.35)
	var arm_h: float = clampf(r.size.x * 0.22, 16.0, 62.0)
	var arm_v: float = clampf(r.size.y * 0.16, 12.0, 38.0)
	# Top-left neon conduit
	canvas.draw_line(Vector2(r.position.x, r.position.y + tl + arm_v), Vector2(r.position.x, r.position.y + tl), Color(accent.r, accent.g, accent.b, 0.45), 4.0, true)
	canvas.draw_line(Vector2(r.position.x, r.position.y + tl), Vector2(r.position.x + tl, r.position.y), Color(accent.r, accent.g, accent.b, 0.48), 4.5, true)
	canvas.draw_line(Vector2(r.position.x + tl, r.position.y), Vector2(r.position.x + tl + arm_h, r.position.y), Color(accent.r, accent.g, accent.b, 0.45), 4.0, true)
	canvas.draw_line(Vector2(r.position.x, r.position.y + tl + arm_v), Vector2(r.position.x, r.position.y + tl), neon_hi, 2.0, true)
	canvas.draw_line(Vector2(r.position.x, r.position.y + tl), Vector2(r.position.x + tl, r.position.y), neon_hi, 2.4, true)
	canvas.draw_line(Vector2(r.position.x + tl, r.position.y), Vector2(r.position.x + tl + arm_h, r.position.y), neon_hi, 2.0, true)
	# Bottom-right neon conduit (secondary cosmic gold/cyan counterpoint)
	var br_col: Color = COL_ENTROPY_GOLD if accent.is_equal_approx(COL_CYBER_CYAN) else COL_CYBER_CYAN
	var br_hi: Color = br_col.lerp(Color.WHITE, 0.32)
	canvas.draw_line(Vector2(r.end.x - br - arm_h * 0.72, r.end.y), Vector2(r.end.x - br, r.end.y), Color(br_col.r, br_col.g, br_col.b, 0.42), 4.0, true)
	canvas.draw_line(Vector2(r.end.x - br, r.end.y), Vector2(r.end.x, r.end.y - br), Color(br_col.r, br_col.g, br_col.b, 0.45), 4.5, true)
	canvas.draw_line(Vector2(r.end.x, r.end.y - br), Vector2(r.end.x, r.end.y - br - arm_v * 0.72), Color(br_col.r, br_col.g, br_col.b, 0.42), 4.0, true)
	canvas.draw_line(Vector2(r.end.x - br - arm_h * 0.72, r.end.y), Vector2(r.end.x - br, r.end.y), br_hi, 1.8, true)
	canvas.draw_line(Vector2(r.end.x - br, r.end.y), Vector2(r.end.x, r.end.y - br), br_hi, 2.2, true)
	canvas.draw_line(Vector2(r.end.x, r.end.y - br), Vector2(r.end.x, r.end.y - br - arm_v * 0.72), br_hi, 1.8, true)


## Legacy-compatible chamfered frame helper upgraded to v2.1 hand-inked cosmic-cyberpunk style.
static func draw_chamfered_frame(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_CYBER_CYAN,
	bg: Color = Color(0.032, 0.056, 0.115, 0.86),
	chamfer: float = 10.0,
	show_rivets: bool = true,
	show_scanlines: bool = false,
	anim_t: float = 0.0
) -> void:
	if rect.size.x < 6.0 or rect.size.y < 6.0:
		return
	var c: float = minf(chamfer, minf(rect.size.x, rect.size.y) * 0.28)
	var tr_c: float = maxf(2.0, c * 0.40)
	var poly: PackedVector2Array = build_asymmetric_cyber_poly(rect, c, tr_c, c, tr_c, false)
	var shadow_poly: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in poly:
		shadow_poly.append(pt + Vector2(0.0, 2.5))
	safe_draw_polygon(canvas, shadow_poly, Color(0.0, 0.0, 0.0, 0.50))
	safe_draw_polygon(canvas, poly, bg)

	var top_band_h: float = clampf(rect.size.y * 0.22, 4.0, 22.0)
	if top_band_h > c + 1.5:
		var sheen_poly: PackedVector2Array = PackedVector2Array([
			Vector2(rect.position.x + c, rect.position.y + 1.0),
			Vector2(rect.end.x - tr_c, rect.position.y + 1.0),
			Vector2(rect.end.x - 1.0, rect.position.y + tr_c),
			Vector2(rect.end.x - 1.0, rect.position.y + top_band_h),
			Vector2(rect.position.x + 1.0, rect.position.y + top_band_h),
			Vector2(rect.position.x + 1.0, rect.position.y + c),
		])
		safe_draw_polygon(canvas, sheen_poly, Color(accent.r * 0.30 + 0.12, accent.g * 0.34 + 0.16, accent.b * 0.42 + 0.22, 0.11))

	if show_scanlines and rect.size.y >= 32.0:
		var step: float = 5.0
		var phase_y: float = fmod(anim_t * 14.0, step)
		var sy: float = rect.position.y + c + phase_y
		while sy < rect.end.y - c:
			canvas.draw_line(Vector2(rect.position.x + 3.0, sy), Vector2(rect.end.x - 3.0, sy), Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.045), 1.0)
			sy += step

	var outline: PackedVector2Array = poly.duplicate()
	outline.append(poly[0])
	canvas.draw_polyline(outline, COL_INK_OUTLINE, 3.0, true)
	canvas.draw_polyline(outline, Color(accent.r, accent.g, accent.b, 0.86), 1.6, true)

	var b_len: float = clampf(c * 1.45, 6.0, 18.0)
	var b_col: Color = accent.lerp(Color.WHITE, 0.34)
	canvas.draw_line(Vector2(rect.position.x + c, rect.position.y), Vector2(rect.position.x + c + b_len, rect.position.y), b_col, 2.2, true)
	canvas.draw_line(Vector2(rect.position.x, rect.position.y + c), Vector2(rect.position.x + c, rect.position.y), b_col, 2.2, true)
	canvas.draw_line(Vector2(rect.end.x - c, rect.end.y), Vector2(rect.end.x, rect.end.y - c), b_col, 2.0, true)

	if show_rivets:
		var r_off: float = c + 4.5
		if rect.size.x > r_off * 2.4 and rect.size.y > 24.0:
			canvas.draw_circle(Vector2(rect.position.x + r_off, rect.position.y + 4.5), 1.3, COL_CYAN_BRIGHT)
			canvas.draw_circle(Vector2(rect.end.x - r_off, rect.end.y - 4.5), 1.3, COL_GOLD_BRIGHT)


# ============================================================================
# BESPOKE COSMIC-CYBERPUNK WIDGET RENDERERS (BARS, HOLO PEDESTAL, HEX REACTOR)
# ============================================================================

## Draws a slanted segmented cyber-armor HP + Shield bar with specular highlight and ink border.
static func draw_segmented_cyber_bar(
	canvas: CanvasItem,
	rect: Rect2,
	hp_ratio: float,
	fill_col: Color = Color("#FF3B6B"),
	shield_ratio: float = 0.0,
	segments: int = 12,
	skew: float = 5.0
) -> void:
	if canvas == null or rect.size.x < 16.0 or rect.size.y < 6.0:
		return
	var sk: float = clampf(skew, 0.0, rect.size.y * 0.45)
	var bg_poly: PackedVector2Array = PackedVector2Array([
		Vector2(rect.position.x + sk, rect.position.y),
		Vector2(rect.end.x, rect.position.y),
		Vector2(rect.end.x - sk, rect.end.y),
		Vector2(rect.position.x, rect.end.y),
	])
	safe_draw_polygon(canvas, bg_poly, Color(0.025, 0.042, 0.088, 0.94))

	var seg_n: int = maxi(4, segments)
	var gap: float = 2.0
	var inner_w: float = maxf(8.0, rect.size.x - sk - 4.0)
	var seg_w: float = (inner_w - gap * float(seg_n - 1)) / float(seg_n)
	var hp_c: float = clampf(hp_ratio, 0.0, 1.0)
	var sh_c: float = clampf(shield_ratio, 0.0, 1.0)
	for i: int in range(seg_n):
		var u0: float = float(i) / float(seg_n)
		var u1: float = float(i + 1) / float(seg_n)
		var sx: float = rect.position.x + 2.0 + float(i) * (seg_w + gap)
		var spoly: PackedVector2Array = PackedVector2Array([
			Vector2(sx + sk, rect.position.y + 2.0),
			Vector2(sx + sk + seg_w, rect.position.y + 2.0),
			Vector2(sx + seg_w, rect.end.y - 2.0),
			Vector2(sx, rect.end.y - 2.0),
		])
		if hp_c >= u1:
			safe_draw_polygon(canvas, spoly, fill_col)
			canvas.draw_line(spoly[0], spoly[1], fill_col.lightened(0.42), 1.4, true)
		elif hp_c > u0:
			var frac: float = (hp_c - u0) / (u1 - u0)
			var ppoly: PackedVector2Array = PackedVector2Array([
				Vector2(sx + sk, rect.position.y + 2.0),
				Vector2(sx + sk + seg_w * frac, rect.position.y + 2.0),
				Vector2(sx + seg_w * frac, rect.end.y - 2.0),
				Vector2(sx, rect.end.y - 2.0),
			])
			safe_draw_polygon(canvas, spoly, Color(0.08, 0.12, 0.20, 0.65))
			safe_draw_polygon(canvas, ppoly, fill_col)
		else:
			safe_draw_polygon(canvas, spoly, Color(0.08, 0.12, 0.20, 0.62))
		# Optional cyan energy shield overlay strip along bottom edge
		if sh_c > u0:
			var sh_col: Color = COL_CYBER_CYAN.lerp(Color.WHITE, 0.20)
			canvas.draw_line(spoly[3] + Vector2(0.0, -1.0), spoly[2] + Vector2(0.0, -1.0), sh_col, 2.2, true)

	var loop: PackedVector2Array = bg_poly.duplicate()
	loop.append(bg_poly[0])
	canvas.draw_polyline(loop, COL_INK_OUTLINE, 2.6, true)
	canvas.draw_polyline(loop, Color(COL_GUNMETAL_BEVEL.r, COL_GUNMETAL_BEVEL.g, COL_GUNMETAL_BEVEL.b, 0.90), 1.2, true)


## Draws a glowing cosmic-cyberpunk holographic emitter pedestal & target reticle brackets
## for the PreBattleLoadoutUI live Boss/Enemy holographic scanner stage.
static func draw_holo_emitter_pedestal(
	canvas: CanvasItem,
	stage_rect: Rect2,
	accent: Color = COL_CYBER_CYAN,
	threat_col: Color = COL_CYBER_MAGENTA,
	anim_t: float = 0.0
) -> void:
	if canvas == null or stage_rect.size.x < 40.0 or stage_rect.size.y < 40.0:
		return
	var w: float = stage_rect.size.x
	var h: float = stage_rect.size.y
	var cx: float = stage_rect.position.x + w * 0.5
	var ped_y: float = stage_rect.end.y - 26.0
	var rx: float = minf(w * 0.42, 132.0)
	var ry: float = clampf(rx * 0.22, 14.0, 26.0)
	var pulse: float = 0.72 + 0.28 * sin(anim_t * 3.4)

	# Deep holographic projection cone rising from emitter pedestal
	var beam_poly: PackedVector2Array = PackedVector2Array([
		Vector2(cx - rx * 0.86, ped_y),
		Vector2(cx + rx * 0.86, ped_y),
		Vector2(cx + rx * 1.06, stage_rect.position.y + 10.0),
		Vector2(cx - rx * 1.06, stage_rect.position.y + 10.0),
	])
	safe_draw_polygon(canvas, beam_poly, Color(accent.r, accent.g, accent.b, 0.055 * pulse))
	var inner_beam: PackedVector2Array = PackedVector2Array([
		Vector2(cx - rx * 0.48, ped_y),
		Vector2(cx + rx * 0.48, ped_y),
		Vector2(cx + rx * 0.64, stage_rect.position.y + 18.0),
		Vector2(cx - rx * 0.64, stage_rect.position.y + 18.0),
	])
	safe_draw_polygon(canvas, inner_beam, Color(threat_col.r, threat_col.g, threat_col.b, 0.045 * pulse))

	# Subtle holographic horizontal scanlines inside projection stage
	var sy: float = stage_rect.position.y + 8.0 + fmod(anim_t * 18.0, 6.0)
	while sy < ped_y:
		canvas.draw_line(
			Vector2(stage_rect.position.x + 12.0, sy),
			Vector2(stage_rect.end.x - 12.0, sy),
			Color(accent.r, accent.g, accent.b, 0.045),
			1.0
		)
		sy += 6.0

	# Sweeping scanner beam bar
	var scan_u: float = 0.5 + 0.46 * sin(anim_t * 1.9)
	var scan_y: float = lerpf(stage_rect.position.y + 18.0, ped_y - 10.0, scan_u)
	canvas.draw_line(
		Vector2(cx - rx * 0.92, scan_y),
		Vector2(cx + rx * 0.92, scan_y),
		Color(accent.r, accent.g, accent.b, 0.34),
		1.6,
		true
	)

	# Optional Track D painted holo pedestal ring plate (strict 2:1 aspect, anchor center at y=57.8%)
	var ped_tex: Texture2D = load_v21_texture_safe("cyber_holo_pedestal_ring.png")
	if ped_tex != null:
		var tex_w: float = clampf(rx * 2.0 / 0.56, 150.0, stage_rect.size.x * 1.06)
		var tex_h: float = tex_w * 0.50
		var dst_y: float = minf(ped_y - tex_h * 0.578, stage_rect.end.y - tex_h)
		canvas.draw_texture_rect(
			ped_tex,
			Rect2(cx - tex_w * 0.5, dst_y, tex_w, tex_h),
			false,
			Color(1.0, 1.0, 1.0, 0.90)
		)

	# Concentric glowing neon cyan/magenta scanner ellipses
	var segs: int = 44
	for ring_i: int in range(3):
		var scale_f: float = 1.0 - float(ring_i) * 0.24
		var rpts: PackedVector2Array = PackedVector2Array()
		for si: int in range(segs + 1):
			var a: float = float(si) * TAU / float(segs)
			rpts.append(Vector2(cx + cos(a) * rx * scale_f, ped_y + sin(a) * ry * scale_f))
		if ring_i == 0:
			safe_draw_polygon(canvas, rpts, Color(0.03, 0.07, 0.14, 0.72))
		var rcol: Color = accent if ring_i != 1 else threat_col
		canvas.draw_polyline(rpts, Color(rcol.r, rcol.g, rcol.b, (0.78 if ring_i == 0 else 0.56) * pulse), 2.0 if ring_i == 0 else 1.4, true)

	# Rotating tick notches on outer emitter ring
	for ti: int in range(12):
		var a: float = float(ti) * TAU / 12.0 + anim_t * 0.45
		var p0: Vector2 = Vector2(cx + cos(a) * rx * 0.90, ped_y + sin(a) * ry * 0.90)
		var p1: Vector2 = Vector2(cx + cos(a) * rx * 1.08, ped_y + sin(a) * ry * 1.08)
		canvas.draw_line(p0, p1, Color(COL_ENTROPY_GOLD.r, COL_ENTROPY_GOLD.g, COL_ENTROPY_GOLD.b, 0.65), 1.6, true)

	# Four target-lock reticle corner brackets framing the projected boss silhouette
	var pad_x: float = 14.0
	var pad_y: float = 10.0
	var b_arm: float = 16.0
	var rc: Color = Color(accent.r, accent.g, accent.b, 0.72)
	var x0: float = stage_rect.position.x + pad_x
	var x1: float = stage_rect.end.x - pad_x
	var y0: float = stage_rect.position.y + pad_y
	var y1: float = ped_y - 4.0
	canvas.draw_line(Vector2(x0, y0 + b_arm), Vector2(x0, y0), rc, 2.0)
	canvas.draw_line(Vector2(x0, y0), Vector2(x0 + b_arm, y0), rc, 2.0)
	canvas.draw_line(Vector2(x1 - b_arm, y0), Vector2(x1, y0), rc, 2.0)
	canvas.draw_line(Vector2(x1, y0), Vector2(x1, y0 + b_arm), rc, 2.0)
	canvas.draw_line(Vector2(x0, y1 - b_arm), Vector2(x0, y1), rc, 2.0)
	canvas.draw_line(Vector2(x0, y1), Vector2(x0 + b_arm, y1), rc, 2.0)
	canvas.draw_line(Vector2(x1 - b_arm, y1), Vector2(x1, y1), rc, 2.0)
	canvas.draw_line(Vector2(x1, y1), Vector2(x1, y1 - b_arm), rc, 2.0)


## Draws a sculptural Hexagonal Glowing Reactor Socket for the PreBattle Triad Reactor Matrix.
static func draw_hex_reactor_socket(
	canvas: CanvasItem,
	center: Vector2,
	radius: float,
	elem_id: String,
	active: bool = true,
	is_counter: bool = false,
	slot_idx: int = -1,
	anim_t: float = 0.0
) -> void:
	if canvas == null or radius < 10.0:
		return
	var col: Color = UiTheme.element_color(elem_id) if elem_id != "" else COL_GUNMETAL_BEVEL
	var pulse: float = 0.72 + 0.28 * sin(anim_t * 3.8 + float(maxi(0, slot_idx)) * 1.4)

	var hex_outer: PackedVector2Array = PackedVector2Array()
	var hex_inner: PackedVector2Array = PackedVector2Array()
	for i: int in range(6):
		var a: float = float(i) * TAU / 6.0 - PI * 0.5
		hex_outer.append(center + Vector2(cos(a), sin(a)) * radius)
		hex_inner.append(center + Vector2(cos(a), sin(a)) * (radius * 0.80))

	# Outer atmospheric energy halo
	if active and elem_id != "":
		canvas.draw_circle(center, radius * (1.18 + 0.05 * pulse), Color(col.r, col.g, col.b, 0.16 * pulse))
		if is_counter:
			canvas.draw_arc(center, radius * 1.12, anim_t * 1.2, anim_t * 1.2 + TAU * 0.72, 32, Color(COL_ENTROPY_GOLD.r, COL_ENTROPY_GOLD.g, COL_ENTROPY_GOLD.b, 0.82 * pulse), 2.2, true)

	# Hex dark-titanium socket body
	safe_draw_polygon(canvas, hex_outer, Color(0.035, 0.058, 0.115, 0.94))
	if active and elem_id != "":
		safe_draw_polygon(canvas, hex_inner, Color(col.r * 0.24, col.g * 0.24, col.b * 0.28, 0.92))
	else:
		safe_draw_polygon(canvas, hex_inner, Color(0.05, 0.07, 0.12, 0.78))

	# Optional Track D painted hex socket plate (strict 1:1 aspect; circular recess r=24.2%, safe square 34.4%)
	var hex_tex: Texture2D = load_v21_texture_safe("cyber_element_hex_socket.png")
	if hex_tex != null:
		var hsz: float = radius * 2.26
		canvas.draw_texture_rect(
			hex_tex,
			Rect2(center - Vector2(hsz * 0.5, hsz * 0.5), Vector2(hsz, hsz)),
			false,
			col.lerp(Color.WHITE, 0.62) if (active and elem_id != "") else Color(0.55, 0.60, 0.70, 0.78)
		)
		# Soft elemental glow inside the circular recess cavity
		if active and elem_id != "":
			canvas.draw_circle(center, hsz * 0.22, Color(col.r, col.g, col.b, 0.22 * pulse))
	else:
		# Hand-inked outer hex border + glowing neon inner ring (procedural fallback)
		var loop_o: PackedVector2Array = hex_outer.duplicate()
		loop_o.append(hex_outer[0])
		canvas.draw_polyline(loop_o, COL_INK_OUTLINE, 3.6, true)
		canvas.draw_polyline(loop_o, col.lerp(Color.WHITE, 0.26) if active else COL_GUNMETAL_BEVEL, 2.2 if active else 1.4, true)

		var loop_i: PackedVector2Array = hex_inner.duplicate()
		loop_i.append(hex_inner[0])
		canvas.draw_polyline(loop_i, Color(col.r, col.g, col.b, 0.62 if active else 0.22), 1.3, true)

	# Elemental icon emblem strictly inside the circular recess safe square (34.4% of hex_tex)
	if elem_id != "":
		var tex: Texture2D = ArtRegistry.get_element_icon(elem_id)
		if tex != null:
			var isz: float = (radius * 2.26 * 0.36) if hex_tex != null else (radius * 0.92)
			canvas.draw_texture_rect(tex, Rect2(center - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false, Color(1.12, 1.12, 1.12, 1.0) if active else Color(0.5, 0.55, 0.65, 0.6))
		else:
			canvas.draw_circle(center, radius * 0.28, col)


## Draws a brushed-titanium + cosmic-cyberpunk astrolabe backdrop when a painted backdrop
## texture is not present (ensures zero flat solid ColorRect backgrounds).
static func draw_holo_astrolabe_bg(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_CYBER_CYAN,
	anim_t: float = 0.0
) -> void:
	var w: float = rect.size.x
	var h: float = rect.size.y
	var c: Vector2 = rect.position + rect.size * 0.5

	canvas.draw_rect(rect, COL_OBSIDIAN_DEEP)

	# Deep cosmic nebula bands (midnight indigo -> dark navy -> obsidian)
	var bands: int = 12
	for i: int in range(bands):
		var u0: float = float(i) / float(bands)
		var u1: float = float(i + 1) / float(bands)
		var mid_glow: float = 1.0 - absf((u0 + u1) * 0.5 - 0.44) * 1.45
		var t: float = clampf(mid_glow, 0.0, 1.0)
		var bc: Color = Color(
			lerpf(0.020, 0.048, t),
			lerpf(0.032, 0.072, t),
			lerpf(0.072, 0.148, t),
			1.0
		)
		canvas.draw_rect(Rect2(rect.position.x, rect.position.y + h * u0, w, h * (u1 - u0) + 1.0), bc)

	# Nebula violet & cyber-cyan atmospheric glows
	canvas.draw_circle(Vector2(rect.position.x + w * 0.20, rect.position.y + h * 0.28), minf(w, h) * 0.36, Color(COL_COSMIC_VIOLET.r, COL_COSMIC_VIOLET.g, COL_COSMIC_VIOLET.b, 0.055))
	canvas.draw_circle(Vector2(rect.position.x + w * 0.80, rect.position.y + h * 0.70), minf(w, h) * 0.34, Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.055))

	# Tactical holographic star-coordinate grid
	var grid_col: Color = Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.046)
	var step_x: float = 64.0
	var gx: float = fmod(rect.position.x, step_x)
	while gx < w:
		canvas.draw_line(Vector2(rect.position.x + gx, rect.position.y), Vector2(rect.position.x + gx, rect.end.y), grid_col, 1.0)
		gx += step_x
	var gy: float = 0.0
	while gy < h:
		canvas.draw_line(Vector2(rect.position.x, rect.position.y + gy), Vector2(rect.end.x, rect.position.y + gy), grid_col, 1.0)
		gy += step_x

	# Holographic celestial astrolabe rings
	var r_outer: float = minf(w, h) * 0.44
	var r_mid: float = r_outer * 0.72
	var r_inner: float = r_outer * 0.42
	canvas.draw_circle(c, r_outer * 0.82, Color(COL_COSMIC_VIOLET.r, COL_COSMIC_VIOLET.g, COL_COSMIC_VIOLET.b, 0.036))
	canvas.draw_arc(c, r_outer, 0.0, TAU, 72, Color(accent.r, accent.g, accent.b, 0.16), 1.4, true)
	canvas.draw_arc(c, r_mid, anim_t * 0.12, anim_t * 0.12 + TAU * 0.78, 56, Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.22), 1.6, true)
	canvas.draw_arc(c, r_inner, -anim_t * 0.22, -anim_t * 0.22 + TAU * 0.64, 42, Color(COL_ENTROPY_GOLD.r, COL_ENTROPY_GOLD.g, COL_ENTROPY_GOLD.b, 0.24), 1.8, true)

	for ti: int in range(24):
		var a: float = float(ti) * TAU / 24.0 + anim_t * 0.04
		var major: bool = (ti % 3 == 0)
		var p0: Vector2 = c + Vector2(cos(a), sin(a)) * (r_outer - (12.0 if major else 5.0))
		var p1: Vector2 = c + Vector2(cos(a), sin(a)) * (r_outer + (4.0 if major else 1.0))
		canvas.draw_line(p0, p1, Color(accent.r, accent.g, accent.b, 0.30 if major else 0.14), 1.6 if major else 1.0, true)

	# Corner framing cyber brackets
	var corner_c: Color = Color(COL_CYBER_CYAN.r, COL_CYBER_CYAN.g, COL_CYBER_CYAN.b, 0.38)
	canvas.draw_line(rect.position + Vector2(20.0, 20.0), rect.position + Vector2(112.0, 20.0), corner_c, 1.6)
	canvas.draw_line(rect.position + Vector2(20.0, 20.0), rect.position + Vector2(20.0, 76.0), corner_c, 1.6)
	canvas.draw_line(Vector2(rect.end.x - 112.0, rect.position.y + 20.0), Vector2(rect.end.x - 20.0, rect.position.y + 20.0), corner_c, 1.6)
	canvas.draw_line(Vector2(rect.end.x - 20.0, rect.position.y + 20.0), Vector2(rect.end.x - 20.0, rect.position.y + 76.0), corner_c, 1.6)


## Draws an ornate crystalline cost gem (pulsing golden-violet Overcap halo for 11-14 EP cards).
static func draw_cost_orb(
	canvas: CanvasItem,
	center: Vector2,
	radius: float,
	is_overcap: bool,
	can_afford: bool,
	discounted: bool,
	anim_t: float = 0.0
) -> void:
	var sides: int = 8 if is_overcap else 6
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(sides):
		var a: float = float(i) * TAU / float(sides) - PI * 0.5
		pts.append(center + Vector2(cos(a) * radius, sin(a) * radius))
	if is_overcap:
		var pulse: float = 0.65 + 0.35 * sin(anim_t * 5.4)
		canvas.draw_circle(center, radius * (1.38 + 0.10 * pulse), Color(COL_OVERCAP_VIOLET.r, COL_OVERCAP_VIOLET.g, COL_OVERCAP_VIOLET.b, 0.32 * pulse))
		canvas.draw_arc(center, radius * 1.24, anim_t * 1.8, anim_t * 1.8 + PI * 1.35, 24, Color(COL_OVERCAP_GOLD.r, COL_OVERCAP_GOLD.g, COL_OVERCAP_GOLD.b, 0.88 * pulse), 2.0, true)
		safe_draw_polygon(canvas, pts, Color(0.20, 0.07, 0.34, 0.96))
	else:
		var fill: Color = Color(0.05, 0.14, 0.24, 0.95) if can_afford else Color(0.18, 0.06, 0.10, 0.95)
		safe_draw_polygon(canvas, pts, fill)
	var rim: Color = COL_OVERCAP_GOLD if is_overcap else (COL_EMERALD if discounted else (COL_ENTROPY_GOLD if can_afford else COL_CRIMSON))
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	canvas.draw_polyline(closed, COL_INK_OUTLINE, 3.0, true)
	canvas.draw_polyline(closed, rim, 2.2 if is_overcap else 1.6, true)


## Draws an elemental crest medallion with ArtRegistry icon or bespoke vector emblem fallback.
static func draw_element_crest(
	canvas: CanvasItem,
	center: Vector2,
	radius: float,
	elem_id: String,
	active: bool = true,
	locked: bool = false,
	anim_t: float = 0.0
) -> void:
	var col: Color = UiTheme.element_color(elem_id)
	var ring_col: Color = Color("#46505A") if locked else (col.lerp(Color.WHITE, 0.28) if active else col)
	canvas.draw_circle(center, radius + 2.0, Color(0.02, 0.04, 0.08, 0.94))
	canvas.draw_circle(center, radius, Color(col.r * 0.18, col.g * 0.18, col.b * 0.24, 0.92 if not locked else 0.45))
	if active and not locked:
		var pulse: float = 0.68 + 0.32 * sin(anim_t * 4.2)
		canvas.draw_arc(center, radius + 3.2, anim_t * 0.9, anim_t * 0.9 + PI * 1.4, 24, Color(col.r, col.g, col.b, 0.62 * pulse), 1.8, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 24, ring_col, 2.0 if active else 1.4, true)
	var tex: Texture2D = ArtRegistry.get_element_icon(elem_id)
	if tex != null:
		var isz: float = radius * 1.42
		var mod: Color = Color(0.42, 0.44, 0.48, 0.55) if locked else (Color(1.12, 1.12, 1.12, 1.0) if active else Color.WHITE)
		canvas.draw_texture_rect(tex, Rect2(center - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false, mod)
	else:
		canvas.draw_circle(center, radius * 0.42, ring_col)


## Returns the 4 outer corner L-bracket bounding rects in `host` local coordinates.
static func get_beveled_chrome_corner_rects(host: Control) -> Array[Rect2]:
	if host == null:
		return []
	var sz: Vector2 = host.size
	var inset: float = float(host.get_meta("chrome_inset", 3.5))
	var arm: float = float(host.get_meta("chrome_arm", 9.0))
	var x0: float = inset
	var y0: float = inset
	var x1: float = maxf(inset, sz.x - inset)
	var y1: float = maxf(inset, sz.y - inset)
	return [
		Rect2(x0, y0, arm, arm),
		Rect2(x1 - arm, y0, arm, arm),
		Rect2(x0, y1 - arm, arm, arm),
		Rect2(x1 - arm, y1 - arm, arm, arm),
	]


## Attaches the v2.1 Asymmetric 45° Cut-Corner Cosmic-Cyberpunk Hand-Inked Armor Plate directly
## onto `host` (drawn on `host.draw` in outer panel coordinates behind children).
## Automatically makes any PanelContainer StyleBoxFlat fill/border transparent while preserving
## its exact content_margin_* so ZERO flat Bootstrap boxes ever show through AND all layout/test
## contracts (including get_beveled_chrome_corner_rects) pass 100%.
static func attach_cyber_plate(
	host: Control,
	accent: Color = COL_CYBER_CYAN,
	bg_alpha: float = 0.72,
	cut_tl: float = 16.0,
	cut_br: float = 20.0,
	show_astrolabe: bool = true,
	show_chevrons: bool = true,
	plate_tex_rel: String = "",
	show_rivets: bool = true
) -> Control:
	if host == null:
		return null
	var inset: float = 3.5
	var arm_len: float = clampf(minf(cut_tl, 9.0), 6.0, 9.0)
	host.set_meta("chrome_accent", accent)
	host.set_meta("chrome_chamfer", cut_tl)
	host.set_meta("chrome_cut_tl", cut_tl)
	host.set_meta("chrome_cut_br", cut_br)
	host.set_meta("chrome_bg_alpha", bg_alpha)
	host.set_meta("chrome_astrolabe", show_astrolabe)
	host.set_meta("chrome_chevrons", show_chevrons)
	host.set_meta("chrome_plate_tex", plate_tex_rel)
	host.set_meta("chrome_rivets", show_rivets)
	host.set_meta("chrome_inset", inset)
	host.set_meta("chrome_arm", arm_len)

	# Keep exact StyleBoxFlat content margins for layout & test assertions, but clear flat fill/border
	if host is PanelContainer:
		var pc: PanelContainer = host as PanelContainer
		var cur_sb: StyleBox = pc.get_theme_stylebox("panel")
		if cur_sb is StyleBoxFlat:
			var trans_sb: StyleBoxFlat = (cur_sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			trans_sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
			trans_sb.border_color = Color(0.0, 0.0, 0.0, 0.0)
			trans_sb.set_border_width_all(0)
			trans_sb.shadow_size = 0
			pc.add_theme_stylebox_override("panel", trans_sb)

	if not bool(host.get_meta("chrome_bound", false)):
		host.set_meta("chrome_bound", true)
		host.draw.connect(func() -> void:
			var r: Rect2 = Rect2(Vector2.ZERO, host.size)
			if r.size.x < 18.0 or r.size.y < 18.0:
				return
			var ac: Color = host.get_meta("chrome_accent", COL_CYBER_CYAN) as Color
			var ctl: float = float(host.get_meta("chrome_cut_tl", 16.0))
			var cbr: float = float(host.get_meta("chrome_cut_br", 20.0))
			var balpha: float = float(host.get_meta("chrome_bg_alpha", 0.72))
			var astro: bool = bool(host.get_meta("chrome_astrolabe", true))
			var chev: bool = bool(host.get_meta("chrome_chevrons", true))
			var ptex: String = str(host.get_meta("chrome_plate_tex", ""))
			var rv: bool = bool(host.get_meta("chrome_rivets", true))
			draw_cyber_armor_plate(host, r, ac, balpha, ctl, cbr, astro, chev, ptex, 0.0)
			if rv and r.size.x >= 60.0 and r.size.y >= 32.0:
				var ins: float = float(host.get_meta("chrome_inset", 3.5))
				var rc_c: Color = Color(COL_CYAN_BRIGHT.r, COL_CYAN_BRIGHT.g, COL_CYAN_BRIGHT.b, 0.72)
				var rc_g: Color = Color(COL_GOLD_BRIGHT.r, COL_GOLD_BRIGHT.g, COL_GOLD_BRIGHT.b, 0.72)
				host.draw_circle(Vector2(r.size.x - ins - 5.0, ins + 5.0), 1.3, rc_c)
				host.draw_circle(Vector2(ins + 5.0, r.size.y - ins - 5.0), 1.3, rc_g)
		)
	host.queue_redraw()
	return host


## Backwards-compatible wrapper used across the codebase — now upgrades every attached panel
## into the v2.1 asymmetric 45° cut-corner cosmic-cyberpunk armor plate automatically!
static func attach_beveled_chrome(
	host: Control,
	accent: Color = COL_GOLD_CORE,
	chamfer: float = 9.0,
	show_rivets: bool = true
) -> Control:
	if host == null:
		return null
	var bg_alpha: float = 0.76
	if host is PanelContainer:
		var cur_sb: StyleBox = (host as PanelContainer).get_theme_stylebox("panel")
		if cur_sb is StyleBoxFlat:
			var a: float = (cur_sb as StyleBoxFlat).bg_color.a
			if a > 0.05:
				bg_alpha = clampf(a * 0.86, 0.66, 0.88)
	var cut_tl: float = clampf(chamfer * 1.55, 10.0, 20.0)
	var cut_br: float = clampf(chamfer * 1.80, 12.0, 24.0)
	return attach_cyber_plate(host, accent, bg_alpha, cut_tl, cut_br, true, true, "", show_rivets)
