class_name MinigameCyberTheme
extends RefCounted

## v2.1 Cosmic × Hard-Tech × Cyberpunk × Hand-Inked Graphic-Novel Theme System
## Shared exclusively across `src/minigames/ui/*` (zero-overlap ownership).
## Dynamically adopts Track A sci-fi fonts (`Orbitron`, `ChakraPetch`, `ShareTechMono`)
## and Track D painted banners/plates via `ResourceLoader.exists()`, while guaranteeing
## bold futuristic typography (`FontVariation` embolden + deep-ink outline + neon drop-shadow)
## and safe triangulated 45° asymmetric cut-corner geometry when running standalone.

# --- Core Hand-Inked Cosmic-Cyberpunk Palette ---
const COL_INK: Color = Color("#05070D")
const COL_OUTLINE_INK: Color = Color("#05070E")
const COL_VOID_DEEP: Color = Color("#040711")
const COL_GUNMETAL_DARK: Color = Color("#08101C")
const COL_GUNMETAL: Color = Color("#0D1827")
const COL_TITANIUM_MID: Color = Color("#152538")
const COL_TITANIUM_LIT: Color = Color("#223952")

const COL_NEON_CYAN: Color = Color("#00E5FF")
const COL_CYAN_SOFT: Color = Color("#67E8F9")
const COL_MOLTEN_GOLD: Color = Color("#FFB830")
const COL_GOLD_BRIGHT: Color = Color("#FFE08A")
const COL_COSMIC_MAGENTA: Color = Color("#C75CFF")
const COL_MAGENTA_HOT: Color = Color("#F08BFF")
const COL_EMERALD: Color = Color("#2EE8A5")
const COL_CRIMSON: Color = Color("#FF4D6D")
const COL_TEXT_MAIN: Color = Color("#FFF7E6")
const COL_TEXT_SUB: Color = Color("#A8E1F0")
const COL_TEXT_MUTED: Color = Color("#7A98AA")

# --- Track A Dynamic Sci-Fi Fonts ---
const FONT_ORBITRON_PATH: String = "res://assets/fonts/Orbitron-Bold.ttf"
const FONT_CHAKRA_PATH: String = "res://assets/fonts/ChakraPetch-SemiBold.ttf"
const FONT_SHARETECH_PATH: String = "res://assets/fonts/ShareTechMono-Regular.ttf"

# --- Track D Dynamic Painted Cyber-UI Art ---
const BANNER_STARDRIFT_PATH: String = "res://assets/art/v21_cyber_ui/banner_stardrift.png"
const BANNER_MATRIX_PATH: String = "res://assets/art/v21_cyber_ui/banner_matrix_duel.png"
const BANNER_HARMONIC_PATH: String = "res://assets/art/v21_cyber_ui/banner_harmonic.png"
const ENGAGE_PLATE_PATH: String = "res://assets/art/v21_cyber_ui/cyber_engage_button_plate.png"

static var _font_header: Font = null
static var _font_body: Font = null
static var _font_mono: Font = null
static var _tex_cache: Dictionary[String, Texture2D] = {}


static func clear_caches() -> void:
	_font_header = null
	_font_body = null
	_font_mono = null
	_tex_cache.clear()


static func load_optional_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if _tex_cache.has(path):
		return _tex_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func get_banner_texture(game_id: String) -> Texture2D:
	match game_id:
		MinigameRewards.GAME_STARDRIFT:
			return load_optional_texture(BANNER_STARDRIFT_PATH)
		MinigameRewards.GAME_MATRIX_DUEL:
			return load_optional_texture(BANNER_MATRIX_PATH)
		MinigameRewards.GAME_HARMONIC:
			return load_optional_texture(BANNER_HARMONIC_PATH)
		_:
			return null


static func get_engage_plate_texture() -> Texture2D:
	return load_optional_texture(ENGAGE_PLATE_PATH)


static func _make_cjk_variation(base_f: Font, embolden: float, glyph_sp: int = 0) -> FontVariation:
	var fv: FontVariation = FontVariation.new()
	fv.base_font = base_f
	fv.variation_embolden = embolden
	if glyph_sp != 0:
		fv.spacing_glyph = glyph_sp
	return fv


