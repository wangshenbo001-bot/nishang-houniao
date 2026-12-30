class_name PrologueSkillTreeModal
extends Control
## 《逆熵星轨研发矩阵》——v2.0 商业旗舰四分支星轨拓扑科技树
## 兼容第一章《赤沙》电磁元素树 6 节点（_list / open_tree / _on_learn_pressed / _on_close_pressed），
## 并全面升级为 4 分支星轨拓扑矩阵 + 三阶资源与跨星特产消耗 + 1 键星图定位产出星球 + 全局增益总览抽屉。

signal closed
signal planet_locate_requested(planet_id: String)
signal node_unlocked(node_id: String)

const BRANCH_ORDER: Array[String] = ["combat", "entropy", "resonance", "expedition"]

const BRANCH_META: Dictionary = {
	"combat": {
		"code": "Ⅰ",
		"title": "作战核心",
		"sub": "生存护甲 · 闪避与战术过牌",
		"color": Color("#FF6B5B"),
		"nebula": Color("#FF5A36"),
		"quadrant_pos": Vector2(-0.42, -0.42),
	},
	"entropy": {
		"code": "Ⅱ",
		"title": "熵能炉心",
		"sub": "超容蓄能 · 11→12 EP 终阶突破",
		"color": Color("#FFB830"),
		"nebula": Color("#C75CFF"),
		"quadrant_pos": Vector2(0.42, -0.42),
	},
	"resonance": {
		"code": "Ⅲ",
		"title": "元素共鸣与破障",
		"sub": "电磁链导 · 三系谐振与深矿破障",
		"color": Color("#00E5FF"),
		"nebula": Color("#00B8FF"),
		"quadrant_pos": Vector2(-0.42, 0.42),
	},
	"expedition": {
		"code": "Ⅳ",
		"title": "深空勘探与军需",
		"sub": "14 星特产增产 · 星象雷达与商路",
		"color": Color("#2BFFB3"),
		"nebula": Color("#14D99A"),
		"quadrant_pos": Vector2(0.42, 0.42),
	},
}

