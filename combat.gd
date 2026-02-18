extends Control



#var player_hp: int = 25
#var max_player_hp: int = 25
var enemy_hp: int = 20
var is_player_turn: bool = true
var enemy_attack_damage: int = 4

var deck: Array = []
var deck_index: int = 0
#var energy: int = 3
#var max_energy: int = 10
#var energy_per_turn: int = 3
var is_discard_phase: bool = false

var battle_finished: bool = false

@onready var draw_count_label: Label = $DrawCountLabel
@onready var discard_count_label: Label = $DiscardCountLabel
#Conta gli scarti

@onready var reward_ui: RewardRoomUI = $RewardRoomUI

@onready var discard_panel: Panel = $DiscardPanel
@onready var discard_list_label: RichTextLabel = $DiscardPanel/DiscardListLabel
@onready var discard_view_button: Button = $DiscardViewButton
@onready var discard_close_button: Button = $DiscardPanel/DiscardCloseButton
#Visualizza la pila degli scarti



func _ready() -> void:
	randomize()

	if RunState.deck.is_empty():
		RunState.reset_run()

	update_piles_ui()

	#_build_deck() rimossa per cambio in draw runstate
	_update_energy_label()
	_update_player_hp_label()
	_update_enemy_hp_label()
	_update_energy_label()
	_create_initial_hand()
	
	discard_panel.hide()
	discard_view_button.pressed.connect(_open_discard_panel)
	discard_close_button.pressed.connect(_close_discard_panel)


	reward_ui.hide()
	reward_ui.spot_searched.connect(_on_reward_spot_searched)
	reward_ui.next_room_requested.connect(_on_reward_next_requested)
	reward_ui.red_door_chosen.connect(_on_red_door_chosen)
	reward_ui.green_door_chosen.connect(_on_green_door_chosen)
	
func _get_card_data(card_id: String) -> Dictionary:
	match card_id:
		"attack":
			return {"label": "ATTACK\nDanno: 5", "type": "attack"}
		"defend":
			return {"label": "DEFEND\nCura: 5", "type": "defend"}
		"heavy_attack":
			return {"label": "HEAVY STRIKE\nDanno: 9", "type": "heavy_attack"}
		"heal":
			return {"label": "HEAL\nCura: 8", "type": "heal"}
		_:
			return {"label": "UNKNOWN", "type": "attack"}

func _open_discard_panel() -> void:
	_refresh_discard_panel()
	discard_panel.show()

func _close_discard_panel() -> void:
	discard_panel.hide()

func _refresh_discard_panel() -> void:
	# Conta quante carte per tipo
	var counts := {}
	for card_id in RunState.discard_pile:
		if not counts.has(card_id):
			counts[card_id] = 0
		counts[card_id] += 1

	# Costruisci testo
	var lines: Array[String] = []
	for key in counts.keys():
		lines.append("%s x%d" % [str(key), int(counts[key])])

	lines.sort()

	if lines.is_empty():
		discard_list_label.text = "Empty"
	else:
		discard_list_label.text = "\n".join(lines)


func discard_one_card(card_id: String) -> void:
	RunState.discard_cards([card_id])
	update_piles_ui()

func update_piles_ui() -> void:
	if draw_count_label == null or discard_count_label == null:
		return
	draw_count_label.text = "Draw: %d" % RunState.draw_pile.size()
	discard_count_label.text = "Discard: %d" % RunState.discard_pile.size()

	if discard_panel != null and discard_panel.visible:
		_refresh_discard_panel()

	draw_count_label.text = "Draw: %d" % RunState.draw_pile.size()
	discard_count_label.text = "Discard: %d" % RunState.discard_pile.size()
#Aggiorna pila scarti e mazzo





func _on_red_door_chosen() -> void:
	_restore_combat_ui()
	$StatusLabel.text = "Porta rossa: nuovi nemici ti attendono..."


func _on_green_door_chosen() -> void:
	RunState.player_hp += 10
	if RunState.player_hp > RunState.max_player_hp:
		RunState.player_hp = RunState.max_player_hp

	_update_player_hp_label()

	_restore_combat_ui()
	$StatusLabel.text = "Porta verde: recuperi 10 HP."




