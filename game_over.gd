extends Control

@onready var retry_button: Button = $RetryButton
@onready var main_menu_button: Button = $MainMenuButton


func _ready() -> void:
	print("DEBUG GameOver retry_button:", retry_button)
	print("DEBUG GameOver main_menu_button:", main_menu_button)

	if retry_button:
		retry_button.pressed.connect(_on_retry_pressed)
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_pressed)


func _on_retry_pressed() -> void:
	RoomFlowSingleton.start_run()


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/menu_menu.tscn")
