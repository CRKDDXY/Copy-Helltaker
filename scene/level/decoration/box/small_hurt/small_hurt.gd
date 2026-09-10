class_name SmallHurt extends Vfx

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	anima.animation_finished.connect(queue_free)

func _start() -> void:
	match randi_range(0, 1):
		0: anima.play("type1")
		1: anima.play("type2")
