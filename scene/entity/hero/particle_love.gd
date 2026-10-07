class_name ParticleLove extends TextureRect

var _tween: Tween

func _ready() -> void:
	_start()

func _start() -> void:
	modulate.a = randf_range(100.0 / 255.0, 1.0)
	position.x += randf_range(-20, 20)
	scale = Vector2.ONE * randf_range(0.15, 0.2)
	z_index = -1
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(self, "position", position - Vector2(0, 50), 0.7)
	_tween.parallel().tween_property(self, "scale", scale + Vector2.ONE * 0.1, 0.7)
	_tween.tween_property(self, "modulate:a", 0.0, 0.1)
	_tween.tween_callback(func(): queue_free())
