extends SceneTree

## 动态漫播放器无头测试。
## 仅校验组件本身和三组数据的资源可用性；不要求旁白/配乐文件已生成。
## headless 下组件会跳过音频并按极短时间推进，所以测试不会等待真实语音时长。

const DATA_SPECS: Array[Dictionary] = [
	{
		"path": "res://data/prologue/comics/opening.json",
		"id": "opening",
		"scenes": 8,
		"lines": 8,
	},
	{
		"path": "res://data/prologue/comics/departure.json",
		"id": "departure",
		"scenes": 8,
		"lines": 8,
	},
	{
		"path": "res://data/prologue/comics/mars_prelude.json",
		"id": "mars_prelude",
		"scenes": 18,
		"lines": 26,
	},
]
const PLAY_TIMEOUT_MS: int = 15000
const FAST_FINISH_LIMIT_MS: int = 3000
const EXPECTED_HINT: String = "点击 / 空格：继续"

var passed: int = 0
var failed: int = 0
var _finished_count: int = 0
var _player: PrologueComicPlayer = null


func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		print("FAIL: 本测试只允许以 --headless 运行，拒绝打开 GUI 窗口")
		print("Results: 0 passed, 1 failed")
		quit(1)
		return
	await process_frame
	await _run_all()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _on_player_finished() -> void:
	_finished_count += 1


func _asset_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + label)


func _asset_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func _run_all() -> void:
	var bus_count_before: int = AudioServer.bus_count
	var bus_names_before: Array[String] = []
	for i: int in range(bus_count_before):
		bus_names_before.append(str(AudioServer.get_bus_name(i)))
	var master_volume_before: float = AudioServer.get_bus_volume_db(0)

	_player = PrologueComicPlayer.new()
	_player.name = "PrologueComicPlayer"
	root.add_child(_player)
	await process_frame
	_player.finished.connect(_on_player_finished)
	await process_frame

	_test_ui_structure()
	_test_data_and_assets()
	await _test_play_all_data()
	await _test_stop_and_replay()
	_test_skip_current()
	_test_all_ch00_ch14_comics_advance_and_finish()
	_test_all_comics_subtitle_balanced_no_widow()
	_test_audio_bus_untouched(bus_count_before, bus_names_before, master_volume_before)
	await _test_all_comic_presets_route_to_target_scenes()

	_player.stop()
	_player.queue_free()
	_player = null
	await process_frame


func _test_ui_structure() -> void:
	_asset_true(_player is Control, "component is a Control")
	_asset_eq(_player.is_playing(), false, "component is idle after instantiate")
	_asset_true(_player.get_node_or_null("Backdrop") is ColorRect, "full-screen black backdrop exists")
	_asset_true(_player.get_node_or_null("BackgroundClip") is Control, "background clip exists")
	_asset_true(_player.get_node_or_null("BackgroundClip/BackgroundA") is TextureRect, "background A exists")
	_asset_true(_player.get_node_or_null("BackgroundClip/BackgroundB") is TextureRect, "background B exists")
	_asset_true(_player.get_node_or_null("SubtitleBand") is TextureRect, "subtitle band exists")
	var subtitle: Label = _player.get_node_or_null("SubtitleLabel") as Label
	_asset_true(subtitle != null, "subtitle label exists")
	if subtitle != null:
		_asset_true(subtitle.autowrap_mode != TextServer.AUTOWRAP_OFF, "subtitle label auto-wraps")
		_asset_eq(subtitle.horizontal_alignment, HORIZONTAL_ALIGNMENT_CENTER, "subtitle label centered")
		_asset_true(subtitle.get_theme_font_size("font_size") >= 20, "subtitle font is readable")
	_asset_true(_player.get_node_or_null("ChapterTitleBox") is VBoxContainer, "title box exists")
	_asset_true(_player.get_node_or_null("ChapterTitleBox/ChapterTitle") is Label, "title label exists")
	_asset_true(_player.get_node_or_null("ChapterTitleBox/ChapterSubtitle") is Label, "subtitle tag label exists")
	var hint: Label = _player.get_node_or_null("ContinueHint") as Label
	_asset_true(hint != null, "continue hint exists")
	if hint != null:
		_asset_eq(hint.text, EXPECTED_HINT, "continue hint text")
		_asset_true(hint.anchor_left > 0.5, "continue hint sits on the right")
	_asset_true(_player.get_node_or_null("VoicePlayer") is AudioStreamPlayer, "voice player exists")
	_asset_true(_player.get_node_or_null("BgmPlayer") is AudioStreamPlayer, "bgm player exists")
	_asset_true(_player.mouse_filter == Control.MOUSE_FILTER_STOP, "component blocks click-through while visible")
	_asset_true(_player.size.x > 0.0 and _player.size.y > 0.0, "component fills the viewport rectangle")
	_asset_eq(_player.visible, false, "component starts hidden until play_data")


