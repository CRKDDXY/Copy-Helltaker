class_name HurtAnima extends Vfx

# 此部分提炼出来解耦

@onready var anima: AnimatedSprite2D = $Anima

func _ready() -> void:
	anima.animation_finished.connect(_hurt_finished)

# 受伤部分
func _start() -> void:
	# global_position = get_parent().position + Vector2(48, 68)
	modulate.a = 1.0
	anima.stop()
	var type: int = randi_range(0, 2)
	match type:
		0: anima.play("type1")
		1: anima.play("type2")
		2: anima.play("type3")
func _hurt_finished() -> void:
	queue_free()
