class_name ChainAngle extends Sprite2D

var shader: ShaderMaterial
var _tween: Tween

func _ready() -> void:
	shader = material.duplicate(true) # 深拷贝一个来用
	material = shader

func _start() -> void:
	show()
	await get_tree().create_timer(0.3).timeout
	shader.set_shader_parameter("white_blend", 0.0)
	modulate.a = 194.0 / 255.0
	_tween = TweenHelper.reset(self, _tween).set_loops()
	_tween.tween_property(self, "modulate:a", 95.0 / 255.0, 1.0)
	_tween.tween_property(self, "modulate:a", 194.0 / 255.0, 1.0)
