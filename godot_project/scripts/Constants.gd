class_name Constants
extends Node

# ---------------------------------------------------------
# 지형 코드 정의 (Terrain Legend)
# JSON 데이터의 terrain_legend와 일치해야 합니다.
# ---------------------------------------------------------
const TERRAIN = {
	"PLAIN_0": 0,    # 평지 (기본)
	"PLAIN_1": 1,    # 고지 레벨 1
	"PLAIN_2": 2,    # 고지 레벨 2
	"PLAIN_3": 3,    # 고지 레벨 3
	"PLAIN_4": 4,    # 고지 레벨 4
	"FOREST": 10,    # 숲 (방어 보너스, 기병 이동 페널티)
	"WATER": 20,     # 물 (이동 불가)
	"SHALLOWS": 21,  # 여울 (방어 페널티)
	"BRIDGE": 30,    # 다리
	"MOUNTAIN": 40,  # 산맥 (이동/시야 차단)
	"WALL": 50,      # 성벽
	"GATE": 51,      # 성문
	"RUBBLE": 52     # 잔해 (파괴된 성벽)
}

# ---------------------------------------------------------
# 이동 비용 (Movement Cost)
# 유닛이 해당 타일을 지나갈 때 소모되는 행동력입니다.
# ---------------------------------------------------------
const MOVE_COST = {
	TERRAIN.PLAIN_0: 1,
	TERRAIN.PLAIN_1: 1,
	TERRAIN.PLAIN_2: 1,
	TERRAIN.PLAIN_3: 1,
	TERRAIN.PLAIN_4: 1,
	TERRAIN.FOREST: 2,
	TERRAIN.WATER: 99,   # 이동 불가
	TERRAIN.SHALLOWS: 2,
	TERRAIN.BRIDGE: 1,
	TERRAIN.MOUNTAIN: 99, # 이동 불가
	TERRAIN.WALL: 99,    # 이동 불가
	TERRAIN.GATE: 1,
	TERRAIN.RUBBLE: 2    # 잔해는 이동 가능하되 비용 높음
}

# ---------------------------------------------------------
# 타일 크기 (Tile Size)
# ---------------------------------------------------------
const TILE_WIDTH = 64
const TILE_HEIGHT = 64
