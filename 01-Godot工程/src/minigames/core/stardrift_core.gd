class_name StarDriftCore
extends RefCounted

## 迷你游戏 1：《星轨跃迁勘探 · Star-Drift Pulse Scanner》纯确定性核心逻辑。
## 逻辑坐标系 1200×680；支持惯性推进转向、相位冲刺（无敌穿梭+擦身奖励）、电磁牵引脉冲（范围吸附矿晶）、
## 小行星漂移、离子地雷预警与扫掠太阳耀斑光束。可在 headless 下稳定跑满千帧测试。

const ARENA_W: float = 1200.0
const ARENA_H: float = 680.0
const ROUND_DURATION: float = 45.0
const SHIP_RADIUS: float = 18.0
const SHIP_ACCEL: float = 1120.0
const SHIP_MAX_SPEED: float = 440.0
const SHIP_DRAG: float = 2.65

const DASH_DURATION: float = 0.34
const DASH_COOLDOWN: float = 2.40
const DASH_SPEED: float = 980.0

const TRACTOR_DURATION: float = 0.72
const TRACTOR_COOLDOWN: float = 1.75
const TRACTOR_RADIUS: float = 230.0
const TRACTOR_PULL_ACCEL: float = 1350.0

const COMBO_DECAY_TIME: float = 4.2
const HIT_INVULN_TIME: float = 1.35

const SECTOR_THEMES: Dictionary = {
	"mars_belt": {
		"name": "火星赤沙小行星带",
		"subtitle": "铁尘碎岩与高频微陨石流",
		"primary_color": Color("#E07A48"),
		"accent_color": Color("#F5C36B"),
		"bg_tint": Color("#1A0D0B"),
		"crystal_name": "赤铁晶簇",
		"flare_rate": 1.0,
	},
	"venus_storm": {
		"name": "金星硫酸云风暴带",
		"subtitle": "强电磁风暴与浮游离子雷群",
		"primary_color": Color("#E0B04A"),
		"accent_color": Color("#55E6C8"),
		"bg_tint": Color("#141208"),
		"crystal_name": "高压凝芯",
		"flare_rate": 1.15,
	},
	"pink_nebula": {
		"name": "粉紫晶簇星云带",
		"subtitle": "逆熵粉紫星尘与高密度稀有晶簇",
		"primary_color": Color("#E879F9"),
		"accent_color": Color("#67E8F9"),
		"bg_tint": Color("#14091D"),
		"crystal_name": "粉紫逆熵晶",
		"flare_rate": 1.25,
	},
}

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var sector_id: String = "pink_nebula"
var difficulty: String = MinigameRewards.DIFF_STANDARD
var running: bool = false
var finished: bool = false

var elapsed: float = 0.0
var time_left: float = ROUND_DURATION
var score: int = 0
var combo: int = 0
var max_combo: int = 0
var combo_timer: float = 0.0
var multiplier: float = 1.0

var hull: int = 4
var max_hull: int = 4
var invuln_timer: float = 0.0

var ship_pos: Vector2 = Vector2(ARENA_W * 0.5, ARENA_H * 0.5)
var ship_vel: Vector2 = Vector2.ZERO
var ship_angle: float = -PI * 0.5
var dash_timer: float = 0.0
var dash_cd: float = 0.0
var dash_dir: Vector2 = Vector2.RIGHT
var tractor_timer: float = 0.0
var tractor_cd: float = 0.0
var tractor_wave_radius: float = 0.0

var crystals_collected: int = 0
var entropy_shards_collected: int = 0
var near_misses: int = 0
var hits_taken: int = 0

var nodes: Array[Dictionary] = []
var asteroids: Array[Dictionary] = []
var mines: Array[Dictionary] = []
var flares: Array[Dictionary] = []
var trail: Array[Dictionary] = []
var events: Array[Dictionary] = []

var _next_entity_id: int = 1
var _spawn_node_cd: float = 0.4
var _spawn_asteroid_cd: float = 0.7
var _spawn_mine_cd: float = 3.2
var _spawn_flare_cd: float = 6.5


