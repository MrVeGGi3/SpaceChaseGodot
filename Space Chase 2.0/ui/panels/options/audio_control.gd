extends Control
## Volume de música (BGM) e efeitos (SFX); grava em Settings.
## As barras vão de 0 a 100 (%); o Settings guarda 0–1.

@onready var bgm_bar: HScrollBar = $SoundContainer/BGMContainer/BGMBar
@onready var sfx_bar: HScrollBar = $SoundContainer/SFXContainer/SFXBar

func _ready() -> void:
	bgm_bar.set_value_no_signal(Settings.bgm_volume * 100.0)
	sfx_bar.set_value_no_signal(Settings.sfx_volume * 100.0)

func _on_bgm_bar_value_changed(value: float) -> void:
	Settings.set_bgm_volume(value / 100.0)

func _on_sfx_bar_value_changed(value: float) -> void:
	Settings.set_sfx_volume(value / 100.0)
