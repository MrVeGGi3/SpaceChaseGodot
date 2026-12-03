extends Control
@onready var logo_audio : AudioStreamPlayer2D = $"LogoAudio"
const MENU = "res://ui/menus/main_menu/main_menu.tscn"
# Called when the node enters the scene tree for the first time.
func _ready():
	logo_audio.play()
	# O idioma (escolhido ou o do sistema) já foi aplicado pelo autoload Settings.
	
func _on_timer_timeout():
	get_tree().change_scene_to_file(MENU)

