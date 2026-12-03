class_name DifficultyProfile
extends Resource
## Um nível de dificuldade (GDD: Relax, Moderado, Realístico, Interestelar).
## Os campos são multiplicadores sobre o balanceamento base (1.0 = Moderado).

@export var id : StringName
## Chaves de tradução do nome e da descrição.
@export var name_key : String
@export var description_key : String

@export_group("Jogador")
## Perda dos status por minuto (fome, sede, sono, sanidade).
@export var vitals_loss : float = 1.0
## Perda do tanque de O2 fora da nave.
@export var oxygen_tank_loss : float = 1.0
## Minutos com um status em zero até morrer.
@export var death_minutes : float = 1.0

@export_group("Recursos")
## Recursos do começo da partida.
@export var start_resources : float = 1.0
## Gasto de recursos: O2 da nave, comida e água das ações.
@export var resource_use : float = 1.0

@export_group("Construções")
## Tempo de conserto.
@export var repair_minutes : float = 1.0
## Tempo até a construção precisar de manutenção.
@export var maintenance_interval : float = 1.0

@export_group("Imprevistos")
## Imprevistos esperados por dia de jogo (0 = nenhum). Usado pelo EventDirector.
@export var events_per_day : float = 0.0
## Gravidade máxima dos imprevistos sorteados (1 = leve, 3 = grave).
@export_range(0, 3) var max_event_severity : int = 0

@export_group("Final")
## Libera o final extra do GDD ao vencer ("" = nenhum).
@export var extra_ending : StringName