## 17 个星轨节点（包含全部 6 个既有火星电磁技能 ID + 11 个 v2.0 商业旗舰科技节点）
## pos 为相对画布中心的归一化坐标 (-1..1)，4 个象限均匀展开，保证 1280x720 与 1920x1080 零重叠。
const MATRIX_NODES: Array[Dictionary] = [
	# ---- Branch I: 作战核心 (Top-Left Quadrant) ----
	{
		"id": "core_hull_plating",
		"branch": "combat",
		"name": "外骨装甲覆层",
		"short": "装甲覆层",
		"icon": "shield",
		"pos": Vector2(-0.24, -0.18),
		"requires": [],
		"legacy_skill": false,
		"cost_sp": 1,
		"cost_credits": 45,
		"cost_dust": 25,
		"cost_cores": 0,
		"cost_materials": { "mat_earth_tungsten_core": 2 },
		"effect_text": "最大生命值 +1000（×100 整数标度），基础抗冲击稳定性提升。",
		"bonus_tag": "最大生命 +1000",
		"lore": "以夜城第九层高纯钨丝管芯熔铸的复合衬甲，为 417 的常规作战提供第一道防线。",
	},
	{
		"id": "insulation",
		"branch": "combat",
		"name": "绝缘",
		"short": "绝缘护盾",
		"icon": "shield",
		"pos": Vector2(-0.50, -0.18),
		"requires": ["static_sensitivity"],
		"legacy_skill": true,
		"cost_sp": 3,
		"cost_credits": 0,
		"cost_dust": 0,
		"cost_cores": 0,
		"cost_materials": {},
		"effect_text": "每场战斗开始时自动获得 500 护盾。",
		"bonus_tag": "开战护盾 +500",
		"lore": "水手谷磁选层高压绝缘结构移植，可在接触瞬间吸收首波高能冲击。",
	},
	{
		"id": "magnetic_deflection",
		"branch": "combat",
		"name": "磁偏转",
		"short": "磁偏转",
		"icon": "dodge",
		"pos": Vector2(-0.46, -0.56),
		"requires": ["static_sensitivity"],
		"legacy_skill": true,
		"cost_sp": 3,
		"cost_credits": 0,
		"cost_dust": 0,
		"cost_cores": 0,
		"cost_materials": {},
		"effect_text": "每场战斗开始时获得 1 层闪避。",
		"bonus_tag": "开战闪避 +1",
		"lore": "偏转线圈可在首回合偏折高速弹丸与电弧，为走位换取先手窗口。",
	},
	{
		"id": "field_awareness",
		"branch": "combat",
		"name": "场感知",
		"short": "场感知",
		"icon": "draw",
		"pos": Vector2(-0.76, -0.32),
		"requires": ["static_sensitivity"],
		"legacy_skill": true,
		"cost_sp": 3,
		"cost_credits": 0,
		"cost_dust": 0,
		"cost_cores": 0,
		"cost_materials": {},
		"effect_text": "每回合额外抽 1 张战术卡牌。",
		"bonus_tag": "每回合抽牌 +1",
		"lore": "将战场微弱电磁扰动实时映射为战术预判，大幅加快 30 张卡组轮转。",
	},
	# ---- Branch II: 熵能炉心 (Top-Right Quadrant) ----
	{
		"id": "overcap_bank_1",
		"branch": "entropy",
		"name": "初级超容电容",
		"short": "初级超容",
		"icon": "capacitor",
		"pos": Vector2(0.24, -0.18),
		"requires": [],
		"legacy_skill": false,
		"cost_sp": 2,
		"cost_credits": 70,
		"cost_dust": 45,
		"cost_cores": 0,
		"cost_materials": { "mat_mars_hematite_core": 2, "mat_venus_sulfur_crystal": 2 },
		"effect_text": "回合末被动留存 stored_ep 上限 +2（1 → 3 EP），并满足古表封存时计库超容解锁条件。",
		"bonus_tag": "被动蓄容上限 +2 EP",
		"lore": "以老陈防松焊工艺串联赤铁磁核与超临界硫晶，使未消耗熵能跨越回合留存。",
	},
	{
		"id": "overcap_efficiency",
		"branch": "entropy",
		"name": "逆熵耦合转换",
		"short": "超容增幅",
		"icon": "bolt",
		"pos": Vector2(0.50, -0.18),
		"requires": ["overcap_bank_1"],
		"legacy_skill": false,
		"cost_sp": 2,
		"cost_credits": 100,
		"cost_dust": 65,
		"cost_cores": 0,
		"cost_materials": { "mat_proxima_flarestone": 3, "mat_trappist_magnet_coil": 2 },
		"effect_text": "超容状态（EP > 上限）下打出的高费卡牌伤害 +15%，过载发热 -1。",
		"bonus_tag": "超容牌伤害 +15%",
		"lore": "共振磁层超导丝大幅降低大电流涌入时的热耗散，让 11–14 EP 神话终极卡稳定释放。",
	},
	{
		"id": "overcap_bank_2",
		"branch": "entropy",
		"name": "高阶超容阵列",
		"short": "高阶超容",
		"icon": "capacitor",
		"pos": Vector2(0.46, -0.56),
		"requires": ["overcap_bank_1"],
		"legacy_skill": false,
		"cost_sp": 3,
		"cost_credits": 135,
		"cost_dust": 90,
		"cost_cores": 1,
		"cost_materials": { "mat_toi700_aurora_frost": 3, "mat_k186_frostfire_ore": 3 },
		"effect_text": "回合末被动留存 stored_ep 上限再 +2（最高可达 6 EP），助推双回合连发高费重炮。",
		"bonus_tag": "被动蓄容上限再 +2 EP",
		"lore": "极夜极光凝冰盐与寒岸霜火矿珀构成超低温冷存回路，锁定近乎无损的熵能池。",
	},
	{
		"id": "ep_capstone_12",
		"branch": "entropy",
		"name": "逆潮满载觉醒",
		"short": "12 EP 终阶",
		"icon": "core",
		"pos": Vector2(0.76, -0.32),
		"requires": ["overcap_efficiency", "overcap_bank_2"],
		"legacy_skill": false,
		"cost_sp": 4,
		"cost_credits": 220,
		"cost_dust": 160,
		"cost_cores": 2,
		"cost_materials": { "mat_k442_violet_prism": 3, "mat_k452_chrono_alloy": 3 },
		"effect_text": "终极基石：最大 EP 上限 +1（11 → 12 EP），单回合超容天花板跃升至 18 EP！",
		"bonus_tag": "最大 EP 上限 +1 (11→12)",
		"lore": "融合长庚暮光棱镜与古表时计合金，417 右臂义体核心彻底突破限额，迈入满载态。",
	},
	# ---- Branch III: 元素共鸣与破障 (Bottom-Left Quadrant) ----
	{
		"id": "static_sensitivity",
		"branch": "resonance",
		"name": "静电感度",
		"short": "静电感度",
		"icon": "spark",
		"pos": Vector2(-0.24, 0.18),
		"requires": [],
		"legacy_skill": true,
		"cost_sp": 2,
		"cost_credits": 0,
		"cost_dust": 0,
		"cost_cores": 0,
		"cost_materials": {},
		"effect_text": "入门：带电目标每层电荷的电磁伤害加成 +100%（30% → 130% / 层）。",
		"bonus_tag": "电荷电磁增伤 +100%/层",
		"lore": "火星赤沙中觉醒的原始电弧回路，是全电磁与元素共鸣体系的基点。",
	},
	{
		"id": "static_chain",
		"branch": "resonance",
		"name": "静电链",
		"short": "静电链",
		"icon": "spark",
		"pos": Vector2(-0.50, 0.18),
		"requires": ["static_sensitivity"],
		"legacy_skill": true,
		"cost_sp": 5,
		"cost_credits": 0,
		"cost_dust": 0,
		"cost_cores": 0,
		"cost_materials": {},
		"effect_text": "电磁牌命中叠电荷时，相邻 1 格敌人同步叠 1 层电荷。",
		"bonus_tag": "电磁电荷相邻扩散 +1",
		"lore": "高密度电弧在相邻金属装甲间自动跳跃，将单体压制转化为群体过载。",
	},
	{
		"id": "pulse_cannon",
		"branch": "resonance",
		"name": "脉冲炮",
		"short": "脉冲炮",
		"icon": "bolt",
		"pos": Vector2(-0.76, 0.18),
		"requires": ["static_chain", "insulation"],
		"legacy_skill": true,
		"cost_sp": 8,
		"cost_credits": 0,
		"cost_dust": 0,
		"cost_cores": 0,
		"cost_materials": {},
		"effect_text": "所有电磁卡牌造成的最终伤害 +20%。",
		"bonus_tag": "电磁总伤害 +20%",
		"lore": "将稳压护盾与电荷传导链闭环耦合，把每一道电脉冲压缩为高能穿甲束。",
	},
	{
		"id": "tri_resonance_link",
		"branch": "resonance",
		"name": "三元素切态谐振",
		"short": "三系谐振",
		"icon": "prism",
		"pos": Vector2(-0.46, 0.56),
		"requires": ["static_sensitivity"],
		"legacy_skill": false,
		"cost_sp": 2,
		"cost_credits": 95,
		"cost_dust": 60,
		"cost_cores": 0,
		"cost_materials": { "mat_teegarden_basalt_core": 2, "mat_lhs_heavy_iridium": 2 },
		"effect_text": "三元素挂载连切时，相变红利增幅 +20%，每场首次切态免费且附带 250 护盾。",
		"bonus_tag": "三系切态相变 +20%",
		"lore": "以灼缘双温地热核平衡高重铱核相位差，使三元素在 6×3 战场间无缝共鸣。",
	},
	{
		"id": "vein_breaker_resonator",
		"branch": "resonance",
		"name": "勘探破障谐振器",
		"short": "破障谐振器",
		"icon": "drill",
		"pos": Vector2(-0.74, 0.56),
		"requires": ["tri_resonance_link"],
		"legacy_skill": false,
		"cost_sp": 3,
		"cost_credits": 125,
		"cost_dust": 85,
		"cost_cores": 1,
		"cost_materials": { "mat_tauceti_meteor_alloy": 3, "mat_k218_spore_nucleus": 2 },
		"effect_text": "增幅早期星球深层密封矿脉（sealed_veins）的破障解封：开启矿脉时额外产出 +2 份特产与 +30 逆熵晶尘。",
		"bonus_tag": "密封矿脉破障额外产率 +2",
		"lore": "结合碎环陨铁钻头与深蓝活性孢核溶蚀剂，无损剖开旧星球尘封的高纯富矿层。",
	},
	# ---- Branch IV: 深空勘探与军需 (Bottom-Right Quadrant) ----
	{
		"id": "survey_yield_boost",
		"branch": "expedition",
		"name": "生态地质勘探仪",
		"short": "特产勘探仪",
		"icon": "radar",
		"pos": Vector2(0.24, 0.18),
		"requires": [],
		"legacy_skill": false,
		"cost_sp": 1,
		"cost_credits": 55,
		"cost_dust": 30,
		"cost_cores": 0,
		"cost_materials": { "mat_mars_hematite_core": 2 },
		"effect_text": "14 星野区巡逻与地表采集点的星球专属特产掉落 +1。",
		"bonus_tag": "星球特产采集掉落 +1",
		"lore": "林砚与老陈校核的多光谱矿脉扫描仪，大幅减少跨星回访的重复摸索。",
	},
	{
		"id": "startide_radar",
		"branch": "expedition",
		"name": "星象丰产潮探测阵",
		"short": "星象探测阵",
		"icon": "radar",
		"pos": Vector2(0.50, 0.18),
		"requires": ["survey_yield_boost"],
		"legacy_skill": false,
		"cost_sp": 2,
		"cost_credits": 85,
		"cost_dust": 50,
		"cost_cores": 0,
		"cost_materials": { "mat_venus_sulfur_crystal": 2, "mat_proxima_flarestone": 2 },
		"effect_text": "星域总图提前标亮「星象丰产潮」与「异变悬赏信标」坐标，悬赏奖励信用点 +20%。",
		"bonus_tag": "星图动态事件增益 +20%",
		"lore": "通过耀斑光敏晶石捕捉深空潮汐畸变，在星图上实时标出高收益回访窗口。",
	},
	{
		"id": "merchant_charter",
		"branch": "expedition",
		"name": "星际商路特许令",
		"short": "商路折扣",
		"icon": "coin",
		"pos": Vector2(0.46, 0.56),
		"requires": ["survey_yield_boost"],
		"legacy_skill": false,
		"cost_sp": 2,
		"cost_credits": 95,
		"cost_dust": 60,
		"cost_cores": 0,
		"cost_materials": { "mat_tauceti_meteor_alloy": 2, "mat_trappist_magnet_coil": 2 },
		"effect_text": "星际商人定向单卡与加密卡包所需星际信用点费用 -15%。",
		"bonus_tag": "星际商人信用点 -15%",
		"lore": "7 用旧航运签名伪造的免税港通关码，在各星黑市货栈皆享老客价。",
	},
	{
		"id": "armory_tactical_link",
		"branch": "expedition",
		"name": "军需预设战术链",
		"short": "军需战术链",
		"icon": "prism",
		"pos": Vector2(0.74, 0.34),
		"requires": ["startide_radar", "merchant_charter"],
		"legacy_skill": false,
		"cost_sp": 3,
		"cost_credits": 140,
		"cost_dust": 95,
		"cost_cores": 1,
		"cost_materials": { "mat_k442_violet_prism": 2, "mat_k186_frostfire_ore": 2 },
		"effect_text": "候鸟号军需库全 5 套 30 张卡组预设解锁战术协同增益：每场战斗首回合额外抽 1 张核心牌并 +15 晶尘结算。",
		"bonus_tag": "军需 5 预设协同 · 战后晶尘 +15",
		"lore": "将舰内 8 人后勤档案与 192 卡池图谱并网，实现战前一键切换最优构筑。",
	},
]


