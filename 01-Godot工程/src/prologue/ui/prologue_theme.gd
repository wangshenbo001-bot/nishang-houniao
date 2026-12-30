class_name PrologueTheme
extends RefCounted

# Night City v0.7 palette: Zaun-like deep teal / cold blue-black + brushed brass.
# Teal replaces the old mid-blue UI surfaces; gold stays the emphasis/heading colour,
# danger red and amber are preserved. Archive paper panels keep their own warm texture.
const COL_NAVY_DEEP: Color = Color("#071A1C")
const COL_NAVY_MID: Color = Color("#0B2427")
const COL_NAVY_CARD: Color = Color("#10363A")
const COL_NAVY_HOVER: Color = Color("#17494C")
const COL_GOLD: Color = Color("#D4A853")
const COL_GOLD_BRIGHT: Color = Color("#F0C975")
const COL_GOLD_DIM: Color = Color("#6E5A36")
const COL_TEXT: Color = Color("#EDF2F7")
const COL_TEXT_WARM: Color = Color("#F8F1E1")
const COL_MUTED: Color = Color("#9DB5B2")
const COL_CYAN: Color = Color("#55C7B8")
const COL_TEAL_DEEP: Color = Color("#0B2A2E")
const COL_TEAL_CARD: Color = Color("#10363A")
const COL_TEAL_HOVER: Color = Color("#17494C")
const COL_TEAL_LINE: Color = Color("#2E8F86")
const COL_AMBER: Color = Color("#F59E0B")
const COL_RED: Color = Color("#E06C75")
const COL_GREEN: Color = Color("#34D399")
const COL_CRT_BG: Color = Color("#061411")
const COL_CRT_TEXT: Color = Color("#5CE6A0")
const COL_CRT_BORDER: Color = Color("#2FA676")

# Wave 2 commercial map icons (128x128 RGBA with mipmaps)
const MAP_ICON_PATHS: Dictionary = {
	"player": "res://assets/icons/map_player.png",
	"objective": "res://assets/icons/map_quest.png",
	"quest": "res://assets/icons/map_quest.png",
	"portal_open": "res://assets/icons/map_door.png",
	"portal_locked": "res://assets/icons/map_door.png",
	"door": "res://assets/icons/map_door.png",
	"elevator": "res://assets/icons/map_elevator.png",
	"k7": "res://assets/icons/map_k7.png",
	"clue": "res://assets/icons/map_clue.png",
	"puzzle": "res://assets/icons/map_clue.png",
	"battle_optional": "res://assets/icons/map_battle.png",
	"battle": "res://assets/icons/map_battle.png",
	"shop": "res://assets/icons/map_shop.png",
}

