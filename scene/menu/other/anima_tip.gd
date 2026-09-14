extends Control

# 对话下方的句点
@onready var anima: AnimatedSprite2D = $Point/AnimatedSprite2D

var past_visible: bool = true

func _ready() -> void:
	CcBus.next_sentence.connect(_next_sentence)
	CcBus.anima_tip_show.connect(show)
	CcBus.anima_tip_hide.connect(hide)
	
	visibility_changed.connect(_visible_changed) # 控制显隐切换时的动画
	past_visible = visible # 初始

func _next_sentence(_content: String) -> void:
	if past_visible:
		anima.stop()
		anima.play("NextS")
		await anima.animation_finished
		anima.play("Idle")

func _visible_changed() -> void:
	past_visible = visible