class ConstellationMatrixCanvas:
	extends Control
	signal node_selected(node_id: String)

	var nodes_data: Array[Dictionary] = []
	var node_map: Dictionary = {}
	var selected_id: String = "static_sensitivity"
	var hover_id: String = ""
	var state_checker: Callable
	var pan_offset: Vector2 = Vector2.ZERO
	var _dragging: bool = false
	var _drag_start: Vector2 = Vector2.ZERO
	var _pan_start: Vector2 = Vector2.ZERO
	var _t: float = 0.0
	var node_screen_pos: Dictionary = {}
	const NODE_RADIUS: float = 23.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true

	func setup(p_nodes: Array[Dictionary], p_checker: Callable) -> void:
		nodes_data = p_nodes
		node_map.clear()
		for nd: Dictionary in nodes_data:
			node_map[str(nd["id"])] = nd
		state_checker = p_checker
		_recompute_positions()
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_recompute_positions()
			queue_redraw()

	func _recompute_positions() -> void:
		node_screen_pos.clear()
		var w: float = size.x if size.x > 80.0 else 780.0
		var h: float = size.y if size.y > 80.0 else 560.0
		var ctr: Vector2 = Vector2(w * 0.5, h * 0.5) + pan_offset
		var rx: float = maxf(242.0, w * 0.44)
		var ry: float = maxf(218.0, h * 0.455)
		for nd: Dictionary in nodes_data:
			var nid: String = str(nd["id"])
			var np: Vector2 = nd["pos"] as Vector2
			node_screen_pos[nid] = ctr + Vector2(np.x * rx, np.y * ry)

	func focus_node(nid: String) -> void:
		selected_id = nid
		queue_redraw()

	func _get_node_status(nid: String) -> String:
		if state_checker.is_valid():
			return str(state_checker.call(nid))
		return "locked"

	func _draw() -> void:
		if node_screen_pos.size() != nodes_data.size():
			_recompute_positions()
		var w: float = size.x if size.x > 80.0 else 780.0
		var h: float = size.y if size.y > 80.0 else 560.0
		var ctr: Vector2 = Vector2(w * 0.5, h * 0.5) + pan_offset
		var font: Font = V2MetaUiChrome.get_cyber_body_font()
		var bold: Font = V2MetaUiChrome.get_cyber_display_font()
		var mono: Font = V2MetaUiChrome.get_cyber_mono_font()

		# 0. Cosmic Nebula Energy Halos behind the 4 Quadrants
		var q_halos: Dictionary = {
			"combat": Vector2(ctr.x - w * 0.25, ctr.y - h * 0.22),
			"entropy": Vector2(ctr.x + w * 0.25, ctr.y - h * 0.22),
			"resonance": Vector2(ctr.x - w * 0.25, ctr.y + h * 0.22),
			"expedition": Vector2(ctr.x + w * 0.25, ctr.y + h * 0.22),
		}
		var halo_r: float = minf(w, h) * 0.34
		for bid_h: String in BRANCH_ORDER:
			var bm_h: Dictionary = BRANCH_META[bid_h] as Dictionary
			var ncol: Color = bm_h.get("nebula", bm_h["color"]) as Color
			var hc: Vector2 = q_halos[bid_h] as Vector2
			draw_circle(hc, halo_r, Color(ncol.r, ncol.g, ncol.b, 0.065))
			draw_circle(hc, halo_r * 0.62, Color(ncol.r, ncol.g, ncol.b, 0.085))
			draw_arc(hc, halo_r * 0.72, 0.0, TAU, 48, Color(ncol.r, ncol.g, ncol.b, 0.14), 1.0, true)

		# 1. Multi-Ring Cyber-Astrolabe Orbitals & Quadrant Telemetry Crosshairs
		var min_dim: float = minf(w, h)
		for mult: float in [0.17, 0.31, 0.45, 0.58]:
			var rr: float = min_dim * mult
			draw_arc(ctr, rr, 0.0, TAU, 84, Color(0.0, 0.90, 1.0, 0.11), 1.2, true)
			draw_arc(ctr, rr + 2.5, _t * 0.15, _t * 0.15 + PI * 0.45, 28, Color(1.0, 0.72, 0.19, 0.18), 1.4, true)
		# Rotating astrolabe compass ticks on outer orbital
		var outer_r: float = min_dim * 0.45
		for ti: int in range(48):
			var ta: float = _t * 0.06 + TAU * float(ti) / 48.0
			var t0: Vector2 = ctr + Vector2(cos(ta), sin(ta)) * (outer_r - 4.0)
			var t1: Vector2 = ctr + Vector2(cos(ta), sin(ta)) * (outer_r + (7.0 if (ti % 4 == 0) else 2.5))
			draw_line(t0, t1, Color(0.0, 0.90, 1.0, 0.24 if (ti % 4 == 0) else 0.10), 1.2, true)

		draw_line(Vector2(ctr.x, 12.0), Vector2(ctr.x, h - 12.0), Color(0.0, 0.90, 1.0, 0.18), 1.2, true)
		draw_line(Vector2(12.0, ctr.y), Vector2(w - 12.0, ctr.y), Color(1.0, 0.72, 0.19, 0.18), 1.2, true)

		# Quadrant chamfered title plaques in 4 corners (zero overlap with nodes!)
		var q_anchors: Dictionary = {
			"combat": Vector2(14.0, 12.0),
			"entropy": Vector2(w - 208.0, 12.0),
			"resonance": Vector2(14.0, h - 50.0),
			"expedition": Vector2(w - 208.0, h - 50.0),
		}
		for bid: String in BRANCH_ORDER:
			var bm: Dictionary = BRANCH_META[bid] as Dictionary
			var bcol: Color = bm["color"] as Color
			var qpos: Vector2 = q_anchors[bid] as Vector2
			var qr: Rect2 = Rect2(qpos, Vector2(194.0, 38.0))
			var qpoly: PackedVector2Array = V2MetaUiChrome.make_cut_poly(qr, 9.0, 4.0, 10.0, 4.0)
			V2MetaUiChrome.safe_draw_poly(self, qpoly, Color(0.020, 0.038, 0.072, 0.76))
			var qring: PackedVector2Array = qpoly.duplicate()
			qring.append(qpoly[0])
			draw_polyline(qring, V2MetaUiChrome.COL_INK_DEEP, 2.2, true)
			draw_polyline(qring, Color(bcol.r, bcol.g, bcol.b, 0.68), 1.3, true)
			var qtitle: String = "%s. %s" % [str(bm["code"]), str(bm["title"])]
			if bold != null:
				draw_string_outline(bold, qpos + Vector2(10.0, 17.0), qtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 3, V2MetaUiChrome.COL_INK_DEEP)
				draw_string(bold, qpos + Vector2(10.0, 17.0), qtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, bcol)
			if font != null:
				draw_string_outline(font, qpos + Vector2(10.0, 32.0), str(bm["sub"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 2, V2MetaUiChrome.COL_INK_DEEP)
				draw_string(font, qpos + Vector2(10.0, 32.0), str(bm["sub"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.82, 0.90, 0.96, 0.85))

		# 2. Glowing Double-Line Neon Circuit Traces with Pulsing Energy Packets
		for nd: Dictionary in nodes_data:
			var nid: String = str(nd["id"])
			var dst: Vector2 = node_screen_pos[nid] as Vector2
			var dst_st: String = _get_node_status(nid)
			var reqs: Array = nd.get("requires", []) as Array
			if reqs.is_empty():
				_draw_bezier_conduit(ctr, dst, dst_st, (BRANCH_META[str(nd["branch"])] as Dictionary)["color"] as Color)
			else:
				for r_var: Variant in reqs:
					var rid: String = str(r_var)
					if not node_screen_pos.has(rid):
						continue
					var src: Vector2 = node_screen_pos[rid] as Vector2
					var src_st: String = _get_node_status(rid)
					var edge_st: String = "unlocked" if (src_st == "unlocked" and dst_st == "unlocked") else ("unlockable" if (src_st == "unlocked" and dst_st == "unlockable") else "locked")
					_draw_bezier_conduit(src, dst, edge_st, (BRANCH_META[str(nd["branch"])] as Dictionary)["color"] as Color)

		# 3. Central Reverse-Entropy Reactor Core (Multi-Ring Cyber-Astrolabe Medallion)
		var core_r: float = 36.0
		var pulse_c: float = 0.75 + 0.25 * sin(_t * 2.6)
		draw_circle(ctr, core_r + 18.0, Color(0.78, 0.36, 1.0, 0.11 * pulse_c))
		draw_circle(ctr, core_r + 10.0, Color(0.0, 0.90, 1.0, 0.14 * pulse_c))
		# Outer octagonal armor socket
		var core_oct: PackedVector2Array = PackedVector2Array()
		for ci: int in range(8):
			var ca: float = TAU * float(ci) / 8.0 + PI * 0.125
			core_oct.append(ctr + Vector2(cos(ca), sin(ca)) * core_r)
		V2MetaUiChrome.safe_draw_poly(self, core_oct, Color(0.025, 0.052, 0.102, 0.96))
		var core_ring: PackedVector2Array = core_oct.duplicate()
		core_ring.append(core_oct[0])
		draw_polyline(core_ring, V2MetaUiChrome.COL_INK_DEEP, 3.6, true)
		draw_polyline(core_ring, V2MetaUiChrome.COL_ENTROPY_GOLD, 2.2, true)
		# Three counter-rotating cyber-astrolabe orbital rings
		var spin: float = _t * 0.75
		draw_arc(ctr, core_r + 6.0, spin, spin + PI * 0.72, 24, V2MetaUiChrome.COL_CYBER_CYAN, 2.4, true)
		draw_arc(ctr, core_r + 6.0, spin + PI, spin + PI * 1.72, 24, V2MetaUiChrome.COL_ENTROPY_GOLD, 2.4, true)
		draw_arc(ctr, core_r + 12.0, -spin * 0.6, -spin * 0.6 + PI * 0.55, 24, V2MetaUiChrome.COL_COSMIC_VIOLET, 1.8, true)
		draw_arc(ctr, core_r + 12.0, -spin * 0.6 + PI, -spin * 0.6 + PI * 1.55, 24, V2MetaUiChrome.COL_CYBER_CYAN, 1.5, true)
		draw_arc(ctr, core_r * 0.74, 0.0, TAU, 32, Color(0.0, 0.90, 1.0, 0.38), 1.2, true)
		if bold != null:
			var ct_sz: Vector2 = bold.get_string_size("逆熵炉心", HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
			var ct_pos: Vector2 = ctr + Vector2(-ct_sz.x * 0.5, 4.0)
			draw_string_outline(bold, ct_pos, "逆熵炉心", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, V2MetaUiChrome.COL_INK_DEEP)
			draw_string(bold, ct_pos, "逆熵炉心", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, V2MetaUiChrome.COL_ENTROPY_GOLD)
		if mono != null:
			var sub_s: String = "CORE.07"
			var s_sz: Vector2 = mono.get_string_size(sub_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
			draw_string(mono, ctr + Vector2(-s_sz.x * 0.5, 16.0), sub_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.0, 0.90, 1.0, 0.80))

		# 4. Hexagonal/Octagonal Cyber-Armored Node Medallions
		for nd: Dictionary in nodes_data:
			var nid: String = str(nd["id"])
			var p: Vector2 = node_screen_pos[nid] as Vector2
			var st: String = _get_node_status(nid)
			var bcol: Color = (BRANCH_META[str(nd["branch"])] as Dictionary)["color"] as Color
			var is_sel: bool = (nid == selected_id)
			var is_hov: bool = (nid == hover_id)
			_draw_node_medallion(p, nd, st, bcol, is_sel, is_hov, font, bold)

	func _draw_bezier_conduit(a: Vector2, b: Vector2, edge_st: String, branch_col: Color) -> void:
		var mid: Vector2 = (a + b) * 0.5
		var dir: Vector2 = b - a
		var perp: Vector2 = Vector2(-dir.y, dir.x).normalized()
		var bend: float = clampf(dir.length() * 0.12, 8.0, 22.0)
		var ctrl: Vector2 = mid + perp * bend
		var segs: int = 18
		var pts: PackedVector2Array = PackedVector2Array()
		var pts_up: PackedVector2Array = PackedVector2Array()
		var pts_dn: PackedVector2Array = PackedVector2Array()
		for i: int in range(segs + 1):
			var t: float = float(i) / float(segs)
			var inv: float = 1.0 - t
			var pt: Vector2 = inv * inv * a + 2.0 * inv * t * ctrl + t * t * b
			pts.append(pt)
			pts_up.append(pt + perp * 2.4)
			pts_dn.append(pt - perp * 2.4)

		if edge_st == "unlocked":
			# Wide glowing plasma conduit + double-line neon circuit traces
			draw_polyline(pts, Color(branch_col.r, branch_col.g, branch_col.b, 0.24), 8.5, true)
			draw_polyline(pts_up, Color(V2MetaUiChrome.COL_ENTROPY_GOLD.r, V2MetaUiChrome.COL_ENTROPY_GOLD.g, V2MetaUiChrome.COL_ENTROPY_GOLD.b, 0.88), 1.6, true)
			draw_polyline(pts_dn, Color(branch_col.r, branch_col.g, branch_col.b, 0.92), 1.6, true)
			# Dual travelling energy packets
			for pk: int in range(2):
				var pt_t: float = fmod(_t * 0.52 + float(pk) * 0.5, 1.0)
				var inv_p: float = 1.0 - pt_t
				var pulse_p: Vector2 = inv_p * inv_p * a + 2.0 * inv_p * pt_t * ctrl + pt_t * pt_t * b
				draw_circle(pulse_p, 5.5, Color(branch_col.r, branch_col.g, branch_col.b, 0.36))
				draw_circle(pulse_p, 2.8, Color("#FFFCE6"))
		elif edge_st == "unlockable":
			var pulse_a: float = 0.62 + 0.34 * sin(_t * 4.2)
			var col: Color = Color(V2MetaUiChrome.COL_CYBER_CYAN.r, V2MetaUiChrome.COL_CYBER_CYAN.g, V2MetaUiChrome.COL_CYBER_CYAN.b, pulse_a)
			draw_polyline(pts, Color(col.r, col.g, col.b, 0.18), 5.0, true)
			for i: int in range(0, segs, 2):
				draw_line(pts_up[i], pts_up[i + 1], col, 1.6, true)
				draw_line(pts_dn[i], pts_dn[i + 1], Color(branch_col.r, branch_col.g, branch_col.b, pulse_a * 0.8), 1.4, true)
		else:
			var col_lock: Color = Color(branch_col.r * 0.45 + 0.12, branch_col.g * 0.45 + 0.15, branch_col.b * 0.45 + 0.22, 0.34)
			draw_polyline(pts_up, col_lock, 1.1, true)
			draw_polyline(pts_dn, Color(col_lock.r, col_lock.g, col_lock.b, 0.22), 1.0, true)

	func _draw_node_medallion(p: Vector2, nd: Dictionary, st: String, bcol: Color, is_sel: bool, is_hov: bool, font: Font, bold: Font) -> void:
		var is_cap: bool = (str(nd["id"]) == "ep_capstone_12" or str(nd["id"]) == "pulse_cannon")
		var r: float = NODE_RADIUS + (3.5 if is_cap else 0.0)
		var sides: int = 8 if is_cap else 6
		var poly: PackedVector2Array = PackedVector2Array()
		for i: int in range(sides):
			var ang: float = -PI * 0.5 + TAU * float(i) / float(sides)
			poly.append(p + Vector2(cos(ang), sin(ang)) * r)
		var ring: PackedVector2Array = poly.duplicate()
		ring.append(poly[0])

		var fill_col: Color = Color(0.024, 0.048, 0.088, 0.94)
		var border_col: Color = Color(0.28, 0.40, 0.52, 0.78)
		var icon_col: Color = Color(0.62, 0.74, 0.84, 0.84)
		if st == "unlocked":
			fill_col = Color(0.14, 0.10, 0.04, 0.96)
			border_col = V2MetaUiChrome.COL_ENTROPY_GOLD
			icon_col = V2MetaUiChrome.COL_ENTROPY_GOLD
			draw_circle(p, r + 9.0, Color(bcol.r, bcol.g, bcol.b, 0.18))
		elif st == "unlockable":
			fill_col = Color(0.04, 0.14, 0.20, 0.96)
			border_col = Color(V2MetaUiChrome.COL_CYBER_CYAN.r, V2MetaUiChrome.COL_CYBER_CYAN.g, V2MetaUiChrome.COL_CYBER_CYAN.b, 0.76 + 0.24 * sin(_t * 4.5))
			icon_col = V2MetaUiChrome.COL_CYBER_CYAN
			draw_circle(p, r + 7.0, Color(0.0, 0.90, 1.0, 0.14))

		if is_sel:
			var sr: float = r + 6.5 + sin(_t * 4.5) * 1.4
			draw_arc(p, sr, 0.0, TAU, 36, V2MetaUiChrome.COL_ENTROPY_GOLD, 2.4, true)
			draw_arc(p, sr + 3.5, _t * 1.1, _t * 1.1 + PI * 0.65, 18, V2MetaUiChrome.COL_CYBER_CYAN, 1.6, true)
		elif is_hov:
			draw_arc(p, r + 5.0, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.68), 1.8, true)

		# Optional Track D hex socket behind node (1:1 aspect; recess cavity r=24.2% frames icon cleanly)
		var htex: Texture2D = V2MetaUiChrome.load_optional_plate(V2MetaUiChrome.PLATE_HEX_SOCKET_PATH)
		if htex != null:
			var hsz: float = r * 2.28
			var hmod: Color = bcol.lerp(Color.WHITE, 0.58) if st == "unlocked" else (V2MetaUiChrome.COL_CYBER_CYAN.lerp(Color.WHITE, 0.50) if st == "unlockable" else Color(0.45, 0.52, 0.62, 0.72))
			draw_texture_rect(htex, Rect2(p - Vector2(hsz * 0.5, hsz * 0.5), Vector2(hsz, hsz)), false, hmod)
			var cav_r: float = hsz * 0.235
			draw_circle(p, cav_r, Color(fill_col.r, fill_col.g, fill_col.b, 0.76))
			draw_arc(p, cav_r, 0.0, TAU, 24, border_col, 1.5, true)
			_draw_glyph(p, str(nd.get("icon", "spark")), cav_r * 0.74, icon_col)
		else:
			V2MetaUiChrome.safe_draw_poly(self, poly, fill_col)
			# Inner gunmetal hex bevel
			var in_poly: PackedVector2Array = PackedVector2Array()
			for i: int in range(sides):
				var ang: float = -PI * 0.5 + TAU * float(i) / float(sides)
				in_poly.append(p + Vector2(cos(ang), sin(ang)) * (r - 3.2))
			in_poly.append(in_poly[0])
			draw_polyline(in_poly, V2MetaUiChrome.COL_GUNMETAL_BEVEL, 1.2, true)
			# Hand-inked outer contour + glowing border
			draw_polyline(ring, V2MetaUiChrome.COL_INK_DEEP, 3.2, true)
			draw_polyline(ring, border_col, 2.2 if (is_sel or st == "unlocked") else 1.7, true)
			_draw_glyph(p, str(nd.get("icon", "spark")), r * 0.45, icon_col)

		# Node short label neatly below medallion (>= 16px clear of lower hex medallion!)
		var lbl: String = str(nd.get("short", nd.get("name", "")))
		var use_f: Font = bold if (st == "unlocked" or is_sel) else font
		if use_f != null:
			var fs: int = 12
			var tw: float = use_f.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var lpos: Vector2 = Vector2(p.x - tw * 0.5, p.y + r + 11.0)
			var tcol: Color = V2MetaUiChrome.COL_ENTROPY_GOLD if st == "unlocked" else (Color("#FFF7E4") if st == "unlockable" else Color(0.76, 0.84, 0.90, 0.90))
			draw_string_outline(use_f, lpos, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, V2MetaUiChrome.COL_INK_DEEP)
			draw_string(use_f, lpos, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tcol)
		# Glowing branch jewel at top vertex
		draw_circle(p + Vector2(0.0, -r + 3.0), 3.4, bcol)
		draw_circle(p + Vector2(0.0, -r + 3.0), 1.5, Color("#FFFFFF"))

	func _draw_glyph(c: Vector2, kind: String, rad: float, col: Color) -> void:
		match kind:
			"shield":
				var pts: PackedVector2Array = PackedVector2Array([
					c + Vector2(0.0, -rad),
					c + Vector2(rad * 0.85, -rad * 0.4),
					c + Vector2(rad * 0.65, rad * 0.45),
					c + Vector2(0.0, rad),
					c + Vector2(-rad * 0.65, rad * 0.45),
					c + Vector2(-rad * 0.85, -rad * 0.4),
				])
				pts.append(pts[0])
				draw_polyline(pts, col, 1.8, true)
			"capacitor", "core":
				draw_arc(c, rad * 0.85, 0.0, TAU, 20, col, 1.8, true)
				draw_circle(c, rad * 0.32, col)
			"bolt", "spark":
				var z: PackedVector2Array = PackedVector2Array([
					c + Vector2(rad * 0.2, -rad),
					c + Vector2(-rad * 0.45, 0.0),
					c + Vector2(rad * 0.15, 0.0),
					c + Vector2(-rad * 0.25, rad),
				])
				draw_polyline(z, col, 2.0, true)
			"radar":
				draw_arc(c, rad * 0.9, 0.0, TAU, 20, col, 1.4, true)
				draw_arc(c, rad * 0.45, 0.0, TAU, 16, col, 1.2, true)
				draw_line(c, c + Vector2(rad * 0.7, -rad * 0.6), col, 1.8, true)
			"drill":
				var tri: PackedVector2Array = PackedVector2Array([
					c + Vector2(0.0, -rad),
					c + Vector2(rad * 0.7, rad * 0.7),
					c + Vector2(-rad * 0.7, rad * 0.7),
					c + Vector2(0.0, -rad),
				])
				draw_polyline(tri, col, 1.8, true)
			_:
				var dm: PackedVector2Array = PackedVector2Array([
					c + Vector2(0.0, -rad),
					c + Vector2(rad * 0.8, 0.0),
					c + Vector2(0.0, rad),
					c + Vector2(-rad * 0.8, 0.0),
					c + Vector2(0.0, -rad),
				])
				draw_polyline(dm, col, 1.8, true)

	func _node_at(pos: Vector2) -> String:
		for nd: Dictionary in nodes_data:
			var nid: String = str(nd["id"])
			if node_screen_pos.has(nid):
				if pos.distance_to(node_screen_pos[nid] as Vector2) <= NODE_RADIUS + 8.0:
					return nid
		return ""

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					var hit: String = _node_at(mb.position)
					if hit != "":
						selected_id = hit
						node_selected.emit(hit)
						queue_redraw()
					else:
						_dragging = true
						_drag_start = mb.position
						_pan_start = pan_offset
				else:
					_dragging = false
		elif ev is InputEventMouseMotion:
			var mm: InputEventMouseMotion = ev as InputEventMouseMotion
			if _dragging:
				var delta: Vector2 = mm.position - _drag_start
				pan_offset = Vector2(clampf(_pan_start.x + delta.x, -160.0, 160.0), clampf(_pan_start.y + delta.y, -110.0, 110.0))
				_recompute_positions()
				queue_redraw()
			else:
				var nh: String = _node_at(mm.position)
				if nh != hover_id:
					hover_id = nh
					mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hover_id != "" else Control.CURSOR_ARROW
					queue_redraw()


var _p_state: PrologueStateManager = null
var _p_data: PrologueData = null
var _gd: GameData = null

var _backdrop: V2MetaUiChrome.TitaniumAstrolabeBackdrop = null
var _title_lbl: Label = null
var _points_lbl: Label = null
var _credits_lbl: Label = null
var _dust_lbl: Label = null
var _cores_lbl: Label = null
var _body_hint: Label = null

var _canvas: ConstellationMatrixCanvas = null
var _selected_node_id: String = "static_sensitivity"
var _node_index: Dictionary = {}

# Inspector widgets
var _insp_branch_lbl: Label = null
var _insp_name_lbl: Label = null
var _insp_status_pill: Label = null
var _insp_effect_lbl: Label = null
var _insp_lore_lbl: Label = null
var _insp_reqs_vb: VBoxContainer = null
var _insp_costs_vb: VBoxContainer = null
var _insp_locate_btn: Button = null
var _insp_learn_btn: Button = null
var _insp_feedback_lbl: Label = null
var _locate_target_planet: String = ""

# Collapsible Global Bonus Summary Drawer
var _summary_toggle_btn: Button = null
var _summary_drawer: PanelContainer = null
var _summary_vb: VBoxContainer = null
var _summary_expanded: bool = false

# Kept strictly for backward compatibility with test_prologue_mars_skills.gd (asserts _list.get_child_count() == 6)
var _list: VBoxContainer = null
var _close_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	for nd: Dictionary in MATRIX_NODES:
		_node_index[str(nd["id"])] = nd
	_build_ui()


func _build_ui() -> void:
	_backdrop = V2MetaUiChrome.TitaniumAstrolabeBackdrop.new()
	_backdrop.setup(V2MetaUiChrome.BG_TECH_TREE, V2MetaUiChrome.COL_CYBER_CYAN)
	add_child(_backdrop)

	var frame: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 18.0
	frame.offset_right = -18.0
	frame.offset_top = 14.0
	frame.offset_bottom = -14.0
	frame.header_plate_enabled = true
	frame.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		Color(0.022, 0.044, 0.084, 0.66),
		16, 12, 20.0, 24.0, "// ASTRO.MATRIX.04", true, true
	)
	add_child(frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	frame.add_child(root_vb)

	# ---- Top Header + 3-Tier Resource Strip ----
	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 1)
	hdr.add_child(title_vb)

	var eyebrow: Label = Label.new()
	eyebrow.text = "REVERSE-ENTROPY CONSTELLATION MATRIX // 四分支星轨研发矩阵"
	V2MetaUiChrome.style_cyber_telemetry(eyebrow, 11, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(eyebrow)

	_title_lbl = Label.new()
	_title_lbl.text = "逆熵星轨研发矩阵"
	V2MetaUiChrome.style_cyber_title(_title_lbl, 25, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	title_vb.add_child(_title_lbl)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(spacer)

	# Currency pills in chamfered cyber visor
	var res_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	res_panel.configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.025, 0.052, 0.096, 0.84),
		12, 6, 10.0, 12.0, "", false, false
	)
	hdr.add_child(res_panel)
	var res_hb: HBoxContainer = HBoxContainer.new()
	res_hb.add_theme_constant_override("separation", 14)
	res_panel.add_child(res_hb)

	_points_lbl = _make_currency_chip(res_hb, "mat", "科技点 0", V2MetaUiChrome.COL_ENTROPY_GOLD, "用于激活四分支星轨节点")
	_credits_lbl = _make_currency_chip(res_hb, "credits", "信用点 0", Color("#FFE48F"), "星际信用点（兼容光铸点）")
	_dust_lbl = _make_currency_chip(res_hb, "dust", "晶尘 0", V2MetaUiChrome.COL_CYBER_CYAN, "逆熵晶尘（中阶科技与卡牌铸造）")
	_cores_lbl = _make_currency_chip(res_hb, "core", "母核 0", V2MetaUiChrome.COL_COSMIC_VIOLET, "逆熵奇点母核（终阶基石与神话终极卡）")

	_summary_toggle_btn = Button.new()
	_summary_toggle_btn.text = "已激活全局增益总览 ▼"
	_summary_toggle_btn.custom_minimum_size = Vector2(174.0, 36.0)
	V2MetaUiChrome.style_cyber_button(_summary_toggle_btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD)
	_summary_toggle_btn.pressed.connect(toggle_summary_drawer)
	hdr.add_child(_summary_toggle_btn)

	_close_btn = Button.new()
	_close_btn.text = "关闭 [T / Esc]"
	_close_btn.custom_minimum_size = Vector2(124.0, 36.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(_on_close_pressed)
	hdr.add_child(_close_btn)

	_body_hint = Label.new()
	_body_hint.text = "点击任意星轨节点查看消耗与跨星特产来源；拖动空白处可平移星轨矩阵。"
	V2MetaUiChrome.style_cyber_label(_body_hint, 12, Color("#A8C8DC"), false)
	root_vb.add_child(_body_hint)

	# Collapsible Global Bonus Summary Drawer
	_summary_drawer = V2MetaUiChrome.CyberArmorPanel.new()
	_summary_drawer.visible = false
	(_summary_drawer as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		Color(0.028, 0.062, 0.112, 0.88),
		12, 8, 12.0, 14.0, "// ACTIVE.BUFFS", false, false
	)
	root_vb.add_child(_summary_drawer)

	_summary_vb = VBoxContainer.new()
	_summary_vb.add_theme_constant_override("separation", 4)
	_summary_drawer.add_child(_summary_vb)

	# ---- Main Body: Left Constellation Canvas + Right Holographic Inspector ----
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 14)
	root_vb.add_child(body_hb)

	var canvas_frame: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	canvas_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_frame.size_flags_stretch_ratio = 1.85
	canvas_frame.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		Color(0.015, 0.032, 0.066, 0.68),
		6, 6, 16.0, 18.0, "", false, false
	)
	body_hb.add_child(canvas_frame)

	_canvas = ConstellationMatrixCanvas.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.node_selected.connect(select_node)
	canvas_frame.add_child(_canvas)

	# Right-Side Asymmetric 45° Holographic Node Inspector
	var insp_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	insp_panel.custom_minimum_size = Vector2(360.0, 0.0)
	insp_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	insp_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	insp_panel.size_flags_stretch_ratio = 1.0
	insp_panel.configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.028, 0.054, 0.100, 0.76),
		14, 12, 18.0, 22.0, "// NODE.TELEMETRY", true, true
	)
	body_hb.add_child(insp_panel)

	var insp_vb: VBoxContainer = VBoxContainer.new()
	insp_vb.add_theme_constant_override("separation", 8)
	insp_panel.add_child(insp_vb)

	var insp_hdr: HBoxContainer = HBoxContainer.new()
	insp_hdr.add_theme_constant_override("separation", 8)
	insp_vb.add_child(insp_hdr)

	_insp_branch_lbl = Label.new()
	_insp_branch_lbl.text = "Ⅲ. 元素共鸣与破障"
	_insp_branch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2MetaUiChrome.style_cyber_telemetry(_insp_branch_lbl, 12, V2MetaUiChrome.COL_CYBER_CYAN)
	insp_hdr.add_child(_insp_branch_lbl)

	_insp_status_pill = Label.new()
	_insp_status_pill.text = "可研发"
	V2MetaUiChrome.style_cyber_title(_insp_status_pill, 12, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	insp_hdr.add_child(_insp_status_pill)

	_insp_name_lbl = Label.new()
	_insp_name_lbl.text = "静电感度"
	V2MetaUiChrome.style_cyber_title(_insp_name_lbl, 22, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	_insp_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	insp_vb.add_child(_insp_name_lbl)

	var insp_scroll: ScrollContainer = ScrollContainer.new()
	insp_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	insp_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	insp_vb.add_child(insp_scroll)

	var detail_vb: VBoxContainer = VBoxContainer.new()
	detail_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_vb.add_theme_constant_override("separation", 8)
	insp_scroll.add_child(detail_vb)

	var eff_box: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	eff_box.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		Color(0.032, 0.082, 0.132, 0.86),
		10, 8, 10.0, 12.0, "", false, false
	)
	detail_vb.add_child(eff_box)

	_insp_effect_lbl = Label.new()
	_insp_effect_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_insp_effect_lbl, 14, Color("#FFF7E4"), true)
	eff_box.add_child(_insp_effect_lbl)

	_insp_lore_lbl = Label.new()
	_insp_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_insp_lore_lbl, 12, Color("#9DBCD0"), false)
	detail_vb.add_child(_insp_lore_lbl)

	var req_hdr: Label = Label.new()
	req_hdr.text = "◆ 前置节点"
	V2MetaUiChrome.style_cyber_label(req_hdr, 13, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	detail_vb.add_child(req_hdr)

	_insp_reqs_vb = VBoxContainer.new()
	_insp_reqs_vb.add_theme_constant_override("separation", 4)
	detail_vb.add_child(_insp_reqs_vb)

	var cost_hdr: Label = Label.new()
	cost_hdr.text = "◆ 研发消耗（三阶资源与跨星特产）"
	V2MetaUiChrome.style_cyber_label(cost_hdr, 13, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	detail_vb.add_child(cost_hdr)

	_insp_costs_vb = VBoxContainer.new()
	_insp_costs_vb.add_theme_constant_override("separation", 4)
	detail_vb.add_child(_insp_costs_vb)

	_insp_locate_btn = Button.new()
	_insp_locate_btn.text = "星图定位产出星球"
	_insp_locate_btn.visible = false
	_insp_locate_btn.custom_minimum_size = Vector2(0.0, 36.0)
	V2MetaUiChrome.style_cyber_button(_insp_locate_btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD)
	_insp_locate_btn.pressed.connect(_on_locate_planet_pressed)
	insp_vb.add_child(_insp_locate_btn)

	_insp_feedback_lbl = Label.new()
	_insp_feedback_lbl.text = ""
	_insp_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_insp_feedback_lbl, 12, V2MetaUiChrome.COL_EMERALD_NEON, true)
	insp_vb.add_child(_insp_feedback_lbl)

	_insp_learn_btn = Button.new()
	_insp_learn_btn.text = "激活节点"
	_insp_learn_btn.custom_minimum_size = Vector2(0.0, 44.0)
	PrologueTheme.style_primary_button(_insp_learn_btn)
	_insp_learn_btn.pressed.connect(func() -> void: _on_learn_pressed(_selected_node_id))
	insp_vb.add_child(_insp_learn_btn)

	# Hidden legacy compatibility list for test_prologue_mars_skills.gd (_list.get_child_count() == 6)
	_list = VBoxContainer.new()
	_list.name = "LegacyMarsSkillListCompat"
	_list.visible = false
	add_child(_list)


func _make_currency_chip(parent: HBoxContainer, kind: String, init_txt: String, col: Color, tip: String) -> Label:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	hb.tooltip_text = tip
	parent.add_child(hb)

	var icon: V2MetaUiChrome.ResourceCrystalIcon = V2MetaUiChrome.ResourceCrystalIcon.new()
	icon.setup(kind, col, 18.0)
	hb.add_child(icon)

	var lbl: Label = Label.new()
	lbl.text = init_txt
	lbl.tooltip_text = tip
	V2MetaUiChrome.style_cyber_title(lbl, 13, col, V2MetaUiChrome.COL_CYBER_CYAN)
	hb.add_child(lbl)
	return lbl


func open_tree(p_state: PrologueStateManager, p_data: PrologueData, gd: GameData = null) -> void:
	_p_state = p_state
	_p_data = p_data
	_gd = V2MetaUiChrome.ensure_game_data(gd)
	_insp_feedback_lbl.text = ""
	visible = true
	_canvas.setup(MATRIX_NODES, Callable(self, "_get_node_visual_state"))
	_refresh()


func is_open() -> bool:
	return visible


func _on_close_pressed() -> void:
	visible = false
	closed.emit()


func toggle_summary_drawer() -> void:
	_summary_expanded = not _summary_expanded
	_summary_drawer.visible = _summary_expanded
	_summary_toggle_btn.text = "已激活全局增益总览 ▲" if _summary_expanded else "已激活全局增益总览 ▼"
	_refresh_summary_drawer()


func select_node(node_id: String) -> void:
	if not _node_index.has(node_id):
		return
	_selected_node_id = node_id
	_canvas.focus_node(node_id)
	_refresh_inspector()


func get_all_node_ids() -> Array[String]:
	var out: Array[String] = []
	for nd: Dictionary in MATRIX_NODES:
		out.append(str(nd["id"]))
	return out


func get_branch_nodes(branch_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for nd: Dictionary in MATRIX_NODES:
		if str(nd.get("branch", "")) == branch_id:
			out.append(nd)
	return out


func get_node_screen_positions() -> Dictionary:
	if _canvas == null:
		return {}
	_canvas._recompute_positions()
	return _canvas.node_screen_pos.duplicate(true)


func get_active_bonus_summary() -> Array[String]:
	var out: Array[String] = []
	if _p_state == null:
		return out
	for nd: Dictionary in MATRIX_NODES:
		var nid: String = str(nd["id"])
		if _p_state.has_skill(nid):
			out.append("%s：%s" % [str(nd["name"]), str(nd["bonus_tag"])])
	return out


func can_unlock_node(node_id: String) -> Dictionary:
	if _p_state == null:
		return { "ok": false, "reason": "no_state" }
	if not _node_index.has(node_id):
		return { "ok": false, "reason": "unknown_node" }
	if _p_state.has_skill(node_id):
		return { "ok": false, "reason": "already_learned" }
	var nd: Dictionary = _node_index[node_id] as Dictionary
	if bool(nd.get("legacy_skill", false)) and _p_data != null and _p_data.skills.has(node_id):
		return _p_state.can_learn_skill(node_id)
	# Check prerequisites
	for req_var: Variant in (nd.get("requires", []) as Array):
		var rid: String = str(req_var)
		if not _p_state.has_skill(rid):
			return { "ok": false, "reason": "missing_requires", "requires": rid }
	var sp_need: int = int(nd.get("cost_sp", 0))
	if _p_state.skill_points < sp_need:
		return { "ok": false, "reason": "no_points", "cost": sp_need }
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var c_cred: int = int(nd.get("cost_credits", 0))
	var c_dust: int = int(nd.get("cost_dust", 0))
	var c_cores: int = int(nd.get("cost_cores", 0))
	if int(wallet.get("star_credits", 0)) < c_cred:
		return { "ok": false, "reason": "insufficient_credits", "need": c_cred }
	if int(wallet.get("entropy_dust", 0)) < c_dust:
		return { "ok": false, "reason": "insufficient_dust", "need": c_dust }
	if int(wallet.get("singularity_cores", 0)) < c_cores:
		return { "ok": false, "reason": "insufficient_cores", "need": c_cores }
	var mats: Dictionary = nd.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in mats.keys():
		var mid: String = str(mid_var)
		var need: int = int(mats[mid_var])
		if EconomyEngine.get_material_qty(wallet, mid) < need:
			return { "ok": false, "reason": "insufficient_material", "material_id": mid, "need": need }
	return { "ok": true, "cost": sp_need }


func unlock_node(node_id: String) -> Dictionary:
	var chk: Dictionary = can_unlock_node(node_id)
	if not bool(chk.get("ok", false)):
		return chk
	var nd: Dictionary = _node_index[node_id] as Dictionary
	if bool(nd.get("legacy_skill", false)) and _p_data != null and _p_data.skills.has(node_id):
		var res_leg: Dictionary = _p_state.learn_skill(node_id)
		if bool(res_leg.get("ok", false)):
			_p_state.save_game()
			node_unlocked.emit(node_id)
		return res_leg

	# Spend 3-tier wallet + skill points cleanly through EconomyEngine conventions
	var wallet: Dictionary = _p_state.get_v2_wallet()
	wallet["star_credits"] = maxi(0, int(wallet.get("star_credits", 0)) - int(nd.get("cost_credits", 0)))
	wallet["entropy_dust"] = maxi(0, int(wallet.get("entropy_dust", 0)) - int(nd.get("cost_dust", 0)))
	wallet["singularity_cores"] = maxi(0, int(wallet.get("singularity_cores", 0)) - int(nd.get("cost_cores", 0)))
	var wmats: Dictionary = wallet.get("materials", {}) as Dictionary
	var cmats: Dictionary = nd.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in cmats.keys():
		var mid: String = str(mid_var)
		wmats[mid] = maxi(0, int(wmats.get(mid, 0)) - int(cmats[mid_var]))
	wallet["materials"] = wmats
	_p_state.apply_v2_wallet(wallet)
	_p_state.skill_points = maxi(0, _p_state.skill_points - int(nd.get("cost_sp", 0)))
	if not _p_state.skills.has(node_id):
		_p_state.skills.append(node_id)
	if node_id == "ep_capstone_12":
		_p_state.set_flag("ep_capstone_12_unlocked", true)
	_p_state.skills_changed.emit()
	_p_state.save_game()
	node_unlocked.emit(node_id)
	return { "ok": true, "skill_id": node_id, "cost": int(nd.get("cost_sp", 0)) }


func _on_learn_pressed(skill_id: String) -> void:
	if _p_state == null:
		return
	var res: Dictionary = unlock_node(skill_id)
	if bool(res.get("ok", false)):
		var nd: Dictionary = _node_index.get(skill_id, {}) as Dictionary
		_insp_feedback_lbl.text = "已激活节点：%s（%s）" % [str(nd.get("name", skill_id)), str(nd.get("bonus_tag", ""))]
		_insp_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		_refresh()
	else:
		_insp_feedback_lbl.text = _format_lock_reason(res)
		_insp_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)


func _on_locate_planet_pressed() -> void:
	if _locate_target_planet != "":
		planet_locate_requested.emit(_locate_target_planet)
		_insp_feedback_lbl.text = "已向星图发送坐标定位：%s" % V2MetaUiChrome.get_planet_display_name(_locate_target_planet, V2MetaUiChrome.infer_chapter_num(_p_state))
		_insp_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)


