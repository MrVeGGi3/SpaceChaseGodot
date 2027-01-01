class_name SynthesizerPanel
extends Control
## Painel do Sintetizador: uma linha (SynthesisRow) por conversão. Abre quando a
## construção pede (GameManager.synthesizer_requested) e, ao fechar, desliga o pedido.

var rows : Dictionary[StringName, SynthesisRow] = {}

func _ready() -> void:
	UIStack.register(self)
	for row : SynthesisRow in $Center/Panel/Box/Rows.get_children():
		rows[row.recipe.id] = row
	visibility_changed.connect(_on_visibility_changed)

func _process(_delta : float) -> void:
	# Quebrou ou ficou sem energia com o painel aberto: fecha.
	if GameManager.synthesizer_requested and not _is_available():
		GameManager.synthesizer_requested = false
	visible = GameManager.synthesizer_requested

func _is_available() -> bool:
	return ConstructionSystem.placed(&"synthesizer").any(func(c): return c.can_open())

func _on_visibility_changed() -> void:
	if not visible:
		GameManager.synthesizer_requested = false
		for id in rows:
			rows[id].set_amount(0.0)
