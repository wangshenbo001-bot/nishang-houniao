class_name EpBreakthroughCeremonyUI
extends Control
## Memorable full-screen Story Entropy Breakthrough Ceremony (4 -> 5..12 EP).
## Displays the awakening Reverse-Entropy Core (ep_breakthrough_core.png if present +
## animated golden-violet astrolabe rings & ascending particles), morphs prev_ep -> new_ep,
## shows chapter resonance title & speaker quote, plays a synthesized harmonic chord, and
## emits ceremony_completed().

signal ceremony_completed

const Z_CEREMONY: int = 105
const SFX_V2_BREAKTHROUGH_PATH: String = "res://assets/audio/sfx_v2/ep_cap_breakthrough.ogg"

var _ceremony_data: Dictionary = {}
var _active: bool = false
var _anim_t: float = 0.0
var _morph_t: float = 0.0
var _particles: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _core_tex: Texture2D = null
var _core_crest: TextureRect = null
var _chord_player: AudioStreamPlayer = null

var _header_badge: Label = null
var _title_lbl: Label = null
var _numeral_lbl: Label = null
var _overcap_lbl: Label = null
var _speaker_lbl: Label = null
var _quote_lbl: Label = null
var _note_lbl: Label = null
var _confirm_btn: Button = null


func _init() -> void:
	name = "EpBreakthroughCeremonyUI"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = Z_CEREMONY
	visible = false
	_rng.seed = 417418
	_build_ui()


func _build_ui() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var frame: PanelContainer = PanelContainer.new()
	frame.name = "CeremonyFrame"
	frame.custom_minimum_size = Vector2(736.0, 512.0)
	frame.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_OVERCAP_GOLD, 0.76, 12, 34, 22))
	CommercialUiTheme.attach_cyber_plate(frame, CommercialUiTheme.COL_OVERCAP_GOLD, 0.76, 22.0, 26.0, true, true, "", true)
	center.add_child(frame)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	frame.add_child(vb)

	_header_badge = Label.new()
	_header_badge.text = "// ENTROPY.BREAKTHROUGH · 逆熵核心共鸣突破 ★"
	_header_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CommercialUiTheme.apply_cyber_label_style(_header_badge, "telemetry", CommercialUiTheme.COL_CYBER_CYAN, 13)
	vb.add_child(_header_badge)

	# Prominent painted golden-violet Reverse-Entropy Core emblem crest (132x132)
	var crest_wrap: CenterContainer = CenterContainer.new()
	crest_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(crest_wrap)

	_core_crest = TextureRect.new()
	_core_crest.name = "CoreCrestEmblem"
	_core_crest.custom_minimum_size = Vector2(132.0, 132.0)
	_core_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_core_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_core_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crest_wrap.add_child(_core_crest)

	_title_lbl = Label.new()
	_title_lbl.name = "CeremonyTitle"
	_title_lbl.text = "离港初鸣 · 熵能扩容"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CommercialUiTheme.apply_cyber_label_style(_title_lbl, "display", CommercialUiTheme.COL_GOLD_BRIGHT, 28)
	_title_lbl.add_theme_constant_override("outline_size", 5)
	vb.add_child(_title_lbl)

	# Central morphing numeral readout
	var core_spacer: Control = Control.new()
	core_spacer.custom_minimum_size = Vector2(0.0, 88.0)
	core_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(core_spacer)

	var num_vb: VBoxContainer = VBoxContainer.new()
	num_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	num_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	num_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num_vb.add_theme_constant_override("separation", 4)
	core_spacer.add_child(num_vb)

	_numeral_lbl = Label.new()
	_numeral_lbl.name = "CeremonyNumeral"
	_numeral_lbl.text = "4 EP  →  5 EP"
	_numeral_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CommercialUiTheme.apply_cyber_label_style(_numeral_lbl, "display", Color("#FFFDF5"), 46)
	_numeral_lbl.add_theme_color_override("font_outline_color", Color("#260D42"))
	_numeral_lbl.add_theme_constant_override("outline_size", 8)
	num_vb.add_child(_numeral_lbl)

	_overcap_lbl = Label.new()
	_overcap_lbl.name = "OvercapCeilingLabel"
	_overcap_lbl.text = "稳态熵上限提升 · 超容突破池上限 11 EP"
	_overcap_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CommercialUiTheme.apply_cyber_label_style(_overcap_lbl, "header", CommercialUiTheme.COL_COSMIC_VIOLET.lightened(0.22), 13)
	num_vb.add_child(_overcap_lbl)

	# Narrative character quote card
	var quote_box: PanelContainer = PanelContainer.new()
	quote_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_COSMIC_VIOLET, CommercialUiTheme.COL_NEBULA_GLASS, 0.84, 8, 18, 12))
	vb.add_child(quote_box)

	var qvb: VBoxContainer = VBoxContainer.new()
	qvb.add_theme_constant_override("separation", 5)
	quote_box.add_child(qvb)

	_speaker_lbl = Label.new()
	_speaker_lbl.name = "CeremonySpeaker"
	_speaker_lbl.text = "— 老陈"
	CommercialUiTheme.apply_cyber_label_style(_speaker_lbl, "header", CommercialUiTheme.COL_ENTROPY_GOLD, 14)
	qvb.add_child(_speaker_lbl)

	_quote_lbl = Label.new()
	_quote_lbl.name = "CeremonyQuote"
	_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CommercialUiTheme.apply_cyber_label_style(_quote_lbl, "tactical", CommercialUiTheme.COL_TEXT_PRIMARY, 14)
	qvb.add_child(_quote_lbl)

	_note_lbl = Label.new()
	_note_lbl.name = "CeremonyReactorNote"
	_note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CommercialUiTheme.apply_cyber_label_style(_note_lbl, "header", CommercialUiTheme.COL_EMERALD, 12)
	vb.add_child(_note_lbl)

	var btn_hb: HBoxContainer = HBoxContainer.new()
	btn_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(btn_hb)

	_confirm_btn = Button.new()
	_confirm_btn.name = "CeremonyConfirmButton"
	_confirm_btn.text = "AWAKEN // 确认觉醒·继续航程 [Enter]"
	_confirm_btn.custom_minimum_size = Vector2(320.0, 46.0)
	CommercialUiTheme.style_cyber_engage_button(_confirm_btn, CommercialUiTheme.COL_OVERCAP_GOLD)
	_confirm_btn.pressed.connect(complete_immediately)
	btn_hb.add_child(_confirm_btn)