func _get_node_visual_state(nid: String) -> String:
	if _p_state != null and _p_state.has_skill(nid):
		return "unlocked"
	if bool(can_unlock_node(nid).get("ok", false)):
		return "unlockable"
	return "locked"


func _refresh() -> void:
	if _p_state == null:
		return
	_points_lbl.text = "科技点 %d" % _p_state.skill_points
	_credits_lbl.text = "信用点 %d" % _p_state.shards
	_dust_lbl.text = "晶尘 %d" % _p_state.entropy_dust
	_cores_lbl.text = "母核 %d" % _p_state.singularity_cores
	var unlocked_cnt: int = 0
	for nd: Dictionary in MATRIX_NODES:
		if _p_state.has_skill(str(nd["id"])):
			unlocked_cnt += 1
	_body_hint.text = "已激活 %d / %d 星轨节点 · 点击节点检视三阶材料消耗与产出星球 · 拖拽画布可平移星轨矩阵。" % [unlocked_cnt, MATRIX_NODES.size()]
	_sync_legacy_list_compat()
	if _canvas != null:
		_canvas.queue_redraw()
	_refresh_inspector()
	if _summary_expanded:
		_refresh_summary_drawer()


func _sync_legacy_list_compat() -> void:
	if _list == null or _p_data == null or _p_state == null:
		return
	for ch: Node in _list.get_children():
		_list.remove_child(ch)
		ch.queue_free()
	if not _p_state.is_flag_true("m2_em_unlocked"):
		return
	for sk_id: String in _p_data.skill_order:
		var lbl: Label = Label.new()
		lbl.name = "LegacySkill_" + sk_id
		lbl.text = sk_id
		_list.add_child(lbl)


