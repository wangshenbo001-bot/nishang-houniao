class_name HarmonicCore
extends RefCounted

## 迷你游戏 3：《炉心谐振调律 · Core Harmonic Calibration》纯确定性核心逻辑。
## 双环（标准）/ 三环（深空大师）同心星盘脉冲节拍调律：
## 脉冲环向发光锁区收缩，精准在 ±45ms（PERFECT）/ ±95ms（GREAT）/ ±145ms（GOOD）击发，
## 同时微调相位对齐滑块维持谐振保真度，连击叠加「逆熵超频」倍率并合成和谐科幻和弦。

const PERFECT_WINDOW: float = 0.045
const GREAT_WINDOW: float = 0.095
const GOOD_WINDOW: float = 0.145
const APPROACH_TIME: float = 1.55
const ROUND_DURATION: float = 36.0

# 优美和谐的 D 小调 / F 利底亚五声科幻和弦音阶频率（Hz）
const CHORD_FREQS: Array[float] = [
	293.66, # D4
	329.63, # E4
	349.23, # F4
	440.00, # A4
	523.25, # C5
	587.33, # D5
	659.25, # E5
	783.99, # G5
]

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var difficulty: String = MinigameRewards.DIFF_STANDARD
var lane_count: int = 2
var running: bool = false
var finished: bool = false

var elapsed: float = 0.0
var duration: float = ROUND_DURATION
var score: int = 0
var combo: int = 0
var max_combo: int = 0
var overcharge_stacks: int = 0 # 0..4
var stability: float = 100.0

var phase_value: float = 0.5 # 玩家当前相位滑块 0..1
var target_phase: float = 0.5 # 目标漂移相位 0..1
var phase_fidelity: float = 1.0 # 0.7..1.5 得分系数

var perfect_count: int = 0
var great_count: int = 0
var good_count: int = 0
var miss_count: int = 0

var notes: Array[Dictionary] = []
var events: Array[Dictionary] = []


func start_round(p_difficulty: String = MinigameRewards.DIFF_STANDARD, p_seed: int = 20261229) -> void:
	difficulty = p_difficulty if p_difficulty == MinigameRewards.DIFF_MASTER else MinigameRewards.DIFF_STANDARD
	lane_count = 3 if difficulty == MinigameRewards.DIFF_MASTER else 2
	rng.seed = p_seed
	running = true
	finished = false
	elapsed = 0.0
	duration = ROUND_DURATION
	score = 0
	combo = 0
	max_combo = 0
	overcharge_stacks = 0
	stability = 100.0
	phase_value = 0.5
	target_phase = 0.5
	phase_fidelity = 1.0
	perfect_count = 0
	great_count = 0
	good_count = 0
	miss_count = 0
	notes.clear()
	events.clear()
	_generate_beatmap()


func _generate_beatmap() -> void:
	# 构造具有律动呼吸感与段落渐进的节拍谱面
	var t: float = 1.85
	var step_idx: int = 0
	var base_interval: float = 0.72 if difficulty == MinigameRewards.DIFF_MASTER else 0.96
	var pattern_scale: Array[float] = [1.0, 0.75, 1.0, 0.5, 0.75, 1.25]
	while t < ROUND_DURATION - 1.4:
		var lane: int = step_idx % lane_count
		if step_idx % 5 == 4:
			lane = rng.randi_range(0, lane_count - 1)
		var note_idx: int = (step_idx + lane * 2) % CHORD_FREQS.size()
		var freq: float = CHORD_FREQS[note_idx]
		notes.append({
			"id": step_idx,
			"lane": lane,
			"hit_time": t,
			"freq": freq,
			"note_idx": note_idx,
			"state": "pending", # pending | hit | miss
			"judgement": "",
		})
		var pat: float = pattern_scale[step_idx % pattern_scale.size()]
		var speed_up: float = lerpf(1.0, 0.80, clampf(t / ROUND_DURATION, 0.0, 1.0))
		t += maxf(0.36, base_interval * pat * speed_up)
		step_idx += 1


func consume_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = events.duplicate(true)
	events.clear()
	return out


func set_phase_value(val: float) -> void:
	phase_value = clampf(val, 0.0, 1.0)
	_recompute_fidelity()


func shift_phase(delta_val: float) -> void:
	set_phase_value(phase_value + delta_val)


func _recompute_fidelity() -> void:
	var err: float = absf(phase_value - target_phase)
	# err <= 0.10 gives full 1.5x fidelity; err >= 0.45 drops toward 0.85x
	var align: float = clampf(1.0 - (err / 0.42), 0.0, 1.0)
	phase_fidelity = lerpf(0.85, 1.50, align)


func step(delta: float, phase_input: float = 0.0) -> void:
	if not running or finished:
		return
	var dt: float = clampf(delta, 0.0, 0.05)
	elapsed += dt

	# Smooth organic harmonic drift of target phase
	var drift_spd: float = 0.72 if difficulty == MinigameRewards.DIFF_MASTER else 0.46
	target_phase = clampf(0.5 + 0.34 * sin(elapsed * drift_spd) + 0.12 * cos(elapsed * drift_spd * 1.73), 0.12, 0.88)
	if absf(phase_input) > 0.001:
		phase_value = clampf(phase_value + phase_input * dt * 0.85, 0.0, 1.0)
	_recompute_fidelity()

	# Expire missed notes past GOOD_WINDOW
	for nd: Dictionary in notes:
		if str(nd["state"]) != "pending":
			continue
		var dt_hit: float = elapsed - float(nd["hit_time"])
		if dt_hit > GOOD_WINDOW:
			nd["state"] = "miss"
			nd["judgement"] = "MISS"
			_register_miss(nd)

	if elapsed >= duration or _all_notes_resolved():
		_finish_round()


