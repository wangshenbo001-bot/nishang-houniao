class_name MinigameRewards
extends RefCounted

## 娱乐小游戏统一奖励结算、防刷递减与最佳纪录管理器（v2.0.0 商业豪华版）。
## 支持星际信用点（star_credits）、行星特产材料（materials）、S 级里程碑纪念卡牌解锁（unlock_card_ids），
## 并内置防瞬退刷分校验与同日/同轮递减曲线。

const GAME_STARDRIFT: String = "stardrift"
const GAME_MATRIX_DUEL: String = "matrix_duel"
const GAME_HARMONIC: String = "harmonic"

const ALL_GAMES: Array[String] = [GAME_STARDRIFT, GAME_MATRIX_DUEL, GAME_HARMONIC]

const DIFF_STANDARD: String = "standard"
const DIFF_MASTER: String = "master"

# 防刷递减系数：前 3 局全额收益，第 4 局起平滑衰减，鼓励玩家尝试不同模式或冲刺 S 级纪录
const DIMINISHING_CURVE: Array[float] = [1.0, 1.0, 1.0, 0.65, 0.40, 0.25]

# 各游戏有效最短游玩时长（秒），拦截瞬开瞬退刷分
const MIN_VALID_DURATION_SEC: Dictionary = {
	GAME_STARDRIFT: 6.0,
	GAME_MATRIX_DUEL: 4.0,
	GAME_HARMONIC: 6.0,
}

# S 级里程碑一次性纪念卡牌解锁 ID（Wave 2 接入主卡库）
const MILESTONE_CARDS: Dictionary = {
	GAME_STARDRIFT: "v2_commemorative_stardrift_beacon",
	GAME_MATRIX_DUEL: "v2_commemorative_matrix_gambit",
	GAME_HARMONIC: "v2_commemorative_harmonic_resonance",
}

const RANK_BASE_CREDITS: Dictionary = {
	"S": 180,
	"A": 120,
	"B": 75,
	"C": 40,
}

const PLANET_SPECIALTIES: Dictionary = {
	"mars_belt": "iron_dust",
	"venus_storm": "coil",
	"pink_nebula": "nebula_crystal",
	"lounge_default": "old_battery",
	"harmonic_core": "entropy_capacitor",
}

var best_scores: Dictionary = {
	GAME_STARDRIFT: 0,
	GAME_MATRIX_DUEL: 0,
	GAME_HARMONIC: 0,
}
var best_ranks: Dictionary = {
	GAME_STARDRIFT: "",
	GAME_MATRIX_DUEL: "",
	GAME_HARMONIC: "",
}
var claims_by_game: Dictionary = {
	GAME_STARDRIFT: 0,
	GAME_MATRIX_DUEL: 0,
	GAME_HARMONIC: 0,
}
var milestones_unlocked: Array[String] = []
var bonus_game_id: String = GAME_STARDRIFT
var current_planet_tag: String = "mars_belt"


static func rank_value(rank: String) -> int:
	match rank:
		"S":
			return 4
		"A":
			return 3
		"B":
			return 2
		"C":
			return 1
		_:
			return 0


static func rank_from_score(game_id: String, score: int, difficulty: String = DIFF_STANDARD) -> String:
	var diff_mult: float = 1.25 if difficulty == DIFF_MASTER else 1.0
	var s_th: int = 2400
	var a_th: int = 1600
	var b_th: int = 900
	match game_id:
		GAME_STARDRIFT:
			s_th = int(roundf(2600.0 * diff_mult))
			a_th = int(roundf(1700.0 * diff_mult))
			b_th = int(roundf(950.0 * diff_mult))
		GAME_MATRIX_DUEL:
			s_th = int(roundf(1650.0 * diff_mult))
			a_th = int(roundf(1150.0 * diff_mult))
			b_th = int(roundf(650.0 * diff_mult))
		GAME_HARMONIC:
			s_th = int(roundf(3200.0 * diff_mult))
			a_th = int(roundf(2200.0 * diff_mult))
			b_th = int(roundf(1200.0 * diff_mult))
	if score >= s_th:
		return "S"
	if score >= a_th:
		return "A"
	if score >= b_th:
		return "B"
	return "C"


func set_daily_bonus(game_id: String, planet_tag: String = "mars_belt") -> void:
	if ALL_GAMES.has(game_id):
		bonus_game_id = game_id
	if planet_tag != "":
		current_planet_tag = planet_tag


func get_diminishing_factor(game_id: String) -> float:
	var count: int = int(claims_by_game.get(game_id, 0))
	var idx: int = clampi(count, 0, DIMINISHING_CURVE.size() - 1)
	return DIMINISHING_CURVE[idx]


