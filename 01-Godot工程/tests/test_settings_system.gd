extends SceneTree

const TEST_CFG_PATH: String = "user://test_settings_system_unit.cfg"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	_run_all()


func _run_all() -> void:
	_cleanup_cfg()
	test_01_settings_persistence_roundtrip()
	test_02_display_quality_fps_vsync_application()
	await test_03_settings_modal_all_three_screens()
	_cleanup_cfg()
	GameSettings.reset_to_defaults()
	GameSettings.apply_fps_and_vsync()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _cleanup_cfg() -> void:
	if FileAccess.file_exists(TEST_CFG_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_CFG_PATH))


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func assert_true(cond: bool, label: String) -> void:
	assert_eq(cond, true, label)


func test_01_settings_persistence_roundtrip() -> void:
	GameSettings.load_settings(TEST_CFG_PATH)
	assert_eq(GameSettings.display_mode, GameSettings.DISPLAY_WINDOWED, "default display_mode is windowed")
	assert_eq(GameSettings.resolution_index, 0, "default resolution is 1280x720")
	assert_eq(GameSettings.quality_preset, GameSettings.QUALITY_HIGH, "default quality is high")
	assert_eq(GameSettings.vsync_enabled, true, "default vsync is true")
	assert_eq(GameSettings.fps_cap_index, 1, "default fps_cap_index is 60 FPS")

	# Modify all categories and save
	GameSettings.display_mode = GameSettings.DISPLAY_BORDERLESS
	GameSettings.resolution_index = 2 # 1920x1080
	GameSettings.quality_preset = GameSettings.QUALITY_ULTRA
	GameSettings.vsync_enabled = false
	GameSettings.fps_cap_index = 2 # 120 FPS
	GameSettings.master_volume = 0.65
	GameSettings.bgm_volume = 0.55
	GameSettings.sfx_volume = 0.70
	GameSettings.voice_volume = 0.95
	GameSettings.ambience_volume = 0.40
	GameSettings.muted = false
	GameSettings.text_speed_index = 2
	GameSettings.arrow_enabled = false
	GameSettings.reduce_shake = true
	GameSettings.reduce_flash = true
	assert_eq(GameSettings.save_settings(TEST_CFG_PATH), OK, "settings.cfg saved cleanly")
	assert_true(FileAccess.file_exists(TEST_CFG_PATH), "settings.cfg file exists on disk")

	# Reset in memory and reload
	GameSettings.reset_to_defaults()
	assert_eq(GameSettings.display_mode, GameSettings.DISPLAY_WINDOWED, "reset clears display_mode")
	assert_true(GameSettings.load_settings(TEST_CFG_PATH), "settings.cfg loads cleanly")
	assert_eq(GameSettings.display_mode, GameSettings.DISPLAY_BORDERLESS, "persisted display_mode restored")
	assert_eq(GameSettings.resolution_index, 2, "persisted resolution_index restored")
	assert_eq(GameSettings.get_resolution_vector(), Vector2i(1920, 1080), "resolution vector matches 1920x1080")
	assert_eq(GameSettings.quality_preset, GameSettings.QUALITY_ULTRA, "persisted quality_preset restored")
	assert_eq(GameSettings.vsync_enabled, false, "persisted vsync restored")
	assert_eq(GameSettings.fps_cap_index, 2, "persisted fps_cap_index restored")
	assert_eq(GameSettings.get_fps_cap_value(), 120, "fps cap value is 120")
	assert_true(absf(GameSettings.master_volume - 0.65) < 0.001, "persisted master volume restored")
	assert_true(absf(GameSettings.bgm_volume - 0.55) < 0.001, "persisted bgm volume restored")
	assert_true(absf(GameSettings.sfx_volume - 0.70) < 0.001, "persisted sfx volume restored")
	assert_true(absf(GameSettings.voice_volume - 0.95) < 0.001, "persisted voice volume restored")
	assert_eq(GameSettings.text_speed_index, 2, "persisted text speed restored")
	assert_eq(GameSettings.arrow_enabled, false, "persisted arrow_enabled restored")
	assert_eq(GameSettings.reduce_shake, true, "persisted reduce_shake restored")
	assert_eq(GameSettings.reduce_flash, true, "persisted reduce_flash restored")


