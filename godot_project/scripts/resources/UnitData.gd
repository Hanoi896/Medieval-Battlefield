class_name UnitData
extends Resource

# ---------------------------------------------------------
# 유닛 데이터 리소스 (Unit Data Resource)
# Flyweight 패턴 적용: 유닛의 공유 스탯을 정의합니다.
# 인스펙터에서 .tres 파일로 만들어 쉽게 데이터를 편집할 수 있습니다.
# ---------------------------------------------------------

@export_group("Basic Info")
@export var unit_name: String = "Unknown"
@export var unit_id: int = 0
@export_multiline var description: String = ""

@export_group("Stats")
@export var max_hp: int = 100
@export var attack_power: int = 10
@export var defense: int = 0
@export var move_range: int = 3
@export var attack_range: int = 1
@export var cost: int = 10

@export_group("Visuals")
# 나중에 초상화나 아이콘, 3D 모델 경로 등을 추가할 수 있습니다.
@export var icon: Texture2D
