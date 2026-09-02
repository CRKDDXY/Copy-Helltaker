extends Node

# 关卡信号总线

@warning_ignore_start("UNUSED_SIGNAL")
signal choose_level_first() # 关卡选择的时候选择了第一关
signal hero_died(hero_pos: Vector2)
signal level_pass() # 设置界面 - 跳过本关
signal bad_end(tip_content: String) # 选错选项 演绎匕首刺穿心脏的CG
signal true_end() # 正确结局