# v3.0.1 Unified Full-Cast Standing Portraits (417 v3_flagship + ResourceLoader.exists-guarded Track B v301_cast_a & Track C v301_cast_b)
const V301_STANDING_PORTRAITS: Dictionary = {
	"417": {
		"default": "res://assets/art/v3_flagship/portraits/417_standing_default.png",
		"calm": "res://assets/art/v3_flagship/portraits/417_standing_default.png",
		"combat": "res://assets/art/v3_flagship/portraits/417_standing_combat.png",
		"alert": "res://assets/art/v3_flagship/portraits/417_standing_combat.png",
		"thoughtful": "res://assets/art/v3_flagship/portraits/417_standing_thoughtful.png",
		"analytical": "res://assets/art/v3_flagship/portraits/417_standing_thoughtful.png",
		"damaged": "res://assets/art/v3_flagship/portraits/417_standing_damaged.png",
		"strained": "res://assets/art/v3_flagship/portraits/417_standing_damaged.png",
	},
	"418": {
		"default": "res://assets/art/v301_cast_a/portraits/418_standing_calm.png",
		"calm": "res://assets/art/v301_cast_a/portraits/418_standing_calm.png",
		"alert": "res://assets/art/v301_cast_a/portraits/418_standing_alert.png",
		"combat": "res://assets/art/v301_cast_a/portraits/418_standing_alert.png",
		"emotional": "res://assets/art/v301_cast_a/portraits/418_standing_emotional.png",
		"thoughtful": "res://assets/art/v301_cast_a/portraits/418_standing_emotional.png",
		"damaged": "res://assets/art/v301_cast_a/portraits/418_standing_emotional.png",
	},
	"chen": {
		"default": "res://assets/art/v301_cast_a/portraits/chen_standing_default.png",
		"calm": "res://assets/art/v301_cast_a/portraits/chen_standing_default.png",
		"grave": "res://assets/art/v301_cast_a/portraits/chen_standing_grave.png",
		"combat": "res://assets/art/v301_cast_a/portraits/chen_standing_grave.png",
		"alert": "res://assets/art/v301_cast_a/portraits/chen_standing_grave.png",
		"damaged": "res://assets/art/v301_cast_a/portraits/chen_standing_grave.png",
	},
	"toma": {
		"default": "res://assets/art/v301_cast_a/portraits/toma_standing_default.png",
		"calm": "res://assets/art/v301_cast_a/portraits/toma_standing_default.png",
		"brace": "res://assets/art/v301_cast_a/portraits/toma_standing_brace.png",
		"combat": "res://assets/art/v301_cast_a/portraits/toma_standing_brace.png",
		"alert": "res://assets/art/v301_cast_a/portraits/toma_standing_brace.png",
		"damaged": "res://assets/art/v301_cast_a/portraits/toma_standing_brace.png",
	},
	"ines": {
		"default": "res://assets/art/v301_cast_a/portraits/ines_standing_default.png",
		"calm": "res://assets/art/v301_cast_a/portraits/ines_standing_default.png",
		"stern": "res://assets/art/v301_cast_a/portraits/ines_standing_stern.png",
		"combat": "res://assets/art/v301_cast_a/portraits/ines_standing_stern.png",
		"alert": "res://assets/art/v301_cast_a/portraits/ines_standing_stern.png",
		"damaged": "res://assets/art/v301_cast_a/portraits/ines_standing_stern.png",
	},
	"miao": {
		"default": "res://assets/art/v301_cast_b/portraits/miao_standing_default.png",
		"calm": "res://assets/art/v301_cast_b/portraits/miao_standing_default.png",
		"urgent": "res://assets/art/v301_cast_b/portraits/miao_standing_urgent.png",
		"combat": "res://assets/art/v301_cast_b/portraits/miao_standing_urgent.png",
		"alert": "res://assets/art/v301_cast_b/portraits/miao_standing_urgent.png",
		"damaged": "res://assets/art/v301_cast_b/portraits/miao_standing_urgent.png",
	},
	"seven": {
		"default": "res://assets/art/v301_cast_b/portraits/qi_standing_default.png",
		"calm": "res://assets/art/v301_cast_b/portraits/qi_standing_default.png",
		"alert": "res://assets/art/v301_cast_b/portraits/qi_standing_alert.png",
		"combat": "res://assets/art/v301_cast_b/portraits/qi_standing_alert.png",
		"damaged": "res://assets/art/v301_cast_b/portraits/qi_standing_alert.png",
	},
	"linyan": {
		"default": "res://assets/art/v301_cast_b/portraits/linyan_standing_default.png",
		"calm": "res://assets/art/v301_cast_b/portraits/linyan_standing_default.png",
		"combat": "res://assets/art/v301_cast_b/portraits/linyan_standing_combat.png",
		"alert": "res://assets/art/v301_cast_b/portraits/linyan_standing_combat.png",
		"damaged": "res://assets/art/v301_cast_b/portraits/linyan_standing_combat.png",
	},
	"312": {
		"default": "res://assets/art/v301_cast_b/portraits/p312_standing_default.png",
	},
	"fann": {
		"default": "res://assets/art/v301_cast_b/portraits/fann_standing_default.png",
	},
	"well_master": {
		"default": "res://assets/art/v301_cast_b/portraits/shepherd_standing_default.png",
	},
	"keeper": {
		"default": "res://assets/art/v301_cast_b/portraits/keeper_standing_default.png",
	},
}

