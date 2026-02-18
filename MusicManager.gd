extends Node

@onready var player: AudioStreamPlayer = AudioStreamPlayer.new()

var menu_music: AudioStream
var combat_music: AudioStream

func _ready() -> void:
	print("MusicManager READY")
	add_child(player)
	player.bus = "Master"
	player.volume_db = -10

	# Carica le tracce
	menu_music = load("res://audio/music/menu_theme.ogg")
	# combat_music la aggiungiamo dopo quando ce l'hai
	# combat_music = load("res://audio/music/combat_theme.ogg")

func play_menu() -> void:
	print("PLAY MENU")
	_play_stream(menu_music)


func play_combat() -> void:
	_play_stream(combat_music)

func stop_music() -> void:
	player.stop()

func set_volume_db(value_db: float) -> void:
	player.volume_db = value_db

func _play_stream(stream: AudioStream) -> void:
	if stream == null:
		push_warning("MusicManager: stream null, niente da suonare.")
		return

	if player.stream == stream and player.playing:
		return

	player.stream = stream
	player.play()
