class_name PrologueAudio
extends Node

const MIX_RATE: int = 44100
const POOL_SIZE: int = 8
const BUS_PROLOGUE_BGM: StringName = &"PrologueBgm"
const BUS_PROLOGUE_AMB: StringName = &"PrologueAmb"
const BUS_PROLOGUE_SFX: StringName = &"PrologueSfx"

const BGM_PATHS: Dictionary = {
	"main_bgm": "res://assets/audio/bgm/main_bgm.ogg",
	"planet_ambient": "res://assets/audio/bgm/planet_ambient.ogg",
	"venus_ambient": "res://assets/audio/bgm/venus_ambient.ogg",
	"proxima_ambient": "res://assets/audio/bgm/proxima_ambient.ogg",
	"tauceti_ambient": "res://assets/audio/bgm/tauceti_ambient.ogg",
	"teegarden_ambient": "res://assets/audio/bgm/teegarden_ambient.ogg",
	"intro_bgm": "res://assets/audio/bgm/intro_bgm.wav",
}

# BGM 分区（2026-12-24 用户确认）：
# - 探索 / 调查 / 对话 / 解谜 / 商店等“其余时间”只用安静循环 planet_ambient；
# - 动态漫、主界面/标题、星际地图、章节衔接/结局、战斗用激昂的 main_bgm。
# intro_bgm.wav 仍保留加载以兼容旧资源，但不再作为主要 BGM 播放。
const BGM_EXPLORE_DB: float = -4.0
const BGM_MAIN_DB: float = -4.0
const BGM_BATTLE_DB: float = -2.5 # +1.5 dB intensity lift during combat

var muted: bool = false
var master_volume: float = 0.85
var bgm_volume: float = 0.80
var sfx_volume: float = 0.85
var ambience_volume: float = 0.60
var current_area_id: String = ""
var current_bgm_track: String = ""
var active_bgm_mode: String = "title" # title | explore | battle | ending | star_map
var battle_ducked: bool = false
var _external_music_active: bool = false
var _star_map_active: bool = false
var _active_zone_bed: String = ""

var _bgm_streams: Dictionary[String, AudioStream] = {}
var _amb_beds: Dictionary[String, AudioStreamWAV] = {}
var _sfx_streams: Dictionary[String, AudioStreamWAV] = {}
var _footstep_takes: Array[AudioStreamWAV] = []
var _last_step_idx: int = -1
var _players: Array[AudioStreamPlayer] = []
var _bgm_a: AudioStreamPlayer = null
var _bgm_b: AudioStreamPlayer = null
var _bgm_active_is_a: bool = true
var _amb_a: AudioStreamPlayer = null
var _amb_b: AudioStreamPlayer = null
var _amb_active_is_a: bool = true
var _bgm_xfade_tw: Tween = null
var _xfade_tw: Tween = null
var _noise_state: int = 20261224
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 3981224
	_ensure_buses()
	_build_players()
	_load_original_bgm_tracks()
	_generate_all_streams()
	_apply_bus_volumes()


func _ensure_buses() -> void:
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx >= 0 and AudioServer.get_bus_effect_count(master_idx) == 0:
		var lim: AudioEffectLimiter = AudioEffectLimiter.new()
		lim.ceiling_db = -1.0
		AudioServer.add_bus_effect(master_idx, lim)
	for bname: StringName in [BUS_PROLOGUE_BGM, BUS_PROLOGUE_AMB, BUS_PROLOGUE_SFX]:
		if AudioServer.get_bus_index(bname) == -1:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, &"Master")