const V301_AVATARS: Dictionary = {
	"417": "res://assets/art/v3_flagship/portraits/hero_417_combat_avatar.png",
	"418": "res://assets/art/v301_cast_a/avatars/418.png",
	"chen": "res://assets/art/v301_cast_a/avatars/chen.png",
	"toma": "res://assets/art/v301_cast_a/avatars/toma.png",
	"ines": "res://assets/art/v301_cast_a/avatars/ines.png",
	"miao": "res://assets/art/v301_cast_b/avatars/miao.png",
	"seven": "res://assets/art/v301_cast_b/avatars/qi.png",
	"linyan": "res://assets/art/v301_cast_b/avatars/linyan.png",
	"312": "res://assets/art/v301_cast_b/avatars/312.png",
	"fann": "res://assets/art/v301_cast_b/avatars/fann.png",
	"well_master": "res://assets/art/v301_cast_b/avatars/shepherd.png",
	"keeper": "res://assets/art/v301_cast_b/avatars/keeper.png",
}

const V301_ACTOR_HUB_PATHS: Dictionary = {
	"417": ["res://assets/art/v3_flagship/actors/actor_417_mature.png"],
	"418": ["res://assets/art/v301_cast_a/actors/actor_418_mature.png", "res://assets/art/v3_flagship/actors/actor_418_mature.png"],
	"chen": ["res://assets/art/v301_cast_a/actors/actor_chen_mature.png", "res://assets/art/v3_flagship/actors/actor_chen_mature.png"],
	"toma": ["res://assets/art/v301_cast_a/actors/actor_toma_mature.png", "res://assets/art/v3_flagship/actors/actor_toma_mature.png"],
	"ines": ["res://assets/art/v301_cast_a/actors/actor_ines_mature.png", "res://assets/art/v3_flagship/actors/actor_ines_mature.png"],
	"miao": ["res://assets/art/v301_cast_b/actors/actor_miao_mature.png", "res://assets/art/v3_flagship/actors/actor_miao_mature.png"],
	"seven": ["res://assets/art/v301_cast_b/actors/actor_qi_mature.png", "res://assets/art/v3_flagship/actors/actor_qi_mature.png"],
	"linyan": ["res://assets/art/v301_cast_b/actors/actor_linyan_mature.png"],
	"312": ["res://assets/art/v301_cast_b/actors/actor_312_holo.png"],
	"fann": ["res://assets/art/v301_cast_b/portraits/fann_standing_default.png"],
	"well_master": ["res://assets/art/v301_cast_b/portraits/shepherd_standing_default.png"],
	"keeper": ["res://assets/art/v301_cast_b/portraits/keeper_standing_default.png"],
	"worker": ["res://assets/art/v301_cast_b/actors/actor_linyan_mature.png", "res://assets/art/v3_flagship/actors/actor_toma_mature.png"],
	"merchant": ["res://assets/art/v3_flagship/actors/actor_toma_mature.png", "res://assets/art/v301_cast_b/actors/actor_linyan_mature.png"],
	"old_li": ["res://assets/art/v3_flagship/actors/actor_chen_mature.png", "res://assets/art/v301_cast_a/actors/actor_chen_mature.png"],
	"child": ["res://assets/art/v3_flagship/actors/actor_qi_mature.png", "res://assets/art/v301_cast_b/actors/actor_qi_mature.png"],
	"generic_adult": ["res://assets/art/v301_cast_b/actors/actor_linyan_mature.png", "res://assets/art/v3_flagship/actors/actor_toma_mature.png"],
}

const V301_ACTOR_HAZARD_PATHS: Dictionary = {
	"417": ["res://assets/art/v3_flagship/actors/actor_417_hazard_field.png", "res://assets/art/v3_flagship/actors/actor_417_mature.png"],
	"418": ["res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png", "res://assets/art/v301_cast_a/actors/actor_418_mature.png", "res://assets/art/v3_flagship/actors/actor_418_mature.png"],
}

# Safe sheltered hub / ship / station interior areas (all planetary exteriors, wild & deep sectors are hazard field!)
const SAFE_HUB_AREAS: Dictionary = {
	"p1_pipe": true,
	"p2_homes": true,
	"p3_bridge": true,
	"p4_market": true,
	"p5_dock": true,
	"p6_launch": true,
	"proxima_base": true,
	"teegarden_station": true,
	"k218b_lab": true,
	"k186_station": true,
	"k442_observatory": true,
	"home_coast": true,
	"home_beacon": true,
	"k7_cabin": true,
	"ship_hub": true,
}

