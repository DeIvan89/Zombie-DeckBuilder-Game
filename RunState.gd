extends Node

# Player
var player_hp: int = 50
var max_player_hp: int = 50

# Energy
var energy: int = 3
var max_energy: int = 3
var energy_per_turn: int = 3

func reset_run() -> void:
	player_hp = max_player_hp
	energy = max_energy
	build_starter_deck()
	rebuild_draw_pile()


func start_turn() -> void:
	energy = max_energy

func spend_energy(cost: int) -> bool:
	if energy < cost:
		return false
	energy -= cost
	return true

func heal(amount: int) -> void:
	player_hp = mini(player_hp + amount, max_player_hp)

# Deck (lista principale della run)
var deck: Array[String] = []
var draw_pile: Array[String] = []
var discard_pile: Array[String] = []


const STARTER_DECK: Array[String] = [
	"attack",
	"attack",
	"attack",
	"attack",
	"defend",
	"defend",
	"defend",
	"heal"
]
	
func build_starter_deck() -> void:
	deck = STARTER_DECK.duplicate()

func rebuild_draw_pile() -> void:
	draw_pile = deck.duplicate()
	draw_pile.shuffle()
	discard_pile.clear()

func draw_cards(amount: int) -> Array[String]:
	var drawn: Array[String] = []

	for i in range(amount):
		if draw_pile.is_empty():
			reshuffle_discard_into_draw()

		if draw_pile.is_empty():
			break

		drawn.append(draw_pile.pop_back())

	return drawn



func discard_cards(cards: Array[String]) -> void:
	discard_pile.append_array(cards)
	
func reshuffle_discard_into_draw() -> void:
	if discard_pile.is_empty():
		return

	draw_pile.append_array(discard_pile)
	draw_pile.shuffle()
	discard_pile.clear()
