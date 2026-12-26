class_name CompendiumPanel
extends PanelContainer

@onready var header_label: Label = $VBoxContainer/HeaderLabel
@onready var curse_grid: GridContainer = $VBoxContainer/ScrollContainer/CurseGrid
@onready var close_button: Button = $VBoxContainer/CloseButton

func _ready() -> void:
	visible = false
	close_button.pressed.connect(func() -> void: visible = false)

func open() -> void:
	visible = true
	_populate()

func _populate() -> void:
	for child in curse_grid.get_children():
		child.queue_free()
	var all_curses := CurseRegistry.get_all_curses()
	var unlocked: Array = SaveManager.data["unlocked_curses"]
	var unlocked_count := 0
	
	for curse in all_curses:
		var is_unlocked := unlocked.has(curse.id)
		if is_unlocked:
			unlocked_count += 1
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(180, 110)
		
		var vb := VBoxContainer.new()
		var title := Label.new()
		var desc := Label.new()
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		
		if is_unlocked:
			title.text = "%s ($%d)" % [curse.title, curse.cost]
			desc.text = curse.description
		else:
			title.text = "???"
			title.modulate = Color(0.55, 0.55, 0.6)
			desc.text = "Buy this curse in a run to discover it"
			desc.modulate = Color(0.5, 0.5, 0.55)
		vb.add_child(title)
		vb.add_child(desc)
		card.add_child(vb)
		curse_grid.add_child(card)
	header_label.text = "CURSE COMPENDIUM (%d / %d)" % [unlocked_count, all_curses.size()]