static var _tex_cache: Dictionary[String, Texture2D] = {}


static func normalize_character_id(raw_id: String) -> String:
	var cid: String = raw_id.strip_edges().to_lower()
	match cid:
		"417", "jiangdu", "江渡", "hero", "hero_417", "p417", "p_417":
			return "417"
		"418", "suweixi", "苏未晞", "苏昧晞", "guide", "guide_418", "p418", "p_418":
			return "418"
		"chen", "old_chen", "oldchen", "laochen", "老陈", "陈守义":
			return "chen"
		"toma", "thomas", "托马":
			return "toma"
		"ines", "伊内斯":
			return "ines"
		"miao", "miaolan", "miao_lan", "苗岚":
			return "miao"
		"seven", "qi", "7", "7号", "7 号", "七", "p7":
			return "seven"
		"linyan", "lin_yan", "林砚":
			return "linyan"
		"312", "v312", "p312", "p_312":
			return "312"
		"fann", "fanen", "凡恩", "范恩":
			return "fann"
		"well_master", "wellmaster", "shepherd", "warden", "井主", "天幕·牧者", "牧者":
			return "well_master"
		"keeper", "nest_keeper", "守巢者":
			return "keeper"
		"worker", "dockhand", "engineer", "guard", "survivor", "npc_worker", "空船偶遇", "平台偶遇":
			return "worker"
		"merchant", "trader", "vendor", "npc_merchant", "黑市固定兑换":
			return "merchant"
		"old_li", "oldli", "npc_old_li", "门房老李", "老李":
			return "old_li"
		"child", "kid", "youth", "npc_child", "侧巷偶遇":
			return "child"
		_:
			return cid


static func is_hazard_field_area(area_id: String) -> bool:
	var aid: String = area_id.strip_edges().to_lower()
	if aid == "":
		return false
	if SAFE_HUB_AREAS.has(aid):
		return false
	if aid.begins_with("deep_") or aid.begins_with("wild_") or aid.ends_with("_wild"):
		return true
	return true


static func _text_contains_any(text: String, keywords: Array[String]) -> bool:
	for kw: String in keywords:
		if text.contains(kw):
			return true
	return false


static func infer_dialogue_mood(
	portrait_id: String,
	text: String,
	area_id: String = "",
	weakness_stacks: int = 0,
	explicit_mood: String = "",
	chapter_num: int = 0
) -> String:
	var exp: String = explicit_mood.strip_edges().to_lower()
	if exp != "":
		return exp
	var cid: String = normalize_character_id(portrait_id)
	var is_hazard: bool = is_hazard_field_area(area_id)
	var is_damaged_txt: bool = _text_contains_any(text, ["受伤", "过载", "排异", "灼烧", "剧痛", "失稳", "虚弱", "负荷", "咳", "断裂", "撑住", "伤口", "烧穿"])
	var is_combat_txt: bool = _text_contains_any(text, ["！", "!", "迎战", "开火", "战斗", "击穿", "守住", "敌袭", "护盾", "别退", "上吧", "动手", "蓄能", "突破", "警戒", "撤离", "警报", "危机", "冲击"])
	var is_thoughtful_txt: bool = _text_contains_any(text, ["？", "?", "线索", "分析", "加密", "坐标", "数据", "信号", "终端", "记录", "档案", "推理", "星图", "读数", "为什么", "怎么回事", "结构", "频率", "样本"])
	var is_emotional_txt: bool = _text_contains_any(text, ["名字簿", "答应", "活下去", "回家", "别丢下", "记得", "告别", "归巢", "312", "对不起", "谢谢"])

	match cid:
		"417":
			if weakness_stacks > 0 or is_damaged_txt:
				return "damaged"
			if is_combat_txt:
				return "combat"
			if is_thoughtful_txt:
				return "thoughtful"
			return "default"
		"418":
			if is_combat_txt or (is_hazard and weakness_stacks > 0):
				return "alert"
			if is_emotional_txt or chapter_num >= 12 or is_thoughtful_txt:
				return "emotional"
			if is_hazard:
				return "alert"
			return "calm"
		"chen":
			if is_combat_txt or is_damaged_txt or is_hazard or weakness_stacks > 0:
				return "grave"
			return "default"
		"toma":
			if is_combat_txt or is_damaged_txt or is_hazard:
				return "brace"
			return "default"
		"ines":
			if is_combat_txt or is_damaged_txt or is_hazard or _text_contains_any(text, ["配给", "补给", "底线", "代价", "严肃"]):
				return "stern"
			return "default"
		"miao":
			if is_combat_txt or is_damaged_txt or weakness_stacks > 0 or _text_contains_any(text, ["污染", "紧急", "排异", "生命体征", "感染", "急救"]):
				return "urgent"
			return "default"
		"seven":
			if is_combat_txt or is_hazard or _text_contains_any(text, ["入侵", "防火墙", "阻断", "锁定", "加密", "警报"]):
				return "alert"
			return "default"
		"linyan":
			if is_combat_txt or is_hazard or _text_contains_any(text, ["风暴", "冰暴", "迎击", "撤离"]):
				return "combat"
			return "default"
		_:
			return "default"