func _build_deck() -> void:
	deck = []

	# Carte base
	deck.append({"label": "ATTACK\nDanno: 5", "type": "attack"})
	deck.append({"label": "ATTACK\nDanno: 5", "type": "attack"})
	deck.append({"label": "ATTACK\nDanno: 5", "type": "attack"})
	deck.append({"label": "ATTACK\nDanno: 5", "type": "attack"})

	deck.append({"label": "DEFEND\nCura: 5", "type": "defend"})
	deck.append({"label": "DEFEND\nCura: 5", "type": "defend"})

	# Nuove carte
	deck.append({"label": "HEAVY STRIKE\nDanno: 9", "type": "heavy_attack"})
	deck.append({"label": "HEAVY STRIKE\nDanno: 9", "type": "heavy_attack"})

	deck.append({"label": "HEAL\nCura: 8", "type": "heal"})
	deck.append({"label": "HEAL\nCura: 8", "type": "heal"})

	deck.shuffle()
	deck_index = 0
	
func _add_random_cards_to_deck(count: int) -> void:
	var base_cards := [
		{"label": "ATTACK\nDanno: 5", "type": "attack"},
		{"label": "DEFEND\nCura: 5", "type": "defend"},
		{"label": "HEAVY STRIKE\nDanno: 9", "type": "heavy_attack"},
		{"label": "HEAL\nCura: 8", "type": "heal"},
	]

	for i in count:
		var card_data = base_cards[randi() % base_cards.size()]
		# usiamo duplicate per sicurezza se mai aggiungi altre chiavi
		deck.append(card_data.duplicate())

	# opzionale: rimescola il mazzo dopo aver aggiunto carte
	deck.shuffle()

func _update_player_hp_label() -> void:
	$PlayerHPLabel.text = "Player HP: %d / %d" % [RunState.player_hp, RunState.max_player_hp]


func _update_enemy_hp_label() -> void:
	$ZombieHPLabel.text = "Zombie HP: %d" % enemy_hp


func _update_energy_label() -> void:
	$EnergyLabel.text = "Energy: %d / %d" % [RunState.energy, RunState.max_energy]


func _create_initial_hand() -> void:
	for i in range(4):
		_draw_card()


func _draw_card() -> void:
	var drawn: Array[String] = RunState.draw_cards(1)
	if drawn.is_empty():
		return

	update_piles_ui()

	var card_id := drawn[0]
	var card_data := _get_card_data(card_id)
	_create_card(card_data["label"], card_data["type"])



func _create_card(label_text: String, card_type: String) -> void:
	var card := Button.new()
	card.text = label_text
	card.set_meta("card_type", card_type)

	var style := StyleBoxFlat.new()
	if card_type == "attack":
		style.bg_color = Color(0.8, 0.2, 0.2, 1.0) # rosso
	elif card_type == "defend":
		style.bg_color = Color(0.2, 0.4, 0.8, 1.0) # blu
	elif card_type == "heavy_attack":
		style.bg_color = Color(0.9, 0.4, 0.1, 1.0) # arancione / rosso scuro
	elif card_type == "heal":
		style.bg_color = Color(0.2, 0.7, 0.3, 1.0) # verde
	else:
		style.bg_color = Color(0.3, 0.3, 0.3, 1.0) # grigio

	card.add_theme_stylebox_override("normal", style)

	card.pressed.connect(_on_card_pressed.bind(card))

	$HBoxContainer.add_child(card)


func _on_card_pressed(card: Button) -> void:
	if battle_finished:
		return

	var card_type: String = card.get_meta("card_type")

	if is_discard_phase:
		discard_one_card(card_type)
		card.queue_free()

		var hand_size := $HBoxContainer.get_child_count() - 1
		if hand_size <= 6:
			is_discard_phase = false
			await _do_enemy_turn()

		return

	if not is_player_turn:
		return

	var cost: int = 0

	if card_type == "attack":
		cost = 2
	elif card_type == "defend":
		cost = 1
	elif card_type == "heavy_attack":
		cost = 3
	elif card_type == "heal":
		cost = 2

	if RunState.energy < cost:
		$StatusLabel.text = "Energia insufficiente"
		return

	RunState.energy -= cost
	_update_energy_label()

	if card_type == "attack":
		enemy_hp -= 5
		if enemy_hp < 0:
			enemy_hp = 0
		_update_enemy_hp_label()

		if enemy_hp == 0:
			# nemico sconfitto
			_on_enemy_defeated()

	elif card_type == "defend":
		RunState.player_hp += 5
		if RunState.player_hp > RunState.max_player_hp:
			RunState.player_hp = RunState.max_player_hp

		_update_player_hp_label()

	elif card_type == "heavy_attack":
		enemy_hp -= 9
		if enemy_hp < 0:
			enemy_hp = 0
		_update_enemy_hp_label()

		if enemy_hp == 0:
			# nemico sconfitto
			_on_enemy_defeated()

	elif card_type == "heal":
		RunState.player_hp += 8
		if RunState.player_hp > RunState.max_player_hp:
			RunState.player_hp = RunState.max_player_hp

		_update_player_hp_label()

	# se la battaglia è finita, non serve tenere la carta
	if battle_finished:
		discard_one_card(card_type)
		card.queue_free()
		return
	discard_one_card(card_type)
	card.queue_free()


