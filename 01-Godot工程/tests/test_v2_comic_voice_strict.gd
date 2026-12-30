extends SceneTree

## v2.0.0 全 15 章动态漫语言、画面资源、CJK 平衡换行与音频完整性严格测试套件。
## 仅允许以 --headless 运行，不触发任何 GUI 窗口。

const ALL_COMICS: Array[Dictionary] = [
	{ "ch": 0, "path": "res://data/prologue/comics/opening.json", "min_scenes": 8, "min_lines": 8 },
	{ "ch": 0, "path": "res://data/prologue/comics/departure.json", "min_scenes": 8, "min_lines": 8 },
	{ "ch": 1, "path": "res://data/prologue/comics/mars_prelude.json", "min_scenes": 18, "min_lines": 26 },
	{ "ch": 2, "path": "res://data/prologue/comics/venus_arrival.json", "min_scenes": 6, "min_lines": 8 },
	{ "ch": 3, "path": "res://data/prologue/comics/proxima_arrival.json", "min_scenes": 6, "min_lines": 8 },
	{ "ch": 4, "path": "res://data/prologue/comics/tauceti_arrival.json", "min_scenes": 6, "min_lines": 6 },
	{ "ch": 5, "path": "res://data/prologue/comics/teegarden_arrival.json", "min_scenes": 6, "min_lines": 6 },
	{ "ch": 6, "path": "res://data/prologue/comics/trappist_arrival.json", "min_scenes": 6, "min_lines": 6 },
	{ "ch": 7, "path": "res://data/prologue/comics/lhs1140_six_failures.json", "min_scenes": 6, "min_lines": 8 },
	{ "ch": 8, "path": "res://data/prologue/comics/toi700_arrival.json", "min_scenes": 6, "min_lines": 6 },
	{ "ch": 9, "path": "res://data/prologue/comics/k218b_split.json", "min_scenes": 6, "min_lines": 8 },
	{ "ch": 10, "path": "res://data/prologue/comics/kepler186_arrival.json", "min_scenes": 6, "min_lines": 6 },
	{ "ch": 11, "path": "res://data/prologue/comics/kepler442_arrival.json", "min_scenes": 6, "min_lines": 6 },
	{ "ch": 12, "path": "res://data/prologue/comics/k452_truth.json", "min_scenes": 6, "min_lines": 12 },
	{ "ch": 13, "path": "res://data/prologue/comics/earth_tide.json", "min_scenes": 6, "min_lines": 12 },
	{ "ch": 14, "path": "res://data/prologue/comics/homecoming_migrant.json", "min_scenes": 6, "min_lines": 10 },
]

const BANNED_TERMS: Array[String] = ["先遣队", "第一批", "哈尔登·沃斯", "哈尔登", "外星文明", "先遣回收"]

const CORE_VOICE_IDS: Dictionary = {
	"417": "voc_548ttgz4v6pd",
	"418": "voc_rw3gy8k6ea72",
	"418（通讯器）": "voc_rw3gy8k6ea72",
	"旁白": "voc_dbcqe5r7ua5a",
	"系统": "voc_dbcqe5r7ua5a",
	"老陈": "voc_mvhtw9vnmsz8",
	"陈守义": "voc_mvhtw9vnmsz8",
	"老陈（通讯）": "voc_mvhtw9vnmsz8",
	"托马": "voc_fknycf4tmgsc",
	"伊内斯": "voc_gfnujayzu94r",
	"苗岚": "voc_vbgpgayg9rmb",
	"7": "voc_dmygncacknrm",
	"七": "voc_dmygncacknrm",
	"312": "voc_37rfhedn863n",
	"312（旧录音）": "voc_37rfhedn863n",
	"顾长明": "voc_37rfhedn863n",
	"凡恩": "voc_z62npu3sytxz",
	"凡恩（通讯器）": "voc_z62npu3sytxz",
	"林砚": "voc_mbxnyzdjwqv9",
	"井主": "voc_hbnv799kc7bz",
}

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		print("FAIL: 本测试只允许以 --headless 运行，拒绝打开 GUI 窗口")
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
	_test_audit_artifacts_present()
	var manifest: Dictionary = _read_json("res://data/prologue/voice_manifest.json")
	_assert_true(not manifest.is_empty(), "voice_manifest.json loads cleanly")
	var comic_vm_by_path: Dictionary = {}
	for ev: Variant in (manifest.get("comics", []) as Array):
		if ev is Dictionary:
			var ed: Dictionary = ev as Dictionary
			comic_vm_by_path[str(ed.get("path", ""))] = ed

	_test_all_15_chapter_comics(comic_vm_by_path)
	_test_core_voice_exclusivity_in_manifest(manifest)


func _test_audit_artifacts_present() -> void:
	_assert_true(FileAccess.file_exists("res://tools/audit_comics_and_voices.py"), "audit_comics_and_voices.py exists")
	_assert_true(FileAccess.file_exists("res://docs/V2_0_COMIC_VOICE_AUDIT_REPORT.md"), "V2_0_COMIC_VOICE_AUDIT_REPORT.md exists")
	var f: FileAccess = FileAccess.open("res://docs/V2_0_COMIC_VOICE_AUDIT_REPORT.md", FileAccess.READ)
	_assert_true(f != null and f.get_length() > 3000, "audit report has substantial content")
	if f != null:
		f.close()


