class_name SoundManager
extends Node

# ---------------------------------------------------------
# 사운드 매니저 (Sound Manager)
# 게임 내 모든 배경음(BGM)과 효과음(SFX) 재생을 담당합니다.
# Main 씬의 하위 노드로 배치하거나 Autoload로 등록하여 사용합니다.
# ---------------------------------------------------------

# 오디오 플레이어 노드
var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []

# 동시 재생 가능한 효과음 채널 수
const SFX_CHANNELS = 8

# 사운드 리소스 딕셔너리 (파일 경로 매핑)
# 실제 파일(.wav, .ogg)이 있어야 재생됩니다.
var sound_library = {
	"bgm_main": "res://assets/sounds/bgm_main_theme.ogg",
	"bgm_battle": "res://assets/sounds/bgm_battle.ogg",
	"sfx_ui_click": "res://assets/sounds/sfx_click.wav",
	"sfx_move": "res://assets/sounds/sfx_footstep.wav",
	"sfx_attack": "res://assets/sounds/sfx_sword_hit.wav",
	"sfx_die": "res://assets/sounds/sfx_die.wav"
}

func _ready():
	_init_players()
	print("SoundManager 초기화 완료")

func _init_players():
	# BGM 플레이어 생성
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Music" # 오디오 버스 설정 (없으면 Master)
	add_child(bgm_player)
	
	# SFX 플레이어 풀 생성
	for i in range(SFX_CHANNELS):
		var p = AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)

# 배경음 재생
func play_bgm(key: String):
	if not sound_library.has(key):
		print("BGM 찾을 수 없음: " + key)
		return
		
	var path = sound_library[key]
	if FileAccess.file_exists(path):
		var stream = load(path)
		if bgm_player.stream != stream:
			bgm_player.stream = stream
			bgm_player.play()
	else:
		print("BGM 파일 없음: " + path)

# 효과음 재생 (빈 플레이어 자동 할당)
func play_sfx(key: String):
	if not sound_library.has(key):
		# print("SFX 찾을 수 없음: " + key)
		return
		
	var path = sound_library[key]
	if FileAccess.file_exists(path):
		var stream = load(path)
		# 사용 가능한 플레이어 찾기
		for p in sfx_players:
			if not p.playing:
				p.stream = stream
				p.play()
				return
		# 모든 채널 사용 중이면 강제 중단 후 사용 (혹은 무시)
		sfx_players[0].stream = stream
		sfx_players[0].play()
	else:
		# 파일이 없을 경우 조용히 넘어감 (개발 중 흔함)
		pass

# 모든 소리 멈춤
func stop_all():
	bgm_player.stop()
	for p in sfx_players:
		p.stop()
