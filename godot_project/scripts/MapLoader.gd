class_name MapLoader
extends Node

# ---------------------------------------------------------
# 맵 데이터 로더 (Map Loader)
# JSON 파일을 읽어서 GDScript Dictionary 형태로 반환합니다.
# ---------------------------------------------------------

# 맵 파일 경로 (프로젝트 외부의 '맵_정보' 폴더를 참조)
# Godot 에디터 실행 기준 상대 경로입니다.
# 실제 빌드 시에는 res:// 내부에 포함시키는 것이 좋습니다.
# 맵 파일 경로 (프로젝트 내부 'maps' 폴더)
const MAP_DIR_PATH = "res://maps/" 

# 맵 데이터를 로드하는 함수
# @param file_name: 파일 이름 (예: "maps_50x50.json")
# @return: 파싱된 맵 데이터 (Dictionary) 또는 null (실패 시)
static func load_map_json(file_name: String):
	var full_path = MAP_DIR_PATH + file_name
	
	# Godot 4.x 방식의 파일 접근
	if not FileAccess.file_exists(full_path):
		# 'res://../' 경로가 안 될 경우 절대 경로 시도 (디버깅용)
		# 실제 게임에서는 경로 수정이 필요할 수 있음
		print("오류: 파일을 찾을 수 없습니다 - " + full_path)
		return null
		
	var file = FileAccess.open(full_path, FileAccess.READ)
	if file == null:
		print("오류: 파일을 열 수 없습니다. " + str(FileAccess.get_open_error()))
		return null
		
	var content = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(content)
	
	if error == OK:
		var data = json.data
		# 기본 코스트 제한 설정 (JSON에 없으면 1000)
		if not data.has("cost_limit"):
			data["cost_limit"] = 1000
			
		print("맵 데이터 로드 성공: " + file_name + " (Cost Limit: " + str(data["cost_limit"]) + ")")
		return data
	else:
		print("JSON 파싱 오류: ", json.get_error_message(), " at line ", json.get_error_line())
		return null

# 특정 ID의 맵 데이터를 가져오는 유틸리티 함수
static func get_map_by_id(json_data: Dictionary, map_id: int):
	if not json_data.has("maps"):
		return null
		
	for map_info in json_data["maps"]:
		if int(map_info["id"]) == map_id:
			return map_info
			
	return null
