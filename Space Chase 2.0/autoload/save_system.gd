extends Node
## Save versionado em user://saves/slot_<n>.json (ADR-002).
## Só agrega: cada parte do jogo sabe se serializar com to_dict()/from_dict().
##
## Partes fixas: TimeManager, ResourceStore, GameManager e ConstructionSystem.
## Partes que vivem na cena (jogador, estudos) entram no grupo PERSIST_GROUP e
## expõem `persist_key()` (caminho com pontos, ex.: "studies.botany"),
## `to_dict()` e `from_dict(data)`.
## As construções são recriadas dentro do nó do grupo WORLD_GROUP (o nível).

const VERSION := 1
## Variável para os testes usarem outra pasta e nunca tocarem nos saves do jogador.
var save_dir := "user://saves"
const SLOT_COUNT := 3
const PERSIST_GROUP := &"persist"
const WORLD_GROUP := &"world"
## Finais já vistos: fora dos slots, valem para o jogo todo (ConfigFile).
const ENDINGS_SECTION := "endings"
var endings_path := "user://endings.cfg"

func slot_path(slot : int) -> String:
	return "%s/slot_%d.json" % [save_dir, slot + 1]

func has_save(slot : int) -> bool:
	return not read(slot).is_empty()

## Grava o estado atual no slot. Escrita atômica: .tmp e depois renomeia.
func save(slot : int) -> bool:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível salvar em %s: %s" % [tmp, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(JSON.stringify(collect(), "\t"))
	file.close()
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_error("Não foi possível substituir %s: %s" % [path, error_string(err)])
		DirAccess.remove_absolute(tmp)
		return false
	return true

## Carrega o slot sobre o jogo em andamento. Falso se o slot estiver vazio ou inválido.
func load_slot(slot : int) -> bool:
	var data := read(slot)
	if data.is_empty():
		push_warning("Slot %d vazio ou inválido; nada carregado." % (slot + 1))
		return false
	apply(data)
	return true

## Lê e migra o slot. Dicionário vazio se não existir ou estiver corrompido.
func read(slot : int) -> Dictionary:
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var text := FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(text)
	if not data is Dictionary:
		push_warning("Save inválido em %s" % path)
		return {}
	data = migrate(data)
	if data.is_empty():
		push_warning("Versão de save não suportada em %s" % path)
	return data

func delete(slot : int) -> void:
	DirAccess.remove_absolute(slot_path(slot))

# ---------------------------------------------------------------- finais

## Marca um final como visto. Falso se não conseguiu gravar.
func unlock_ending(id : StringName) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(endings_path)
	cfg.set_value(ENDINGS_SECTION, String(id), true)
	return cfg.save(endings_path) == OK

## Ids dos finais já vistos (vazio se nenhum ou se o arquivo não existe).
func unlocked_endings() -> Array[StringName]:
	var out : Array[StringName] = []
	var cfg := ConfigFile.new()
	if cfg.load(endings_path) != OK or not cfg.has_section(ENDINGS_SECTION):
		return out
	for key in cfg.get_section_keys(ENDINGS_SECTION):
		if cfg.get_value(ENDINGS_SECTION, key, false):
			out.append(StringName(key))
	return out

# ---------------------------------------------------------------- montagem

func collect() -> Dictionary:
	var data := {
		"version": VERSION,
		"meta": {
			"saved_at": Time.get_datetime_string_from_system(),
			"difficulty": GameManager.difficulty,
			"days_survived": TimeManager.days_survived(),
		},
		"time": TimeManager.to_dict(),
		"resources": ResourceStore.to_dict(),
		"victory": GameManager.victory_to_dict(),
		"constructions": ConstructionSystem.to_array(),
		"stats": GameManager.stats_to_dict(),
	}
	for node in get_tree().get_nodes_in_group(PERSIST_GROUP):
		_set_path(data, node.persist_key(), node.to_dict())
	return data

func apply(data : Dictionary) -> void:
	var meta : Dictionary = data.get("meta", {})
	# vazio ou desconhecido (saves antigos) vira Moderado no setter
	GameManager.difficulty = str(meta.get("difficulty", ""))
	TimeManager.from_dict(data.get("time", {}))
	ResourceStore.from_dict(data.get("resources", {}))
	GameManager.victory_from_dict(data.get("victory", {}))
	GameManager.stats_from_dict(data.get("stats", {}))
	for node in get_tree().get_nodes_in_group(PERSIST_GROUP):
		node.from_dict(_get_path(data, node.persist_key()))
	var world := get_tree().get_first_node_in_group(WORLD_GROUP)
	if world == null:
		push_error("Nenhum nó no grupo '%s' para receber as construções." % WORLD_GROUP)
	else:
		ConstructionSystem.load_array(data.get("constructions", []), world)

func _set_path(data : Dictionary, key : String, value) -> void:
	var parts := key.split(".")
	var target := data
	for i in parts.size() - 1:
		if not target.get(parts[i]) is Dictionary:
			target[parts[i]] = {}
		target = target[parts[i]]
	target[parts[-1]] = value

func _get_path(data : Dictionary, key : String) -> Dictionary:
	var value = data
	for part in key.split("."):
		if not value is Dictionary:
			return {}
		value = value.get(part, {})
	return value if value is Dictionary else {}

# ---------------------------------------------------------------- migração

## Sobe um save antigo até VERSION. Dicionário vazio se a versão for desconhecida.
func migrate(data : Dictionary) -> Dictionary:
	var version := int(data.get("version", 0))
	if version > VERSION:
		return {}
	if version == 0:
		data = _migrate_0_to_1(data)
	return data

## v0 = formato da Fase 1 (sem "version", campos com nomes antigos).
func _migrate_0_to_1(old : Dictionary) -> Dictionary:
	var p : Dictionary = old.get("player", {})
	var pos : Dictionary = p.get("position", {})
	var res : Dictionary = old.get("resources", {}).duplicate()
	if res.has("hidrogen"):
		res["hydrogen"] = res["hidrogen"]
		res.erase("hidrogen")
	var real : Dictionary = old.get("time_var", {})
	var studies := {}
	for pair in [["botany", "botanics_studies"], ["electronics", "electronics_studies"], ["metallurgy", "mechanics_studies"]]:
		var s : Dictionary = old.get(pair[1], {})
		studies[pair[0]] = {
			"level": s.get("actual_level", 0),
			"xp": s.get("actual_experience", 0.0),
			"focus_minutes": s.get("current_time_focus", 0.0),
			"bonus": s.get("current_bonus", 0.0),
		}
	return {
		"version": 1,
		"meta": {
			"saved_at": "%04d-%02d-%02dT%02d:%02d:00" % [
				int(real.get("t_year", 0)), int(real.get("t_month", 0)), int(real.get("t_day", 0)),
				int(real.get("t_hour", 0)), int(real.get("t_minutes", 0))],
			"difficulty": str(old.get("gametype", {}).get("type", "")),
		},
		"time": old.get("gametime", {}),
		"resources": res,
		"victory": old.get("ship", {}),
		"constructions": old.get("constructions", []),
		"player": {
			"x": pos.get("x", 0.0),
			"y": pos.get("y", 0.0),
			"outside": p.get("outside", true),
			"vitals": {"values": {
				"hydration": p.get("thirsty", Vitals.MAX),
				"satiety": p.get("hungry", Vitals.MAX),
				"rest": p.get("sleepy", Vitals.MAX),
				"sanity": p.get("crazyness", Vitals.MAX),
				"oxygen_tank": p.get("oxygen_tank", Vitals.MAX),
			}},
		},
		"studies": studies,
	}
