class_name UiTheme
extends RefCounted

# Night City v0.7: battle chrome shares the deep-teal / brass family with the
# prologue UI. Element colours, danger red, gold and readability are unchanged.
const COL_BG: Color = Color("#071A1C")
const COL_PANEL: Color = Color("#0B2427")
const COL_PANEL_ALT: Color = Color("#10363A")
const COL_BORDER: Color = Color("#8C6B43")
const COL_BORDER_DIM: Color = Color("#46423A")
const COL_TEXT: Color = Color("#EFE7D6")
const COL_MUTED: Color = Color("#A89F8F")

const COL_KINETIC: Color = Color("#68B5E8")
const COL_THERMAL: Color = Color("#FF7A3D")
const COL_GRAVITY: Color = Color("#A78BFA")
# 后续三系（与 data/elements.json 颜色一致）
const COL_PRESSURE: Color = Color("#E0B04A")
const COL_RADIATION: Color = Color("#B7E34A")
const COL_BIOCHEMICAL: Color = Color("#C05A8B")
const COL_UNIVERSAL: Color = Color("#D6CFC2")
const COL_FORM: Color = Color("#C2B8A3")

const COL_DANGER: Color = Color("#E5484D")
const COL_TARGET: Color = Color("#34D399")
const COL_CRITICAL: Color = Color("#F59E0B")
const COL_OVERDRIVE: Color = Color("#D93829")
const COL_GOLD: Color = Color("#F2A83B")
const COL_FOCUS: Color = Color("#F2A83B")


# Bundled OFL Chinese fonts (Noto Sans SC). Never depend on host /System/Library/Fonts paths:
# macOS 15 moved PingFang out of /System/Library/Fonts, and SystemFont then fed FreeType an empty path.
const FONT_REGULAR_PATH: String = "res://assets/fonts/NotoSansSC-Regular.otf"
const FONT_BOLD_PATH: String = "res://assets/fonts/NotoSansSC-Bold.otf"
const SYSTEM_FALLBACK_NAMES: Array[String] = ["PingFang SC", "Hiragino Sans GB", "Heiti SC", "STHeiti", "Arial Unicode MS"]

static var _font_regular: Font = null
static var _font_bold: Font = null
static var _system_fallbacks: Array[Font] = []
static var _system_fallbacks_ready: bool = false


## Regular UI font: bundled Noto Sans SC, then validated system fonts, then the engine fallback.
static func get_ui_font() -> Font:
	if _font_regular == null:
		_font_regular = _load_bundled_font(FONT_REGULAR_PATH)
	return _font_regular


static func get_ui_font_bold() -> Font:
	if _font_bold == null:
		_font_bold = _load_bundled_font(FONT_BOLD_PATH)
		if _font_bold == null:
			_font_bold = get_ui_font()
	return _font_bold


static func _load_bundled_font(path: String) -> Font:
	var f: Font = null
	if ResourceLoader.exists(path):
		f = ResourceLoader.load(path) as Font
	if f != null:
		if f is FontFile:
			(f as FontFile).allow_system_fallback = false
		return f
	var fbs: Array[Font] = _get_system_fallbacks()
	push_warning("UiTheme: bundled font missing: %s" % path)
	if not fbs.is_empty():
		return fbs[0]
	return ThemeDB.fallback_font


## Only system fonts whose resolved file really exists are used (never an empty / missing path).
static func _get_system_fallbacks() -> Array[Font]:
	if _system_fallbacks_ready:
		return _system_fallbacks
	_system_fallbacks_ready = true
	if DisplayServer.get_name() == "headless":
		return _system_fallbacks
	for fam: String in SYSTEM_FALLBACK_NAMES:
		var p: String = OS.get_system_font_path(fam)
		if p == "" or not FileAccess.file_exists(p):
			continue
		var ff: FontFile = FontFile.new()
		if ff.load_dynamic_font(p) == OK:
			ff.allow_system_fallback = false
			_system_fallbacks.append(ff)
			break
	return _system_fallbacks


