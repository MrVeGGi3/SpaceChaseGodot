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

## B36: na Web não há fonte do sistema; todo texto precisa de glifo no próprio jogo.
func test_every_font_covers_all_languages() -> void:
	var fallback = tree.root.get_node("FontFallback")
	var used := {}
	var re := RegEx.create_from_string("res://assets/fonts/[^\"]+")
	for dir in ["res://entities", "res://levels", "res://ui"]:
		_fonts_used(dir, re, used)
	assert_true(used.size() >= 7, "achou as fontes das cenas")
	var fonts : Array[Font] = [ThemeDB.fallback_font]
	for path in used:
		var font : FontFile = load(path)
		assert_true(font in fallback.GAME_FONTS, "%s sem fonte reserva" % path)
		fonts.append(font)
	var previous := TranslationServer.get_locale()
	var file := FileAccess.open("res://localization/space_chase.csv", FileAccess.READ)
	var header := file.get_csv_line()
	var chars := {} # idioma → caracteres usados
	while not file.eof_reached():
		var row := file.get_csv_line()
		for i in range(1, row.size()):
			for c in row[i]:
				chars.get_or_add(header[i], {})[c] = true
	assert_eq(chars.size(), LOCALES.size())
	var button := Button.new()
	button.text = "OK"
	button.add_theme_font_override("font", load("res://assets/fonts/space_age.ttf"))
	tree.root.add_child(button)
	TranslationServer.set_locale("en")
	await wait_frames(1)
	var height := button.get_combined_minimum_size().y
	for locale in chars:
		TranslationServer.set_locale(locale)
		await wait_frames(1)
		# As fontes decorativas não têm "₂" nem todo acento: nos idiomas latinos
		# vale o que cada nó mostra (test_scene_texts_have_glyphs).
		for font in (fonts if locale in fallback.LOCALES else [ThemeDB.fallback_font]):
			var missing := ""
			for c in chars[locale]:
				if c.unicode_at(0) > 32 and not _has_glyph(font, c.unicode_at(0)):
					missing += c
			assert_eq(missing, "", "%s: %s sem glifos" % [locale, font.resource_path])
		if locale in ["pt_BR", "es"]:
			assert_eq(button.get_combined_minimum_size().y, height, "%s: altura não muda" % locale)
			assert_true(ThemeDB.fallback_font.fallbacks.is_empty(), "%s sem reserva" % locale)
	button.free()
	TranslationServer.set_locale(previous)

## B36: o texto de cada nó das cenas tem glifo na fonte que o nó usa.
func test_scene_texts_have_glyphs() -> void:
	var previous := TranslationServer.get_locale()
	var checked := 0
	for dir in ["res://entities", "res://ui", "res://levels"]:
		for scene_path in _scenes(dir):
			var root : Node = load(scene_path).instantiate()
			var found := []
			_texts(root, scene_path.get_file(), found)
			for item in found:
				if not (item[0] is Label or item[0] is Button):
					continue
				var font := _node_font(item[0])
				for locale in LOCALES:
					TranslationServer.set_locale(locale)
					for c in String(TranslationServer.translate(item[2])):
						checked += 1
						if c.unicode_at(0) > 32 and not _has_glyph(font, c.unicode_at(0)):
							fail("%s em %s: falta \"%s\" em %s" % [item[1], locale, c, font.resource_path])
			root.free()
	TranslationServer.set_locale(previous)
	assert_true(checked > 500, "conferiu %d caracteres" % checked)

## Fonte do nó fora da árvore: a própria, a do tema dele ou do pai, ou a padrão.
func _node_font(control : Control) -> Font:
	if control.has_theme_font_override("font"):
		return control.get_theme_font("font")
	var type := "Button" if control is Button else "Label"
	var node : Node = control
	while node is Control:
		if node.theme and node.theme.has_font("font", type):
			return node.theme.get_font("font", type)
		if node.theme and node.theme.default_font:
			return node.theme.default_font
		node = node.get_parent()
	return ThemeDB.fallback_font

func _has_glyph(font : Font, code : int) -> bool:
	return font.has_char(code) or font.fallbacks.any(func(f): return f.has_char(code))

func _fonts_used(dir : String, re : RegEx, out : Dictionary) -> void:
	for d in DirAccess.get_directories_at(dir):
		_fonts_used(dir + "/" + d, re, out)
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() in ["tscn", "tres"]:
			for m in re.search_all(FileAccess.get_file_as_string(dir + "/" + f)):
				out[m.get_string()] = true

## B43: símbolo escrito no código que a fonte padrão não tem vira quadradinho na Web.
func test_symbols_in_code_exist_in_the_default_font() -> void:
	for symbol in "•−—":
		assert_true(ThemeDB.fallback_font.has_char(symbol.unicode_at(0)), symbol)
	for dir in ["res://levels", "res://ui", "res://entities", "res://systems", "res://autoload"]:
		for path in _gd_files(dir):
			for line in FileAccess.get_file_as_string(path).split("\n"):
				if line.strip_edges().begins_with("#"):
					continue
				for symbol in "✔✘✓✗●⚠→←↑↓★":
					assert_false(symbol in line.get_slice(" # ", 0), "%s usa %s" % [path, symbol])

func _gd_files(dir : String) -> PackedStringArray:
	var out := PackedStringArray()
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_gd_files(dir.path_join(d)))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	return out
