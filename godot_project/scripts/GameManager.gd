class_name GameManager
extends Node

# ---------------------------------------------------------
# 게임 매니저 (Game Manager)
# Mediator 패턴: 모든 하위 시스템(Grid, Unit, UI, Network, Turn)을 조율합니다.
# 메인 씬의 최상위 혹은 오토로드(Autoload)로 배치하는 것을 권장합니다.
# ---------------------------------------------------------

# 하위 시스템 참조 (씬 트리 구조에 맞춰 할당 필요)
@onready var grid_manager: GridManager = $GridManager
@onready var network_manager: NetworkManager = $NetworkManager
@onready var ui_manager: UIManager = $UIManager
@onready var turn_manager: TurnManager = $TurnManager
@onready var fog_manager: FogOfWarManager = $FogOfWarManager
@onready var unit_selection_ui: UnitSelectionUI = $UnitSelectionUI # 유닛 선택 UI 추가

# 선택된 유닛 리스트 (UnitData 배열 - 게임 시작 시 대기열)
var my_selected_units = []

# 현재 선택된 유닛 (인게임 조작용)
var current_selected_unit: Unit = null




# 유닛 컨테이너 (유닛들이 배치될 노드)
@onready var unit_container: Node3D = $Units

# 유닛 프리팹 (Unit.tscn)
var unit_scene = preload("res://scenes/Unit.tscn") # 경로 수정 필요 시 변경

func _ready():
	print("GameManager 초기화 시작")
	
	# 시그널 연결 (매니저 간 통신)
	if network_manager:
		network_manager.player_connected.connect(_on_player_connected)
		network_manager.server_disconnected.connect(_on_server_disconnected)
	
	if turn_manager:
		turn_manager.on_turn_changed.connect(_on_turn_changed)
		
	if ui_manager:
		ui_manager.on_btn_move_clicked.connect(_on_ui_move_clicked)
		ui_manager.on_btn_host_clicked.connect(_on_ui_host_clicked)
		ui_manager.on_btn_join_clicked.connect(_on_ui_join_clicked)
	
	if unit_selection_ui:
		unit_selection_ui.start_game_requested.connect(_on_unit_selection_completed)


# ---------------------------------------------------------
# 게임 로직 (Game Logic)
# ---------------------------------------------------------
func _on_unit_selection_completed(selected_units: Array):
	print("유닛 선택 완료 (" + str(selected_units.size()) + "기)")
	my_selected_units = selected_units
	_spawn_my_army()

func _spawn_my_army():
	var my_id = multiplayer.get_unique_id() if multiplayer.has_multiplayer_peer() else 1
	var start_x = 2 if my_id == 1 else 45 # 시작 위치 조정
	var start_y = 2
	
	for i in range(my_selected_units.size()):
		var data = my_selected_units[i]
		spawn_unit(data, start_x + (i % 5), start_y + (i / 5), my_id)

# 유닛 사망 시 호출됨 (Win Condition)
func on_unit_died(unit: Unit):
	if unit.data and unit.data.unit_name == "King":
		# 왕이 죽으면 상대방 승리
		var loser_id = unit.owner_id
		var winner_id = 2 if loser_id == 1 else 1 # 2인용 가정
		end_game(winner_id)

func end_game(winner_id: int):
	print("게임 종료! 승자: Player " + str(winner_id))
	ui_manager.show_game_over_popup("Player " + str(winner_id) + " Wins!")
	
	# 모든 유닛 정지 등 추가 처리 가능
	turn_manager.process_mode = Node.PROCESS_MODE_DISABLED


func start_game_logic():
	# 맵 로드 (예: 50x50 맵)
	var map_data = MapLoader.load_map_json("maps_50x50.json")
	if map_data:
		grid_manager.initialize_map(MapLoader.get_map_by_id(map_data, 1))
		
		# 코스트 제한 확인
		var cost_limit = 1000
		if map_data.has("cost_limit"):
			cost_limit = map_data["cost_limit"]
		
		# 안개 초기화
		if fog_manager:
			fog_manager.initialize_fog(grid_manager.grid_width, grid_manager.grid_height)
			_update_fog()
			
		# 유닛 선택 화면 표시
		if unit_selection_ui:
			unit_selection_ui.visible = true
			unit_selection_ui.initialize(cost_limit)
		else:
			print("UnitSelectionUI 없음. 테스트 모드 진입?")



# 유닛 생성 팩토리 메서드
func spawn_unit(data: UnitData, x: int, y: int, owner_id: int):
	if not unit_scene:
		print("오류: Unit 씬이 로드되지 않았습니다.")
		return
		
	var unit = unit_scene.instantiate() as Unit
	unit_container.add_child(unit)
	
	# 유닛 초기화
	unit.initialize(data, owner_id)
	
	# 위치 설정
	unit.set_grid_position(x, y)
	unit.position = grid_manager.grid_to_world(x, y)
	
	print("유닛 생성: " + data.unit_name + " at (" + str(x) + "," + str(y) + ")")

# ---------------------------------------------------------
# 이벤트 핸들러
# ---------------------------------------------------------
func _on_player_connected(id):
	print("GameManager: 플레이어 접속 " + str(id))
	# 게임 시작 로직 등

func _on_server_disconnected():
	print("GameManager: 서버 끊김")
	# 메인 메뉴로 이동 등

func _on_turn_changed(owner_id, count):
	ui_manager.set_turn_label("Turn " + str(count) + " (Player " + str(owner_id) + ")")
	# 턴 시작 시 시야 업데이트
	_update_fog()

func _update_fog():
	if fog_manager:
		# 현재 내 플레이어 ID (네트워크가 없으면 1번 가정)
		var my_id = multiplayer.get_unique_id() if multiplayer.has_multiplayer_peer() else 1
		# 모든 유닛을 가져와서 내 유닛만 필터링하도록 FogManager에 전달
		var all_units = unit_container.get_children()
		fog_manager.update_visibility(all_units, my_id)


func _on_ui_host_clicked():
	network_manager.create_game()
	start_game_logic() 


func _on_ui_join_clicked(ip):
	network_manager.join_game(ip)

func _on_ui_move_clicked():
	# 기존 이동 버튼 로직 유지 (필요 시)
	pass

# ---------------------------------------------------------
# 입력 처리 (Input Handling)
# 유닛 선택, 이동, 공격 명령을 처리합니다.
# ---------------------------------------------------------
func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_grid_click(event.position)

func _handle_grid_click(screen_pos: Vector2):
	if not grid_manager: return
	
	# 레이캐스팅으로 3D 좌표 찾기 (카메라 필요)
	var camera = get_viewport().get_camera_3d()
	if not camera: return
	
	var from = camera.project_ray_origin(screen_pos)
	var to = from + camera.project_ray_normal(screen_pos) * 1000
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to)
	
	# 충돌 마스크 설정 (지형/유닛) - 여기선 간단히 모든 물체 검사
	# 정확한 클릭을 위해선 Collision Layer 설정 필요
	
	var result = space_state.intersect_ray(query)
	if result:
		var world_pos = result.position
		var grid_pos = grid_manager.world_to_grid(world_pos)
		
		# 유효한 그리드인지 확인
		if grid_pos.x == -1: return
		
		_process_grid_action(grid_pos.x, grid_pos.y)

func _process_grid_action(gx: int, gy: int):
	# 1. 클릭된 위치에 유닛이 있는지 확인
	var clicked_unit = _get_unit_at(gx, gy)
	
	# 내 턴인지 확인 (TurnManager 연동)
	# if turn_manager and not turn_manager.is_my_turn(): return

	if current_selected_unit == null:
		# 선택된 유닛이 없을 때 -> 내 유닛 선택
		if clicked_unit and clicked_unit.owner_id == multiplayer.get_unique_id():
			current_selected_unit = clicked_unit
			ui_manager.update_unit_info(clicked_unit)
			print("유닛 선택: " + clicked_unit.name)
	else:
		# 이미 유닛을 선택한 상태
		
		# A. 같은 유닛이나 내 유닛 클릭 -> 선택 변경
		if clicked_unit and clicked_unit.owner_id == multiplayer.get_unique_id():
			current_selected_unit = clicked_unit
			ui_manager.update_unit_info(clicked_unit)
			return
			
		# B. 적 유닛 클릭 -> 공격
		if clicked_unit and clicked_unit.owner_id != multiplayer.get_unique_id():
			current_selected_unit.attack(clicked_unit)
			# 행동력 소모 등 로직 필요
			current_selected_unit = null # 행동 후 선택 해제
			ui_manager.update_unit_info(null)
			return
			
		# C. 빈 땅 클릭 -> 이동 (혹은 공성)
		# 성벽(Wall) 체크
		var terrain = grid_manager.get_terrain_at(gx, gy)
		if terrain == Constants.TERRAIN.WALL:
			# 공성 공격 시도
			current_selected_unit.attack(null, gx, gy)
			current_selected_unit = null
			ui_manager.update_unit_info(null)
		else:
			# 일반 이동
			# 거리 체크, 장애물 체크 등 필요하지만 일단 이동 호출
			current_selected_unit.move_to_grid(gx, gy, grid_manager)
			current_selected_unit = null
			ui_manager.update_unit_info(null)

func _get_unit_at(x: int, y: int) -> Unit:
	for child in unit_container.get_children():
		if child is Unit and child.grid_x == x and child.grid_y == y:
			return child
	return null

