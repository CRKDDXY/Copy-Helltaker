extends Control

@export var c: Array[CcData]

func _ready() -> void:
	LevelManager.level_index = 103
	CcBus.help_bus.emit(c)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			SceneHelper._reto_level(103)
