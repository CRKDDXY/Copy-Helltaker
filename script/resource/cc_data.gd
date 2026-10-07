class_name CcData extends Resource

# Cg -> 索引
@export var cg_image: Texture # Cg图片
@export var cg_back: bool # Cg图片底片朝向

# 立绘
@export var hide_back: bool = false # 是否隐藏背景
@export var hide_anima_tip: bool = false # 是否隐藏文本提示标
@export var is_appear: bool = false # 是否切换
@export var side_image: Texture # 立绘本身
@export var success_anima: bool # 胜利动画是否可见 - 补丁

# 背景
@export var dialogue_back: Texture # 对话背景板

# 文本
@export var talker_name: String = "" # 说话者名称
@export_multiline var content: String = "" # 说话内容

# 选项部分
@export var selete: Array[String] # 选项

# 成功
@export var success: bool # 选对了 -> 这里会调一个小动画
@export var error: bool # 选错了 -> 下一步跳转死亡演绎

# 特殊部分
@export var spe_bus: LevelBus.SPEBUS = LevelBus.SPEBUS.NONE # 默认为空 