func _test_all_15_chapter_comics(comic_vm_by_path: Dictionary) -> void:
	var font: Font = UiTheme.get_ui_font()
	_assert_true(font != null, "bundled NotoSansSC UI font loads for comic subtitle verification")

	var total_scenes: int = 0
	var total_lines: int = 0

	for spec: Dictionary in ALL_COMICS:
		var ch_num: int = int(spec["ch"])
		var path: String = str(spec["path"])
		var data: Dictionary = _read_json(path)
		_assert_true(not data.is_empty(), "comic JSON readable: %s" % path)
		if data.is_empty():
			continue

		var cid: String = str(data.get("id", ""))
		_assert_true(cid != "", "comic id non-empty: %s" % path)
		_assert_true(str(data.get("title", "")) != "", "comic title non-empty: %s" % path)
		var bm: String = str(data.get("bm", ""))
		if bm == "":
			bm = str(data.get("bgm", ""))
		if bm == "":
			bm = str(data.get("music", ""))
		_assert_true(bm != "" and FileAccess.file_exists(bm), "comic bgm exists (%s): %s" % [cid, bm])

		var scenes: Array = data.get("scenes", []) as Array
		_assert_true(scenes.size() >= int(spec["min_scenes"]), "scene count >= %d in %s" % [int(spec["min_scenes"]), cid])

		var ch_lines: int = 0
		for si: int in range(scenes.size()):
			var sc: Dictionary = scenes[si] as Dictionary
			total_scenes += 1

			# 1. Visual panel integrity
			var bg: String = str(sc.get("bg", ""))
			_assert_true(bg.begins_with("res://assets/prologue/comic/"), "bg path valid: %s" % bg)
			_assert_true(FileAccess.file_exists(bg), "bg PNG exists: %s" % bg)
			_assert_true(ResourceLoader.exists(bg), "bg imported in Godot: %s" % bg)
			_assert_eq(sc.has("bg_fallback"), false, "no bg_fallback residue: %s" % bg)
			var tex: Texture2D = ResourceLoader.load(bg) as Texture2D
			_assert_true(tex != null, "bg loads as Texture2D: %s" % bg)
			if tex != null:
				var sz: Vector2 = tex.get_size()
				var ratio: float = sz.x / maxf(sz.y, 1.0)
				_assert_true(absf(ratio - 16.0 / 9.0) < 0.03, "bg 16:9 aspect (%.3f): %s" % [ratio, bg])
				_assert_true(sz.x >= 1280.0 and maxf(sz.x, sz.y) <= 2048.0, "bg resolution in [1280,2048]: %s" % bg)

			# 2. Subtitle text + CJK wrap + audio sanity per line
			var lines: Array = sc.get("lines", []) as Array
			_assert_true(lines.size() >= 1, "scene has >= 1 line: %s S%d" % [cid, si])
			for li: int in range(lines.size()):
				var ln: Dictionary = lines[li] as Dictionary
				ch_lines += 1
				total_lines += 1
				var raw: String = str(ln.get("text", ""))
				_assert_true(raw.strip_edges() != "", "subtitle non-empty: %s S%d L%d" % [cid, si, li])

				# Banned old-draft terms & 418 age & epistemic gates
				for term: String in BANNED_TERMS:
					_assert_true(not raw.contains(term), "no banned term '%s' in %s S%d L%d" % [term, cid, si, li])
				if raw.contains("418") or raw.contains("苏未晞"):
					_assert_true(not raw.contains("26岁") and not raw.contains("二十六岁"), "no wrong 418 age in %s" % cid)
				if ch_num < 3:
					_assert_true(not raw.contains("林砚"), "no early Lin Yan leak in CH%02d" % ch_num)
				if ch_num < 12:
					_assert_true(not raw.contains("井主") and not raw.contains("天幕·牧者"), "no early Well Master leak in CH%02d" % ch_num)

				# Paired CJK quotes/brackets
				_assert_eq(raw.count("「"), raw.count("」"), "paired 「」 in %s S%d L%d" % [cid, si, li])
				_assert_eq(raw.count("（"), raw.count("）"), "paired （） in %s S%d L%d" % [cid, si, li])
				_assert_eq(raw.count("《"), raw.count("》"), "paired 《》 in %s S%d L%d" % [cid, si, li])

				# Balanced CJK kinsoku wrap check at 1280x720 AND 1920x1080
				if font != null:
					for vp: Vector2 in [Vector2(1280.0, 720.0), Vector2(1920.0, 1080.0)]:
						var mx: float = clampf(vp.x * 0.055, 24.0, 140.0)
						var lsz: int = int(clampf(roundf(vp.y * 0.044), 20.0, 64.0))
						var max_w: float = maxf(vp.x - mx * 2.0 - 8.0, 200.0)
						var wrapped: String = PrologueComicPlayer.format_subtitle_text(raw, font, lsz, max_w)
						var wlines: PackedStringArray = wrapped.split("\n")
						for wi: int in range(wlines.size()):
							var wl: String = wlines[wi]
							if wi >= 1 and wl != "":
								_assert_true(not UiTheme.CJK_NO_LINE_START.contains(wl[0]), "no kinsoku start punct in %s S%d L%d" % [cid, si, li])
							var wpx: float = font.get_string_size(wl, HORIZONTAL_ALIGNMENT_LEFT, -1, lsz).x
							_assert_true(wpx <= max_w + 1.5, "line fits viewport width %s in %s S%d L%d" % [str(vp), cid, si, li])
						if raw.split("\n").size() == 1 and wlines.size() >= 2:
							var tail_clean: int = UiTheme._line_clean_char_count(wlines[wlines.size() - 1])
							_assert_true(tail_clean >= 3, "no 1-2 char CJK widow tail at %s in %s S%d L%d" % [str(vp), cid, si, li])

				# Voice file existence, MP3 stream duration & speaking-rate sanity
				var vpath: String = str(ln.get("voice", ""))
				_assert_true(vpath.begins_with("res://assets/prologue/voice/comic/"), "voice path prefix: %s" % vpath)
				_assert_true(FileAccess.file_exists(vpath), "voice MP3 exists: %s" % vpath)
				var vf: FileAccess = FileAccess.open(vpath, FileAccess.READ)
				var vbytes: int = vf.get_length() if vf != null else 0
				if vf != null:
					vf.close()
				_assert_true(vbytes >= 4096, "voice MP3 non-trivial size (%d B): %s" % [vbytes, vpath])

				var abs_v: String = ProjectSettings.globalize_path(vpath)
				var mp3: AudioStreamMP3 = AudioStreamMP3.load_from_file(abs_v)
				_assert_true(mp3 != null, "voice MP3 decodes cleanly: %s" % vpath)
				if mp3 != null:
					var dur: float = mp3.get_length()
					_assert_true(dur >= 0.8 and dur <= 22.0, "voice duration sane (%.2fs): %s" % [dur, vpath])
					var nchars: int = _count_spoken_chars(raw)
					if nchars >= 6 and dur > 0.1:
						var cps: float = float(nchars) / dur
						_assert_true(cps >= 1.8 and cps <= 7.5, "voice pace sane (%.2f chars/s): %s" % [cps, vpath])

				# Manifest entry alignment
				_assert_true(comic_vm_by_path.has(vpath), "voice tracked in voice_manifest.json: %s" % vpath)
				if comic_vm_by_path.has(vpath):
					var entry: Dictionary = comic_vm_by_path[vpath] as Dictionary
					_assert_eq(str(entry.get("provider", "")), "breeze", "comic voice uses BreezeBlue: %s" % vpath)
					var spk: String = str(entry.get("speaker", ""))
					var vid: String = str(entry.get("breeze_voice_id", ""))
					_assert_true(vid != "", "comic voice has non-empty breeze_voice_id: %s" % vpath)
					if CORE_VOICE_IDS.has(spk):
						_assert_eq(vid, str(CORE_VOICE_IDS[spk]), "comic speaker %s uses exclusive voice_id: %s" % [spk, vpath])

		_assert_true(ch_lines >= int(spec["min_lines"]), "line count >= %d in %s" % [int(spec["min_lines"]), cid])

	_assert_eq(total_scenes, 112, "all 15 chapters contain 112 dynamic comic scenes")
	_assert_eq(total_lines, 144, "all 15 chapters contain 144 dynamic comic lines")