func test_02_display_quality_fps_vsync_application() -> void:
	# Window size clamping to usable screen rect
	var clamped: Vector2i = GameSettings.clamp_windowed_size(Vector2i(2560, 1440), Rect2i(0, 0, 1440, 900))
	assert_true(clamped.x <= 1440 and clamped.y <= 900, "2560x1440 clamps cleanly to 1440x900 usable rect (%s)" % str(clamped))
	var unclamped: Vector2i = GameSettings.clamp_windowed_size(Vector2i(1280, 720), Rect2i(0, 0, 1920, 1080))
	assert_eq(unclamped, Vector2i(1280, 720), "1280x720 fits unchanged inside 1920x1080")

	# macOS Retina HiDPI physical pixel sizing & clamping
	var mac_retina: Vector2i = GameSettings.compute_window_pixel_size(Vector2i(1280, 720), 2.0, Vector2i(3024, 1890), true)
	assert_eq(mac_retina, Vector2i(2560, 1440), "macOS 2x Retina scales 1280x720 logical to 2560x1440 physical")
	var mac_retina_repeat: Vector2i = GameSettings.compute_window_pixel_size(Vector2i(1280, 720), 2.0, Vector2i(3024, 1890), true)
	assert_eq(mac_retina_repeat, Vector2i(2560, 1440), "repeated macOS 2x Retina sizing stays stable (no shrink)")
	var mac_clamped: Vector2i = GameSettings.compute_window_pixel_size(Vector2i(1920, 1080), 2.0, Vector2i(3024, 1890), true)
	assert_true(mac_clamped.x > 0 and mac_clamped.y > 0 and mac_clamped.x <= 3024 and mac_clamped.y <= 1890, "macOS 2x 1920x1080 clamps cleanly inside 3024x1890 (%s)" % str(mac_clamped))
	assert_eq(mac_clamped, Vector2i(3024, 1701), "macOS 2x 1920x1080 preserves 16:9 when clamped to 3024x1890")
	var win_clamped: Vector2i = GameSettings.compute_window_pixel_size(Vector2i(1920, 1080), 1.0, Vector2i(1440, 900), false)
	assert_true(win_clamped.x > 0 and win_clamped.y > 0 and win_clamped.x <= 1440 and win_clamped.y <= 900, "Windows 1920x1080 clamps cleanly inside 1440x900 (%s)" % str(win_clamped))
	var win_1x: Vector2i = GameSettings.compute_window_pixel_size(Vector2i(1280, 720), 1.0, Vector2i(1920, 1080), false)
	assert_eq(win_1x, Vector2i(1280, 720), "Windows 1x keeps 1280x720 physical")
	var win_2x: Vector2i = GameSettings.compute_window_pixel_size(Vector2i(1280, 720), 2.0, Vector2i(1920, 1080), false)
	assert_eq(win_2x, Vector2i(1280, 720), "non-macOS does not apply macOS Retina backing multiplier")
	var mac_usable: Rect2i = Rect2i(0, 74, 3024, 1890)
	var centered_pos: Vector2i = mac_usable.position + (mac_usable.size - mac_retina) / 2
	assert_eq(centered_pos, Vector2i(232, 299), "macOS Retina window centers cleanly inside usable_rect")

	# FPS cap application
	for i: int in range(GameSettings.FPS_CAP_VALUES.size()):
		GameSettings.fps_cap_index = i
		GameSettings.apply_fps_and_vsync()
		assert_eq(Engine.max_fps, GameSettings.FPS_CAP_VALUES[i], "Engine.max_fps matches preset %d" % GameSettings.FPS_CAP_VALUES[i])

	# Quality presets hook real Viewport MSAA, Environment glow, particle density, atmosphere
	var svp: SubViewport = SubViewport.new()
	svp.size = Vector2i(1280, 720)
	root.add_child(svp)
	var env: Environment = Environment.new()

	GameSettings.quality_preset = GameSettings.QUALITY_LOW
	GameSettings.apply_quality(svp, env)
	assert_eq(svp.msaa_2d, Viewport.MSAA_DISABLED, "Low quality disables 2D MSAA")
	assert_eq(env.glow_enabled, false, "Low quality disables HDR glow")
	assert_eq(GameSettings.is_atmosphere_enabled(), false, "Low quality disables atmosphere particles")
	assert_true(GameSettings.get_vfx_particle_scale() < 0.5, "Low quality scales down VFX particles")

	GameSettings.quality_preset = GameSettings.QUALITY_MEDIUM
	GameSettings.apply_quality(svp, env)
	assert_eq(svp.msaa_2d, Viewport.MSAA_2X, "Medium quality sets 2x MSAA")
	assert_eq(env.glow_enabled, true, "Medium quality enables glow")

	GameSettings.quality_preset = GameSettings.QUALITY_HIGH
	GameSettings.apply_quality(svp, env)
	assert_eq(svp.msaa_2d, Viewport.MSAA_4X, "High quality sets 4x MSAA")

	GameSettings.quality_preset = GameSettings.QUALITY_ULTRA
	GameSettings.apply_quality(svp, env)
	assert_eq(svp.msaa_2d, Viewport.MSAA_8X, "Ultra quality sets 8x MSAA")
	assert_true(GameSettings.get_vfx_particle_scale() > 1.2, "Ultra quality boosts VFX particle density")
	svp.queue_free()

	# Audio bus creation & volume application
	GameSettings.apply_audio_buses(null, null)
	assert_true(AudioServer.get_bus_index(GameSettings.BUS_VOICE) >= 0, "PrologueVoice bus registered")
	assert_true(AudioServer.get_bus_index(GameSettings.BUS_BGM) >= 0, "PrologueBgm bus registered")
	assert_true(AudioServer.get_bus_index(GameSettings.BUS_SFX) >= 0, "PrologueSfx bus registered")

	# Fullscreen toggle shortcut detection (F11 & Alt+Enter)
	var ev_f11: InputEventKey = InputEventKey.new()
	ev_f11.pressed = true
	ev_f11.keycode = KEY_F11
	assert_true(GameSettings.is_fullscreen_toggle_event(ev_f11), "F11 detected as fullscreen toggle")

	var ev_alt_enter: InputEventKey = InputEventKey.new()
	ev_alt_enter.pressed = true
	ev_alt_enter.keycode = KEY_ENTER
	ev_alt_enter.alt_pressed = true
	assert_true(GameSettings.is_fullscreen_toggle_event(ev_alt_enter), "Alt+Enter detected as fullscreen toggle")

	GameSettings.display_mode = GameSettings.DISPLAY_WINDOWED
	assert_eq(GameSettings.toggle_fullscreen(null), GameSettings.DISPLAY_BORDERLESS, "toggle_fullscreen switches windowed -> borderless")
	assert_eq(GameSettings.toggle_fullscreen(null), GameSettings.DISPLAY_WINDOWED, "toggle_fullscreen switches borderless -> windowed")