func _test_data_and_assets() -> void:
	for spec: Dictionary in DATA_SPECS:
		var path: String = str(spec["path"])
		var data: Dictionary = _read_json(path)
		_asset_true(not data.is_empty(), "JSON readable: %s" % path)
		if data.is_empty():
			continue
		_asset_eq(str(data.get("id", "")), str(spec["id"]), "JSON id: %s" % path)
		_asset_true(str(data.get("title", "")) != "", "JSON title non-empty: %s" % path)
		_asset_true(str(data.get("subtitle", "")) != "", "JSON subtitle non-empty: %s" % path)
		var bm_path: String = str(data.get("bm", ""))
		_asset_true(bm_path.begins_with("res://assets/audio/"), "bm path is a res:// audio path: %s" % path)
		_asset_true(FileAccess.file_exists(bm_path), "bm file exists: %s" % bm_path)
		_asset_eq(bm_path, "res://assets/audio/bgm/main_bgm.ogg", "comic uses the aggressive main_bgm: %s" % path)

		var scenes_value: Variant = data.get("scenes", [])
		_asset_true(scenes_value is Array, "scenes is an array: %s" % path)
		if not (scenes_value is Array):
			continue
		var scenes: Array = scenes_value as Array
		_asset_eq(scenes.size(), int(spec["scenes"]), "scene count: %s" % path)
		var line_total: int = 0
		var seen_bg: Dictionary = {}
		for scene_value: Variant in scenes:
			if not (scene_value is Dictionary):
				continue
			var scene: Dictionary = scene_value as Dictionary
			var bg_path: String = str(scene.get("bg", ""))
			_asset_true(bg_path.begins_with("res://assets/prologue/comic/"), "bg path prefix: %s" % bg_path)
			_asset_true(FileAccess.file_exists(bg_path), "bg file exists: %s" % bg_path)
			_asset_true(ResourceLoader.exists(bg_path), "bg imported: %s" % bg_path)
			seen_bg[bg_path] = true
			var texture: Texture2D = ResourceLoader.load(bg_path) as Texture2D
			_asset_true(texture != null, "bg loads as Texture2D: %s" % bg_path)
			if texture != null:
				var tex_size: Vector2 = texture.get_size()
				var aspect: float = tex_size.x / maxf(tex_size.y, 1.0)
				_asset_true(absf(aspect - 16.0 / 9.0) < 0.02, "bg is 16:9 (%.3f): %s" % [aspect, bg_path])
				_asset_true(maxf(tex_size.x, tex_size.y) <= 2048.0, "bg longest edge <= 2048: %s" % bg_path)
				_asset_true(tex_size.x >= 1280.0, "bg has usable resolution: %s" % bg_path)

			var lines_value: Variant = scene.get("lines", [])
			_asset_true(lines_value is Array, "lines is an array: %s" % bg_path)
			if not (lines_value is Array):
				continue
			var lines: Array = lines_value as Array
			_asset_true(lines.size() >= 1, "scene has at least one line: %s" % bg_path)
			line_total += lines.size()
			for line_value: Variant in lines:
				if not (line_value is Dictionary):
					continue
				var line: Dictionary = line_value as Dictionary
				_asset_true(str(line.get("text", "")) != "", "line text non-empty: %s" % bg_path)
				var hold_v: float = float(line.get("hold", -1.0))
				_asset_true(hold_v >= 0.05, "line hold >= 0.05s: %s" % bg_path)
				_asset_true(hold_v <= 1.2, "line hold <= 1.2s (voice-led pacing): %s" % bg_path)
				var voice_path: String = str(line.get("voice", ""))
				_asset_true(voice_path.begins_with("res://assets/prologue/voice/comic/"), "voice path prefix: %s" % voice_path)
				_asset_true(voice_path.ends_with(".mp3"), "voice is mp3 (may not exist yet): %s" % voice_path)
		_asset_eq(seen_bg.size(), int(spec["scenes"]), "every scene has its own background: %s" % path)
		_asset_eq(line_total, int(spec["lines"]), "line count: %s" % path)


