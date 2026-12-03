class_name ProductionData
extends Resource
## O que uma construção produz enquanto está ativa.

## Recurso produzido (id do ResourceStore: oxygen, hydrogen, energy, metal, water, organics).
@export var resource_id : StringName
## Produção por minuto de jogo. Se rate_max > rate_min, cada instância sorteia uma taxa nessa faixa.
@export var rate_min : float = 0.0
@export var rate_max : float = 0.0
## Quanto precisa acumular para o botão de coleta aparecer.
@export var min_collect : float = 0.0
## Teto acumulado dentro da construção (sem contar bônus de estudo).
@export var max_storage : float = 0.0
## Se verdadeiro, vai direto para o estoque (sem coleta manual).
@export var auto_deposit : bool = false
## Gasto por minuto de jogo enquanto produz (id do ResourceStore -> quantidade).
## Sem estoque para o gasto do tick, não produz nesse tick.
@export var consumption : Dictionary[StringName, float] = {}
## Saídas extras por minuto, direto no estoque, mesmo com o acumulado cheio
## (ex.: a hidropônica libera O₂ pela fotossíntese).
@export var extra_outputs : Dictionary[StringName, float] = {}
## Horas em que produz: [início, fim). Vector2i(0, 24) = o dia todo.
@export var active_hours : Vector2i = Vector2i(0, 24)
## Estudo cujo bônus soma ao teto acumulado (vazio = nenhum).
@export var bonus_study : StringName
## O bônus do estudo também acelera a produção, na mesma proporção em que sobe o teto
## (Botânica, GDD: "aumenta a geração"). Ex.: teto 14 + bônus 7 → produz 1,5×.
@export var bonus_boosts_rate : bool = false

func roll_rate() -> float:
	if rate_max > rate_min:
		return randf_range(rate_min, rate_max)
	return rate_min

func is_active_at(hour : int) -> bool:
	return hour >= active_hours.x and hour < active_hours.y
