class_name V2MetaUiChrome
extends RefCounted
## v2.1 Cosmic × Hard-Tech × Cyberpunk × Hand-Inked UI Chrome Library.
## Provides asymmetric 45° cut-corner cyber-cosmos armor plates, dynamic futuristic font
## chaining (Orbitron / ChakraPetch / ShareTechMono + emboldened NotoSansSC with dark-ink
## outline & neon drop-shadow), crystalline planetary specimen badges, panoramic CCG
## mini-card art cartridges, holographic pedestal card displays, and 192-card acquisition guides.

const BG_TECH_TREE: String = "res://assets/art/v2_commercial/ui/tech_tree_matrix_bg.png"
const BG_BACKPACK: String = "res://assets/art/v2_commercial/ui/backpack_armory_bg.png"
const BG_CLUE_BOARD: String = "res://assets/art/v2_commercial/ui/clue_board_deduction_bg.png"
const BG_MERCHANT: String = "res://assets/art/v2_commercial/ui/merchant_bazaar_bg.png"

# Track A dynamic futuristic fonts (loaded if present, seamlessly falling back to emboldened NotoSansSC)
const FONT_ORBITRON_PATH: String = "res://assets/fonts/Orbitron-Bold.ttf"
const FONT_CHAKRA_PATH: String = "res://assets/fonts/ChakraPetch-SemiBold.ttf"
const FONT_SHARETECH_PATH: String = "res://assets/fonts/ShareTechMono-Regular.ttf"

# Track D painted cyberpunk UI plates (loaded dynamically via ResourceLoader.exists)
const PLATE_ENGAGE_PATH: String = "res://assets/art/v21_cyber_ui/cyber_engage_button_plate.png"
const PLATE_HEADER_PATH: String = "res://assets/art/v21_cyber_ui/cyber_header_banner_plate.png"
const PLATE_PEDESTAL_PATH: String = "res://assets/art/v21_cyber_ui/cyber_holo_pedestal_ring.png"
const PLATE_HEX_SOCKET_PATH: String = "res://assets/art/v21_cyber_ui/cyber_element_hex_socket.png"

# Unified Cosmic × Hard-Tech × Cyberpunk × Hand-Inked Palette
const COL_INK_DEEP: Color = Color("#05070D")
const COL_GUNMETAL_BEVEL: Color = Color("#2D3E5A")
const COL_NEBULA_GLASS: Color = Color(0.032, 0.058, 0.104, 0.72)
const COL_NEBULA_DEEP: Color = Color(0.020, 0.038, 0.072, 0.78)
const COL_CYBER_CYAN: Color = Color("#00E5FF")
const COL_COSMIC_VIOLET: Color = Color("#C75CFF")
const COL_ENTROPY_GOLD: Color = Color("#FFB830")
const COL_CRIMSON_NEON: Color = Color("#FF466E")
const COL_EMERALD_NEON: Color = Color("#2BFFB3")

const PLANET_NAMES: Dictionary = {
	"earth": "地球 · 夜城",
	"mars": "火星 · 赤沙",
	"venus": "金星 · 熔压",
	"proxima_b": "比邻星 b · 永昼",
	"tau_ceti_e": "Tau Ceti e · 碎环",
	"teegarden_b": "蒂加登星 b · 灼缘",
	"trappist_1e": "TRAPPIST-1e · 磁暴",
	"lhs_1140_b": "LHS 1140 b · 高重",
	"toi_700_d": "TOI-700 d · 长夜紫晶极光星",
	"k2_18b": "K2-18b · 深蓝",
	"kepler_186f": "Kepler-186f · 寒岸",
	"kepler_442b": "Kepler-442b · 长庚",
	"kepler_452b": "Kepler-452b · 古表",
	"guichao": "第 13 颗 · 终章静区",
}

const PLANET_SHORT_CHAPTER: Dictionary = {
	"earth": "CH00",
	"mars": "CH01",
	"venus": "CH02",
	"proxima_b": "CH03",
	"tau_ceti_e": "CH04",
	"teegarden_b": "CH05",
	"trappist_1e": "CH06",
	"lhs_1140_b": "CH07",
	"toi_700_d": "CH08",
	"k2_18b": "CH09",
	"kepler_186f": "CH10",
	"kepler_442b": "CH11",
	"kepler_452b": "CH12",
	"guichao": "CH14",
}

const ELEMENT_NAMES: Dictionary = {
	"universal": "通用",
	"form": "形态",
	"kinetic": "动能",
	"thermal": "热能",
	"gravity": "重力",
	"electromagnetic": "电磁",
	"pressure": "气压",
	"radiation": "辐射",
	"biochemical": "生化",
}

const ELEMENT_COLORS: Dictionary = {
	"universal": Color("#DCE6F2"),
	"form": Color("#FFB830"),
	"kinetic": Color("#38C8FF"),
	"thermal": Color("#FF6B35"),
	"gravity": Color("#C75CFF"),
	"electromagnetic": Color("#00E5FF"),
	"pressure": Color("#F5C35A"),
	"radiation": Color("#B8FF3B"),
	"biochemical": Color("#EE5FD2"),
}

const RARITY_NAMES: Dictionary = {
	"starter": "基础",
	"common": "常规",
	"uncommon": "精良",
	"rare": "稀有",
	"mythic": "神话超限",
	"status": "状态",
}

const RARITY_COLORS: Dictionary = {
	"starter": Color("#9FB8C8"),
	"common": Color("#E2EEF5"),
	"uncommon": Color("#2BFFB3"),
	"rare": Color("#38C8FF"),
	"mythic": Color("#FFB830"),
	"status": Color("#FF466E"),
}

const ACQUIRE_WAY_LABELS: Dictionary = {
	"starter": "初始核心牌库 / 元素觉醒附赠",
	"puzzle_vault": "行星遗迹机关谜题秘宝",
	"wild_merchant": "星际商人 / 黑市货栈定向兑换",
	"boss_trophy": "星域章节首领首胜战利品",
	"tech_crew_bond": "逆熵科技矩阵 / 船员军需委托奖励",
	"status_generated": "战斗中由特定状态动态生成（不可编入构筑）",
}

const VFX_STYLE_NAMES_CN: Dictionary = {
	"acid_enzyme_dissolve": "酸酶溶蚀射线",
	"adaptive_prism_slash": "棱镜自适应光斩",
	"arc_chain_overclock": "链式电弧超频",
	"autonomous_deploy_drop": "自主空投部署",
	"bioluminescent_hive_bloom": "荧光孢巢绽放",
	"celestial_astrolabe_shift": "天球星象偏转",
	"cryo_crystal_shatter": "极寒冰晶碎裂",
	"cryo_frost_spear": "霜冻冰枪穿刺",
	"entropy_capacitor_charge": "逆熵电容蓄能",
	"event_horizon_implosion": "事件视界坍缩",
	"gamma_halflife_pulse": "伽马半衰脉冲",
	"graviton_aegis_dome": "引力子穹盾",
	"hex_aegis_projection": "六角力场投影",
	"hyperbaric_vacuum_tear": "超压真空撕裂",
	"magnetic_vortex_gather": "磁暴涡旋聚拢",
	"mythic_timestop_burst": "超限星穹时停终结",
	"negentropy_pulse_wave": "逆熵相位冲击波",
	"orbital_mass_crush": "轨道质量天降碾压",
	"parasitic_siphon_tendril": "共生虹吸触须",
	"phase_swap_afterimage": "相位瞬移残影",
	"plasma_ember_flare": "等离子余烬耀斑",
	"pneumatic_jet_surge": "高压气动喷流",
	"radial_shockwave_scatter": "径向震荡波扩散",
	"rail_pierce_streak": "电磁导轨贯冲",
	"thermobaric_detonation": "温压爆燃引爆",
	"thermobaric_shock_fracture": "双温热震碎裂",
}

const VFX_IMPACT_NAMES_CN: Dictionary = {
	"acid_splash_melt": "酸蚀溅射融解",
	"aurora_curtain_drop": "极光天幕垂落",
	"brittle_cross_shatter": "脆性十字爆裂",
	"clean_vector_flash": "矢量精密切闪",
	"concentric_wall_slam": "同心壁垒重撞",
	"contagion_hex_ripple": "六角裂变扩散",
	"crater_gravity_ripple": "引力坑涟漪",
	"cross_blast_pillar": "十字爆燃光柱",
	"crystalline_freeze_ring": "寒晶冻结环",
	"deploy_anchor_flash": "空投锚定闪光",
	"emp_static_burst": "电磁静电爆涌",
	"harmonic_halo_pulse": "谐振光环脉动",
	"ignition_ring_burst": "烈焰引燃环爆",
	"kinetic_cross_flash": "动能十字锋闪",
	"kinetic_shock_cone": "超音速马赫锥",
	"mycelium_bloom_ring": "菌丝光环蔓延",
	"overcap_supernova": "超容超新星爆发",
	"prism_refract_burst": "多维棱镜折射",
	"shield_hex_lock": "蜂巢护盾锁定",
	"singularity_snap_implode": "奇点骤缩内爆",
	"vacuum_implosion_ring": "真空内爆塌缩",
}

