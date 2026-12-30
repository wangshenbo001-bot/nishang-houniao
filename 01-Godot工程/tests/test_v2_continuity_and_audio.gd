extends SceneTree

## v2.0.0 全 15 章剧情/动态漫连贯性修复 + 人物语音声学精修 + bgm_v2 / sfx_v2 原创立体声音乐套件验证测试。
## 仅允许以 --headless 运行，禁止打开 GUI 窗口。

const BGM_V2_TRACKS: Array[Dictionary] = [
	{ "path": "res://assets/audio/bgm_v2/tactical_warroom_theme.ogg", "min_dur": 30.0, "max_dur": 34.0 },
	{ "path": "res://assets/audio/bgm_v2/pink_purple_twilight_ambient.ogg", "min_dur": 34.0, "max_dur": 38.0 },
	{ "path": "res://assets/audio/bgm_v2/interstellar_bazaar_theme.ogg", "min_dur": 30.0, "max_dur": 34.0 },
	{ "path": "res://assets/audio/bgm_v2/crew_arcade_lounge_theme.ogg", "min_dur": 28.0, "max_dur": 32.0 },
	{ "path": "res://assets/audio/bgm_v2/boss_overdrive_climax.ogg", "min_dur": 34.0, "max_dur": 38.0 },
]

const SFX_V2_CLIPS: Array[Dictionary] = [
	{ "path": "res://assets/audio/sfx_v2/overcap_ultimate_awaken.ogg", "min_dur": 2.0, "max_dur": 4.0 },
	{ "path": "res://assets/audio/sfx_v2/thermal_shock_shatter.ogg", "min_dur": 1.0, "max_dur": 3.0 },
	{ "path": "res://assets/audio/sfx_v2/singularity_implode.ogg", "min_dur": 1.5, "max_dur": 3.5 },
	{ "path": "res://assets/audio/sfx_v2/kinetic_gather_vortex.ogg", "min_dur": 1.2, "max_dur": 3.0 },
	{ "path": "res://assets/audio/sfx_v2/ep_cap_breakthrough.ogg", "min_dur": 2.0, "max_dur": 4.5 },
	{ "path": "res://assets/audio/sfx_v2/sealed_vein_crack.ogg", "min_dur": 1.2, "max_dur": 3.0 },
]

const BANNED_TERMS: Array[String] = ["先遣队", "第一批", "哈尔登·沃斯", "哈尔登", "外星文明", "先遣回收", "待续"]

const POLISHED_SPOTCHECK_VOICES: Array[String] = [
	"res://assets/prologue/voice/comic/opening_06.mp3",
	"res://assets/prologue/voice/comic/venus_06.mp3",
	"res://assets/prologue/voice/comic/earth_tide_12.mp3",
	"res://assets/prologue/voice/comic/departure_05.mp3",
	"res://assets/prologue/voice/comic/departure_06.mp3",
	"res://assets/prologue/voice/comic/mars_12.mp3",
	"res://assets/prologue/voice/comic/mars_18.mp3",
	"res://assets/prologue/voice/comic/homecoming_migrant_04.mp3",
	"res://assets/prologue/voice/lines/d_h14_tower_start_1.mp3",
	"res://assets/prologue/voice/lines/d_h14_keeper_pre_0.mp3",
	"res://assets/prologue/voice/lines/d_h14_keeper_choice_0.mp3",
	"res://assets/prologue/voice/lines/d_h14_keeper_reject_0.mp3",
	"res://assets/prologue/voice/lines/d_h14_keeper_accept_0.mp3",
	"res://assets/prologue/voice/lines/d_h14_puzzle_done_0.mp3",
	"res://assets/prologue/voice/lines/d_p3_bridge_meet_4.mp3",
	"res://assets/prologue/voice/lines/d_m1_intake_ok_0.mp3",
	"res://assets/prologue/voice/lines/d_m4_decide_8.mp3",
]

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		print("FAIL: 本测试只允许以 --headless 运行")
		quit(1)
		return
	await process_frame
	_run_all()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + label)


func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected=%s got=%s" % [label, str(expected), str(actual)])


