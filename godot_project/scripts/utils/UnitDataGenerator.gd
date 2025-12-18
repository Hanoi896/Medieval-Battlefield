@tool
extends Node

# ---------------------------------------------------------
# 유닛 데이터 생성기 (Unit Data Generator)
# 코드로 정의된 유닛 스탯을 바탕으로 .tres 리소스 파일을 일괄 생성합니다.
# 이 스크립트를 에디터에서 실행하거나(Ctrl+Shift+X), 씬으로 만들어 실행하세요.
# ---------------------------------------------------------

func _ready():
	generate_all_units()

func generate_all_units():
	print("유닛 데이터 생성을 시작합니다...")
	
	var save_dir = "res://resources/units/"
	var icon_dir = "res://assets/units/"
	
	# 디렉토리 확인 (Godot 내부 API 사용)
	var dir = DirAccess.open("res://")
	if not dir.dir_exists(save_dir):
		dir.make_dir_recursive(save_dir)
		
	# 유닛 정의 (이름, HP, 공격력, 방어력, 이동, 사거리, 코스트, 아이콘파일명)
	var units = [
		# 왕실
		{"name": "King", "hp": 100, "atk": 15, "def": 5, "move": 2, "range": 1, "cost": 0, "icon": "King.png"},
		{"name": "Queen", "hp": 80, "atk": 10, "def": 3, "move": 2, "range": 3, "cost": 150, "icon": "Queen.png"},
		{"name": "Commander", "hp": 90, "atk": 20, "def": 8, "move": 3, "range": 1, "cost": 100, "icon": "Commander.png"},
		
		# 기병
		{"name": "Knight", "hp": 120, "atk": 25, "def": 10, "move": 5, "range": 1, "cost": 70, "icon": "Knight.png"},
		{"name": "Lancer", "hp": 110, "atk": 30, "def": 8, "move": 5, "range": 1, "cost": 68, "icon": "Lancer.png"},
		{"name": "HorseArcher", "hp": 80, "atk": 18, "def": 4, "move": 6, "range": 4, "cost": 62, "icon": "HorseArcher.png"},
		
		# 보병
		{"name": "Infantry", "hp": 60, "atk": 12, "def": 5, "move": 3, "range": 1, "cost": 55, "icon": "Infantry.png"},
		{"name": "Spearman", "hp": 65, "atk": 14, "def": 6, "move": 3, "range": 1, "cost": 50, "icon": "Spearman.png"},
		{"name": "HeavyInfantry", "hp": 90, "atk": 15, "def": 12, "move": 2, "range": 1, "cost": 54, "icon": "HeavyInfantry.png"},
		{"name": "Greatsword", "hp": 70, "atk": 22, "def": 4, "move": 3, "range": 1, "cost": 52, "icon": "Greatsword.png"},
		{"name": "Axeman", "hp": 65, "atk": 20, "def": 3, "move": 3, "range": 1, "cost": 53, "icon": "Axeman.png"},
		
		# 원거리
		{"name": "Archer", "hp": 40, "atk": 15, "def": 2, "move": 3, "range": 5, "cost": 42, "icon": "Archer.png"},
		{"name": "Crossbowman", "hp": 45, "atk": 20, "def": 3, "move": 3, "range": 4, "cost": 45, "icon": "Crossbowman.png"},
		{"name": "Sniper", "hp": 35, "atk": 30, "def": 1, "move": 3, "range": 7, "cost": 52, "icon": "Sniper.png"},
		{"name": "Slinger", "hp": 30, "atk": 10, "def": 1, "move": 4, "range": 4, "cost": 40, "icon": "Slinger.png"},
		{"name": "Javelin", "hp": 50, "atk": 18, "def": 3, "move": 4, "range": 2, "cost": 48, "icon": "Javelin.png"},
		
		# 특수
		{"name": "Scout", "hp": 30, "atk": 8, "def": 1, "move": 6, "range": 1, "cost": 28, "icon": "Scout.png"},
		{"name": "Siege", "hp": 50, "atk": 40, "def": 0, "move": 1, "range": 8, "cost": 90, "icon": "Siege.png"},
		{"name": "Engineer", "hp": 40, "atk": 5, "def": 5, "move": 3, "range": 1, "cost": 35, "icon": "Engineer.png"},
	]
	
	for u in units:
		var data = UnitData.new()
		data.unit_name = u["name"]
		# ID는 해시나 인덱스로 임시 부여
		data.unit_id = u["name"].hash() 
		data.description = u["name"] + " Unit"
		
		data.max_hp = u["hp"]
		data.attack_power = u["atk"]
		data.defense = u["def"]
		data.move_range = u["move"]
		data.attack_range = u["range"]
		data.cost = u["cost"]
		
		# 아이콘 로드
		var icon_path = icon_dir + u["icon"]
		if FileAccess.file_exists(icon_path):
			data.icon = load(icon_path)
		else:
			print("아이콘 누락: " + icon_path)
			
		# 저장
		var save_path = save_dir + u["name"] + ".tres"
		var err = ResourceSaver.save(data, save_path)
		if err == OK:
			print("생성 완료: " + save_path)
		else:
			print("저장 실패: " + save_path + " (Error: " + str(err) + ")")
			
	print("모든 유닛 데이터 생성 로직 종료.")
