extends Node
## Fontes reserva para os idiomas que as fontes do jogo não cobrem (B36).
##
## No PC o Godot busca no sistema os glifos que faltam; no navegador não há de
## onde buscar e o texto vira quadradinhos. A ordem é: fonte pedida → fonte
## padrão do Godot (latim e cirílico) → Noto Sans SC (chinês).
##
## Só liga nos idiomas que precisam: a altura da linha passa a ser a da maior
## fonte da lista, e isso deslocaria botões e títulos nos demais.

const CJK : FontFile = preload("res://assets/fonts/noto_sans_sc_black.ttf")
const LOCALES : Array[String] = ["cmn", "ru"]
## Toda fonte usada em cenas e temas (tests/test_localization.gd confere).
const GAME_FONTS : Array[FontFile] = [
	preload("res://assets/fonts/digital_7.ttf"),
	preload("res://assets/fonts/efourpro_opr_p.ttf"),
	preload("res://assets/fonts/jet_brains_mono_bold.ttf"),
	preload("res://assets/fonts/lilita_one_regular.ttf"),
	preload("res://assets/fonts/open_sans_extra_bold.ttf"),
	preload("res://assets/fonts/space_age.ttf"),
	preload("res://assets/fonts/space.ttf"),
]

func _enter_tree() -> void:
	_apply()

func _notification(what : int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_apply()

func _apply() -> void:
	var needed := TranslationServer.get_locale().get_slice("_", 0) in LOCALES
	var default_font := ThemeDB.fallback_font
	if needed == not default_font.fallbacks.is_empty():
		return
	default_font.fallbacks = ([CJK] if needed else []) as Array[Font]
	for font in GAME_FONTS:
		font.fallbacks = ([default_font, CJK] if needed else []) as Array[Font]
