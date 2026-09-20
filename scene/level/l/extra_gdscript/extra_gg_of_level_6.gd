extends Node

# 关卡六的额外脚本

var once: bool = true

func _ready() -> void:
	CcBus.help_ended.connect(
		func(puzzle: int):
			if once and puzzle == 2:
				once = false
				LevelBus.level_pass.emit() # 调用跳过就行了 和level脚本里面本身的位移结束是一个效果
	)
