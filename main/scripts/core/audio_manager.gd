extends Node

const POOL_SIZE := 6
const SFX_DIR := "res://assets/casino-audio/Audio/"

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var music_player: AudioStreamPlayer

var card_place: Array[AudioStream] = []
var card_slide: Array[AudioStream] = []
var card_shove: Array[AudioStream] = []
var card_fan: Array[AudioStream] = []
var card_shuffle: AudioStream
var chip_lay: Array[AudioStream] = []
var chip_stack: Array[AudioStream] = []
var chip_collide: Array[AudioStream] = []
var dice_shake: Array[AudioStream] = []
var dice_throw: Array[AudioStream] = []

@export var casino_music: AudioStream


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	music_player = AudioStreamPlayer.new()
	add_child(music_player)

	card_place = _load_series("card-place-", 4)
	card_slide = _load_series("card-slide-", 8)
	card_shove = _load_series("card-shove-", 4)
	card_fan = _load_series("card-fan-", 2)
	card_shuffle = load(SFX_DIR + "card-shuffle.ogg")
	chip_lay = _load_series("chip-lay-", 3)
	chip_stack = _load_series("chips-stack-", 6)
	chip_collide = _load_series("chips-collide-", 4)
	dice_shake = _load_series("dice-shake-", 3)
	dice_throw = _load_series("dice-throw-", 3)

	if casino_music:
		music_player.stream = casino_music
		music_player.play()

	get_tree().node_added.connect(_on_node_added)
	_hook_existing_buttons(get_tree().root)


func _load_series(prefix: String, count: int) -> Array[AudioStream]:
	var arr: Array[AudioStream] = []
	for i in range(1, count + 1):
		var s: AudioStream = load("%s%s%d.ogg" % [SFX_DIR, prefix, i])
		if s != null:
			arr.append(s)
	return arr


func _hook_existing_buttons(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_hook_existing_buttons(child)


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		if not node.pressed.is_connected(play_ui_click):
			node.pressed.connect(play_ui_click)
		if not node.mouse_entered.is_connected(play_ui_hover):
			node.mouse_entered.connect(play_ui_hover)


func play_sfx(stream: AudioStream, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if stream == null or _players.is_empty():
		return
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = volume_db
	p.play()


func _play_random(list: Array[AudioStream], min_p: float = 0.94, max_p: float = 1.06, vol: float = 0.0) -> void:
	if list.is_empty():
		return
	play_sfx(list.pick_random(), randf_range(min_p, max_p), vol)


func play_card() -> void:
	_play_random(card_place, 0.94, 1.08)

func play_card_slide() -> void:
	_play_random(card_slide, 0.95, 1.08, -4.0)

func play_shuffle() -> void:
	play_sfx(card_shuffle, randf_range(0.96, 1.04))

func play_chip() -> void:
	_play_random(chip_lay, 0.92, 1.1)

func play_chip_stack() -> void:
	_play_random(chip_stack, 0.95, 1.08)

func play_mult(combo_step: int = 0) -> void:
	if not chip_collide.is_empty():
		play_sfx(chip_collide.pick_random(), 1.0 + combo_step * 0.08)

func play_dice() -> void:
	_play_random(dice_shake, 0.95, 1.05, -2.0)
	_play_random(dice_throw, 0.92, 1.08)

func play_ui_click() -> void:
	_play_random(chip_lay, 1.05, 1.18, -5.0)

func play_ui_hover() -> void:
	_play_random(card_slide, 1.1, 1.25, -14.0)

func play_win() -> void:
	_play_random(chip_stack, 1.05, 1.15, 2.0)
	_play_random(card_fan, 0.98, 1.05)

func play_lose() -> void:
	_play_random(card_shove, 0.78, 0.88, 2.0)
