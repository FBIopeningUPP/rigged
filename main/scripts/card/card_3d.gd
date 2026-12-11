class_name Card3D
extends Node3D
signal clicked(card: Card3D)

@onready var face_text: Label3D = $FaceText
@onready var hitbox: Area3D = $Hitbox

var card_data: CardData
var is_selected: bool = false
var is_hovered: bool = false
var base_position: Vector3 = Vector3.ZERO
var _tween: Tween

func _ready() -> void:
	base_position = position
	hitbox.input_event.connect(_on_input_event)
	hitbox.mouse_entered.connect(_on_mouse_entered)
	hitbox.mouse_exited.connect(_on_mouse_exited)
	
func set_card(data: CardData) -> void:
	card_data = data
	face_text.text = _get_card_name(data)
	if data.suit == CardData.Suit.HEARTS or data.suit == CardData.Suit.DIAMONDS:
		face_text.modulate = Color(0.82, 0.14, 0.18, 1)
	else:
		face_text.modulate = Color(0.12, 0.12, 0.15, 1)

func set_selected(value: bool) -> void:
	is_selected = value
	_update_position()

func _on_input_event(
	_camera: Camera3D,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit(self)

func _on_mouse_entered() -> void:
	is_hovered = true
	_update_position()

func _on_mouse_exited() -> void:
	is_hovered = false
	_update_position()

func _update_position() -> void:
	var height: float = 0.0
	var target_scale := Vector3.ONE
	if is_hovered:
		height += 0.08
		target_scale = Vector3.ONE * 1.05
	if is_selected:
		height += 0.2
		target_scale = Vector3.ONE * 1.08
	var target := base_position + Vector3.UP * height
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position", target, 0.12)
	_tween.tween_property(self, "scale", target_scale, 0.12)

func _get_card_name(data: CardData) -> String:
	var rank_name := ""
	match data.rank:
		11:
			rank_name = "J"
		12:
			rank_name = "Q"
		13:
			rank_name = "K"
		14:
			rank_name = "A"
		_:
			rank_name = str(data.rank)
	var suit_name := ""
	match data.suit:
		CardData.Suit.SPADES:
			suit_name = "♠"
		CardData.Suit.HEARTS:
			suit_name = "♥"
		CardData.Suit.DIAMONDS:
			suit_name = "♦"
		CardData.Suit.CLUBS:
			suit_name = "♣"
	return rank_name + "\n" + suit_name
