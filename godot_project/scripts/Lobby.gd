class_name Lobby
extends Control

# ---------------------------------------------------------
# 로비 (Lobby)
# 게임 시작 전 플레이어 연결을 관리하는 UI 스크립트입니다.
# ---------------------------------------------------------

@onready var network_manager = get_node("/root/Main/NetworkManager") # 경로 수정 필요 가능성 있음
@onready var game_manager = get_node("/root/Main/GameManager")

@onready var panel_connect = $PanelConnect
@onready var btn_host = $PanelConnect/BtnHost
@onready var btn_join = $PanelConnect/BtnJoin
@onready var input_ip = $PanelConnect/InputIP
@onready var lbl_status = $PanelConnect/LblStatus

@onready var panel_ready = $PanelReady
@onready var btn_start = $PanelReady/BtnStart
@onready var lbl_players = $PanelReady/LblPlayers

func _ready():
	# UI 초기 상태 설정
	panel_connect.visible = true
	panel_ready.visible = false
	
	# 버튼 연결
	btn_host.pressed.connect(_on_host_pressed)
	btn_join.pressed.connect(_on_join_pressed)
	btn_start.pressed.connect(_on_start_pressed)
	
	# 네트워크 매니저 신호 연결
	if network_manager:
		network_manager.player_connected.connect(_on_player_connected)
		network_manager.server_disconnected.connect(_on_disconnected)
		network_manager.connection_failed.connect(_on_connection_failed)

func _on_host_pressed():
	lbl_status.text = "방 생성 중..."
	network_manager.create_game()
	_update_lobby_ui()

func _on_join_pressed():
	var ip = input_ip.text
	if ip == "":
		ip = "127.0.0.1"
	lbl_status.text = "접속 시도 중: " + ip
	network_manager.join_game(ip)

func _on_player_connected(id):
	lbl_status.text = "플레이어 접속: " + str(id)
	_update_lobby_ui()

func _on_connection_failed():
	lbl_status.text = "접속 실패"

func _on_disconnected():
	lbl_status.text = "연결 끊김"
	panel_connect.visible = true
	panel_ready.visible = false

func _update_lobby_ui():
	panel_connect.visible = false
	panel_ready.visible = true
	
	var player_count = network_manager.players.size()
	lbl_players.text = "현재 접속자: " + str(player_count) + "명"
	
	# 방장만 시작 버튼 활성화
	if multiplayer.is_server():
		btn_start.visible = true
		btn_start.disabled = (player_count < 2) # 2명 이상일 때만 시작 가능하도록
	else:
		btn_start.visible = false

func _on_start_pressed():
	# 게임 시작 로직 (GameManager 호출)
	game_manager.start_game_logic()
	# 로비 숨기기
	self.visible = false