func play_ceremony(chapter_id_or_dict: Variant, sfx: SfxSynth = null) -> bool:
	var data: Dictionary = {}
	if typeof(chapter_id_or_dict) == TYPE_STRING:
		data = EpProgression.get_milestone_ceremony(str(chapter_id_or_dict))
	elif typeof(chapter_id_or_dict) == TYPE_DICTIONARY:
		data = (chapter_id_or_dict as Dictionary).duplicate(true)
	if data.is_empty():
		return false

	_ceremony_data = data
	_core_tex = CommercialUiTheme.load_v2_texture_safe("ui/ep_breakthrough_core.png")
	if _core_crest != null:
		_core_crest.texture = _core_tex
		_core_crest.visible = (_core_tex != null)
	_active = true
	_anim_t = 0.0
	_morph_t = 0.0
	_seed_particles()

	var prev_ep: int = int(data.get("prev_ep", 4))
	var new_ep: int = int(data.get("new_ep", 5))
	var overcap_ceil: int = EpProgression.compute_overcap_limit(new_ep)
	var title: String = PrologueStateManager.format_from_tree(self, str(data.get("ceremony_title", "熵能共鸣突破")), "", true)
	var raw_speaker: String = str(data.get("speaker_id", "417"))
	var ps_ep: PrologueStateManager = get_node_or_null("/root/PrologueState") as PrologueStateManager if is_inside_tree() else null
	var speaker: String = ps_ep.resolve_speaker_title(raw_speaker) if ps_ep != null else raw_speaker
	var quote: String = PrologueStateManager.format_from_tree(self, str(data.get("ceremony_text", "")), raw_speaker)
	var note: String = PrologueStateManager.format_from_tree(self, str(data.get("reactor_note", "")).replace("->", "→"), "", true)

	_title_lbl.text = title
	_numeral_lbl.text = "%d EP  →  %d EP" % [prev_ep, new_ep]
	_overcap_lbl.text = "单回合稳态熵上限跃升至 %d EP · 超容蓄能上限 %d EP" % [new_ep, overcap_ceil]
	_speaker_lbl.text = "「%s」" % speaker
	_quote_lbl.text = quote
	_note_lbl.text = "★ %s" % note if note != "" else ""

	visible = true
	if _confirm_btn != null and is_inside_tree():
		_confirm_btn.grab_focus()
	_play_harmonic_chord(sfx, new_ep)
	queue_redraw()
	return true


