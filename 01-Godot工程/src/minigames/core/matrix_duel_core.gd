class_name MatrixDuelCore
extends RefCounted

## 迷你游戏 2：《逆熵矩阵博弈 · Negentropy Matrix Duel》纯确定性核心逻辑。
## 3×3 全息量子芯片战术棋盘，对阵 K-7 船员（七、托马、伊内斯、老陈、苗岚、312·留声模拟、林砚）。
## 每枚芯片拥有四向通量值（N/E/S/W: 1~9）与元素标签；紧邻压制翻转对手芯片，
## 组成 3 枚同元素「纯元谐振线」或 3 枚互异协同元素「三元通量线」时触发链式翻转与高额倍率分！

const BOARD_SIZE: int = 9
const HAND_SIZE: int = 5
const OWNER_NONE: int = 0
const OWNER_PLAYER: int = 1
const OWNER_AI: int = 2

const LINES: Array[Array] = [
	[0, 1, 2],
	[3, 4, 5],
	[6, 7, 8],
	[0, 3, 6],
	[1, 4, 7],
	[2, 5, 8],
	[0, 4, 8],
	[2, 4, 6],
]

# 严格贴合船员人设与非剧透前史的对手档案与牌桌台词
const CREW_PROFILES: Dictionary = {
	"seven": {
		"id": "seven",
		"name": "七",
		"title": "电子黑客 · 快攻连锁流",
		"portrait_id": "seven",
		"fav_element": "electromagnetic",
		"accent": Color("#3FE0C8"),
		"style": "aggressive",
		"intro": "别叫我七号。三行三列的全息阵，我三秒就能算穿你的后手——来吧，押两块废电池！",
		"on_player_flip": "切，这步绕过我防线了……行，有点东西。",
		"on_ai_flip": "抓到漏洞了！整条回路现在归我管。",
		"on_resonance": "谐振三连线接通！听见继电器响了吗？",
		"on_player_win": "服了服了，这盘算你赢。别得意，下次我把固件升一版再来。",
		"on_ai_win": "嘿，矩阵归我。愿赌服输，记你名字簿上一笔。",
	},
	"toma": {
		"id": "toma",
		"name": "托马",
		"title": "前安保机械师 · 铁壁角位流",
		"portrait_id": "toma",
		"fav_element": "kinetic",
		"accent": Color("#68B5E8"),
		"style": "defensive",
		"intro": "轮休时间闲着也是擦刀。四角守严实了，中间再慢慢收口——别留空门。",
		"on_player_flip": "侧翼没封死，是我大意了。",
		"on_ai_flip": "你把弱边露出来了，我不得不吃。",
		"on_resonance": "阵线合拢。这就是标准押运队形。",
		"on_player_win": "打得稳，没露破绽。拿好你的赢筹。",
		"on_ai_win": "记住，先保侧翼，再谈反推。再来一盘吗？",
	},
	"ines": {
		"id": "ines",
		"name": "伊内斯",
		"title": "食堂大姐 · 炙热反打流",
		"portrait_id": "ines",
		"fav_element": "thermal",
		"accent": Color("#FF7A3D"),
		"style": "balanced",
		"intro": "刚炖上热汤，趁烧开的工夫陪你杀一盘。输了可别挑食，把碗里姜汤喝干净！",
		"on_player_flip": "哟，小家伙手挺快啊，把大姐这格掀翻了。",
		"on_ai_flip": "火候到了就得翻面，不然糊锅喽。",
		"on_resonance": "三格热气连成串，这局可暖和起来了！",
		"on_player_win": "漂亮！赢了大姐一局，今晚多给你盛两勺肉沫。",
		"on_ai_win": "姜还是老的辣吧？喝口热茶，歇口气再战。",
	},
	"chen": {
		"id": "chen",
		"name": "老陈",
		"title": "老修船工 · 重压稳健流",
		"portrait_id": "chen",
		"fav_element": "pressure",
		"accent": Color("#E0B04A"),
		"style": "defensive",
		"intro": "扳手放下了，咱用芯片说话。修船和下棋一个理：每颗螺栓都得咬住受力边。",
		"on_player_flip": "嗯，这枚嵌得严实，我的旧焊口崩了。",
		"on_ai_flip": "受力点偏了，一拧就翻过来。",
		"on_resonance": "三点吃力连成梁，这架子散不了。",
		"on_player_win": "好手艺。年轻人眼光比我这老眼准，东西拿去。",
		"on_ai_win": "急什么，先把边角焊牢。下回我让你先走。",
	},
	"miao": {
		"id": "miao",
		"name": "苗岚",
		"title": "医务官 · 精密推演流",
		"portrait_id": "miao",
		"fav_element": "biochemical",
		"accent": Color("#C05A8B"),
		"style": "tactical",
		"intro": "你的神经反应指标刚测完，顺便做一组空间逻辑校验。放心，我不会放水。",
		"on_player_flip": "出乎意料的变量。我记进观察本了。",
		"on_ai_flip": "你的暴露边值低于阈值，按概率必然翻转。",
		"on_resonance": "三节点闭环形成，排异反应解除。",
		"on_player_win": "决策精准，前额叶状态良好。这是你的实验激励。",
		"on_ai_win": "别灰心，你只是在第三手漏算了斜线谐振。",
	},
	"v312": {
		"id": "v312",
		"name": "312 · 留声模拟",
		"title": "旧终端推演谱 · 重力奇点流",
		"portrait_id": "v312",
		"fav_element": "gravity",
		"accent": Color("#A78BFA"),
		"style": "tactical",
		"intro": "[终端留声] 这是我留在 K-7 休闲舱的旧推演算法。累的时候就下一盘，记住：看全局，别只看眼前一格。",
		"on_player_flip": "[留声反馈] 很好的反手切入。你已经学会借势了。",
		"on_ai_flip": "[留声反馈] 中心格的引力会牵动四周，注意边值。",
		"on_resonance": "[留声反馈] 三格共振完成——局部的顺序会改写整张棋盘。",
		"on_player_win": "[留声反馈] 你赢过了我留下的残谱。做得很好，孩子。",
		"on_ai_win": "[留声反馈] 这局是我早年设好的陷阱，重开一次就能破局。",
	},
	"linyan": {
		"id": "linyan",
		"name": "林砚",
		"title": "地质勘测员 · 辐射解算流",
		"portrait_id": "linyan",
		"fav_element": "radiation",
		"accent": Color("#B7E34A"),
		"style": "tactical",
		"intro": "我在休眠舱里错过了七年棋局，正好拿这套全息矩阵活动活动脑子。请多指教。",
		"on_player_flip": "漂亮的切线布局，把我的边界梯度反超了。",
		"on_ai_flip": "按矩阵对角通量推算，这格收益最高。",
		"on_resonance": "共振线锁定！数据模型与实测完全吻合。",
		"on_player_win": "精彩的对局。你对元素协同的直觉比我的表格还快。",
		"on_ai_win": "承让了。其实刚才右上角那手，你只要换高北值的芯片就能翻盘。",
	},
}

