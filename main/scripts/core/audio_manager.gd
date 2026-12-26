extends Node

var sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

@export var card_sfx: AudioStream
@export var chip_sfx: AudioStream
@export var mult_sfx: AudioStream
@export var win_sfx: AudioStream
@export var lose_sfx: AudioStream
@export var casino_music: AudioStream

func _ready() -> void:
	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)
	
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	if casino_music:
		music_player.stream = casino_music
		music_player.play()

func play_sfx(stream: AudioStream, pitch: float = 1) -> void:
	if stream == null:
		return
	sfx_player.stream = stream
	sfx_player.pitch_scale = pitch
	sfx_player.play()

func play_card() -> void:
	play_sfx(card_sfx, randf_range(0.95, 1))
func play_chip() -> void:
	play_sfx(chip_sfx, randf_range(0.92, 1))
func play_mult(combo_step: int = 0) -> void:
	play_sfx(mult_sfx, 1 + combo_step * 0.08)
func play_win() -> void:
	play_sfx(win_sfx)
func play_lose() -> void:
	play_sfx(lose_sfx)