static func build_theme() -> Theme:
	var th: Theme = Theme.new()
	th.default_font = get_ui_font()
	th.default_font_size = 14
	th.set_font("font", "Button", get_ui_font_bold())

	th.set_color("font_color", "Label", COL_TEXT)
	th.set_color("font_color", "Button", COL_TEXT)
	th.set_color("font_hover_color", "Button", Color("#FFF8EB"))
	th.set_color("font_pressed_color", "Button", Color("#FFF8EB"))
	th.set_color("font_focus_color", "Button", Color("#FFF8EB"))
	th.set_color("font_disabled_color", "Button", Color("#6B665D"))

	th.set_stylebox("panel", "PanelContainer", make_forge_panel(0.90, COL_BORDER, 8))
	th.set_stylebox("normal", "Button", make_brass_button(Color("#10363A"), Color("#6C5639"), 7))
	th.set_stylebox("hover", "Button", make_brass_button(Color("#17494C"), COL_GOLD, 7))
	th.set_stylebox("pressed", "Button", make_brass_button(Color("#226063"), COL_GOLD, 7))
	th.set_stylebox("focus", "Button", make_brass_button(Color("#17494C"), COL_GOLD, 7))
	th.set_stylebox("disabled", "Button", make_box(Color("#0A1D1F"), Color("#343330"), 1, 7, 10, 5))

	var pb_bg: StyleBoxFlat = make_box(Color("#090C11"), Color("#4B4236"), 1, 4, 0, 0)
	var pb_fill: StyleBoxFlat = make_box(Color("#2EA075"), Color("#2EA075"), 0, 4, 0, 0)
	th.set_stylebox("background", "ProgressBar", pb_bg)
	th.set_stylebox("fill", "ProgressBar", pb_fill)
	th.set_color("font_color", "ProgressBar", COL_TEXT)
	return th


const CJK_NO_LINE_START: String = "。，！？；：、》」』】）”’…—.,!?;:)]}"
const CJK_NO_LINE_END: String = "《「『【（“‘(["


