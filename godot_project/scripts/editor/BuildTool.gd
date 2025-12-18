@tool
extends EditorScript

# ---------------------------------------------------------
# 에디터 빌드 도구 (Editor Build Tool)
# Godot 에디터 내에서 '파일 > 실행' (Ctrl+Shift+X)으로 실행하는 스크립트입니다.
# 유닛 데이터 등 리소스를 일괄 생성/갱신할 때 사용합니다.
# ---------------------------------------------------------

func _run():
	print("--- [BuildTool] 빌드 작업 시작 ---")
	
	# 1. 유닛 데이터 생성
	_build_unit_data()
	
	# 2. 맵 데이터 검증 (예시)
	_validate_maps()
	
	print("--- [BuildTool] 빌드 작업 완료 ---")
	print("참고: FileSystem 탭이 갱신되지 않았다면 포커스를 다른 곳으로 옮겼다 오세요.")

func _build_unit_data():
	print(">>> 유닛 데이터 생성 중...")
	
	# 기존 UnitDataGenerator 스크립트 로드
	var generator_script = load("res://scripts/utils/UnitDataGenerator.gd")
	if not generator_script:
		print("오류: UnitDataGenerator.gd를 찾을 수 없습니다.")
		return
		
	# 인스턴스화 (Node가 아닌 일반 Object로 메서드ㅁ 사용 시도, 
	# 하지만 UnitDataGenerator가 extends Node이므로, 단순히 new() 하고 메서드 호출)
	
	# 주의: UnitDataGenerator의 _ready()에 자동 실행이 있다면 중복될 수 있음.
	# 여기서는 해당 스크립트의 generate_all_units()를 직접 호출하는 것을 목표로 함.
	
	var generator = generator_script.new()
	if generator.has_method("generate_all_units"):
		generator.generate_all_units()
	else:
		print("오류: generate_all_units 함수가 없습니다.")
	
	# 메모리 해제
	if generator is Node:
		generator.free()

func _validate_maps():
	print(">>> 맵 데이터 검증 중...")
	var dir = DirAccess.open("res://")
	# maps_50x50.json 등이 있는지 단순 체크
	if FileAccess.file_exists("res://maps_50x50.json"):
		print(" - maps_50x50.json: OK")
	else:
		print(" - maps_50x50.json: MISSING (generate_maps.py를 실행하세요)")