const SYNERGY_TAG_NAMES_CN: Dictionary = {
	"adaptive_form": "自适应形态",
	"aoe": "范围群攻",
	"biochemical": "生化系",
	"burn": "灼烧体系",
	"charge": "电荷叠层",
	"collision": "碰撞追伤",
	"corrode": "酸蚀破甲",
	"deflagration": "富氧爆燃",
	"displacement": "位移操控",
	"draw": "过牌循环",
	"electromagnetic": "电磁系",
	"ep_economy": "熵能续航",
	"frostburn": "霜灼低温",
	"gather_scatter": "聚散控场",
	"gravity": "重力系",
	"kinetic": "动能系",
	"overcap": "超限蓄容",
	"overload_build": "过载升温",
	"overload_vent": "过载散热",
	"phase_shift": "切态相变",
	"pollution": "辐射污染",
	"pressure": "气压系",
	"radiation": "辐射系",
	"shield": "护盾防御",
	"shield_break": "破盾压制",
	"stun": "瘫痪打断",
	"summon": "自律召唤",
	"sustain": "生命续航",
	"thermal": "热能系",
	"thermal_shock": "冷热双温震",
	"tile_bio": "菌毯地形",
	"tile_debris": "碎石地形",
	"tile_fire": "烈焰地形",
	"tile_gravity": "重力井地形",
	"tile_radiation": "辐射场地形",
	"universal": "通用战术",
	"vulnerable": "易伤增幅",
	"weaken": "虚弱压制",
	"weather_control": "星象调控",
}

static var _font_display: Font = null
static var _font_body: Font = null
static var _font_mono: Font = null
static var _plate_cache: Dictionary = {}


static func clear_chrome_cache() -> void:
	_font_display = null
	_font_body = null
	_font_mono = null
	_plate_cache.clear()


static func load_optional_plate(path: String) -> Texture2D:
	if path == "":
		return null
	if _plate_cache.has(path):
		return _plate_cache[path] as Texture2D
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	_plate_cache[path] = tex
	return tex


static func _make_font_var(base: Font, embolden: float, spacing_glyph: int = 0) -> FontVariation:
	var fv: FontVariation = FontVariation.new()
	fv.base_font = base
	fv.variation_embolden = embolden
	if spacing_glyph != 0:
		fv.spacing_glyph = spacing_glyph
	return fv


## Bold sculpted display font for titles, numbers, buttons & headers.
## Chains Orbitron-Bold -> emboldened NotoSansSC when Track A fonts are present.
static func get_cyber_display_font() -> Font:
	if _font_display != null:
		return _font_display
	var cjk_base: Font = UiTheme.get_ui_font_bold()
	if cjk_base == null:
		cjk_base = ThemeDB.fallback_font
	var cjk_var: FontVariation = _make_font_var(cjk_base, 0.42, 1)
	if ResourceLoader.exists(FONT_ORBITRON_PATH):
		var orb: Font = ResourceLoader.load(FONT_ORBITRON_PATH) as Font
		if orb != null:
			var primary: FontVariation = _make_font_var(orb, 0.16, 1)
			primary.fallbacks = [cjk_var]
			_font_display = primary
			return _font_display
	_font_display = cjk_var
	return _font_display


## Sculpted cyber body font for readable UI copy, tags & lists.
## Chains ChakraPetch-SemiBold -> emboldened NotoSansSC when Track A fonts are present.
static func get_cyber_body_font() -> Font:
	if _font_body != null:
		return _font_body
	var cjk_base: Font = UiTheme.get_ui_font_bold()
	if cjk_base == null:
		cjk_base = UiTheme.get_ui_font()
	if cjk_base == null:
		cjk_base = ThemeDB.fallback_font
	var cjk_var: FontVariation = _make_font_var(cjk_base, 0.22, 0)
	if ResourceLoader.exists(FONT_CHAKRA_PATH):
		var chk: Font = ResourceLoader.load(FONT_CHAKRA_PATH) as Font
		if chk != null:
			var primary: FontVariation = _make_font_var(chk, 0.12, 0)
			primary.fallbacks = [cjk_var]
			_font_body = primary
			return _font_body
	_font_body = cjk_var
	return _font_body


## Technical monospace telemetry font for micro-headers (`// ARK.ARMORY.SYS`) & coordinates.
static func get_cyber_mono_font() -> Font:
	if _font_mono != null:
		return _font_mono
	var cjk_base: Font = UiTheme.get_ui_font_bold()
	if cjk_base == null:
		cjk_base = ThemeDB.fallback_font
	var cjk_var: FontVariation = _make_font_var(cjk_base, 0.24, 1)
	if ResourceLoader.exists(FONT_SHARETECH_PATH):
		var st: Font = ResourceLoader.load(FONT_SHARETECH_PATH) as Font
		if st != null:
			var primary: FontVariation = _make_font_var(st, 0.12, 1)
			primary.fallbacks = [cjk_var]
			_font_mono = primary
			return _font_mono
	_font_mono = cjk_var
	return _font_mono


static func style_cyber_title(lbl: Label, font_size: int = 22, col: Color = COL_ENTROPY_GOLD, glow_col: Color = COL_CYBER_CYAN) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", get_cyber_display_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", COL_INK_DEEP)
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.add_theme_color_override("font_shadow_color", Color(glow_col.r, glow_col.g, glow_col.b, 0.42))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_constant_override("shadow_outline_size", 3)


static func style_cyber_label(lbl: Label, font_size: int = 13, col: Color = Color("#EFF7FF"), bold: bool = false) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", get_cyber_display_font() if bold else get_cyber_body_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", COL_INK_DEEP)
	lbl.add_theme_constant_override("outline_size", 3 if bold else 2)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 1)


static func style_cyber_telemetry(lbl: Label, font_size: int = 11, col: Color = COL_CYBER_CYAN) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", get_cyber_mono_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", COL_INK_DEEP)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_shadow_color", Color(col.r, col.g, col.b, 0.35))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 1)