const CREW_ORDER: Array[String] = ["seven", "toma", "ines", "chen", "miao", "linyan", "v312"]

# 18 枚高质量量子芯片卡池
const CHIP_CATALOG: Array[Dictionary] = [
	{ "id": "c_kin_spear", "name": "冲量磁矛", "element": "kinetic", "n": 8, "e": 5, "s": 3, "w": 5, "tag": "北向强突" },
	{ "id": "c_kin_rail", "name": "超导滑轨", "element": "kinetic", "n": 5, "e": 8, "s": 4, "w": 4, "tag": "东翼加速" },
	{ "id": "c_kin_shield", "name": "防撞护板", "element": "kinetic", "n": 6, "e": 6, "s": 6, "w": 3, "tag": "三边稳守" },
	{ "id": "c_thm_flare", "name": "日冕炉芯", "element": "thermal", "n": 7, "e": 7, "s": 4, "w": 3, "tag": "东北炽燃" },
	{ "id": "c_thm_vent", "name": "灼缘喷口", "element": "thermal", "n": 4, "e": 6, "s": 8, "w": 4, "tag": "南向喷流" },
	{ "id": "c_thm_slag", "name": "熔核锚块", "element": "thermal", "n": 5, "e": 4, "s": 6, "w": 7, "tag": "西缘压制" },
	{ "id": "c_grv_well", "name": "奇点井核", "element": "gravity", "n": 7, "e": 5, "s": 7, "w": 4, "tag": "纵轴牵引" },
	{ "id": "c_grv_tide", "name": "长庚潮镜", "element": "gravity", "n": 4, "e": 7, "s": 5, "w": 7, "tag": "横轴潮汐" },
	{ "id": "c_grv_anchor", "name": "高重沉锚", "element": "gravity", "n": 6, "e": 5, "s": 6, "w": 6, "tag": "均衡中枢" },
	{ "id": "c_emp_arc", "name": "磁暴线圈", "element": "electromagnetic", "n": 8, "e": 6, "s": 2, "w": 6, "tag": "高频电弧" },
	{ "id": "c_emp_relay", "name": "脉冲中继", "element": "electromagnetic", "n": 5, "e": 7, "s": 5, "w": 5, "tag": "四向均衡" },
	{ "id": "c_emp_cap", "name": "余熵电容", "element": "electromagnetic", "n": 3, "e": 8, "s": 7, "w": 4, "tag": "东南过载" },
	{ "id": "c_prs_valve", "name": "熔压气阀", "element": "pressure", "n": 6, "e": 4, "s": 8, "w": 5, "tag": "下沉增压" },
	{ "id": "c_prs_hull", "name": "厚焊承板", "element": "pressure", "n": 7, "e": 4, "s": 4, "w": 8, "tag": "西北封口" },
	{ "id": "c_rad_geiger", "name": "耀斑探针", "element": "radiation", "n": 9, "e": 3, "s": 5, "w": 5, "tag": "极值北锋" },
	{ "id": "c_rad_lens", "name": "硼铅滤镜", "element": "radiation", "n": 4, "e": 5, "s": 7, "w": 7, "tag": "西南屏蔽" },
	{ "id": "c_bio_vat", "name": "深蓝菌簇", "element": "biochemical", "n": 6, "e": 7, "s": 6, "w": 3, "tag": "增殖三角" },
	{ "id": "c_bio_serum", "name": "相容样本", "element": "biochemical", "n": 5, "e": 5, "s": 5, "w": 8, "tag": "西侧精准" },
]

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var opponent_id: String = "seven"
var difficulty: String = MinigameRewards.DIFF_STANDARD

