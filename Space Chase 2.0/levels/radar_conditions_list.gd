extends Node2D
## Radar da cabine: mostra o progresso das condições de vitória e permite
## depositar metal (bico, reator) e H2 (combustível).

@onready var conditions: GridContainer = $TakeOffChecklist/Conditions
@onready var radar_conditions_animation_player: AnimationPlayer = $RadarConditionsAnimationPlayer
@onready var radar_closed: AudioStreamPlayer = $RadarClosed

# kind -> { name_key, progress_label, deposit_button }
var _rows := {}

func _ready() -> void:
	UIStack.register(self, _close)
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

func _close() -> void:
	radar_closed.play()
	hide()

func _process(_delta: float) -> void:
	if not visible:
		return
	for c in GameManager.conditions():
		_update_row(c)

## O que cada depósito gasta do estoque.
const DEPOSIT_RESOURCE := {&"nozzle": &"metal", &"reactor": &"metal", &"fuel": &"hydrogen"}

func _update_row(c : Dictionary) -> void:
	var row : Dictionary = _rows[c.kind]
	row.name.text = ("✔ " if c.done else "") + tr(row.name_key)
	row.progress.text = GameManager.condition_progress(c)
	row.progress.modulate = Color.GREEN if c.done else Color.WHITE
	if row.button:
		row.button.text = tr("DEPOSIT")
		row.button.disabled = c.done or ResourceStore.amount(DEPOSIT_RESOURCE[c.kind]) <= 0.0

func _on_deposit_pressed(kind : StringName) -> void:
	GameManager.deposit(kind)

func _play_radar_animation():
	radar_conditions_animation_player.play("open_radar")

func _on_close_radar_pressed() -> void:
	radar_closed.play()
	radar_conditions_animation_player.play("close_radar")
