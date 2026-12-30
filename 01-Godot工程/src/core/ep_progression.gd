class_name EpProgression
extends RefCounted
## Pure-rules story-linked EP Max progression (4 -> 5..12 EP) & Overcap reserve math.
## Zero UI/Node dependency; deterministic and save-safe.

const BASE_START_EP: int = 4
const MAX_PROGRESSION_EP: int = 12
const OVERCAP_EXTRA_CEILING: int = 6
const HARD_EP_CAP: int = 18
const BASE_V2_RESERVE_CAP: int = 2
const MAX_RESERVE_CAP: int = 6

const MILESTONES: Array[Dictionary] = [
	{
		"id": "ch00",
		"chapter_id": "ch00",
		"chapter_num": 0,
		"flag": "ep_milestone_ch00",
		"story_flag": "prologue_complete",
		"prev_ep": 4,
		"new_ep": 5,
		"ceremony_title": "离港初鸣 · 熵能扩容",
		"speaker_id": "老陈",
		"ceremony_text": "K-7 货坞焊点闭合，右臂逆熵核心摆脱夜城配额锁。单回合稳态熵上限跃升至 5 EP。",
		"reactor_note": "熵上限 4 → 5 EP，解锁基础余熵蓄容。",
	},
	{
		"id": "ch02",
		"chapter_id": "ch02",
		"chapter_num": 2,
		"flag": "ep_milestone_ch02",
		"story_flag": "ch2_venus_complete",
		"prev_ep": 5,
		"new_ep": 6,
		"ceremony_title": "硫酸云压共鸣",
		"speaker_id": "418",
		"ceremony_text": "穿越金星 50 km 高压硫酸云层，旧锚 A-1 的稳压回路校核完成，核心稳态上限提升至 6 EP。",
		"reactor_note": "熵上限 5 → 6 EP，高压电容耐受度提升。",
	},
	{
		"id": "ch04",
		"chapter_id": "ch04",
		"chapter_num": 4,
		"flag": "ep_milestone_ch04",
		"story_flag": "ch4_tauceti_complete",
		"prev_ep": 6,
		"new_ep": 7,
		"ceremony_title": "碎环动量耦合",
		"speaker_id": "托马",
		"ceremony_text": "天仓五旧轨道弹射站的动量谐振回灌核心，右臂相位电池扩容至 7 EP。",
		"reactor_note": "熵上限 6 → 7 EP，中高费战术卡组全面展开。",
	},
	{
		"id": "ch06",
		"chapter_id": "ch06",
		"chapter_num": 6,
		"flag": "ep_milestone_ch06",
		"story_flag": "ch6_trappist_complete",
		"prev_ep": 7,
		"new_ep": 8,
		"ceremony_title": "磁层超导谐振",
		"speaker_id": "7",
		"ceremony_text": "TRAPPIST-1e 三组超导天线同相解锁，共振电容将单回合熵上限推升至 8 EP。",
		"reactor_note": "熵上限 7 → 8 EP，蓄容 1 回合即可驱动 11-12 EP 终极卡。",
	},
	{
		"id": "ch08",
		"chapter_id": "ch08",
		"chapter_num": 8,
		"flag": "ep_milestone_ch08",
		"story_flag": "ch8_toi700_complete",
		"prev_ep": 8,
		"new_ep": 9,
		"ceremony_title": "极夜极光超导",
		"speaker_id": "林砚",
		"ceremony_text": "TOI-700 d 极夜风塔冷存回路低阻导通，核心热损耗大幅下降，上限跃至 9 EP。",
		"reactor_note": "熵上限 8 → 9 EP，双高费连招流畅衔接。",
	},
	{
		"id": "ch10",
		"chapter_id": "ch10",
		"chapter_num": 10,
		"flag": "ep_milestone_ch10",
		"story_flag": "ch10_kepler186_complete",
		"prev_ep": 9,
		"new_ep": 10,
		"ceremony_title": "寒岸地热回流",
		"speaker_id": "苗岚",
		"ceremony_text": "Kepler-186f 热泉四阀与生物回路耦合稳定，417 义体右臂同步率迈入 10 EP 两位数区间。",
		"reactor_note": "熵上限 9 → 10 EP，重型火力与蓄容爆发齐驱。",
	},
	{
		"id": "ch12",
		"chapter_id": "ch12",
		"chapter_num": 12,
		"flag": "ep_milestone_ch12",
		"story_flag": "ch12_kepler452_complete",
		"prev_ep": 10,
		"new_ep": 11,
		"ceremony_title": "古表相位沉井",
		"speaker_id": "418",
		"ceremony_text": "装配古表相位沉井后，逆熵核心输出跃升至 11 EP，已具备正面冲击终极防线的算力。",
		"reactor_note": "熵上限 10 → 11 EP，可直接驱动部分神话终极卡。",
	},
	{
		"id": "ch13_capstone",
		"chapter_id": "ch13",
		"chapter_num": 13,
		"flag": "ep_milestone_ch13",
		"story_flag": "ch13_earth_complete",
		"prev_ep": 11,
		"new_ep": 12,
		"ceremony_title": "逆潮满载觉醒",
		"speaker_id": "417",
		"ceremony_text": "击碎寂光天幕枷锁并点亮科技树终阶电容，逆熵核心抵达 12 EP 满载形态（超容上限 18 EP）。",
		"reactor_note": "熵上限 11 → 12 EP，终极满载形态完全解锁。",
	},
]


