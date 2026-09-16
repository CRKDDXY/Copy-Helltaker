extends Node

# 对话组件的总线

@warning_ignore_start("UNUSED_SIGNAL")
signal next_sentence(content: String)
signal talker_name_change(talker_name: String)
signal anima_tip_show()
signal anima_tip_hide()

signal help_content_additional(c: CcData) # 内容附加
signal help_bus(cs: Array[CcData]) # 对外的接口
signal help_ended(puzzle: int) # 本次对话结束了
