extends Control
class_name RewardRoomUI

signal spot_searched(spot_id: StringName)
signal next_room_requested
signal red_door_chosen
signal green_door_chosen

@export var description_label: Label
@export var option_button_1: Button
@export var option_button_2: Button
@export var option_button_next: Button
@export var red_door_button: Button
@export var green_door_button: Button

const INTERACTABLE_SPOTS := [
	{"id": &"bookshelf", "label": "Una libreria polverosa... (cerca)"},
	{"id": &"desk", "label": "Una vecchia scrivania... (cerca)"},
	{"id": &"chest", "label": "Una cassapanca chiusa... (cerca)"},
	{"id": &"drawers", "label": "Un mobiletto con cassetti... (cerca)"},
	{"id": &"cabinet", "label": "Un armadietto cigolante... (cerca)"},
]

var _chosen_spots: Array = []


func _ready() -> void:
	hide()

	# Debug: se uno di questi è null, i click non potranno funzionare
	print("RewardRoomUI ready ->",
		" desc=", description_label,
		" b1=", option_button_1,
		" b2=", option_button_2,
		" next=", option_button_next,
		" red=", red_door_button,
		" green=", green_door_button
	)

	# Connessioni sicure (evita problemi di Node tab / istanze)
	if option_button_1:
		option_button_1.pressed.connect(_on_option_1_pressed)
	if option_button_2:
		option_button_2.pressed.connect(_on_option_2_pressed)
	if option_button_next:
		option_button_next.pressed.connect(_on_next_pressed)

	if red_door_button:
		red_door_button.pressed.connect(_on_red_door_pressed)
		red_door_button.visible = false
	if green_door_button:
		green_door_button.pressed.connect(_on_green_door_pressed)
		green_door_button.visible = false


func open() -> void:
	show()

	description_label.text = "Ti guardi attorno e noti..."

	option_button_1.disabled = false
	option_button_2.disabled = false

	if red_door_button:
		red_door_button.visible = false
	if green_door_button:
		green_door_button.visible = false

	_roll_spots()


func _roll_spots() -> void:
	var pool := INTERACTABLE_SPOTS.duplicate()
	pool.shuffle()
	_chosen_spots = pool.slice(0, 2)

	option_button_1.text = _chosen_spots[0]["label"]
	option_button_2.text = _chosen_spots[1]["label"]

	if option_button_next:
		option_button_next.text = "Osservi due porte davanti a te..."


func _on_option_1_pressed() -> void:
	print("RewardRoomUI: click option 1")
	_handle_spot_search(0, option_button_1)


func _on_option_2_pressed() -> void:
	print("RewardRoomUI: click option 2")
	_handle_spot_search(1, option_button_2)


func _on_next_pressed() -> void:
	print("RewardRoomUI: click next")
	emit_signal("next_room_requested")


func _handle_spot_search(index: int, button: Button) -> void:
	if index < 0 or index >= _chosen_spots.size():
		return

	var spot_id: StringName = _chosen_spots[index]["id"]
	emit_signal("spot_searched", spot_id)

	button.disabled = true
	button.text += " (già cercato)"

	# dopo il primo "cerca", mostra le porte
	if red_door_button:
		red_door_button.visible = true
	if green_door_button:
		green_door_button.visible = true


func _on_red_door_pressed() -> void:
	print("RewardRoomUI: click RED door")
	emit_signal("red_door_chosen")


func _on_green_door_pressed() -> void:
	print("RewardRoomUI: click GREEN door")
	emit_signal("green_door_chosen")
