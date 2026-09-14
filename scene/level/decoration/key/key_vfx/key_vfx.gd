class_name KeyVfx extends Vfx

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	anima.animation_finished.connect(queue_free)

func _start() -> void:
	anima.stop()
	anima.play("default")