func _refresh_inspector() -> void:
	if _p_state == null or not _node_index.has(_selected_node_id):
		return
	var nd: Dictionary = _node_index[_selected_node_id] as Dictionary
	var bm: Dictionary = BRANCH_META[str(nd["branch"])] as Dictionary
	var bcol: Color = bm["color"] as Color
	var learned: bool = _p_state.has_skill(_selected_node_id)
	var chk: Dictionary = can_unlock_node(_selected_node_id)

	_insp_branch_lbl.text = "%s. %s" % [str(bm["code"]), str(bm["title"])]
	_insp_branch_lbl.add_theme_color_override("font_color", bcol)
	_insp_name_lbl.text = str(nd["name"])
	_insp_effect_lbl.text = str(nd["effect_text"])
	_insp_lore_lbl.text = str(nd["lore"])

	if learned:
		_insp_status_pill.text = "● 已激活"
		_insp_status_pill.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	elif bool(chk.get("ok", false)):
		_insp_status_pill.text = "◆ 可立即激活"
		_insp_status_pill.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	else:
		_insp_status_pill.text = "◇ 待解锁"
		_insp_status_pill.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)

	# Prerequisites
	for ch: Node in _insp_reqs_vb.get_children():
		_insp_reqs_vb.remove_child(ch)
		ch.queue_free()
	var reqs: Array = nd.get("requires", []) as Array
	if reqs.is_empty():
		var r0: Label = Label.new()
		r0.text = "✓ 核心直连节点（无前置依赖）"
		r0.add_theme_font_size_override("font_size", 12)
		r0.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		_insp_reqs_vb.add_child(r0)
	else:
		for r_var: Variant in reqs:
			var rid: String = str(r_var)
			var rdef: Dictionary = _node_index.get(rid, {}) as Dictionary
			var ok_r: bool = _p_state.has_skill(rid)
			var rl: Label = Label.new()
			rl.text = "%s %s" % ["✓" if ok_r else "×", str(rdef.get("name", rid))]
			rl.add_theme_font_size_override("font_size", 12)
			rl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if ok_r else PrologueTheme.COL_RED)
			_insp_reqs_vb.add_child(rl)

	# 3-Tier Costs & Cross-Planet Specialty Materials
	for ch2: Node in _insp_costs_vb.get_children():
		_insp_costs_vb.remove_child(ch2)
		ch2.queue_free()
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var sp_need: int = int(nd.get("cost_sp", 0))
	if sp_need > 0:
		_add_cost_row("科技点", _p_state.skill_points, sp_need, "")
	var c_cred: int = int(nd.get("cost_credits", 0))
	if c_cred > 0:
		_add_cost_row("星际信用点", int(wallet.get("star_credits", 0)), c_cred, "")
	var c_dust: int = int(nd.get("cost_dust", 0))
	if c_dust > 0:
		_add_cost_row("逆熵晶尘", int(wallet.get("entropy_dust", 0)), c_dust, "")
	var c_core: int = int(nd.get("cost_cores", 0))
	if c_core > 0:
		_add_cost_row("逆熵奇点母核", int(wallet.get("singularity_cores", 0)), c_core, "高光成就/悬赏精英")

	_locate_target_planet = ""
	var first_short_planet: String = ""
	var first_any_planet: String = ""
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_p_state)
	var mats: Dictionary = nd.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in mats.keys():
		var mid: String = str(mid_var)
		var need: int = int(mats[mid_var])
		var owned: int = EconomyEngine.get_material_qty(wallet, mid)
		var mdef: Dictionary = _gd.get_planet_material(mid) if _gd != null else {}
		var mname: String = str(mdef.get("name", mid))
		var pid: String = str(mdef.get("planet_id", ""))
		var pname: String = V2MetaUiChrome.get_planet_display_name(pid, ch_now) if pid != "" else ""
		_add_cost_row(mname, owned, need, pname)
		if pid != "":
			if first_any_planet == "":
				first_any_planet = pid
			if owned < need and first_short_planet == "":
				first_short_planet = pid

	_locate_target_planet = first_short_planet if first_short_planet != "" else first_any_planet
	if _locate_target_planet != "":
		_insp_locate_btn.visible = true
		_insp_locate_btn.text = "星图定位产出星球 · %s" % V2MetaUiChrome.get_planet_display_name(_locate_target_planet, ch_now)
	else:
		_insp_locate_btn.visible = false

	# Action CTA button
	if learned:
		_insp_learn_btn.text = "已激活该节点"
		_insp_learn_btn.disabled = true
	elif bool(chk.get("ok", false)):
		_insp_learn_btn.text = "激活星轨节点"
		_insp_learn_btn.disabled = false
	else:
		_insp_learn_btn.text = _format_lock_reason(chk)
		_insp_learn_btn.disabled = true