func _test_play_all_data() -> void:
	for spec: Dictionary in DATA_SPECS:
		var path: String = str(spec["path"])
		var data: Dictionary = _read_json(path)
		var before: int = _finished_count
		var started_at: int = Time.get_ticks_msec()
		_player.play_data(path)
		_asset_true(_player.is_playing(), "is_playing right after play_data: %s" % path)
		_asset_true(_player.visible, "player visible after play_data: %s" % path)
		_asset_eq((_player.get_node("ChapterTitleBox/ChapterTitle") as Label).text, str(data.get("title", "")), "title shown: %s" % path)
		_asset_eq((_player.get_node("ChapterTitleBox/ChapterSubtitle") as Label).text, str(data.get("subtitle", "")), "subtitle tag shown: %s" % path)
		_asset_eq((_player.get_node("SubtitleLabel") as Label).text, _first_line_text(data), "first line shown: %s" % path)
		_asset_true(_has_background_texture(), "first background texture applied: %s" % path)
		var voice_player: AudioStreamPlayer = _player.get_node("VoicePlayer") as AudioStreamPlayer
		var bgm_player: AudioStreamPlayer = _player.get_node("BgmPlayer") as AudioStreamPlayer
		_asset_true(voice_player.stream == null and bgm_player.stream == null, "headless skips audio loading: %s" % path)

		var finished: bool = await _wait_until_finished(before, PLAY_TIMEOUT_MS)
		var elapsed: int = Time.get_ticks_msec() - started_at
		_asset_true(finished, "finished emitted within timeout: %s" % path)
		_asset_true(elapsed < FAST_FINISH_LIMIT_MS, "headless finish is fast (%d ms): %s" % [elapsed, path])
		_asset_eq(_finished_count, before + 1, "finished emitted exactly once: %s" % path)
		_asset_eq(_player.is_playing(), false, "not playing after finished: %s" % path)
		_asset_true(voice_player.stream == null and bgm_player.stream == null, "audio released after finish: %s" % path)


func _test_stop_and_replay() -> void:
	var path: String = str(DATA_SPECS[0]["path"])
	var before: int = _finished_count
	_player.play_data(path)
	_asset_eq(_player.is_playing(), true, "playing before stop")
	await process_frame
	_asset_eq(_player.is_playing(), true, "still playing after one headless frame")
	var voice_player: AudioStreamPlayer = _player.get_node("VoicePlayer") as AudioStreamPlayer
	var bgm_player: AudioStreamPlayer = _player.get_node("BgmPlayer") as AudioStreamPlayer
	_player.stop()
	_asset_eq(_player.is_playing(), false, "stop() clears is_playing")
	_asset_eq(_finished_count, before, "stop() must not emit finished")
	_asset_true(voice_player.stream == null and bgm_player.stream == null, "stop() releases audio streams")
	_asset_true(not voice_player.playing and not bgm_player.playing, "stop() stops audio players")
	_asset_eq((_player.get_node("SubtitleLabel") as Label).text, "", "stop() clears subtitle text")
	await process_frame
	_asset_eq(_finished_count, before, "no delayed finished after stop")
	_asset_eq(_player.is_playing(), false, "stays stopped after a frame")

	# 停止后重复播放同一份数据，必须还能完整播完。
	_player.play_data(path)
	_asset_eq(_player.is_playing(), true, "replay after stop starts")
	var replay_finished: bool = await _wait_until_finished(before, PLAY_TIMEOUT_MS)
	_asset_true(replay_finished, "replay after stop finishes")
	_asset_eq(_finished_count, before + 1, "replay emits finished once")
	_asset_eq(_player.is_playing(), false, "replay finishes cleanly")

	# 播完后再补一次 stop 应安全幂等，并且不重复发 finished。
	var after: int = _finished_count
	_player.stop()
	_asset_eq(_finished_count, after, "stop() after natural finish emits no finished")
	await process_frame
	_asset_eq(_finished_count, after, "no delayed finished after stop post-finish")