var board: Array[Dictionary] = []
var player_hand: Array[Dictionary] = []
var ai_hand: Array[Dictionary] = []
var turn_owner: int = OWNER_PLAYER
var turns_played: int = 0
var finished: bool = false
var winner: int = OWNER_NONE # OWNER_PLAYER / OWNER_AI / OWNER_NONE(draw)

var player_bonus_score: int = 0
var ai_bonus_score: int = 0
var player_flips_total: int = 0
var player_resonances: int = 0
var triggered_lines: Dictionary = {} # "idx_key" -> owner

var last_bark: String = ""
var last_events: Array[Dictionary] = []


func start_match(p_opponent_id: String = "seven", p_difficulty: String = MinigameRewards.DIFF_STANDARD, p_seed: int = 20261229) -> void:
	opponent_id = p_opponent_id if CREW_PROFILES.has(p_opponent_id) else "seven"
	difficulty = p_difficulty if p_difficulty == MinigameRewards.DIFF_MASTER else MinigameRewards.DIFF_STANDARD
	rng.seed = p_seed
	finished = false
	winner = OWNER_NONE
	turns_played = 0
	turn_owner = OWNER_PLAYER
	player_bonus_score = 0
	ai_bonus_score = 0
	player_flips_total = 0
	player_resonances = 0
	triggered_lines.clear()
	last_events.clear()

	board.clear()
	for _i: int in range(BOARD_SIZE):
		board.append({})

	player_hand = _deal_hand(OWNER_PLAYER, "")
	var opp_prof: Dictionary = CREW_PROFILES[opponent_id] as Dictionary
	var fav_elem: String = str(opp_prof.get("fav_element", "kinetic"))
	ai_hand = _deal_hand(OWNER_AI, fav_elem)
	last_bark = str(opp_prof.get("intro", ""))


