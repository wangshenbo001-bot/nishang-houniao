class_name MinigameSfx
extends Node

## 娱乐小游戏专用程序化科幻音频合成器（纯 16-bit 立体声 AudioStreamWAV）。
## 自动对齐 PrologueSfx 总线（若不存在则回退 Master）；在 headless 下安全静音跳过播放。

const MIX_RATE: int = 44100
const POOL_SIZE: int = 8

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary[String, AudioStreamWAV] = {}
var _chord_streams: Array[AudioStreamWAV] = []
var _noise_seed: int = 7192026


func _ready() -> void:
	_build_pool()
	_synthesize_bank()


func _build_pool() -> void:
	var bus_name: StringName = GameSettings.BUS_SFX if AudioServer.get_bus_index(GameSettings.BUS_SFX) >= 0 else &"Master"
	for _i: int in range(POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = bus_name
		add_child(p)
		_players.append(p)


func _synthesize_bank() -> void:
	_streams["ui_click"] = _make_bell_ping(0.065, 840.0, 0.24)
	_streams["ui_launch"] = _make_chord_wav([349.23, 440.0, 523.25, 659.25], 0.34, 0.28)
	_streams["dash"] = _make_sweep_wav(0.24, 320.0, 1180.0, 0.28, true)
	_streams["tractor"] = _make_pulse_hum(0.42, 220.0, 440.0, 0.24)
	_streams["crystal"] = _make_chord_wav([587.33, 880.0, 1174.66], 0.20, 0.26)
	_streams["entropy"] = _make_chord_wav([523.25, 659.25, 783.99, 1046.50], 0.28, 0.30)
	_streams["near_miss"] = _make_sweep_wav(0.18, 720.0, 1440.0, 0.26, false)
	_streams["hit"] = _make_impact_wav(0.28, 130.0, 0.36)
	_streams["chip_place"] = _make_bell_ping(0.09, 520.0, 0.28)
	_streams["chip_flip"] = _make_sweep_wav(0.16, 440.0, 880.0, 0.26, false)
	_streams["resonance"] = _make_chord_wav([440.0, 554.37, 659.25, 880.0, 1108.73], 0.45, 0.32)
	_streams["harmonic_miss"] = _make_impact_wav(0.16, 155.0, 0.24)
	_streams["victory"] = _make_chord_wav([293.66, 440.0, 587.33, 739.99, 880.0], 0.62, 0.34)

	_chord_streams.clear()
	for f: float in HarmonicCore.CHORD_FREQS:
		# Rich sci-fi glass bell + fifth + octave harmonic shimmer
		_chord_streams.append(_make_chord_wav([f, f * 1.4983, f * 2.0], 0.34, 0.26))


func get_stream_names() -> Array[String]:
	var out: Array[String] = []
	for k: String in _streams.keys():
		out.append(k)
	out.sort()
	return out


func get_chord_count() -> int:
	return _chord_streams.size()


func play(sfx_name: String, volume_db: float = -7.0, pitch_scale: float = 1.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var st: AudioStreamWAV = _streams.get(sfx_name, null) as AudioStreamWAV
	if st == null:
		return
	_play_stream(st, volume_db, pitch_scale)


func play_harmonic_note(note_idx: int, overcharge: int = 0, perfect: bool = true) -> void:
	if DisplayServer.get_name() == "headless" or _chord_streams.is_empty():
		return
	var idx: int = clampi(note_idx, 0, _chord_streams.size() - 1)
	var pitch: float = 1.0 if perfect else 0.985
	var vol: float = -5.5 + float(overcharge) * 0.45
	_play_stream(_chord_streams[idx], vol, pitch)


func _play_stream(st: AudioStreamWAV, volume_db: float, pitch_scale: float) -> void:
	var chosen: AudioStreamPlayer = null
	for p: AudioStreamPlayer in _players:
		if not p.playing:
			chosen = p
			break
	if chosen == null and not _players.is_empty():
		chosen = _players[0]
	if chosen == null:
		return
	chosen.stream = st
	chosen.volume_db = volume_db
	chosen.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	chosen.play()


func _next_noise() -> float:
	_noise_seed = (_noise_seed * 1664525 + 1013904223) & 0x7FFFFFFF
	return (float(_noise_seed) / 1073741824.0) - 1.0


func _pack_stereo(left: PackedFloat32Array, right: PackedFloat32Array) -> AudioStreamWAV:
	var n: int = mini(left.size(), right.size())
	var buf: PackedByteArray = PackedByteArray()
	buf.resize(n * 4)
	for i: int in range(n):
		var l: float = clampf(left[i], -0.92, 0.92)
		var r: float = clampf(right[i], -0.92, 0.92)
		buf.encode_s16(i * 4, int(roundf(l * 32767.0)))
		buf.encode_s16(i * 4 + 2, int(roundf(r * 32767.0)))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = true
	wav.data = buf
	return wav


func _make_bell_ping(dur: float, freq: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 24.0) * exp(-7.5 * t)
		var s: float = (sin(TAU * freq * sec) * 0.65 + sin(TAU * freq * 2.01 * sec) * 0.25) * env * amp
		bl[i] = s
		br[i] = s * 0.96
	return _pack_stereo(bl, br)


func _make_sweep_wav(dur: float, f0: float, f1: float, amp: float, with_air: bool) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var freq: float = lerpf(f0, f1, t * t)
		ph += TAU * freq / float(MIX_RATE)
		var env: float = sin(t * PI)
		var tone: float = sin(ph) * 0.62 + sin(ph * 1.5) * 0.22
		if with_air:
			lp = lp * 0.88 + _next_noise() * 0.12
			tone += lp * 0.45
		bl[i] = tone * env * amp
		br[i] = tone * env * amp * (0.9 + 0.1 * sin(t * TAU))
	return _pack_stereo(bl, br)


func _make_pulse_hum(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * (1.0 - t)
		var wob: float = 0.65 + 0.35 * sin(TAU * 11.0 * sec)
		bl[i] = (sin(TAU * f0 * sec) * 0.55 + sin(TAU * f1 * sec) * 0.35) * wob * env * amp
		br[i] = (sin(TAU * (f0 + 2.5) * sec) * 0.55 + sin(TAU * (f1 - 2.0) * sec) * 0.35) * wob * env * amp
	return _pack_stereo(bl, br)


func _make_chord_wav(freqs: Array[float], dur: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var cnt: float = maxf(1.0, float(freqs.size()))
	for i: int in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 32.0) * exp(-4.2 * t)
		var sl: float = 0.0
		var sr: float = 0.0
		for fi: int in range(freqs.size()):
			var f: float = freqs[fi]
			var det: float = 1.0 + (0.002 if fi % 2 == 0 else -0.002)
			sl += sin(TAU * f * sec) * 0.72 + sin(TAU * f * 2.0 * sec) * 0.18
			sr += sin(TAU * f * det * sec) * 0.72 + sin(TAU * f * 2.0 * det * sec) * 0.18
		bl[i] = (sl / cnt) * env * amp
		br[i] = (sr / cnt) * env * amp
	return _pack_stereo(bl, br)


func _make_impact_wav(dur: float, f0: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(1, int(roundf(dur * float(MIX_RATE))))
	var bl: PackedFloat32Array = PackedFloat32Array()
	var br: PackedFloat32Array = PackedFloat32Array()
	bl.resize(n)
	br.resize(n)
	var ph: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(f0, 42.0, t) / float(MIX_RATE)
		var env: float = exp(-10.5 * t)
		var s: float = (sin(ph) * 0.65 + _next_noise() * 0.45 * exp(-16.0 * t)) * env * amp
		bl[i] = s
		br[i] = s * 0.92
	return _pack_stereo(bl, br)