func test_03_settings_modal_all_three_screens() -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)

	# 1. Title & Exploration modal (ProloguePauseSettingsModal)
	var pm: ProloguePauseSettingsModal = ProloguePauseSettingsModal.new()
	vp.add_child(pm)
	await process_frame

	# Screen 1: Title context
	pm.open_menu(null, null, false)
	await process_frame
	assert_true(pm.visible, "Title settings modal opens")
	assert_true(pm.settings_content != null, "Title settings embeds unified SettingsPanelContent")
	assert_eq(pm.settings_content.display_mode_opt.item_count, 3, "Title settings has 3 display modes")
	assert_eq(pm.settings_content.resolution_opt.item_count, 5, "Title settings has 5 resolution presets")
	assert_eq(pm.settings_content.quality_opt.item_count, 4, "Title settings has 4 quality presets")
	assert_eq(pm.settings_content.fps_opt.item_count, 5, "Title settings has 5 FPS caps")
	assert_true(pm.settings_content.vsync_chk != null, "Title settings has VSync toggle")
	assert_true(pm.settings_content.voice_slider != null, "Title settings has Voice slider")
	assert_true(pm._panel.size.x <= 1280.0 and pm._panel.size.y <= 720.0, "Title settings fits cleanly inside 1280x720 (%s)" % str(pm._panel.size))

	# Screen 2: Exploration Pause context
	pm.open_menu(null, null, true)
	await process_frame
	assert_true(pm.visible and pm._status_panel.visible, "Exploration pause modal opens with status + settings")
	assert_true(pm._panel.size.x <= 1280.0 and pm._panel.size.y <= 720.0, "Exploration pause modal fits cleanly inside 1280x720 (%s)" % str(pm._panel.size))
	pm.queue_free()

	# Screen 3: Battle SettingsOverlay
	var so: SettingsOverlay = SettingsOverlay.new()
	vp.add_child(so)
	await process_frame
	so.open_overlay()
	await process_frame
	assert_true(so.visible, "Battle SettingsOverlay opens")
	assert_true(so.settings_content != null, "Battle SettingsOverlay embeds unified SettingsPanelContent")
	assert_eq(so.settings_content.display_mode_opt.item_count, 3, "Battle settings has 3 display modes")
	assert_eq(so.settings_content.resolution_opt.item_count, 5, "Battle settings has 5 resolution presets")
	assert_eq(so.settings_content.quality_opt.item_count, 4, "Battle settings has 4 quality presets")
	assert_eq(so.settings_content.fps_opt.item_count, 5, "Battle settings has 5 FPS caps")
	assert_true(so.settings_content.vsync_chk != null, "Battle settings has VSync toggle")
	assert_true(so.settings_content.voice_slider != null, "Battle settings has Voice slider")
	so.queue_free()

	vp.queue_free()
	await process_frame