func _deal_hand(owner: int, preferred_elem: String) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for item: Dictionary in CHIP_CATALOG:
		pool.append(item.duplicate(true))
	# Fisher-Yates shuffle with deterministic rng
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Dictionary = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp

	var hand: Array[Dictionary] = []
	if preferred_elem != "":
		for item: Dictionary in pool:
			if str(item["element"]) == preferred_elem and hand.size() < 2:
				hand.append(_make_chip_instance(item, owner))
	for item: Dictionary in pool:
		if hand.size() >= HAND_SIZE:
			break
		var already: bool = false
		for h: Dictionary in hand:
			if str(h["id"]) == str(item["id"]):
				already = true
				break
		if not already:
			hand.append(_make_chip_instance(item, owner))
	return hand


func _make_chip_instance(proto: Dictionary, owner: int) -> Dictionary:
	var chip: Dictionary = proto.duplicate(true)
	chip["owner"] = owner
	chip["boosted"] = false
	if owner == OWNER_AI and difficulty == MinigameRewards.DIFF_MASTER:
		# Master tier gives AI +1 on its highest directional edge (capped at 9)
		var best_k: String = "n"
		var best_v: int = int(chip["n"])
		for k: String in ["e", "s", "w"]:
			if int(chip[k]) > best_v:
				best_v = int(chip[k])
				best_k = k
		chip[best_k] = mini(9, best_v + 1)
	return chip


func get_legal_cells() -> Array[int]:
	var out: Array[int] = []
	for i: int in range(BOARD_SIZE):
		if (board[i] as Dictionary).is_empty():
			out.append(i)
	return out


func can_place(owner: int, hand_idx: int, cell_idx: int) -> bool:
	if finished or turn_owner != owner:
		return false
	if cell_idx < 0 or cell_idx >= BOARD_SIZE:
		return false
	if not (board[cell_idx] as Dictionary).is_empty():
		return false
	var hand: Array[Dictionary] = player_hand if owner == OWNER_PLAYER else ai_hand
	return hand_idx >= 0 and hand_idx < hand.size()


func place_chip(owner: int, hand_idx: int, cell_idx: int) -> Dictionary:
	if not can_place(owner, hand_idx, cell_idx):
		return { "ok": false, "reason": "illegal_move" }
	var hand: Array[Dictionary] = player_hand if owner == OWNER_PLAYER else ai_hand
	var chip: Dictionary = (hand[hand_idx] as Dictionary).duplicate(true)
	hand.remove_at(hand_idx)
	chip["owner"] = owner
	board[cell_idx] = chip
	turns_played += 1

	var flipped_cells: Array[int] = _resolve_adjacent_flips(cell_idx, owner)
	var resonance_hits: Array[Dictionary] = _resolve_resonances(owner)
	var chain_flips: Array[int] = []
	for rh: Dictionary in resonance_hits:
		var cfl: Array = rh.get("chain_flips", []) as Array
		for cf: Variant in cfl:
			chain_flips.append(int(cf))

	var total_flips: int = flipped_cells.size() + chain_flips.size()
	var move_pts: int = 80 + total_flips * 140
	if total_flips >= 2:
		move_pts += 110 * (total_flips - 1)
	for rh2: Dictionary in resonance_hits:
		move_pts += int(rh2.get("bonus", 0))

	if owner == OWNER_PLAYER:
		player_bonus_score += move_pts
		player_flips_total += total_flips
		player_resonances += resonance_hits.size()
	else:
		ai_bonus_score += move_pts

	var opp_prof: Dictionary = CREW_PROFILES[opponent_id] as Dictionary
	if not resonance_hits.is_empty():
		last_bark = str(opp_prof.get("on_resonance", ""))
	elif total_flips > 0:
		last_bark = str(opp_prof.get("on_player_flip" if owner == OWNER_PLAYER else "on_ai_flip", ""))

	var ev: Dictionary = {
		"ok": true,
		"owner": owner,
		"cell": cell_idx,
		"chip": chip,
		"flipped": flipped_cells,
		"chain_flips": chain_flips,
		"resonances": resonance_hits,
		"move_points": move_pts,
	}
	last_events.append(ev)

	if turns_played >= BOARD_SIZE:
		_conclude_match()
	else:
		turn_owner = OWNER_AI if owner == OWNER_PLAYER else OWNER_PLAYER

	return ev