func _enemy_attack() -> void:
	if battle_finished:
		return

	if enemy_hp <= 0:
		return

	var dmg: int = 0
	var attack_name: String = ""

	var roll := randi() % 3

	if roll == 0:
		dmg = 2
		attack_name = "graffio"
	elif roll == 1:
		dmg = 4
		attack_name = "morso"
	else:
		dmg = 6
		attack_name = "carica"

	RunState.player_hp -= dmg
	if RunState.player_hp < 0:
		RunState.player_hp = 0

	_update_player_hp_label()

	if RunState.player_hp == 0:
		battle_finished = true
		is_player_turn = false
		$EndTurnButton.disabled = true
		$StatusLabel.text = "Sei morto!"
	else:
		$StatusLabel.text = "Lo zombie ti colpisce con un %s (-%d HP)" % [attack_name, dmg]


func _do_enemy_turn() -> void:
	if battle_finished:
		return

	is_player_turn = false
	$EndTurnButton.disabled = true

	_enemy_attack()

	await get_tree().create_timer(1.2).timeout

	if battle_finished:
		return

	is_player_turn = true

	if RunState.player_hp > 0 and enemy_hp > 0:
		RunState.energy += RunState.energy_per_turn
	if RunState.energy > RunState.max_energy:
		RunState.energy = RunState.max_energy
	_update_energy_label()
	_draw_card()
	$StatusLabel.text = "Tocca a te"
	$EndTurnButton.disabled = false


func _on_end_turn_button_pressed() -> void:
	if battle_finished:
		return
	if enemy_hp <= 0:
		return
	if RunState.player_hp <= 0:
		return

	var hand_size := $HBoxContainer.get_child_count()
	if hand_size > 6:
		is_discard_phase = true
		is_player_turn = false
		$EndTurnButton.disabled = true
		$StatusLabel.text = "Puoi avere solo 6 carte! Scarta!"
		return

	await _do_enemy_turn()


func _on_enemy_defeated() -> void:
	if battle_finished:
		return

	battle_finished = true
	is_player_turn = false
	$EndTurnButton.disabled = true
	$StatusLabel.text = "Zombie sconfitto!"

	# disabilita tutte le carte in mano
	for child in $HBoxContainer.get_children():
		if child is Button:
			child.disabled = true

	# NASCONDI TUTTI GLI ALTRI NODI, tranne la reward
	for child in get_children():
		if child != reward_ui:
			child.visible = false

	print("DEBUG: apro la reward room")
	reward_ui.open()




func _on_reward_spot_searched(spot_id: StringName) -> void:
	# 0 = +2 carte, 1 = +max HP, 2 = +max energia
	var reward_roll := randi() % 3

	match reward_roll:
		0:
			_add_random_cards_to_deck(2)
			$StatusLabel.text = "Rovistando trovi due nuove carte da aggiungere al mazzo."

		1:
			RunState.max_player_hp += 5
			RunState.player_hp += 5
			if RunState.player_hp > RunState.max_player_hp:
				RunState.player_hp = RunState.max_player_hp
			_update_player_hp_label()
			$StatusLabel.text = "Ti senti più robusto. Salute massima aumentata di 5."

		2:
			RunState.max_energy += 1
			RunState.energy = RunState.max_energy
			_update_energy_label()
			$StatusLabel.text = "Trovi una strana scintilla di potere. Energia massima +1."


	# Se vuoi flavor diverso a seconda dello spot, puoi usare spot_id:
	# es: if spot_id == &"bookshelf": testo diverso, ma per ora andiamo semplici



func _on_reward_next_requested() -> void:
	if reward_ui:
		reward_ui.hide()
	# TODO: qui aprirai il menu per scegliere la porta
	$StatusLabel.text = "Prosegui verso la prossima stanza... (menu porte da implementare)"
	
func _restore_combat_ui() -> void:
	for child in get_children():
		if child != reward_ui:
			child.visible = true

	reward_ui.hide()