func start_round(p_sector_id: String = "pink_nebula", p_difficulty: String = MinigameRewards.DIFF_STANDARD, p_seed: int = 20261229) -> void:
	sector_id = p_sector_id if SECTOR_THEMES.has(p_sector_id) else "pink_nebula"
	difficulty = p_difficulty if (p_difficulty == MinigameRewards.DIFF_MASTER) else MinigameRewards.DIFF_STANDARD
	rng.seed = p_seed
	running = true
	finished = false
	elapsed = 0.0
	time_left = ROUND_DURATION
	score = 0
	combo = 0
	max_combo = 0
	combo_timer = 0.0
	multiplier = 1.0
	max_hull = 3 if difficulty == MinigameRewards.DIFF_MASTER else 4
	hull = max_hull
	invuln_timer = 0.6

	ship_pos = Vector2(ARENA_W * 0.5, ARENA_H * 0.55)
	ship_vel = Vector2.ZERO
	ship_angle = -PI * 0.5
	dash_timer = 0.0
	dash_cd = 0.0
	tractor_timer = 0.0
	tractor_cd = 0.0
	tractor_wave_radius = 0.0

	crystals_collected = 0
	entropy_shards_collected = 0
	near_misses = 0
	hits_taken = 0

	nodes.clear()
	asteroids.clear()
	mines.clear()
	flares.clear()
	trail.clear()
	events.clear()
	_next_entity_id = 1
	_spawn_node_cd = 0.35
	_spawn_asteroid_cd = 0.85
	_spawn_mine_cd = 3.4 if difficulty == MinigameRewards.DIFF_STANDARD else 2.2
	_spawn_flare_cd = 6.2 if difficulty == MinigameRewards.DIFF_STANDARD else 4.6

	# Initial harvestable field so the arena feels alive at t=0
	for _i: int in range(6):
		_spawn_crystal_node(true)
	for _j: int in range(4):
		_spawn_asteroid(true)


func consume_events() -> Array[Dictionary]:
	var copy: Array[Dictionary] = events.duplicate(true)
	events.clear()
	return copy


func trigger_phase_dash(aim_dir: Vector2 = Vector2.ZERO) -> bool:
	if not running or finished or dash_cd > 0.0:
		return false
	var dir: Vector2 = aim_dir.normalized() if aim_dir.length_squared() > 0.01 else (
		ship_vel.normalized() if ship_vel.length_squared() > 16.0 else Vector2.from_angle(ship_angle)
	)
	dash_dir = dir
	dash_timer = DASH_DURATION
	dash_cd = DASH_COOLDOWN
	ship_angle = dir.angle()
	ship_vel = dir * DASH_SPEED
	events.append({ "type": "dash", "pos": ship_pos, "dir": dir })
	return true


func trigger_tractor_pulse() -> bool:
	if not running or finished or tractor_cd > 0.0:
		return false
	tractor_timer = TRACTOR_DURATION
	tractor_cd = TRACTOR_COOLDOWN
	tractor_wave_radius = 24.0
	events.append({ "type": "tractor", "pos": ship_pos })
	return true


func step(delta: float, move_input: Vector2, want_dash: bool = false, want_tractor: bool = false) -> void:
	if not running or finished:
		return
	var dt: float = clampf(delta, 0.0, 0.05)
	elapsed += dt
	time_left = maxf(0.0, ROUND_DURATION - elapsed)
	if time_left <= 0.0:
		_finish_round(false)
		return

	if want_dash:
		trigger_phase_dash(move_input)
	if want_tractor:
		trigger_tractor_pulse()

	dash_cd = maxf(0.0, dash_cd - dt)
	tractor_cd = maxf(0.0, tractor_cd - dt)
	invuln_timer = maxf(0.0, invuln_timer - dt)

	if combo > 0:
		combo_timer -= dt
		if combo_timer <= 0.0:
			combo = 0
			multiplier = 1.0

	_update_ship(dt, move_input)
	_update_spawners(dt)
	_update_nodes(dt)
	_update_asteroids(dt)
	_update_mines(dt)
	_update_flares(dt)

	if hull <= 0:
		_finish_round(true)


