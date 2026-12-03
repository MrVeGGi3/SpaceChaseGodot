extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var player : Player = get_tree().get_first_node_in_group("player")
@onready var main_level: Node2D = $".."
@onready var space_shuttle: Node2D = $"../SpaceShuttle"
@onready var cockpit: Node2D = $"../Cockpit"
@onready var event_director: EventDirector = $"../EventDirector"
@onready var sleep_button: Button = $SleepButton
## Imprevisto Vazamento de O₂: só aparece enquanto ele está acontecendo.
@onready var repair_leak_button: Button = $HBoxContainer/RepairLeakButton
const LEAK := &"oxygen_leak"



@export_category("Audios")
@onready var eat_light_sound: AudioStreamPlayer = $AudioManager/EatLightSound
@onready var eat_hard_sound: AudioStreamPlayer = $AudioManager/EatHardSound
@onready var drink_light_sound: AudioStreamPlayer = $AudioManager/DrinkLightSound
@onready var drink_hard_sound: AudioStreamPlayer = $AudioManager/DrinkHardSound

@export_category("Musics")
@onready var mozart: AudioStreamPlayer = $AudioManager/PianoSounds/Mozart
@onready var chopin: AudioStreamPlayer = $AudioManager/PianoSounds/Chopin
@onready var marriage: AudioStreamPlayer = $AudioManager/PianoSounds/Marriage
@onready var liszt: AudioStreamPlayer = $AudioManager/PianoSounds/Liszt

@onready var musics = [mozart, chopin, marriage, liszt]

## Objetos desenhados no fundo viram áreas clicáveis: transparentes, com brilho ciano no hover.
const HOTSPOT_COLOR := Color(0.35, 0.95, 1.0)

static func hotspot_styles() -> Dictionary:
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(HOTSPOT_COLOR, 0.12)
	hover.border_color = HOTSPOT_COLOR
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(14)
	hover.shadow_color = Color(HOTSPOT_COLOR, 0.45)
	hover.shadow_size = 10
	var pressed := hover.duplicate()
	pressed.bg_color = Color(HOTSPOT_COLOR, 0.25)
	var empty := StyleBoxEmpty.new()
	return {&"normal": empty, &"focus": empty, &"disabled": empty, &"hover": hover, &"pressed": pressed, &"hover_pressed": pressed}

func _style_hotspots() -> void:
	var styles := hotspot_styles()
	for button in get_tree().get_nodes_in_group(&"interior_hotspot"):
		for state in styles:
			button.add_theme_stylebox_override(state, styles[state])

func _ready() -> void:
	_style_hotspots()
	event_director.changed.connect(_update_repair_leak_button)
	ResourceStore.changed.connect(func(_id, _value): _update_repair_leak_button())
	_update_repair_leak_button()

func _update_repair_leak_button() -> void:
	var director := event_director
	repair_leak_button.visible = director.is_active(LEAK)
	if repair_leak_button.visible:
		var event := director.data(LEAK)
		repair_leak_button.text = tr("EVENT_REPAIR_LEAK") % [event.repair_cost.get(&"metal", 0.0)]
		repair_leak_button.disabled = not director.can_repair(LEAK)

func _on_repair_leak_button_pressed() -> void:
	event_director.repair(LEAK)

	
func _on_eat_button_pressed() -> void:
	_play_eat_sound()
	main_level.survival_system.eat()

func _on_drink_button_pressed() -> void:
	_play_drink_sound()
	main_level.survival_system.drink()


func _on_sleep_button_pressed() -> void:
	sleep()


func _on_fun_button_pressed() -> void:
	main_level.survival_system.play_music()
	_play_music_sound()


func _on_go_cabin_button_pressed() -> void:
	visible = false
	cockpit.show()


func _on_go_out_button_pressed() -> void:
	visible = false
	player.show()
	GameManager.is_player_outside = true
	space_shuttle.show()


## Dorme até recuperar todo o descanso; o tempo passa pelo TimeManager.
func sleep() -> void:
	animation_player.play("sleep")
	main_level.survival_system.sleep()

func _show_player_and_shuttle():
	player.show()
	space_shuttle.show()

func _play_drink_sound():
	if player.vitals.value(&"hydration") > 50.0:
		drink_light_sound.play()
	else:
		drink_hard_sound.play()

func _play_eat_sound():
	if player.vitals.value(&"satiety") > 50.0:
		eat_light_sound.play()
	else:
		eat_hard_sound.play()

func _play_music_sound():
	var mus_index = randi_range(0,3)
	musics[mus_index].play()