func _test_skip_current() -> void:
	var spec: Dictionary = DATA_SPECS[0]
	var path: String = str(spec["path"])
	var before: int = _finished_count
	_player.play_data(path)
	var guard: int = 0
	var total_lines: int = int(spec["lines"])
	while _player.is_playing() and guard < total_lines * 4:
		_player.skip_current()
		guard += 1
	_asset_eq(_player.is_playing(), false, "skip_current drains all lines")
	_asset_eq(guard, total_lines, "one skip advances one line")
	_asset_eq(_finished_count, before + 1, "skip path emits finished once")
	_asset_eq(_player.get_node("ContinueHint").visible, false, "continue hint hidden after finish")


const ALL_CH00_CH14_COMICS: Array[String] = [
	"res://data/prologue/comics/opening.json",
	"res://data/prologue/comics/departure.json",
	"res://data/prologue/comics/mars_prelude.json",
	"res://data/prologue/comics/venus_arrival.json",
	"res://data/prologue/comics/proxima_arrival.json",
	"res://data/prologue/comics/tauceti_arrival.json",
	"res://data/prologue/comics/teegarden_arrival.json",
	"res://data/prologue/comics/trappist_arrival.json",
	"res://data/prologue/comics/lhs1140_six_failures.json",
	"res://data/prologue/comics/toi700_arrival.json",
	"res://data/prologue/comics/k218b_split.json",
	"res://data/prologue/comics/kepler186_arrival.json",
	"res://data/prologue/comics/kepler442_arrival.json",
	"res://data/prologue/comics/k452_truth.json",
	"res://data/prologue/comics/earth_tide.json",
	"res://data/prologue/comics/homecoming_migrant.json",
]

const COMIC_PRESET_TARGETS: Array[Dictionary] = [
	{ "preset": "venus_comic", "area": "venus_cloud" },
	{ "preset": "proxima_comic", "area": "proxima_term" },
	{ "preset": "tauceti_comic", "area": "tauceti_ring" },
	{ "preset": "teegarden_comic", "area": "teegarden_hot" },
	{ "preset": "trappist_comic", "area": "trappist_plain" },
	{ "preset": "lhs1140_comic", "area": "lhs_mine" },
	{ "preset": "toi700_comic", "area": "toi700_night" },
	{ "preset": "k218b_comic", "area": "k218b_lab" },
	{ "preset": "kepler186_comic", "area": "k186_coast" },
	{ "preset": "kepler442_comic", "area": "k442_plateau" },
	{ "preset": "kepler452_comic", "area": "k452_well" },
	{ "preset": "earth_comic", "area": "earth_receiver" },
	{ "preset": "homecoming_comic", "area": "home_tower" },
]


