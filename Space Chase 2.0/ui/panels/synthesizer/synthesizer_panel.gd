class_name Sintetizor
extends Node2D
## Interface do Sintetizador (a construção no mapa é SintetyzorCons).

@onready var hidrogen_input: LineEdit = $HidroToEnergy/HidrogenInput
@onready var water_input: LineEdit = $WaterToHidroAndOxi/WaterInput
@onready var hidrogen_input_2: LineEdit = $HidroOxiToWater/HidrogenInput2
@onready var oxygen_input: LineEdit = $HidroOxiToWater/OxygenInput

@onready var energy_auto_fill: LineEdit = $WaterToHidroAndOxi/EnergyAutoFill
@onready var energy_output: LineEdit = $HidroToEnergy/EnergyOutput
@onready var hidrogen_output: LineEdit = $WaterToHidroAndOxi/HidrogenOutput
@onready var oxygen_output: LineEdit = $WaterToHidroAndOxi/OxygenOutput
@onready var water_output: LineEdit = $HidroOxiToWater/WaterOutput

const  hidro_to_oxy_proportion = 0.5
const hidro_to_energy_rate = 64.75
const water_to_energy_rate = 41.6

@onready var energy_conversion : float
@onready var oxigen_conversion : float
@onready var hidrogen_conversion : float
@onready var energy_spending : float

@onready var hidrogen_value : float
@onready var hidrogen_value_2 : float
@onready var oxygen_value : float
@onready var water_value : float
@onready var water_value_2 : float

@onready var confirm_erase_window: Window = $ConfirmEraseWindow
@onready var confirm_button: Button = $Confirm

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_can_sint_ui_status()
	confirm_button.disabled = not can_convert()

	energy_output.text = str(energy_conversion)
	energy_auto_fill.text = str(energy_spending)
	hidrogen_output.text = str(hidrogen_conversion)
	oxygen_output.text = str(oxigen_conversion)
	water_output.text = str(water_value_2)
	oxygen_input.text  = str(oxygen_value)

func _on_hidrogen_input_text_changed(new_text: String) -> void:
	hidrogen_value = float(new_text)
	energy_conversion = hidrogen_value * hidro_to_energy_rate


func _on_water_input_text_changed(new_text: String) -> void:
	water_value = float(new_text)
	energy_spending = water_value * water_to_energy_rate
	hidrogen_conversion = water_value
	oxigen_conversion = water_value/2
	

func _on_hidrogen_input_2_text_changed(new_text: String) -> void:
	hidrogen_value_2 = float(new_text)
	oxygen_value = hidrogen_value_2 * hidro_to_oxy_proportion
	water_value_2 = hidrogen_value_2
	

func _on_oxygen_input_text_changed(new_text: String) -> void:
	oxygen_value = float(new_text)
	hidrogen_input_2.text = str(oxygen_value/hidro_to_oxy_proportion)
	hidrogen_value_2 = oxygen_value / hidro_to_oxy_proportion
	water_value_2 = oxygen_value * 2


func _on_confirm_pressed() -> void:
	convert_materials()
	
func _on_apagar_pressed() -> void:
	confirm_erase_window.show()

func _enter_tree() -> void:
	UIStack.register(self, _close)

func _ready() -> void:
	UIStack.watch_window(confirm_erase_window)

func _close() -> void:
	if confirm_erase_window.visible:
		confirm_erase_window.hide()
	else:
		_on_voltar_pressed()

func _on_voltar_pressed() -> void:
	GameManager.can_activate_sint_ui = false
	hide()

func _on_yes_pressed() -> void:
	reset_values()
	confirm_erase_window.hide()

func _on_no_pressed() -> void:
	confirm_erase_window.hide()

## Entradas das três conversões preenchidas.
func _spend() -> Dictionary:
	return {&"hydrogen": hidrogen_value + hidrogen_value_2, &"water": water_value,
		&"energy": energy_spending, &"oxygen": oxygen_value}

## Saídas das três conversões preenchidas.
func _gain() -> Dictionary:
	return {&"energy": energy_conversion, &"hydrogen": hidrogen_conversion,
		&"oxygen": oxigen_conversion, &"water": water_value_2}

## Só converte se houver estoque para todas as entradas preenchidas.
func can_convert() -> bool:
	return ResourceStore.can_afford(_spend())

func convert_materials():
	if ResourceStore.try_exchange(_spend(), _gain()):
		reset_values()

func reset_values():
	hidrogen_value = 0.0
	hidrogen_value_2 = 0.0
	oxygen_value = 0.0
	water_value = 0.0
	water_value_2 = 0.0
	energy_conversion = 0.0
	energy_spending = 0.0
	oxigen_conversion = 0.0
	hidrogen_conversion = 0.0
	for line_edit in [hidrogen_input, water_input, hidrogen_input_2, oxygen_input]:
		line_edit.text = ""

func check_can_sint_ui_status():
	if GameManager.can_activate_sint_ui == true:
		show()
	else:
		hide()