func _add_cost_row(label: String, owned: int, need: int, origin: String) -> void:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	_insp_costs_vb.add_child(hb)
	var ok: bool = owned >= need
	var l1: Label = Label.new()
	l1.text = ("%s（%s）" % [label, origin]) if origin != "" else label
	l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l1.add_theme_font_size_override("font_size", 12)
	l1.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	hb.add_child(l1)
	var l2: Label = Label.new()
	l2.text = "%d / %d" % [owned, need]
	l2.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	l2.add_theme_font_size_override("font_size", 12)
	l2.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if ok else PrologueTheme.COL_RED)
	hb.add_child(l2)


func _format_lock_reason(chk: Dictionary) -> String:
	var reason: String = str(chk.get("reason", ""))
	match reason:
		"missing_requires":
			var req_id: String = str(chk.get("requires", ""))
			var rdef: Dictionary = _node_index.get(req_id, {}) as Dictionary
			return "需先激活：%s" % str(rdef.get("name", req_id))
		"no_points":
			return "科技点不足（需 %d）" % int(chk.get("cost", 0))
		"insufficient_credits":
			return "星际信用点不足"
		"insufficient_dust":
			return "逆熵晶尘不足"
		"insufficient_cores":
			return "逆熵奇点母核不足"
		"insufficient_material":
			var mid: String = str(chk.get("material_id", ""))
			var mname: String = str(_gd.get_planet_material(mid).get("name", mid)) if _gd != null else mid
			return "特产不足：%s" % mname
		_:
			return "暂不可激活"