## Safe convex polygon drawing helper (deduplicates points & checks area to guarantee 0 triangulation errors).
static func safe_draw_poly(canvas: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	if canvas == null or pts.size() < 3:
		return
	var clean: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in pts:
		if not is_finite(pt.x) or not is_finite(pt.y):
			continue
		if clean.is_empty() or clean[clean.size() - 1].distance_squared_to(pt) >= 0.25:
			clean.append(pt)
	while clean.size() >= 2 and clean[0].distance_squared_to(clean[clean.size() - 1]) < 0.25:
		clean.remove_at(clean.size() - 1)
	if clean.size() < 3:
		return
	var area2: float = 0.0
	for i: int in range(clean.size()):
		var a: Vector2 = clean[i]
		var b: Vector2 = clean[(i + 1) % clean.size()]
		area2 += a.x * b.y - b.x * a.y
	if absf(area2) < 1.0:
		return
	canvas.draw_colored_polygon(clean, col)


## Builds a strictly convex 45° cut-corner polygon for a rectangle.
static func make_cut_poly(r: Rect2, cut_tl: float = 16.0, cut_tr: float = 6.0, cut_br: float = 20.0, cut_bl: float = 6.0) -> PackedVector2Array:
	var w: float = r.size.x
	var h: float = r.size.y
	var max_c: float = maxf(0.0, minf(w, h) * 0.42)
	var tl: float = clampf(cut_tl, 0.0, max_c)
	var tr: float = clampf(cut_tr, 0.0, max_c)
	var br: float = clampf(cut_br, 0.0, max_c)
	var bl: float = clampf(cut_bl, 0.0, max_c)
	var x0: float = r.position.x
	var y0: float = r.position.y
	var x1: float = r.end.x
	var y1: float = r.end.y
	var pts: PackedVector2Array = PackedVector2Array()
	if tl > 0.5:
		pts.append(Vector2(x0 + tl, y0))
	else:
		pts.append(Vector2(x0, y0))
	if tr > 0.5:
		pts.append(Vector2(x1 - tr, y0))
		pts.append(Vector2(x1, y0 + tr))
	else:
		pts.append(Vector2(x1, y0))
	if br > 0.5:
		pts.append(Vector2(x1, y1 - br))
		pts.append(Vector2(x1 - br, y1))
	else:
		pts.append(Vector2(x1, y1))
	if bl > 0.5:
		pts.append(Vector2(x0 + bl, y1))
		pts.append(Vector2(x0, y1 - bl))
	else:
		pts.append(Vector2(x0, y1))
	if tl > 0.5:
		pts.append(Vector2(x0, y0 + tl))
	return pts


static func draw_cyber_armor_plate(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_CYBER_CYAN,
	secondary: Color = COL_ENTROPY_GOLD,
	fill_col: Color = COL_NEBULA_GLASS,
	cut_tl: float = 18.0,
	cut_br: float = 22.0,
	telemetry_tag: String = "",
	show_hazards: bool = true,
	show_astrolabe: bool = true
) -> void:
	if canvas == null or rect.size.x < 12.0 or rect.size.y < 12.0:
		return
	var cut_tr: float = minf(8.0, cut_tl * 0.45)
	var cut_bl: float = minf(8.0, cut_br * 0.40)

	# 1. Grounded hand-inked drop shadow
	var sh_rect: Rect2 = Rect2(rect.position + Vector2(0.0, 4.0), rect.size)
	safe_draw_poly(canvas, make_cut_poly(sh_rect, cut_tl, cut_tr, cut_br, cut_bl), Color(0.01, 0.02, 0.04, 0.54))

	# 2. Translucent nebula-glass body
	var outer_poly: PackedVector2Array = make_cut_poly(rect, cut_tl, cut_tr, cut_br, cut_bl)
	safe_draw_poly(canvas, outer_poly, fill_col)

	# 3. Subtle upper specular glass sheen
	var sheen_h: float = minf(34.0, rect.size.y * 0.28)
	var sheen_rect: Rect2 = Rect2(rect.position + Vector2(2.0, 2.0), Vector2(rect.size.x - 4.0, sheen_h))
	safe_draw_poly(canvas, make_cut_poly(sheen_rect, maxf(0.0, cut_tl - 2.0), maxf(0.0, cut_tr - 1.0), 0.0, 0.0), Color(accent.r * 0.35 + 0.12, accent.g * 0.35 + 0.16, accent.b * 0.35 + 0.24, 0.11))

	# 4. Subtle cosmic astrolabe arc + drifting micro star-dust specks inside large panels
	if show_astrolabe and rect.size.x >= 180.0 and rect.size.y >= 100.0:
		var arc_c: Vector2 = Vector2(rect.end.x - minf(rect.size.x * 0.22, 110.0), rect.position.y + minf(rect.size.y * 0.32, 95.0))
		var arc_r: float = minf(rect.size.x, rect.size.y) * 0.34
		canvas.draw_arc(arc_c, arc_r, 0.0, TAU, 48, Color(secondary.r, secondary.g, secondary.b, 0.08), 1.1, true)
		canvas.draw_arc(arc_c, arc_r * 0.68, -0.4, PI * 1.25, 32, Color(accent.r, accent.g, accent.b, 0.09), 1.0, true)
		# Deterministic cosmic dust specks
		for si: int in range(10):
			var sx: float = rect.position.x + 18.0 + fmod(float(si * 73 + 19), maxf(16.0, rect.size.x - 36.0))
			var sy: float = rect.position.y + 16.0 + fmod(float(si * 47 + 29), maxf(16.0, rect.size.y - 32.0))
			var sc: Color = accent if (si % 3 == 0) else (secondary if (si % 3 == 1) else COL_COSMIC_VIOLET)
			canvas.draw_circle(Vector2(sx, sy), 1.3 if (si % 2 == 0) else 0.9, Color(sc.r, sc.g, sc.b, 0.22))

	# 5. Stepped cyber-header notch bar along top edge
	var notch_w: float = clampf(rect.size.x * 0.26, 48.0, 180.0)
	if rect.size.x >= 120.0:
		var nx0: float = rect.position.x + cut_tl + 8.0
		var ny0: float = rect.position.y + 2.0
		var notch_poly: PackedVector2Array = PackedVector2Array([
			Vector2(nx0, ny0),
			Vector2(nx0 + notch_w, ny0),
			Vector2(nx0 + notch_w - 7.0, ny0 + 5.0),
			Vector2(nx0 + 5.0, ny0 + 5.0),
		])
		safe_draw_poly(canvas, notch_poly, Color(accent.r, accent.g, accent.b, 0.45))

	# 6. 45° cyberpunk hazard stripes (///) near top-right corner
	if show_hazards and rect.size.x >= 160.0 and rect.size.y >= 46.0:
		var hx_base: float = rect.end.x - cut_tr - 14.0
		var hy_top: float = rect.position.y + 5.0
		var hy_bot: float = rect.position.y + 12.0
		for hi: int in range(4):
			var hx: float = hx_base - float(hi) * 8.0
			canvas.draw_line(Vector2(hx, hy_top), Vector2(hx - 6.0, hy_bot), Color(secondary.r, secondary.g, secondary.b, 0.55), 2.0, true)

	# 7. Brushed gunmetal inner bevel (inset 3px)
	var inner_r: Rect2 = rect.grow(-3.0)
	if inner_r.size.x > 10.0 and inner_r.size.y > 10.0:
		var inner_poly: PackedVector2Array = make_cut_poly(inner_r, maxf(0.0, cut_tl - 2.0), maxf(0.0, cut_tr - 1.5), maxf(0.0, cut_br - 2.0), maxf(0.0, cut_bl - 1.5))
		var inner_ring: PackedVector2Array = inner_poly.duplicate()
		inner_ring.append(inner_poly[0])
		canvas.draw_polyline(inner_ring, Color(COL_GUNMETAL_BEVEL.r, COL_GUNMETAL_BEVEL.g, COL_GUNMETAL_BEVEL.b, 0.90), 1.5, true)

	# 8. Hand-inked deep contour (2.5px #05070D) + metallic hairline
	var outer_ring: PackedVector2Array = outer_poly.duplicate()
	outer_ring.append(outer_poly[0])
	canvas.draw_polyline(outer_ring, COL_INK_DEEP, 2.8, true)
	canvas.draw_polyline(outer_ring, Color(accent.r, accent.g, accent.b, 0.42), 1.2, true)

	# 9. Glowing neon edge light-bars (TL chamfer + BR chamfer)
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = rect.end.x
	var y1: float = rect.end.y
	if cut_tl >= 4.0:
		var tl_a: Vector2 = Vector2(x0, y0 + cut_tl)
		var tl_b: Vector2 = Vector2(x0 + cut_tl, y0)
		var tl_c: Vector2 = Vector2(x0 + cut_tl + minf(44.0, rect.size.x * 0.20), y0)
		var tl_pts: PackedVector2Array = PackedVector2Array([tl_a, tl_b, tl_c])
		canvas.draw_polyline(tl_pts, Color(accent.r, accent.g, accent.b, 0.34), 5.5, true)
		canvas.draw_polyline(tl_pts, accent, 2.2, true)
	if cut_br >= 4.0:
		var br_a: Vector2 = Vector2(x1, y1 - cut_br - minf(26.0, rect.size.y * 0.16))
		var br_b: Vector2 = Vector2(x1, y1 - cut_br)
		var br_c: Vector2 = Vector2(x1 - cut_br, y1)
		var br_d: Vector2 = Vector2(x1 - cut_br - minf(44.0, rect.size.x * 0.20), y1)
		var br_pts: PackedVector2Array = PackedVector2Array([br_a, br_b, br_c, br_d])
		canvas.draw_polyline(br_pts, Color(secondary.r, secondary.g, secondary.b, 0.32), 5.0, true)
		canvas.draw_polyline(br_pts, secondary, 2.0, true)

	# 10. Micro telemetry header tag (inset +7px below top border & stepped notch for crisp separation)
	if telemetry_tag != "" and rect.size.x >= 180.0:
		var mf: Font = get_cyber_mono_font()
		if mf != null:
			var tpos: Vector2 = Vector2(rect.position.x + cut_tl + 12.0, rect.position.y + 20.0)
			canvas.draw_string_outline(mf, tpos, telemetry_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 2, COL_INK_DEEP)
			canvas.draw_string(mf, tpos, telemetry_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(accent.r, accent.g, accent.b, 0.88))


## Asymmetric 45° cut-corner Cyber-Cosmos Armor PanelContainer.
class CyberArmorPanel:
	extends PanelContainer
	var accent_color: Color = V2MetaUiChrome.COL_CYBER_CYAN
	var secondary_color: Color = V2MetaUiChrome.COL_ENTROPY_GOLD
	var fill_color: Color = V2MetaUiChrome.COL_NEBULA_GLASS
	var cut_tl: float = 18.0
	var cut_br: float = 22.0
	var telemetry_tag: String = ""
	var show_hazards: bool = true
	var show_astrolabe: bool = true
	var header_plate_enabled: bool = false

	func configure(
		p_accent: Color = V2MetaUiChrome.COL_CYBER_CYAN,
		p_secondary: Color = V2MetaUiChrome.COL_ENTROPY_GOLD,
		p_fill: Color = V2MetaUiChrome.COL_NEBULA_GLASS,
		pad_h: int = 14,
		pad_v: int = 10,
		p_cut_tl: float = 18.0,
		p_cut_br: float = 22.0,
		p_tag: String = "",
		p_hazards: bool = true,
		p_astrolabe: bool = true
	) -> void:
		accent_color = p_accent
		secondary_color = p_secondary
		fill_color = p_fill
		cut_tl = p_cut_tl
		cut_br = p_cut_br
		telemetry_tag = p_tag
		show_hazards = p_hazards
		show_astrolabe = p_astrolabe
		var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
		empty_sb.content_margin_left = float(pad_h)
		empty_sb.content_margin_right = float(pad_h)
		empty_sb.content_margin_top = maxf(float(pad_v + 12), 22.0) if p_tag != "" else float(pad_v)
		empty_sb.content_margin_bottom = float(pad_v)
		add_theme_stylebox_override("panel", empty_sb)
		queue_redraw()

	func _draw() -> void:
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		V2MetaUiChrome.draw_cyber_armor_plate(
			self, r, accent_color, secondary_color, fill_color,
			cut_tl, cut_br, telemetry_tag, show_hazards, show_astrolabe
		)
		if header_plate_enabled:
			if r.size.x >= 200.0:
				CommercialUiTheme.draw_nine_patch_plate_by_name(
					self,
					"cyber_header_banner_plate.png",
					Rect2(Vector2(10.0, 2.0), Vector2(r.size.x - 20.0, minf(52.0, r.size.y * 0.14))),
					Color(1.0, 1.0, 1.0, 0.36)
				)


## Custom-drawn 45° cut-corner cyber plate child rendered behind any Button's text/children.
class CyberButtonPlate:
	extends Control
	var accent_color: Color = V2MetaUiChrome.COL_CYBER_CYAN
	var active_color: Color = V2MetaUiChrome.COL_ENTROPY_GOLD
	var base_fill: Color = Color(0.042, 0.088, 0.142, 0.88)
	var active_fill: Color = Color(0.16, 0.12, 0.05, 0.94)
	var cut_tl: float = 11.0
	var cut_br: float = 12.0
	var is_engage_cta: bool = false
	var spine_color: Color = Color.TRANSPARENT

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		show_behind_parent = true

	func _draw() -> void:
		var btn: BaseButton = get_parent() as BaseButton
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		if r.size.x < 8.0 or r.size.y < 8.0:
			return
		var disabled: bool = (btn != null and btn.disabled)
		var hovered: bool = (btn != null and btn.is_hovered() and not disabled)
		var pressed: bool = (btn != null and (btn.button_pressed or btn.is_pressed()) and not disabled)

		var fill: Color = base_fill
		var rim: Color = accent_color
		if disabled:
			fill = Color(0.028, 0.042, 0.064, 0.72)
			rim = Color("#34455A")
		elif pressed:
			fill = active_fill
			rim = active_color
		elif hovered:
			fill = base_fill.lightened(0.14)
			rim = active_color.lerp(accent_color, 0.35)

		var poly: PackedVector2Array = V2MetaUiChrome.make_cut_poly(r, cut_tl, minf(5.0, cut_tl * 0.45), cut_br, minf(5.0, cut_br * 0.45))
		V2MetaUiChrome.safe_draw_poly(self, poly, fill)

		# Optional Track D painted engage plate texture on primary CTA triggers (manifest 3-slice 136/44/136/44)
		if is_engage_cta and not disabled:
			var ptex: Texture2D = V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_ENGAGE_PATH)
			if ptex != null:
				CommercialUiTheme.draw_nine_patch_plate(
					self,
					ptex,
					r,
					136.0, 44.0, 136.0, 44.0,
					Color(1.12, 1.08, 1.02, 0.94) if hovered else Color(0.96, 0.98, 1.0, 0.88)
				)
				return

		# Upper specular band
		var top_r: Rect2 = Rect2(Vector2(2.0, 2.0), Vector2(r.size.x - 4.0, r.size.y * 0.36))
		V2MetaUiChrome.safe_draw_poly(self, V2MetaUiChrome.make_cut_poly(top_r, maxf(0.0, cut_tl - 2.0), 3.0, 0.0, 0.0), Color(rim.r, rim.g, rim.b, 0.16 if (hovered or pressed) else 0.08))

		# Optional elemental / category neon left spine
		if spine_color.a > 0.05:
			var sp_poly: PackedVector2Array = PackedVector2Array([
				Vector2(2.0, cut_tl + 2.0),
				Vector2(6.0, cut_tl + 2.0),
				Vector2(6.0, r.size.y - 5.0),
				Vector2(2.0, r.size.y - 7.0),
			])
			V2MetaUiChrome.safe_draw_poly(self, sp_poly, spine_color)

		# Inner gunmetal bevel
		var ir: Rect2 = r.grow(-2.5)
		if ir.size.x > 6.0 and ir.size.y > 6.0:
			var ip: PackedVector2Array = V2MetaUiChrome.make_cut_poly(ir, maxf(0.0, cut_tl - 2.0), 3.0, maxf(0.0, cut_br - 2.0), 3.0)
			var iring: PackedVector2Array = ip.duplicate()
			iring.append(ip[0])
			draw_polyline(iring, Color(V2MetaUiChrome.COL_GUNMETAL_BEVEL.r, V2MetaUiChrome.COL_GUNMETAL_BEVEL.g, V2MetaUiChrome.COL_GUNMETAL_BEVEL.b, 0.78), 1.2, true)

		# Hand-inked dark contour + neon rim
		var ring: PackedVector2Array = poly.duplicate()
		ring.append(poly[0])
		draw_polyline(ring, V2MetaUiChrome.COL_INK_DEEP, 2.4, true)
		draw_polyline(ring, Color(rim.r, rim.g, rim.b, 0.92 if (hovered or pressed) else 0.62), 1.5, true)

		# Glowing chamfer accents
		if not disabled and cut_tl >= 4.0:
			var glow_a: float = 0.44 if (hovered or pressed) else 0.24
			var tl_bar: PackedVector2Array = PackedVector2Array([
				Vector2(0.0, cut_tl),
				Vector2(cut_tl, 0.0),
				Vector2(cut_tl + minf(22.0, r.size.x * 0.22), 0.0),
			])
			draw_polyline(tl_bar, Color(rim.r, rim.g, rim.b, glow_a), 4.0, true)
			draw_polyline(tl_bar, rim, 1.8, true)


