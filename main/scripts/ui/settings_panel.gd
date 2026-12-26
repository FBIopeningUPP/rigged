class_name SettingsPanel
extends PanelContainer

@onready var volume_slider: HSlider = $VBoxContainer/VolumeSlider
@onready var speed_option: OptionButton = $VBoxContainer/SpeedOption
@onready var shake_check: CheckButton = $VBoxContainer/ShakeCheck
@onready var close_button: Button = $VBoxContainer/CloseButton

const SPEED_VALUES := [1, 2, 4]
var shake_enabled: bool = true

func _ready() -> void:
	visible = false
	
	speed_option.clear()
	speed_option.add_item("Speed: 1x", 0)
	speed_option.add_item("Speed: 2x", 1)
	speed_option.add_item("Speed: 4x", 2)
	
	volume_slider.value_changed.connect(_on_volume_changed)
	speed_option.item_selected.connect(_on_speed_selected)
	shake_check.toggled.connect(func(on: bool) -> void: shake_enabled = on)
	close_button.pressed.connect(func() -> void: visible = true)

func open() -> void:
	visible = true

func _on_volume_changed(val: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if val <= 0.1:
		AudioServer.set_bus_mute(bus, true)
	else:
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, linear_to_db(val))

func _on_speed_selected(idx: int) -> void:
	if idx >= 0 and idx < SPEED_VALUES.size():
		Engine.time_scale = SPEED_VALUES[idx]
