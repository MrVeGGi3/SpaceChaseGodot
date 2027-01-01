extends Node2D
## Radar da cabine: mostra o progresso das condições de vitória e permite
## depositar metal (bico, reator) e H2 (combustível).

@onready var conditions: GridContainer = $TakeOffChecklist/Conditions
@onready var radar_conditions_animation_player: AnimationPlayer = $RadarConditionsAnimationPlayer
@onready var radar_closed: AudioStreamPlayer = $RadarClosed

const ROW_FONT_SIZE := 20

# kind -> { name_key, progress_label, deposit_button }
var _rows := {}

func _ready() -> void:
	UIStack.register(self, _close)
	_add_row(&"nozzle", "NOZZLE", true)
	_add_row(&"reactor", "REACTOR", true)
	_add_row(&"fuel", "FUEL", true)
	_add_row(&"robots", "FIX_ROBOTS_NECESSARY", false)

func _add_row(kind : StringName, name_key : String, can_deposit : bool) -> void:
	var icon := RequirementRow.make_icon(kind, 28)
	conditions.add_child(icon)
	# ✔ sobre o ícone quando a meta é cumprida: uma coluna a mais não cabe no círculo.
	var mark := CheckMark.new()
	mark.done = true
	mark.hide()
	mark.size = Vector2(18, 18)
	mark.position = Vector2(12, 12)
	icon.add_child(mark)
	var name_label := Label.new()
	name_label.mouse_filter = Control.MOUSE_FILTER_STOP # para a dica
	name_label.tooltip_text = RequirementRow.HINTS[kind]
	var progress_label := Label.new()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label in [name_label, progress_label]:
		label.add_theme_font_size_override("font_size", ROW_FONT_SIZE)
	conditions.add_child(name_label)
	conditions.add_child(progress_label)
	var button : Button = null
	if can_deposit:
		button = Button.new()
		button.add_theme_font_size_override("font_size", ROW_FONT_SIZE)
		button.pressed.connect(_on_deposit_pressed.bind(kind))
		conditions.add_child(button)
	else:
		conditions.add_child(Control.new()) # célula vazia da grade
	_rows[kind] = {"mark": mark, "name_key": name_key, "name": name_label, "progress": progress_label, "button": button}

func _close() -> void:
	radar_conditions_animation_player.stop(true)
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
	row.name.text = tr(row.name_key)
	row.mark.visible = c.done
	row.progress.text = GameManager.condition_progress(c)
	row.progress.modulate = Color.GREEN if c.done else Color.WHITE
	if row.button:
		row.button.text = tr("DEPOSIT")
		row.button.disabled = c.done or ResourceStore.amount(DEPOSIT_RESOURCE[c.kind]) <= 0.0

func _on_deposit_pressed(kind : StringName) -> void:
	GameManager.deposit(kind)

## Abre com o zoom a partir do radar da cabine.
func open() -> void:
	radar_conditions_animation_player.play("open_radar")
	radar_conditions_animation_player.advance(0) # sem um quadro em tamanho cheio
	show()

func _on_close_radar_pressed() -> void:
	radar_closed.play()
	radar_conditions_animation_player.play("close_radar")
