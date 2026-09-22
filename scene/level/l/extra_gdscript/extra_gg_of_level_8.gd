extends Node

# 第八关的附加功能脚本

@onready var camera: Camera2D = $Camera2D
@onready var spe_cany: CanvasLayer = $CanvasLayer

var _tween: Tween

const SUCCESS_POS: Vector2i = Vector2i(8, -3) # 从这里开始有前置动画 之前的help并不会直接适配 动画部分在该脚本附加

func _ready() -> void:
	LevelBus.hero_moving.connect(_hero_moving) # 玩家移动
	LevelBus.hero_died.connect(func(_hero_pos: Vector2): spe_cany.hide()) # 特殊处理 - 其实就是前期没规划好

# 镜头上下移动部分
func _hero_moving(dir: Vector2i) -> void:
	if dir.y == 0:
		return
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(camera, "position", camera.position + Vector2(0, 67 * dir.y) , 0.08) # 这里的0.08是玩家的移动时间 与之保持同步
