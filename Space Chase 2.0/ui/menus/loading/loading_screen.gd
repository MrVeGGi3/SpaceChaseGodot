extends Control

## Chaves de tradução; o Label traduz sozinho.
const CURIOSITIES : Array[String] = [
	"CURIOSITY_WATER",
	"CURIOSITY_YEAR",
	"CURIOSITY_SLEEP",
	"CURIOSITY_RADIATION",
	"CURIOSITY_GRAVITY",
	"CURIOSITY_TRAVEL",
	"CURIOSITY_TSIOLKOVSKY",
	"CURIOSITY_LAIKA",
	"CURIOSITY_MOON",
	"CURIOSITY_RASSOR",
]

@onready var curiositiesLabel: Label = $CuriositiesLabel
@onready var change_curiosity_timer: Timer = $ChangeCuriosity
@onready var change_scene_timer : Timer = $ChangeScene
@onready var loading_label: Label = $LoadingLabel

const MainLevel = "res://levels/main_level.tscn"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_show_curiosity()
	change_scene_timer.start()

func _show_curiosity():
	curiositiesLabel.text = CURIOSITIES.pick_random()
	change_curiosity_timer.start()

func _on_change_curiosity_timeout() -> void:
	_show_curiosity()

func _on_change_scene_timeout() -> void:
	get_tree().change_scene_to_file("res://levels/main_level.tscn")