static func style_cyber_button(
	btn: Button,
	accent: Color = COL_CYBER_CYAN,
	active_col: Color = COL_ENTROPY_GOLD,
	base_fill: Color = Color(0.042, 0.090, 0.145, 0.90),
	pad_h: int = 12,
	pad_v: int = 6,
	cut_tl: float = 11.0,
	cut_br: float = 12.0,
	is_cta: bool = false,
	spine: Color = Color.TRANSPARENT
) -> CyberButtonPlate:
	if btn == null:
		return null
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	var eff_pad_h: int = maxi(pad_h, 24) if is_cta else pad_h
	var eff_pad_v: int = maxi(pad_v, 8) if is_cta else pad_v
	empty.content_margin_left = float(eff_pad_h)
	empty.content_margin_right = float(eff_pad_h)
	empty.content_margin_top = float(eff_pad_v)
	empty.content_margin_bottom = float(eff_pad_v)
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("focus", empty)
	btn.add_theme_stylebox_override("disabled", empty)
	btn.add_theme_font_override("font", get_cyber_display_font() if is_cta else get_cyber_body_font())
	btn.add_theme_color_override("font_color", active_col if is_cta else Color("#EFF7FF"))
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", active_col)
	btn.add_theme_color_override("font_focus_color", active_col)
	btn.add_theme_color_override("font_disabled_color", Color("#5B6E82"))
	btn.add_theme_color_override("font_outline_color", COL_INK_DEEP)
	btn.add_theme_constant_override("outline_size", 3)

	var existing: CyberButtonPlate = btn.get_node_or_null("CyberButtonPlate") as CyberButtonPlate
	var plate: CyberButtonPlate = existing if existing != null else CyberButtonPlate.new()
	plate.name = "CyberButtonPlate"
	plate.accent_color = accent
	plate.active_color = active_col
	plate.base_fill = base_fill
	plate.active_fill = Color(active_col.r * 0.24, active_col.g * 0.18, active_col.b * 0.08, 0.94)
	plate.cut_tl = cut_tl
	plate.cut_br = cut_br
	plate.is_engage_cta = is_cta
	plate.spine_color = spine
	if existing == null:
		btn.add_child(plate)
		btn.mouse_entered.connect(func() -> void: plate.queue_redraw())
		btn.mouse_exited.connect(func() -> void: plate.queue_redraw())
		btn.button_down.connect(func() -> void: plate.queue_redraw())
		btn.button_up.connect(func() -> void: plate.queue_redraw())
		btn.toggled.connect(func(_p: bool) -> void: plate.queue_redraw())
	plate.queue_redraw()
	return plate


