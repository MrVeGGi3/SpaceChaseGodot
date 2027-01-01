extends Control
## Lista dos estudos: um card por área, com nível e progresso.

@export var botany_panel : Control
@export var metallurgy_panel : Control
@export var electronics_panel : Control

@onready var _cards : Dictionary[StudyCard, Control] = {
	$Center/Panel/Box/Cards/MetallurgyButton: metallurgy_panel,
	$Center/Panel/Box/Cards/BotanyButton: botany_panel,
	$Center/Panel/Box/Cards/ElectronicsButton: electronics_panel,
}

func _ready() -> void:
	UIStack.register(self)
	visibility_changed.connect(_refresh)

func _notification(what : int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()

func _refresh() -> void:
	if not is_visible_in_tree():
		return
	for card in _cards:
		if _cards[card]:
			card.show_study(_cards[card])

## Fecha a lista e o estudo aberto (o HUD usa ao abrir outro painel).
func close_all() -> void:
	hide()
	for card in _cards:
		_cards[card].hide()

func _open(panel : Control) -> void:
	panel.show()
	hide()

func _on_metallurgy_button_pressed() -> void:
	_open(metallurgy_panel)

func _on_botany_button_pressed() -> void:
	_open(botany_panel)

func _on_electronics_button_pressed() -> void:
	_open(electronics_panel)

func _on_back_button_pressed() -> void:
	hide()
