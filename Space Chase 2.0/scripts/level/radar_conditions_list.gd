extends Node2D
## Radar da cabine: mostra o progresso das condições de vitória e permite
## depositar metal (bico, reator) e H2 (combustível).

@onready var conditions: GridContainer = $ItensToBuild/Conditions
@onready var radar_conditions_animation_player: AnimationPlayer = $RadarConditionsAnimationPlayer
@onready var radar_closed: AudioStreamPlayer = $RadarClosed

# kind -> { name_key, progress_label, deposit_button }
var _rows := {}

func _ready() -> void:
	_add_row(&"nozzle", "NOZZLE", true)
	_add_row(&"reactor", "REACTOR", true)
	_add_row(&"fuel", "FUEL", true)
	_add_row(&"robots", "FIX_ROBOTS_NECESSARY", false)

func _add_row(kind : StringName, name_key : String, can_deposit : bool) -> void:
	var name_label := Label.new()
	var progress_label := Label.new()
	conditions.add_child(name_label)
	conditions.add_child(progress_label)
	var button : Button = null
	if can_deposit:
		button = Button.new()
		button.pressed.connect(_on_deposit_pressed.bind(kind))
		conditions.add_child(button)
	else:
		conditions.add_child(Control.new()) # célula vazia da grade
	_rows[kind] = {"name_key": name_key, "name": name_label, "progress": progress_label, "button": button}

func _unhandled_input(event: InputEvent) -> void:
	if visible:
		if event is InputEventKey:
			if event.keycode == KEY_ESCAPE and event.pressed:
				get_viewport().set_input_as_handled()
				radar_closed.play()
				hide()

func _process(_delta: float) -> void:
	if not visible:
		return
	_update_row(&"nozzle", GameManager.nozzle_metal, GameManager.NOZZLE_METAL_GOAL, "kg", ResourceStore.amount(&"metal"))
	_update_row(&"reactor", GameManager.reactor_metal, GameManager.REACTOR_METAL_GOAL, "kg", ResourceStore.amount(&"metal"))
	_update_row(&"fuel", GameManager.fuel_h2, GameManager.FUEL_H2_GOAL, "L", ResourceStore.amount(&"hydrogen"))
	_update_row(&"robots", ConstructionSystem.ready_count(&"repair_robot"), GameManager.REPAIR_ROBOTS_GOAL, "", 0.0)

func _update_row(kind : StringName, current : float, goal : float, unit : String, available : float) -> void:
	var row : Dictionary = _rows[kind]
	var done := current >= goal
	row.name.text = ("✔ " if done else "") + tr(row.name_key)
	row.progress.text = "%d/%d %s" % [mini(int(current), int(goal)), int(goal), unit]
	row.progress.modulate = Color.GREEN if done else Color.WHITE
	if row.button:
		row.button.text = tr("DEPOSIT")
		row.button.disabled = done or available <= 0.0

func _on_deposit_pressed(kind : StringName) -> void:
	GameManager.deposit(kind)

func _play_radar_animation():
	radar_conditions_animation_player.play("open_radar")

func _on_close_radar_pressed() -> void:
	radar_closed.play()
	radar_conditions_animation_player.play("close_radar")
