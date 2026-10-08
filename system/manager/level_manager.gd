extends Node

# 关卡管理

# 游戏状态 - 此处用枚举 保证同一帧只能处于一个状态中
enum GAME_STATE{
	NORMAL, # 常态
	SET, # 设置界面
	DIE, # 死亡
	DIALOGUE, # 对话
	TONEXT # 跳关状态/占位 - 不接收任何输入
}

var level_index: int # 关卡编号
var child_level_index: int = 0 # 连锁关卡编号 -> 默认为零

var selete_index: int = 0 # 选择下标

# 状态全局控制 从单个状态控制里面提炼出来
var game_state: GAME_STATE = GAME_STATE.NORMAL: # 初始常态
	set(value):
		game_state = value
		if [GAME_STATE.SET].find(game_state) != -1: # 需要暂停的状态
			get_tree().paused = true
		else:
			get_tree().paused = false


var past_state: GAME_STATE # 上一个状态

var game_map: GameMap # 地图
var game_steps: int # 当前关卡的步数
var hero: Hero # 玩家对象 - 死亡演绎传递个位置
var base_hero_pos: Vector2 # 地图基准坐标
var help: HelpOrEnd # 对话组件
var will_die: bool = false # 下一步会死了
var have_key: bool = false # 玩家是否拥有钥匙

var spe_playing: bool = false # 是否处于特殊演绎中 这段时间 对话界面不吃输入
var level_11_end: bool = false # 家 - 最终演绎部分

# 对外的设置方法
func _set_game_state(state: GAME_STATE) -> void:
	past_state = game_state
	game_state = state
func _reset_state_normal() -> void: # 重置
	_set_game_state(GAME_STATE.NORMAL)
# 设置进入下一关
func _set_to_next() -> void:
	_set_game_state(GAME_STATE.TONEXT)

# 恢复方法 -> 主要是对于暂停界面的
func _repast_game_state() -> void:
	game_state = past_state

# 选项对照表 (关卡 当前选中的下标)
func _selete_answer_judge(ui : HelpOrEnd, this_selete_index: int) -> void:
	match level_index: # 判定是否选择了正确的选项
		1: ui._set_state(this_selete_index == 1)
		2: ui._set_state(this_selete_index == 1)
		3: ui._set_state(this_selete_index == 0)
		4: ui._set_state(this_selete_index == 0)
		5: ui._set_state(this_selete_index == 0)
		6: ui._set_state(this_selete_index == 0)
		7: 
			# 第七关选那个都一样 根据选项把内容附加进去
			if this_selete_index == 0:
				CcBus.help_content_additional.emit(LevelHelper.LEVEL_7_END_1)
			else:
				CcBus.help_content_additional.emit(LevelHelper.LEVEL_7_END_2)
			ui._set_state(true)
		8:
			if selete_index == 0:
				ui._set_state(this_selete_index == 1)
				if this_selete_index != 0:
					CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/8.tres"))
					CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/9.tres"))
					CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/10.tres"))
					CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/11.tres"))
			else:
				ui._set_state(this_selete_index == 1)
			selete_index += 1
		11:
			LevelBus.level_11_seleted.emit(this_selete_index)

# 获取死亡演绎界面的提示文本
func _get_bad_end_tip() -> String:
	match level_index:
		1: return "她用双手摸着你的脸,然后扭断了你的脖子."
		2: return "她拿出了一把棒槌,好像要完......"
		3: return "它们突然跳向你,可爱的狗叫声再附加回荡,\n你被可爱到心梗......"
		4: return "她割断了你的喉咙,血喷涌而出."
		5: return "你在四处张望,最后才发现有一把刀插在你的肋骨之间."
		6: return "你受够了,你听了扎达拉达的话,去地刺上自杀了."
		8: 
			if selete_index == 1:
				return "你跪了下来, 她亲了一下你的额头, 你的灵魂就这么消散了."
			else:
				return "她做了个手势, 紧接着你身体里的血液都变成了醋.\n挺难解释的."
		9: return "你感到锁链放在你皮肤上的刺骨的寒冷. 接着,\n火焰从你的骨头中开始燃烧."
		_: return "?"

# 玩家是否能移动
func _can_hero_action() -> bool:
	return game_state == GAME_STATE.NORMAL # 仅普通状态下玩家可以移动
# 判定是否能开关设置界面
func _can_open_set() -> bool:
	return [GAME_STATE.DIE, GAME_STATE.TONEXT].find(game_state) == -1 # 死亡和进入下一关的时候不能开关设置界面
func _can_reset_game() -> bool:
	return _can_open_set() # 其实和设置界面是一样的 但是还是根据语义做一个接口调用
func _can_get_help() -> bool:
	return _can_open_set() # 同上
# 判定是否处于某种状态下
func _is_in_state(state: GAME_STATE) -> bool:
	return game_state == state
# 判定是否不在某个状态中
func _is_un_state(state: GAME_STATE) -> bool:
	return game_state != state
