extends Control

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	hide()
	LevelBus.zdrada_fire.connect(_start)
	anima.frame_changed.connect(_anima_frame_changed)

func _start() -> void:
	show()
	anima.stop()
	anima.play("default")

func _anima_frame_changed() -> void:
	if [3,7,15].find(anima.frame) != -1:
		anima.speed_scale = 0.05 # 营造停顿效果
	else:
		anima.speed_scale = 1.0
	if [2,6,10,14].find(anima.frame) != -1:
		_get_fire()

func _get_fire() -> void:
	var fire: Vfx = LevelHelper.SMALL_HURT.instantiate()
	fire.modulate = Color(1.0, 1.0, 0.769, 1.0)
	fire.scale = Vector2.ONE * 1.4
	$AnimatedSprite2D/FirePos.add_child(fire)
	fire.position = Vector2(randf_range(-15,15), randf_range(-15,15)) - Vector2(60, 100)
	fire._start()

func _input(event: InputEvent) -> void:
	if visible == false:
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			hide()
