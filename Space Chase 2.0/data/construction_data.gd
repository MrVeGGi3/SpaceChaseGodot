class_name ConstructionData
extends Resource
## Dados de balanceamento de um tipo de construção (ver docs/05 - Balanceamento).

@export var id : StringName
@export var name_key : String
@export var description_key : String
## Desenho do card no painel de Obras.
@export var icon : Texture2D
@export var scene : PackedScene
## Desenho no estado quebrado (mesmo tamanho de tela do sprite normal).
@export var broken_texture : Texture2D
## Custo por recurso, ex.: {&"metal": 100.0}
@export var cost : Dictionary[StringName, float] = {}
## Minutos de trabalho do jogador para construir.
@export var build_minutes : float = 60.0
## Minutos ativos até quebrar.
@export var maintenance_interval : float = 10000.0
## Minutos de trabalho para consertar.
@export var repair_minutes : float = 100.0
## Quantidade máxima no mapa.
@export var max_count : int = 1
## Robôs recebem o bônus de Eletrônica no tempo de construção (GDD).
@export var is_robot : bool = false
## Vazio = não produz nada (robô de conserto, sintetizador).
@export var production : ProductionData