## Enhanced Cosmic × Cyberpunk Astrolabe Backdrop with drifting star dust & neon HUD brackets.
class TitaniumAstrolabeBackdrop:
	extends Control
	var bg_path: String = ""
	var accent_color: Color = V2MetaUiChrome.COL_CYBER_CYAN
	var gold_color: Color = V2MetaUiChrome.COL_ENTROPY_GOLD
	var _tex: Texture2D = null
	var _t: float = 0.0

	func setup(p_bg_path: String, p_accent: Color = V2MetaUiChrome.COL_CYBER_CYAN) -> void:
		bg_path = p_bg_path
		accent_color = p_accent
		if bg_path != "" and ResourceLoader.exists(bg_path):
			_tex = ResourceLoader.load(bg_path) as Texture2D
		queue_redraw()

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		if sz.x <= 4.0 or sz.y <= 4.0:
			return
		var rect: Rect2 = Rect2(Vector2.ZERO, sz)
		if _tex != null:
			draw_texture_rect(_tex, rect, false, Color.WHITE)
			# Translucent cosmic-indigo nebula veil so painted art glows clearly underneath
			draw_rect(rect, Color(0.014, 0.024, 0.052, 0.34))
		else:
			draw_rect(rect, Color(0.016, 0.028, 0.058, 0.96))
			# Subtle diagonal nebula energy wash
			draw_circle(Vector2(sz.x * 0.25, sz.y * 0.28), minf(sz.x, sz.y) * 0.48, Color(V2MetaUiChrome.COL_COSMIC_VIOLET.r, V2MetaUiChrome.COL_COSMIC_VIOLET.g, V2MetaUiChrome.COL_COSMIC_VIOLET.b, 0.07))
			draw_circle(Vector2(sz.x * 0.72, sz.y * 0.68), minf(sz.x, sz.y) * 0.45, Color(accent_color.r, accent_color.g, accent_color.b, 0.06))
			# Cyber-tactical blueprint grid
			var step: float = 52.0
			var gx: float = 0.0
			while gx < sz.x:
				draw_line(Vector2(gx, 0.0), Vector2(gx, sz.y), Color(accent_color.r, accent_color.g, accent_color.b, 0.042), 1.0)
				gx += step
			var gy: float = 0.0
			while gy < sz.y:
				draw_line(Vector2(0.0, gy), Vector2(sz.x, gy), Color(accent_color.r, accent_color.g, accent_color.b, 0.042), 1.0)
				gy += step

		# Cosmic Astrolabe Orbital Rings + Drifting Star Dust (always visible over art at tasteful alpha)
		var ctr: Vector2 = Vector2(sz.x * 0.42, sz.y * 0.52)
		var base_r: float = minf(sz.x, sz.y) * 0.42
		for ring_mult: float in [0.48, 0.76, 1.04, 1.32]:
			var rr: float = base_r * ring_mult
			draw_arc(ctr, rr, 0.0, TAU, 88, Color(gold_color.r, gold_color.g, gold_color.b, 0.085), 1.2, true)
		var rot: float = _t * 0.045
		for ti: int in range(36):
			var ang: float = rot + TAU * float(ti) / 36.0
			var r0: float = base_r * 0.96
			var r1: float = base_r * (1.04 if (ti % 3 == 0) else 1.00)
			draw_line(ctr + Vector2(cos(ang), sin(ang)) * r0, ctr + Vector2(cos(ang), sin(ang)) * r1, Color(accent_color.r, accent_color.g, accent_color.b, 0.16 if (ti % 3 == 0) else 0.08), 1.2, true)

		# Subtle twinkling deep-space star dust
		for si: int in range(28):
			var sx: float = fmod(float(si * 179 + 67) + _t * (2.0 + float(si % 4)), sz.x)
			var sy: float = fmod(float(si * 113 + 41), sz.y)
			var tw: float = 0.25 + 0.35 * sin(_t * 1.8 + float(si) * 0.9)
			var scol: Color = accent_color if (si % 3 == 0) else (gold_color if (si % 3 == 1) else V2MetaUiChrome.COL_COSMIC_VIOLET)
			draw_circle(Vector2(sx, sy), 1.5 if (si % 4 == 0) else 1.0, Color(scol.r, scol.g, scol.b, tw))

		# Outer 45° cyberpunk viewport HUD brackets
		var pad: float = 10.0
		var clen: float = 34.0
		var bcol: Color = Color(accent_color.r, accent_color.g, accent_color.b, 0.72)
		var gcol: Color = Color(gold_color.r, gold_color.g, gold_color.b, 0.72)
		draw_polyline(PackedVector2Array([Vector2(pad, pad + clen), Vector2(pad, pad + 10.0), Vector2(pad + 10.0, pad), Vector2(pad + clen, pad)]), bcol, 2.2, true)
		draw_polyline(PackedVector2Array([Vector2(sz.x - pad - clen, pad), Vector2(sz.x - pad - 10.0, pad), Vector2(sz.x - pad, pad + 10.0), Vector2(sz.x - pad, pad + clen)]), gcol, 2.2, true)
		draw_polyline(PackedVector2Array([Vector2(pad, sz.y - pad - clen), Vector2(pad, sz.y - pad - 10.0), Vector2(pad + 10.0, sz.y - pad), Vector2(pad + clen, sz.y - pad)]), gcol, 2.2, true)
		draw_polyline(PackedVector2Array([Vector2(sz.x - pad - clen, sz.y - pad), Vector2(sz.x - pad - 10.0, sz.y - pad), Vector2(sz.x - pad, sz.y - pad - 10.0), Vector2(sz.x - pad, sz.y - pad - clen)]), bcol, 2.2, true)


## Faceted crystalline planetary specimen gem badge (used in Tab 1 Specialty Vault & Scanner).
class SpecimenPrismBadge:
	extends Control
	var gem_color: Color = V2MetaUiChrome.COL_COSMIC_VIOLET
	var is_active_alert: bool = false
	var _t: float = 0.0

	func setup(p_color: Color, p_size: float = 38.0, p_alert: bool = false) -> void:
		gem_color = p_color
		is_active_alert = p_alert
		custom_minimum_size = Vector2(p_size, p_size)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.44
		if r < 4.0:
			return
		var pulse: float = 0.80 + 0.20 * sin(_t * 3.2)
		# Outer neon aura
		draw_circle(c, r * 1.08, Color(gem_color.r, gem_color.g, gem_color.b, 0.18 * pulse))
		# Optional hex socket plate from Track D (strict 1:1 aspect, crystal fits cleanly inside r=24.2% cavity)
		var htex: Texture2D = V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_HEX_SOCKET_PATH)
		var gem_r: float = r
		if htex != null:
			var hsz: float = minf(size.x, size.y)
			draw_texture_rect(htex, Rect2(c - Vector2(hsz * 0.5, hsz * 0.5), Vector2(hsz, hsz)), false, Color(gem_color.r, gem_color.g, gem_color.b, 0.88).lerp(Color.WHITE, 0.35))
			gem_r = hsz * 0.235
		# Rotating scanner arc
		var a0: float = _t * (1.2 if is_active_alert else 0.45)
		draw_arc(c, r * 1.02, a0, a0 + PI * 0.72, 20, Color(gem_color.r, gem_color.g, gem_color.b, 0.82), 1.6, true)
		draw_arc(c, r * 1.02, a0 + PI, a0 + PI * 1.65, 20, Color(1.0, 0.96, 0.82, 0.60), 1.3, true)

		# Multi-faceted prism crystal (6-point elongated hexagon)
		var top_pt: Vector2 = c + Vector2(0.0, -gem_r * 0.92)
		var tr_pt: Vector2 = c + Vector2(gem_r * 0.66, -gem_r * 0.34)
		var br_pt: Vector2 = c + Vector2(gem_r * 0.66, gem_r * 0.34)
		var bot_pt: Vector2 = c + Vector2(0.0, gem_r * 0.92)
		var bl_pt: Vector2 = c + Vector2(-gem_r * 0.66, gem_r * 0.34)
		var tl_pt: Vector2 = c + Vector2(-gem_r * 0.66, -gem_r * 0.34)
		var outer_hex: PackedVector2Array = PackedVector2Array([top_pt, tr_pt, br_pt, bot_pt, bl_pt, tl_pt])

		# Dark shadow base + faceted light/dark planes
		V2MetaUiChrome.safe_draw_poly(self, outer_hex, gem_color.darkened(0.32))
		V2MetaUiChrome.safe_draw_poly(self, PackedVector2Array([top_pt, tr_pt, c, tl_pt]), gem_color.lightened(0.38))
		V2MetaUiChrome.safe_draw_poly(self, PackedVector2Array([tl_pt, c, bl_pt]), gem_color.lightened(0.14))
		V2MetaUiChrome.safe_draw_poly(self, PackedVector2Array([tr_pt, br_pt, c]), gem_color.darkened(0.12))
		V2MetaUiChrome.safe_draw_poly(self, PackedVector2Array([bl_pt, c, br_pt, bot_pt]), gem_color.darkened(0.42))

		# Inner bright prism core
		var inner_dia: PackedVector2Array = PackedVector2Array([
			c + Vector2(0.0, -gem_r * 0.42),
			c + Vector2(gem_r * 0.28, 0.0),
			c + Vector2(0.0, gem_r * 0.42),
			c + Vector2(-gem_r * 0.28, 0.0),
		])
		V2MetaUiChrome.safe_draw_poly(self, inner_dia, Color(1.0, 0.98, 0.92, 0.72 * pulse))

		# Crisp facet lines & hand-inked outer contour
		var ring: PackedVector2Array = outer_hex.duplicate()
		ring.append(outer_hex[0])
		draw_polyline(ring, V2MetaUiChrome.COL_INK_DEEP, 2.4, true)
		draw_polyline(ring, gem_color.lightened(0.48), 1.3, true)
		draw_line(top_pt, bot_pt, Color(1.0, 1.0, 1.0, 0.35), 1.0, true)
		draw_line(tl_pt, br_pt, Color(1.0, 1.0, 1.0, 0.22), 0.9, true)