static func resolve_portrait_path(portrait_id: String, mood: String = "default") -> String:
	if portrait_id == "":
		return ""
	var cid: String = normalize_character_id(portrait_id)
	var mkey: String = mood.strip_edges().to_lower()
	if mkey == "":
		mkey = "default"
	if V301_STANDING_PORTRAITS.has(cid):
		var mdict: Dictionary = V301_STANDING_PORTRAITS[cid] as Dictionary
		if mdict.has(mkey):
			var mp: String = str(mdict[mkey])
			if ResourceLoader.exists(mp):
				return mp
		if mdict.has("default"):
			var dp: String = str(mdict["default"])
			if ResourceLoader.exists(dp):
				return dp
	var legacy: String = "res://assets/prologue/portraits/%s.png" % portrait_id
	if ResourceLoader.exists(legacy):
		return legacy
	var legacy_norm: String = "res://assets/prologue/portraits/%s.png" % cid
	if cid != portrait_id and ResourceLoader.exists(legacy_norm):
		return legacy_norm
	return ""


static func load_portrait_for_mood(portrait_id: String, mood: String = "default") -> Texture2D:
	var p: String = resolve_portrait_path(portrait_id, mood)
	if p == "":
		return null
	return load_tex_optional(p)


static func resolve_actor_texture_path(role_id: String, area_id: String = "") -> String:
	var cid: String = normalize_character_id(role_id)
	var hazard: bool = is_hazard_field_area(area_id)
	if hazard and V301_ACTOR_HAZARD_PATHS.has(cid):
		for cand_h: Variant in (V301_ACTOR_HAZARD_PATHS[cid] as Array):
			var ch_path: String = str(cand_h)
			if ResourceLoader.exists(ch_path):
				return ch_path
	if V301_ACTOR_HUB_PATHS.has(cid):
		for cand_s: Variant in (V301_ACTOR_HUB_PATHS[cid] as Array):
			var cs_path: String = str(cand_s)
			if ResourceLoader.exists(cs_path):
				return cs_path
	if cid != "" and V301_ACTOR_HUB_PATHS.has("generic_adult"):
		for cand_g: Variant in (V301_ACTOR_HUB_PATHS["generic_adult"] as Array):
			var cg_path: String = str(cand_g)
			if ResourceLoader.exists(cg_path):
				return cg_path
	return ""


static func load_actor_texture(role_id: String, area_id: String = "") -> Texture2D:
	var p: String = resolve_actor_texture_path(role_id, area_id)
	if p == "":
		return null
	return load_tex_optional(p)


static func load_tex_optional(rel_path: String) -> Texture2D:
	var full: String = rel_path if rel_path.begins_with("res://") else ("res://assets/prologue/" + rel_path)
	if _tex_cache.has(full):
		return _tex_cache[full]
	if not ResourceLoader.exists(full):
		return null
	return load_tex(rel_path)


