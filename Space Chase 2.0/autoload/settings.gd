extends Node
## Opções do jogador (volume, idioma, tela) gravadas em user://settings.cfg e
## reaplicadas ao abrir o jogo. Os controles de Opções chamam os set_* daqui.

const SECTION := "options"
const LOCALES : Array[String] = ["en", "pt_BR", "cmn", "es", "ru"]

var path := "user://settings.cfg"
## Volume linear (0–1) dos barramentos.
var bgm_volume := 1.0
var sfx_volume := 1.0
## Idioma escolhido ("" = seguir o sistema).
var locale := ""
var fullscreen := false
var borderless := false

func _ready() -> void:
	load_settings()
	apply_all()

# --- arquivo -------------------------------------------------------------------

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	bgm_volume = clampf(float(cfg.get_value(SECTION, "bgm_volume", 1.0)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value(SECTION, "sfx_volume", 1.0)), 0.0, 1.0)
	var saved_locale := str(cfg.get_value(SECTION, "locale", ""))
	locale = saved_locale if saved_locale in LOCALES else ""
	fullscreen = bool(cfg.get_value(SECTION, "fullscreen", false))
	borderless = bool(cfg.get_value(SECTION, "borderless", false))

func save_settings() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "bgm_volume", bgm_volume)
	cfg.set_value(SECTION, "sfx_volume", sfx_volume)
	cfg.set_value(SECTION, "locale", locale)
	cfg.set_value(SECTION, "fullscreen", fullscreen)
	cfg.set_value(SECTION, "borderless", borderless)
	return cfg.save(path) == OK

# --- aplicar -------------------------------------------------------------------

func apply_all() -> void:
	_apply_volume("BGM", bgm_volume)
	_apply_volume("SFX", sfx_volume)
	TranslationServer.set_locale(locale if locale != "" else detect_locale())
	_apply_window()

## Idioma do sistema mapeado para os 5 do jogo; inglês se não houver.
static func detect_locale() -> String:
	return map_os_language(OS.get_locale_language())

static func map_os_language(language : String) -> String:
	match language:
		"pt": return "pt_BR"
		"zh": return "cmn"
		"en", "es", "ru", "cmn": return language
	return "en"

func _apply_volume(bus : String, volume : float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(volume))

## Modo de janela não existe na Web nem no modo headless dos testes.
func _apply_window() -> void:
	if OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, borderless)

# --- usados pela tela de Opções -------------------------------------------------

func set_bgm_volume(value : float) -> void:
	bgm_volume = clampf(value, 0.0, 1.0)
	_apply_volume("BGM", bgm_volume)
	save_settings()

func set_sfx_volume(value : float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_volume("SFX", sfx_volume)
	save_settings()

func set_locale(value : String) -> void:
	if value not in LOCALES:
		return
	locale = value
	TranslationServer.set_locale(locale)
	save_settings()

func set_fullscreen(value : bool) -> void:
	fullscreen = value
	_apply_window()
	save_settings()

func set_borderless(value : bool) -> void:
	borderless = value
	_apply_window()
	save_settings()
