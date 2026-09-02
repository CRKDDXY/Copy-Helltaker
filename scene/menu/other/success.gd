class_name SuccessAnima extends Control

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

# 播放动画
func _anima_play() -> void:
	show()
	anima.play("success")