## Glowing Holographic Pedestal Card Display for the 192-Card Master Codex right dossier.
class HoloPedestalCardDisplay:
	extends Control
	var _art: TextureRect = null
	var _cost_lbl: Label = null
	var _accent: Color = V2MetaUiChrome.COL_CYBER_CYAN
	var _is_mythic: bool = false
	var _t: float = 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(142.0, 182.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art = TextureRect.new()
		_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.anchor_left = 0.10
		_art.anchor_top = 0.05
		_art.anchor_right = 0.90
		_art.anchor_bottom = 0.82
		add_child(_art)

		_cost_lbl = Label.new()
		_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_cost_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_cost_lbl.anchor_left = 0.0
		_cost_lbl.anchor_top = 0.0
		_cost_lbl.offset_left = 6.0
		_cost_lbl.offset_top = 4.0
		_cost_lbl.offset_right = 38.0
		_cost_lbl.offset_bottom = 36.0
		_cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		V2MetaUiChrome.style_cyber_title(_cost_lbl, 16, Color("#FFF9E8"), V2MetaUiChrome.COL_CYBER_CYAN)
		add_child(_cost_lbl)

	func set_card_visual(tex: Texture2D, cost: int, accent: Color, is_mythic: bool = false) -> void:
		_accent = accent
		_is_mythic = is_mythic
		if _art != null:
			_art.texture = tex
		if _cost_lbl != null:
			_cost_lbl.text = str(cost)
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		if sz.x < 30.0 or sz.y < 40.0:
			return
		var rim: Color = V2MetaUiChrome.COL_ENTROPY_GOLD if _is_mythic else _accent
		var ped_c: Vector2 = Vector2(sz.x * 0.5, sz.y * 0.90)
		var pulse: float = 0.78 + 0.22 * sin(_t * 3.0)

		# Optional Track D holographic pedestal ring texture (strict 2:1 aspect, anchor at y=57.8%)
		var ptex: Texture2D = V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_PEDESTAL_PATH)
		if ptex != null:
			var ped_w: float = sz.x * 1.06
			var ped_h: float = ped_w * 0.50
			var ped_top: float = minf(sz.y * 0.85 - ped_h * 0.578, sz.y - ped_h)
			draw_texture_rect(ptex, Rect2(sz.x * 0.5 - ped_w * 0.5, ped_top, ped_w, ped_h), false, Color(rim.r, rim.g, rim.b, 0.90).lerp(Color.WHITE, 0.45))

		# Upward holographic projection cone
		var beam: PackedVector2Array = PackedVector2Array([
			Vector2(sz.x * 0.14, sz.y * 0.16),
			Vector2(sz.x * 0.86, sz.y * 0.16),
			Vector2(sz.x * 0.92, sz.y * 0.89),
			Vector2(sz.x * 0.08, sz.y * 0.89),
		])
		V2MetaUiChrome.safe_draw_poly(self, beam, Color(rim.r, rim.g, rim.b, 0.11 * pulse))

		# Concentric holographic projection ellipses at base
		for ei: int in range(3):
			var rx: float = sz.x * (0.44 - float(ei) * 0.10)
			var ry: float = 11.0 - float(ei) * 2.8
			var pts: PackedVector2Array = PackedVector2Array()
			for s: int in range(33):
				var a: float = TAU * float(s) / 32.0
				pts.append(ped_c + Vector2(cos(a) * rx, sin(a) * ry))
			draw_polyline(pts, Color(rim.r, rim.g, rim.b, (0.72 - float(ei) * 0.18) * pulse), 1.8 if ei == 0 else 1.2, true)

		# Framed chamfered card bezel around illustration
		var fr: Rect2 = Rect2(sz.x * 0.08, sz.y * 0.03, sz.x * 0.84, sz.y * 0.81)
		var fpoly: PackedVector2Array = V2MetaUiChrome.make_cut_poly(fr, 14.0, 8.0, 14.0, 8.0)
		V2MetaUiChrome.safe_draw_poly(self, fpoly, Color(0.020, 0.036, 0.068, 0.86))
		var fring: PackedVector2Array = fpoly.duplicate()
		fring.append(fpoly[0])
		draw_polyline(fring, V2MetaUiChrome.COL_INK_DEEP, 3.0, true)
		draw_polyline(fring, rim, 2.0, true)

		# Angular Cost Crystal Socket (top-left)
		var cc: Vector2 = Vector2(22.0, 20.0)
		var cr: float = 15.0
		var cpoly: PackedVector2Array = PackedVector2Array([
			cc + Vector2(0.0, -cr),
			cc + Vector2(cr * 0.88, -cr * 0.35),
			cc + Vector2(cr * 0.88, cr * 0.35),
			cc + Vector2(0.0, cr),
			cc + Vector2(-cr * 0.88, cr * 0.35),
			cc + Vector2(-cr * 0.88, -cr * 0.35),
		])
		V2MetaUiChrome.safe_draw_poly(self, cpoly, rim.darkened(0.45))
		var cring: PackedVector2Array = cpoly.duplicate()
		cring.append(cpoly[0])
		draw_polyline(cring, V2MetaUiChrome.COL_INK_DEEP, 2.6, true)
		draw_polyline(cring, rim.lightened(0.35), 1.6, true)