static func load_map_icon(slot_key: String) -> Texture2D:
	var rel: String = str(MAP_ICON_PATHS.get(slot_key, ""))
	if rel == "":
		return null
	return load_tex_optional(rel)


static func load_branding(file_name: String) -> Texture2D:
	if file_name == "":
		return null
	return load_tex_optional("res://assets/branding/" + file_name)


static func load_tex(rel_path: String) -> Texture2D:
	var full: String = rel_path if rel_path.begins_with("res://") else ("res://assets/prologue/" + rel_path)
	if _tex_cache.has(full):
		return _tex_cache[full]
	var tex: Texture2D = null
	if ResourceLoader.exists(full):
		tex = ResourceLoader.load(full) as Texture2D
	if tex != null:
		_tex_cache[full] = tex
	return tex


static func load_portrait(portrait_id: String) -> Texture2D:
	return load_portrait_for_mood(portrait_id, "default")


static func load_avatar(avatar_id: String) -> Texture2D:
	if avatar_id == "":
		return null
	var cid: String = normalize_character_id(avatar_id)
	if V301_AVATARS.has(cid):
		var vp: String = str(V301_AVATARS[cid])
		if ResourceLoader.exists(vp):
			var vtex: Texture2D = load_tex_optional(vp)
			if vtex != null:
				return vtex
	return load_tex("avatars/%s.png" % avatar_id)


static func load_sprite(sprite_file: String) -> Texture2D:
	if sprite_file == "":
		return null
	return load_tex("sprites/%s" % sprite_file)


static func load_prop(prop_file: String) -> Texture2D:
	if prop_file == "":
		return null
	return load_tex("props/%s" % prop_file)


static func load_icon(icon_name: String) -> Texture2D:
	if icon_name == "":
		return null
	return load_tex("icons/%s.png" % icon_name)


static func clear_cache() -> void:
	_tex_cache.clear()
	V2MetaUiChrome.clear_chrome_cache()


# 深色旧纸 / 旧档案底纹面板（对话、线索板、地图等共用）
# 512x512 无缝纸纹 + 9-slice（黄铜细边 + 四角铆钉）。传入 pad_h / pad_v 可控制内容边距。
static func make_paper_panel(
	pad_h: int = 20,
	pad_v: int = 14,
	tint: Color = Color(1.0, 1.0, 1.0, 1.0),
	margin: int = 64
) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = load_tex("ui/dialogue_paper.png")
	sb.texture_margin_left = float(margin)
	sb.texture_margin_right = float(margin)
	sb.texture_margin_top = float(margin)
	sb.texture_margin_bottom = float(margin)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.modulate_color = tint
	return sb


static func make_panel(
	bg: Color = Color(0.030, 0.056, 0.102, 0.86),
	border: Color = COL_GOLD,
	border_w: int = 2,
	radius: int = 12,
	pad_h: int = 14,
	pad_v: int = 10
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.border_width_top = maxi(border_w, 2)
	sb.border_width_bottom = maxi(border_w, 2)
	# 45-degree asymmetric chamfered corners (corner_detail = 1)
	sb.corner_radius_top_left = maxi(radius, 12)
	sb.corner_radius_top_right = mini(radius, 5)
	sb.corner_radius_bottom_right = maxi(radius, 14)
	sb.corner_radius_bottom_left = mini(radius, 5)
	sb.corner_detail = 1
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.01, 0.02, 0.05, 0.62)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0.0, 3.0)
	return sb


