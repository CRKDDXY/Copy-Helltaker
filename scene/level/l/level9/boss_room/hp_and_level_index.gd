extends Node2D

var hp: int = 0 # 每次重置关卡都重置血量为4

const UN_FIRE: Texture = preload("res://asset/helltaker/texture/sinPyre0002.png") # 失去生命的图标设置

@export var hp_fire: Array[Sprite2D] = [] # 血量图标 按顺序从左到右添加

func _ready() -> void:
	# 玩家受伤信号
	LevelBus.hero_get_hurt.connect(
		func(_attacker: Variant):
			hp_fire[hp].texture = UN_FIRE # 切换背景
			hp_fire[hp].get_node("Fire").hide() # 火苗动画隐藏
			# hp += 1
			if hp == 4:
				LevelBus.hero_died_no_pos.emit() # 玩家死亡
	)