func _update_ship(dt: float, move_input: Vector2) -> void:
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - dt)
		ship_vel = dash_dir * DASH_SPEED
		trail.append({ "pos": ship_pos, "angle": ship_angle, "life": 0.28, "dash": true })
	else:
		var inp: Vector2 = move_input
		if inp.length_squared() > 1.0:
			inp = inp.normalized()
		ship_vel += inp * SHIP_ACCEL * dt
		var drag_factor: float = exp(-SHIP_DRAG * dt)
		ship_vel *= drag_factor
		var spd: float = ship_vel.length()
		if spd > SHIP_MAX_SPEED:
			ship_vel = ship_vel * (SHIP_MAX_SPEED / spd)
		if inp.length_squared() > 0.02:
			var target_ang: float = inp.angle()
			ship_angle = lerp_angle(ship_angle, target_ang, clampf(dt * 14.0, 0.0, 1.0))
		elif spd > 22.0:
			ship_angle = lerp_angle(ship_angle, ship_vel.angle(), clampf(dt * 8.0, 0.0, 1.0))
		if spd > 70.0:
			trail.append({ "pos": ship_pos, "angle": ship_angle, "life": 0.16, "dash": false })

	ship_pos += ship_vel * dt
	# Soft elastic wall containment
	var pad: float = SHIP_RADIUS + 14.0
	if ship_pos.x < pad:
		ship_pos.x = pad
		ship_vel.x = absf(ship_vel.x) * 0.45
	elif ship_pos.x > ARENA_W - pad:
		ship_pos.x = ARENA_W - pad
		ship_vel.x = -absf(ship_vel.x) * 0.45
	if ship_pos.y < pad:
		ship_pos.y = pad
		ship_vel.y = absf(ship_vel.y) * 0.45
	elif ship_pos.y > ARENA_H - pad:
		ship_pos.y = ARENA_H - pad
		ship_vel.y = -absf(ship_vel.y) * 0.45

	if tractor_timer > 0.0:
		tractor_timer = maxf(0.0, tractor_timer - dt)
		var prog: float = 1.0 - (tractor_timer / TRACTOR_DURATION)
		tractor_wave_radius = lerpf(28.0, TRACTOR_RADIUS, clampf(prog * 1.4, 0.0, 1.0))
	else:
		tractor_wave_radius = 0.0

	var next_trail: Array[Dictionary] = []
	for tr: Dictionary in trail:
		var nl: float = float(tr.get("life", 0.0)) - dt
		if nl > 0.0:
			tr["life"] = nl
			next_trail.append(tr)
	trail = next_trail


func _update_spawners(dt: float) -> void:
	var diff_scale: float = 1.28 if difficulty == MinigameRewards.DIFF_MASTER else 1.0
	var ramp: float = 1.0 + (elapsed / ROUND_DURATION) * 0.55
	var theme_d: Dictionary = SECTOR_THEMES.get(sector_id, {}) as Dictionary
	var flare_rate: float = float(theme_d.get("flare_rate", 1.0))

	_spawn_node_cd -= dt
	if _spawn_node_cd <= 0.0 and nodes.size() < 12:
		_spawn_crystal_node(false)
		_spawn_node_cd = rng.randf_range(0.75, 1.30) / (0.85 + 0.3 * ramp)

	_spawn_asteroid_cd -= dt
	var max_ast: int = 11 if difficulty == MinigameRewards.DIFF_MASTER else 8
	if _spawn_asteroid_cd <= 0.0 and asteroids.size() < max_ast:
		_spawn_asteroid(false)
		_spawn_asteroid_cd = rng.randf_range(1.1, 1.85) / (diff_scale * ramp)

	_spawn_mine_cd -= dt
	var max_mines: int = 5 if difficulty == MinigameRewards.DIFF_MASTER else 3
	if _spawn_mine_cd <= 0.0 and mines.size() < max_mines:
		_spawn_mine()
		_spawn_mine_cd = rng.randf_range(3.6, 5.2) / (diff_scale * ramp)

	_spawn_flare_cd -= dt
	if _spawn_flare_cd <= 0.0 and flares.size() < 2:
		_spawn_flare()
		_spawn_flare_cd = rng.randf_range(6.4, 8.8) / (diff_scale * flare_rate)


func _spawn_crystal_node(inside_arena: bool) -> void:
	var is_entropy: bool = rng.randf() < (0.34 if sector_id == "pink_nebula" else 0.25)
	var pos: Vector2
	var vel: Vector2
	if inside_arena:
		pos = Vector2(rng.randf_range(90.0, ARENA_W - 90.0), rng.randf_range(80.0, ARENA_H - 80.0))
		if pos.distance_to(ship_pos) < 110.0:
			pos.x = fposmod(pos.x + 260.0, ARENA_W - 140.0) + 70.0
		vel = Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(28.0, 68.0)
	else:
		var edge: int = rng.randi_range(0, 3)
		pos = _edge_pos(edge, 30.0)
		var target: Vector2 = Vector2(rng.randf_range(220.0, ARENA_W - 220.0), rng.randf_range(140.0, ARENA_H - 140.0))
		vel = (target - pos).normalized() * rng.randf_range(55.0, 115.0)
	var nid: int = _next_entity_id
	_next_entity_id += 1
	nodes.append({
		"id": nid,
		"kind": "entropy_shard" if is_entropy else "crystal",
		"pos": pos,
		"vel": vel,
		"radius": 16.0 if is_entropy else 13.0,
		"value": 180 if is_entropy else 100,
		"rot": rng.randf_range(0.0, TAU),
		"rot_spd": rng.randf_range(-2.2, 2.2),
		"life": 14.0,
		"tethered": false,
	})


