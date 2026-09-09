class_name MoveBubble extends TextureRect

# hero 移动遗留的气泡

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	anima.animation_finished.connect(_finished)

func _start() -> void:
	match randi_range(0, 2):
		0: anima.play("type1")
		1: anima.play("type2")
		2: anima.play("type3")

func _finished() -> void:
	queue_free()
