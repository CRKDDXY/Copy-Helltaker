extends DemonName

func _ready() -> void:
	if LevelManager.level_index != 9:
		$Lovesign.show()
