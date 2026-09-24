class_name BadEnd extends Control

# 选错选项死亡的演绎 -> 一次性的 按完空格会直接重置跳转

@onready var color_front: ColorRect = $ColorFront # 来自前方的红色部分
@onready var anima: AnimatedSprite2D = $CenterPoint/AnimatedSprite2D # 动画
@onready var tip: Label = $Label # 文本部分 -> 其实感觉这里应该是复用的对话部分的 但是这里实现还是重新加了个单独场景

var _change: bool = false
var _tween: Tween # 单次补间

# 绑定结束信号用的
func _ready() -> void:
	hide()
	LevelBus.bad_end.connect(_start) # 连个信号

func _input(event: InputEvent) -> void:
	if _change == false:
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			if _change:
				if [9].find(LevelManager.level_index) == -1: # 那些场景是连锁跳跃的 "Ⅸ - 审判" 以及 "EX - 地狱考试王" 它们是关卡集群 小关卡没有索引
					SceneHelper._reto_level(LevelManager.level_index) # 重新开始本局
				else:
					_spe_secne_jump()

# 开始演绎
func _start(tip_content: String) -> void:
	show()
	color_front.color.a = 0.702 # 不是满红
	tip.modulate.a = 0.0
	tip.text = tip_content # 文本部分
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(color_front, "color:a", 0.0, 0.2)
	_tween.parallel().tween_callback(func(): anima.play("default"))
	
	# 文本跳动部分
	_tween.parallel().tween_property(tip, "modulate:a", 1.0, 0.03)
	_tween.parallel().tween_property(tip, "scale", Vector2.ONE* 1.05, 0.05)
	_tween.parallel().tween_property(tip, "scale", Vector2.ONE, 0.05).set_delay(0.05)
	
	await _tween.finished
	_change = true

# 场景连锁
func _spe_secne_jump() -> void:
	if LevelManager.level_index == 9:
		match LevelManager.child_level_index:
			0:
				SceneManager.change_scene_async("res://scene/level/l/level9/level_9_stage_2.tscn", true)
