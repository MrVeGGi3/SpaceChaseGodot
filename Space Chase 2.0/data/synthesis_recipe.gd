class_name SynthesisRecipe
extends Resource
## Uma conversão do Sintetizador, por unidade do recurso principal.

@export var id : StringName
@export var name_key : String
@export var description_key : String
## Recurso que o jogador informa; todo o resto escala a partir dele.
@export var primary_input : StringName
## Entradas por 1 unidade do recurso principal (inclui o próprio principal = 1.0).
@export var inputs : Dictionary[StringName, float] = {}
## Saídas por 1 unidade do recurso principal.
@export var outputs : Dictionary[StringName, float] = {}

func scaled_inputs(amount : float) -> Dictionary[StringName, float]:
	return _scale(inputs, amount)

func scaled_outputs(amount : float) -> Dictionary[StringName, float]:
	return _scale(outputs, amount)

func _scale(source : Dictionary[StringName, float], amount : float) -> Dictionary[StringName, float]:
	var result : Dictionary[StringName, float] = {}
	for key in source:
		result[key] = source[key] * amount
	return result
