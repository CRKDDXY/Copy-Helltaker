extends Control

# 对话下方的句点
@onready var anima: AnimatedSprite2D = $Point/AnimatedSprite2D

func _ready() -> void:
	CcBus.next_sentence.connect(_next_sentence)
	CcBus.anima_tip_show.connect(show)
	CcBus.anima_tip_hide.connect(hide)

func _next_sentence(_content: String) -> void:
	anima.stop()
	anima.play("NextS")
	await anima.animation_finished
	anima.play("Idle")
