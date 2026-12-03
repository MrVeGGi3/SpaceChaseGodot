extends Control

@onready var player : Player = get_tree().get_first_node_in_group("player")
@onready var hour_label = $HourLabel
@onready var date_label = $DateLabel

#labels
@onready var water_label = $ResourcesBackground/WaterVBoxContainer/Water
@onready var o2_label = $ResourcesBackground/O2VBoxContainer/O2
@onready var h2_label = $ResourcesBackground/H2VBoxContainer/H2
@onready var energy_label = $ResourcesBackground/EnergyVBoxContainer/Energy
@onready var metal_label = $ResourcesBackground/MetalVBoxContainer/Metal
@onready var organics_label = $ResourcesBackground/FoodVBoxContainer/Food

@onready var hydration_bar: ProgressBar = $HydrationVBoxContainer/HydrationProgressBar
@onready var satiety_bar: ProgressBar = $SatietyVBoxContainer/SatietyProgressBar
@onready var oxygen_bar: ProgressBar = $OxygenVBoxContainer/OxygenProgressBar
@onready var rest_bar: ProgressBar = $RestVBoxContainer/RestProgressBar
@onready var sanity_bar: ProgressBar = $SanityVBoxContainer/SanityProgressBar
@onready var time_scale_label: Label = $TimeScaleLabel
## Imprevistos em andamento (EventDirector).
@onready var event_label: Label = $EventLabel

@onready var play_time_button: Button = $GameTimeDisplayBackground/TimeDisplay/PlayTime
@onready var pause_time_button: Button = $GameTimeDisplayBackground/TimeDisplay/PauseTime
@onready var accelerate_time_button: Button = $GameTimeDisplayBackground/TimeDisplay/AccelerateTime

@export var constructions_panel : Control
@export var studies_panel : Control
@onready var status_animation: AnimationPlayer = $StatusAnimation

@export var studies_sound : AudioStreamPlayer
@export var constructions_sound : AudioStreamPlayer
@export var time_sound : AudioStreamPlayer
# Called when the node enters the scene tree for the first time.
func _ready():
	ResourceStore.changed.connect(_on_resource_changed)
	player.vitals.changed.connect(_on_vital_changed)
	for id in Vitals.IDS:
		_on_vital_changed(id, player.vitals.value(id))
	for id in ResourceStore.IDS:
		_on_resource_changed(id, ResourceStore.amount(id))

func _on_vital_changed(id : StringName, value : float) -> void:
	match id:
		&"hydration": hydration_bar.value = floori(value)
		&"satiety": satiety_bar.value = floori(value)
		&"oxygen_tank": oxygen_bar.value = floori(value)
		&"rest": rest_bar.value = floori(value)
		&"sanity": sanity_bar.value = floori(value)

## Mostra os imprevistos em andamento; some quando não há nenhum.
func show_events(events : Array[GameEventData]) -> void:
	var lines : PackedStringArray = []
	for event in events:
		lines.append("⚠ %s: %s" % [tr(event.name_key), tr(event.description_key)])
	event_label.text = "\n".join(lines)
	event_label.visible = not lines.is_empty()

func _on_resource_changed(id : StringName, value : float) -> void:
	match id:
		&"water": water_label.text = "%d L" % value
		&"oxygen": o2_label.text = "%d L" % value
		&"hydrogen": h2_label.text = "%d L" % value
		&"energy": energy_label.text = "%d A/h" % value
		&"metal": metal_label.text = "%d Kg" % value
		&"organics": organics_label.text = "%d Kg" % value

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):

	hour_label.text = "%02d:%02d" % [TimeManager.hour, TimeManager.minute]
	date_label.text = "%02d/%02d" % [TimeManager.day, TimeManager.month]
	
	
	time_scale_label.text = tr("TIME_SCALE") + ("0 x" if TimeManager.paused else "%d x" % TimeManager.speed)
	#A amostra dos status do player serão mostrados em 4 cores diferentes:
	#Verde = Ok, Amarelo = Mais ou Menos, Vermelho = Risco, Preto = Prestes ao Game Over
	#Condições de Game Over:
	#Thirsty em Preto com mais de 3 dias
	#Hungry com mais de 7 dias
	#Oxigen com mais de 5 minutos
	#Crazyness com mais de 14 dias
	#Sleepy com mais de 10 dias

	

func _on_play_time_pressed() -> void:
	_play_time_sound()
	TimeManager.paused = false
	TimeManager.speed_index = 0

func _on_pause_time_pressed() -> void:
	_play_time_sound()
	TimeManager.paused = true
	
func _on_accelerate_time_pressed() -> void:
	_play_time_sound()
	TimeManager.paused = false
	TimeManager.cycle_speed()
		
func _on_construction_button_pressed() -> void:
	constructions_sound.play()
	constructions_panel.show()

func _on_studies_button_pressed() -> void:
	studies_sound.play()
	studies_panel.show()

func _play_time_sound():
	time_sound.play()
	
func play_status_animation(animation : String):
	status_animation.play(animation)
