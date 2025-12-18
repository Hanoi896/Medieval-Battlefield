class_name CameraController
extends Node3D

# ---------------------------------------------------------
# 자유 시점 카메라 컨트롤러 (Free Camera Controller)
# RTS 스타일의 카메라 조작을 제공합니다.
# 기능: WASD 이동, 마우스 휠 줌, 마우스 우클릭 회전
# ---------------------------------------------------------

# 설정 변수 (Inspector에서 조절 가능)
@export var move_speed: float = 10.0      # 이동 속도
@export var fast_move_multiplier: float = 2.5 # Shift키 투르면 빨라지는 배율
@export var zoom_speed: float = 2.0       # 줌 속도
@export var min_zoom: float = 5.0         # 최소 줌 (가까이)
@export var max_zoom: float = 50.0        # 최대 줌 (멀리)
@export var rotate_sensitivity: float = 0.005 # 회전 민감도

# 내부 변수
var _current_zoom: float = 20.0
var _target_zoom: float = 20.0
var _is_rotating: bool = false
var _rotation_x: float = -45.0 # 초기 각도 (위에서 아래로 45도)
var _rotation_y: float = 0.0

# 노드 참조
@onready var camera_socket = $CameraSocket # 카메라가 달릴 붐(Boom) 역할
@onready var camera = $CameraSocket/Camera3D

func _ready():
	# 만약 씬에 자식 노드가 없다면 코드로 생성 (편의성)
	if not has_node("CameraSocket"):
		_setup_camera_nodes()
	_update_camera_transform()

func _process(delta):
	_handle_movement(delta)
	_handle_zoom(delta)
	_handle_rotation(delta)

func _unhandled_input(event):
	# 마우스 휠 줌
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_target_zoom = clamp(_target_zoom - zoom_speed, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_target_zoom = clamp(_target_zoom + zoom_speed, min_zoom, max_zoom)
		
		# 마우스 우클릭 회전 시작/종료
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_is_rotating = event.pressed
			if _is_rotating:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# 마우스 이동 (회전 처리)
	if event is InputEventMouseMotion and _is_rotating:
		_rotation_y -= event.relative.x * rotate_sensitivity
		_rotation_x -= event.relative.y * rotate_sensitivity
		_rotation_x = clamp(_rotation_x, -90.0, -10.0) # 수직 각도 제한 (-90=수직, -10=수평에 가까움)

# WASD 이동 처리
func _handle_movement(delta):
	var direction = Vector3.ZERO
	
	# 현재 카메라가 바라보는 Y축 회전 방향 기준으로 앞/뒤/좌/우 계산
	var forward = Vector3.FORWARD.rotated(Vector3.UP, _rotation_y)
	var right = Vector3.RIGHT.rotated(Vector3.UP, _rotation_y)
	
	if Input.is_key_pressed(KEY_W):
		direction += forward
	if Input.is_key_pressed(KEY_S):
		direction -= forward
	if Input.is_key_pressed(KEY_A):
		direction -= right
	if Input.is_key_pressed(KEY_D):
		direction += right
		
	var speed = move_speed
	if Input.is_key_pressed(KEY_SHIFT):
		speed *= fast_move_multiplier
		
	position += direction.normalized() * speed * delta

# 줌 부드럽게 처리
func _handle_zoom(delta):
	_current_zoom = lerp(_current_zoom, _target_zoom, delta * 5.0)
	if camera_socket:
		# 카메라 소켓의 Z축(뒤쪽)으로 거리를 벌려서 줌 구현
		camera.position.z = _current_zoom

# 회전 처리
func _handle_rotation(delta):
	rotation.y = lerp_angle(rotation.y, _rotation_y, delta * 10.0)
	
	if camera_socket:
		camera_socket.rotation.x = lerp_angle(camera_socket.rotation.x, deg_to_rad(_rotation_x), delta * 10.0)

# 씬에 필수 노드가 없을 경우 동적 생성
func _setup_camera_nodes():
	camera_socket = Node3D.new()
	camera_socket.name = "CameraSocket"
	add_child(camera_socket)
	
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera_socket.add_child(camera)
	
	# 초기 위치 설정
	camera.position.z = _current_zoom
	camera_socket.rotation_degrees.x = _rotation_x

func _update_camera_transform():
	# 초기값 강제 동기화
	_target_zoom = _current_zoom
	_rotation_y = rotation.y
	_rotation_x = camera_socket.rotation_degrees.x if camera_socket else -45.0
