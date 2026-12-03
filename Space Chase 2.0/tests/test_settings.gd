extends TestCase
## Opções gravadas em user://settings.cfg (Settings) e a tela de Opções.

var settings : Node
var _real_path : String
var _saved := {}

func before_each() -> void:
	settings = tree.root.get_node("Settings")
	_real_path = settings.path
	for f in ["bgm_volume", "sfx_volume", "locale", "fullscreen", "borderless"]:
		_saved[f] = settings.get(f)
	settings.path = "user://test_settings.cfg"
	DirAccess.remove_absolute(settings.path)

func after_each() -> void:
	DirAccess.remove_absolute(settings.path)
	settings.path = _real_path
	for f in _saved:
		settings.set(f, _saved[f])
	settings.apply_all()

func test_values_survive_save_and_load() -> void:
	settings.set_bgm_volume(0.4)
	settings.set_sfx_volume(0.7)
	settings.set_locale("es")
	settings.set_borderless(true)
	settings.bgm_volume = 1.0
	settings.sfx_volume = 1.0
	settings.locale = ""
	settings.borderless = false
	settings.load_settings()
	assert_almost(settings.bgm_volume, 0.4)
	assert_almost(settings.sfx_volume, 0.7)
	assert_eq(settings.locale, "es")
	assert_true(settings.borderless)

func test_volume_goes_to_the_audio_bus() -> void:
	settings.set_bgm_volume(0.5)
	var bus := AudioServer.get_bus_index("BGM")
	assert_almost(db_to_linear(AudioServer.get_bus_volume_db(bus)), 0.5)

func test_locale_is_applied_and_validated() -> void:
	settings.set_locale("ru")
	assert_eq(TranslationServer.get_locale(), "ru")
	settings.set_locale("klingon")
	assert_eq(settings.locale, "ru", "idioma desconhecido é ignorado")

func test_corrupt_or_missing_file_keeps_defaults() -> void:
	settings.bgm_volume = 1.0
	settings.load_settings()
	assert_eq(settings.bgm_volume, 1.0, "sem arquivo, padrão")
	var f := FileAccess.open(settings.path, FileAccess.WRITE)
	f.store_string("[options]\nbgm_volume=9.0\nlocale=\"xx\"\n")
	f.close()
	settings.load_settings()
	assert_eq(settings.bgm_volume, 1.0, "fora da faixa vira 1")
	assert_eq(settings.locale, "", "idioma inválido segue o sistema")

func test_os_language_mapping() -> void:
	var script = settings.get_script()
	assert_eq(script.map_os_language("pt"), "pt_BR")
	assert_eq(script.map_os_language("zh"), "cmn")
	assert_eq(script.map_os_language("ru"), "ru")
	assert_eq(script.map_os_language("de"), "en")

func test_options_bars_use_percent() -> void:
	settings.bgm_volume = 0.3
	var menu = load("res://ui/panels/options/options_menu.tscn").instantiate()
	tree.root.add_child(menu)
	await wait_frames(1)
	var bar : HScrollBar = menu.get_node("AudioControl/SoundContainer/BGMContainer/BGMBar")
	assert_almost(bar.value, 30.0, "barra em %")
	bar.value = 80.0
	assert_almost(settings.bgm_volume, 0.8, "barra 80 = volume 0,8 (antes ia a +40 dB)")
	menu.free()
	await wait_frames(1)
