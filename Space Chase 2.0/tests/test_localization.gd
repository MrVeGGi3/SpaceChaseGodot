extends TestCase
## Textos das cenas são chaves de tradução (Fase 2.8): o Godot traduz sozinho e
## reage à troca de idioma. Garante que toda chave usada existe em todos os idiomas
## e que nenhum nó com chave está com a tradução automática desligada.

const LOCALES := ["en", "pt_BR", "cmn", "es", "ru"]
const KEY := "^[A-Z][A-Z0-9_]+$"
## Textos em maiúsculas que não são chaves (fórmulas e siglas iguais em todo idioma).
const LITERALS := ["H2", "O2", "OK"]

var _key_re := RegEx.create_from_string(KEY)

func _scenes(dir : String) -> PackedStringArray:
	var out := PackedStringArray()
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_scenes(dir + "/" + d))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"):
			out.append(dir + "/" + f)
	return out

func _texts(node : Node, path : String, out : Array) -> void:
	for prop in ["text", "title"]:
		if not (prop in node and node.get(prop) is String):
			continue
		var value : String = node.get(prop).strip_edges()
		if _key_re.search(value) and value not in LITERALS:
			out.append([node, path, value])
	for child in node.get_children():
		_texts(child, path + "/" + child.name, out)

func _translation_disabled(node : Node) -> bool:
	while node:
		match node.auto_translate_mode:
			Node.AUTO_TRANSLATE_MODE_DISABLED:
				return true
			Node.AUTO_TRANSLATE_MODE_ALWAYS:
				return false
		node = node.get_parent()
	return false

func test_scene_keys_exist_and_auto_translate() -> void:
	var previous := TranslationServer.get_locale()
	var checked := 0
	var scene_paths := PackedStringArray()
	for dir in ["res://entities", "res://levels", "res://ui"]:
		scene_paths.append_array(_scenes(dir))
	for scene_path in scene_paths:
		var root : Node = load(scene_path).instantiate()
		var found := []
		_texts(root, scene_path.get_file(), found)
		for item in found:
			checked += 1
			assert_false(_translation_disabled(item[0]), "%s: tradução desligada" % item[1])
			for locale in LOCALES:
				TranslationServer.set_locale(locale)
				if TranslationServer.translate(item[2]) == item[2]:
					fail("%s: chave %s sem tradução em %s" % [item[1], item[2], locale])
		root.free()
	TranslationServer.set_locale(previous)
	assert_true(checked > 60, "esperava muitas chaves nas cenas, achou %d" % checked)

func test_key_changes_with_locale() -> void:
	var previous := TranslationServer.get_locale()
	var label := Label.new()
	label.text = "PAUSE"
	tree.root.add_child(label)
	TranslationServer.set_locale("en")
	var en := label.atr(label.text)
	TranslationServer.set_locale("pt_BR")
	var pt := label.atr(label.text)
	assert_true(en != pt and en != "PAUSE", "PAUSE: en=%s pt=%s" % [en, pt])
	label.free()
	TranslationServer.set_locale(previous)

## QA #6: espaço ou tab no começo/fim de uma célula aparece desalinhado na tela.
func test_csv_cells_have_no_surrounding_whitespace() -> void:
	var file := FileAccess.open("res://localization/space_chase.csv", FileAccess.READ)
	while not file.eof_reached():
		var row := file.get_csv_line()
		for i in row.size():
			if row[i] != row[i].strip_edges():
				fail("%s, coluna %d: espaço sobrando em \"%s\"" % [row[0], i, row[i]])

## QA #6: em ru os rótulos do HUD estavam trocados ("Назад" no Construir).
func test_hud_labels_in_russian() -> void:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("ru")
	assert_eq(String(TranslationServer.translate("HUD_BUILD")), "Строить")
	assert_eq(String(TranslationServer.translate("STUDIES_TITLE")), "Исследования")
	TranslationServer.set_locale(previous)

## QA #10: o painel do sintetizador e o carregamento tinham textos fixos em português.
func test_synthesizer_and_loading_have_no_fixed_text() -> void:
	const UNITS := ["L", "A/h", "+"]
	for scene_path in ["res://ui/panels/synthesizer/synthesizer_panel.tscn", "res://ui/menus/loading/loading_screen.tscn"]:
		var root : Node = load(scene_path).instantiate()
		for node in root.find_children("*", "", true, false):
			if not (node is Label or node is Button or node is Window):
				continue
			var text : String = (node.title if node is Window else node.text).strip_edges()
			if text != "" and text not in UNITS and not _key_re.search(text):
				fail("%s: texto fixo \"%s\"" % [scene_path.get_file(), text])
		root.free()
	var previous := TranslationServer.get_locale()
	for key in load("res://ui/menus/loading/loading_screen.gd").CURIOSITIES:
		for locale in LOCALES:
			TranslationServer.set_locale(locale)
			assert_false(TranslationServer.translate(key) == key, "%s sem tradução em %s" % [key, locale])
	TranslationServer.set_locale(previous)
