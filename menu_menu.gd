extends Control

@onready var new_game_button: Button = $CenterContainer/NewGameButton

func _ready() -> void:
	MusicManager.play_menu()
	new_game_button.pressed.connect(_on_new_game_pressed)

func _on_new_game_pressed() -> void:
	RoomFlowSingleton.start_run()