func _spawn_asteroid(inside_arena: bool) -> void:
	var pos: Vector2
	var vel: Vector2
	var radius: float = rng.randf_range(22.0, 38.0)
	var spd_mult: float = 1.22 if difficulty == MinigameRewards.DIFF_MASTER else 1.0
	if inside_arena:
		pos = Vector2(rng.randf_range(70.0, ARENA_W - 70.0), rng.randf_range(70.0, ARENA_H - 70.0))
		if pos.distance_to(ship_pos) < 220.0:
			pos = Vector2(110.0, 110.0) if ship_pos.x > ARENA_W * 0.5 else Vector2(ARENA_W - 110.0, ARENA_H - 110.0)
		vel = Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(60.0, 125.0) * spd_mult
	else:
		var edge: int = rng.randi_range(0, 3)
		pos = _edge_pos(edge, -radius - 10.0)
		var aim: Vector2 = Vector2(rng.randf_range(180.0, ARENA_W - 180.0), rng.randf_range(120.0, ARENA_H - 120.0))
		vel = (aim - pos).normalized() * rng.randf_range(85.0, 175.0) * spd_mult
	var verts: PackedVector2Array = PackedVector2Array()
	var sides: int = rng.randi_range(7, 10)
	for i: int in range(sides):
		var ang: float = (float(i) / float(sides)) * TAU
		var r: float = radius * rng.randf_range(0.76, 1.08)
		verts.append(Vector2(cos(ang) * r, sin(ang) * r))
	var aid: int = _next_entity_id
	_next_entity_id += 1
	asteroids.append({
		"id": aid,
		"pos": pos,
		"vel": vel,
		"radius": radius,
		"rot": rng.randf_range(0.0, TAU),
		"rot_spd": rng.randf_range(-1.6, 1.6),
		"verts": verts,
		"near_miss_awarded": false,
	})


func _spawn_mine() -> void:
	var pos: Vector2 = Vector2(rng.randf_range(130.0, ARENA_W - 130.0), rng.randf_range(110.0, ARENA_H - 110.0))
	if pos.distance_to(ship_pos) < 180.0:
		pos.x = clampf(ARENA_W - ship_pos.x, 130.0, ARENA_W - 130.0)
	var mid: int = _next_entity_id
	_next_entity_id += 1
	mines.append({
		"id": mid,
		"pos": pos,
		"vel": Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(22.0, 48.0),
		"arm_timer": 1.35,
		"life": 8.5,
		"trigger_radius": 92.0,
		"blast_radius": 78.0,
		"detonate_timer": -1.0,
		"near_miss_awarded": false,
	})


func _spawn_flare() -> void:
	var horizontal: bool = rng.randf() < 0.6
	var sweep_dir: float = 1.0 if rng.randf() < 0.5 else -1.0
	var fid: int = _next_entity_id
	_next_entity_id += 1
	var start_coord: float = rng.randf_range(120.0, (ARENA_H - 120.0) if horizontal else (ARENA_W - 120.0))
	flares.append({
		"id": fid,
		"horizontal": horizontal,
		"coord": start_coord,
		"sweep_spd": sweep_dir * rng.randf_range(55.0, 95.0),
		"half_width": 26.0,
		"warn_timer": 1.45,
		"active_timer": 1.55,
	})


func _edge_pos(edge: int, inset: float) -> Vector2:
	match edge:
		0:
			return Vector2(rng.randf_range(60.0, ARENA_W - 60.0), inset)
		1:
			return Vector2(ARENA_W - inset, rng.randf_range(60.0, ARENA_H - 60.0))
		2:
			return Vector2(rng.randf_range(60.0, ARENA_W - 60.0), ARENA_H - inset)
		_:
			return Vector2(inset, rng.randf_range(60.0, ARENA_H - 60.0))