## Wraps Chinese/mixed text to `max_width` while obeying CJK kinsoku rules:
## never lets closing punctuation (`。，！？；：...`) or broken `——`/`……` start a wrapped line,
## and never splits ASCII identifiers like `TRAPPIST-1e` or `B-1` mid-word.
static func wrap_cjk_kinsoku(text: String, font: Font, font_size: int, max_width: float) -> String:
	if text == "" or font == null or max_width <= 40.0:
		return text
	var paragraphs: PackedStringArray = text.split("\n")
	var out_lines: PackedStringArray = PackedStringArray()
	for para: String in paragraphs:
		if para == "":
			out_lines.append("")
			continue
		if font.get_string_size(para, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			out_lines.append(para)
			continue
		var tokens: Array[String] = _tokenize_cjk_kinsoku(para)
		var cur: String = ""
		for tok: String in tokens:
			if cur == "":
				cur = tok
				continue
			var cand: String = cur + tok
			if font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
				cur = cand
			else:
				out_lines.append(cur.strip_edges(false, true))
				cur = tok.strip_edges(true, false)
		if cur != "":
			out_lines.append(cur)
	return "\n".join(out_lines)


## Balanced CJK kinsoku wrapper for cinematic subtitles & compact multi-line UI copy.
## Uses minimum required line count (never inflates 1-line text into 2 lines), strictly
## preserves all CJK kinsoku token boundaries (never starts a line with `。，！？；：…—`),
## and balances line widths via dynamic programming so 2+ line subtitles never end with
## awkward 1-2 character CJK widow tails (e.g. `它。` or `道。`).
static func wrap_cjk_kinsoku_balanced(text: String, font: Font, font_size: int, max_width: float) -> String:
	if text == "" or font == null or max_width <= 40.0:
		return text
	var paragraphs: PackedStringArray = text.split("\n")
	var out_lines: PackedStringArray = PackedStringArray()
	for para: String in paragraphs:
		if para == "":
			out_lines.append("")
			continue
		if font.get_string_size(para, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			out_lines.append(para)
			continue
		var tokens: Array[String] = _tokenize_cjk_kinsoku(para)
		var greedy: PackedStringArray = _greedy_wrap_tokens(tokens, font, font_size, max_width)
		var target_lines: int = greedy.size()
		if target_lines <= 1 or tokens.size() <= 2:
			for gl: String in greedy:
				out_lines.append(gl)
			continue
		var balanced: PackedStringArray = _dp_balance_tokens(tokens, target_lines, font, font_size, max_width)
		if balanced.is_empty():
			for gl2: String in greedy:
				out_lines.append(gl2)
		else:
			for bl: String in balanced:
				out_lines.append(bl)
	return "\n".join(out_lines)


static func _greedy_wrap_tokens(tokens: Array[String], font: Font, font_size: int, max_width: float) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var cur: String = ""
	for tok: String in tokens:
		if cur == "":
			cur = tok
			continue
		var cand: String = cur + tok
		if font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			cur = cand
		else:
			lines.append(cur.strip_edges(false, true))
			cur = tok.strip_edges(true, false)
	if cur != "":
		lines.append(cur)
	return lines


static func _line_clean_char_count(line: String) -> int:
	var count: int = 0
	for i: int in range(line.length()):
		var ch: String = line[i]
		if ch != " " and ch != "\t" and not CJK_NO_LINE_START.contains(ch) and not CJK_NO_LINE_END.contains(ch):
			count += 1
	return count


static func _dp_balance_tokens(tokens: Array[String], num_lines: int, font: Font, font_size: int, max_width: float) -> PackedStringArray:
	var n: int = tokens.size()
	if n == 0 or num_lines <= 1:
		return PackedStringArray()
	var total_w: float = font.get_string_size("".join(tokens), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var ideal_w: float = total_w / float(num_lines)
	var major_stops: String = "。！？；：—"
	var minor_stops: String = "，、,"
	const INF: float = 1e18

	# dp[k][j] = minimum cost to pack tokens[0..j) into k lines (1..num_lines)
	# Use plain Array (reference-semantic) rather than Packed*Array (copy-on-write).
	var dp: Array = []
	var prev: Array = []
	for _k: int in range(num_lines + 1):
		var row_c: Array = []
		var row_p: Array = []
		row_c.resize(n + 1)
		row_p.resize(n + 1)
		for idx: int in range(n + 1):
			row_c[idx] = INF
			row_p[idx] = -1
		dp.append(row_c)
		prev.append(row_p)
	(dp[0] as Array)[0] = 0.0

	for k: int in range(1, num_lines + 1):
		var cur_dp: Array = dp[k] as Array
		var pre_dp: Array = dp[k - 1] as Array
		var cur_prev: Array = prev[k] as Array
		for i: int in range(k - 1, n):
			if float(pre_dp[i]) >= INF * 0.5:
				continue
			var seg: String = ""
			for j: int in range(i + 1, n + 1):
				var tok: String = tokens[j - 1]
				seg = tok.strip_edges(true, false) if seg == "" else (seg + tok)
				var trimmed: String = seg.strip_edges(false, true)
				var sw: float = font.get_string_size(trimmed, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
				if sw > max_width and j > i + 1:
					break
				var diff: float = sw - ideal_w
				var cost: float = diff * diff
				# Strong penalty against 1-2 char CJK orphan tails (e.g. `它。` / `道。` / `达。`)
				var clean_chars: int = _line_clean_char_count(trimmed)
				if clean_chars <= 1:
					cost += 1.2e7
				elif clean_chars == 2:
					cost += 4.5e6
				elif clean_chars == 3 and k == num_lines:
					cost += 8.0e5
				# Natural clause break preference on non-final lines (when still reasonably balanced)
				if k < num_lines and trimmed.length() > 0:
					var last_ch: String = trimmed[trimmed.length() - 1]
					if major_stops.contains(last_ch):
						cost -= ideal_w * ideal_w * 0.14
					elif minor_stops.contains(last_ch):
						cost -= ideal_w * ideal_w * 0.08
				var cand_total: float = float(pre_dp[i]) + cost
				if cand_total < float(cur_dp[j]):
					cur_dp[j] = cand_total
					cur_prev[j] = i

	if float((dp[num_lines] as Array)[n]) >= INF * 0.5:
		return PackedStringArray()

	var result: Array[String] = []
	var end_idx: int = n
	for k: int in range(num_lines, 0, -1):
		var start_idx: int = int((prev[k] as Array)[end_idx])
		if start_idx < 0:
			return PackedStringArray()
		var line_str: String = ""
		for t_i: int in range(start_idx, end_idx):
			var tk: String = tokens[t_i]
			line_str = tk.strip_edges(true, false) if line_str == "" else (line_str + tk)
		result.push_front(line_str.strip_edges(false, true))
		end_idx = start_idx
	return PackedStringArray(result)


static func _is_ascii_digit(ch: String) -> bool:
	if ch.length() != 1:
		return false
	var cp: int = ch.unicode_at(0)
	return cp >= 48 and cp <= 57


static func _is_ascii_word_char(ch: String) -> bool:
	if ch.length() != 1:
		return false
	var cp: int = ch.unicode_at(0)
	return (cp >= 48 and cp <= 57) or (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122) or cp == 45 or cp == 46 or cp == 95 or cp == 37


static func _is_numeric_prefix_sign(ch: String) -> bool:
	return ch == "+" or ch == "-" or ch == "≥" or ch == "≤"


static func _is_numeric_joiner(ch: String) -> bool:
	return ch == "×" or ch == "~" or ch == "+"


static func _tokenize_cjk_kinsoku(para: String) -> Array[String]:
	var raw_units: Array[String] = []
	var i: int = 0
	var n: int = para.length()
	while i < n:
		var ch: String = para[i]
		# Keep double-dash / ellipsis intact
		if (ch == "—" or ch == "…") and i + 1 < n and para[i + 1] == ch:
			raw_units.append(para.substr(i, 2))
			i += 2
		# Keep Chinese ordinal counts like 第1次 / 第10次 intact so they never split across lines
		elif ch == "第" and i + 1 < n and _is_ascii_digit(para[i + 1]):
			var j_ord: int = i + 1
			while j_ord < n and _is_ascii_digit(para[j_ord]):
				j_ord += 1
			if j_ord < n and para[j_ord] == "次":
				j_ord += 1
			raw_units.append(para.substr(i, j_ord - i))
			i = j_ord
		# Keep signed/compound numeric & alphanumeric+% tokens intact (e.g. 50%, +40%, ≥60%, 250×2T, 1~2, K-11)
		elif _is_ascii_word_char(ch) or (_is_numeric_prefix_sign(ch) and i + 1 < n and _is_ascii_digit(para[i + 1])):
			var j: int = i + 1
			while j < n:
				var c2: String = para[j]
				if _is_ascii_word_char(c2):
					j += 1
				elif _is_numeric_joiner(c2) and j + 1 < n and _is_ascii_digit(para[j + 1]):
					j += 1
				else:
					break
			raw_units.append(para.substr(i, j - i))
			i = j
		else:
			raw_units.append(ch)
			i += 1

	# Glue opening punctuation onto following unit, and closing punctuation onto preceding unit.
	var glued: Array[String] = []
	var pending_prefix: String = ""
	for u: String in raw_units:
		var first_ch: String = u[0]
		if CJK_NO_LINE_END.contains(first_ch):
			pending_prefix += u
		elif CJK_NO_LINE_START.contains(first_ch):
			if not glued.is_empty():
				# Avoid gluing closing punctuation onto a bare space token (which could strip to orphan punct on wrap)
				if glued[glued.size() - 1].strip_edges() == "" and glued.size() >= 2:
					var trailing_ws: String = glued.pop_back()
					glued[glued.size() - 1] = glued[glued.size() - 1] + trailing_ws + pending_prefix + u
				else:
					glued[glued.size() - 1] = glued[glued.size() - 1] + pending_prefix + u
				pending_prefix = ""
			else:
				glued.append(pending_prefix + u)
				pending_prefix = ""
		else:
			glued.append(pending_prefix + u)
			pending_prefix = ""
	if pending_prefix != "":
		if not glued.is_empty():
			glued[glued.size() - 1] = glued[glued.size() - 1] + pending_prefix
		else:
			glued.append(pending_prefix)
	return glued


static func make_box(
	bg: Color,
	border: Color,
	border_w: int = 2,
	radius: int = 8,
	pad_h: int = 8,
	pad_v: int = 6
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func make_forge_panel(
	alpha: float = 0.88,
	border_col: Color = COL_BORDER,
	radius: int = 8,
	pad_h: int = 10,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = make_box(Color(0.035, 0.115, 0.125, alpha), border_col, 1, radius, pad_h, pad_v)
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


static func make_brass_button(
	bg: Color,
	border: Color,
	radius: int = 7,
	pad_h: int = 10,
	pad_v: int = 5
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = make_box(bg, border, 1, radius, pad_h, pad_v)
	sb.border_width_bottom = 2
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0.0, 1.0)
	return sb


static func make_pill_badge(bg: Color, border: Color, pad_h: int = 7, pad_v: int = 2) -> StyleBoxFlat:
	var sb: StyleBoxFlat = make_box(bg, border, 1, 10, pad_h, pad_v)
	return sb


static func make_tooltip_box(border_col: Color = COL_BORDER) -> StyleBoxFlat:
	var sb: StyleBoxFlat = make_box(Color(0.030, 0.100, 0.110, 0.96), border_col, 2, 8, 10, 8)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


static func format_card_compact_desc(cdef: Dictionary) -> String:
	var raw: String = str(cdef.get("desc", "")).strip_edges()
	var prefixes: Array[String] = [
		"通用·消耗：", "状态·消耗：", "通用：", "热能：", "动能：", "重力：", "电磁：", "气压：", "辐射：", "生化：",
	]
	for p: String in prefixes:
		if raw.begins_with(p):
			raw = raw.substr(p.length())
			break
	# Remove verbose example parentheses on compact card face
	var ex_idx: int = raw.find("（例：")
	if ex_idx >= 0:
		var end_idx: int = raw.find("）", ex_idx)
		if end_idx >= 0:
			raw = raw.left(ex_idx) + raw.substr(end_idx + 1)
	raw = raw.replace("主元素为动能时触发元素特质「贴脸压制」：相邻目标 +40%，每远 1 格递减 20%。", "动能贴脸+40%(每格-20%)")
	raw = raw.replace("（沙暴视距归零时护盾牌不受影响，仍可打出）", "(沙暴可打)")
	raw = raw.replace("；按主元素附加效果。", "；按主元素附加。")
	raw = raw.replace("按主元素附加击退/点燃铺火/削盾铺井。", "按元素击退/点燃/铺井")
	raw = raw.replace("按主元素附加击退/点燃 250×2/额外 400 盾。", "按元素击退/点燃/护盾")
	raw = raw.replace("按主元素附加击退/点燃 150×2/削 150 盾。", "按元素推/燃/削盾。")
	raw = raw.replace("按主元素附加击退/点燃/拉近。", "按元素推/燃/拉。")
	raw = raw.replace("（不击退）；按主元素获盾/点燃/拉近。", "(不推)；按元素盾/燃/拉。")
	raw = raw.replace("朝最近敌人前移 1 格（不会撞伤）再造成 ", "前移1格(免撞)造成")
	raw = raw.replace("（不会撞伤）后造成 ", "(免撞)造成")
	raw = raw.replace("选曼哈顿距离 1~2 内任意空位移动并获 ", "移1~2格空位+获")
	raw = raw.replace("；若向敌前压，本回合下张攻击牌 +25% 伤。", "；前压下攻+25%。")
	raw = raw.replace("接下来 2 回合未用完的 EP 存入电容，到期按 125% 释放；获 ", "2T余EP存电容到期125%释放；")
	raw = raw.replace("在空格生成力场壁障（2 回合，可挡攻击/撞击），获 ", "空格造2T壁障(挡攻/撞)，")
	raw = raw.replace("召唤轨道单位「", "召唤「")
	raw = raw.replace("，回合初对最近敌人 ", "，回初近敌")
	raw = raw.replace("，回合初全体", "，回初全体")
	raw = raw.replace("将当前星象改写为", "改星象为")
	raw = raw.replace("（同象超频为", "(超频:")
	raw = raw.replace("在目标格铺设重力井（叠放升为奇点井），并把井周围 1 格内的敌人向井心拖拽 1 格。", "铺重力井(叠升奇点)，拉周1格敌入井。")
	raw = raw.replace("目标格铺 3 回合重力井（已有升 4 回合奇点井），造成 300 伤。", "铺3T重力井(已有升4T奇点)，300伤。")
	raw = raw.replace("本回合接下来 2 张造成伤害的气压牌伤害 +40%；抽 1 张。", "下2张气压攻牌+40%伤；抽1。")
	raw = raw.replace("本回合下张电磁牌伤 +50% 且连锁 +2（每次 250）。", "下张电磁牌+50%伤且连锁+2。")
	raw = raw.replace("目标每有 1 层电荷，伤害 +30%（强起电），命中后叠层。", "每层电荷+30%伤，命中叠层。")
	raw = raw.replace("，并把磁砂吸起来——给全体敌人各叠 1 层电荷。", "，全体敌叠1层电荷。")
	raw = raw.replace("自身过载 ≥60% 时无视护盾。", "过载≥60%无视盾。")
	raw = raw.replace("若本回合切换过元素，则同时结算前后双元素附加效果。", "本回合切态则双元素同结算。")
	raw = raw.replace("额外点燃 1 回合。", "额外点燃1T。")
	raw = raw.replace("（遇氧或叠火直接触发反应/升阶）", "(遇氧爆燃/叠火升熔岩)")
	raw = raw.replace("（无盾目标 +50%）", "(无盾+50%)")
	raw = raw.replace("（目标在井内则翻倍）", "(井内翻倍)")
	raw = raw.replace("（单场限 1 次）", "(限1次)")
	raw = raw.replace("获得 ", "").replace(" 护盾", "盾").replace("无视护盾", "无视盾")
	# Eliminate awkward orphan wraps like "500\n伤；" or "550\n盾" on compact card faces
	raw = raw.replace(" 伤", "伤").replace(" 盾", "盾").replace(" 格", "格").replace(" 张", "张").replace(" 层", "层").replace(" 次", "次")
	raw = raw.replace(" 回合", "T").replace(" + ", "+").replace(" +", "+").replace(" × ", "×")
	return raw.strip_edges()


static func extract_keywords(cdef: Dictionary, mutations: Array[String], gd: GameData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen: Dictionary[String, bool] = {}
	var desc: String = str(cdef.get("desc", ""))
	var ops_txt: String = JSON.stringify(cdef.get("ops", []))
	var check_blob: String = desc + " " + ops_txt

	var add_kw: Callable = func(key: String, title: String, col: Color, body: String) -> void:
		if not seen.has(key):
			seen[key] = true
			out.append({ "title": title, "color": col, "desc": body })

	if check_blob.contains("overload") or check_blob.contains("过载"):
		add_kw.call("overload", "过载 / 临界 / 狂暴", COL_CRITICAL, "60% 临界增伤(+35%/反应+50%)；满 100% 触发失控狂暴：伤×2、全牌-1费，但碎盾且受伤×2。")
	if check_blob.contains("burn") or check_blob.contains("点燃"):
		add_kw.call("burn", "点燃", COL_THERMAL, "敌方回合初受到持续灼烧；可被「爆燃」引爆或被位移拖出火势助推。")
	if check_blob.contains("fire") or check_blob.contains("火格") or check_blob.contains("铺火"):
		add_kw.call("fire", "火格 / 熔岩 / 爆燃", COL_THERMAL, "叠火升熔岩(800真伤)；遇氧气立刻触发爆燃(1000真伤+溅射500)。")
	if check_blob.contains("oxygen") or check_blob.contains("氧气"):
		add_kw.call("oxygen", "压缩氧气", Color("#38BDF8"), "无直接伤害，遇火格或点燃即爆燃消耗氧气。")
	if check_blob.contains("gravity_well") or check_blob.contains("重力井"):
		add_kw.call("well", "重力井 / 奇点井", COL_GRAVITY, "踏入急停并压伤、禁位移、受重力伤×150%；叠井升奇点井。")
	if check_blob.contains("accel_rail") or check_blob.contains("加速轨"):
		add_kw.call("rail", "加速轨 / 超导轨", COL_KINETIC, "被推拉踏上额外滑行 +1 格；叠放升超导轨(+2 格并附加 300 伤)。")
	if check_blob.contains("emp_field") or check_blob.contains("干扰场"):
		add_kw.call("emp_field", "干扰场", Color("#7C6EF8"), "站立其上回合初 EP -1（至少留 1 EP）且受击易伤 +20%；敌我双向生效。")
	if check_blob.contains("move_to_tile") or check_blob.contains("前压"):
		add_kw.call("move_to_tile", "自由换位 / 前压", COL_TARGET, "2D 任意空位换位；若移动后距最近敌人更近，本回合下张攻击牌获得额外增伤。")
	if check_blob.contains("weaken") or check_blob.contains("虚弱"):
		add_kw.call("weaken", "虚弱 / 窒息", Color("#FCD34D"), "目标造成的攻击伤害降低 30%（气压「窒息」即虚弱）。")
	if check_blob.contains("pollution") or check_blob.contains("污染"):
		add_kw.call("pollution", "污染", COL_RADIATION, "回合末按污染强度掉血（无视护盾），机械敌人只受 50%；层数可叠加，可被「裂变」引爆。")
	if check_blob.contains("pressure_boost") or check_blob.contains("压缩腔"):
		add_kw.call("pressure_boost", "压缩增压", COL_PRESSURE, "持续期间气压牌伤害 +30%，击退/拉近 +1 格。")
	if check_blob.contains("lifesteal_pct") or check_blob.contains("吸血"):
		add_kw.call("lifesteal", "吸血", COL_BIOCHEMICAL, "按实际造成的生命伤害回复生命（不超过上限）。")
	if check_blob.contains("rewrite_weather") or check_blob.contains("星象"):
		add_kw.call("weather", "星象超频", COL_GOLD, "改写为当前相同星象时，触发 2 回合超频强化形态。")
	if bool(cdef.get("exhaust", false)):
		add_kw.call("exhaust", "消耗", COL_DANGER, "打出后移出本场战斗循环，进入消耗堆。")
	if check_blob.contains("summon") or check_blob.contains("召唤"):
		add_kw.call("summon", "轨道召唤 (上限2)", COL_GOLD, "悬浮于我方轨道，每回合初自动触发效果；超出上限替换最早单位。")

	if gd != null:
		for mid: String in mutations:
			var mdef: Dictionary = gd.get_mutation(mid)
			add_kw.call("mut_" + mid, "变异·%s" % str(mdef.get("name", mid)), Color("#FDE68A"), str(mdef.get("desc", "")))
	return out


static func element_color(elem: String) -> Color:
	if elem == "kinetic":
		return COL_KINETIC
	if elem == "thermal":
		return COL_THERMAL
	if elem == "gravity":
		return COL_GRAVITY
	if elem == "electromagnetic":
		return Color("#3FE0C8")
	if elem == "pressure":
		return COL_PRESSURE
	if elem == "radiation":
		return COL_RADIATION
	if elem == "biochemical":
		return COL_BIOCHEMICAL
	if elem == "form":
		return COL_FORM
	return COL_UNIVERSAL


static func element_cn(elem: String) -> String:
	if elem == "kinetic":
		return "动能"
	if elem == "thermal":
		return "热能"
	if elem == "gravity":
		return "重力"
	if elem == "electromagnetic":
		return "电磁"
	if elem == "pressure":
		return "气压"
	if elem == "radiation":
		return "辐射"
	if elem == "biochemical":
		return "生化"
	if elem == "form":
		return "形态"
	return "通用"


static func category_cn(cat: String) -> String:
	match cat:
		"attack":
			return "攻击"
		"defense":
			return "防御"
		"buff":
			return "增幅"
		"special":
			return "特殊"
		"summon":
			return "召唤"
		"status":
			return "状态"
		_:
			return cat


static func range_cn(rng: String) -> String:
	match rng:
		"close":
			return "近距1-2"
		"mid":
			return "中距1-4"
		"global":
			return "全图"
		_:
			return rng


static func tile_badge_text(te: Dictionary) -> String:
	var kind: String = str(te.get("kind", ""))
	if kind == "":
		return ""
	var turns: int = int(te.get("turns", 0))
	var tier: int = int(te.get("tier", 1))
	if bool(te.get("molten_cage", false)):
		var bonus: int = int(te.get("cage_bonus_dmg", 0))
		return "熔核囚笼 %dT (+%d)" % [turns, bonus]
	match kind:
		"fire":
			return "火格 %dT" % turns
		"lava":
			return "熔岩 %dT" % turns
		"oxygen":
			return "高压氧 %dT" % turns if tier >= 2 else "氧气 %dT" % turns
		"gravity_well":
			return "重力井 %dT" % turns
		"singularity_well":
			return "奇点井 %dT" % turns
		"accel_rail":
			return "超导轨 %dT" % turns if tier >= 2 else "加速轨 %dT" % turns
		"emp_field":
			return "干扰 %dT" % turns
		"radiation_field":
			return "辐射场 %dT" % turns
		"debris_field":
			return "碎屑 %dT" % turns
		"thermal_fissure":
			return "裂隙 %dT" % turns
		"charged_field":
			return "磁暴格 %dT" % turns
		"blight_mat":
			return "菌毯 %dT" % turns
		_:
			return "%s %dT" % [kind, turns]


static func tile_badge_color(te: Dictionary) -> Color:
	var kind: String = str(te.get("kind", ""))
	if bool(te.get("molten_cage", false)):
		return Color("#F97316")
	match kind:
		"fire", "lava":
			return COL_THERMAL
		"oxygen":
			return Color("#38BDF8")
		"gravity_well", "singularity_well":
			return COL_GRAVITY
		"accel_rail":
			return COL_KINETIC
		"emp_field":
			return Color("#7C6EF8")
		"radiation_field":
			return COL_RADIATION
		"debris_field":
			return Color("#D4A359")
		"thermal_fissure":
			return COL_THERMAL
		"charged_field":
			return Color("#3FE0C8")
		"blight_mat":
			return COL_BIOCHEMICAL
		_:
			return COL_MUTED


static func phase_bonus_cn(bonus_id: String) -> String:
	match bonus_id:
		"momentum":
			return "冲量(位移+1/撞伤×2)"
		"flare":
			return "燃跃(下击铺火)"
		"collapse_shift":
			return "塌缩(下击无视盾)"
		"discharge":
			return "放电(下击引爆电荷)"
		"pressurize":
			return "增压(位移+1/已位移+30%)"
		"fission":
			return "裂变(下击引爆污染)"
		"proliferate":
			return "增殖(下击回血+腐蚀)"
		_:
			return "无"


static func status_cn(status_key: String, info: Dictionary = {}) -> String:
	var val: int = int(info.get("value", 0))
	var turns: int = int(info.get("turns", 0))
	var t_suf: String = (" %dT" % turns) if turns > 0 else ""
	match status_key:
		"emp_vuln":
			var pct: int = val if val > 0 else 20
			return "干扰易伤+%d%%%s" % [pct, t_suf]
		"burn_mult_turn":
			var bpct: int = val if val > 0 else 50
			return "灼烧增幅+%d%%%s" % [bpct, t_suf]
		"next_thermal_extra_turn":
			var ex: int = val if val > 0 else 1
			return "热能延燃+%dT%s" % [ex, t_suf]
		"anchor_self":
			return "稳态锚定%s" % t_suf
		"anchored":
			return "沉锚锁地%s" % t_suf
		"channel_transfer":
			return "相位换体蓄力%s" % t_suf
		"burn":
			return ("点燃%d%s" % [val, t_suf]) if val > 0 else ("点燃%s" % t_suf)
		"weaken":
			return "虚弱-30%%%s" % t_suf
		"vulnerable":
			var vpct: int = val if val > 0 else 20
			return "易伤+%d%%%s" % [vpct, t_suf]
		"stun":
			return "眩晕%s" % t_suf
		"charge":
			return "电荷×%d%s" % [maxi(1, val), t_suf]
		"pollution":
			return "污染×%d（每回合 %d）" % [maxi(1, turns), val] if val > 0 else "污染×%d" % maxi(1, turns)
		"rad_barrier":
			var rbp: int = val if val > 0 else 30
			return "辐射屏障-%d%%%s" % [rbp, t_suf]
		"push_retaliate":
			var prv: int = val if val > 0 else 300
			return "撞击反推 %d%s" % [prv, t_suf]
		"heat_stack":
			var hsv: int = val if val > 0 else 1
			return "蓄热×%d" % hsv
		"pressure_boost":
			var pbp: int = val if val > 0 else 30
			return "压缩增压+%d%%%s" % [pbp, t_suf]
		"next_turn_draw":
			return "下回抽+%d" % maxi(1, val)
		"warm_core":
			return "暖核%s" % t_suf
		"collapse":
			return ("坍缩×%d" % maxi(1, val)) + t_suf
		"dodge":
			return "闪避%d" % maxi(1, val)
		"overload":
			return "过载"
		"overdrive":
			return "失控狂暴"
		_:
			return "状态增益%s" % t_suf


static func status_icon_id(status_key: String) -> String:
	match status_key:
		"emp_vuln", "emp", "emp_field":
			return "stat_emp"
		"burn", "burn_mult_turn", "next_thermal_extra_turn":
			return "stat_burn"
		"anchor_self", "resist", "anchored", "channel_transfer":
			return "stat_resist"
		"weaken", "weak", "vulnerable":
			return "stat_weak"
		"stun":
			return "stat_emp"
		"charge":
			return "stat_emp"
		"pollution":
			return "elem_radiation"
		"rad_barrier":
			return "stat_shield"
		"push_retaliate":
			return "stat_shield"
		"heat_stack":
			return "stat_burn"
		"pressure_boost":
			return "stat_resist"
		"dodge":
			return "stat_dodge"
		"overload", "overdrive":
			return "stat_overload"
		"collapse":
			return "tile_gravity_well"
		"shield":
			return "stat_shield"
		"ep":
			return "stat_ep"
		"hp":
			return "stat_hp"
	return "stat_resist"


static func summon_cn(summon_id: String) -> String:
	match summon_id:
		"ember_furnace":
			return "余烬炉"
		"sentry_drone":
			return "哨兵机"
		"gravity_beacon":
			return "重力信标"
		_:
			return summon_id


static func weather_badge_color(wid: String) -> Color:
	if wid.begins_with("hyper_") or wid == "solar_storm" or wid == "tempest" or wid == "event_horizon" or wid == "absolute_zero" or wid == "prism_aurora":
		return COL_GOLD
	match wid:
		"high_pressure":
			return COL_PRESSURE
		"eternal_day":
			return COL_THERMAL
		"eternal_night":
			return Color("#60A5FA")
		"flare":
			return COL_RADIATION
		"heatwave", "rich_oxygen", "hot_edge":
			return COL_THERMAL
		"gale":
			return COL_KINETIC
		"debris_storm":
			return COL_KINETIC
		"heavy_gravity":
			return COL_GRAVITY
		"cold_snap":
			return Color("#60A5FA")
		"aurora":
			return Color("#F472B6")
		_:
			return COL_MUTED


static func weather_short_tag(wdef: Dictionary) -> String:
	var mults: Dictionary = wdef.get("element_mult_pct", {}) as Dictionary
	var k: int = int(roundf(float(mults.get("kinetic", 100))))
	var t: int = int(roundf(float(mults.get("thermal", 100))))
	var g: int = int(roundf(float(mults.get("gravity", 100))))
	var wid: String = str(wdef.get("id", ""))
	if wid == "calm" or wid == "hyper_calm":
		return "抽+%d" % int(roundf(float(wdef.get("bonus_draw", 1))))
	if wid == "cold_snap" or wid == "absolute_zero":
		return "散热/EP-1"
	if wid == "aurora" or wid == "prism_aurora":
		return "0费切态"
	if wid == "eternal_night" or wid == "hyper_night":
		return "0费/抽+1"
	if wid == "debris_storm":
		return "动×1.5/落碎屑"
	if wid == "hyper_debris":
		return "动×2.5/溅射"
	if wid == "hot_edge":
		return "热×1.5/热伤"
	if wid == "hyper_hot_edge":
		return "热×2.5/火+1"
	var parts: Array[String] = []
	var p: int = int(roundf(float(mults.get("pressure", 100))))
	var r: int = int(roundf(float(mults.get("radiation", 100))))
	var b: int = int(roundf(float(mults.get("biochemical", 100))))
	if p >= 150:
		parts.append("压×%.1f" % (float(p) / 100.0))
	if r >= 150:
		parts.append("辐×%.1f" % (float(r) / 100.0))
	if b >= 150:
		parts.append("生×%.1f" % (float(b) / 100.0))
	if t >= 150:
		parts.append("热×%.1f" % (float(t) / 100.0))
	if k >= 150:
		parts.append("动×%.1f" % (float(k) / 100.0))
	if g >= 150:
		parts.append("重×%.1f" % (float(g) / 100.0))
	return " ".join(parts) if not parts.is_empty() else "常规"
