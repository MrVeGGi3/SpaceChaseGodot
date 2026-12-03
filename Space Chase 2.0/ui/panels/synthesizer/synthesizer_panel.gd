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

const  HYDROGEN_TO_OXYGEN_RATIO = 0.5
const HYDROGEN_TO_ENERGY_RATE = 64.75
const WATER_TO_ENERGY_RATE = 41.6

@onready var energy_conversion : float
@onready var oxygen_conversion : float
@onready var hydrogen_conversion : float
@onready var energy_spending : float

@onready var hydrogen_value : float
@onready var hydrogen_value_2 : float
@onready var oxygen_value : float
@onready var water_value : float
@onready var water_value_2 : float

@onready var confirm_erase_window: Window = $ConfirmEraseWindow
@onready var confirm_button: Button = $Confirm

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_sync_visibility()
	confirm_button.disabled = not can_convert()

	energy_output.text = str(energy_conversion)
	energy_auto_fill.text = str(energy_spending)
	hydrogen_output.text = str(hydrogen_conversion)
	oxygen_output.text = str(oxygen_conversion)
	water_output.text = str(water_value_2)
	oxygen_input.text  = str(oxygen_value)

func _on_hydrogen_input_text_changed(new_text: String) -> void:
	hydrogen_value = float(new_text)
	energy_conversion = hydrogen_value * HYDROGEN_TO_ENERGY_RATE


func _on_water_input_text_changed(new_text: String) -> void:
	water_value = float(new_text)
	energy_spending = water_value * WATER_TO_ENERGY_RATE
	hydrogen_conversion = water_value
	oxygen_conversion = water_value/2
	

func _on_hydrogen_input_2_text_changed(new_text: String) -> void:
	hydrogen_value_2 = float(new_text)
	oxygen_value = hydrogen_value_2 * HYDROGEN_TO_OXYGEN_RATIO
	water_value_2 = hydrogen_value_2
	

func _on_oxygen_input_text_changed(new_text: String) -> void:
	oxygen_value = float(new_text)
	hydrogen_input_2.text = str(oxygen_value/HYDROGEN_TO_OXYGEN_RATIO)
	hydrogen_value_2 = oxygen_value / HYDROGEN_TO_OXYGEN_RATIO
	water_value_2 = oxygen_value * 2


func _on_confirm_pressed() -> void:
	convert_materials()
	
func _on_clear_button_pressed() -> void:
	confirm_erase_window.show()

func _enter_tree() -> void:
	UIStack.register(self, _close)

func _ready() -> void:
	UIStack.watch_window(confirm_erase_window)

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
func _spend() -> Dictionary:
	return {&"hydrogen": hydrogen_value + hydrogen_value_2, &"water": water_value,
		&"energy": energy_spending, &"oxygen": oxygen_value}

## Saídas das três conversões preenchidas.
func _gain() -> Dictionary:
	return {&"energy": energy_conversion, &"hydrogen": hydrogen_conversion,
		&"oxygen": oxygen_conversion, &"water": water_value_2}

## Só converte se houver estoque para todas as entradas preenchidas.
func can_convert() -> bool:
	return ResourceStore.can_afford(_spend())

func convert_materials():
	if ResourceStore.try_exchange(_spend(), _gain()):
		reset_values()

func reset_values():
	hydrogen_value = 0.0
	hydrogen_value_2 = 0.0
	oxygen_value = 0.0
	water_value = 0.0
	water_value_2 = 0.0
	energy_conversion = 0.0
	energy_spending = 0.0
	oxygen_conversion = 0.0
	hydrogen_conversion = 0.0
	for line_edit in [hydrogen_input, water_input, hydrogen_input_2, oxygen_input]:
		line_edit.text = ""

func _sync_visibility():
	if GameManager.synthesizer_requested == true:
		show()
	else:
		hide()
