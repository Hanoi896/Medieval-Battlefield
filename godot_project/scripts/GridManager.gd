class_name GridManager
extends Node3D

# ---------------------------------------------------------
# 그리드 매니저 (Grid Manager) - 3D/2.5D 버전
# 격자 좌표(Grid)와 3D 월드 좌표(Vector3) 간의 변환을 관리합니다.
# 유닛과 지형은 XZ 평면 위에 배치됩니다.
# ---------------------------------------------------------

# 현재 로드된 맵 데이터
var current_map_data = {}
var grid_width = 0
var grid_height = 0

# 타일 크기 (3D 월드 단위, 예: 1.0 또는 2.0)
# 2D 스프라이트를 3D에서 쓸 때 픽셀/미터 비율에 따라 조정 필요
const TILE_SIZE = 1.0

func _ready():
	print("GridManager (3D) 초기화됨")

# 맵 데이터를 받아와서 초기화하는 함수
func initialize_map(map_data: Dictionary):
	current_map_data = map_data
	var size = map_data.get("size", [50, 50])
	grid_width = size[0]
	grid_height = size[1]
	
	print("맵 초기화: ", map_data["name"], " (", grid_width, "x", grid_height, ")")
	
	# 중심점을 (0,0,0)으로 맞추기 위한 오프셋 설정 등 추가 로직 가능

# 격자 좌표(Grid) -> 월드 좌표(Vector3) 변환
# 셀의 중심 좌표를 반환합니다. (Y축은 높이, 0으로 가정)
func grid_to_world(grid_x: int, grid_y: int) -> Vector3:
	var x = grid_x * TILE_SIZE + (TILE_SIZE / 2.0)
	var z = grid_y * TILE_SIZE + (TILE_SIZE / 2.0)
	
	# 높이(Y)는 기본 0, 필요 시 지형 데이터(고도)를 참조하여 설정 가능
	var height_y = 0.0
	
	# 간단한 고도 처리 예시 (지형 코드가 1~4인 경우 높이 반영)
	var terrain = get_terrain_at(grid_x, grid_y)
	if terrain >= 1 and terrain <= 4:
		height_y = terrain * 0.5 # 고도 1당 0.5 높이
	
	return Vector3(x, height_y, z)

# 월드 좌표(Vector3) -> 격자 좌표(Vector2i) 변환
func world_to_grid(world_pos: Vector3) -> Vector2i:
	var x = int(world_pos.x / TILE_SIZE)
	var y = int(world_pos.z / TILE_SIZE) # 3D의 Z축이 2D의 Y축(격자 행)
	
	# 맵 범위 체크
	if x < 0 or x >= grid_width or y < 0 or y >= grid_height:
		return Vector2i(-1, -1) # 유효하지 않은 좌표
	
	return Vector2i(x, y)

# 특정 좌표의 지형 코드를 가져오는 함수
func get_terrain_at(x: int, y: int) -> int:
	if not current_map_data.has("grid"):
		return 0 # 기본 평지
		
	var grid = current_map_data["grid"]
	if y >= 0 and y < grid.size():
		var row = grid[y]
		if x >= 0 and x < row.size():
			return row[x]
			
	return 0 # 범위 밖

# 이동 가능 여부 확인
func is_walkable(x: int, y: int) -> bool:
	var terrain_code = get_terrain_at(x, y)
	var cost = Constants.MOVE_COST.get(terrain_code, 99)
	return cost < 99

# 지형 변경 함수 (파괴 등)
func destroy_terrain(x: int, y: int):
	if get_terrain_at(x, y) == Constants.TERRAIN.WALL:
		print("성벽 파괴됨! (" + str(x) + "," + str(y) + ")")
		# 1. 메모리 상 데이터 변경
		current_map_data["grid"][y][x] = Constants.TERRAIN.RUBBLE
		
		# 2. 시각적 갱신 (Renderer 재호출 필요 - 간단히 씬 리로드 없이 하려면 
		# MapRenderer에 'update_tile' 함수가 있어야 함. 여기선 렌더러 참조 혹은 시그널 방식 사용 권장)
		# 임시로:
		var renderer = get_node("/root/Main/MapRenderer")
		if renderer:
			# 기존 타일 지우고 새로 그려야 함 (복잡성 증가)
			# 간단하게: 렌더러 전체 다시 그리기 (비효율적이나 안전)
			# 더 좋은 방법: MapRenderer에 update_tile(x, y, type) 구현 요청
			# 여기서는 일단 Signal 방식 제안
			pass

# 타일 타입 가져오기 (MapRenderer에서 사용)
func get_tile_type(x: int, y: int) -> int:
	return get_terrain_at(x, y)