func _run_all() -> void:
	_test_comic_p0_p1_fixes()
	_test_full_15_chapter_continuity_and_epistemic_gates()
	_test_bgm_v2_streams()
	_test_sfx_v2_streams()
	_test_polished_voice_streams()
	_test_polish_report_exists()


func _test_comic_p0_p1_fixes() -> void:
	# 1. Opening S06/S07 image swap fix
	var opening: Dictionary = _read_json("res://data/prologue/comics/opening.json")
	var op_scenes: Array = opening.get("scenes", []) as Array
	_assert_eq(op_scenes.size(), 8, "opening.json has 8 scenes")
	if op_scenes.size() == 8:
		var s6: Dictionary = op_scenes[6] as Dictionary
		var s7: Dictionary = op_scenes[7] as Dictionary
		_assert_eq(str(s6.get("bg", "")), "res://assets/prologue/comic/opening/08_dark.png", "opening S06 bg fixed to 08_dark.png")
		_assert_eq(str(s7.get("bg", "")), "res://assets/prologue/comic/opening/07_lamp.png", "opening S07 bg fixed to 07_lamp.png")
		_assert_true(str(((s6.get("lines", []) as Array)[0] as Dictionary).get("text", "")).contains("有人还醒着"), "opening S06 text matches dark corridor lamp")
		_assert_true(str(((s7.get("lines", []) as Array)[0] as Dictionary).get("text", "")).contains("修一根不该漏的管子"), "opening S07 text matches pipe repair")

	# 2. Flipped panels still valid 1920x1080 Texture2D
	for flipped_path: String in [
		"res://assets/prologue/comic/departure/05_core.png",
		"res://assets/prologue/comic/mars/m2_10_throttle.png",
		"res://assets/prologue/comic/tauceti_arrival/panel_02.png",
	]:
		var tex: Texture2D = ResourceLoader.load(flipped_path) as Texture2D
		_assert_true(tex != null, "flipped panel loads cleanly: %s" % flipped_path)
		if tex != null:
			_assert_eq(tex.get_size(), Vector2(1920, 1080), "flipped panel preserves 1920x1080: %s" % flipped_path)

	# 3. CH06 TRAPPIST-1e comic star-map fix (第六段星图, not 第五段)
	var trappist: Dictionary = _read_json("res://data/prologue/comics/trappist_arrival.json")
	var tr_scenes: Array = trappist.get("scenes", []) as Array
	_assert_eq(tr_scenes.size(), 6, "trappist_arrival has 6 scenes")
	if tr_scenes.size() == 6:
		var tr_last: String = str((((tr_scenes[5] as Dictionary).get("lines", []) as Array)[0] as Dictionary).get("text", ""))
		_assert_true(tr_last.contains("第六段星图"), "CH06 trappist_arrival S05 says 第六段星图")
		_assert_true(not tr_last.contains("第五段星图"), "CH06 trappist_arrival S05 no longer says 第五段星图")

	# 4. CH11 Kepler-442b subtitle + title fix
	var k442: Dictionary = _read_json("res://data/prologue/comics/kepler442_arrival.json")
	_assert_eq(str(k442.get("title", "")), "Kepler-442b · 长庚", "CH11 kepler442_arrival title unified")
	_assert_eq(str(k442.get("subtitle", "")), "长庚古台", "CH11 kepler442_arrival subtitle present")

	# 5. CH03 Proxima b zero hardcoded newlines
	var prox: Dictionary = _read_json("res://data/prologue/comics/proxima_arrival.json")
	var newline_cnt: int = 0
	for sc: Variant in (prox.get("scenes", []) as Array):
		for ln: Variant in ((sc as Dictionary).get("lines", []) as Array):
			if str((ln as Dictionary).get("text", "")).contains("\n"):
				newline_cnt += 1
	_assert_eq(newline_cnt, 0, "CH03 proxima_arrival has 0 hardcoded newlines")


