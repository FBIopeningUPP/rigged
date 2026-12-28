class_name CasinoTheme
extends RefCounted

static func build() -> Theme:
	var theme := Theme.new()
	
	var bg := Color(0.07, 0.08, 0.11, 0.94)
	var bg_hover := Color(0.14, 0.16, 0.22, 0.98)
	var bg_pressed := Color(0.04, 0.05, 0.07, 1.0)
	var bg_disabled := Color(0.06, 0.06, 0.08, 0.6)
	var gold := Color(0.95, 0.76, 0.28)
	var neon := Color(0.28, 0.92, 1.0)
	var text := Color(0.95, 0.95, 0.97)
	var text_dim := Color(0.55, 0.57, 0.64)
	
	var panel_style := _make_box(bg, gold, 2, 10, 14)
	theme.set_stylebox("panel", "PanelContainer", panel_style)
	
	theme.set_stylebox("normal", "Button", _make_box(bg, gold * Color(0.85, 0.85, 0.85), 2, 8, 10))
	theme.set_stylebox("hover", "Button", _make_box(bg_hover, neon, 2, 8, 10))
	theme.set_stylebox("pressed", "Button", _make_box(bg_pressed, neon, 2, 8, 10))
	theme.set_stylebox("disabled", "Button", _make_box(bg_disabled, Color(0.25, 0.26, 0.3), 1, 8, 10))
	
	theme.set_color("font_color", "Button", text)
	theme.set_color("font_hover_color", "Button", neon)
	theme.set_color("font_pressed_color", "Button", gold)
	theme.set_color("font_disabled_color", "Button", text_dim)
	theme.set_color("font_color", "Label", text)
	
	var bar_bg := _make_box(Color(0.05, 0.06, 0.08, 0.95), Color(0.3, 0.32, 0.4), 1, 6, 0)
	var bar_fill := _make_box(Color(1.0, 0.2, 0.25), Color(1.0, 0.45, 0.45), 1, 6, 0)
	theme.set_stylebox("background", "ProgressBar", bar_bg)
	theme.set_stylebox("fill", "ProgressBar", bar_fill)
	
	return theme

static func _make_box(fill: Color, border: Color, border_w: int, radius: int, pad: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb
