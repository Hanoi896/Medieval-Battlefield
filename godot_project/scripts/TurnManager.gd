class_name TurnManager
extends Node

# ---------------------------------------------------------
# 턴 매니저 (Turn Manager)
# 게임의 턴 순서와 단계를 관리합니다.
# 권한: 오직 서버(방장)만이 턴을 넘길 수 있습니다.
# ---------------------------------------------------------

signal on_turn_changed(current_turn_owner_id, turn_count)
signal on_game_started

# 현재 턴의 주인 (플레이어 ID)
var current_turn_owner_id: int = 1
# 현재 턴 수
var turn_count: int = 1
# 게임 시작 여부
var is_game_started: bool = false

# ---------------------------------------------------------
# 게임 시작
# ---------------------------------------------------------
func start_game():
	# 서버만 실행 가능
	if not multiplayer.is_server():
		return
		
	is_game_started = true
	current_turn_owner_id = 1 # 방장부터 시작
	turn_count = 1
	
	# 모든 클라이언트에게 알림
	rpc("sync_turn_state", current_turn_owner_id, turn_count, is_game_started)
	print("게임 시작! 첫 턴: Player " + str(current_turn_owner_id))

# ---------------------------------------------------------
# 턴 넘기기 (End Turn)
# ---------------------------------------------------------
func next_turn():
	# 서버만 턴을 계산하고 넘길 권한이 있음
	if not multiplayer.is_server():
		# 클라이언트가 요청하면 서버에게 "나 턴 넘길래"라고 요청
		rpc_id(1, "request_end_turn")
		return

	# 다음 턴 계산 (간단히 2명 기준 핑퐁)
	# 실제로는 player 목록을 순회해야 함
	if current_turn_owner_id == 1:
		current_turn_owner_id = 2 # 2번 플레이어 (상대방)
		# 1P -> 2P로 넘어갈 때는 턴 카운트 증가 안함 (같은 라운드) 혹은 취향 차이
	else:
		current_turn_owner_id = 1 # 다시 1번 플레이어
		turn_count += 1
	
	print("턴 변경 -> Player " + str(current_turn_owner_id) + " (Turn: " + str(turn_count) + ")")
	
	# 상태 동기화
	rpc("sync_turn_state", current_turn_owner_id, turn_count, is_game_started)

# ---------------------------------------------------------
# RPC 함수 (동기화)
# ---------------------------------------------------------
# 클라이언트 -> 서버: 턴 종료 요청
@rpc("any_peer", "call_remote")
func request_end_turn():
	# 요청한 사람이 현재 턴 주인인지 확인 (치팅 방지)
	var sender_id = multiplayer.get_remote_sender_id()
	if sender_id == current_turn_owner_id:
		next_turn()
	else:
		print("경고: 턴 주인이 아닌데 종료 요청함 - " + str(sender_id))

# 서버 -> 모두: 턴 상태 업데이트
@rpc("authority", "call_local")
func sync_turn_state(owner_id, count, started):
	current_turn_owner_id = owner_id
	turn_count = count
	is_game_started = started
	
	emit_signal("on_turn_changed", current_turn_owner_id, turn_count)
	
	if turn_count == 1 and started:
		emit_signal("on_game_started")
