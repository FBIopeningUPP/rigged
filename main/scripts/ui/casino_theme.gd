class_name CasinoTheme
extends RefCounted

const FONT_PATH := "res://assets/fonts/EB_Garamond/EBGaramond-Regular.ttf"
const BORDER_PANEL := "res://assets/ui/border_gold.png"
const BORDER_THIN := "res://assets/ui/border_thin.png"

static func _make_border(texture_path: String, margin: int, tint: Color) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(texture_path)
	sb.texture_margin_left = margin
	sb.texture_margin_right = margin
	sb.texture_margin_top = margin
	sb.texture_margin_bottom = margin
	sb.modulate_color = tint
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb

static func build() -> Theme:
	var t := Theme.new()
	var font := load(FONT_PATH) as Font
	if font:
		t.default_font = font
		t.default_font_size = 18

	t.set_stylebox("panel", "PanelContainer", _make_border(BORDER_PANEL, 20, Color.WHITE))
	t.set_type_variation("SmallPanel", "PanelContainer")
	t.set_stylebox("panel", "SmallPanel", _make_border(BORDER_THIN, 8, Color(0.85, 0.72, 0.35)))
	t.set_type_variation("TitleLabel", "Label")
	t.set_font_size("font_size", "TitleLabel", 30)

	var normal := _make_border(BORDER_THIN, 12, Color(0.85, 0.72, 0.35))
	var hover := _make_border(BORDER_THIN, 12, Color(0.35, 0.95, 1.0))
	var pressed := _make_border(BORDER_THIN, 12, Color(1.0, 0.85, 0.3))
	var disabled := _make_border(BORDER_THIN, 12, Color(0.4, 0.4, 0.45, 0.6))

	for control_type in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", control_type, normal)
		t.set_stylebox("hover", control_type, hover)
		t.set_stylebox("focus", control_type, hover)
		t.set_stylebox("pressed", control_type, pressed)
		t.set_stylebox("disabled", control_type, disabled)
		t.set_font_size("font_size", control_type, 20)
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