func get_ceremony_data() -> Dictionary:
	return _ceremony_data.duplicate(true)


func is_ceremony_active() -> bool:
	return _active and visible


func complete_immediately() -> void:
	if not _active:
		return
	_active = false
	visible = false
	ceremony_completed.emit()


func _seed_particles() -> void:
	_particles.clear()
	for i: int in range(36):
		_particles.append({
			"x_norm": _rng.randf_range(0.08, 0.92),
			"y_norm": _rng.randf_range(0.05, 1.05),
			"speed": _rng.randf_range(0.06, 0.19),
			"radius": _rng.randf_range(1.6, 4.4),
			"phase": _rng.randf_range(0.0, TAU),
			"is_violet": (i % 3 == 0),
		})


func get_ceremony_audio_path() -> String:
	return SFX_V2_BREAKTHROUGH_PATH if ResourceLoader.exists(SFX_V2_BREAKTHROUGH_PATH) else ""


func _play_harmonic_chord(sfx: SfxSynth, new_ep: int) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	if sfx != null:
		sfx.play("victory", -7.5)
	if _chord_player == null:
		_chord_player = AudioStreamPlayer.new()
		_chord_player.bus = &"SFX"
		add_child(_chord_player)
	if ResourceLoader.exists(SFX_V2_BREAKTHROUGH_PATH):
		var st: AudioStream = ResourceLoader.load(SFX_V2_BREAKTHROUGH_PATH) as AudioStream
		if st != null:
			_chord_player.stream = st
			_chord_player.volume_db = -5.5
			_chord_player.play()
			return
	var wav: AudioStreamWAV = _synth_harmonic_chord(new_ep)
	_chord_player.stream = wav
	_chord_player.volume_db = -9.0
	_chord_player.play()


## Synthesizes a shimmering major-9th reverse-entropy breakthrough chord scaled by new_ep.
func _synth_harmonic_chord(new_ep: int) -> AudioStreamWAV:
	var rate: int = 22050
	var dur: float = 1.45
	var frames: int = int(rate * dur)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(frames * 2)
	var root_hz: float = 220.0 * pow(1.059463, float(clampi(new_ep - 5, 0, 7)))
	var ratios: Array[float] = [1.0, 1.25, 1.5, 1.875, 2.25]
	for i: int in range(frames):
		var t: float = float(i) / float(rate)
		var env: float = minf(1.0, t / 0.14) * exp(-t * 2.1)
		var sample: float = 0.0
		for ri: int in range(ratios.size()):
			var f: float = root_hz * ratios[ri]
			sample += sin(TAU * f * t + sin(t * 3.0) * 0.25) * (0.28 / float(ri + 1))
		var v: int = clampi(int(sample * env * 28000.0), -32767, 32767)
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	return wav