func _update_nodes(dt: float) -> void:
	var kept: Array[Dictionary] = []
	for nd: Dictionary in nodes:
		var pos: Vector2 = nd["pos"] as Vector2
		var vel: Vector2 = nd["vel"] as Vector2
		var life: float = float(nd["life"]) - dt
		if life <= 0.0:
			continue
		var dist: float = pos.distance_to(ship_pos)
		var tethered: bool = false
		if tractor_timer > 0.0 and dist <= TRACTOR_RADIUS:
			tethered = true
			var pull_dir: Vector2 = (ship_pos - pos).normalized()
			vel += pull_dir * TRACTOR_PULL_ACCEL * dt
			if vel.length() > 540.0:
				vel = vel.normalized() * 540.0
		elif dist <= 78.0:
			# Subtle close-range magnetic scoop
			vel += (ship_pos - pos).normalized() * 340.0 * dt
		pos += vel * dt
		# Keep drifting nodes inside arena bounds softly
		if pos.x < 28.0 or pos.x > ARENA_W - 28.0:
			vel.x = -vel.x
			pos.x = clampf(pos.x, 28.0, ARENA_W - 28.0)
		if pos.y < 28.0 or pos.y > ARENA_H - 28.0:
			vel.y = -vel.y
			pos.y = clampf(pos.y, 28.0, ARENA_H - 28.0)
		nd["pos"] = pos
		nd["vel"] = vel
		nd["rot"] = float(nd["rot"]) + float(nd["rot_spd"]) * dt
		nd["life"] = life
		nd["tethered"] = tethered

		var pick_r: float = SHIP_RADIUS + float(nd["radius"]) + (12.0 if tethered else 4.0)
		if pos.distance_to(ship_pos) <= pick_r:
			_collect_node(nd, tethered)
			continue
		kept.append(nd)
	nodes = kept


func _collect_node(nd: Dictionary, via_tractor: bool) -> void:
	combo += 1
	max_combo = maxi(max_combo, combo)
	combo_timer = COMBO_DECAY_TIME
	multiplier = minf(5.0, 1.0 + float(combo) * 0.25)
	var base_val: int = int(nd["value"])
	var bonus_mult: float = 1.25 if via_tractor else 1.0
	var gained: int = int(roundf(float(base_val) * multiplier * bonus_mult))
	score += gained
	if str(nd["kind"]) == "entropy_shard":
		entropy_shards_collected += 1
	else:
		crystals_collected += 1
	events.append({
		"type": "collect",
		"kind": str(nd["kind"]),
		"pos": nd["pos"],
		"points": gained,
		"combo": combo,
		"via_tractor": via_tractor,
	})


func _update_asteroids(dt: float) -> void:
	var kept: Array[Dictionary] = []
	for ast: Dictionary in asteroids:
		var pos: Vector2 = (ast["pos"] as Vector2) + (ast["vel"] as Vector2) * dt
		ast["pos"] = pos
		ast["rot"] = float(ast["rot"]) + float(ast["rot_spd"]) * dt
		var r: float = float(ast["radius"])
		if pos.x < -120.0 or pos.x > ARENA_W + 120.0 or pos.y < -120.0 or pos.y > ARENA_H + 120.0:
			continue
		var dist: float = pos.distance_to(ship_pos)
		if dist < r + SHIP_RADIUS - 3.0:
			if dash_timer > 0.0:
				if not bool(ast["near_miss_awarded"]):
					ast["near_miss_awarded"] = true
					_award_near_miss(pos)
			else:
				_damage_ship(pos, "小行星撞击")
				# Knockback bounce away from asteroid
				var push: Vector2 = (ship_pos - pos).normalized()
				ship_vel = push * 320.0
		elif dash_timer > 0.0 and dist < r + SHIP_RADIUS + 34.0 and not bool(ast["near_miss_awarded"]):
			ast["near_miss_awarded"] = true
			_award_near_miss(pos)
		kept.append(ast)
	asteroids = kept