## Bold display/header font: dynamically wraps Orbitron-Bold.ttf (with emboldened CJK fallback),
## or standalone emboldened NotoSansSC-Bold (`variation_embolden = 0.42`).
static func get_header_font() -> Font:
	if _font_header != null:
		return _font_header
	var cjk_bold: FontVariation = _make_cjk_variation(UiTheme.get_ui_font_bold(), 0.42, 1)
	if ResourceLoader.exists(FONT_ORBITRON_PATH):
		var orb: Font = ResourceLoader.load(FONT_ORBITRON_PATH) as Font
		if orb != null:
			var fv: FontVariation = FontVariation.new()
			fv.base_font = orb
			fv.variation_embolden = 0.14
			fv.spacing_glyph = 1
			fv.fallbacks = [cjk_bold]
			_font_header = fv
			return _font_header
	_font_header = cjk_bold
	return _font_header


## Tactical body/button font: dynamically wraps ChakraPetch-SemiBold.ttf (with emboldened CJK fallback),
## or standalone emboldened NotoSansSC (`variation_embolden = 0.22`).
static func get_body_font() -> Font:
	if _font_body != null:
		return _font_body
	var cjk_body: FontVariation = _make_cjk_variation(UiTheme.get_ui_font_bold(), 0.22, 0)
	if ResourceLoader.exists(FONT_CHAKRA_PATH):
		var chk: Font = ResourceLoader.load(FONT_CHAKRA_PATH) as Font
		if chk != null:
			var fv: FontVariation = FontVariation.new()
			fv.base_font = chk
			fv.variation_embolden = 0.12
			fv.fallbacks = [cjk_body]
			_font_body = fv
			return _font_body
	_font_body = cjk_body
	return _font_body


## Telemetry tag / coordinate mono font: dynamically wraps ShareTechMono-Regular.ttf
## with emboldened CJK fallback.
static func get_mono_font() -> Font:
	if _font_mono != null:
		return _font_mono
	var cjk_mono: FontVariation = _make_cjk_variation(UiTheme.get_ui_font_bold(), 0.22, 1)
	if ResourceLoader.exists(FONT_SHARETECH_PATH):
		var st: Font = ResourceLoader.load(FONT_SHARETECH_PATH) as Font
		if st != null:
			var fv: FontVariation = FontVariation.new()
			fv.base_font = st
			fv.variation_embolden = 0.18
			fv.spacing_glyph = 1
			fv.fallbacks = [cjk_mono]
			_font_mono = fv
			return _font_mono
	_font_mono = cjk_mono
	return _font_mono


static func build_cyber_theme() -> Theme:
	var th: Theme = PrologueTheme.build_theme()
	th.default_font = get_body_font()
	th.default_font_size = 14
	th.set_font("font", "Label", get_body_font())
	th.set_font("font", "Button", get_header_font())
	th.set_color("font_color", "Label", COL_TEXT_MAIN)
	th.set_color("font_outline_color", "Label", COL_OUTLINE_INK)
	th.set_constant("outline_size", "Label", 3)
	th.set_color("font_color", "Button", COL_TEXT_MAIN)
	th.set_color("font_outline_color", "Button", COL_OUTLINE_INK)
	th.set_constant("outline_size", "Button", 3)

	var sb_track: StyleBoxFlat = make_cut_stylebox(Color("#050B14"), Color(COL_NEON_CYAN.r, COL_NEON_CYAN.g, COL_NEON_CYAN.b, 0.55), 4, 4, 4, 4, 2, 4)
	var sb_fill: StyleBoxFlat = make_cut_stylebox(COL_NEON_CYAN, COL_GOLD_BRIGHT, 4, 4, 4, 4, 2, 4)
	th.set_stylebox("slider", "HSlider", sb_track)
	th.set_stylebox("grabber_area", "HSlider", sb_fill)
	th.set_stylebox("grabber_area_highlight", "HSlider", sb_fill)
	return th


