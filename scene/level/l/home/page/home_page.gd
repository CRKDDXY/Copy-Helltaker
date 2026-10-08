extends Control

@export var ccdatas: Array[CcData]

func _ready() -> void:
	LevelManager.level_index = 10
	CcBus.help_bus.emit(ccdatas)