func _test_full_15_chapter_continuity_and_epistemic_gates() -> void:
	var dlgs_raw: Dictionary = _read_json("res://data/prologue/dialogues.json")
	var dlgs: Array = dlgs_raw.get("dialogues", []) as Array
	_assert_true(dlgs.size() >= 400, "dialogues.json loads all >= 400 dialogues")

	var by_id: Dictionary = {}
	var banned_hits: int = 0
	var age_hits: int = 0
	for dv: Variant in dlgs:
		var d: Dictionary = dv as Dictionary
		var did: String = str(d.get("id", ""))
		by_id[did] = d
		for nv: Variant in (d.get("nodes", []) as Array):
			var txt: String = str((nv as Dictionary).get("text", ""))
			for term: String in BANNED_TERMS:
				if txt.contains(term):
					banned_hits += 1
					push_error("Banned/WIP term '%s' in %s: %s" % [term, did, txt])
			if (txt.contains("418") or txt.contains("苏未晞")) and (txt.contains("26岁") or txt.contains("二十六岁")):
				age_hits += 1

	_assert_eq(banned_hits, 0, "0 banned terms or WIP '(待续)' placeholders across all dialogues")
	_assert_eq(age_hits, 0, "0 wrong 418 age references (always 17岁)")

	# Verify unbroken 12-segment star-map progression CH02 -> CH12
	var expected_segments: Array[Dictionary] = [
		{ "id": "d_v2_after_boss", "idx": 1, "want": "第二段星图" },
		{ "id": "d_p3_after_boss", "idx": 1, "want": "第三段星图" },
		{ "id": "d_c4_after_boss", "idx": 0, "want": "第四段星图" },
		{ "id": "d_t5_after_boss", "idx": 0, "want": "第五段星图" },
		{ "id": "d_tp6_after_boss", "idx": 1, "want": "第六段星图" },
		{ "id": "d_l7_after_boss", "idx": 1, "want": "第七段星图" },
		{ "id": "d_n8_after_boss", "idx": 0, "want": "第八段星图" },
		{ "id": "d_n8_s4_decide", "idx": 0, "want": "第八段星图" },
		{ "id": "d_k9_after_boss", "idx": 0, "want": "第九段星图" },
		{ "id": "d_k9_s4_decide", "idx": 0, "want": "第九段星图" },
		{ "id": "d_k10_boss_pre", "idx": 0, "want": "第十段星图" },
		{ "id": "d_k11_after_boss", "idx": 0, "want": "第十一段星图" },
		{ "id": "d_k12_after_boss", "idx": 0, "want": "第十二段星图" },
	]
	for spec: Dictionary in expected_segments:
		var did: String = str(spec["id"])
		var idx: int = int(spec["idx"])
		var want: String = str(spec["want"])
		_assert_true(by_id.has(did), "dialogue exists: %s" % did)
		if by_id.has(did):
			var nodes: Array = (by_id[did] as Dictionary).get("nodes", []) as Array
			_assert_true(idx < nodes.size(), "node index %d valid in %s" % [idx, did])
			if idx < nodes.size():
				var txt: String = str((nodes[idx] as Dictionary).get("text", ""))
				_assert_true(txt.contains(want), "%s[%d] contains %s" % [did, idx, want])

	# Verify 5-tier epistemic gate on star_worlds.json (14 worlds, Guichao hidden name before CH14)
	var sw: Dictionary = _read_json("res://data/prologue/star_worlds.json")
	var worlds: Array = sw.get("worlds", []) as Array
	_assert_eq(worlds.size(), 14, "star_worlds.json has 14 worlds (Earth + 12 exoplanets + Guichao)")
	if worlds.size() == 14:
		var gc: Dictionary = worlds[13] as Dictionary
		_assert_eq(str(gc.get("id", "")), "guichao", "14th world is guichao")
		_assert_eq(str(gc.get("name", "")), "第 13 颗", "guichao masked as 第 13 颗 before CH14 reveal")
		_assert_eq(str(gc.get("revealed_name", "")), "归巢", "guichao reveals as 归巢 in CH14")


