extends Node

# 对话组件的总线

@warning_ignore_start("UNUSED_SIGNAL")
signal next_sentence(content: String)
signal talker_name_change(talker_name: String)

signal anima_tip_show() # 文本下方的符号
signal anima_tip_hide()

signal hide_dialogueback(state: bool) # 隐藏背景板
signal change_dialogueback(image: Texture) # 切换背景图

signal help_content_additional(c: CcData) # 内容附加
signal help_bus(cs: Array[CcData]) # 对外的接口
signal help_ended(puzzle: int) # 本次对话结束了
signal help_next_c(c: CcData) # 直接调用数据
signal use_this_next_c() # 调用内存中的下一句话
