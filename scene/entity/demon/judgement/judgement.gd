extends DemonName

func _ready() -> void:
	super()
	if LevelManager.level_index != 9:
		$Lovesign.show()