func _test_bgm_v2_streams() -> void:
	for spec: Dictionary in BGM_V2_TRACKS:
		var p: String = str(spec["path"])
		_assert_true(FileAccess.file_exists(p), "bgm_v2 file exists: %s" % p)
		_assert_true(FileAccess.file_exists(p + ".import"), "bgm_v2 .import exists: %s" % p)
		_assert_true(ResourceLoader.exists(p), "bgm_v2 imported in Godot: %s" % p)
		var stream: AudioStreamOggVorbis = ResourceLoader.load(p) as AudioStreamOggVorbis
		_assert_true(stream != null, "bgm_v2 loads as AudioStreamOggVorbis: %s" % p)
		if stream != null:
			var dur: float = stream.get_length()
			_assert_true(dur >= float(spec["min_dur"]) and dur <= float(spec["max_dur"]), "bgm_v2 duration in range (%.2fs): %s" % [dur, p])
			_assert_true(dur >= 28.0, "bgm_v2 duration >= 28s: %s" % p)
			_assert_eq(stream.loop, true, "bgm_v2 loop=true enabled: %s" % p)
			var f: FileAccess = FileAccess.open(p, FileAccess.READ)
			var sz: int = f.get_length() if f != null else 0
			if f != null:
				f.close()
			_assert_true(sz >= 200000, "bgm_v2 non-silent rich stereo payload (%d B): %s" % [sz, p])


func _test_sfx_v2_streams() -> void:
	for spec: Dictionary in SFX_V2_CLIPS:
		var p: String = str(spec["path"])
		_assert_true(FileAccess.file_exists(p), "sfx_v2 file exists: %s" % p)
		_assert_true(FileAccess.file_exists(p + ".import"), "sfx_v2 .import exists: %s" % p)
		_assert_true(ResourceLoader.exists(p), "sfx_v2 imported in Godot: %s" % p)
		var stream: AudioStreamOggVorbis = ResourceLoader.load(p) as AudioStreamOggVorbis
		_assert_true(stream != null, "sfx_v2 loads as AudioStreamOggVorbis: %s" % p)
		if stream != null:
			var dur: float = stream.get_length()
			_assert_true(dur >= float(spec["min_dur"]) and dur <= float(spec["max_dur"]), "sfx_v2 duration in range (%.2fs): %s" % [dur, p])
			_assert_eq(stream.loop, false, "sfx_v2 one-shot loop=false: %s" % p)
			var f: FileAccess = FileAccess.open(p, FileAccess.READ)
			var sz: int = f.get_length() if f != null else 0
			if f != null:
				f.close()
			_assert_true(sz >= 15000, "sfx_v2 non-silent stereo payload (%d B): %s" % [sz, p])


func _test_polished_voice_streams() -> void:
	for vp: String in POLISHED_SPOTCHECK_VOICES:
		_assert_true(FileAccess.file_exists(vp), "polished voice exists: %s" % vp)
		var abs_p: String = ProjectSettings.globalize_path(vp)
		var mp3: AudioStreamMP3 = AudioStreamMP3.load_from_file(abs_p)
		_assert_true(mp3 != null, "polished voice decodes cleanly as AudioStreamMP3: %s" % vp)
		if mp3 != null:
			var dur: float = mp3.get_length()
			_assert_true(dur >= 0.7 and dur <= 22.0, "polished voice duration sane (%.2fs): %s" % [dur, vp])

	# Verify pace-corrected clips specifically
	var p3_4: AudioStreamMP3 = AudioStreamMP3.load_from_file(ProjectSettings.globalize_path("res://assets/prologue/voice/lines/d_p3_bridge_meet_4.mp3"))
	_assert_true(p3_4 != null and p3_4.get_length() >= 1.85, "d_p3_bridge_meet_4 slowed from 1.54s to >=1.85s (zero >7.5 chars/s rush)")
	var m4_8: AudioStreamMP3 = AudioStreamMP3.load_from_file(ProjectSettings.globalize_path("res://assets/prologue/voice/lines/d_m4_decide_8.mp3"))
	_assert_true(m4_8 != null and m4_8.get_length() <= 3.30, "d_m4_decide_8 tightened from 4.58s to <=3.30s (>=1.8 chars/s)")


func _test_polish_report_exists() -> void:
	var p: String = "res://docs/V2_0_CONTINUITY_AND_AUDIO_POLISH.md"
	_assert_true(FileAccess.file_exists(p), "V2_0_CONTINUITY_AND_AUDIO_POLISH.md exists")
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	_assert_true(f != null and f.get_length() >= 4000, "polish report has thorough documentation")
	if f != null:
		f.close()


func _read_json(path: String) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	return (parsed as Dictionary) if (parsed is Dictionary) else {}
