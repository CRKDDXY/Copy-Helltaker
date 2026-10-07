class_name Judgement extends AnimatedSprite2D

@export var bubbles: Array[AnimatedSprite2D]

func _ready() -> void:
	frame_changed.connect(_bubble)
	_bubble_animation_finished.call_deferred()

func _bubble_animation_finished() -> void:
	for i: AnimatedSprite2D in bubbles:
		i.animation_finished.connect(i.hide) # 播放结束自己隐藏

func _start() -> void:
	show()
	stop()
	play("default")
	await get_tree().create_timer(2, false).timeout
	hide()

func _bubble() -> void:
	if frame == 1:
		for i: AnimatedSprite2D in bubbles:
			i.stop()
			i.play("default")