func _build_players() -> void:
	_players = []
	for _i: int in range(POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = BUS_PROLOGUE_SFX
		add_child(p)
		_players.append(p)

	_bgm_a = AudioStreamPlayer.new()
	_bgm_a.bus = BUS_PROLOGUE_BGM
	add_child(_bgm_a)

	_bgm_b = AudioStreamPlayer.new()
	_bgm_b.bus = BUS_PROLOGUE_BGM
	add_child(_bgm_b)

	_amb_a = AudioStreamPlayer.new()
	_amb_a.bus = BUS_PROLOGUE_AMB
	add_child(_amb_a)
	_amb_b = AudioStreamPlayer.new()
	_amb_b.bus = BUS_PROLOGUE_AMB
	add_child(_amb_b)


func _load_original_bgm_tracks() -> void:
	_bgm_streams.clear()
	for key_var: Variant in BGM_PATHS.keys():
		var key: String = str(key_var)
		var path: String = str(BGM_PATHS[key_var])
		var stream: AudioStream = null
		if ResourceLoader.exists(path):
			stream = ResourceLoader.load(path) as AudioStream
		if stream == null and FileAccess.file_exists(path):
			var abs_p: String = ProjectSettings.globalize_path(path)
			if path.ends_with(".ogg"):
				stream = AudioStreamOggVorbis.load_from_file(abs_p)
			elif path.ends_with(".wav"):
				stream = AudioStreamWAV.load_from_file(abs_p)
		if stream != null:
			# Double-insurance loop enablement for seamless looping
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			elif stream is AudioStreamWAV:
				var wav: AudioStreamWAV = stream as AudioStreamWAV
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				var sample_cnt: int = int(floor(wav.get_length() * float(maxi(1, wav.mix_rate))))
				if sample_cnt > 0:
					wav.loop_end = sample_cnt
			_bgm_streams[key] = stream


func get_bgm_track_info() -> Dictionary:
	var tracks: Dictionary = {}
	for key_var: Variant in BGM_PATHS.keys():
		var key: String = str(key_var)
		var path: String = str(BGM_PATHS[key_var])
		var st: AudioStream = _bgm_streams.get(key, null) as AudioStream
		var is_loop: bool = false
		if st is AudioStreamOggVorbis:
			is_loop = (st as AudioStreamOggVorbis).loop
		elif st is AudioStreamWAV:
			is_loop = ((st as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED)
		tracks[key] = {
			"loaded": st != null,
			"path": path,
			"class": st.get_class() if st != null else "",
			"length_sec": st.get_length() if st != null else 0.0,
			"loop": is_loop,
		}
	return {
		"tracks": tracks,
		"active_mode": active_bgm_mode,
		"current_track": current_bgm_track,
		"current_area": current_area_id,
		"battle_ducked": battle_ducked,
		"external_music_active": _external_music_active,
		"star_map_active": _star_map_active,
		"buses": {
			"bgm": AudioServer.get_bus_index(BUS_PROLOGUE_BGM) >= 0,
			"ambient": AudioServer.get_bus_index(BUS_PROLOGUE_AMB) >= 0,
			"sfx": AudioServer.get_bus_index(BUS_PROLOGUE_SFX) >= 0,
		},
	}


func set_master_volume(slider01: float) -> void:
	master_volume = clampf(slider01, 0.0, 1.0)
	_apply_bus_volumes()


func set_bgm_volume(slider01: float) -> void:
	bgm_volume = clampf(slider01, 0.0, 1.0)
	_apply_bus_volumes()


func set_sfx_volume(slider01: float) -> void:
	sfx_volume = clampf(slider01, 0.0, 1.0)
	_apply_bus_volumes()


func set_ambience_volume(slider01: float) -> void:
	ambience_volume = clampf(slider01, 0.0, 1.0)
	_apply_bus_volumes()


func set_muted(is_muted: bool) -> void:
	muted = is_muted
	_apply_bus_volumes()


func _apply_bus_volumes() -> void:
	_set_bus_gain(&"Master", master_volume)
	_set_bus_gain(BUS_PROLOGUE_BGM, bgm_volume)
	_set_bus_gain(BUS_PROLOGUE_SFX, sfx_volume)
	_set_bus_gain(BUS_PROLOGUE_AMB, ambience_volume * (0.22 if battle_ducked else 1.0))


func _set_bus_gain(bus_name: StringName, slider01: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var g: float = slider01 * slider01
	AudioServer.set_bus_mute(idx, muted or slider01 <= 0.001)
	if g > 0.0001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(g))


func _switch_bgm_track(track_key: String, target_db: float, fade_sec: float = 1.0) -> void:
	var st: AudioStream = _bgm_streams.get(track_key, null) as AudioStream
	if st == null:
		return
	var same_track: bool = (current_bgm_track == track_key)
	current_bgm_track = track_key
	if DisplayServer.get_name() == "headless" or _bgm_a == null or _bgm_b == null:
		return
	var cur_p: AudioStreamPlayer = _bgm_a if _bgm_active_is_a else _bgm_b
	if same_track and cur_p.playing:
		# Smoothly adjust gain without restarting playback (continuous exploration <-> combat)
		if _bgm_xfade_tw != null and _bgm_xfade_tw.is_valid():
			_bgm_xfade_tw.kill()
		if is_inside_tree():
			_bgm_xfade_tw = create_tween()
			_bgm_xfade_tw.set_ignore_time_scale(true)
			_bgm_xfade_tw.tween_property(cur_p, "volume_db", target_db, clampf(fade_sec, 0.4, 1.2))
		else:
			cur_p.volume_db = target_db
		return

	var incoming: AudioStreamPlayer = _bgm_b if _bgm_active_is_a else _bgm_a
	var outgoing: AudioStreamPlayer = _bgm_a if _bgm_active_is_a else _bgm_b
	_bgm_active_is_a = not _bgm_active_is_a
	incoming.stream = st
	incoming.volume_db = -46.0
	incoming.play()
	if _bgm_xfade_tw != null and _bgm_xfade_tw.is_valid():
		_bgm_xfade_tw.kill()
	if not is_inside_tree():
		incoming.volume_db = target_db
		outgoing.stop()
		return
	_bgm_xfade_tw = create_tween()
	_bgm_xfade_tw.set_ignore_time_scale(true)
	_bgm_xfade_tw.set_parallel(true)
	_bgm_xfade_tw.tween_property(incoming, "volume_db", target_db, clampf(fade_sec, 0.8, 1.2))
	_bgm_xfade_tw.tween_property(outgoing, "volume_db", -52.0, clampf(fade_sec, 0.8, 1.2))
	_bgm_xfade_tw.chain().tween_callback(outgoing.stop)


func _desired_mode() -> String:
	# 优先级：战斗 > 标题/结局 > 星际地图 > 普通探索。
	if battle_ducked:
		return "battle"
	if current_area_id == "title":
		return "title"
	if current_area_id == "ending":
		return "ending"
	if _star_map_active:
		return "star_map"
	return "explore"


func _explore_bgm_for_area(area_id: String) -> String:
	if (area_id == "venus_cloud" or area_id == "venus_anchor") and _bgm_streams.has("venus_ambient"):
		return "venus_ambient"
	if (area_id == "proxima_term" or area_id == "proxima_base") and _bgm_streams.has("proxima_ambient"):
		return "proxima_ambient"
	if (area_id == "tauceti_ring" or area_id == "tauceti_surface") and _bgm_streams.has("tauceti_ambient"):
		return "tauceti_ambient"
	if (area_id == "teegarden_hot" or area_id == "teegarden_station") and _bgm_streams.has("teegarden_ambient"):
		return "teegarden_ambient"
	return "planet_ambient"


func _apply_desired_bgm(fade_sec: float) -> void:
	var mode: String = _desired_mode()
	active_bgm_mode = mode
	if _external_music_active:
		# 外部（动态漫）音乐接管时只淡出，不切换曲目，等外部结束后再恢复。
		if current_bgm_track != "" or (_bgm_a != null and _bgm_a.playing) or (_bgm_b != null and _bgm_b.playing):
			_fade_out_bgm(fade_sec)
		return
	match mode:
		"explore":
			# 正常探索只放当前星球安静环境循环，不叠 main_bgm。
			_switch_bgm_track(_explore_bgm_for_area(current_area_id), BGM_EXPLORE_DB, fade_sec)
		"battle":
			_switch_bgm_track("main_bgm", BGM_BATTLE_DB, fade_sec)
		_:
			# title / ending / star_map 都用激昂的 main_bgm。
			_switch_bgm_track("main_bgm", BGM_MAIN_DB, fade_sec)


func _fade_out_bgm(fade_sec: float) -> void:
	current_bgm_track = ""
	if _bgm_xfade_tw != null and _bgm_xfade_tw.is_valid():
		_bgm_xfade_tw.kill()
	if DisplayServer.get_name() == "headless" or _bgm_a == null or _bgm_b == null or not is_inside_tree():
		_stop_bgm_players()
		return
	var any_playing: bool = false
	_bgm_xfade_tw = create_tween()
	_bgm_xfade_tw.set_ignore_time_scale(true)
	_bgm_xfade_tw.set_parallel(true)
	for p: AudioStreamPlayer in [_bgm_a, _bgm_b]:
		if p.playing:
			any_playing = true
			_bgm_xfade_tw.tween_property(p, "volume_db", -52.0, clampf(fade_sec, 0.15, 1.2))
	if not any_playing:
		_bgm_xfade_tw.kill()
		return
	_bgm_xfade_tw.chain().tween_callback(_stop_bgm_players)


func _stop_bgm_players() -> void:
	if _bgm_a != null:
		_bgm_a.stop()
	if _bgm_b != null:
		_bgm_b.stop()


func _switch_zone_bed(area_id: String, fade_sec: float) -> void:
	if _external_music_active:
		_active_zone_bed = ""
		return
	if not _amb_beds.has(area_id):
		return
	if _active_zone_bed == area_id:
		return
	_active_zone_bed = area_id
	if DisplayServer.get_name() == "headless" or _amb_a == null or _amb_b == null:
		return
	var incoming: AudioStreamPlayer = _amb_b if _amb_active_is_a else _amb_a
	var outgoing: AudioStreamPlayer = _amb_a if _amb_active_is_a else _amb_b
	_amb_active_is_a = not _amb_active_is_a
	incoming.stream = _amb_beds[area_id]
	incoming.volume_db = -48.0
	incoming.play()
	if _xfade_tw != null and _xfade_tw.is_valid():
		_xfade_tw.kill()
	if not is_inside_tree():
		incoming.volume_db = -24.0
		outgoing.stop()
		return
	_xfade_tw = create_tween()
	_xfade_tw.set_ignore_time_scale(true)
	_xfade_tw.set_parallel(true)
	_xfade_tw.tween_property(incoming, "volume_db", -24.0, fade_sec)
	_xfade_tw.tween_property(outgoing, "volume_db", -52.0, fade_sec)
	_xfade_tw.chain().tween_callback(outgoing.stop)


func _fade_out_zone_beds(fade_sec: float) -> void:
	_active_zone_bed = ""
	if _xfade_tw != null and _xfade_tw.is_valid():
		_xfade_tw.kill()
	if DisplayServer.get_name() == "headless" or _amb_a == null or _amb_b == null or not is_inside_tree():
		_stop_zone_beds()
		return
	var any_playing: bool = false
	_xfade_tw = create_tween()
	_xfade_tw.set_ignore_time_scale(true)
	_xfade_tw.set_parallel(true)
	for p: AudioStreamPlayer in [_amb_a, _amb_b]:
		if p.playing:
			any_playing = true
			_xfade_tw.tween_property(p, "volume_db", -52.0, clampf(fade_sec, 0.15, 1.2))
	if not any_playing:
		_xfade_tw.kill()
		return
	_xfade_tw.chain().tween_callback(_stop_zone_beds)


func _stop_zone_beds() -> void:
	if _amb_a != null:
		_amb_a.stop()
	if _amb_b != null:
		_amb_b.stop()


func set_ending_music(fade_sec: float = 1.1) -> void:
	set_area_ambience("ending", fade_sec)


## 供主场景在打开/关闭星际地图时调用：打开→激昂 main_bgm，关闭→恢复当前区域（探索即安静循环）。
func set_star_map_active(active: bool) -> void:
	if _star_map_active == active:
		return
	_star_map_active = active
	_apply_desired_bgm(0.45 if active else 0.75)


## 供主场景在播放动态漫（自带 BGM）前后调用：true 时淡出 PrologueAudio 的 BGM 与环境底噪，
## false 时按当前区域/战斗/星图状态恢复。重复调用是幂等的。
func set_external_music_active(active: bool, fade_sec: float = 0.5) -> void:
	if _external_music_active == active:
		return
	_external_music_active = active
	if active:
		_apply_desired_bgm(fade_sec)
		_fade_out_zone_beds(fade_sec)
	else:
		_apply_desired_bgm(fade_sec)
		_switch_zone_bed(current_area_id, fade_sec)


func set_area_ambience(area_id: String, fade_sec: float = 1.0) -> void:
	if area_id != current_area_id:
		# 换区域时星际地图一定已经不在前台；清掉可能残留的星图状态。
		_star_map_active = false
	current_area_id = area_id
	_apply_desired_bgm(fade_sec)
	_switch_zone_bed(area_id, fade_sec)


func set_battle_ducked(active: bool) -> void:
	battle_ducked = active
	if active:
		_star_map_active = false
	# 战斗：main_bgm 并抬高 1.5 dB；结束：回到当前区域（探索→planet_ambient）。
	_apply_desired_bgm(0.85 if active else 0.95)
	_apply_bus_volumes()


func get_area_bed_ids() -> Array[String]:
	var out: Array[String] = []
	for k: String in _amb_beds.keys():
		out.append(k)
	out.sort()
	return out


func get_sfx_names() -> Array[String]:
	var out: Array[String] = []
	for k: String in _sfx_streams.keys():
		out.append(k)
	out.sort()
	return out


func play_sfx(sfx_name: String, volume_db: float = -8.0, pitch_mult: float = 1.0) -> void:
	if muted or DisplayServer.get_name() == "headless":
		return
	var wav: AudioStreamWAV = null
	if sfx_name == "footstep" and not _footstep_takes.is_empty():
		var pick: int = _rng.randi_range(0, _footstep_takes.size() - 1)
		if pick == _last_step_idx and _footstep_takes.size() > 1:
			pick = (pick + 1) % _footstep_takes.size()
		_last_step_idx = pick
		wav = _footstep_takes[pick]
	elif _sfx_streams.has(sfx_name):
		wav = _sfx_streams[sfx_name]
	if wav == null:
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
	chosen.bus = BUS_PROLOGUE_SFX
	chosen.stream = wav
	chosen.volume_db = volume_db
	var jitter_span: float = 0.06 if sfx_name == "footstep" else 0.04
	chosen.pitch_scale = clampf(pitch_mult * _rng.randf_range(1.0 - jitter_span, 1.0 + jitter_span), 0.5, 2.0)
	chosen.play()


func _next_noise() -> float:
	_noise_state = (_noise_state * 1664525 + 1013904223) & 0x7FFFFFFF
	return (float(_noise_state) / 1073741824.0) - 1.0


func _pack_wav_stereo(left: PackedFloat32Array, right: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var n: int = mini(left.size(), right.size())
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 4)
	for i: int in range(n):
		var sl: float = clampf(left[i], -0.92, 0.92)
		var sr: float = clampf(right[i], -0.92, 0.92)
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


func _generate_all_streams() -> void:
	# 6 distinct zone subtle texture beds + title bed (blended quietly under original planet_ambient.ogg)
	_amb_beds["title"] = _make_bed_title(2.8, 0.16)
	_amb_beds["p1_pipe"] = _make_bed_pipe(2.8, 0.18)
	_amb_beds["p2_homes"] = _make_bed_homes(2.8, 0.16)
	_amb_beds["p3_bridge"] = _make_bed_bridge(2.8, 0.18)
	_amb_beds["p4_market"] = _make_bed_market(2.8, 0.16)
	_amb_beds["p5_dock"] = _make_bed_dock(2.8, 0.18)
	_amb_beds["p6_launch"] = _make_bed_launch(2.8, 0.18)
	_amb_beds["venus_cloud"] = _make_bed_venus(2.8, 0.16)
	_amb_beds["venus_anchor"] = _make_bed_venus(2.8, 0.18)
	_amb_beds["proxima_term"] = _make_bed_proxima(2.8, 0.16)
	_amb_beds["proxima_base"] = _make_bed_proxima(2.8, 0.18)
	_amb_beds["tauceti_ring"] = _make_bed_tauceti(2.8, 0.16)
	_amb_beds["tauceti_surface"] = _make_bed_tauceti(2.8, 0.18)
	_amb_beds["teegarden_hot"] = _make_bed_teegarden(2.8, 0.17)
	_amb_beds["teegarden_station"] = _make_bed_teegarden(2.8, 0.19)

	# 3 varied metal-grate footsteps
	_footstep_takes = []
	for ti: int in range(3):
		_noise_state = 9101 + ti * 3571
		_footstep_takes.append(_make_footstep(0.065, 0.24, 150.0 + float(ti) * 18.0))
	_sfx_streams["footstep"] = _footstep_takes[0]

	_sfx_streams["ui_hover"] = _make_sweep(0.032, 620.0, 760.0, 0.14)
	_sfx_streams["ui_click"] = _make_click(0.055, 0.26)
	_sfx_streams["dialogue_blip"] = _make_sweep(0.026, 480.0, 520.0, 0.10)
	_sfx_streams["clue_get"] = _make_chord([523.25, 659.25, 783.99, 1046.50], 0.085, 0.30)
	_sfx_streams["synth_ok"] = _make_chord([440.0, 554.37, 659.25, 880.0, 1108.73], 0.09, 0.34)
	_sfx_streams["synth_fail"] = _make_chord([240.0, 195.0], 0.09, 0.28)
	_sfx_streams["wire_snap"] = _make_click(0.085, 0.34)
	_sfx_streams["term_key"] = _make_sweep(0.038, 920.0, 880.0, 0.20)
	_sfx_streams["term_err"] = _make_chord([185.0, 140.0], 0.11, 0.32)
	_sfx_streams["term_unlock"] = _make_chord([392.0, 523.25, 659.25, 783.99], 0.10, 0.36)
	_sfx_streams["door_slide"] = _make_door_slide(0.36, 0.32)
	_sfx_streams["leak_fix"] = _make_leak_fix(0.24, 0.34)
	_sfx_streams["takeoff"] = _make_takeoff_swell(0.90, 0.42)
	_sfx_streams["pressure_hiss"] = _make_pressure_hiss(0.46, 0.36)
	_sfx_streams["pressure_thump"] = _make_pressure_thump(0.28, 0.42)
	_sfx_streams["sonic_shock"] = _make_sonic_shock(0.36, 0.38)
	_sfx_streams["geiger_tick"] = _make_geiger_tick(0.32, 0.34)
	_sfx_streams["fission_burst"] = _make_fission_burst(0.42, 0.44)
	_sfx_streams["mirror_rotate"] = _make_mirror_rotate(0.26, 0.32)
	_sfx_streams["debris_impact"] = _make_debris_impact(0.30, 0.42)
	_sfx_streams["rail_catapult"] = _make_rail_catapult(0.36, 0.40)
	_sfx_streams["deflector_lock"] = _make_deflector_lock(0.24, 0.34)
	_sfx_streams["thermal_hiss"] = _make_thermal_hiss(0.34, 0.38)
	_sfx_streams["coolant_valve"] = _make_coolant_valve(0.24, 0.34)
	_sfx_streams["fissure_flare"] = _make_fissure_flare(0.40, 0.42)


func _make_bed_title(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = 0.72 + 0.28 * sin(t * TAU)
		bl[i] = (sin(TAU * 55.0 * sec) * 0.34 + sin(TAU * 110.0 * sec) * 0.16 + sin(TAU * 164.81 * sec) * 0.10) * env * amp
		br[i] = (sin(TAU * 55.15 * sec) * 0.34 + sin(TAU * 109.8 * sec) * 0.16 + sin(TAU * 196.0 * sec) * 0.09) * env * amp
	return _pack_wav_stereo(bl, br, true)


func _make_bed_pipe(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.988 + _next_noise() * 0.012
		lp_r = lp_r * 0.988 + _next_noise() * 0.012
		var drone: float = sin(TAU * 48.0 * sec) * 0.36 + sin(TAU * 72.0 * sec) * 0.14
		var drip: float = 0.0
		var dt1: float = fposmod(t - 0.22, 1.0)
		if dt1 < 0.03:
			drip += sin(TAU * (980.0 + dt1 * 4800.0) * dt1) * exp(-120.0 * dt1) * 0.45
		var dt2: float = fposmod(t - 0.74, 1.0)
		if dt2 < 0.03:
			drip += sin(TAU * (820.0 + dt2 * 4200.0) * dt2) * exp(-120.0 * dt2) * 0.35
		bl[i] = (drone + lp_l * 1.6 + drip * 0.85) * amp
		br[i] = (drone + lp_r * 1.6 + drip * 0.55) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_bed_homes(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.97 + _next_noise() * 0.03
		lp_r = lp_r * 0.97 + _next_noise() * 0.03
		var lamp_hum: float = sin(TAU * 100.0 * sec) * 0.14 + sin(TAU * 200.0 * sec) * 0.05
		var breeze: float = 0.65 + 0.35 * sin(t * TAU)
		bl[i] = (lp_l * 1.3 * breeze + lamp_hum) * amp
		br[i] = (lp_r * 1.3 * breeze + lamp_hum * 0.85) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_bed_bridge(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var a_l: float = 0.04 + 0.08 * (0.5 + 0.5 * sin(t * TAU))
		var a_r: float = 0.04 + 0.08 * (0.5 + 0.5 * sin(t * TAU + 0.8))
		lp_l = lp_l * (1.0 - a_l) + _next_noise() * a_l
		lp_r = lp_r * (1.0 - a_r) + _next_noise() * a_r
		var canopy_em: float = sin(TAU * 185.0 * sec) * 0.07 * (0.6 + 0.4 * sin(t * TAU * 2.0))
		bl[i] = (lp_l * 1.7 + canopy_em) * amp
		br[i] = (lp_r * 1.7 - canopy_em * 0.8) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_bed_market(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.94 + _next_noise() * 0.06
		lp_r = lp_r * 0.94 + _next_noise() * 0.06
		var warm: float = sin(TAU * 65.4 * sec) * 0.24 + sin(TAU * 98.0 * sec) * 0.14
		var murmur: float = (0.7 + 0.3 * sin(t * TAU * 3.0))
		bl[i] = (warm + lp_l * 1.15 * murmur) * amp
		br[i] = (warm + lp_r * 1.15 * murmur) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_bed_dock(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.985 + _next_noise() * 0.015
		lp_r = lp_r * 0.985 + _next_noise() * 0.015
		var hall: float = sin(TAU * 41.2 * sec) * 0.38 + sin(TAU * 82.4 * sec) * 0.18 + sin(TAU * 123.6 * sec) * 0.08
		var swell: float = 0.8 + 0.2 * sin(t * TAU)
		bl[i] = (hall * swell + lp_l * 1.5) * amp
		br[i] = (hall * swell + lp_r * 1.5) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_bed_launch(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.95 + _next_noise() * 0.05
		lp_r = lp_r * 0.95 + _next_noise() * 0.05
		var sub: float = sin(TAU * 52.0 * sec) * 0.36 + sin(TAU * 104.0 * sec) * 0.16
		var wind: float = 0.72 + 0.28 * sin(t * TAU)
		bl[i] = (sub + lp_l * 1.45 * wind) * amp
		br[i] = (sub + lp_r * 1.45 * wind) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_footstep(dur: float, amp: float, f0: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(f0, 58.0, t) / float(MIX_RATE)
		var env: float = exp(-14.0 * t)
		var s: float = (sin(ph) * 0.55 + _next_noise() * 0.35 * exp(-22.0 * t)) * env * amp
		bl[i] = s
		br[i] = s * 0.94
	return _pack_wav_stereo(bl, br)


func _make_sweep(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(f0, f1, t) / float(MIX_RATE)
		var env: float = exp(-6.0 * t) * minf(1.0, float(i) / 48.0)
		bl[i] = sin(ph) * env * amp
	return _pack_wav_stereo(bl, bl)


func _make_click(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var body: float = sin(TAU * 240.0 * sec) * 0.45 + sin(TAU * 680.0 * sec) * 0.28
		var snap: float = _next_noise() * exp(-24.0 * t) * 0.45
		bl[i] = (body * exp(-10.0 * t) + snap) * amp
	return _pack_wav_stereo(bl, bl)


func _make_chord(notes: Array[float], note_dur: float, amp: float) -> AudioStreamWAV:
	var per: int = maxi(1, int(roundf(note_dur * float(MIX_RATE))))
	var total: int = per * notes.size()
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(total)
	br.resize(total)
	for ni: int in range(notes.size()):
		var freq: float = notes[ni]
		for j: int in range(per):
			var idx: int = ni * per + j
			var t: float = float(j) / float(per)
			var sec: float = float(j) / float(MIX_RATE)
			var env: float = exp(-3.4 * t) * minf(1.0, float(j) / 50.0)
			bl[idx] = (sin(TAU * freq * sec) * 0.72 + sin(TAU * freq * 2.0 * sec) * 0.22) * env * amp
			br[idx] = (sin(TAU * freq * 1.003 * sec) * 0.72 + sin(TAU * freq * 2.0 * sec) * 0.22) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_door_slide(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp = lp * 0.88 + _next_noise() * 0.12
		var env: float = sin(t * PI)
		var mech: float = sin(TAU * lerpf(90.0, 140.0, t) * sec) * 0.35 + lp * 0.85
		bl[i] = mech * env * amp
		br[i] = mech * env * amp * 0.92
	return _pack_wav_stereo(bl, br)


func _make_leak_fix(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var hiss: float = _next_noise() * (1.0 - t) * exp(-3.0 * t) * 0.55
		var clank: float = sin(TAU * 360.0 * sec) * exp(-12.0 * maxf(0.0, t - 0.25)) * (0.65 if t >= 0.25 else 0.0)
		bl[i] = (hiss + clank) * amp
	return _pack_wav_stereo(bl, bl)


func _make_takeoff_swell(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp: float = 0.0
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(42.0, 165.0, t * t) / float(MIX_RATE)
		lp = lp * 0.85 + _next_noise() * 0.15
		var env: float = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.75, 1.0, t))
		var s: float = (sin(ph) * 0.58 + lp * 0.92) * env * amp
		bl[i] = s
		br[i] = s * 0.96
	return _pack_wav_stereo(bl, br)


func _make_bed_venus(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.965 + _next_noise() * 0.035
		lp_r = lp_r * 0.965 + _next_noise() * 0.035
		var sub: float = sin(TAU * 46.25 * sec) * 0.40 + sin(TAU * 92.5 * sec) * 0.16 + sin(TAU * 138.6 * sec) * 0.08
		var steam: float = (0.65 + 0.35 * sin(t * TAU))
		bl[i] = (sub + lp_l * 1.35 * steam) * amp
		br[i] = (sub * 0.96 + lp_r * 1.35 * steam) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_pressure_hiss(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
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
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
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
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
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


func _make_bed_proxima(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.94 + _next_noise() * 0.06
		lp_r = lp_r * 0.94 + _next_noise() * 0.06
		var sub: float = sin(TAU * 55.0 * sec) * 0.36 + sin(TAU * 82.4 * sec) * 0.14
		var pulse: float = 0.72 + 0.28 * sin(t * TAU * 2.0)
		bl[i] = (sub * pulse + lp_l * 0.85) * amp
		br[i] = (sub * 0.96 * pulse + lp_r * 0.85) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_geiger_tick(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var clicks: Array[float] = [0.04, 0.17, 0.31, 0.54, 0.72, 0.86]
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var s: float = 0.0
		for cp: float in clicks:
			var dt: float = t - cp
			if dt >= 0.0 and dt < 0.025:
				var e: float = exp(-dt * 240.0)
				s += (sin(dt * TAU * 2800.0) * 0.65 + _next_noise() * 0.55) * e
		bl[i] = clampf(s * amp, -0.95, 0.95)
		br[i] = clampf(s * 0.92 * amp, -0.95, 0.95)
	return _pack_wav_stereo(bl, br)


func _make_fission_burst(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(880.0, 95.0, pow(t, 0.5))
		ph += TAU * f / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 32.0) * exp(-3.4 * t)
		var crackle: float = _next_noise() * exp(-10.0 * t) * 0.42
		var s: float = (sin(ph) * 0.62 + sin(ph * 2.02) * 0.24 + crackle) * env * amp
		bl[i] = s
		br[i] = s * 0.95
	return _pack_wav_stereo(bl, br)


func _make_mirror_rotate(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(260.0, 520.0, t) / float(MIX_RATE)
		var env: float = sin(t * PI) * exp(-1.6 * t)
		var s: float = (sin(ph) * 0.55 + sin(ph * 1.5) * 0.22 + _next_noise() * 0.14) * env * amp
		bl[i] = s
		br[i] = s * 0.94
	return _pack_wav_stereo(bl, br)


func _make_bed_tauceti(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.92 + _next_noise() * 0.08
		lp_r = lp_r * 0.92 + _next_noise() * 0.08
		var drone: float = sin(TAU * 65.41 * sec) * 0.32 + sin(TAU * 98.0 * sec) * 0.16 + sin(TAU * 131.2 * sec) * 0.08
		var drift: float = 0.80 + 0.20 * sin(t * TAU)
		bl[i] = (drone * drift + lp_l * 0.72) * amp
		br[i] = (drone * 0.96 * drift + lp_r * 0.72) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_debris_impact(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		ph += TAU * lerpf(230.0, 48.0, pow(t, 0.45)) / float(MIX_RATE)
		var thud: float = sin(ph) * exp(-5.0 * t) * 0.62
		var grit: float = _next_noise() * exp(-12.0 * t) * 0.48
		var clang: float = sin(TAU * 720.0 * sec) * exp(-9.0 * t) * 0.22
		bl[i] = (thud + grit + clang) * amp
		br[i] = (thud + grit * 0.92 + clang * 1.06) * amp
	return _pack_wav_stereo(bl, br)


func _make_rail_catapult(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(165.0, 1280.0, pow(t, 0.72)) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * exp(-2.8 * t)
		var s: float = (sin(ph) * 0.56 + sin(ph * 1.5) * 0.22 + _next_noise() * exp(-9.0 * t) * 0.28) * env * amp
		bl[i] = s * (1.12 - 0.30 * t)
		br[i] = s * (0.78 + 0.34 * t)
	return _pack_wav_stereo(bl, br)


func _make_deflector_lock(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, float(i) / 24.0) * exp(-6.8 * t)
		var chime: float = sin(TAU * 520.0 * sec) * 0.44 + sin(TAU * 780.0 * sec) * 0.30
		var click: float = _next_noise() * exp(-34.0 * t) * 0.38
		bl[i] = (chime + click) * env * amp
		br[i] = (chime * 0.94 + click) * env * amp
	return _pack_wav_stereo(bl, br)


func _make_bed_teegarden(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var lp_l: float = 0.0
	var lp_r: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		lp_l = lp_l * 0.90 + _next_noise() * 0.10
		lp_r = lp_r * 0.90 + _next_noise() * 0.10
		var rumble: float = sin(TAU * 51.91 * sec) * 0.34 + sin(TAU * 77.78 * sec) * 0.18 + sin(TAU * 103.82 * sec) * 0.08
		var pulse: float = 0.82 + 0.18 * sin(t * TAU)
		bl[i] = (rumble * pulse + lp_l * 0.68) * amp
		br[i] = (rumble * 0.96 * pulse + lp_r * 0.68) * amp
	return _pack_wav_stereo(bl, br, true)


func _make_thermal_hiss(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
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
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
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
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(92.0, 420.0, pow(t, 0.55)) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * exp(-3.4 * t)
		var flare: float = (sin(ph) * 0.54 + sin(ph * 2.0) * 0.22 + _next_noise() * exp(-7.5 * t) * 0.36) * env * amp
		bl[i] = flare * (1.06 - 0.14 * t)
		br[i] = flare * (0.94 + 0.14 * t)
	return _pack_wav_stereo(bl, br)


func _exit_tree() -> void:
	for tw: Tween in [_bgm_xfade_tw, _xfade_tw]:
		if tw != null and tw.is_valid():
			tw.kill()
