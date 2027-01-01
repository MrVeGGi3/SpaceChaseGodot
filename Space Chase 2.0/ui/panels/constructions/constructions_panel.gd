extends Control
## Painel de Obras: um card (construction_card.tscn) por tipo, com resumo dos estados
## (GDD fig. 2.7): prontas (verde), em obra com % (amarelo), quebradas com % (vermelho).

const READY_COLOR := Color(0.30, 0.78, 0.35)
const BUILDING_COLOR := Color(0.95, 0.80, 0.20)
const BROKEN_COLOR := Color(1.0, 0.45, 0.38)
## Atualiza a % das obras enquanto o painel está aberto (segundos reais).
const REFRESH_SECONDS := 0.5

var cards : Dictionary[StringName, ConstructionCard] = {}
var _since_refresh := 0.0

func _ready() -> void:
	UIStack.register(self)
	for card : ConstructionCard in $Center/Panel/Box/Cards.get_children():
		cards[card.id] = card
		card.build_pressed.connect(_build)
	ConstructionSystem.registry_changed.connect(refresh)
	visibility_changed.connect(refresh)
	refresh()

func _process(delta : float) -> void:
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH_SECONDS:
		refresh()

func refresh() -> void:
	_since_refresh = 0.0
	for id in cards:
		cards[id].refresh(summary_bbcode(id))

func _build(id : StringName) -> void:
	var placer : BuildPlacer = get_tree().get_first_node_in_group(&"build_placer")
	placer.start(id)

## Contagem por estado de um tipo: prontas, em obra (com a maior %) e quebradas
## (com a maior % de conserto). Só entram estados presentes.
static func summary(id : StringName) -> Dictionary:
	var result := {}
	for c in ConstructionSystem.placed(id):
		var key : StringName
		var ratio := 0.0
		match c.state:
			Construction.State.ACTIVE:
				key = &"ready"
			Construction.State.PENDING, Construction.State.BUILDING:
				key = &"building"
				ratio = c.build_ratio()
			Construction.State.BROKEN, Construction.State.REPAIRING:
				key = &"broken"
				ratio = c.repair_progress / c.repair_minutes()
			_:
				continue
		var entry : Dictionary = result.get(key, {"count": 0, "percent": 0})
		entry.count += 1
		entry.percent = maxi(entry.percent, floori(ratio * 100.0))
		result[key] = entry
	return result

func summary_bbcode(id : StringName) -> String:
	var s := summary(id)
	var lines : PackedStringArray = []
	if s.has(&"ready"):
		lines.append(_line(READY_COLOR, tr("CONS_STATUS_READY") % s.ready.count))
	if s.has(&"building"):
		lines.append(_line(BUILDING_COLOR, tr("CONS_STATUS_BUILDING") % [s.building.count, s.building.percent]))
	if s.has(&"broken"):
		lines.append(_line(BROKEN_COLOR, tr("CONS_STATUS_BROKEN") % [s.broken.count, s.broken.percent]))
	return "\n".join(lines)

func _line(color : Color, text : String) -> String:
	return "[color=#%s]• %s[/color]" % [color.to_html(false), text]