## Angled CCG Mini-Card Art Cartridge for Tab 3 (5x30 Deck Builder Collection & Active Deck lists).
## Renders a cropped panoramic strip of the card's painted artwork with smooth dark gradient fade,
## bold outlined CJK title, glowing angular elemental cost crystal, and chamfered action trigger.
class MiniCardArtCartridge:
	extends Control
	var card_tex: Texture2D = null
	var element_color: Color = V2MetaUiChrome.COL_CYBER_CYAN
	var rarity_color: Color = V2MetaUiChrome.COL_ENTROPY_GOLD
	var card_cost: int = 1
	var is_mythic: bool = false
	var is_dimmed: bool = false

	func setup(
		p_tex: Texture2D,
		p_title: String,
		p_subtitle: String,
		p_cost: int,
		p_elem_col: Color,
		p_rarity_col: Color,
		p_count_text: String,
		p_btn_text: String,
		p_btn_disabled: bool,
		p_on_action: Callable,
		p_is_mythic: bool = false
	) -> void:
		card_tex = p_tex
		card_cost = p_cost
		element_color = p_elem_col
		rarity_color = p_rarity_col
		is_mythic = p_is_mythic
		is_dimmed = p_btn_disabled
		custom_minimum_size = Vector2(0.0, 44.0)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_PASS

		var hb: HBoxContainer = HBoxContainer.new()
		hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hb.offset_left = 44.0
		hb.offset_right = -6.0
		hb.offset_top = 4.0
		hb.offset_bottom = -4.0
		hb.add_theme_constant_override("separation", 6)
		hb.mouse_filter = Control.MOUSE_FILTER_PASS
		add_child(hb)

		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.alignment = BoxContainer.ALIGNMENT_CENTER
		tvb.add_theme_constant_override("separation", 0)
		tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tvb)

		var title_l: Label = Label.new()
		title_l.text = p_title
		title_l.clip_text = true
		title_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		V2MetaUiChrome.style_cyber_label(title_l, 13, Color("#FFF7E4") if not is_dimmed else Color("#8EA2B2"), true)
		tvb.add_child(title_l)

		if p_subtitle != "":
			var sub_l: Label = Label.new()
			sub_l.text = p_subtitle
			sub_l.clip_text = true
			sub_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			V2MetaUiChrome.style_cyber_label(sub_l, 10, p_elem_col.lightened(0.18) if not is_dimmed else Color("#6C8090"), false)
			tvb.add_child(sub_l)

		var cnt_l: Label = Label.new()
		cnt_l.text = p_count_text
		cnt_l.custom_minimum_size = Vector2(36.0, 0.0)
		cnt_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cnt_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		V2MetaUiChrome.style_cyber_title(cnt_l, 13, p_rarity_col if not is_dimmed else Color("#6E8292"), p_elem_col)
		hb.add_child(cnt_l)

		var act_b: Button = Button.new()
		act_b.text = p_btn_text
		act_b.custom_minimum_size = Vector2(58.0, 30.0)
		act_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_b.disabled = p_btn_disabled
		act_b.add_theme_font_size_override("font_size", 12)
		V2MetaUiChrome.style_cyber_button(act_b, p_elem_col, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.05, 0.11, 0.17, 0.94), 6, 2, 7.0, 7.0, false)
		act_b.pressed.connect(p_on_action)
		hb.add_child(act_b)
		queue_redraw()

	func _draw() -> void:
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		if r.size.x < 40.0 or r.size.y < 20.0:
			return
		var rim: Color = V2MetaUiChrome.COL_ENTROPY_GOLD if is_mythic else element_color
		var poly: PackedVector2Array = V2MetaUiChrome.make_cut_poly(r, 10.0, 5.0, 12.0, 5.0)
		V2MetaUiChrome.safe_draw_poly(self, poly, Color(0.025, 0.048, 0.088, 0.94))

		# Panoramic cropped strip of painted card artwork across center-right
		if card_tex != null:
			var tw: float = maxf(1.0, float(card_tex.get_width()))
			var th: float = maxf(1.0, float(card_tex.get_height()))
			# Crop upper-middle focal band of card illustration (keeps face/action focal point!)
			var crop_h: float = th * 0.34
			var crop_y: float = th * 0.18
			var src_r: Rect2 = Rect2(0.0, crop_y, tw, crop_h)
			var dst_x: float = r.size.x * 0.30
			var dst_w: float = maxf(24.0, r.size.x - dst_x - 66.0)
			var dst_r: Rect2 = Rect2(dst_x, 2.0, dst_w, r.size.y - 4.0)
			var art_a: float = 0.42 if is_dimmed else 0.78
			draw_texture_rect_region(card_tex, dst_r, src_r, Color(1.0, 1.0, 1.0, art_a))

			# Smooth multi-band dark gradient fade from left under text & right under count/button
			var fade_w: float = dst_w * 0.52
			var steps: int = 8
			for si: int in range(steps):
				var t0: float = float(si) / float(steps)
				var a: float = (1.0 - t0) * (1.0 - t0) * 0.92
				draw_rect(Rect2(dst_x + t0 * fade_w, 2.0, fade_w / float(steps) + 1.0, r.size.y - 4.0), Color(0.024, 0.045, 0.082, a), true)
			# Right-side subtle dark mask for crisp count badge legibility
			draw_rect(Rect2(dst_x + dst_w - 22.0, 2.0, 24.0, r.size.y - 4.0), Color(0.024, 0.045, 0.082, 0.72), true)

		# Elemental neon spine on left edge
		V2MetaUiChrome.safe_draw_poly(self, PackedVector2Array([
			Vector2(2.0, 10.0), Vector2(6.5, 10.0), Vector2(6.5, r.size.y - 4.0), Vector2(2.0, r.size.y - 6.0)
		]), rim if not is_dimmed else rim.darkened(0.45))

		# Angular Cost Crystal Hex Badge on left
		var cc: Vector2 = Vector2(24.0, r.size.y * 0.5)
		var cr: float = minf(14.5, r.size.y * 0.36)
		var cpoly: PackedVector2Array = PackedVector2Array([
			cc + Vector2(0.0, -cr),
			cc + Vector2(cr * 0.88, -cr * 0.38),
			cc + Vector2(cr * 0.88, cr * 0.38),
			cc + Vector2(0.0, cr),
			cc + Vector2(-cr * 0.88, cr * 0.38),
			cc + Vector2(-cr * 0.88, -cr * 0.38),
		])
		V2MetaUiChrome.safe_draw_poly(self, cpoly, rim.darkened(0.50))
		var cring: PackedVector2Array = cpoly.duplicate()
		cring.append(cpoly[0])
		draw_polyline(cring, V2MetaUiChrome.COL_INK_DEEP, 2.2, true)
		draw_polyline(cring, rim.lightened(0.32), 1.4, true)
		var df: Font = V2MetaUiChrome.get_cyber_display_font()
		if df != null:
			var cs: String = str(card_cost)
			var csz: Vector2 = df.get_string_size(cs, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
			var cpos: Vector2 = Vector2(cc.x - csz.x * 0.5, cc.y + df.get_ascent(13) * 0.38)
			draw_string_outline(df, cpos, cs, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 3, V2MetaUiChrome.COL_INK_DEEP)
			draw_string(df, cpos, cs, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#FFF9E8"))

		# Hand-inked outer contour + neon edge
		var ring: PackedVector2Array = poly.duplicate()
		ring.append(poly[0])
		draw_polyline(ring, V2MetaUiChrome.COL_INK_DEEP, 2.4, true)
		draw_polyline(ring, Color(rim.r, rim.g, rim.b, 0.36 if is_dimmed else 0.72), 1.3, true)


class ResourceCrystalIcon:
	extends Control
	var kind: String = "credits" # credits | dust | core | cards | mat
	var tint: Color = V2MetaUiChrome.COL_ENTROPY_GOLD

	func setup(p_kind: String, p_tint: Color = V2MetaUiChrome.COL_ENTROPY_GOLD, p_size: float = 22.0) -> void:
		kind = p_kind
		tint = p_tint
		custom_minimum_size = Vector2(p_size, p_size)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.44
		if r <= 2.0:
			return
		match kind:
			"credits":
				var hex: PackedVector2Array = PackedVector2Array()
				for i: int in range(6):
					var a: float = -PI * 0.5 + TAU * float(i) / 6.0
					hex.append(c + Vector2(cos(a), sin(a)) * r)
				V2MetaUiChrome.safe_draw_poly(self, hex, Color(tint.r, tint.g, tint.b, 0.36))
				var ring: PackedVector2Array = hex.duplicate()
				ring.append(hex[0])
				draw_polyline(ring, V2MetaUiChrome.COL_INK_DEEP, 3.0, true)
				draw_polyline(ring, tint, 1.8, true)
				draw_circle(c, r * 0.36, tint.lightened(0.28))
			"dust":
				var pts: PackedVector2Array = PackedVector2Array([
					c + Vector2(0.0, -r),
					c + Vector2(r * 0.74, 0.0),
					c + Vector2(0.0, r),
					c + Vector2(-r * 0.74, 0.0),
				])
				V2MetaUiChrome.safe_draw_poly(self, pts, Color(tint.r, tint.g, tint.b, 0.40))
				var closed: PackedVector2Array = pts.duplicate()
				closed.append(pts[0])
				draw_polyline(closed, V2MetaUiChrome.COL_INK_DEEP, 3.0, true)
				draw_polyline(closed, tint, 1.8, true)
				draw_line(c + Vector2(0.0, -r * 0.8), c + Vector2(0.0, r * 0.8), Color(1.0, 1.0, 1.0, 0.65), 1.2, true)
			"core":
				draw_circle(c, r * 0.46, tint)
				draw_arc(c, r * 0.78, 0.0, TAU, 28, tint, 2.0, true)
				draw_arc(c, r * 1.02, 0.3, PI * 1.15, 20, V2MetaUiChrome.COL_COSMIC_VIOLET, 1.6, true)
				draw_arc(c, r * 1.02, PI * 1.35, TAU - 0.15, 20, Color(1.0, 0.94, 0.72, 0.90), 1.6, true)
			"cards":
				draw_rect(Rect2(c.x - r * 0.65, c.y - r * 0.75, r * 1.1, r * 1.35), Color(tint.r, tint.g, tint.b, 0.28), true)
				draw_rect(Rect2(c.x - r * 0.65, c.y - r * 0.75, r * 1.1, r * 1.35), tint, false, 1.5)
				draw_rect(Rect2(c.x - r * 0.30, c.y - r * 0.55, r * 1.05, r * 1.35), Color(0.04, 0.10, 0.16, 0.96), true)
				draw_rect(Rect2(c.x - r * 0.30, c.y - r * 0.55, r * 1.05, r * 1.35), Color(1.0, 0.94, 0.78, 0.95), false, 1.6)
			_:
				var oct: PackedVector2Array = PackedVector2Array()
				for i: int in range(8):
					var a: float = TAU * float(i) / 8.0 + PI * 0.125
					var rr: float = r * (1.0 if (i % 2 == 0) else 0.76)
					oct.append(c + Vector2(cos(a), sin(a)) * rr)
				V2MetaUiChrome.safe_draw_poly(self, oct, Color(tint.r, tint.g, tint.b, 0.42))
				var ring2: PackedVector2Array = oct.duplicate()
				ring2.append(oct[0])
				draw_polyline(ring2, V2MetaUiChrome.COL_INK_DEEP, 2.8, true)
				draw_polyline(ring2, tint, 1.7, true)


static func ensure_game_data(gd: GameData = null) -> GameData:
	if gd != null:
		return gd
	var loaded: Dictionary = DataLoader.load_all("res://data")
	if bool(loaded.get("ok", false)):
		return loaded.get("data") as GameData
	return null


static func get_planet_display_name(planet_id: String, chapter_num: int = 14) -> String:
	if planet_id == "guichao":
		if chapter_num >= 14:
			return "归巢 · 终章静区"
		if chapter_num >= 8:
			return "第 13 颗 · 终章静区"
		return "未知远空坐标"
	return str(PLANET_NAMES.get(planet_id, planet_id))


static func get_element_name(elem: String) -> String:
	return str(ELEMENT_NAMES.get(elem, elem))


static func get_element_color(elem: String) -> Color:
	return ELEMENT_COLORS.get(elem, COL_ENTROPY_GOLD) as Color


static func get_rarity_name(rarity: String) -> String:
	return str(RARITY_NAMES.get(rarity, rarity))


static func get_rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, PrologueTheme.COL_TEXT) as Color


static func format_vfx_style_cn(style_id: String) -> String:
	return str(VFX_STYLE_NAMES_CN.get(style_id, "逆熵矢量特效"))


static func format_impact_pattern_cn(impact_id: String) -> String:
	return str(VFX_IMPACT_NAMES_CN.get(impact_id, "能量冲击波"))


static func format_synergy_tag_cn(tag_id: String) -> String:
	return str(SYNERGY_TAG_NAMES_CN.get(tag_id, "战术协同"))


static func infer_chapter_num(p_state: PrologueStateManager) -> int:
	if p_state == null:
		return 0
	var f: Dictionary = p_state.flags
	var ch: int = 0
	if bool(f.get("ch14_guichao_named", false)) or bool(f.get("ch14_homecoming_started", false)) or bool(f.get("ch14_complete", false)) or p_state.current_area.begins_with("home_") or p_state.current_area == "guichao_wild":
		ch = maxi(ch, 14)
	elif bool(f.get("ch13_earth_started", false)) or bool(f.get("ch13_earth_complete", false)) or p_state.current_area.begins_with("earth_"):
		ch = maxi(ch, 13)
	elif bool(f.get("ch12_kepler452_started", false)) or bool(f.get("ch12_kepler452_complete", false)) or p_state.current_area.begins_with("k452_"):
		ch = maxi(ch, 12)
	elif bool(f.get("ch11_kepler442_started", false)) or bool(f.get("ch11_kepler442_complete", false)) or p_state.current_area.begins_with("k442_"):
		ch = maxi(ch, 11)
	elif bool(f.get("ch10_kepler186_started", false)) or bool(f.get("ch10_kepler186_complete", false)) or p_state.current_area.begins_with("k186_"):
		ch = maxi(ch, 10)
	elif bool(f.get("ch9_k218b_started", false)) or bool(f.get("ch9_k218b_complete", false)) or bool(f.get("ch9_biochemical_unlocked", false)) or p_state.current_area.begins_with("k218"):
		ch = maxi(ch, 9)
	elif bool(f.get("ch8_toi700_started", false)) or bool(f.get("ch8_toi700_complete", false)) or p_state.current_area.begins_with("toi700"):
		ch = maxi(ch, 8)
	elif bool(f.get("ch7_lhs1140_started", false)) or bool(f.get("ch7_lhs1140_complete", false)) or p_state.current_area.begins_with("lhs_"):
		ch = maxi(ch, 7)
	elif bool(f.get("ch6_trappist_started", false)) or bool(f.get("ch6_trappist_complete", false)) or p_state.current_area.begins_with("trappist_"):
		ch = maxi(ch, 6)
	elif bool(f.get("ch5_teegarden_started", false)) or bool(f.get("ch5_teegarden_complete", false)) or p_state.current_area.begins_with("teegarden_"):
		ch = maxi(ch, 5)
	elif bool(f.get("ch4_tauceti_started", false)) or bool(f.get("ch4_tauceti_complete", false)) or p_state.current_area.begins_with("tauceti_"):
		ch = maxi(ch, 4)
	elif bool(f.get("ch3_proxima_started", false)) or bool(f.get("ch3_proxima_complete", false)) or bool(f.get("ch3_radiation_unlocked", false)) or p_state.current_area.begins_with("proxima_"):
		ch = maxi(ch, 3)
	elif bool(f.get("ch2_venus_started", false)) or bool(f.get("ch2_venus_complete", false)) or bool(f.get("ch2_pressure_unlocked", false)) or p_state.current_area.begins_with("venus_"):
		ch = maxi(ch, 2)
	elif bool(f.get("mars_chapter_started", false)) or bool(f.get("chapter1_done", false)) or bool(f.get("m5_complete", false)) or bool(f.get("m2_em_unlocked", false)) or p_state.current_area.begins_with("m"):
		ch = maxi(ch, 1)
	var wild_sec: Dictionary = WorldExpansionRegistry.get_sector_by_id(p_state.current_area)
	if not wild_sec.is_empty():
		ch = maxi(ch, int(roundf(float(wild_sec.get("chapter_num", 0)))))
	return ch


static func get_visited_planets(p_state: PrologueStateManager) -> Array[String]:
	var ch: int = infer_chapter_num(p_state)
	var seq: Array[String] = [
		"earth", "mars", "venus", "proxima_b", "tau_ceti_e",
		"teegarden_b", "trappist_1e", "lhs_1140_b", "toi_700_d",
		"k2_18b", "kepler_186f", "kepler_442b", "kepler_452b",
	]
	var out: Array[String] = []
	for idx: int in range(mini(seq.size(), ch + 1)):
		out.append(seq[idx])
	if ch >= 14:
		out.append("guichao")
	return out


## Generates explicit, human-readable acquisition lines for ANY of the 192 cards in data/cards.json.
static func build_card_acquisition_lines(gd: GameData, card_id: String, chapter_num: int = 14) -> Array[String]:
	var out: Array[String] = []
	if gd == null or not gd.cards.has(card_id):
		return out
	var cdef: Dictionary = gd.get_card(card_id)
	var unlock_ch: int = int(roundf(float(cdef.get("unlock_chapter", 0))))
	var ch_tag: String = "CH%02d 起解锁" % unlock_ch

	# 1. Exact merchant catalog recipes referencing this card
	for item_id: String in gd.merchant_catalog_order:
		var item: Dictionary = gd.get_merchant_item(item_id)
		if str(item.get("target_id", "")) != card_id:
			continue
		var pid: String = str(item.get("planet_id", ""))
		var pname: String = get_planet_display_name(pid, chapter_num)
		var cost_parts: Array[String] = []
		var cc: int = int(roundf(float(item.get("cost_credits", 0))))
		var cd: int = int(roundf(float(item.get("cost_dust", 0))))
		var ccore: int = int(roundf(float(item.get("cost_cores", 0))))
		if cc > 0:
			cost_parts.append("信用点 %d" % cc)
		if cd > 0:
			cost_parts.append("晶尘 %d" % cd)
		if ccore > 0:
			cost_parts.append("奇点母核×%d" % ccore)
		var cmats: Dictionary = item.get("cost_materials", {}) as Dictionary
		for mid_var: Variant in cmats.keys():
			var mid: String = str(mid_var)
			var mdef: Dictionary = gd.get_planet_material(mid)
			cost_parts.append("%s×%d" % [str(mdef.get("name", mid)), int(roundf(float(cmats[mid_var])))])
		var prefix: String = "星际商人神话锻造" if ccore > 0 else "星际商人定向兑换"
		out.append("%s（%s · 需 %s）" % [prefix, pname, " + ".join(cost_parts)])

	# 2. Exact crew commissions rewarding this card
	for comm_id: String in gd.crew_commission_order:
		var comm: Dictionary = gd.get_crew_commission(comm_id)
		var rcards: Array = comm.get("reward_cards", []) as Array
		if rcards.has(card_id):
			out.append("%s 舰内军需委托《%s》（CH%02d+）" % [
				str(comm.get("crew_name", "")),
				str(comm.get("title", "")),
				int(roundf(float(comm.get("unlock_chapter", 0)))),
			])

	# 3. Declared acquire_ways from cards.json
	var ways: Array = cdef.get("acquire_ways", []) as Array
	for w_raw: Variant in ways:
		var wid: String = str(w_raw)
		if wid == "wild_merchant" and not out.is_empty():
			var el: String = str(cdef.get("element", ""))
			if el != "":
				out.append("星际商人「%s加密卡包」破译（%s）" % [get_element_name(el), ch_tag])
			continue
		var base_label: String = str(ACQUIRE_WAY_LABELS.get(wid, wid))
		var line: String = "%s（%s）" % [base_label, ch_tag]
		if not out.has(line):
			out.append(line)

	if out.is_empty():
		out.append("航行探索与星际军需渠道获取（%s）" % ch_tag)
	return out
