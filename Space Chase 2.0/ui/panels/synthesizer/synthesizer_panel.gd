class_name SynthesizerPanel
extends Node2D
## Painel do Sintetizador: abre quando a construção pede (GameManager.synthesizer_requested).

@onready var hydrogen_input: LineEdit = $HydrogenToEnergy/HydrogenInput
@onready var water_input: LineEdit = $WaterToHydrogenOxygen/WaterInput
@onready var hydrogen_input_2: LineEdit = $HydrogenOxygenToWater/HydrogenInput2
@onready var oxygen_input: LineEdit = $HydrogenOxygenToWater/OxygenInput

@onready var energy_auto_fill: LineEdit = $WaterToHydrogenOxygen/EnergyAutoFill
@onready var energy_output: LineEdit = $HydrogenToEnergy/EnergyOutput
@onready var hydrogen_output: LineEdit = $WaterToHydrogenOxygen/HydrogenOutput
@onready var oxygen_output: LineEdit = $WaterToHydrogenOxygen/OxygenOutput
@onready var water_output: LineEdit = $HydrogenOxygenToWater/WaterOutput

const COMBUSTION : SynthesisRecipe = preload("res://data/synthesis/combustion.tres")
const ELECTROLYSIS : SynthesisRecipe = preload("res://data/synthesis/electrolysis.tres")
const WATER_SYNTHESIS : SynthesisRecipe = preload("res://data/synthesis/water_synthesis.tres")

## Quantidade do recurso principal de cada receita (H₂, água e H₂).
var combustion_amount := 0.0
var electrolysis_amount := 0.0
var water_synthesis_amount := 0.0

@onready var confirm_erase_window: Window = $ConfirmEraseWindow
@onready var confirm_button: Button = $Confirm

func _process(_delta: float) -> void:
	_sync_visibility()
	confirm_button.disabled = not can_convert()

func _on_hydrogen_input_text_changed(new_text: String) -> void:
	combustion_amount = _parse(new_text)
	_update_outputs()

func _on_water_input_text_changed(new_text: String) -> void:
	electrolysis_amount = _parse(new_text)
	_update_outputs()

func _on_hydrogen_input_2_text_changed(new_text: String) -> void:
	water_synthesis_amount = _parse(new_text)
	oxygen_input.text = _format(WATER_SYNTHESIS.scaled_inputs(water_synthesis_amount)[&"oxygen"])
	_update_outputs()

func _on_oxygen_input_text_changed(new_text: String) -> void:
	water_synthesis_amount = _parse(new_text) / WATER_SYNTHESIS.inputs[&"oxygen"]
	hydrogen_input_2.text = _format(water_synthesis_amount)
	_update_outputs()

## Texto inválido ou negativo vale 0: um gasto negativo devolveria recurso.
func _parse(text : String) -> float:
	var value := text.to_float()
	return maxf(value, 0.0) if is_finite(value) else 0.0

func _format(value : float) -> String:
	return String.num(value, 2)

## Campos calculados. Os digitados ficam de fora para não mexer no cursor.
func _update_outputs() -> void:
	energy_output.text = _format(COMBUSTION.scaled_outputs(combustion_amount)[&"energy"])
	energy_auto_fill.text = _format(ELECTROLYSIS.scaled_inputs(electrolysis_amount)[&"energy"])
	var gases := ELECTROLYSIS.scaled_outputs(electrolysis_amount)
	hydrogen_output.text = _format(gases[&"hydrogen"])
	oxygen_output.text = _format(gases[&"oxygen"])
	water_output.text = _format(WATER_SYNTHESIS.scaled_outputs(water_synthesis_amount)[&"water"])

func _on_confirm_pressed() -> void:
	convert_materials()
	
func _on_clear_button_pressed() -> void:
	confirm_erase_window.show()

func _enter_tree() -> void:
	UIStack.register(self, _close)

func _ready() -> void:
	UIStack.watch_window(confirm_erase_window)
	_update_outputs()

func _close() -> void:
	if confirm_erase_window.visible:
		confirm_erase_window.hide()
	else:
		_on_back_button_pressed()

func _on_back_button_pressed() -> void:
	GameManager.synthesizer_requested = false
	hide()

func _on_yes_pressed() -> void:
	reset_values()
	confirm_erase_window.hide()

func _on_no_pressed() -> void:
	confirm_erase_window.hide()

## Entradas das três conversões preenchidas.
func _spend() -> Dictionary[StringName, float]:
	return _sum([COMBUSTION.scaled_inputs(combustion_amount),
		ELECTROLYSIS.scaled_inputs(electrolysis_amount),
		WATER_SYNTHESIS.scaled_inputs(water_synthesis_amount)])

## Saídas das três conversões preenchidas.
func _gain() -> Dictionary[StringName, float]:
	return _sum([COMBUSTION.scaled_outputs(combustion_amount),
		ELECTROLYSIS.scaled_outputs(electrolysis_amount),
		WATER_SYNTHESIS.scaled_outputs(water_synthesis_amount)])

func _sum(parts : Array) -> Dictionary[StringName, float]:
	var total : Dictionary[StringName, float] = {}
	for part in parts:
		for id in part:
			total[id] = total.get(id, 0.0) + part[id]
	return total

## Só converte com algo preenchido e estoque para todas as entradas.
func can_convert() -> bool:
	return combustion_amount + electrolysis_amount + water_synthesis_amount > 0.0 \
		and ResourceStore.can_afford(_spend())

func convert_materials():
	if ResourceStore.try_exchange(_spend(), _gain()):
		reset_values()

func reset_values():
	combustion_amount = 0.0
	electrolysis_amount = 0.0
	water_synthesis_amount = 0.0
	for line_edit in [hydrogen_input, water_input, hydrogen_input_2, oxygen_input]:
		line_edit.text = ""
	_update_outputs()

func _sync_visibility():
	if GameManager.synthesizer_requested == true:
		show()
	else:
		hide()
