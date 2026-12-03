class_name VitalsConfig
extends Resource
## Balanceamento dos status do jogador. Ids: satiety, hydration, rest, sanity, oxygen_tank.

## Perda por minuto de jogo (oxygen_tank fica de fora: depende de estar dentro/fora).
@export var loss_per_minute : Dictionary[StringName, float] = {}
## Minutos com o status em zero até o Game Over.
@export var death_minutes : Dictionary[StringName, float] = {}

@export_group("Oxigênio")
## Perda do tanque por minuto fora da nave.
@export var oxygen_tank_loss_outside : float = 0.27
## Recarga do tanque por minuto dentro da nave (gasta O2 do estoque na mesma quantidade).
@export var oxygen_tank_gain_inside : float = 5.0
## Consumo de O2 do estoque por minuto dentro da nave.
@export var ship_oxygen_use : float = 0.1

@export_group("Ações na nave")
@export var eat_gain : float = 50.0
@export var eat_cost : Dictionary[StringName, float] = {}
@export var drink_gain : float = 50.0
@export var drink_cost : Dictionary[StringName, float] = {}
@export var music_gain : float = 20.0
## Minutos dormidos por ponto de descanso que falta para 100.
@export var sleep_minutes_per_point : float = 16.0