func settle_run(
	game_id: String,
	score: int,
	rank: String,
	difficulty: String,
	elapsed_sec: float,
	sector_or_tag: String = "",
	aborted: bool = false
) -> Dictionary:
	var clean_rank: String = rank if RANK_BASE_CREDITS.has(rank) else rank_from_score(game_id, score, difficulty)
	var min_dur: float = float(MIN_VALID_DURATION_SEC.get(game_id, 5.0))
	var is_spam_reject: bool = aborted or score <= 0 or elapsed_sec < min_dur

	var prev_best: int = int(best_scores.get(game_id, 0))
	var is_new_record: bool = (not aborted) and score > prev_best
	if is_new_record:
		best_scores[game_id] = score
	var prev_rank: String = str(best_ranks.get(game_id, ""))
	if (not aborted) and rank_value(clean_rank) > rank_value(prev_rank):
		best_ranks[game_id] = clean_rank

	if is_spam_reject:
		return {
			"game_id": game_id,
			"rank": clean_rank,
			"score": maxi(0, score),
			"difficulty": difficulty,
			"star_credits": 0,
			"materials": {},
			"unlock_card_ids": [],
			"diminishing_factor": get_diminishing_factor(game_id),
			"daily_bonus_applied": false,
			"is_new_record": is_new_record,
			"rejected_reason": "aborted_or_too_short",
		}

	var dim_factor: float = get_diminishing_factor(game_id)
	var diff_bonus: float = 1.35 if difficulty == DIFF_MASTER else 1.0
	var daily_applied: bool = (game_id == bonus_game_id)
	var daily_mult: float = 1.25 if daily_applied else 1.0

	var base_credits: float = float(int(RANK_BASE_CREDITS.get(clean_rank, 40)))
	var score_extra: float = clampf(float(score) * 0.015, 0.0, 90.0)
	var raw_credits: float = (base_credits + score_extra) * diff_bonus * daily_mult * dim_factor
	# 只要是 S 级表现且不是刷分，至少保留 45% 基础激励，保证高技巧回报
	if clean_rank == "S":
		raw_credits = maxf(raw_credits, base_credits * 0.45 * diff_bonus)
	var final_credits: int = maxi(10, int(roundf(raw_credits)))

	var mat_key: String = _resolve_material_key(game_id, sector_or_tag)
	var base_mat_qty: int = 3 if clean_rank == "S" else (2 if clean_rank == "A" else 1)
	if difficulty == DIFF_MASTER and rank_value(clean_rank) >= 3:
		base_mat_qty += 1
	var final_mat_qty: int = maxi(1, int(roundf(float(base_mat_qty) * dim_factor)))
	var materials: Dictionary = { mat_key: final_mat_qty }

	var unlocked_now: Array[String] = []
	if clean_rank == "S" and MILESTONE_CARDS.has(game_id):
		var card_id: String = str(MILESTONE_CARDS[game_id])
		if not milestones_unlocked.has(card_id):
			milestones_unlocked.append(card_id)
			unlocked_now.append(card_id)
			final_credits += 100

	claims_by_game[game_id] = int(claims_by_game.get(game_id, 0)) + 1

	return {
		"game_id": game_id,
		"rank": clean_rank,
		"score": score,
		"difficulty": difficulty,
		"star_credits": final_credits,
		"materials": materials,
		"unlock_card_ids": unlocked_now,
		"diminishing_factor": dim_factor,
		"daily_bonus_applied": daily_applied,
		"is_new_record": is_new_record,
		"rejected_reason": "",
	}


func _resolve_material_key(game_id: String, sector_or_tag: String) -> String:
	if sector_or_tag != "" and PLANET_SPECIALTIES.has(sector_or_tag):
		return str(PLANET_SPECIALTIES[sector_or_tag])
	match game_id:
		GAME_STARDRIFT:
			return str(PLANET_SPECIALTIES.get(current_planet_tag, "nebula_crystal"))
		GAME_MATRIX_DUEL:
			return "old_battery"
		GAME_HARMONIC:
			return "entropy_capacitor"
		_:
			return "iron_dust"


func reset_session_claims() -> void:
	for gid: String in ALL_GAMES:
		claims_by_game[gid] = 0


func to_dict() -> Dictionary:
	return {
		"best_scores": best_scores.duplicate(true),
		"best_ranks": best_ranks.duplicate(true),
		"claims_by_game": claims_by_game.duplicate(true),
		"milestones_unlocked": milestones_unlocked.duplicate(),
		"bonus_game_id": bonus_game_id,
		"current_planet_tag": current_planet_tag,
	}


func from_dict(d: Dictionary) -> void:
	if d.has("best_scores") and d["best_scores"] is Dictionary:
		var bs: Dictionary = d["best_scores"] as Dictionary
		for gid: String in ALL_GAMES:
			best_scores[gid] = int(bs.get(gid, 0))
	if d.has("best_ranks") and d["best_ranks"] is Dictionary:
		var br: Dictionary = d["best_ranks"] as Dictionary
		for gid: String in ALL_GAMES:
			best_ranks[gid] = str(br.get(gid, ""))
	if d.has("claims_by_game") and d["claims_by_game"] is Dictionary:
		var cg: Dictionary = d["claims_by_game"] as Dictionary
		for gid: String in ALL_GAMES:
			claims_by_game[gid] = int(cg.get(gid, 0))
	milestones_unlocked.clear()
	if d.has("milestones_unlocked") and d["milestones_unlocked"] is Array:
		for v: Variant in (d["milestones_unlocked"] as Array):
			milestones_unlocked.append(str(v))
	if d.has("bonus_game_id"):
		set_daily_bonus(str(d["bonus_game_id"]), str(d.get("current_planet_tag", current_planet_tag)))
