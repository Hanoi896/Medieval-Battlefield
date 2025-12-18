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
		# 1. 왕실 (Royal Family)
		{"name": "King", "hp": 100, "atk": 15, "def": 5, "move": 2, "range": 1, "cost": 0, "icon": "King.svg"},
		{"name": "Queen", "hp": 80, "atk": 10, "def": 3, "move": 2, "range": 3, "cost": 150, "icon": "Queen.svg"},
		
		# 2. 왕실 직속 근위대 (Royal Guards)
		{"name": "Commander", "hp": 90, "atk": 20, "def": 8, "move": 3, "range": 1, "cost": 100, "icon": "Commander.svg"}, # Captain of Royal Guard (Mapped)
		{"name": "RoyalSwordsman", "hp": 85, "atk": 22, "def": 6, "move": 3, "range": 1, "cost": 130, "icon": "RoyalSwordsman.svg"},
		{"name": "RoyalSpearman", "hp": 85, "atk": 20, "def": 8, "move": 3, "range": 1, "cost": 110, "icon": "RoyalSpearman.svg"},
		{"name": "QueensKnight", "hp": 120, "atk": 24, "def": 12, "move": 5, "range": 1, "cost": 115, "icon": "QueensKnight.svg"},
		{"name": "RoyalArcher", "hp": 60, "atk": 18, "def": 4, "move": 3, "range": 6, "cost": 125, "icon": "RoyalArcher.svg"},
		{"name": "RoyalCavalry", "hp": 130, "atk": 28, "def": 10, "move": 6, "range": 1, "cost": 140, "icon": "RoyalCavalry.svg"},
		{"name": "RoyalAxeman", "hp": 80, "atk": 25, "def": 5, "move": 3, "range": 1, "cost": 118, "icon": "RoyalAxeman.svg"},
		{"name": "RoyalCrossbow", "hp": 65, "atk": 22, "def": 5, "move": 3, "range": 5, "cost": 122, "icon": "RoyalCrossbow.svg"},
		{"name": "RoyalInfantry", "hp": 95, "atk": 16, "def": 10, "move": 3, "range": 1, "cost": 108, "icon": "RoyalInfantry.svg"},
		{"name": "RoyalScout", "hp": 50, "atk": 12, "def": 3, "move": 6, "range": 1, "cost": 95, "icon": "RoyalScout.svg"},

		# 3. 상급 지휘관 (High Commanders)
		{"name": "GrandGeneral", "hp": 100, "atk": 18, "def": 8, "move": 3, "range": 1, "cost": 100, "icon": "GrandGeneral.svg"},
		{"name": "FieldCommander", "hp": 90, "atk": 18, "def": 7, "move": 3, "range": 1, "cost": 85, "icon": "FieldCommander.svg"},
		{"name": "MountainCommander", "hp": 85, "atk": 18, "def": 7, "move": 3, "range": 1, "cost": 88, "icon": "MountainCommander.svg"},
		{"name": "SiegeCommander", "hp": 85, "atk": 15, "def": 6, "move": 2, "range": 1, "cost": 90, "icon": "SiegeCommander.svg"},
		{"name": "MarshalCavalry", "hp": 95, "atk": 22, "def": 8, "move": 5, "range": 1, "cost": 95, "icon": "MarshalCavalry.svg"},
		{"name": "MarshalInfantry", "hp": 90, "atk": 18, "def": 9, "move": 3, "range": 1, "cost": 92, "icon": "MarshalInfantry.svg"},
		{"name": "MarshalArcher", "hp": 70, "atk": 16, "def": 4, "move": 3, "range": 4, "cost": 93, "icon": "MarshalArcher.svg"},
		{"name": "CaptainDefense", "hp": 95, "atk": 15, "def": 11, "move": 2, "range": 1, "cost": 80, "icon": "CaptainDefense.svg"},
		{"name": "VanguardCaptain", "hp": 85, "atk": 24, "def": 5, "move": 4, "range": 1, "cost": 87, "icon": "VanguardCaptain.svg"},
		{"name": "RearCommander", "hp": 75, "atk": 12, "def": 5, "move": 3, "range": 1, "cost": 75, "icon": "RearCommander.svg"},

		# 4. 엘리트 기병대 (Elite Cavalry)
		{"name": "RoyalHeavyCavalry", "hp": 120, "atk": 26, "def": 11, "move": 5, "range": 1, "cost": 70, "icon": "RoyalHeavyCavalry.svg"},
		{"name": "EliteLancer", "hp": 110, "atk": 28, "def": 9, "move": 5, "range": 1, "cost": 68, "icon": "EliteLancer.svg"},
		{"name": "ArmoredCavalry", "hp": 125, "atk": 22, "def": 12, "move": 4, "range": 1, "cost": 72, "icon": "ArmoredCavalry.svg"},
		{"name": "HorseArcher", "hp": 80, "atk": 18, "def": 4, "move": 6, "range": 4, "cost": 62, "icon": "HorseArcher.svg"},
		{"name": "ScoutCavalry", "hp": 70, "atk": 14, "def": 3, "move": 7, "range": 1, "cost": 58, "icon": "ScoutCavalry.svg"},
		{"name": "ShockCavalry", "hp": 90, "atk": 32, "def": 5, "move": 5, "range": 1, "cost": 65, "icon": "ShockCavalry.svg"},
		{"name": "FlankerCavalry", "hp": 85, "atk": 25, "def": 5, "move": 6, "range": 1, "cost": 64, "icon": "FlankerCavalry.svg"},
		{"name": "PursuitCavalry", "hp": 80, "atk": 24, "def": 4, "move": 6, "range": 1, "cost": 60, "icon": "PursuitCavalry.svg"}, # Spec says 5 move when chasing, giving base 6 for balance or script logic needed
		
		# 5. 정예 보병대 (Elite Infantry)
		{"name": "Infantry", "hp": 60, "atk": 12, "def": 5, "move": 3, "range": 1, "cost": 55, "icon": "Infantry.svg"}, # Royal Infantry in doc but kept generic name
		{"name": "HeavyPikeman", "hp": 70, "atk": 16, "def": 7, "move": 3, "range": 1, "cost": 50, "icon": "HeavyPikeman.svg"},
		{"name": "Greatsword", "hp": 70, "atk": 22, "def": 4, "move": 3, "range": 1, "cost": 52, "icon": "Greatsword.svg"},
		{"name": "BattleAxeman", "hp": 65, "atk": 20, "def": 3, "move": 3, "range": 1, "cost": 53, "icon": "BattleAxeman.svg"},
		{"name": "Javelin", "hp": 50, "atk": 18, "def": 3, "move": 4, "range": 2, "cost": 48, "icon": "Javelin.svg"},
		{"name": "HeavyInfantry", "hp": 90, "atk": 15, "def": 12, "move": 2, "range": 1, "cost": 54, "icon": "HeavyInfantry.svg"},
		{"name": "Mountaineer", "hp": 65, "atk": 16, "def": 6, "move": 3, "range": 1, "cost": 51, "icon": "Mountaineer.svg"},
		{"name": "ShockInfantry", "hp": 55, "atk": 18, "def": 3, "move": 4, "range": 1, "cost": 49, "icon": "ShockInfantry.svg"},

		# 6. 원거리 전력 (Ranged Forces)
		{"name": "Longbowman", "hp": 40, "atk": 15, "def": 2, "move": 3, "range": 6, "cost": 42, "icon": "Longbowman.svg"},
		{"name": "Crossbowman", "hp": 45, "atk": 20, "def": 3, "move": 3, "range": 4, "cost": 45, "icon": "Crossbowman.svg"},
		{"name": "Shortbowman", "hp": 38, "atk": 12, "def": 2, "move": 4, "range": 3, "cost": 38, "icon": "Shortbowman.svg"},
		{"name": "HeavyCrossbow", "hp": 50, "atk": 24, "def": 5, "move": 2, "range": 5, "cost": 47, "icon": "HeavyCrossbow.svg"},
		{"name": "EliteArcher", "hp": 45, "atk": 18, "def": 3, "move": 3, "range": 5, "cost": 50, "icon": "EliteArcher.svg"},
		{"name": "Sniper", "hp": 35, "atk": 30, "def": 1, "move": 3, "range": 7, "cost": 52, "icon": "Sniper.svg"},
		{"name": "SiegeArcher", "hp": 40, "atk": 14, "def": 2, "move": 3, "range": 5, "cost": 44, "icon": "SiegeArcher.svg"},
		{"name": "Slinger", "hp": 30, "atk": 10, "def": 1, "move": 4, "range": 4, "cost": 40, "icon": "Slinger.svg"},

		# 7. 특수 부대 (Special Forces)
		{"name": "Engineer", "hp": 40, "atk": 5, "def": 5, "move": 3, "range": 1, "cost": 35, "icon": "Engineer.svg"},
		{"name": "Scout", "hp": 30, "atk": 8, "def": 1, "move": 6, "range": 1, "cost": 28, "icon": "Scout.svg"},
		{"name": "Assassin", "hp": 50, "atk": 35, "def": 2, "move": 5, "range": 1, "cost": 80, "icon": "Assassin.svg"},
		{"name": "SupplyUnit", "hp": 40, "atk": 2, "def": 2, "move": 3, "range": 1, "cost": 25, "icon": "SupplyUnit.svg"},
		
		# 추가/기타 (Constants, 기존 로직 호환용)
		{"name": "Siege", "hp": 50, "atk": 40, "def": 0, "move": 1, "range": 8, "cost": 90, "icon": "Siege.svg"}, # Catapult
		{"name": "Knight", "hp": 120, "atk": 25, "def": 10, "move": 5, "range": 1, "cost": 70, "icon": "Knight.svg"}, # Generic Knight
		{"name": "Spearman", "hp": 65, "atk": 14, "def": 6, "move": 3, "range": 1, "cost": 50, "icon": "Spearman.svg"}, # Generic Spearman
		{"name": "Axeman", "hp": 65, "atk": 20, "def": 3, "move": 3, "range": 1, "cost": 53, "icon": "Axeman.svg"}, # Generic Axeman
		{"name": "Archer", "hp": 40, "atk": 15, "def": 2, "move": 3, "range": 5, "cost": 42, "icon": "Archer.svg"}, # Generic Archer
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
