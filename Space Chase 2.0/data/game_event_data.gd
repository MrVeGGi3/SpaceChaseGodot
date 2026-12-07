class_name GameEventData
extends Resource
## Um imprevisto (GDD: Dificuldade). Sorteado pelo EventDirector conforme o perfil:
## `events_per_day` dá a frequência e `max_event_severity` limita a gravidade.
## Os efeitos são combináveis: quebrar construções no início, parar construções
## enquanto dura e drenar recursos por minuto.

@export var id : StringName
## Chaves de tradução do nome e da descrição (aviso no HUD).
@export var name_key : String
@export var description_key : String
## Ícone do aviso no HUD (vazio = "⚠").
@export var icon : Texture2D
## 1 = leve, 2 = médio, 3 = grave.
@export_range(1, 3) var severity : int = 1
## Quanto dura, em minutos de jogo (ignorado com `until_repaired`).
@export var duration_minutes : float = 60.0

## Só acontece nestas dificuldades (ids de DifficultyProfile; vazio = todas que a gravidade permite).
@export var only_difficulties : Array[StringName] = []

@export_group("Conserto")
## Só acaba quando o jogador conserta (EventDirector.repair), em vez de passar o tempo.
@export var until_repaired : bool = false
## Custo do conserto (id do ResourceStore -> quantidade).
@export var repair_cost : Dictionary[StringName, float] = {}
## Minutos de jogo que o conserto leva (o tempo passa, como dormir).
@export var repair_minutes : float = 0.0

@export_group("Construções")
## Ids das construções atingidas (vazio = todas).
@export var targets : Array[StringName] = []
## Chance de cada construção atingida e pronta quebrar no início do evento.
@export_range(0.0, 1.0) var break_chance : float = 0.0
## Máximo de construções quebradas por evento (0 = sem limite).
@export var max_breaks : int = 0
## As construções atingidas param (sem produção, sem abrir) enquanto o evento dura.
@export var halts_targets : bool = false

@export_group("Recursos")
## Perda por minuto enquanto dura (id do ResourceStore -> quantidade).
@export var resource_drain : Dictionary[StringName, float] = {}

func allowed_in(difficulty_id : StringName) -> bool:
	return only_difficulties.is_empty() or difficulty_id in only_difficulties

func affects(construction_id : StringName) -> bool:
	return targets.is_empty() or construction_id in targets
