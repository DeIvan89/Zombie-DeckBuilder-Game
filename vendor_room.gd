extends Control

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var attack_button: Button = $VBoxContainer/AttackButton
@onready var heavy_attack_button: Button = $VBoxContainer/HeavyAttackButton
@onready var defend_button: Button = $VBoxContainer/DefendButton
@onready var continue_button: Button = $VBoxContainer/ContinueButton

var bought_attack: bool = false
var bought_heavy_attack: bool = false
var bought_defend: bool = false


func _ready() -> void:
	title_label.text = "Ti fermi da un venditore improvvisato..."

	attack_button.text = "Compra: Attacco normale (+1 carta \"attack\")"
	heavy_attack_button.text = "Compra: Attacco pesante (+1 carta \"heavy_attack\")"
	defend_button.text = "Compra: Difesa (+1 carta \"defend\")"
	continue_button.text = "Continua"

	attack_button.pressed.connect(_on_attack_button_pressed)
	heavy_attack_button.pressed.connect(_on_heavy_attack_button_pressed)
	defend_button.pressed.connect(_on_defend_button_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)


func _on_attack_button_pressed() -> void:
	if bought_attack:
		return

	# TODO: qui in futuro controlleremo la valuta (es. RunState.gold >= costo)
	_add_card_to_deck("attack")

	bought_attack = true
	attack_button.disabled = true
	attack_button.text = "Attacco normale (acquistato)"


func _on_heavy_attack_button_pressed() -> void:
	if bought_heavy_attack:
		return

	# TODO: qui in futuro controlleremo la valuta (es. RunState.gold >= costo)
	_add_card_to_deck("heavy_attack")

	bought_heavy_attack = true
	heavy_attack_button.disabled = true
	heavy_attack_button.text = "Attacco pesante (acquistato)"


func _on_defend_button_pressed() -> void:
	if bought_defend:
		return

	# TODO: qui in futuro controlleremo la valuta (es. RunState.gold >= costo)
	_add_card_to_deck("defend")

	bought_defend = true
	defend_button.disabled = true
	defend_button.text = "Difesa (acquistata)"


func _on_continue_button_pressed() -> void:
	# Per ora: esci dal vendor e vai direttamente a un nuovo combattimento.
	if Engine.has_singleton("RoomFlowSingleton"):
		RoomFlowSingleton.go_to_room(RoomFlow.RoomType.COMBAT)
	else:
		# Fallback, nel caso il singleton non sia presente
		get_tree().change_scene_to_file("res://scene/Combat.tscn")


func _add_card_to_deck(card_id: String) -> void:
	if RunState == null:
		return

	# Qui assumiamo che RunState usi gli stessi ID che usi in Combat:
	# "attack", "defend", "heavy_attack", "heal", ecc.
	# Aggiungiamo la carta al deck globale, così verrà inclusa nei futuri reshuffle/run.
	RunState.deck.append(card_id)

	# Se vuoi, puoi stampare per debug
	print("Vendor: aggiunta carta al deck -> ", card_id, " (deck size = ", RunState.deck.size(), ")")
