extends DemonName

func _ready() -> void:
	super()
	if LevelManager.level_index == 11:
		var anima: AnimatedSprite2D = $AnimatedSprite2D
		var this_frame: int = anima.frame
		anima.play("idle_at_home")
		anima.frame = this_frame # 保持频率
