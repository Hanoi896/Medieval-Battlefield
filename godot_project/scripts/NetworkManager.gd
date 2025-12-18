class_name NetworkManager
extends Node

# ---------------------------------------------------------
# 네트워크 매니저 (Network Manager)
# Godot High-Level Multiplayer API를 사용한 P2P 연결 관리.
# ---------------------------------------------------------

signal player_connected(peer_id)
signal player_disconnected(peer_id)
signal server_disconnected

const DEFAULT_PORT = 8910
const MAX_CLIENTS = 2

# 내 플레이어 정보
var my_player_info = {"name": "Player"}

# 접속된 플레이어 목록 (id: info)
var players = {}

func _ready():
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

# ---------------------------------------------------------
# 호스트 (방장) 생성
# ---------------------------------------------------------
func create_game():
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(DEFAULT_PORT, MAX_CLIENTS)
	if error != OK:
		print("서버 생성 실패: " + str(error))
		return
	multiplayer.multiplayer_peer = peer
	
	players[1] = my_player_info # 방장 ID는 항상 1
	print("방 생성 완료! (Port: " + str(DEFAULT_PORT) + ")")

# ---------------------------------------------------------
# 게임 참가 (클라이언트)
# ---------------------------------------------------------
func join_game(address: String):
	if address.is_empty():
		address = "127.0.0.1"
		
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(address, DEFAULT_PORT)
	if error != OK:
		print("접속 실패: " + str(error))
		return
	multiplayer.multiplayer_peer = peer
	print("접속 시도 중... " + address)

# ---------------------------------------------------------
# 콜백 함수들
# ---------------------------------------------------------
func _on_player_connected(id):
	print("플레이어 접속: " + str(id))
	emit_signal("player_connected", id)

func _on_player_disconnected(id):
	print("플레이어 퇴장: " + str(id))
	players.erase(id)
	emit_signal("player_disconnected", id)

func _on_connected_to_server():
	print("서버 접속 성공!")
	var id = multiplayer.get_unique_id()
	players[id] = my_player_info

func _on_connection_failed():
	print("서버 접속 실패")
	multiplayer.multiplayer_peer = null

func _on_server_disconnected():
	print("서버와 끊어짐")
	multiplayer.multiplayer_peer = null
	players.clear()
	emit_signal("server_disconnected")
