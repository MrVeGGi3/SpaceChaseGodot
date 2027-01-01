extends Node2D
## Radar da cabine: o zoom na tela do radar, cenário do TakeoffPanel quando se entra por ele.

signal opened

@onready var radar_conditions_animation_player: AnimationPlayer = $RadarConditionsAnimationPlayer
@onready var radar_closed: AudioStreamPlayer = $RadarClosed

func _ready() -> void:
	UIStack.register(self, _close)
	radar_conditions_animation_player.animation_finished.connect(func(animation):
		if animation == &"open_radar":
			opened.emit())

## ESC no meio do zoom: fecha na hora.
func _close() -> void:
	radar_conditions_animation_player.stop(true)
	radar_closed.play()
	hide()

## Abre com o zoom a partir do radar da cabine.
func open() -> void:
	radar_conditions_animation_player.play("open_radar")
	radar_conditions_animation_player.advance(0) # sem um quadro em tamanho cheio
	show()

## Volta para a cabine com o zoom ao contrário.
func close() -> void:
	if not visible:
		return
	radar_closed.play()
	radar_conditions_animation_player.play("close_radar")
