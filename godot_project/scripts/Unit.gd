class_name Unit
extends Node3D

# ---------------------------------------------------------
# 유닛 기본 클래스 (Unit Base Class)
# 모든 유닛(보병, 기병, 궁병 등)의 부모 클래스입니다.
# 공통적인 스탯, 이동, 전투 로직을 담당합니다.
# ---------------------------------------------------------

# 시그널 정의 (이벤트)
signal unit_moved(unit, old_pos, new_pos)
signal unit_damaged(unit, amount, current_hp)
signal unit_died(unit)

# ---------------------------------------------------------
# 유닛 데이터 (Data)
# ---------------------------------------------------------
@export var data: UnitData # 리소스로 데이터 분리
@export var owner_id: int = 0 # 소유자 플레이어 ID

# 런타임 변수
var current_hp: int = 100

# ---------------------------------------------------------
# 위치 정보
# ---------------------------------------------------------
var grid_x: int = -1
var grid_y: int = -1

# 이동 애니메이션용 트윈
var _move_tween: Tween

# ---------------------------------------------------------
# 초기화
# ---------------------------------------------------------
func initialize(_data: UnitData, _owner_id: int):
	data = _data
	owner_id = _owner_id
	if data:
		current_hp = data.max_hp
		name = data.unit_name # 노드 이름 변경
		_update_visual(data.icon)

func _update_visual(icon_texture: Texture2D):
	# Sprite3D 노드 찾기 또는 생성
	var sprite = get_node_or_null("Sprite3D")
	if not sprite:
		sprite = Sprite3D.new()
		sprite.name = "Sprite3D"
		sprite.pixel_size = 0.01 # 크기 조절
		sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED # 항상 카메라 보기
		add_child(sprite)
	
	if icon_texture:
		sprite.texture = icon_texture
	else:
		# 텍스처가 없을 경우 기본 Placeholder (Godot 아이콘 등)
		pass

func _ready():
	# 데이터가 인스펙터에서 할당되었을 경우 대비
	if data:
		if current_hp == 0:
			current_hp = data.max_hp
		_update_visual(data.icon)

	# 3D 모델(Sprite3D or Mesh)이 없으면 경고
	if get_child_count() == 0:
		print("경고: 유닛 시각적 노드(Sprite3D/Mesh)가 없습니다 - " + str(name))

# ---------------------------------------------------------
# 이동 로직
# ---------------------------------------------------------
# 특정 격자 좌표로 즉시 배치 (애니메이션 없음)
func set_grid_position(x: int, y: int):
	grid_x = x
	grid_y = y
	# 초기화 로직 (필요시)

# 월드 위치로 부드럽게 이동 (RPC 동기화 포함)
func move_to_grid(new_x: int, new_y: int, grid_manager: GridManager):
	# 내 컴퓨터(로컬)에서만 권한 체크 없이 일단 실행하고 타인에게 알림
	_perform_move(new_x, new_y, grid_manager)
	rpc("sync_move", new_x, new_y)

# 실제 이동 로직 (로컬 + 원격 호출)
@rpc("any_peer", "call_remote")
func sync_move(new_x: int, new_y: int):
	# Singleton 혹은 고정 경로를 통해 GridManager 참조
	var grid_manager = get_node("/root/Main/GridManager") 
	if grid_manager:
		_perform_move(new_x, new_y, grid_manager)

# 내부 이동 처리
func _perform_move(new_x: int, new_y: int, grid_manager: GridManager):
	var old_pos = Vector2i(grid_x, grid_y)
	
	grid_x = new_x
	grid_y = new_y
	
	var target_pos_3d = grid_manager.grid_to_world(new_x, new_y)
	
	if _move_tween:
		_move_tween.kill()
	
	_move_tween = create_tween()
	_move_tween.tween_property(self, "position", target_pos_3d, 0.3).set_trans(Tween.TRANS_SINE)
	
	emit_signal("unit_moved", self, old_pos, Vector2i(new_x, new_y))

# ---------------------------------------------------------
# 전투 로직
# ---------------------------------------------------------
# 데미지 받음
func take_damage(amount: int):
	# 방어력 적용 (단순 차감 공식 예시)
	var def = 0
	if data:
		def = data.defense
	var final_damage = max(1, amount - def)
	current_hp -= final_damage
	
	emit_signal("unit_damaged", self, final_damage, current_hp)
	var u_name = data.unit_name if data else "Unknown"
	print(u_name + " 피격: " + str(final_damage) + " 데미지 (남은 HP: " + str(current_hp) + ")")
	
	if current_hp <= 0:
		die()

