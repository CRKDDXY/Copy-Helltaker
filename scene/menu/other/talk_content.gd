extends Label

# 单句对话

var _tween: Tween

func _ready() -> void:
	CcBus.next_sentence.connect(next_sentence)

func next_sentence(content: String) -> void:
	_tween = TweenHelper.reset(self, _tween)
	modulate.a = 0.0 # a值
	offset_transform_scale = Vector2.ONE * 0.85 # 缩放
	text = content # 内容
	_tween.tween_property(self, "modulate:a", 1.0, 0.1)
	_tween.parallel().tween_property(self, "offset_transform_scale", Vector2.ONE * 1.05, 0.05)
	_tween.tween_property(self, "offset_transform_scale", Vector2.ONE, 0.05)
