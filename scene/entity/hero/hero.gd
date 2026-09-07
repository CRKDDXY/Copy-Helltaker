class_name Hero extends TextureRect

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	LevelManager.hero = self
	LevelBus.true_end.connect(_stage_begin)
	LevelBus.true_stage_change.connect(_stage_next)

func _stage_begin() -> void:
	anima.play_backwards("win_put_hand")
 
# 举手
func _stage_next(value: int) -> void:
	match value:
		1: anima.play("win")
		2: anima.play("win_begin_haha")
		3: anima.play("win_end")
