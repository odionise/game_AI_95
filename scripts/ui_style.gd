class_name UIStyle
extends RefCounted

const INK := Color("10232c")
const MUTED := Color("58717a")
const CREAM := Color("fff8e8")
const PETROL := Color("00b894")
const PETROL_DARK := Color("008f72")
const YELLOW := Color("ffc93c")
const RED := Color("e75b52")


static func style_button(button: Button, accent := false) -> void:
	var base_color := PETROL if accent else Color("e8f0eb")
	var hover_color := Color("16caa4") if accent else Color("f4f8f4")
	var pressed_color := PETROL_DARK if accent else Color("cddbd3")
	var text_color := Color.WHITE if accent else INK

	button.add_theme_stylebox_override("normal", _box(base_color, 16))
	button.add_theme_stylebox_override("hover", _box(hover_color, 16))
	button.add_theme_stylebox_override("pressed", _box(pressed_color, 16))
	button.add_theme_stylebox_override("focus", _focus_box(16))
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_font_size_override("font_size", 22)
	button.focus_mode = Control.FOCUS_ALL


static func style_round_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _box(Color("173943d9"), 22))
	button.add_theme_stylebox_override("hover", _box(Color("25515de6"), 22))
	button.add_theme_stylebox_override("pressed", _box(PETROL_DARK, 22))
	button.add_theme_stylebox_override("focus", _focus_box(22))
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 30)
	button.focus_mode = Control.FOCUS_NONE


static func style_panel(panel: PanelContainer, dark := false) -> void:
	var color := Color("102a33f2") if dark else Color("fff8e8f5")
	panel.add_theme_stylebox_override("panel", _box(color, 24, 2, Color("ffffff22") if dark else Color("17394322")))


static func style_progress(progress: ProgressBar) -> void:
	progress.add_theme_stylebox_override("background", _box(Color("173943aa"), 10))
	progress.add_theme_stylebox_override("fill", _box(YELLOW, 10))


static func _box(color: Color, radius: int, border_width := 0, border_color := Color.TRANSPARENT) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.corner_radius_top_left = radius
	box.corner_radius_top_right = radius
	box.corner_radius_bottom_left = radius
	box.corner_radius_bottom_right = radius
	box.content_margin_left = 18.0
	box.content_margin_right = 18.0
	box.content_margin_top = 13.0
	box.content_margin_bottom = 13.0
	if border_width > 0:
		box.border_width_left = border_width
		box.border_width_right = border_width
		box.border_width_top = border_width
		box.border_width_bottom = border_width
		box.border_color = border_color
	return box


static func _focus_box(radius: int) -> StyleBoxFlat:
	var box := _box(Color.TRANSPARENT, radius, 3, YELLOW)
	box.expand_margin_left = 3.0
	box.expand_margin_right = 3.0
	box.expand_margin_top = 3.0
	box.expand_margin_bottom = 3.0
	return box
