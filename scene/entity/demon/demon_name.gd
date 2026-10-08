class_name DemonName extends Node

@export var _demon_name: String # 恶魔名称
@export var lovesign: Sprite2D

func _ready() -> void:
	LevelBus.talked_with.connect(
		func(demon_name: String):
			if _demon_name == demon_name:
				await get_tree().create_timer(1.0, false).timeout
				lovesign.hide()
	)