func _resolve_adjacent_flips(cell_idx: int, owner: int) -> Array[int]:
	var flipped: Array[int] = []
	var row: int = cell_idx / 3
	var col: int = cell_idx % 3
	var placed: Dictionary = board[cell_idx] as Dictionary

	var dirs: Array[Dictionary] = [
		{ "dr": -1, "dc": 0, "my": "n", "opp": "s" },
		{ "dr": 0, "dc": 1, "my": "e", "opp": "w" },
		{ "dr": 1, "dc": 0, "my": "s", "opp": "n" },
		{ "dr": 0, "dc": -1, "my": "w", "opp": "e" },
	]
	for d: Dictionary in dirs:
		var nr: int = row + int(d["dr"])
		var nc: int = col + int(d["dc"])
		if nr < 0 or nr > 2 or nc < 0 or nc > 2:
			continue
		var nidx: int = nr * 3 + nc
		var target: Dictionary = board[nidx] as Dictionary
		if target.is_empty() or int(target.get("owner", OWNER_NONE)) == owner:
			continue
		var my_val: int = int(placed.get(str(d["my"]), 0))
		var opp_val: int = int(target.get(str(d["opp"]), 0))
		if my_val > opp_val:
			target["owner"] = owner
			board[nidx] = target
			flipped.append(nidx)
	return flipped


func _resolve_resonances(owner: int) -> Array[Dictionary]:
	var hits: Array[Dictionary] = []
	for li: int in range(LINES.size()):
		var line: Array = LINES[li]
		var key: String = "%d_%d" % [li, owner]
		if triggered_lines.has(key):
			continue
		var elems: Array[String] = []
		var all_mine: bool = true
		for c_var: Variant in line:
			var ci: int = int(c_var)
			var cell: Dictionary = board[ci] as Dictionary
			if cell.is_empty() or int(cell.get("owner", OWNER_NONE)) != owner:
				all_mine = false
				break
			elems.append(str(cell.get("element", "")))
		if not all_mine:
			continue

		var is_pure: bool = (elems[0] == elems[1] and elems[1] == elems[2])
		var is_triflux: bool = (elems[0] != elems[1] and elems[1] != elems[2] and elems[0] != elems[2])
		if not is_pure and not is_triflux:
			continue

		triggered_lines[key] = owner
		var chain_flips: Array[int] = []
		if is_pure:
			# Pure Elemental Resonance triggers a chain flip on up to 1 adjacent enemy chip!
			for c_var: Variant in line:
				var ci: int = int(c_var)
				var adj: Array[int] = _neighbors_of(ci)
				for aidx: int in adj:
					var acell: Dictionary = board[aidx] as Dictionary
					if not acell.is_empty() and int(acell.get("owner", OWNER_NONE)) != owner:
						acell["owner"] = owner
						board[aidx] = acell
						chain_flips.append(aidx)
						break
				if not chain_flips.is_empty():
					break
			hits.append({
				"line_idx": li,
				"cells": line.duplicate(),
				"kind": "pure_resonance",
				"label": "纯元谐振 · 链式翻转",
				"element": elems[0],
				"bonus": 350,
				"chain_flips": chain_flips,
			})
		else:
			# Tri-Flux Resonance fortifies all 3 chips (+1 all edges, capped at 9)
			for c_var: Variant in line:
				var ci: int = int(c_var)
				var cell: Dictionary = board[ci] as Dictionary
				for edge_k: String in ["n", "e", "s", "w"]:
					cell[edge_k] = mini(9, int(cell[edge_k]) + 1)
				cell["boosted"] = true
				board[ci] = cell
			hits.append({
				"line_idx": li,
				"cells": line.duplicate(),
				"kind": "triflux_resonance",
				"label": "三元通量 · 全边增幅",
				"element": "universal",
				"bonus": 220,
				"chain_flips": chain_flips,
			})
	return hits