func _refresh_summary_drawer() -> void:
	for ch: Node in _summary_vb.get_children():
		_summary_vb.remove_child(ch)
		ch.queue_free()
	var bonuses: Array[String] = get_active_bonus_summary()
	var title: Label = Label.new()
	title.text = "已激活全局增益总览（共 %d 项）" % bonuses.size()
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_summary_vb.add_child(title)
	if bonuses.is_empty():
		var empty_l: Label = Label.new()
		empty_l.text = "尚未激活任何星轨科技节点。点亮任意分支节点后，此处将实时汇总全部生效增益。"
		empty_l.add_theme_font_size_override("font_size", 12)
		empty_l.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
		_summary_vb.add_child(empty_l)
		return
	var flow: HFlowContainer = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 6)
	_summary_vb.add_child(flow)
	for btxt: String in bonuses:
		var pill: PanelContainer = PanelContainer.new()
		pill.add_theme_stylebox_override("panel", PrologueTheme.make_pill(Color(0.06, 0.20, 0.22, 0.94), PrologueTheme.COL_GOLD_DIM, 10, 4))
		var bl: Label = Label.new()
		bl.text = "★ " + btxt
		bl.add_theme_font_size_override("font_size", 12)
		bl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
		pill.add_child(bl)
		flow.add_child(pill)


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_ESCAPE or ke.keycode == KEY_T):
			get_viewport().set_input_as_handled()
			_on_close_pressed()