func _test_core_voice_exclusivity_in_manifest(manifest: Dictionary) -> void:
	for sec: String in ["comics", "dialogues", "battle", "banks"]:
		var arr: Array = manifest.get(sec, []) as Array
		for ev: Variant in arr:
			if not (ev is Dictionary):
				continue
			var e: Dictionary = ev as Dictionary
			var spk: String = str(e.get("speaker", ""))
			if not CORE_VOICE_IDS.has(spk):
				continue
			var prov: String = str(e.get("provider", ""))
			var vid: String = str(e.get("breeze_voice_id", ""))
			_assert_eq(prov, "breeze", "core speaker %s (%s/%s) uses breeze (zero edge fallback)" % [spk, sec, str(e.get("id", ""))])
			_assert_eq(vid, str(CORE_VOICE_IDS[spk]), "core speaker %s (%s/%s) uses exact exclusive voice_id" % [spk, sec, str(e.get("id", ""))])


func _count_spoken_chars(s: String) -> int:
	var cnt: int = 0
	for i: int in range(s.length()):
		var cp: int = s.unicode_at(i)
		if (cp >= 0x4E00 and cp <= 0x9FFF) or (cp >= 48 and cp <= 57) or (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122):
			cnt += 1
	return cnt


func _read_json(path: String) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	return (parsed as Dictionary) if (parsed is Dictionary) else {}
