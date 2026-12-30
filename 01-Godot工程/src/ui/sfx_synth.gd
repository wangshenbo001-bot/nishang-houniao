class_name SfxSynth
extends Node

const MIX_RATE: int = 44100
const POOL_SIZE: int = 12
const SFX_BUS_NAME: StringName = &"SFX"
const UI_BUS_NAME: StringName = &"UI"
const AMB_DUCK_BUS_NAME: StringName = &"AmbienceDuck"
const AMB_BUS_NAME: StringName = &"Ambience"
const UI_SOUNDS: Array[String] = [
	"card_hover", "ui_hover", "ui_click", "card_draw", "card_discard", "node_enter", "coin_gain",
]
const COMBO_SEMITONES: Array[float] = [1.0, 1.0595, 1.1225, 1.1892, 1.2599, 1.3348, 1.4142]
const DUCK_TRIGGERS: Array[String] = [
	"heavy_hit", "hit_weak_crit", "explosion", "overdrive", "shield_break", "player_hurt", "battle_intro_boss",
]

var muted: bool = false
var _streams: Dictionary[String, AudioStreamWAV] = {}
var _stream_pools: Dictionary[String, Array] = {}
var _last_take_idx: Dictionary[String, int] = {}
var _amb_beds: Dictionary[String, AudioStreamWAV] = {}
var _current_amb_bed: String = ""
var _amb_a: AudioStreamPlayer = null
var _amb_b: AudioStreamPlayer = null
var _amb_active_is_a: bool = true
var _amb_xfade_tw: Tween = null
var _duck_tw: Tween = null
var _players: Array[AudioStreamPlayer] = []
var _bus_sliders: Dictionary[String, float] = {
	"Master": 0.85,
	"SFX": 0.88,
	"UI": 0.72,
	"Ambience": 0.48,
}
var _noise_state: int = 123456789
var _pitch_rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_pitch_rng.seed = 424242
	_ensure_buses()
	_build_pool()
	_generate_all_streams()
	_apply_all_bus_volumes()
	_start_ambience()


func _ensure_buses() -> void:
	# Master protection: gentle bus glue compressor + ceiling limiter at -1.0 dB
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx >= 0 and AudioServer.get_bus_effect_count(master_idx) == 0:
		var comp: AudioEffectCompressor = AudioEffectCompressor.new()
		comp.threshold = -10.0
		comp.ratio = 2.5
		comp.attack_us = 2000.0
		comp.release_ms = 180.0
		AudioServer.add_bus_effect(master_idx, comp)
		var lim: AudioEffectLimiter = AudioEffectLimiter.new()
		lim.ceiling_db = -1.0
		AudioServer.add_bus_effect(master_idx, lim)

	# AmbienceDuck sits between Ambience and Master so ducking NEVER overwrites user's Ambience slider!
	if AudioServer.get_bus_index(AMB_DUCK_BUS_NAME) == -1:
		AudioServer.add_bus()
		var d_idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(d_idx, AMB_DUCK_BUS_NAME)
		AudioServer.set_bus_send(d_idx, &"Master")

	for bname: StringName in [SFX_BUS_NAME, UI_BUS_NAME, AMB_BUS_NAME]:
		if AudioServer.get_bus_index(bname) == -1:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, AMB_DUCK_BUS_NAME if bname == AMB_BUS_NAME else &"Master")

	# Subtle industrial foundry chamber reverb on SFX bus
	var sfx_idx: int = AudioServer.get_bus_index(SFX_BUS_NAME)
	if sfx_idx >= 0 and AudioServer.get_bus_effect_count(sfx_idx) == 0:
		var rev: AudioEffectReverb = AudioEffectReverb.new()
		rev.room_size = 0.28
		rev.damping = 0.68
		rev.spread = 0.75
		rev.wet = 0.14
		rev.dry = 0.92
		AudioServer.add_bus_effect(sfx_idx, rev)


