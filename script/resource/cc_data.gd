class_name CcData extends Resource

# Cg -> 索引
@export var cg_image: Texture # Cg图片
@export var cg_back: bool # Cg图片底片朝向

# 立绘
@export var hide_back: bool = false # 是否隐藏背景
@export var is_appear: bool = false # 是否切换
@export var side_image: Texture # 立绘本身

# 文本
@export var talker_name: String = "" # 说话者名称
@export_multiline var content: String = "" # 说话内容
