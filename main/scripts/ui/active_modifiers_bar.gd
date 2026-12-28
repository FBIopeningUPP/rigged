class_name  ActiveModifiersBar
extends HBoxContainer

func refresh(curses: Array[CurseData], vouchers: Array[VoucherData] = []) -> void:
	for child in get_children():
		child.queue_free()
	for curse in curses:
		if curse == null:
			continue
		add_child(_make_badge(curse.title, curse.description, Color(0.95, 0.76, 0.28)))
	for voucher in vouchers:
		if voucher == null:
			continue
		add_child(_make_badge(voucher.title, voucher.description, Color(0.28, 0.91, 1)))

func _make_badge(title: String, desc: String, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.tooltip_text = desc
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.09, 0.13, 0.9)
	style.border_color = accent
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", style)
	
	var label := Label.new()
	label.text = title
	label.modulate = accent
	panel.add_child(label)
	
	return panel
