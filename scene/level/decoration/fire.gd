extends TextureRect

@export var _firing: bool = false
@onready var fire: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	_fire_init.call_deferred()

func _fire_init() -> void:
	if _firing == false:
		texture = preload("res://asset/helltaker/texture/map/decoration/fire/FLAMEbase0002.png")
		fire.hide()