# 사망 처리
func die():
	emit_signal("unit_died", self)
	var u_name = data.unit_name if data else "Unknown"
	print(u_name + " 사망!")
	# 사망 시 게임 매니저에 알림
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager:
		game_manager.on_unit_died(self)
	
	# 애니메이션 재생 후 queue_free() 등 처리
	queue_free()

# 공격 (대상 유닛에게 데미지 전달) 혹은 지형 파괴
# target_unit이 있으면 유닛 공격, 없으면 좌표 기반 지형 공격( Siege )
func attack(target_unit: Unit, target_x: int = -1, target_y: int = -1):
	# 1. 유닛 공격
	if target_unit:
		var u_name = data.unit_name if data else "Unknown"
		var t_name = target_unit.data.unit_name if target_unit.data else "Unknown"
		print(u_name + " 공격 -> " + t_name)
		
		var base_atk = 10
		if data:
			base_atk = data.attack_power
		
		# (기존 데미지 계산 로직 유지)
		# ... (중략)
		
		_perform_unit_attack(target_unit, base_atk, u_name, t_name)

	# 2. 지형 공격 (공성)
	elif target_x != -1 and target_y != -1:
		if _is_in_range(target_x, target_y):
			if data and "Catapult" in data.unit_name:
				var grid_manager = get_node("/root/Main/GridManager")
				if grid_manager:
					grid_manager.destroy_terrain(target_x, target_y)
			else:
				print("공성 유닛만 성벽을 공격할 수 있습니다.")
		else:
			print("사거리 밖입니다! (거리: " + str(_calculate_distance(target_x, target_y)) + ", 사거리: " + str(data.attack_range) + ")")

func _perform_unit_attack(target_unit, base_atk, u_name, t_name):
	# 사거리 체크
	if not _is_in_range(target_unit.grid_x, target_unit.grid_y):
		print("공격 실패: 사거리 밖입니다.")
		return

	# ... (기존 상성/지형 보너스 로직 이동)
	var multiplier = 1.0
	var my_type = _get_unit_type(data.unit_name)
	var target_type = _get_unit_type(target_unit.data.unit_name)
	
	if my_type == "Cavalry" and target_type == "Archer": multiplier += 0.3
	elif my_type == "Spearman" and target_type == "Cavalry": multiplier += 0.5
	elif my_type == "Archer" and target_type == "Spearman": multiplier += 0.3
	
	# 방향 보너스
	var dx = target_unit.grid_x - grid_x
	var dy = target_unit.grid_y - grid_y
	
	# 지형 보너스
	var grid_manager = get_node("/root/Main/GridManager")
	if grid_manager:
		var my_h = _get_height(grid_manager, grid_x, grid_y)
		var target_h = _get_height(grid_manager, target_unit.grid_x, target_unit.grid_y)
		
		# 고지대 보너스
		if my_h > target_h: multiplier += 0.1 * (my_h - target_h)
		elif my_h < target_h: multiplier -= 0.1 * (target_h - my_h)
		
		# 숲 방어 보너스 (상대방 위치)
		var terrain = grid_manager.get_terrain_at(target_unit.grid_x, target_unit.grid_y)
		if terrain == 10: # Forest
			multiplier -= 0.2
	
	var final_atk = int(base_atk * max(0.1, multiplier))
	
	print(u_name + " 공격(x" + str(multiplier) + ") -> " + t_name + " : " + str(final_atk))
	target_unit.take_damage(final_atk)
	
	# 반격(Counter-Attack) 로직
	# 대상이 살아있고, 내가 대상의 사거리 내에 있다면 반격
	if target_unit.current_hp > 0:
		if target_unit._is_in_range(grid_x, grid_y):
			print(">> " + t_name + " 반격!")
			# 반격은 기본 데미지의 50%
			var counter_atk = int(target_unit.data.attack_power * 0.5)
			take_damage(counter_atk)

# 유틸리티: 사거리 체크 (Manhattan Dist or Chebyshev? SRPG는 보통 Manhattan)
func _calculate_distance(tx: int, ty: int) -> int:
	return abs(grid_x - tx) + abs(grid_y - ty)

func _is_in_range(tx: int, ty: int) -> bool:
	if not data: return false
	var dist = _calculate_distance(tx, ty)
	return dist <= data.attack_range



func _get_unit_type(u_name: String) -> String:
	if "Knight" in u_name or "Cavalry" in u_name or "Lancer" in u_name: return "Cavalry"
	if "Archer" in u_name or "Bow" in u_name or "Sniper" in u_name: return "Archer"
	if "Speur" in u_name or "Spear" in u_name or "Pikeman" in u_name: return "Spearman"
	return "Infantry"

func _get_height(gm, x, y) -> int:
	var t = gm.get_terrain_at(x, y)
	if t >= 1 and t <= 4: return t # Hills 1~4
	return 0