func _test_all_ch00_ch14_comics_advance_and_finish() -> void:
	_asset_eq(ALL_CH00_CH14_COMICS.size(), 16, "ALL_CH00_CH14_COMICS covers all 16 comics across CH00-CH14")
	for path: String in ALL_CH00_CH14_COMICS:
		var data: Dictionary = _read_json(path)
		_asset_true(not data.is_empty(), "CH00-CH14 comic JSON readable: %s" % path)
		if data.is_empty():
			continue
		var total_lines: int = 0
		for sc_v: Variant in (data.get("scenes", []) as Array):
			if sc_v is Dictionary:
				var sc_d: Dictionary = sc_v as Dictionary
				var bg_p: String = str(sc_d.get("bg", ""))
				_asset_true(bg_p != "" and ResourceLoader.exists(bg_p), "CH00-CH14 comic panel real art exists: %s" % bg_p)
				_asset_eq(sc_d.has("bg_fallback"), false, "CH00-CH14 comic panel has zero bg_fallback: %s" % bg_p)
				total_lines += (sc_d.get("lines", []) as Array).size()
		_asset_true(total_lines >= 1, "CH00-CH14 comic has lines (%d): %s" % [total_lines, path])
		var before: int = _finished_count
		_player.play_data(path)
		_asset_true(_player.is_playing(), "CH00-CH14 comic starts playing: %s" % path)
		var steps: int = 0
		while _player.is_playing() and steps < total_lines + 8:
			_player.skip_current()
			steps += 1
		_asset_eq(steps, total_lines, "CH00-CH14 comic advances exactly %d lines to finish: %s" % [total_lines, path])
		_asset_eq(_player.is_playing(), false, "CH00-CH14 comic stops playing on final panel click: %s" % path)
		_asset_eq(_finished_count, before + 1, "CH00-CH14 comic emits finished exactly once: %s" % path)


func _test_all_comics_subtitle_balanced_no_widow() -> void:
	var font: Font = UiTheme.get_ui_font()
	_asset_true(font != null, "P2-2: UI font loads for comic subtitle wrap check")
	if font == null:
		return
	var line_size: int = 32
	var max_w: float = 1280.0 - clampf(1280.0 * 0.055, 24.0, 140.0) * 2.0 - 8.0
	var total_checked: int = 0
	var widow_failures: Array[String] = []
	var kinsoku_failures: Array[String] = []
	var width_failures: Array[String] = []
	var ch12_p6_ok: bool = false
	var ch13_p6_ok: bool = false

	for path: String in ALL_CH00_CH14_COMICS:
		var data: Dictionary = _read_json(path)
		var cid: String = str(data.get("id", path))
		for sc_v: Variant in (data.get("scenes", []) as Array):
			if not (sc_v is Dictionary):
				continue
			for ln_v: Variant in ((sc_v as Dictionary).get("lines", []) as Array):
				if not (ln_v is Dictionary):
					continue
				var raw: String = str((ln_v as Dictionary).get("text", ""))
				if raw == "":
					continue
				total_checked += 1
				var wrapped: String = PrologueComicPlayer.format_subtitle_text(raw, font, line_size, max_w)
				var raw_paras: PackedStringArray = raw.split("\n")
				var w_lines: PackedStringArray = wrapped.split("\n")
				for li: int in range(w_lines.size()):
					var wl: String = w_lines[li]
					if li >= 1 and wl != "" and UiTheme.CJK_NO_LINE_START.contains(wl[0]):
						kinsoku_failures.append("%s:'%s'" % [cid, wl.left(8)])
					var lw: float = font.get_string_size(wl, HORIZONTAL_ALIGNMENT_LEFT, -1, line_size).x
					if lw > max_w + 1.0:
						width_failures.append("%s(%.1f>%.1f)" % [cid, lw, max_w])
				# Only check auto-wrapped multi-line paragraphs (not intentional manual line breaks in raw JSON)
				if raw_paras.size() == 1 and w_lines.size() >= 2:
					var tail: String = w_lines[w_lines.size() - 1]
					var clean_n: int = UiTheme._line_clean_char_count(tail)
					if clean_n <= 2:
						widow_failures.append("%s(tail='%s')" % [cid, tail])
				if cid == "k452_truth" and raw.contains("是因为井吃不到它"):
					ch12_p6_ok = (w_lines.size() == 2 and UiTheme._line_clean_char_count(w_lines[1]) >= 4)
				if cid == "earth_tide" and raw.contains("倾泻进夜城街道"):
					ch13_p6_ok = (w_lines.size() == 2 and UiTheme._line_clean_char_count(w_lines[1]) >= 4)

	_asset_true(total_checked >= 100, "P2-2: audited all %d comic subtitle lines across 16 comics" % total_checked)
	_asset_true(ch12_p6_ok, "P2-2: CH12 Panel 6 (k452_truth) balances cleanly without 1-char '它。' widow")
	_asset_true(ch13_p6_ok, "P2-2: CH13 Panel 6 (earth_tide) balances cleanly without 1-char '道。' widow")
	_asset_eq(widow_failures.size(), 0, "P2-2: 0 comic subtitles end with 1-2 char CJK widow tail (%s)" % ", ".join(widow_failures))
	_asset_eq(kinsoku_failures.size(), 0, "P2-2: 0 comic subtitle lines start with forbidden kinsoku punct (%s)" % ", ".join(kinsoku_failures))
	_asset_eq(width_failures.size(), 0, "P2-2: 0 comic subtitle lines exceed 1280x720 safe width (%s)" % ", ".join(width_failures))