static func style_header_label(
	lbl: Label,
	font_size: int = 24,
	fill_col: Color = COL_TEXT_MAIN,
	glow_col: Color = COL_NEON_CYAN
) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", get_header_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", fill_col)
	lbl.add_theme_color_override("font_outline_color", COL_OUTLINE_INK)
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.add_theme_color_override("font_shadow_color", Color(glow_col.r, glow_col.g, glow_col.b, 0.52))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_constant_override("shadow_outline_size", 5)


static func style_body_label(
	lbl: Label,
	font_size: int = 14,
	fill_col: Color = COL_TEXT_MAIN,
	glow_col: Color = COL_OUTLINE_INK
) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", get_body_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", fill_col)
	lbl.add_theme_color_override("font_outline_color", COL_OUTLINE_INK)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_shadow_color", Color(glow_col.r, glow_col.g, glow_col.b, 0.42))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	lbl.add_theme_constant_override("shadow_outline_size", 2)


static func style_mono_label(
	lbl: Label,
	font_size: int = 11,
	fill_col: Color = COL_NEON_CYAN,
	glow_col: Color = COL_NEON_CYAN
) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", get_mono_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", fill_col)
	lbl.add_theme_color_override("font_outline_color", COL_OUTLINE_INK)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_shadow_color", Color(glow_col.r, glow_col.g, glow_col.b, 0.48))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	lbl.add_theme_constant_override("shadow_outline_size", 3)


