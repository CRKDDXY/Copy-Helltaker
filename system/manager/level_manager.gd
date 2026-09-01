extends Node

# 关卡管理

# 游戏状态 - 此处用枚举 保证同一帧只能处于一个状态中
enum GAME_STATE{
	NORMAL, # 常态
	SET, # 设置界面
	DIE # 死亡
}

var game_state: GAME_STATE = GAME_STATE.NORMAL # 初始常态
var hero: Hero # 玩家对象 - 死亡演绎传递个位置

# 用于延迟设置
func _set_game_state(state: GAME_STATE) -> void:
	game_state = state