func _neighbors_of(cell_idx: int) -> Array[int]:
	var row: int = cell_idx / 3
	var col: int = cell_idx % 3
	var out: Array[int] = []
	for d: Vector2i in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1)]:
		var nr: int = row + d.x
		var nc: int = col + d.y
		if nr >= 0 and nr <= 2 and nc >= 0 and nc <= 2:
			out.append(nr * 3 + nc)
	return out


func pick_ai_move() -> Dictionary:
	if finished or turn_owner != OWNER_AI or ai_hand.is_empty():
		return { "ok": false }
	var legal: Array[int] = get_legal_cells()
	if legal.is_empty():
		return { "ok": false }

	var prof: Dictionary = CREW_PROFILES[opponent_id] as Dictionary
	var style: String = str(prof.get("style", "balanced"))
	var best_score: float = -1e9
	var best_hand: int = 0
	var best_cell: int = legal[0]

	for hi: int in range(ai_hand.size()):
		var chip: Dictionary = ai_hand[hi] as Dictionary
		for ci: int in legal:
			var val: float = _evaluate_move(chip, ci, OWNER_AI, style)
			# Small deterministic jitter in Standard mode so matches stay dynamic
			if difficulty == MinigameRewards.DIFF_STANDARD:
				val += rng.randf_range(-18.0, 18.0)
			if val > best_score:
				best_score = val
				best_hand = hi
				best_cell = ci
	return { "ok": true, "hand_idx": best_hand, "cell_idx": best_cell, "eval": best_score }


func execute_ai_turn() -> Dictionary:
	var choice: Dictionary = pick_ai_move()
	if not bool(choice.get("ok", false)):
		return { "ok": false }
	return place_chip(OWNER_AI, int(choice["hand_idx"]), int(choice["cell_idx"]))


