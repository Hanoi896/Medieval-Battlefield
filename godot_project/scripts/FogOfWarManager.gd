class_name FogOfWarManager
extends Node3D

# ---------------------------------------------------------
# 전장의 안개 관리자 (Fog of War Manager)
# 맵의 시야(Visibility)를 계산하고 시각적으로 안개를 표시합니다.
# ---------------------------------------------------------

const VISIBILITY_HIDDEN = 0 # 미탐험 (검은색, 아예 안보임)
const VISIBILITY_FOG = 1    # 안개 (회색, 지형만 보임, 유닛 안보임)
const VISIBILITY_VISIBLE = 2 # 시야 확보 (밝음, 유닛 보임)

@export var grid_manager: GridManager
@export var fog_mesh: Mesh # 안개 타일 메쉬 (PlaneMesh)
@export var fog_material_unexplored: StandardMaterial3D # 미탐험 재질 (검정)
@export var fog_material_explored: StandardMaterial3D # 탐험됨 재질 (반투명 검정)

var visibility_grid = {} # { Vector2i(x,y): VISIBILITY_STATE }
var fog_instances = {} # { Vector2i(x,y): MeshInstance3D }

func _ready():
	if not grid_manager:
		grid_manager = get_node("/root/Main/GridManager")
	
	# 기본 안개 재질 설정 (없을 경우 코드에서 생성)
	if not fog_material_unexplored:
		fog_material_unexplored = StandardMaterial3D.new()
		fog_material_unexplored.albedo_color = Color(0, 0, 0, 1) # 완전 검정
		fog_material_unexplored.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	
	if not fog_material_explored:
		fog_material_explored = StandardMaterial3D.new()
		fog_material_explored.albedo_color = Color(0, 0, 0, 0.5) # 반투명 검정
		fog_material_explored.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

# ---------------------------------------------------------
# 초기화
# ---------------------------------------------------------
func initialize_fog(width: int, height: int):
	print("안개 시스템 초기화...")
	
	# 안개 타일 생성
	for x in range(width):
		for y in range(height):
			var pos = grid_manager.grid_to_world(x, y)
			pos.y += 1.0 # 지형보다 약간 위에 띄움
			
			var fog_tile = MeshInstance3D.new()
			fog_tile.mesh = fog_mesh if fog_mesh else PlaneMesh.new()
			fog_tile.position = pos
			fog_tile.material_override = fog_material_unexplored
			add_child(fog_tile)
			
			fog_instances[Vector2i(x, y)] = fog_tile
			visibility_grid[Vector2i(x, y)] = VISIBILITY_HIDDEN

# ---------------------------------------------------------
# 시야 업데이트
# ---------------------------------------------------------
func update_visibility(my_units: Array, my_player_id: int):
	# 1. 모든 타일을 '안개(FOG)' 상태로 변경 (이전에 시야가 있었다면)
	# 단, 미탐험(HIDDEN)이었던 곳은 그대로 HIDDEN 유지해야 함
	# 여기서는 간단히: Visible -> Fog로 강등, Hidden은 유지
	for key in visibility_grid.keys():
		if visibility_grid[key] == VISIBILITY_VISIBLE:
			visibility_grid[key] = VISIBILITY_FOG
			_update_tile_visual(key, VISIBILITY_FOG)
	
	# 2. 내 유닛들의 시야 범위 계산
	for unit in my_units:
		if unit.owner_id != my_player_id:
			continue
			
		var cx = unit.grid_x
		var cy = unit.grid_y
		var vision_range = 3 # 기본 시야 (유닛 데이터에서 가져와야 함)
		
		# 유닛 데이터가 있으면 그 시야 사용
		if unit.data and "vision_range" in unit.data: # vision_range 속성이 있다면
			vision_range = unit.data.vision_range
		elif unit.data and unit.data.unit_name == "Scout": # 하드코딩 예시
			vision_range = 5
			
		# 범위 내 타일 밝히기
		for x in range(cx - vision_range, cx + vision_range + 1):
			for y in range(cy - vision_range, cy + vision_range + 1):
				if not grid_manager.is_valid_grid(x, y):
					continue
				
				# 거리 체크 (원형 시야)
				if Vector2(x, y).distance_to(Vector2(cx, cy)) <= vision_range:
					visibility_grid[Vector2i(x, y)] = VISIBILITY_VISIBLE
					_update_tile_visual(Vector2i(x, y), VISIBILITY_VISIBLE)

# ---------------------------------------------------------
# 시각적 업데이트
# ---------------------------------------------------------
func _update_tile_visual(coord: Vector2i, state: int):
	var tile = fog_instances.get(coord)
	if not tile:
		return
		
	match state:
		VISIBILITY_HIDDEN:
			tile.visible = true
			tile.material_override = fog_material_unexplored
		VISIBILITY_FOG:
			tile.visible = true
			tile.material_override = fog_material_explored
		VISIBILITY_VISIBLE:
			tile.visible = false # 안개를 끔