static func get_milestone_table() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in MILESTONES:
		out.append(m.duplicate(true))
	return out


static func get_milestone_ceremony(chapter_id: String) -> Dictionary:
	var norm: String = chapter_id.strip_edges().to_lower()
	if norm == "ch14" or norm == "ch13_capstone":
		norm = "ch13"
	for m: Dictionary in MILESTONES:
		if str(m.get("chapter_id", "")) == norm or str(m.get("id", "")) == norm:
			return m.duplicate(true)
	return {}


static func get_target_ep_for_chapter(chapter_num: int, has_capstone_tech: bool = false) -> int:
	var ep: int = BASE_START_EP
	for m: Dictionary in MILESTONES:
		var mch: int = int(m.get("chapter_num", 99))
		if str(m.get("id", "")) == "ch13_capstone":
			if chapter_num >= 13 and (has_capstone_tech or chapter_num >= 14):
				ep = maxi(ep, int(m.get("new_ep", 12)))
		elif chapter_num >= mch:
			ep = maxi(ep, int(m.get("new_ep", ep)))
	return clampi(ep, BASE_START_EP, MAX_PROGRESSION_EP)


static func compute_ep_max(
	chapter_id: String,
	flags: Dictionary = {},
	modules: Array[String] = [],
	skills: Array[String] = [],
	gd: GameData = null
) -> int:
	var ep: int = BASE_START_EP
	var has_any_v2_flag: bool = false
	for m: Dictionary in MILESTONES:
		var mflag: String = str(m.get("flag", ""))
		if bool(flags.get(mflag, false)):
			has_any_v2_flag = true
			ep = maxi(ep, int(m.get("new_ep", ep)))
	if chapter_id != "":
		var ch_num: int = parse_chapter_num(chapter_id)
		if ch_num >= 0:
			var capstone: bool = skills.has("ep_capstone_12") or bool(flags.get("ch13_earth_complete", false))
			ep = maxi(ep, get_target_ep_for_chapter(ch_num, capstone))
			has_any_v2_flag = true
	if not has_any_v2_flag:
		# Graceful fallback: legacy module sum (4..9)
		var mod_bonus: int = BattleEngine.sum_module_ep_max_bonus(gd, modules) if gd != null else 0
		ep = BASE_START_EP + mod_bonus
	if skills.has("ep_capstone_12") and ep >= 11:
		ep = MAX_PROGRESSION_EP
	return clampi(ep, BASE_START_EP, MAX_PROGRESSION_EP)


static func compute_overcap_limit(ep_max: int) -> int:
	return mini(HARD_EP_CAP, maxi(ep_max, ep_max + OVERCAP_EXTRA_CEILING))


static func compute_reserve_cap(modules: Array[String], skills: Array[String], extra_bonus: int = 0, v2_enabled: bool = true) -> int:
	if not v2_enabled:
		return clampi(maxi(0, extra_bonus), 0, MAX_RESERVE_CAP)
	var cap: int = BASE_V2_RESERVE_CAP
	if skills.has("overcap_bank_1"):
		cap += 2
	if skills.has("overcap_bank_2"):
		cap += 2
	if modules.has("resonance_capacitor"):
		cap += 1
	if modules.has("phase_sink"):
		cap += 1
	cap += maxi(0, extra_bonus)
	return clampi(cap, 0, MAX_RESERVE_CAP)


static func parse_chapter_num(chapter_id: String) -> int:
	var s: String = chapter_id.strip_edges().to_lower()
	if s.begins_with("ch"):
		var tail: String = s.substr(2)
		if tail.contains("_"):
			tail = tail.get_slice("_", 0)
		if tail.is_valid_int():
			return int(tail)
	return -1