func _test_all_comic_presets_route_to_target_scenes() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	_asset_true(packed != null, "prologue_main.tscn loads for comic preset routing test")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for spec: Dictionary in COMIC_PRESET_TARGETS:
		var preset: String = str(spec["preset"])
		var expected_area: String = str(spec["area"])
		main_node.apply_stage_preset(preset)
		await process_frame
		_asset_true(main_node.comic_player != null and main_node.comic_player.is_playing(), "preset %s starts comic_player" % preset)
		var guard: int = 0
		while main_node.comic_player != null and main_node.comic_player.is_playing() and guard < 64:
			main_node.comic_player.skip_current()
			guard += 1
		# Allow coroutine continuation after `await comic_player.finished` to route into target scene
		for _f: int in range(4):
			await process_frame
		_asset_eq(main_node.comic_player.is_playing(), false, "preset %s finishes comic playback cleanly" % preset)
		_asset_eq(main_node.comic_player.visible, false, "preset %s hides comic_player after final panel" % preset)
		_asset_true(main_node.current_area != null, "preset %s loads a valid target area scene" % preset)
		_asset_eq(main_node.p_state.current_area, expected_area, "preset %s transitions to %s" % [preset, expected_area])

	main_node.queue_free()
	await process_frame


func _test_audio_bus_untouched(bus_count_before: int, bus_names_before: Array[String], master_volume_before: float) -> void:
	_asset_eq(AudioServer.bus_count, bus_count_before, "component does not add audio buses")
	for i: int in range(bus_count_before):
		_asset_eq(str(AudioServer.get_bus_name(i)), bus_names_before[i], "audio bus name unchanged: %s" % bus_names_before[i])
	_asset_true(is_equal_approx(AudioServer.get_bus_volume_db(0), master_volume_before), "Master bus volume unchanged")


func _wait_until_finished(before: int, timeout_ms: int) -> bool:
	var started_at: int = Time.get_ticks_msec()
	while _finished_count == before and Time.get_ticks_msec() - started_at < timeout_ms:
		await process_frame
	return _finished_count == before + 1 and _player != null and not _player.is_playing()


func _has_background_texture() -> bool:
	for rect_name: String in ["BackgroundA", "BackgroundB"]:
		var rect: TextureRect = _player.get_node_or_null("BackgroundClip/" + rect_name) as TextureRect
		if rect != null and rect.texture != null:
			return true
	return false


func _read_json(path: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var raw_text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _first_line_text(data: Dictionary) -> String:
	var scenes_value: Variant = data.get("scenes", [])
	if not (scenes_value is Array) or (scenes_value as Array).is_empty():
		return ""
	var first_scene_value: Variant = (scenes_value as Array)[0]
	if not (first_scene_value is Dictionary):
		return ""
	var lines_value: Variant = (first_scene_value as Dictionary).get("lines", [])
	if not (lines_value is Array) or (lines_value as Array).is_empty():
		return ""
	var first_line_value: Variant = (lines_value as Array)[0]
	if not (first_line_value is Dictionary):
		return ""
	return str((first_line_value as Dictionary).get("text", ""))
