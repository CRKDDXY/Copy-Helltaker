class_name Box extends TextureRect

@export var box_type: Array[Texture]

var type: int = 0:
	set(value):
		if value > 0 and value < box_type.size():
			texture = box_type[value]
