class_name SuccessAnima extends Control

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

# 接口提炼
func _processor(end: int) -> void:
	if end == 1:
		_anima_play()
	else:
		hide()

# 播放动画
func _anima_play() -> void:
	show()
	anima.play("success")
