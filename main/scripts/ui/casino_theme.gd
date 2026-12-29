class_name CasinoTheme
extends RefCounted

const FONT_PATH := "res://assets/fonts/EB_Garamond/EBGaramond-Regular.ttf"

static func build() -> Theme:
	var t := Theme.new()
	var font := load(FONT_PATH) as Font
	if font:
		t.default_font = font
		t.default_font_size = 20

	var panel := _box(Color(0.04, 0.045, 0.048, 0.90), Color(0.30, 0.26, 0.21, 0.85), 1, 0)
	t.set_stylebox("panel", "PanelContainer", panel)

	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 4.0
	empty.content_margin_right = 4.0
	empty.content_margin_top = 4.0
	empty.content_margin_bottom = 4.0

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.04, 0.07, 0.05, 0.28)
	hover.border_width_left = 2
	hover.border_color = Color(0.92, 0.88, 0.78, 0.8)
	hover.content_margin_left = 10.0
	hover.content_margin_right = 10.0
	hover.content_margin_top = 4.0
	hover.content_margin_bottom = 4.0

	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.border_color = Color(0.9, 0.78, 0.56, 1.0)

	for control_type in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", control_type, empty)
		t.set_stylebox("hover", control_type, hover)
		t.set_stylebox("focus", control_type, hover)
		t.set_stylebox("pressed", control_type, pressed)
		t.set_stylebox("disabled", control_type, empty)
		t.set_color("font_color", control_type, Color(0.86, 0.85, 0.79, 0.86))
		t.set_color("font_hover_color", control_type, Color(1, 0.98, 0.9, 1))
		t.set_color("font_focus_color", control_type, Color(1, 0.98, 0.9, 1))
		t.set_color("font_pressed_color", control_type, Color(0.94, 0.84, 0.6, 1))
		t.set_color("font_disabled_color", control_type, Color(0.65, 0.64, 0.6, 0.34))

	var bar_bg := _box(Color(0.06, 0.06, 0.07, 0.9), Color(0.32, 0.28, 0.22, 0.8), 1, 0)
	var bar_fill := _box(Color(0.72, 0.52, 0.30, 0.95), Color.TRANSPARENT, 0, 0)
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgressBar", bar_fill)

	t.set_color("font_color", "Label", Color(0.9, 0.85, 0.76))
	t.set_color("default_color", "RichTextLabel", Color(0.9, 0.85, 0.76))

	return t

static func _box(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb
