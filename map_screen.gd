extends Control

@onready var current_node_label: Label = $VBoxContainer/CurrentNodeLabel
@onready var hint_label: Label = $VBoxContainer/HintLabel
@onready var choices_container: VBoxContainer = $VBoxContainer/ChoicesContainer


func _ready() -> void:
	_update_map_ui()


func _update_map_ui() -> void:
	# Pulisci le scelte precedenti
	for child in choices_container.get_children():
		child.queue_free()

	var node_id := RoomFlowSingleton.get_current_node_id()
	# 👇 niente Array[int] qui, solo Array
	var next_nodes: Array = RoomFlowSingleton.get_next_nodes()

	current_node_label.text = "Nodo corrente: " + str(node_id)

	if next_nodes.is_empty():
		hint_label.text = "Nessun nodo successivo."
		return

	hint_label.text = "Scegli il tuo prossimo percorso:"

	for next_id in next_nodes:
		var room_type: RoomFlow.RoomType = RoomFlowSingleton.get_node_room_type(next_id)
		var btn := Button.new()
		btn.text = _get_room_type_label(room_type, next_id)
		btn.pressed.connect(_on_choice_pressed.bind(next_id))
		choices_container.add_child(btn)


func _get_room_type_label(room_type: RoomFlow.RoomType, node_id: int) -> String:
	match room_type:
		RoomFlow.RoomType.COMBAT:
			return "Nodo %d: Combattimento" % node_id
		RoomFlow.RoomType.VENDOR:
			return "Nodo %d: Vendor" % node_id
		RoomFlow.RoomType.REST:
			return "Nodo %d: Riposo" % node_id
		RoomFlow.RoomType.BOSS:
			return "Nodo %d: Boss" % node_id
		_:
			return "Nodo %d" % node_id


func _on_choice_pressed(next_node_id: int) -> void:
	RoomFlowSingleton.choose_map_node(next_node_id)
