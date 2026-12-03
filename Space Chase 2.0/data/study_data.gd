class_name StudyData
extends Resource
## Uma área de estudo (Metalurgia, Botânica, Eletrônica).

@export var id : StringName
@export var title_key : String
## XP para sair de cada nível: índice 0 = nível 0 → 1.
@export var xp_per_level : Array[float] = []
## Faixa [mín, máx] do bônus em cada nível (índice 0 = nível 0, sem bônus).
@export var bonus_ranges : Array[Vector2i] = []
## Minutos com o painel aberto até ativar o foco.
@export var focus_minutes : float = 50.0
## Multiplicador de XP com o foco ativo.
@export var focus_multiplier : float = 2.0

func max_level() -> int:
	return bonus_ranges.size() - 1

func xp_for_level(level : int) -> float:
	return xp_per_level[mini(level, xp_per_level.size() - 1)]

func roll_bonus(level : int) -> float:
	var r : Vector2i = bonus_ranges[clampi(level, 0, max_level())]
	return randi_range(r.x, r.y)
