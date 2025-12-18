class_name MapRenderer
extends Node3D

# ---------------------------------------------------------
# 맵 렌더러 (Map Renderer)
# GridManager의 2D 격자 데이터를 실제 3D 오브젝트(메쉬)로 시각화합니다.
# ---------------------------------------------------------

@export var grid_manager: GridManager
@export var tile_mesh: Mesh # 기본 타일 메쉬 (Plane 등)
@export var wall_mesh: Mesh # 벽/산 메쉬 (Cube 등)

func _ready():
	# GridManager가 없으면 상위에서 찾기
	if not grid_manager:
		grid_manager = get_node("/root/Main/GridManager")

func render_map():
	if not grid_manager:
		print("오류: GridManager를 찾을 수 없습니다.")
		return
		
	print("맵 렌더링 시작...")
	
	for x in range(grid_manager.grid_width):
		for y in range(grid_manager.grid_height):
			var tile_type = grid_manager.get_tile_type(x, y)
			_spawn_tile(x, y, tile_type)

func _spawn_tile(x: int, y: int, type: int):
	var pos_3d = grid_manager.grid_to_world(x, y)
	var instance = MeshInstance3D.new()
	
	if type == Constants.TERRAIN_MOUNTAIN or type == Constants.TERRAIN_WALL:
		instance.mesh = wall_mesh if wall_mesh else BoxMesh.new()
		# 벽은 좀 더 높게
		var height_offset = 1.0 if type == Constants.TERRAIN_WALL else 0.5
		instance.position = pos_3d + Vector3(0, height_offset, 0)
		
		var mat = StandardMaterial3D.new()
		if type == Constants.TERRAIN_WALL:
			mat.albedo_color = Color(0.4, 0.4, 0.4) # 회색 (석재)
		else:
			mat.albedo_color = Color(0.6, 0.4, 0.2) # 갈색 (산)
		instance.material_override = mat
		
	elif type == Constants.TERRAIN_GATE:
		instance.mesh = BoxMesh.new()
		instance.position = pos_3d + Vector3(0, 0.7, 0)
		# 성문 (짙은 갈색)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.3, 0.2, 0.1) 
		instance.material_override = mat
		
	elif type == Constants.TERRAIN_RUBBLE:
		instance.mesh = BoxMesh.new() # 혹은 깨진 모델
		instance.position = pos_3d + Vector3(0, 0.2, 0) # 낮게 깔림
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.5, 0.5, 0.5) # 밝은 회색
		instance.material_override = mat
		
	else:
		instance.mesh = tile_mesh if tile_mesh else PlaneMesh.new()
		instance.position = pos_3d
		# 기본 색상: 숲(초록), 물(파랑) 등 구분 가능
		var mat = StandardMaterial3D.new()
		if type == Constants.TERRAIN_FOREST:
			mat.albedo_color = Color(0.2, 0.8, 0.2)
		elif type == Constants.TERRAIN_WATER:
			mat.albedo_color = Color(0.2, 0.2, 0.9)
		else: # 평지
			mat.albedo_color = Color(0.8, 0.8, 0.8)
			
		instance.material_override = mat
		
	add_child(instance)
