class_name HudIconBtn
extends Control

signal pressed
signal hovered_changed(entering: bool)

var _icon_kind: String = "deck" # deck | log | settings | config
var _hovered: bool = false


func _init(icon_kind: String = "deck") -> void:
	_icon_kind = icon_kind
	custom_minimum_size = Vector2(34.0, 34.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(func() -> void:
		_hovered = true
		hovered_changed.emit(true)
		queue_redraw()
	)
	mouse_exited.connect(func() -> void:
		_hovered = false
		hovered_changed.emit(false)
		queue_redraw()
	)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			pressed.emit()
			accept_event()
	elif event.is_action_pressed("ui_accept"):
		pressed.emit()
		accept_event()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: Rect2 = Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0)
	var bg: Color = Color(0.10, 0.18, 0.30, 0.96) if _hovered else Color(0.032, 0.058, 0.118, 0.90)
	var bd: Color = CommercialUiTheme.COL_CYBER_CYAN if _hovered else CommercialUiTheme.COL_GUNMETAL_BEVEL
	CommercialUiTheme.draw_chamfered_frame(self, r, bd, bg, 6.0, true, false, 0.0)

	var fg: Color = CommercialUiTheme.COL_CYAN_BRIGHT if _hovered else Color("#DCE6F2")
	match _icon_kind:
		"deck":
			draw_rect(Rect2(c.x - 8.0, c.y - 9.0, 12.0, 15.0), Color(0.12, 0.15, 0.20))
			draw_rect(Rect2(c.x - 8.0, c.y - 9.0, 12.0, 15.0), fg, false, 1.6)
			draw_rect(Rect2(c.x - 4.0, c.y - 6.0, 12.0, 15.0), Color(0.18, 0.14, 0.10))
			draw_rect(Rect2(c.x - 4.0, c.y - 6.0, 12.0, 15.0), UiTheme.COL_GOLD, false, 1.6)
		"log":
			draw_rect(Rect2(c.x - 7.0, c.y - 8.5, 14.0, 17.0), Color.TRANSPARENT)
			draw_rect(Rect2(c.x - 7.0, c.y - 8.5, 14.0, 17.0), fg, false, 1.6)
			for li: int in range(3):
				var ly: float = c.y - 4.0 + float(li) * 4.5
				draw_line(Vector2(c.x - 4.0, ly), Vector2(c.x + 4.0, ly), fg, 1.5)
		"settings":
			draw_arc(c, 5.2, 0.0, TAU, 16, fg, 2.2, true)
			for ti: int in range(8):
				var a: float = float(ti) * TAU / 8.0
				draw_line(c + Vector2(cos(a) * 6.0, sin(a) * 6.0), c + Vector2(cos(a) * 9.0, sin(a) * 9.0), fg, 2.4)
			draw_circle(c, 2.0, bg)
		"retreat":
			var r_col: Color = Color("#FB7185") if not _hovered else Color("#FDA4AF")
			draw_polyline(PackedVector2Array([
				Vector2(c.x - 1.0, c.y - 7.5),
				Vector2(c.x - 7.5, c.y - 7.5),
				Vector2(c.x - 7.5, c.y + 7.5),
				Vector2(c.x - 1.0, c.y + 7.5),
			]), fg, 1.8, true)
			draw_line(Vector2(c.x - 2.0, c.y), Vector2(c.x + 8.0, c.y), r_col, 2.2, true)
			draw_polyline(PackedVector2Array([
				Vector2(c.x + 3.5, c.y - 4.5),
				Vector2(c.x + 8.5, c.y),
				Vector2(c.x + 3.5, c.y + 4.5),
			]), r_col, 2.2, true)
		_:
			# Return / Config sliders
			for si: int in range(3):
				var sy: float = c.y - 5.5 + float(si) * 5.5
				draw_line(Vector2(c.x - 8.0, sy), Vector2(c.x + 8.0, sy), fg, 1.5)
				var kx: float = c.x + (-3.0 if si == 0 else (4.0 if si == 1 else -1.0))
				draw_circle(Vector2(kx, sy), 2.3, UiTheme.COL_GOLD)
