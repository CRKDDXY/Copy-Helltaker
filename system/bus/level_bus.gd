extends Node

# 关卡信号总线

@warning_ignore_start("UNUSED_SIGNAL")
signal choose_level_first() # 关卡选择的时候选择了第一关
signal hero_died(hero_pos: Vector2) # 玩家死亡
signal hero_died_no_pos() # 玩家死亡 - 位置从levelmanager里面拿
signal level_pass() # 设置界面 - 跳过本关

# 地图初始化部分
signal hero_already() # hero单位准备好了 地图格子吸附依靠该单位坐标为准

# 结局部分
signal bad_end(tip_content: String) # 选错选项 演绎匕首刺穿心脏的CG
signal true_end() # 正确结局 -> 举手
signal true_end_shake() # 复用地刺震动
signal true_stage_change(value: int) # 动作衔接
signal chain_all_died() # 全部光链死亡

# 使用步数移动
signal step_change(cost: int)
signal confirm_step() # 确认cost不为0的时候 也就是有效移动
signal hero_get_hurt(attacker: Variant) # 角色受伤
signal moved_pos(pos: Vector2i) # 移动后的最终位置

# 判定位置
signal judge_success()
signal hero_moving(dir: Vector2i) # 玩家移动

# 判定选择的选项
signal level_11_seleted(index: int) 

# 特殊演绎信号 单独服务于某ui脚本
enum SPEBUS{
	NONE, # 空
	RELEVEL, # 重置本关
	RATING, # 第二关帮助部分的服务评分
	LH_APPEAR, # 第八关路西法出现
	JUMP_NEXT_Stage_9_1, # 第九关末尾跳跃
	
	# 9_1 演绎部分
	DIALOGUE_BACK_APPEAR_9,
	JUD_PUT_HAND,
	# 场景三
	CHAIN_ANIMA,
	JUDG_POSE,
	END_SUCCESS,
	
	ZDRADA_FIRE
}
signal server_rating()
signal lh_appear()

# 第九关演绎部分
signal dialogue_back_appear()
signal jud_put_hand()
signal chain_anima()
signal judg_pose()
signal end_success()
signal delta_judge(hero_pos: Vector2i) # 间隔帧检测
signal chain_attack_end() # 锁链攻击结束信号
signal hit_chain_angle(hero_pos: Vector2i, dir: Vector2i) # 尝试攻击锁链
signal chain_angle_injured() # 锁链确认受伤
signal zdrada_fire() # 点火

# 彩蛋发现部分
signal easter_egg_find(type: int)

# 家/大结局 对话
signal talked_with(demon_name: String)
