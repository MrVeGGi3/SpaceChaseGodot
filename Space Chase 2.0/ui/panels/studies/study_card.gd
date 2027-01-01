class_name StudyCard
extends Button
## Um estudo na lista: ícone, nome, para que serve, nível e progresso.

@onready var icon_rect : TextureRect = %Icon
@onready var title_label : Label = %Title
@onready var description_label : Label = %Description
@onready var level_label : Label = %Level
@onready var xp_bar : ProgressBar = %ExperienceBar

func show_study(panel : StudyPanel) -> void:
	icon_rect.texture = panel.icon()
	title_label.text = panel.title_key()
	description_label.text = panel.description_key()
	level_label.text = panel.level_text()
	xp_bar.max_value = panel.xp_to_next_level
	xp_bar.value = panel.xp_to_next_level if panel.is_max_level() else panel.xp