static func make_button(
	bg: Color,
	border: Color,
	radius: int = 9,
	pad_h: int = 14,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.corner_radius_top_left = maxi(radius, 8)
	sb.corner_radius_top_right = mini(radius, 4)
	sb.corner_radius_bottom_right = maxi(radius, 9)
	sb.corner_radius_bottom_left = mini(radius, 4)
	sb.corner_detail = 1
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func make_pill(bg: Color, border: Color, pad_h: int = 10, pad_v: int = 4) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_left = 2
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_right = 8
	sb.corner_radius_bottom_left = 3
	sb.corner_detail = 1
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func build_theme() -> Theme:
	var th: Theme = Theme.new()
	var body_f: Font = V2MetaUiChrome.get_cyber_body_font()
	var disp_f: Font = V2MetaUiChrome.get_cyber_display_font()
	th.default_font = body_f
	th.default_font_size = 16
	th.set_font("font", "Button", disp_f)
	th.set_font("font", "Label", body_f)
	th.set_font("font", "LineEdit", body_f)

	th.set_color("font_color", "Label", COL_TEXT)
	th.set_color("font_outline_color", "Label", V2MetaUiChrome.COL_INK_DEEP)
	th.set_constant("outline_size", "Label", 2)
	th.set_color("font_shadow_color", "Label", Color(0.0, 0.0, 0.0, 0.55))
	th.set_constant("shadow_offset_y", "Label", 1)

	th.set_color("font_color", "Button", COL_TEXT_WARM)
	th.set_color("font_hover_color", "Button", Color("#FFFFFF"))
	th.set_color("font_pressed_color", "Button", V2MetaUiChrome.COL_ENTROPY_GOLD)
	th.set_color("font_focus_color", "Button", V2MetaUiChrome.COL_CYBER_CYAN)
	th.set_color("font_disabled_color", "Button", Color("#5B6E82"))
	th.set_color("font_outline_color", "Button", V2MetaUiChrome.COL_INK_DEEP)
	th.set_constant("outline_size", "Button", 3)

	th.set_stylebox("panel", "PanelContainer", make_panel())
	th.set_stylebox("normal", "Button", make_button(Color(0.042, 0.090, 0.148, 0.92), Color("#2D6E8A")))
	th.set_stylebox("hover", "Button", make_button(Color(0.068, 0.145, 0.220, 0.96), V2MetaUiChrome.COL_CYBER_CYAN))
	th.set_stylebox("pressed", "Button", make_button(Color(0.18, 0.13, 0.05, 0.96), V2MetaUiChrome.COL_ENTROPY_GOLD))
	th.set_stylebox("focus", "Button", make_button(Color(0.068, 0.145, 0.220, 0.96), V2MetaUiChrome.COL_CYBER_CYAN))
	th.set_stylebox("disabled", "Button", make_button(Color(0.028, 0.044, 0.068, 0.80), Color("#2B384A")))

	var le_normal: StyleBoxFlat = make_button(Color(0.022, 0.048, 0.088, 0.94), Color("#2D5678"), 8, 12, 8)
	var le_focus: StyleBoxFlat = make_button(Color(0.036, 0.082, 0.138, 0.98), V2MetaUiChrome.COL_CYBER_CYAN, 8, 12, 8)
	th.set_stylebox("normal", "LineEdit", le_normal)
	th.set_stylebox("focus", "LineEdit", le_focus)
	th.set_color("font_color", "LineEdit", COL_TEXT_WARM)
	th.set_color("font_placeholder_color", "LineEdit", COL_MUTED)
	th.set_color("caret_color", "LineEdit", V2MetaUiChrome.COL_CYBER_CYAN)

	var sb_track: StyleBoxFlat = make_button(Color(0.024, 0.048, 0.082, 0.95), Color("#2D5678"), 4, 2, 2)
	var sb_fill: StyleBoxFlat = make_button(V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, 4, 2, 2)
	th.set_stylebox("slider", "HSlider", sb_track)
	th.set_stylebox("grabber_area", "HSlider", sb_fill)
	th.set_stylebox("grabber_area_highlight", "HSlider", sb_fill)
	return th


static func style_primary_button(btn: Button) -> void:
	V2MetaUiChrome.style_cyber_button(
		btn,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.055, 0.130, 0.185, 0.94),
		16, 8, 11.0, 13.0, true
	)


static func style_danger_button(btn: Button) -> void:
	V2MetaUiChrome.style_cyber_button(
		btn,
		V2MetaUiChrome.COL_CRIMSON_NEON,
		Color("#FF9CB2"),
		Color(0.22, 0.06, 0.11, 0.94),
		14, 8, 10.0, 11.0, false
	)
	btn.add_theme_color_override("font_color", Color("#FFE8EE"))