func _update_mines(dt: float) -> void:
	var kept: Array[Dictionary] = []
	for mn: Dictionary in mines:
		var pos: Vector2 = (mn["pos"] as Vector2) + (mn["vel"] as Vector2) * dt
		if pos.x < 50.0 or pos.x > ARENA_W - 50.0:
			var mv: Vector2 = mn["vel"] as Vector2
			mv.x = -mv.x
			mn["vel"] = mv
		if pos.y < 50.0 or pos.y > ARENA_H - 50.0:
			var mv2: Vector2 = mn["vel"] as Vector2
			mv2.y = -mv2.y
			mn["vel"] = mv2
		mn["pos"] = pos
		mn["life"] = float(mn["life"]) - dt
		if float(mn["life"]) <= 0.0:
			continue
		var arm: float = maxf(0.0, float(mn["arm_timer"]) - dt)
		mn["arm_timer"] = arm
		var det: float = float(mn["detonate_timer"])
		if det >= 0.0:
			det -= dt
			mn["detonate_timer"] = det
			if det <= 0.0:
				events.append({ "type": "mine_blast", "pos": pos, "radius": float(mn["blast_radius"]) })
				if pos.distance_to(ship_pos) <= float(mn["blast_radius"]) + SHIP_RADIUS * 0.6:
					if dash_timer > 0.0:
						if not bool(mn["near_miss_awarded"]):
							mn["near_miss_awarded"] = true
							_award_near_miss(pos)
					else:
						_damage_ship(pos, "离子雷爆震")
				continue
		elif arm <= 0.0:
			var d: float = pos.distance_to(ship_pos)
			if d <= float(mn["trigger_radius"]):
				mn["detonate_timer"] = 0.62
				events.append({ "type": "mine_arm", "pos": pos })
		kept.append(mn)
	mines = kept


func _update_flares(dt: float) -> void:
	var kept: Array[Dictionary] = []
	for fl: Dictionary in flares:
		var warn: float = float(fl["warn_timer"])
		if warn > 0.0:
			fl["warn_timer"] = maxf(0.0, warn - dt)
			kept.append(fl)
			continue
		var active: float = float(fl["active_timer"]) - dt
		fl["active_timer"] = active
		if active <= 0.0:
			continue
		var coord: float = float(fl["coord"]) + float(fl["sweep_spd"]) * dt
		fl["coord"] = coord
		var horiz: bool = bool(fl["horizontal"])
		var hw: float = float(fl["half_width"])
		var dist_axis: float = absf(ship_pos.y - coord) if horiz else absf(ship_pos.x - coord)
		if dist_axis <= hw + SHIP_RADIUS * 0.65:
			if dash_timer > 0.0:
				_award_near_miss(ship_pos)
			else:
				_damage_ship(ship_pos, "太阳耀斑扫掠")
		kept.append(fl)
	flares = kept


func _award_near_miss(pos: Vector2) -> void:
	near_misses += 1
	combo += 1
	max_combo = maxi(max_combo, combo)
	combo_timer = COMBO_DECAY_TIME
	multiplier = minf(5.0, 1.0 + float(combo) * 0.25)
	var pts: int = int(roundf(120.0 * multiplier))
	score += pts
	events.append({ "type": "near_miss", "pos": pos, "points": pts })


func _damage_ship(src_pos: Vector2, reason: String) -> void:
	if invuln_timer > 0.0 or dash_timer > 0.0:
		return
	hull = maxi(0, hull - 1)
	hits_taken += 1
	invuln_timer = HIT_INVULN_TIME
	combo = 0
	multiplier = 1.0
	combo_timer = 0.0
	events.append({ "type": "hit", "pos": src_pos, "reason": reason, "hull": hull })


func _finish_round(hull_depleted: bool) -> void:
	running = false
	finished = true
	if not hull_depleted:
		# Survival hull integrity bonus
		score += hull * 140
	var rank: String = MinigameRewards.rank_from_score(MinigameRewards.GAME_STARDRIFT, score, difficulty)
	events.append({
		"type": "round_end",
		"score": score,
		"rank": rank,
		"hull_depleted": hull_depleted,
	})


func get_summary() -> Dictionary:
	var rank: String = MinigameRewards.rank_from_score(MinigameRewards.GAME_STARDRIFT, score, difficulty)
	return {
		"game_id": MinigameRewards.GAME_STARDRIFT,
		"sector_id": sector_id,
		"difficulty": difficulty,
		"score": score,
		"rank": rank,
		"elapsed": elapsed,
		"hull": hull,
		"max_hull": max_hull,
		"crystals": crystals_collected,
		"entropy_shards": entropy_shards_collected,
		"near_misses": near_misses,
		"max_combo": max_combo,
		"hits_taken": hits_taken,
	}
