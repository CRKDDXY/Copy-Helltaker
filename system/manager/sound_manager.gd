extends Node

# 音效管理器

# 其实最开始的版本我觉得音效解包出来不全 所以并没有做音效系统
# 本次为开源代码 以及重新录制视频为目的 稍微补充上背景音乐 # 主要是其他的音乐/音效我也没听出来是哪个环节的
var sounds: Dictionary = {
	"???????" = preload("res://asset/helltaker/music/abyss_amb_loop_01.ogg"),
	"?" = preload("res://asset/helltaker/music/Alchemy.ogg"),
	"menu" = preload("res://asset/helltaker/music/Apropos.ogg"),
	"??" = preload("res://asset/helltaker/music/boss2_machine_loop_01.ogg"),
	"???" = preload("res://asset/helltaker/music/boss_machine_loop_01.ogg"),
	"????" = preload("res://asset/helltaker/music/Epitomize.ogg"),
	"?????" = preload("res://asset/helltaker/music/Luminescent.ogg"),
	"??????" = preload("res://asset/helltaker/music/Titanium.ogg"),
	"in_game" = preload("res://asset/helltaker/music/Vitality.ogg")
}

var audio: AudioStreamPlayer

const MENU: AudioStream = preload("res://asset/helltaker/music/Apropos.ogg")
const IN_GAME: AudioStream = preload("res://asset/helltaker/music/Vitality.ogg")

# 算了 绷不住了 写不动了 就加这个全局唯一得了

# 链接信号 并且初始全局唯一发生器
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # 不吃暂停
	SoundBus.sound.connect(play_sound) # 链接信号音效/音乐信号总线
	audio = AudioStreamPlayer.new()
	add_child(audio)

func play_sound(audio_stream :AudioStream) -> void:
	# 切回主菜单不停
	if audio.playing:
		return
	audio.stop()
	audio.stream = audio_stream
	audio.play()