func _process(delta: float) -> void:
	if not _active or DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	_morph_t = minf(1.0, _morph_t + delta * 0.85)
	for p: Dictionary in _particles:
		var yn: float = float(p["y_norm"]) - float(p["speed"]) * delta
		if yn < -0.05:
			yn = 1.05
		p["y_norm"] = yn
	if _numeral_lbl != null:
		var pulse_col: Color = CommercialUiTheme.COL_GOLD_BRIGHT.lerp(CommercialUiTheme.COL_OVERCAP_VIOLET, 0.25 + 0.25 * sin(_anim_t * 3.8))
		_numeral_lbl.add_theme_color_override("font_color", Color.WHITE.lerp(pulse_col, 0.45))
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _active or not visible:
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and (ek.keycode == KEY_SPACE or ek.keycode == KEY_ENTER or ek.keycode == KEY_KP_ENTER or ek.keycode == KEY_ESCAPE):
			complete_immediately()
			get_viewport().set_input_as_handled()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var c: Vector2 = size * 0.5
	var core_c: Vector2 = Vector2(c.x, c.y - 34.0)

	# Deep obsidian-violet backdrop
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.032, 0.062, 0.94))

	# Radiant golden-violet reverse-entropy aura
	var pulse: float = 0.78 + 0.22 * sin(_anim_t * 3.2)
	var base_r: float = minf(w, h) * 0.40
	draw_circle(core_c, base_r * 1.12, Color(0.36, 0.14, 0.62, 0.18 * pulse))
	draw_circle(core_c, base_r * 0.72, Color(0.95, 0.72, 0.26, 0.15 * pulse))

	# Painted core texture if Wave 2 Art Track merged it
	if _core_tex != null:
		var t_sz: float = minf(w, h) * 0.56
		draw_texture_rect(_core_tex, Rect2(core_c - Vector2(t_sz * 0.5, t_sz * 0.5), Vector2(t_sz, t_sz)), false, Color(1.0, 1.0, 1.0, 0.72 * pulse))

	# Rotating golden-violet astrolabe breakthrough rings
	draw_arc(core_c, base_r * 0.96, _anim_t * 0.42, _anim_t * 0.42 + TAU * 0.82, 64, Color(CommercialUiTheme.COL_OVERCAP_VIOLET.r, CommercialUiTheme.COL_OVERCAP_VIOLET.g, CommercialUiTheme.COL_OVERCAP_VIOLET.b, 0.48), 2.4, true)
	draw_arc(core_c, base_r * 0.74, -_anim_t * 0.68, -_anim_t * 0.68 + TAU * 0.74, 56, Color(CommercialUiTheme.COL_GOLD_CORE.r, CommercialUiTheme.COL_GOLD_CORE.g, CommercialUiTheme.COL_GOLD_CORE.b, 0.62), 2.8, true)
	draw_arc(core_c, base_r * 0.50, _anim_t * 1.15, _anim_t * 1.15 + TAU * 0.66, 40, Color(CommercialUiTheme.COL_CYAN_HOLO.r, CommercialUiTheme.COL_CYAN_HOLO.g, CommercialUiTheme.COL_CYAN_HOLO.b, 0.52), 2.0, true)

	# Radial breakthrough rays
	for ri: int in range(12):
		var a: float = float(ri) * TAU / 12.0 + _anim_t * 0.18
		var p0: Vector2 = core_c + Vector2(cos(a), sin(a)) * (base_r * 0.52)
		var p1: Vector2 = core_c + Vector2(cos(a), sin(a)) * (base_r * (1.02 + 0.08 * sin(_anim_t * 4.0 + float(ri))))
		draw_line(p0, p1, Color(CommercialUiTheme.COL_GOLD_BRIGHT.r, CommercialUiTheme.COL_GOLD_BRIGHT.g, CommercialUiTheme.COL_GOLD_BRIGHT.b, 0.24), 1.8, true)

	# Ascending golden & violet particles
	for p: Dictionary in _particles:
		var px: float = float(p["x_norm"]) * w + sin(_anim_t * 2.1 + float(p["phase"])) * 14.0
		var py: float = float(p["y_norm"]) * h
		var pr: float = float(p["radius"])
		var pcol: Color = CommercialUiTheme.COL_OVERCAP_VIOLET if bool(p["is_violet"]) else CommercialUiTheme.COL_GOLD_BRIGHT
		draw_circle(Vector2(px, py), pr, Color(pcol.r, pcol.g, pcol.b, 0.58))
		draw_circle(Vector2(px, py), pr * 0.45, Color(1.0, 1.0, 1.0, 0.80))