func _evaluate_move(chip: Dictionary, cell_idx: int, owner: int, style: String) -> float:
	var row: int = cell_idx / 3
	var col: int = cell_idx % 3
	var score_val: float = 0.0

	# 1. Immediate flips
	var flips: int = 0
	var dirs: Array[Dictionary] = [
		{ "dr": -1, "dc": 0, "my": "n", "opp": "s" },
		{ "dr": 0, "dc": 1, "my": "e", "opp": "w" },
		{ "dr": 1, "dc": 0, "my": "s", "opp": "n" },
		{ "dr": 0, "dc": -1, "my": "w", "opp": "e" },
	]
	var exposed_penalty: float = 0.0
	for d: Dictionary in dirs:
		var nr: int = row + int(d["dr"])
		var nc: int = col + int(d["dc"])
		if nr < 0 or nr > 2 or nc < 0 or nc > 2:
			continue
		var nidx: int = nr * 3 + nc
		var target: Dictionary = board[nidx] as Dictionary
		var my_v: int = int(chip.get(str(d["my"]), 0))
		if target.is_empty():
			# Low exposed edge toward open space is risky
			exposed_penalty += float(maxi(0, 7 - my_v)) * (9.5 if style == "defensive" else 5.0)
		elif int(target.get("owner", OWNER_NONE)) != owner:
			if my_v > int(target.get(str(d["opp"]), 0)):
				flips += 1
	score_val += float(flips) * (135.0 if style == "aggressive" else 110.0)
	if flips >= 2:
		score_val += 70.0
	score_val -= exposed_penalty

	# 2. Corner/Center preference by crew style
	var is_corner: bool = (cell_idx == 0 or cell_idx == 2 or cell_idx == 6 or cell_idx == 8)
	var is_center: bool = (cell_idx == 4)
	if style == "defensive" and is_corner:
		score_val += 32.0
	elif style == "tactical" and is_center:
		score_val += 36.0
	elif style == "aggressive" and is_center:
		score_val += 24.0

	# 3. Line resonance creation & blocking opponent's 2-in-a-row
	var my_elem: String = str(chip.get("element", ""))
	for line: Array in LINES:
		if not line.has(cell_idx):
			continue
		var my_cnt: int = 0
		var opp_cnt: int = 0
		var same_elem_cnt: int = 0
		for cv: Variant in line:
			var ci: int = int(cv)
			if ci == cell_idx:
				continue
			var c: Dictionary = board[ci] as Dictionary
			if c.is_empty():
				continue
			if int(c.get("owner", OWNER_NONE)) == owner:
				my_cnt += 1
				if str(c.get("element", "")) == my_elem:
					same_elem_cnt += 1
			else:
				opp_cnt += 1
		if my_cnt == 2:
			score_val += 175.0 if same_elem_cnt == 2 else 115.0
		elif opp_cnt == 2:
			score_val += 95.0 if (style == "tactical" or difficulty == MinigameRewards.DIFF_MASTER) else 55.0
	return score_val


func get_control_counts() -> Dictionary:
	var p_cnt: int = 0
	var a_cnt: int = 0
	for c: Dictionary in board:
		if c.is_empty():
			continue
		var o: int = int(c.get("owner", OWNER_NONE))
		if o == OWNER_PLAYER:
			p_cnt += 1
		elif o == OWNER_AI:
			a_cnt += 1
	return { "player": p_cnt, "ai": a_cnt }


func _conclude_match() -> void:
	finished = true
	var counts: Dictionary = get_control_counts()
	var p_cnt: int = int(counts["player"])
	var a_cnt: int = int(counts["ai"])
	var prof: Dictionary = CREW_PROFILES[opponent_id] as Dictionary
	if p_cnt > a_cnt:
		winner = OWNER_PLAYER
		player_bonus_score += 420 + (p_cnt - a_cnt) * 85
		last_bark = str(prof.get("on_player_win", ""))
	elif a_cnt > p_cnt:
		winner = OWNER_AI
		last_bark = str(prof.get("on_ai_win", ""))
	else:
		winner = OWNER_NONE
		player_bonus_score += 180
		last_bark = "平局！势均力敌，再来一盘定胜负。"


func compute_final_score() -> int:
	var counts: Dictionary = get_control_counts()
	var base: int = int(counts["player"]) * 110 + player_bonus_score
	return maxi(0, base)


func get_summary() -> Dictionary:
	var counts: Dictionary = get_control_counts()
	var final_score: int = compute_final_score()
	var rank: String = MinigameRewards.rank_from_score(MinigameRewards.GAME_MATRIX_DUEL, final_score, difficulty)
	return {
		"game_id": MinigameRewards.GAME_MATRIX_DUEL,
		"opponent_id": opponent_id,
		"opponent_name": str((CREW_PROFILES[opponent_id] as Dictionary).get("name", opponent_id)),
		"difficulty": difficulty,
		"winner": winner,
		"player_cells": int(counts["player"]),
		"ai_cells": int(counts["ai"]),
		"flips": player_flips_total,
		"resonances": player_resonances,
		"score": final_score,
		"rank": rank,
	}