## 击发谐振脉冲。lane_filter == -1 表示任意最近环（空格/左键通用快捷触发）。
func trigger_pulse(lane_filter: int = -1) -> Dictionary:
	if not running or finished:
		return { "ok": false, "judgement": "IDLE" }
	var best_idx: int = -1
	var best_abs_dt: float = 999.0
	var best_signed_dt: float = 0.0

	for i: int in range(notes.size()):
		var nd: Dictionary = notes[i]
		if str(nd["state"]) != "pending":
			continue
		if lane_filter >= 0 and int(nd["lane"]) != lane_filter:
			continue
		var signed_dt: float = elapsed - float(nd["hit_time"])
		var abs_dt: float = absf(signed_dt)
		if abs_dt < best_abs_dt:
			best_abs_dt = abs_dt
			best_signed_dt = signed_dt
			best_idx = i

	if best_idx < 0 or best_abs_dt > GOOD_WINDOW + 0.06:
		# Empty early tap does small stability shake without killing active note
		stability = maxf(0.0, stability - 2.0)
		events.append({ "type": "empty_tap", "lane": maxi(0, lane_filter) })
		return { "ok": false, "judgement": "EARLY" }

	var target: Dictionary = notes[best_idx]
	if best_abs_dt <= PERFECT_WINDOW:
		return _apply_hit(target, "PERFECT", 150, best_signed_dt)
	if best_abs_dt <= GREAT_WINDOW:
		return _apply_hit(target, "GREAT", 105, best_signed_dt)
	if best_abs_dt <= GOOD_WINDOW:
		return _apply_hit(target, "GOOD", 65, best_signed_dt)

	target["state"] = "miss"
	target["judgement"] = "MISS"
	_register_miss(target)
	return { "ok": true, "judgement": "MISS", "lane": int(target["lane"]), "points": 0 }


func _apply_hit(nd: Dictionary, judge: String, base_pts: int, signed_dt: float) -> Dictionary:
	nd["state"] = "hit"
	nd["judgement"] = judge
	combo += 1
	max_combo = maxi(max_combo, combo)
	overcharge_stacks = mini(4, combo / 5)
	if judge == "PERFECT":
		perfect_count += 1
		stability = minf(100.0, stability + 3.0)
	elif judge == "GREAT":
		great_count += 1
		stability = minf(100.0, stability + 1.5)
	else:
		good_count += 1

	var oc_mult: float = 1.0 + float(overcharge_stacks) * 0.35
	var pts: int = int(roundf(float(base_pts) * oc_mult * phase_fidelity))
	score += pts
	var ev: Dictionary = {
		"type": "hit",
		"judgement": judge,
		"lane": int(nd["lane"]),
		"freq": float(nd["freq"]),
		"note_idx": int(nd["note_idx"]),
		"points": pts,
		"combo": combo,
		"overcharge": overcharge_stacks,
		"timing_ms": int(roundf(signed_dt * 1000.0)),
	}
	events.append(ev)
	if _all_notes_resolved():
		_finish_round()
	return { "ok": true, "judgement": judge, "lane": int(nd["lane"]), "points": pts, "freq": float(nd["freq"]) }


func _register_miss(nd: Dictionary) -> void:
	miss_count += 1
	combo = 0
	overcharge_stacks = 0
	stability = maxf(0.0, stability - 7.5)
	events.append({
		"type": "miss",
		"judgement": "MISS",
		"lane": int(nd["lane"]),
	})


func _all_notes_resolved() -> bool:
	for nd: Dictionary in notes:
		if str(nd["state"]) == "pending":
			return false
	return true


func _finish_round() -> void:
	if finished:
		return
	running = false
	finished = true
	# Stability completion bonus
	score += int(roundf(stability * 4.0))
	var rank: String = MinigameRewards.rank_from_score(MinigameRewards.GAME_HARMONIC, score, difficulty)
	events.append({ "type": "round_end", "score": score, "rank": rank })


func get_active_notes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for nd: Dictionary in notes:
		if str(nd["state"]) != "pending":
			continue
		var time_to_hit: float = float(nd["hit_time"]) - elapsed
		if time_to_hit <= APPROACH_TIME and time_to_hit >= -GOOD_WINDOW:
			var prog: float = 1.0 - (time_to_hit / APPROACH_TIME)
			out.append({
				"id": int(nd["id"]),
				"lane": int(nd["lane"]),
				"progress": prog,
				"time_to_hit": time_to_hit,
				"freq": float(nd["freq"]),
			})
	return out


func get_accuracy_pct() -> float:
	var total: int = perfect_count + great_count + good_count + miss_count
	if total <= 0:
		return 100.0
	var weighted: float = float(perfect_count) * 1.0 + float(great_count) * 0.78 + float(good_count) * 0.50
	return (weighted / float(total)) * 100.0


func get_summary() -> Dictionary:
	var rank: String = MinigameRewards.rank_from_score(MinigameRewards.GAME_HARMONIC, score, difficulty)
	return {
		"game_id": MinigameRewards.GAME_HARMONIC,
		"difficulty": difficulty,
		"score": score,
		"rank": rank,
		"elapsed": elapsed,
		"perfect": perfect_count,
		"great": great_count,
		"good": good_count,
		"miss": miss_count,
		"max_combo": max_combo,
		"stability": int(roundf(stability)),
		"accuracy": roundf(get_accuracy_pct() * 10.0) / 10.0,
	}