func _build_pool() -> void:
	_players = []
	for _i: int in range(POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = SFX_BUS_NAME
		add_child(p)
		_players.append(p)
	_amb_a = AudioStreamPlayer.new()
	_amb_a.bus = AMB_BUS_NAME
	add_child(_amb_a)
	_amb_b = AudioStreamPlayer.new()
	_amb_b.bus = AMB_BUS_NAME
	add_child(_amb_b)


func _start_ambience() -> void:
	if DisplayServer.get_name() == "headless" or _amb_a == null:
		return
	_current_amb_bed = "foundry"
	_amb_a.stream = _amb_beds["foundry"]
	_amb_a.volume_db = -17.0
	_amb_a.pitch_scale = 1.0
	_amb_a.play()
	_amb_b.volume_db = -60.0
	_amb_active_is_a = true


func _amb_bed_for_weather(weather_id: String) -> String:
	if weather_id == "gale" or weather_id == "tempest":
		return "gale"
	if weather_id in ["heavy_gravity", "event_horizon", "aurora", "prism_aurora", "cold_snap", "absolute_zero", "rich_oxygen"]:
		return "void"
	return "foundry"


func set_weather_ambience(weather_id: String, in_overdrive: bool) -> void:
	if _amb_a == null or _amb_b == null or DisplayServer.get_name() == "headless":
		return
	var target_bed: String = _amb_bed_for_weather(weather_id)
	var target_vol: float = -12.5 if in_overdrive else -17.0
	var target_pitch: float = 1.22 if in_overdrive else 1.0
	if target_bed != _current_amb_bed and _amb_beds.has(target_bed):
		_current_amb_bed = target_bed
		var incoming: AudioStreamPlayer = _amb_b if _amb_active_is_a else _amb_a
		var outgoing: AudioStreamPlayer = _amb_a if _amb_active_is_a else _amb_b
		_amb_active_is_a = not _amb_active_is_a
		incoming.stream = _amb_beds[target_bed]
		incoming.volume_db = -42.0
		incoming.pitch_scale = target_pitch
		incoming.play()
		if _amb_xfade_tw != null and _amb_xfade_tw.is_valid():
			_amb_xfade_tw.kill()
		_amb_xfade_tw = create_tween()
		_amb_xfade_tw.set_ignore_time_scale(true)
		_amb_xfade_tw.set_parallel(true)
		_amb_xfade_tw.tween_property(incoming, "volume_db", target_vol, 0.55)
		_amb_xfade_tw.tween_property(outgoing, "volume_db", -52.0, 0.55)
		_amb_xfade_tw.chain().tween_callback(outgoing.stop)
	else:
		var active_p: AudioStreamPlayer = _amb_a if _amb_active_is_a else _amb_b
		active_p.pitch_scale = target_pitch
		active_p.volume_db = target_vol


func set_overdrive_ambience(active: bool) -> void:
	if _amb_a == null or DisplayServer.get_name() == "headless":
		return
	var active_p: AudioStreamPlayer = _amb_a if _amb_active_is_a else _amb_b
	active_p.pitch_scale = 1.22 if active else 1.0
	active_p.volume_db = -12.5 if active else -17.0


func duck_ambience(db_drop: float = -10.0, hold_s: float = 0.08, release_s: float = 0.42) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var d_idx: int = AudioServer.get_bus_index(AMB_DUCK_BUS_NAME)
	if d_idx < 0:
		return
	if _duck_tw != null and _duck_tw.is_valid():
		_duck_tw.kill()
	AudioServer.set_bus_volume_db(d_idx, db_drop)
	_duck_tw = create_tween()
	_duck_tw.set_ignore_time_scale(true)
	_duck_tw.tween_interval(hold_s)
	_duck_tw.tween_method(func(db: float) -> void:
		AudioServer.set_bus_volume_db(d_idx, db)
	, db_drop, 0.0, release_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func set_bus_slider(bus_name: StringName, slider01: float) -> void:
	var val: float = clampf(slider01, 0.0, 1.0)
	_bus_sliders[str(bus_name)] = val
	_apply_bus_volume(bus_name, val)


func get_bus_slider(bus_name: StringName) -> float:
	return float(_bus_sliders.get(str(bus_name), 0.8))


func _apply_all_bus_volumes() -> void:
	for bname: StringName in [&"Master", SFX_BUS_NAME, UI_BUS_NAME, AMB_BUS_NAME]:
		_apply_bus_volume(bname, float(_bus_sliders.get(str(bname), 0.8)))


func _apply_bus_volume(bus_name: StringName, slider01: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var gain: float = slider01 * slider01
	AudioServer.set_bus_mute(idx, muted or slider01 <= 0.001)
	if gain > 0.0001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(gain))


func set_muted(is_muted: bool) -> void:
	muted = is_muted
	_apply_all_bus_volumes()


func get_stream_names() -> Array[String]:
	var names: Array[String] = []
	for k: String in _streams.keys():
		names.append(k)
	names.sort()
	return names


func _pick_take(sfx_name: String) -> AudioStreamWAV:
	if _stream_pools.has(sfx_name):
		var pool: Array = _stream_pools[sfx_name]
		if pool.size() > 1:
			var last_i: int = int(_last_take_idx.get(sfx_name, -1))
			var pick: int = _pitch_rng.randi_range(0, pool.size() - 1)
			if pick == last_i:
				pick = (pick + 1) % pool.size()
			_last_take_idx[sfx_name] = pick
			return pool[pick] as AudioStreamWAV
		elif pool.size() == 1:
			return pool[0] as AudioStreamWAV
	return _streams[sfx_name]


func play(sfx_name: String, volume_db: float = -8.0, pitch_mult: float = 1.0) -> void:
	if muted or DisplayServer.get_name() == "headless":
		return
	if not _streams.has(sfx_name):
		return
	var chosen: AudioStreamPlayer = null
	for p: AudioStreamPlayer in _players:
		if not p.playing:
			chosen = p
			break
	if chosen == null and not _players.is_empty():
		chosen = _players[0]
	if chosen == null:
		return
	chosen.bus = UI_BUS_NAME if UI_SOUNDS.has(sfx_name) else SFX_BUS_NAME
	chosen.stream = _pick_take(sfx_name)
	chosen.volume_db = volume_db
	chosen.pitch_scale = clampf(pitch_mult * _pitch_rng.randf_range(0.96, 1.045), 0.5, 2.0)
	chosen.play()
	if DUCK_TRIGGERS.has(sfx_name):
		duck_ambience(-10.5, 0.08, 0.44)


func play_combo(sfx_name: String, combo_step: int, volume_db: float = -7.0) -> void:
	var idx: int = clampi(combo_step, 0, COMBO_SEMITONES.size() - 1)
	play(sfx_name, volume_db, COMBO_SEMITONES[idx])


func _store_stream(name_key: String, wav: AudioStreamWAV) -> void:
	_streams[name_key] = wav
	_stream_pools[name_key] = [wav]


func _store_pool(name_key: String, takes: Array[AudioStreamWAV]) -> void:
	if takes.is_empty():
		return
	_streams[name_key] = takes[0]
	_stream_pools[name_key] = takes


func _generate_all_streams() -> void:
	# UI & tactile card cues (3 varied takes for frequent cues)
	var hovers: Array[AudioStreamWAV] = []
	var draws: Array[AudioStreamWAV] = []
	var discards: Array[AudioStreamWAV] = []
	for ti: int in range(3):
		_noise_state = 1001 + ti * 7919
		hovers.append(_make_tone_sweep(0.042, 510.0 + float(ti) * 28.0, 690.0 + float(ti) * 32.0, 0.16, 0.08))
		draws.append(_make_paper_whoosh(0.095, 0.28, 1.0))
		discards.append(_make_paper_whoosh(0.105, 0.24, -1.0))
	_store_pool("card_hover", hovers)
	_store_pool("card_draw", draws)
	_store_pool("card_discard", discards)

	_store_stream("card_play", _make_card_snap(0.13, 0.40))
	_store_stream("ui_hover", _make_tone_sweep(0.032, 660.0, 760.0, 0.12, 0.02))
	_store_stream("ui_click", _make_metallic_clank(0.065, 0.30, 0.0))
	_store_stream("node_enter", _make_chord_sweep(0.18, 260.0, 390.0, 390.0, 520.0, 0.28))
	_store_stream("coin_gain", _make_arpeggio([880.0, 1174.66], 0.06, 0.30))
	_store_stream("forge_upgrade", _make_metallic_clank(0.28, 0.56, 0.25))
	_store_stream("boss_roar", _make_boss_intro_horn(0.82, 0.62))

	# Elemental shift lock-ins
	_store_stream("shift", _make_chord_sweep(0.20, 320.0, 640.0, 480.0, 960.0, 0.38))
	_store_stream("shift_kinetic", _make_kinetic_hit(0.18, 0.42))
	_store_stream("shift_thermal", _make_thermal_hit(0.22, 0.44))
	_store_stream("shift_gravity", _make_gravity_hit(0.26, 0.48))
	_store_stream("shift_pressure", _make_pressure_thump(0.22, 0.46))
	_store_stream("shift_radiation", _make_radiation_ping(0.24, 0.46))
	_store_stream("shift_biochemical", _make_bio_shift(0.26, 0.48))

	# Multi-take combat impacts (zero robotic repetition!)
	var hits: Array[AudioStreamWAV] = []
	var kin_hits: Array[AudioStreamWAV] = []
	var thm_hits: Array[AudioStreamWAV] = []
	var grv_hits: Array[AudioStreamWAV] = []
	for ti: int in range(3):
		_noise_state = 4201 + ti * 6553
		var pitch_off: float = (float(ti) - 1.0) * 14.0
		hits.append(_make_heavy_punch(0.13, 0.50, 230.0 + pitch_off, 58.0))
		kin_hits.append(_make_kinetic_hit(0.18, 0.56))
		thm_hits.append(_make_thermal_hit(0.24, 0.58))
		grv_hits.append(_make_gravity_hit(0.28, 0.62))
	_store_pool("hit", hits)
	_store_pool("hit_kinetic", kin_hits)
	_store_pool("hit_thermal", thm_hits)
	_store_pool("hit_gravity", grv_hits)
	var prs_hits: Array[AudioStreamWAV] = []
	for ti: int in range(3):
		_noise_state = 9103 + ti * 5279
		prs_hits.append(_make_pressure_thump(0.22, 0.58))
	_store_pool("hit_pressure", prs_hits)
	_store_stream("pressure_hiss", _make_pressure_hiss(0.42, 0.44))
	_store_stream("pressure_thump", _make_pressure_thump(0.26, 0.58))
	_store_stream("sonic_shock", _make_sonic_shock(0.34, 0.54))
	var rad_hits: Array[AudioStreamWAV] = []
	for ti: int in range(3):
		_noise_state = 13107 + ti * 6131
		rad_hits.append(_make_radiation_hit(0.24, 0.56))
	_store_pool("hit_radiation", rad_hits)
	_store_stream("geiger_tick", _make_geiger_tick(0.28, 0.42))
	_store_stream("fission_burst", _make_fission_burst(0.38, 0.58))
	_store_stream("debris_impact", _make_debris_impact(0.30, 0.60))
	_store_stream("rail_catapult", _make_rail_catapult(0.36, 0.56))
	_store_stream("deflector_lock", _make_deflector_lock(0.24, 0.44))
	_store_stream("thermal_hiss", _make_thermal_hiss(0.34, 0.48))
	_store_stream("coolant_valve", _make_coolant_valve(0.24, 0.44))
	_store_stream("fissure_flare", _make_fissure_flare(0.40, 0.52))
	_store_stream("magnet_pulse", _make_magnet_pulse(0.38, 0.50))
	_store_stream("coil_switch", _make_coil_switch(0.22, 0.42))
	_store_stream("fuse_pop", _make_fuse_pop(0.32, 0.50))
	_store_stream("heavy_thud", _make_heavy_thud(0.42, 0.56))
	_store_stream("chain_clank", _make_chain_clank(0.30, 0.44))
	_store_stream("core_unlock", _make_core_unlock(0.62, 0.48))
	_store_stream("wind_gust", _make_wind_gust(0.44, 0.48))
	_store_stream("blade_pitch", _make_blade_pitch(0.24, 0.44))
	_store_stream("aurora_shimmer", _make_aurora_shimmer(0.56, 0.46))
	var bio_hits: Array[AudioStreamWAV] = []
	for bi: int in range(3):
		_noise_state = 27109 + bi * 7331
		bio_hits.append(_make_bio_hit(0.26, 0.56))
	_store_pool("hit_biochemical", bio_hits)
	_store_stream("bio_bubble", _make_bio_bubble(0.42, 0.48))
	_store_stream("vat_mix", _make_vat_mix(0.24, 0.44))
	_store_stream("ocean_surge", _make_ocean_surge(0.56, 0.50))
	_store_stream("furnace_ignite", _make_furnace_ignite(0.54, 0.48))
	_store_stream("valve_turn", _make_valve_turn(0.24, 0.44))
	_store_stream("steam_hiss", _make_steam_hiss(0.44, 0.48))
	_store_stream("lens_ring_shift", _make_lens_ring_shift(0.28, 0.45))
	_store_stream("tidal_hum", _make_tidal_hum(0.56, 0.46))
	_store_stream("gate_warp", _make_gate_warp(0.48, 0.50))
	_store_stream("well_pulse", _make_well_pulse(0.58, 0.48))
	_store_stream("channel_tune", _make_channel_tune(0.26, 0.45))
	_store_stream("anchor_lock", _make_anchor_lock(0.46, 0.52))
	_store_stream("dome_crack", _make_dome_crack(0.64, 0.52))
	_store_stream("node_flip", _make_node_flip(0.26, 0.46))
	_store_stream("pulse_interrupt", _make_pulse_interrupt(0.48, 0.54))
	_store_stream("beacon_chime", _make_beacon_chime(0.44, 0.46))
	_store_stream("gate_open", _make_gate_open(0.76, 0.50))
	_store_stream("flock_rise", _make_flock_rise(0.68, 0.46))

	_store_stream("heavy_hit", _make_heavy_punch(0.24, 0.72, 170.0, 36.0))
	_store_stream("hit_weak_crit", _make_weak_crit(0.36, 0.74))
	_store_stream("collision", _make_metallic_clank(0.22, 0.66, 0.35))
	_store_stream("explosion", _make_noise_boom(0.46, 0.74))

	# Shield / Hurt / Dodge / Enemy Windup
	_store_stream("shield", _make_chord_sweep(0.22, 420.0, 560.0, 630.0, 840.0, 0.34))
	_store_stream("shield_block", _make_shield_block(0.18, 0.50))
	_store_stream("shield_break", _make_shield_break(0.34, 0.68))
	_store_stream("player_hurt", _make_player_hurt(0.26, 0.66))
	_store_stream("dodge_blink", _make_dodge_blink(0.18, 0.42))
	_store_stream("enemy_windup", _make_enemy_windup(0.22, 0.42))

	# Opening cinematography & major milestones
	_store_stream("battle_intro_normal", _make_anvil_intro(0.55, 0.62))
	_store_stream("battle_intro_boss", _make_boss_intro_horn(0.95, 0.72))
	_store_stream("overdrive", _make_overdrive_siren(0.52, 0.64))
	_store_stream("turn_start", _make_chord_sweep(0.22, 392.0, 523.25, 587.33, 783.99, 0.32))
	_store_stream("victory", _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.11, 0.42))
	_store_stream("defeat", _make_arpeggio([329.63, 277.18, 220.0, 164.81], 0.15, 0.42))

	# 3 weather-adaptive seamless 3.2s stereo ambient beds
	_amb_beds["foundry"] = _make_industrial_drone(3.2, 0.24)
	_amb_beds["gale"] = _make_gale_wind_bed(3.2, 0.24)
	_amb_beds["void"] = _make_void_aurora_bed(3.2, 0.24)


func _next_noise() -> float:
	_noise_state = (_noise_state * 1664525 + 1013904223) & 0x7FFFFFFF
	return (float(_noise_state) / 1073741824.0) - 1.0


func _pack_wav_stereo(left: PackedFloat32Array, right: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var n: int = mini(left.size(), right.size())
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 4)
	for i: int in range(n):
		var sl: float = clampf(left[i], -0.94, 0.94)
		var sr: float = clampf(right[i], -0.94, 0.94)
		data.encode_s16(i * 4, int(roundf(sl * 32767.0)))
		data.encode_s16(i * 4 + 2, int(roundf(sr * 32767.0)))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = true
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = n
	return wav


func _pack_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	return _pack_wav_stereo(samples, samples, loop)


func _make_industrial_drone(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.985 + _next_noise() * 0.015
		lp_r = lp_r * 0.985 + _next_noise() * 0.015
		var breathe: float = 0.78 + 0.22 * sin(t * TAU)
		var drone: float = sin(TAU * 55.0 * sec) * 0.34 + sin(TAU * 82.5 * sec) * 0.20 + sin(TAU * 110.0 * sec) * 0.08
		bl[i] = (drone + lp_l * 1.9) * breathe * amp
		br[i] = (drone + lp_r * 1.9) * breathe * amp
	return _pack_wav_stereo(bl, br, true)


func _make_gale_wind_bed(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var alpha_l: float = 0.04 + 0.14 * (0.5 + 0.5 * sin(t * TAU * 2.0))
		var alpha_r: float = 0.04 + 0.14 * (0.5 + 0.5 * sin(t * TAU * 2.0 + 1.1))
		lp_l = lp_l * (1.0 - alpha_l) + _next_noise() * alpha_l
		lp_r = lp_r * (1.0 - alpha_r) + _next_noise() * alpha_r
		var whistle: float = sin(TAU * (260.0 + sin(t * TAU) * 48.0) * (float(i) / float(MIX_RATE))) * 0.06
		bl[i] = (lp_l * 1.8 + whistle) * amp
		br[i] = (lp_r * 1.8 - whistle * 0.7) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_void_aurora_bed(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var swell: float = 0.70 + 0.30 * sin(t * TAU)
		var pad_l: float = sin(TAU * 65.41 * sec) * 0.30 + sin(TAU * 98.0 * sec) * 0.20 + sin(TAU * 196.0 * sec) * 0.10
		var pad_r: float = sin(TAU * 65.60 * sec) * 0.30 + sin(TAU * 97.8 * sec) * 0.20 + sin(TAU * 261.63 * sec) * 0.09
		bl[i] = pad_l * swell * amp
		br[i] = pad_r * swell * amp
	return _pack_wav_stereo(bl, br, true)


func _make_paper_whoosh(dur: float, amp: float, dir_sign: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var alpha: float = 0.16 + 0.40 * (t if dir_sign > 0.0 else (1.0 - t))
		lp = lp * (1.0 - alpha) + _next_noise() * alpha
		var env: float = sin(t * PI) * exp(-1.6 * t)
		var pan: float = 0.35 + 0.65 * t if dir_sign > 0.0 else (1.0 - 0.65 * t)
		bl[i] = lp * env * amp * (1.2 - pan * 0.5)
		br[i] = lp * env * amp * (0.5 + pan * 0.7)
	return _pack_wav_stereo(bl, br)


func _make_card_snap(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var buf: PackedFloat32Array = PackedFloat32Array(); buf.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(540.0, 145.0, t) / float(MIX_RATE)
		var body: float = sin(ph) * exp(-11.0 * t) * 0.65
		var snap: float = _next_noise() * exp(-28.0 * t) * 0.55
		buf[i] = (body + snap) * amp
	return _pack_wav(buf)


func _make_tone_sweep(dur: float, f0: float, f1: float, amp: float, noise_mix: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var buf: PackedFloat32Array = PackedFloat32Array(); buf.resize(n)
	var phase: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		phase += TAU * lerpf(f0, f1, t) / float(MIX_RATE)
		var env: float = exp(-5.0 * t) * minf(1.0, float(i) / 72.0)
		buf[i] = (sin(phase) * (1.0 - noise_mix) + _next_noise() * noise_mix) * env * amp
	return _pack_wav(buf)


func _make_heavy_punch(dur: float, amp: float, f0: float, f1: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(f0, f1, pow(t, 0.45)) / float(MIX_RATE)
		var sub: float = sin(ph) * exp(-4.8 * t) * 0.72
		var crack: float = _next_noise() * exp(-36.0 * t) * 0.65
		lp = lp * 0.72 + _next_noise() * 0.28
		var grit: float = lp * exp(-9.5 * t) * 0.40
		var s: float = (sub + crack + grit) * amp * minf(1.0, float(i) / 30.0)
		bl[i] = s * 1.02
		br[i] = s * 0.98
	return _pack_wav_stereo(bl, br)


func _make_kinetic_hit(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph_hi: float = 0.0
	var ph_lo: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph_hi += TAU * lerpf(1850.0, 420.0, pow(t, 0.5)) / float(MIX_RATE)
		ph_lo += TAU * lerpf(210.0, 52.0, t) / float(MIX_RATE)
		var rail: float = (sin(ph_hi) * 0.35 + sin(ph_hi * 1.48) * 0.16) * exp(-10.0 * t)
		var body: float = sin(ph_lo) * exp(-6.2 * t) * 0.62
		var snap: float = _next_noise() * exp(-32.0 * t) * 0.58
		bl[i] = (rail * 1.15 + body + snap) * amp
		br[i] = (rail * 0.85 + body + snap * 0.92) * amp
	return _pack_wav_stereo(bl, br)


func _make_thermal_hit(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(135.0, 38.0, t) / float(MIX_RATE)
		var alpha: float = lerpf(0.45, 0.08, t)
		lp = lp * (1.0 - alpha) + _next_noise() * alpha
		var roar: float = lp * exp(-3.4 * t) * 1.15
		var crackle: float = _next_noise() * exp(-22.0 * t) * 0.50
		var sub: float = sin(ph) * exp(-5.0 * t) * 0.52
		bl[i] = (roar + crackle + sub) * amp
		br[i] = (roar * 0.92 + crackle * 1.12 + sub) * amp
	return _pack_wav_stereo(bl, br)


func _make_gravity_hit(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph1: float = 0.0
	var ph2: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(175.0, 30.0, pow(t, 0.42))
		ph1 += TAU * f / float(MIX_RATE)
		ph2 += TAU * (f * 1.50) / float(MIX_RATE)
		var env: float = (minf(1.0, t * 14.0) * exp(-3.6 * t))
		var suck: float = _next_noise() * (1.0 - t) * t * 1.2
		bl[i] = (sin(ph1) * 0.68 + sin(ph2) * 0.25 + suck * 0.35) * env * amp
		br[i] = (sin(ph1 + 0.12) * 0.68 + sin(ph2 - 0.1) * 0.25 - suck * 0.30) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_weak_crit(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph_sub: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		ph_sub += TAU * lerpf(190.0, 34.0, pow(t, 0.4)) / float(MIX_RATE)
		var sub: float = sin(ph_sub) * exp(-4.0 * t) * 0.68
		var crack: float = _next_noise() * exp(-30.0 * t) * 0.58
		var bell_env: float = exp(-4.4 * t) * minf(1.0, float(i) / 40.0)
		var bell_l: float = (sin(TAU * 880.0 * sec) * 0.32 + sin(TAU * 1318.5 * sec) * 0.22 + sin(TAU * 1760.0 * sec) * 0.14) * bell_env
		var bell_r: float = (sin(TAU * 883.0 * sec) * 0.32 + sin(TAU * 1321.0 * sec) * 0.22 + sin(TAU * 1756.0 * sec) * 0.14) * bell_env
		bl[i] = (sub + crack + bell_l) * amp
		br[i] = (sub + crack + bell_r) * amp
	return _pack_wav_stereo(bl, br)


func _make_shield_block(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = exp(-8.5 * t) * minf(1.0, float(i) / 36.0)
		var clink: float = sin(TAU * 620.0 * sec) * 0.36 + sin(TAU * 930.0 * sec) * 0.28 + sin(TAU * 1540.0 * sec) * 0.18
		var thud: float = sin(TAU * 165.0 * sec) * exp(-14.0 * t) * 0.35
		bl[i] = (clink + thud) * env * amp
		br[i] = (clink * 0.94 + thud) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_shield_break(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		ph += TAU * lerpf(320.0, 48.0, t) / float(MIX_RATE)
		var shards: float = 0.0
		for si: int in range(4):
			var st: float = t - float(si) * 0.11
			if st >= 0.0:
				var f: float = 1280.0 + float(si) * 370.0
				shards += (sin(TAU * f * sec) * 0.28 + _next_noise() * 0.32) * exp(-18.0 * st)
		var drop: float = sin(ph) * exp(-4.8 * t) * 0.48
		bl[i] = (shards + drop) * amp
		br[i] = (shards * 0.88 + drop + _next_noise() * exp(-16.0 * t) * 0.20) * amp
	return _pack_wav_stereo(bl, br)


func _make_player_hurt(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(125.0, 32.0, pow(t, 0.5)) / float(MIX_RATE)
		lp = lp * 0.84 + _next_noise() * 0.16
		var thud: float = sin(ph) * exp(-5.0 * t) * 0.80
		var hb: float = sin(TAU * 52.0 * (float(i) / float(MIX_RATE))) * exp(-14.0 * maxf(0.0, t - 0.32)) * (0.45 if t >= 0.32 else 0.0)
		var grit: float = lp * exp(-10.0 * t) * 0.55
		bl[i] = (thud + hb + grit) * amp
		br[i] = (thud + hb + grit * 0.92) * amp
	return _pack_wav_stereo(bl, br)


func _make_dodge_blink(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(580.0, 1420.0, t) / float(MIX_RATE)
		lp = lp * 0.65 + _next_noise() * 0.35
		var env: float = sin(t * PI) * exp(-3.0 * t)
		bl[i] = (sin(ph) * 0.25 + lp * 0.72) * env * amp * (1.2 - t * 0.5)
		br[i] = (sin(ph) * 0.25 + lp * 0.72) * env * amp * (0.5 + t * 0.7)
	return _pack_wav_stereo(bl, br)


func _make_enemy_windup(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var buf: PackedFloat32Array = PackedFloat32Array(); buf.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(160.0, 560.0, t * t) / float(MIX_RATE)
		var env: float = t * minf(1.0, (1.0 - t) * 10.0)
		buf[i] = (sin(ph) * 0.5 + sin(ph * 2.0) * 0.22 + _next_noise() * 0.14) * env * amp
	return _pack_wav(buf)


func _make_anvil_intro(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph_sub: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		ph_sub += TAU * lerpf(140.0, 42.0, t) / float(MIX_RATE)
		var sub: float = sin(ph_sub) * exp(-4.2 * t) * 0.62
		var clang: float = (sin(TAU * 310.0 * sec) * 0.34 + sin(TAU * 695.0 * sec) * 0.26 + sin(TAU * 1045.0 * sec) * 0.15) * exp(-5.0 * t)
		var clang_r: float = (sin(TAU * 312.0 * sec) * 0.34 + sin(TAU * 691.0 * sec) * 0.26 + sin(TAU * 1052.0 * sec) * 0.15) * exp(-5.0 * t)
		var slam: float = _next_noise() * exp(-24.0 * t) * 0.52
		bl[i] = (sub + clang + slam) * amp
		br[i] = (sub + clang_r + slam) * amp
	return _pack_wav_stereo(bl, br)


func _make_boss_intro_horn(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph_stomp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		ph_stomp += TAU * lerpf(115.0, 28.0, pow(t, 0.5)) / float(MIX_RATE)
		var stomp: float = sin(ph_stomp) * exp(-3.5 * t) * 0.55 + _next_noise() * exp(-18.0 * t) * 0.36
		var horn_env: float = minf(1.0, t * 7.0) * (1.0 - smoothstep(0.55, 1.0, t))
		var h_l: float = (sin(TAU * 55.0 * sec) * 0.42 + sin(TAU * 82.5 * sec) * 0.30 + sin(TAU * 110.2 * sec) * 0.22 + sin(TAU * 165.0 * sec) * 0.12)
		var h_r: float = (sin(TAU * 55.2 * sec) * 0.42 + sin(TAU * 82.1 * sec) * 0.30 + sin(TAU * 109.8 * sec) * 0.22 + sin(TAU * 164.4 * sec) * 0.12)
		var grit: float = tanh(h_l * 1.6) * 0.55
		var grit_r: float = tanh(h_r * 1.6) * 0.55
		bl[i] = (stomp + grit * horn_env) * amp
		br[i] = (stomp + grit_r * horn_env) * amp
	return _pack_wav_stereo(bl, br)


func _make_chord_sweep(dur: float, a0: float, a1: float, b0: float, b1: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var pa: float = 0.0
	var pb: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		pa += TAU * lerpf(a0, a1, t) / float(MIX_RATE)
		pb += TAU * lerpf(b0, b1, t) / float(MIX_RATE)
		var env: float = exp(-3.5 * t) * minf(1.0, float(i) / 80.0)
		bl[i] = (sin(pa) * 0.56 + sin(pb) * 0.42) * env * amp
		br[i] = (sin(pa + 0.08) * 0.50 + sin(pb - 0.08) * 0.48) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_metallic_clank(dur: float, amp: float, ring_boost: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = exp(-7.5 * t)
		var body: float = sin(TAU * 185.0 * sec) * 0.44 + sin(TAU * 437.0 * sec) * 0.30
		var ring: float = (sin(TAU * 1040.0 * sec) * 0.22 + sin(TAU * 1490.0 * sec) * 0.14) * ring_boost * exp(-5.0 * t)
		var hit_n: float = _next_noise() * exp(-18.0 * t) * 0.62
		bl[i] = (body * env + ring + hit_n * env) * amp
		br[i] = (body * env + ring * 0.9 + hit_n * env) * amp
	return _pack_wav_stereo(bl, br)


func _make_noise_boom(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(118.0, 26.0, pow(t, 0.45)) / float(MIX_RATE)
		lp_l = lp_l * 0.80 + _next_noise() * 0.20
		lp_r = lp_r * 0.80 + _next_noise() * 0.20
		var sub: float = sin(ph) * 0.60
		var env: float = exp(-3.4 * t) * minf(1.0, float(i) / 48.0)
		bl[i] = (lp_l * 0.92 + sub) * env * amp
		br[i] = (lp_r * 0.92 + sub) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_overdrive_siren(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var phase: float = 0.0
	var phase2: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var f: float = 180.0 + sin(t * TAU * 3.0) * 65.0 + t * 520.0
		phase += TAU * f / float(MIX_RATE)
		phase2 += TAU * (f * 0.5) / float(MIX_RATE)
		var env: float = (1.0 - t * 0.62) * minf(1.0, float(i) / 96.0)
		bl[i] = (sin(phase) * 0.52 + sin(phase2) * 0.36 + _next_noise() * 0.20) * env * amp
		br[i] = (sin(phase + 0.1) * 0.52 + sin(phase2 - 0.1) * 0.36 + _next_noise() * 0.20) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_arpeggio(notes: Array[float], note_dur: float, amp: float) -> AudioStreamWAV:
	var per: int = maxi(1, int(roundf(note_dur * float(MIX_RATE))))
	var total: int = per * notes.size()
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(total)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(total)
	for ni: int in range(notes.size()):
		var freq: float = notes[ni]
		for j: int in range(per):
			var idx: int = ni * per + j
			var t: float = float(j) / float(per)
			var sec: float = float(j) / float(MIX_RATE)
			var env: float = exp(-3.2 * t) * minf(1.0, float(j) / 60.0)
			bl[idx] = (sin(TAU * freq * sec) * 0.72 + sin(TAU * freq * 2.0 * sec) * 0.26) * env * amp
			br[idx] = (sin(TAU * (freq * 1.003) * sec) * 0.72 + sin(TAU * freq * 2.0 * sec) * 0.26) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_pressure_hiss(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * exp(-2.8 * t)
		var alpha: float = lerpf(0.38, 0.14, t)
		lp_l = lp_l * (1.0 - alpha) + _next_noise() * alpha
		lp_r = lp_r * (1.0 - alpha) + _next_noise() * alpha
		var whistle: float = sin(TAU * lerpf(620.0, 290.0, t) * sec) * 0.14
		bl[i] = (lp_l * 1.1 + whistle) * env * amp
		br[i] = (lp_r * 1.1 - whistle * 0.5) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_pressure_thump(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(155.0, 34.0, pow(t, 0.45)) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 36.0) * exp(-4.8 * t)
		var s: float = (sin(ph) * 0.78 + _next_noise() * exp(-26.0 * t) * 0.35) * env * amp
		bl[i] = s
		br[i] = s * 0.96
	return _pack_wav_stereo(bl, br)


func _make_sonic_shock(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(420.0, 72.0, pow(t, 0.6)) + sin(t * TAU * 18.0) * 18.0
		ph += TAU * f / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 40.0) * exp(-3.6 * t)
		var s: float = (sin(ph) * 0.65 + sin(ph * 1.5) * 0.25 + _next_noise() * 0.16 * exp(-8.0 * t)) * env * amp
		bl[i] = s
		br[i] = s * 0.94
	return _pack_wav_stereo(bl, br)


func _make_radiation_ping(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(540.0, 960.0, t) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 28.0) * exp(-4.2 * t)
		var tick: float = _next_noise() * (1.0 if (i % 640) < 18 else 0.0) * 0.35
		var s: float = (sin(ph) * 0.62 + sin(ph * 1.5) * 0.22 + tick) * env * amp
		bl[i] = s
		br[i] = s * 0.96
	return _pack_wav_stereo(bl, br)


func _make_radiation_hit(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(780.0, 140.0, pow(t, 0.55)) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 24.0) * exp(-4.6 * t)
		var s: float = (sin(ph) * 0.64 + _next_noise() * exp(-14.0 * t) * 0.42) * env * amp
		bl[i] = s
		br[i] = s * 0.94
	return _pack_wav_stereo(bl, br)


func _make_geiger_tick(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var clicks: Array[float] = [0.05, 0.21, 0.39, 0.62, 0.81]
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var s: float = 0.0
		for cp: float in clicks:
			var dt: float = t - cp
			if dt >= 0.0 and dt < 0.024:
				var e: float = exp(-dt * 240.0)
				s += (sin(dt * TAU * 2700.0) * 0.65 + _next_noise() * 0.55) * e
		bl[i] = clampf(s * amp, -0.95, 0.95)
		br[i] = clampf(s * 0.93 * amp, -0.95, 0.95)
	return _pack_wav_stereo(bl, br)


func _make_fission_burst(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(920.0, 88.0, pow(t, 0.5)) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 30.0) * exp(-3.5 * t)
		var s: float = (sin(ph) * 0.62 + sin(ph * 2.04) * 0.26 + _next_noise() * exp(-10.0 * t) * 0.42) * env * amp
		bl[i] = s
		br[i] = s * 0.95
	return _pack_wav_stereo(bl, br)


func _make_debris_impact(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		ph += TAU * lerpf(240.0, 46.0, pow(t, 0.45)) / float(MIX_RATE)
		var thud: float = sin(ph) * exp(-5.2 * t) * 0.64
		var grit: float = _next_noise() * exp(-12.0 * t) * 0.52
		var clang: float = (sin(TAU * 680.0 * sec) * 0.22 + sin(TAU * 1190.0 * sec) * 0.14) * exp(-8.5 * t)
		bl[i] = (thud + grit + clang) * amp
		br[i] = (thud + grit * 0.92 + clang * 1.08) * amp
	return _pack_wav_stereo(bl, br)


func _make_rail_catapult(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(160.0, 1340.0, pow(t, 0.72))
		ph += TAU * f / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * exp(-2.8 * t)
		var s: float = (sin(ph) * 0.58 + sin(ph * 1.5) * 0.24 + _next_noise() * exp(-9.0 * t) * 0.30) * env * amp
		bl[i] = s * (1.15 - 0.35 * t)
		br[i] = s * (0.75 + 0.40 * t)
	return _pack_wav_stereo(bl, br)


func _make_deflector_lock(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 24.0) * exp(-6.8 * t)
		var chime: float = sin(TAU * 520.0 * sec) * 0.45 + sin(TAU * 780.0 * sec) * 0.32 + sin(TAU * 1560.0 * sec) * 0.14
		var click: float = _next_noise() * exp(-34.0 * t) * 0.40
		bl[i] = (chime + click) * env * amp
		br[i] = (chime * 0.94 + click) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_thermal_hiss(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var nz: float = _next_noise()
		lp = lp * 0.72 + nz * 0.28
		var env: float = minf(1.0, t * 18.0) * exp(-4.2 * t)
		var hiss: float = (nz - lp * 0.6) * 0.72 + sin(TAU * 180.0 * sec) * exp(-8.0 * t) * 0.24
		bl[i] = hiss * env * amp
		br[i] = hiss * 0.94 * env * amp
	return _pack_wav_stereo(bl, br)


func _make_coolant_valve(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 22.0) * exp(-7.2 * t)
		var clank: float = sin(TAU * 420.0 * sec) * 0.42 + sin(TAU * 840.0 * sec) * 0.26 + _next_noise() * exp(-28.0 * t) * 0.42
		bl[i] = clank * env * amp
		br[i] = clank * 0.95 * env * amp
	return _pack_wav_stereo(bl, br)


func _make_fissure_flare(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(92.0, 420.0, pow(t, 0.55)) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * exp(-3.4 * t)
		var flare: float = (sin(ph) * 0.54 + sin(ph * 2.0) * 0.22 + _next_noise() * exp(-7.5 * t) * 0.36) * env * amp
		bl[i] = flare * (1.06 - 0.14 * t)
		br[i] = flare * (0.94 + 0.14 * t)
	return _pack_wav_stereo(bl, br)


func _make_magnet_pulse(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(110.0, 580.0, pow(t, 0.45)) / float(MIX_RATE)
		var env: float = minf(1.0, t * 20.0) * exp(-3.6 * t)
		var arc: float = (sin(ph) * 0.52 + sin(ph * 2.5) * 0.24 + _next_noise() * exp(-10.0 * t) * 0.34) * env * amp
		bl[i] = arc * (1.05 - 0.12 * t)
		br[i] = arc * (0.95 + 0.12 * t)
	return _pack_wav_stereo(bl, br)


func _make_coil_switch(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 18.0) * exp(-8.0 * t)
		var tone: float = sin(TAU * 520.0 * sec) * 0.40 + sin(TAU * 1040.0 * sec) * 0.24 + _next_noise() * exp(-30.0 * t) * 0.34
		bl[i] = tone * env * amp
		br[i] = tone * 0.96 * env * amp
	return _pack_wav_stereo(bl, br)


func _make_fuse_pop(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var pop: float = (_next_noise() * exp(-16.0 * t) * 0.65 + sin(TAU * 150.0 * sec) * exp(-6.5 * t) * 0.42) * amp
		bl[i] = pop
		br[i] = pop * 0.94
	return _pack_wav_stereo(bl, br)


func _make_heavy_thud(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(92.0, 38.0, pow(t, 0.6)) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 40.0) * exp(-5.2 * t)
		var body: float = (sin(ph) * 0.78 + _next_noise() * exp(-24.0 * t) * 0.36) * env * amp
		bl[i] = body
		br[i] = body * 0.96
	return _pack_wav_stereo(bl, br)


func _make_chain_clank(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var hit2: float = 0.0
		if t > 0.34:
			var t2: float = (t - 0.34) / 0.66
			hit2 = (sin(TAU * 1310.0 * sec) * 0.30 + sin(TAU * 2140.0 * sec) * 0.16) * exp(-14.0 * t2) * 0.8
		var hit1: float = (sin(TAU * 1180.0 * sec) * 0.34 + sin(TAU * 1960.0 * sec) * 0.18 + _next_noise() * exp(-60.0 * t) * 0.30) * exp(-16.0 * t)
		var v: float = (hit1 + hit2) * amp
		bl[i] = v * 1.04
		br[i] = v * 0.94
	return _pack_wav_stereo(bl, br)


func _make_core_unlock(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * exp(-2.6 * t)
		var f1: float = lerpf(440.0, 660.0, minf(1.0, t * 2.2))
		var tone: float = sin(TAU * f1 * sec) * 0.36 + sin(TAU * f1 * 1.5 * sec) * 0.18 + sin(TAU * 32.0 * sec) * 0.10
		bl[i] = tone * env * amp
		br[i] = tone * env * amp * (0.92 + 0.08 * sin(t * TAU * 3.0))
	return _pack_wav_stereo(bl, br)


func _make_wind_gust(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp = lp * 0.86 + _next_noise() * 0.14
		var env: float = sin(PI * clampf(t, 0.0, 1.0)) * exp(-1.6 * t)
		var whistle: float = sin(TAU * lerpf(260.0, 520.0, t) * sec) * 0.18
		var v: float = (lp * 1.9 + whistle) * env * amp
		bl[i] = v * (1.1 - 0.3 * t)
		br[i] = v * (0.8 + 0.3 * t)
	return _pack_wav_stereo(bl, br)


func _make_blade_pitch(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 24.0) * exp(-12.0 * t)
		var clack: float = sin(TAU * 620.0 * sec) * 0.35 + sin(TAU * 1240.0 * sec) * 0.18 + _next_noise() * exp(-48.0 * t) * 0.28
		var v: float = clack * env * amp
		bl[i] = v * 1.02
		br[i] = v * 0.96
	return _pack_wav_stereo(bl, br)


func _make_aurora_shimmer(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 12.0) * exp(-3.2 * t)
		var f1: float = lerpf(587.33, 880.0, minf(1.0, t * 1.8))
		var tone: float = sin(TAU * f1 * sec) * 0.34 + sin(TAU * f1 * 1.5 * sec) * 0.18 + sin(TAU * f1 * 2.0 * sec) * 0.10
		bl[i] = tone * env * amp
		br[i] = tone * env * amp * (0.90 + 0.10 * sin(t * TAU * 4.0))
	return _pack_wav_stereo(bl, br)


func _make_bio_shift(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = sin(PI * clampf(t, 0.0, 1.0)) * exp(-2.2 * t)
		var f: float = lerpf(110.0, 290.0, t) + sin(t * TAU * 5.0) * 28.0
		var v: float = (sin(TAU * f * sec) * 0.42 + sin(TAU * f * 1.5 * sec) * 0.16) * env * amp
		bl[i] = v * 1.04
		br[i] = v * 0.94
	return _pack_wav_stereo(bl, br)


func _make_bio_hit(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp = lp * 0.80 + _next_noise() * 0.20
		var env: float = minf(1.0, t * 26.0) * exp(-7.5 * t)
		var squish: float = sin(TAU * lerpf(340.0, 120.0, t) * sec) * 0.44 + lp * 1.15
		var v: float = squish * env * amp
		bl[i] = v * 1.02
		br[i] = v * 0.96
	return _pack_wav_stereo(bl, br)


func _make_bio_bubble(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var p1: float = fmod(t * 3.0, 1.0)
		var f: float = lerpf(180.0, 520.0, p1 * p1)
		var env: float = sin(PI * p1) * exp(-1.8 * t)
		var v: float = (sin(TAU * f * sec) * 0.42 + sin(TAU * f * 1.5 * sec) * 0.14) * env * amp
		bl[i] = v * (0.92 + 0.08 * sin(t * TAU * 3.0))
		br[i] = v * (0.92 - 0.08 * sin(t * TAU * 3.0))
	return _pack_wav_stereo(bl, br)


func _make_vat_mix(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 20.0) * exp(-9.0 * t)
		var v: float = (sin(TAU * 360.0 * sec) * 0.32 + sin(TAU * 540.0 * sec) * 0.18 + _next_noise() * exp(-36.0 * t) * 0.22) * env * amp
		bl[i] = v * 1.04
		br[i] = v * 0.94
	return _pack_wav_stereo(bl, br)


func _make_ocean_surge(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp = lp * 0.92 + _next_noise() * 0.08
		var env: float = sin(PI * clampf(t, 0.0, 1.0)) * exp(-1.2 * t)
		var deep_t: float = sin(TAU * lerpf(68.0, 112.0, t) * sec) * 0.34 + sin(TAU * 224.0 * sec) * 0.14
		var v: float = (deep_t + lp * 2.1) * env * amp
		bl[i] = v * (1.06 - 0.2 * t)
		br[i] = v * (0.86 + 0.2 * t)
	return _pack_wav_stereo(bl, br)


func _make_furnace_ignite(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp = lp * 0.88 + _next_noise() * 0.12
		var env: float = minf(1.0, t * 14.0) * exp(-2.2 * t)
		var bloom: float = sin(TAU * lerpf(62.0, 148.0, minf(1.0, t * 1.6)) * sec) * 0.38 + sin(TAU * 220.0 * sec) * 0.16
		var v: float = (bloom + lp * 1.8) * env * amp
		bl[i] = v * 1.04
		br[i] = v * 0.94
	return _pack_wav_stereo(bl, br)


func _make_valve_turn(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 24.0) * exp(-10.0 * t)
		var iron: float = sin(TAU * lerpf(240.0, 410.0, t) * sec) * 0.34 + sin(TAU * 620.0 * sec) * 0.16 + _next_noise() * exp(-32.0 * t) * 0.25
		var v: float = iron * env * amp
		bl[i] = v * 1.05
		br[i] = v * 0.93
	return _pack_wav_stereo(bl, br)


func _make_steam_hiss(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var wn: float = _next_noise()
		lp = lp * 0.72 + wn * 0.28
		var hp: float = wn - lp
		var env: float = minf(1.0, t * 20.0) * exp(-4.2 * t)
		var v: float = (hp * 0.72 + sin(TAU * lerpf(980.0, 420.0, t) * sec) * 0.14) * env * amp
		bl[i] = v * (0.94 + 0.06 * sin(t * TAU * 4.0))
		br[i] = v * (0.94 - 0.06 * sin(t * TAU * 4.0))
	return _pack_wav_stereo(bl, br)


func _make_lens_ring_shift(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 22.0) * exp(-7.2 * t)
		var bronze: float = sin(TAU * lerpf(310.0, 465.0, t) * sec) * 0.36 + sin(TAU * 698.0 * sec) * 0.18 + sin(TAU * 1046.0 * sec) * 0.08 * exp(-12.0 * t)
		var v: float = bronze * env * amp
		bl[i] = v * 1.04
		br[i] = v * 0.94
	return _pack_wav_stereo(bl, br)


func _make_tidal_hum(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = sin(PI * t) * (0.85 + 0.15 * sin(TAU * 3.0 * t))
		var low: float = sin(TAU * lerpf(58.0, 44.0, t) * sec) * 0.48 + sin(TAU * lerpf(116.0, 92.0, t) * sec) * 0.22 + sin(TAU * 232.0 * sec) * 0.08
		var v: float = low * env * amp
		bl[i] = v * (0.94 + 0.06 * cos(TAU * 2.0 * t))
		br[i] = v * (0.94 - 0.06 * cos(TAU * 2.0 * t))
	return _pack_wav_stereo(bl, br)


func _make_gate_warp(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 18.0) * exp(-3.4 * t)
		var sweep: float = sin(TAU * lerpf(180.0, 520.0, pow(t, 0.7)) * sec) * 0.34 + sin(TAU * lerpf(90.0, 52.0, t) * sec) * 0.30
		var shimmer: float = sin(TAU * 880.0 * sec) * 0.12 * sin(TAU * 9.0 * t)
		var v: float = (sweep + shimmer) * env * amp
		bl[i] = v * (0.95 + 0.05 * sin(TAU * 5.0 * t))
		br[i] = v * (0.95 - 0.05 * sin(TAU * 5.0 * t))
	return _pack_wav_stereo(bl, br)


func _make_well_pulse(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = sin(PI * t) * (0.82 + 0.18 * sin(TAU * 4.0 * t))
		var sub: float = sin(TAU * lerpf(54.0, 36.0, t) * sec) * 0.50 + sin(TAU * 108.0 * sec) * 0.20 + sin(TAU * 216.0 * sec) * 0.08
		var v: float = sub * env * amp
		bl[i] = v * (0.94 + 0.06 * sin(TAU * 3.0 * t))
		br[i] = v * (0.94 - 0.06 * sin(TAU * 3.0 * t))
	return _pack_wav_stereo(bl, br)


func _make_channel_tune(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 24.0) * exp(-7.8 * t)
		var dial: float = sin(TAU * lerpf(360.0, 540.0, t) * sec) * 0.36 + sin(TAU * 720.0 * sec) * 0.16 + sin(TAU * 1080.0 * sec) * 0.07 * exp(-14.0 * t)
		var v: float = dial * env * amp
		bl[i] = v * 1.03
		br[i] = v * 0.95
	return _pack_wav_stereo(bl, br)


func _make_anchor_lock(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 28.0) * exp(-4.2 * t)
		var thud: float = sin(TAU * lerpf(145.0, 48.0, pow(t, 0.55)) * sec) * 0.46
		var lock_ring: float = sin(TAU * 440.0 * sec) * 0.18 * exp(-8.0 * t) + sin(TAU * 660.0 * sec) * 0.12 * exp(-10.0 * t)
		var v: float = (thud + lock_ring) * env * amp
		bl[i] = v * 1.02
		br[i] = v * 0.98
	return _pack_wav_stereo(bl, br)


func _make_dome_crack(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 26.0) * exp(-3.4 * t)
		var boom: float = sin(TAU * lerpf(120.0, 32.0, pow(t, 0.5)) * sec) * 0.52
		var glass: float = sin(TAU * 1480.0 * sec) * 0.16 * exp(-12.0 * t) + sin(TAU * 880.0 * sec) * 0.12 * exp(-9.0 * t)
		var v: float = (boom + glass) * env * amp
		bl[i] = v * (0.96 + 0.04 * sin(TAU * 6.0 * t))
		br[i] = v * (0.96 - 0.04 * sin(TAU * 6.0 * t))
	return _pack_wav_stereo(bl, br)


func _make_node_flip(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 30.0) * exp(-8.0 * t)
		var snap: float = sin(TAU * lerpf(420.0, 680.0, t) * sec) * 0.36 + sin(TAU * 1020.0 * sec) * 0.14 * exp(-14.0 * t)
		var v: float = snap * env * amp
		bl[i] = v * 1.04
		br[i] = v * 0.94
	return _pack_wav_stereo(bl, br)


func _make_pulse_interrupt(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 24.0) * exp(-3.8 * t)
		var shatter: float = sin(TAU * lerpf(640.0, 140.0, pow(t, 0.45)) * sec) * 0.44 + sin(TAU * 960.0 * sec) * 0.20 * exp(-7.5 * t)
		var ring: float = sin(TAU * 220.0 * sec) * 0.24
		var v: float = (shatter + ring) * env * amp
		bl[i] = v * 1.02
		br[i] = v * 0.98
	return _pack_wav_stereo(bl, br)


func _make_beacon_chime(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 28.0) * exp(-4.8 * t)
		var chime: float = sin(TAU * 523.25 * sec) * 0.36 + sin(TAU * 659.25 * sec) * 0.24 + sin(TAU * 783.99 * sec) * 0.18
		var v: float = chime * env * amp
		bl[i] = v * (0.96 + 0.04 * sin(TAU * 5.0 * t))
		br[i] = v * (0.96 - 0.04 * sin(TAU * 5.0 * t))
	return _pack_wav_stereo(bl, br)


func _make_gate_open(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 12.0) * exp(-2.2 * t)
		var sweep: float = sin(TAU * lerpf(130.81, 261.63, pow(t, 0.6)) * sec) * 0.34
		var choir: float = sin(TAU * 329.63 * sec) * 0.22 + sin(TAU * 392.0 * sec) * 0.20 + sin(TAU * 523.25 * sec) * 0.16
		var v: float = (sweep + choir) * env * amp
		bl[i] = v * 1.03
		br[i] = v * 0.97
	return _pack_wav_stereo(bl, br)


func _make_flock_rise(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array(); bl.resize(n)
	var br: PackedFloat32Array = PackedFloat32Array(); br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp = lp * 0.94 + _next_noise() * 0.06
		var env: float = sin(t * PI) * exp(-1.2 * t)
		var shimmer: float = sin(TAU * lerpf(392.0, 784.0, t) * sec) * 0.22 + sin(TAU * 587.33 * sec) * 0.14
		var v: float = (lp * 1.35 + shimmer) * env * amp
		bl[i] = v * (0.85 + 0.15 * (1.0 - t))
		br[i] = v * (0.85 + 0.15 * t)
	return _pack_wav_stereo(bl, br)


func _exit_tree() -> void:
	if _amb_xfade_tw != null and _amb_xfade_tw.is_valid():
		_amb_xfade_tw.kill()
	if _duck_tw != null and _duck_tw.is_valid():
		_duck_tw.kill()
