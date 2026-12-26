class_name Card3D
extends Node3D

signal clicked(card: Card3D)

@onready var face_text: Label3D = $FaceText
@onready var hitbox: Area3D = $Hitbox

var card_data: CardData
var is_selected: bool = false
var is_hovered: bool = false
var face_up: bool = false

var home_position: Vector3
var home_rotation: Vector3

var move_tween: Tween
var flip_tween: Tween
var pulse_tween: Tween

func _ready() -> void:
	hitbox.input_event.connect(_on_input_event)
	hitbox.mouse_entered.connect(_on_mouse_entered)
	hitbox.mouse_exited.connect(_on_mouse_exited)
	
func set_card(data: CardData) -> void:
	card_data = data
	face_text.text = _get_card_name(data)
	var mat: Material = $CardMesh.get_active_material(0)
	if mat is StandardMaterial3D:
		var unique_mat := mat.duplicate() as StandardMaterial3D
		unique_mat.albedo_color = data.get_edition_tint()
		if data.edition == CardData.Edition.GLASS:
			unique_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		$CardMesh.set_surface_override_material(0, unique_mat)

func set_home_transform(pos: Vector3, rot: Vector3) -> void:
	home_position = pos
	home_rotation = rot
	position = pos
	rotation = rot

func set_face_up_immediate(value: bool) -> void:
	face_up = value
	rotation_degrees.z = 0.0 if value else 180.0

func animate_to(
	pos: Vector3,
	rot: Vector3,
	duration: float = .35
) -> Tween:
	if move_tween and move_tween.is_valid():
		move_tween.kill()
	move_tween = create_tween()
	move_tween.set_parallel(true)
	move_tween.set_trans(Tween.TRANS_CUBIC)
	move_tween.set_ease(Tween.EASE_OUT)
	move_tween.tween_property(self, "position", pos, duration)
	move_tween.tween_property(self, "rotation", rot, duration)
	return move_tween

func flip(value: bool, duration: float = 0.3) -> Tween:
	if flip_tween and flip_tween.is_valid():
		flip_tween.kill()
	face_up = value
	var target_rotation := 0 if value else 180
	flip_tween = create_tween()
	flip_tween.set_trans(Tween.TRANS_CUBIC)
	flip_tween.set_ease(Tween.EASE_OUT)
	flip_tween.tween_property(
		self,
		"rotation_degrees:z",
		target_rotation,
		duration
	)
	return flip_tween

func pulse_score() -> Tween:
	if pulse_tween and pulse_tween.is_valid():
		pulse_tween.kill()
	pulse_tween = create_tween()
	pulse_tween.set_trans(Tween.TRANS_BACK)
	pulse_tween.set_ease(Tween.EASE_OUT)
	
	pulse_tween.tween_property(self, "scale", Vector3.ONE * 1.2, 0.15)
	pulse_tween.tween_property(self, "scale", Vector3.ONE, .2)
	return pulse_tween

func set_selected(value: bool) -> void:
	is_selected = value
	_update_home_position()

func _on_mouse_entered() -> void:
	is_hovered = true
	_update_home_position()

func _on_mouse_exited() -> void:
	is_hovered = false
	_update_home_position()

func _update_home_position() -> void:
	var height := 0
	if is_hovered:
		height += 0.08
	if is_selected:
		height += .2
	var target := home_position + Vector3.UP * height
	animate_to(target, home_rotation, 0.12)
	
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