static func make_cut_stylebox(
	bg: Color,
	border: Color,
	cut_tl: int = 10,
	cut_tr: int = 3,
	cut_br: int = 12,
	cut_bl: int = 3,
	pad_h: int = 12,
	pad_v: int = 6
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 3
	sb.corner_detail = 1
	sb.corner_radius_top_left = cut_tl
	sb.corner_radius_top_right = cut_tr
	sb.corner_radius_bottom_right = cut_br
	sb.corner_radius_bottom_left = cut_bl
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


static func style_cyber_button(
	btn: Button,
	accent: Color = COL_NEON_CYAN,
	active: bool = false,
	danger: bool = false
) -> void:
	if btn == null:
		return
	var ac: Color = COL_CRIMSON if danger else accent
	var bg_n: Color = Color(ac.r * 0.24, ac.g * 0.24, ac.b * 0.28, 0.95) if active else (Color(0.22, 0.06, 0.11, 0.94) if danger else Color(0.055, 0.105, 0.165, 0.94))
	var bg_h: Color = Color(ac.r * 0.34, ac.g * 0.34, ac.b * 0.38, 0.98)
	var bg_p: Color = Color(ac.r * 0.44, ac.g * 0.44, ac.b * 0.48, 1.0)
	var bd_n: Color = ac.lightened(0.18) if active else Color(ac.r, ac.g, ac.b, 0.72)
	var sb_n: StyleBoxFlat = make_cut_stylebox(bg_n, bd_n, 10, 3, 12, 3, 12, 6)
	var sb_h: StyleBoxFlat = make_cut_stylebox(bg_h, ac.lightened(0.32), 10, 3, 12, 3, 12, 6)
	sb_h.shadow_color = Color(ac.r, ac.g, ac.b, 0.42)
	sb_h.shadow_size = 8
	var sb_p: StyleBoxFlat = make_cut_stylebox(bg_p, COL_GOLD_BRIGHT, 10, 3, 12, 3, 12, 6)
	var sb_d: StyleBoxFlat = make_cut_stylebox(Color(0.04, 0.06, 0.10, 0.78), Color(0.24, 0.30, 0.36, 0.60), 10, 3, 12, 3, 12, 6)
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.add_theme_font_override("font", get_header_font() if active else get_body_font())
	btn.add_theme_color_override("font_color", Color("#FFFFFF") if active else (Color("#FFD6DF") if danger else COL_TEXT_MAIN))
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_outline_color", COL_OUTLINE_INK)
	btn.add_theme_constant_override("outline_size", 3)


static func make_cut_rect_poly(
	rect: Rect2,
	cut_tl: float = 18.0,
	cut_tr: float = 6.0,
	cut_br: float = 24.0,
	cut_bl: float = 6.0
) -> PackedVector2Array:
	var w: float = rect.size.x
	var h: float = rect.size.y
	if w < 4.0 or h < 4.0:
		return PackedVector2Array()
	var max_c: float = minf(w, h) * 0.42
	var tl: float = clampf(cut_tl, 0.0, max_c)
	var tr: float = clampf(cut_tr, 0.0, max_c)
	var br: float = clampf(cut_br, 0.0, max_c)
	var bl: float = clampf(cut_bl, 0.0, max_c)
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = rect.end.x
	var y1: float = rect.end.y
	var raw: Array[Vector2] = [
		Vector2(x0 + tl, y0),
		Vector2(x1 - tr, y0),
		Vector2(x1, y0 + tr),
		Vector2(x1, y1 - br),
		Vector2(x1 - br, y1),
		Vector2(x0 + bl, y1),
		Vector2(x0, y1 - bl),
		Vector2(x0, y0 + tl),
	]
	var out: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in raw:
		if out.is_empty() or out[out.size() - 1].distance_squared_to(pt) > 0.5:
			out.append(pt)
	while out.size() >= 2 and out[0].distance_squared_to(out[out.size() - 1]) <= 0.5:
		out.remove_at(out.size() - 1)
	return out


static func make_regular_poly(center: Vector2, radius: float, sides: int, angle_offset: float = 0.0) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	if sides < 3 or radius < 1.0:
		return pts
	for i: int in range(sides):
		var a: float = angle_offset + float(i) * TAU / float(sides)
		pts.append(center + Vector2(cos(a) * radius, sin(a) * radius))
	return pts


static func safe_poly(canvas: CanvasItem, pts: PackedVector2Array, color: Color) -> bool:
	return CommercialUiTheme.safe_draw_polygon(canvas, pts, color)


static func draw_closed_poly(canvas: CanvasItem, pts: PackedVector2Array, color: Color, width: float = 2.0) -> void:
	if canvas == null or pts.size() < 3:
		return
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	canvas.draw_polyline(closed, color, width, true)


static func draw_inked_string(
	canvas: CanvasItem,
	font: Font,
	pos: Vector2,
	text: String,
	align: HorizontalAlignment,
	width: float,
	font_size: int,
	fill_col: Color,
	glow_col: Color = Color(0.0, 0.0, 0.0, 0.0),
	outline_sz: int = 4
) -> void:
	if canvas == null or font == null or text == "":
		return
	if glow_col.a > 0.01:
		canvas.draw_string_outline(font, pos + Vector2(0.0, 2.0), text, align, width, font_size, outline_sz + 3, Color(glow_col.r, glow_col.g, glow_col.b, glow_col.a * 0.45))
	if outline_sz > 0:
		canvas.draw_string_outline(font, pos, text, align, width, font_size, outline_sz, COL_OUTLINE_INK)
	canvas.draw_string(font, pos, text, align, width, font_size, fill_col)


static func draw_hazard_chevrons(
	canvas: CanvasItem,
	origin: Vector2,
	count: int,
	stripe_w: float,
	stripe_h: float,
	gap: float,
	col: Color
) -> void:
	if canvas == null or count <= 0 or stripe_w < 1.5 or stripe_h < 2.0:
		return
	var skew: float = stripe_h * 0.85
	for i: int in range(count):
		var ox: float = origin.x + float(i) * (stripe_w + gap)
		var oy: float = origin.y
		var pts: PackedVector2Array = PackedVector2Array([
			Vector2(ox + skew, oy),
			Vector2(ox + skew + stripe_w, oy),
			Vector2(ox + stripe_w, oy + stripe_h),
			Vector2(ox, oy + stripe_h),
		])
		safe_poly(canvas, pts, col)


static func draw_corner_brackets(
	canvas: CanvasItem,
	rect: Rect2,
	arm: float,
	col: Color,
	width: float = 2.0
) -> void:
	if canvas == null or rect.size.x < 10.0 or rect.size.y < 10.0:
		return
	var a: float = minf(arm, minf(rect.size.x, rect.size.y) * 0.35)
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = rect.end.x
	var y1: float = rect.end.y
	# Top-left
	canvas.draw_line(Vector2(x0, y0 + a), Vector2(x0, y0), col, width, true)
	canvas.draw_line(Vector2(x0, y0), Vector2(x0 + a, y0), col, width, true)
	# Top-right
	canvas.draw_line(Vector2(x1 - a, y0), Vector2(x1, y0), col, width, true)
	canvas.draw_line(Vector2(x1, y0), Vector2(x1, y0 + a), col, width, true)
	# Bottom-left
	canvas.draw_line(Vector2(x0, y1 - a), Vector2(x0, y1), col, width, true)
	canvas.draw_line(Vector2(x0, y1), Vector2(x0 + a, y1), col, width, true)
	# Bottom-right
	canvas.draw_line(Vector2(x1 - a, y1), Vector2(x1, y1), col, width, true)
	canvas.draw_line(Vector2(x1, y1 - a), Vector2(x1, y1), col, width, true)


## Draws an asymmetric 45° cut-corner cyberpunk holocabinet panel with hand-inked #05070D contour,
## brushed titanium bevel sheen, 45° hazard chevrons ///, and glowing neon conduit trim.
static func draw_cyber_panel_surface(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_NEON_CYAN,
	secondary: Color = COL_MOLTEN_GOLD,
	bg: Color = Color(0.036, 0.064, 0.108, 0.92),
	cut_tl: float = 18.0,
	cut_tr: float = 6.0,
	cut_br: float = 24.0,
	cut_bl: float = 6.0,
	show_chevrons: bool = true,
	show_scanlines: bool = true,
	top_conduit: bool = true
) -> void:
	if canvas == null or rect.size.x < 12.0 or rect.size.y < 12.0:
		return
	var outer_poly: PackedVector2Array = make_cut_rect_poly(rect, cut_tl, cut_tr, cut_br, cut_bl)
	if outer_poly.size() < 3:
		return

	# 1. Soft neon ambient drop shadow + deep comic ink offset shadow
	var sh_poly: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in outer_poly:
		sh_poly.append(p + Vector2(3.0, 4.0))
	safe_poly(canvas, sh_poly, Color(0.01, 0.015, 0.03, 0.68))

	# 2. Gunmetal titanium fill
	safe_poly(canvas, outer_poly, bg)

	# 3. Upper brushed-titanium specular bevel band
	var sheen_h: float = clampf(rect.size.y * 0.24, 8.0, 42.0)
	var sheen_rect: Rect2 = Rect2(rect.position.x + 2.0, rect.position.y + 2.0, rect.size.x - 4.0, sheen_h)
	var sheen_poly: PackedVector2Array = make_cut_rect_poly(sheen_rect, maxf(0.0, cut_tl - 2.0), maxf(0.0, cut_tr - 2.0), 0.0, 0.0)
	safe_poly(canvas, sheen_poly, Color(accent.r * 0.22 + 0.14, accent.g * 0.24 + 0.18, accent.b * 0.28 + 0.22, 0.11))

	# 4. Subtle CRT horizontal scanlines inside chassis
	if show_scanlines and rect.size.y >= 46.0:
		var sy: float = rect.position.y + maxf(cut_tl, cut_tr) + 6.0
		var y_end: float = rect.end.y - maxf(cut_br, cut_bl) - 6.0
		var sc_col: Color = Color(accent.r, accent.g, accent.b, 0.028)
		while sy < y_end:
			canvas.draw_line(Vector2(rect.position.x + 6.0, sy), Vector2(rect.end.x - 6.0, sy), sc_col, 1.0)
			sy += 6.0

	# 5. Inner metallic chamfer inset line
	var inner_rect: Rect2 = rect.grow(-4.0)
	if inner_rect.size.x > 16.0 and inner_rect.size.y > 16.0:
		var inner_poly: PackedVector2Array = make_cut_rect_poly(
			inner_rect,
			maxf(2.0, cut_tl - 3.0),
			maxf(1.0, cut_tr - 2.0),
			maxf(2.0, cut_br - 3.0),
			maxf(1.0, cut_bl - 2.0)
		)
		draw_closed_poly(canvas, inner_poly, Color(accent.r, accent.g, accent.b, 0.24), 1.2)

	# 6. 45° Hazard Chevrons /// tucked in upper-right or lower-left pocket
	if show_chevrons and rect.size.x >= 130.0 and rect.size.y >= 36.0:
		var ch_w: float = 5.5
		var ch_h: float = 8.0
		draw_hazard_chevrons(
			canvas,
			Vector2(rect.end.x - 54.0, rect.position.y + 5.0),
			3,
			ch_w,
			ch_h,
			4.0,
			Color(secondary.r, secondary.g, secondary.b, 0.58)
		)
		if rect.size.y >= 110.0:
			draw_hazard_chevrons(
				canvas,
				Vector2(rect.position.x + 14.0, rect.end.y - 14.0),
				3,
				ch_w,
				ch_h,
				4.0,
				Color(accent.r, accent.g, accent.b, 0.42)
			)

	# 7. Glowing Neon Conduit Trim along top edge + diagonal 45° cut slopes
	var max_c: float = minf(rect.size.x, rect.size.y) * 0.42
	var tl: float = clampf(cut_tl, 0.0, max_c)
	var tr: float = clampf(cut_tr, 0.0, max_c)
	var br: float = clampf(cut_br, 0.0, max_c)
	var bl: float = clampf(cut_bl, 0.0, max_c)

	# Hand-inked deep gunmetal/comic outer contour (#05070D)
	draw_closed_poly(canvas, outer_poly, COL_INK, 4.2)
	# Crisp neon-tinted outer bevel line inside the ink stroke
	var rim_rect: Rect2 = rect.grow(-1.6)
	var rim_poly: PackedVector2Array = make_cut_rect_poly(
		rim_rect,
		maxf(0.0, cut_tl - 1.2),
		maxf(0.0, cut_tr - 1.2),
		maxf(0.0, cut_br - 1.2),
		maxf(0.0, cut_bl - 1.2)
	)
	draw_closed_poly(canvas, rim_poly, Color(accent.r, accent.g, accent.b, 0.85), 1.8)

	if top_conduit:
		var bar_x0: float = rect.position.x + tl + 4.0
		var bar_x1: float = minf(rect.end.x - tr - 62.0 if show_chevrons and rect.size.x >= 130.0 else rect.end.x - tr - 6.0, rect.position.x + rect.size.x * 0.72)
		if bar_x1 > bar_x0 + 12.0:
			canvas.draw_line(Vector2(bar_x0, rect.position.y + 2.5), Vector2(bar_x1, rect.position.y + 2.5), Color(accent.r, accent.g, accent.b, 0.36), 6.0, true)
			canvas.draw_line(Vector2(bar_x0, rect.position.y + 2.5), Vector2(bar_x1, rect.position.y + 2.5), accent.lerp(Color.WHITE, 0.35), 2.2, true)
		# Glowing diagonal accents on TL and BR 45° cuts
		if tl >= 6.0:
			canvas.draw_line(Vector2(rect.position.x + 1.5, rect.position.y + tl), Vector2(rect.position.x + tl, rect.position.y + 1.5), secondary.lerp(Color.WHITE, 0.25), 2.6, true)
		if br >= 6.0:
			canvas.draw_line(Vector2(rect.end.x - br, rect.end.y - 1.5), Vector2(rect.end.x - 1.5, rect.end.y - br), accent.lerp(Color.WHITE, 0.25), 2.6, true)
		# Micro corner rivet pips
		if rect.size.x >= 60.0 and rect.size.y >= 32.0:
			canvas.draw_circle(Vector2(rect.position.x + bl + 6.0, rect.end.y - 6.0), 1.6, COL_GOLD_BRIGHT)
			canvas.draw_circle(Vector2(rect.end.x - tr - 6.0, rect.position.y + 6.0), 1.6, accent.lerp(Color.WHITE, 0.3))


## Custom PanelContainer that renders genuine asymmetric 45° cut-corner cyberpunk holocabinets
## behind its children (preserving PanelContainer content margins and type identity).
class CyberCutPanel extends PanelContainer:
	var accent_color: Color = MinigameCyberTheme.COL_NEON_CYAN
	var secondary_color: Color = MinigameCyberTheme.COL_MOLTEN_GOLD
	var bg_color: Color = Color(0.036, 0.064, 0.108, 0.92)
	var cut_tl: float = 18.0
	var cut_tr: float = 6.0
	var cut_br: float = 24.0
	var cut_bl: float = 6.0
	var show_chevrons: bool = true
	var show_scanlines: bool = true
	var top_conduit: bool = true

	func setup_cyber(
		p_accent: Color,
		p_secondary: Color = MinigameCyberTheme.COL_MOLTEN_GOLD,
		p_bg: Color = Color(0.036, 0.064, 0.108, 0.92),
		p_cut_tl: float = 18.0,
		p_cut_tr: float = 6.0,
		p_cut_br: float = 24.0,
		p_cut_bl: float = 6.0,
		pad_h: int = 18,
		pad_v: int = 12,
		p_chevrons: bool = true,
		p_scanlines: bool = true
	) -> void:
		accent_color = p_accent
		secondary_color = p_secondary
		bg_color = p_bg
		cut_tl = p_cut_tl
		cut_tr = p_cut_tr
		cut_br = p_cut_br
		cut_bl = p_cut_bl
		show_chevrons = p_chevrons
		show_scanlines = p_scanlines
		var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
		empty_sb.content_margin_left = float(pad_h)
		empty_sb.content_margin_right = float(pad_h)
		empty_sb.content_margin_top = float(pad_v)
		empty_sb.content_margin_bottom = float(pad_v)
		add_theme_stylebox_override("panel", empty_sb)
		queue_redraw()

	func _draw() -> void:
		MinigameCyberTheme.draw_cyber_panel_surface(
			self,
			Rect2(Vector2.ZERO, size),
			accent_color,
			secondary_color,
			bg_color,
			cut_tl,
			cut_tr,
			cut_br,
			cut_bl,
			show_chevrons,
			show_scanlines,
			top_conduit
		)


## Custom asymmetric 45° cut-corner Cyberpunk Engage CTA Button.
## Automatically renders `cyber_engage_button_plate.png` when merged from Track D,
## with a high-craft brushed titanium + glowing neon conduit + chevron fallback standalone.
class CyberEngageButton extends Button:
	var accent_color: Color = MinigameCyberTheme.COL_NEON_CYAN
	var secondary_color: Color = MinigameCyberTheme.COL_MOLTEN_GOLD
	var cut_tl: float = 14.0
	var cut_br: float = 18.0
	var _plate_tex: Texture2D = null
	var _btn_lbl: Label = null
	var _engage_text: String = ""

	func get_engage_text() -> String:
		return _engage_text

	func setup_engage(p_text: String, p_accent: Color = MinigameCyberTheme.COL_NEON_CYAN, p_secondary: Color = MinigameCyberTheme.COL_MOLTEN_GOLD) -> void:
		_engage_text = p_text
		text = ""
		tooltip_text = p_text
		accent_color = p_accent
		secondary_color = p_secondary
		_plate_tex = MinigameCyberTheme.get_engage_plate_texture()
		flat = true
		var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
		empty_sb.content_margin_left = 26.0
		empty_sb.content_margin_right = 26.0
		empty_sb.content_margin_top = 10.0
		empty_sb.content_margin_bottom = 10.0
		for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, empty_sb)
		if _btn_lbl == null:
			_btn_lbl = Label.new()
			_btn_lbl.name = "EngageLabel"
			_btn_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_btn_lbl.offset_left = 24.0
			_btn_lbl.offset_right = -24.0
			_btn_lbl.offset_top = 6.0
			_btn_lbl.offset_bottom = -6.0
			_btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_btn_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_btn_lbl)
		_btn_lbl.text = p_text
		MinigameCyberTheme.style_header_label(_btn_lbl, 15, Color("#FFFDF7"), accent_color)
		if not mouse_entered.is_connected(_on_visual_state_changed):
			mouse_entered.connect(_on_visual_state_changed)
			mouse_exited.connect(_on_visual_state_changed)
			button_down.connect(_on_visual_state_changed)
			button_up.connect(_on_visual_state_changed)
		queue_redraw()

	func _on_visual_state_changed() -> void:
		if _btn_lbl != null:
			var col: Color = MinigameCyberTheme.COL_GOLD_BRIGHT if button_pressed else (Color("#FFFFFF") if is_hovered() else Color("#FFFDF7"))
			_btn_lbl.add_theme_color_override("font_color", col)
		queue_redraw()

	func _draw() -> void:
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		if r.size.x < 16.0 or r.size.y < 14.0:
			return
		var hovered: bool = is_hovered()
		var pressed_now: bool = button_pressed
		var ac: Color = secondary_color if pressed_now else (accent_color.lerp(Color.WHITE, 0.22) if hovered else accent_color)
		if _plate_tex != null:
			var mod: Color = Color(1.16, 1.12, 1.04, 1.0) if hovered else (Color(1.22, 1.15, 0.98, 1.0) if pressed_now else Color(0.96, 0.98, 1.0, 0.98))
			CommercialUiTheme.draw_nine_patch_plate(self, _plate_tex, r, 136.0, 44.0, 136.0, 44.0, mod)
			return

		var poly: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r, cut_tl, 5.0, cut_br, 5.0)
		var fill: Color = Color(ac.r * 0.28 + 0.04, ac.g * 0.30 + 0.06, ac.b * 0.34 + 0.08, 0.98) if (hovered or pressed_now) else Color(ac.r * 0.16 + 0.03, ac.g * 0.20 + 0.05, ac.b * 0.24 + 0.08, 0.96)
		MinigameCyberTheme.safe_poly(self, poly, fill)

		# Upper metallic catchlight strip
		var top_r: Rect2 = Rect2(2.0, 2.0, r.size.x - 4.0, r.size.y * 0.44)
		var top_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(top_r, maxf(0.0, cut_tl - 2.0), 3.0, 0.0, 0.0)
		MinigameCyberTheme.safe_poly(self, top_p, Color(ac.r, ac.g, ac.b, 0.22 if hovered else 0.12))

		# Left & Right glowing tactical chevrons
		MinigameCyberTheme.draw_hazard_chevrons(self, Vector2(14.0, r.size.y * 0.5 - 4.5), 2, 4.5, 9.0, 3.0, Color(secondary_color.r, secondary_color.g, secondary_color.b, 0.85 if hovered else 0.58))
		MinigameCyberTheme.draw_hazard_chevrons(self, Vector2(r.size.x - 36.0, r.size.y * 0.5 - 4.5), 2, 4.5, 9.0, 3.0, Color(ac.r, ac.g, ac.b, 0.85 if hovered else 0.55))

		# Hand-inked dark contour + glowing neon inner rim
		MinigameCyberTheme.draw_closed_poly(self, poly, MinigameCyberTheme.COL_INK, 3.6)
		var inner_p: PackedVector2Array = MinigameCyberTheme.make_cut_rect_poly(r.grow(-1.8), maxf(0.0, cut_tl - 1.5), 3.5, maxf(0.0, cut_br - 1.5), 3.5)
		MinigameCyberTheme.draw_closed_poly(self, inner_p, ac, 2.0)
		# Bottom power bar highlight
		draw_line(Vector2(18.0, r.size.y - 3.0), Vector2(r.size.x - cut_br - 6.0, r.size.y - 3.0), Color(secondary_color.r, secondary_color.g, secondary_color.b, 0.85), 2.2, true)
