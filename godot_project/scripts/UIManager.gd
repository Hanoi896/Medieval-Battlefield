class_name UIManager
extends Control

# ---------------------------------------------------------
# UI 매니저 (UI Manager)
# 유닛 정보 표시 및 멀티플레이 버튼 이벤트 처리
# ---------------------------------------------------------

signal on_btn_move_clicked
signal on_btn_attack_clicked
signal on_btn_host_clicked
signal on_btn_join_clicked(address)

@onready var lbl_unit_name 
@onready var lbl_hp
@onready var lbl_turn
@onready var line_edit_ip 

var popup_game_over: Panel

func _ready():
	# UI 리스타일링 (Medieval Theme)
	_setup_medieval_style()
	
	# Connect signals (existing logic)
	# (노드가 코드 생성으로 바뀌었으므로 시그널 연결 방식도 변경 필요할 수 있음)
	# 여기서는 기존 노드가 있다고 가정하되, 스타일만 덮어씌우는 방식 or 
	# 코드로 노드를 생성하는 방식 중 '코드 생성'으로 전면 교체합니다.

func _setup_medieval_style():
	# 기존 노드 제거 (만약 에디터에서 만들었다면)
	for child in get_children():
		child.queue_free()
	
	# 1. 상단 턴 정보 패널 (Parchment Scrol style)
	var panel_top = Panel.new()
	panel_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel_top.position.y = 20
	panel_top.size.y = 60
	_apply_parchment_style(panel_top)
	add_child(panel_top)
	
	lbl_turn = Label.new()
	lbl_turn.text = "Turn 1"
	lbl_turn.set_anchors_preset(Control.PRESET_CENTER)
	lbl_turn.add_theme_color_override("font_color", Color(0.2, 0.1, 0.0))
	lbl_turn.add_theme_font_size_override("font_size", 24)
	panel_top.add_child(lbl_turn)
	
	# 2. 하단 유닛 정보 패널 (Dark Wood style)
	var panel_bottom = Panel.new()
	panel_bottom.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel_bottom.position = Vector2(20, -150)
	panel_bottom.size = Vector2(300, 130)
	_apply_wood_style(panel_bottom)
	add_child(panel_bottom)
	
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 15; vbox.offset_top = 15
	panel_bottom.add_child(vbox)
	
	lbl_unit_name = Label.new()
	lbl_unit_name.text = "No Selection"
	lbl_unit_name.add_theme_font_size_override("font_size", 20)
	lbl_unit_name.add_theme_color_override("font_color", Color(1, 0.9, 0.8)) # Gold Text
	vbox.add_child(lbl_unit_name)
	
	lbl_hp = Label.new()
	lbl_hp.text = "HP: -- / --"
	vbox.add_child(lbl_hp)
	
	# 3. 우측 하단 액션 버튼
	var btn_move = _create_medieval_button("Move", Vector2(100, 40))
	btn_move.position = Vector2(DisplayServer.window_get_size().x - 120, DisplayServer.window_get_size().y - 120)
	btn_move.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT) # Anchor fix needed logic
	btn_move.pressed.connect(_on_btn_move_pressed)
	add_child(btn_move)

# 스타일 헬퍼 함수
func _apply_parchment_style(node: Control):
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.9, 0.85, 0.7) # Parchment
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.4, 0.3, 0.2)
	node.add_theme_stylebox_override("panel", style)

func _apply_wood_style(node: Control):
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.25, 0.15, 0.05) # Dark Wood
	style.border_width_all = 3
	style.border_color = Color(0.6, 0.5, 0.2) # Gold Border
	style.corner_radius_all = 5
	node.add_theme_stylebox_override("panel", style)

func _create_medieval_button(text: String, size: Vector2) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = size
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.3, 0.1, 0.1) # Royal Red
	style.border_width_bottom = 4
	style.border_color = Color(0.1, 0.0, 0.0)
	btn.add_theme_stylebox_override("normal", style)
	return btn
	
func show_game_over_popup(msg: String):
	if popup_game_over: popup_game_over.queue_free()
	
	popup_game_over = Panel.new()
	popup_game_over.set_anchors_preset(Control.PRESET_CENTER)
	popup_game_over.size = Vector2(400, 200)
	_apply_wood_style(popup_game_over)
	add_child(popup_game_over)
	
	var lbl = Label.new()
	lbl.text = msg
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	lbl.position.y = 50
	lbl.add_theme_font_size_override("font_size", 30)
	popup_game_over.add_child(lbl)
	
	var btn_ok = _create_medieval_button("Return to Title", Vector2(150, 40))
	btn_ok.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	btn_ok.position.y = 130
	# btn_ok.pressed.connect( ... ) # Title logic needed
	popup_game_over.add_child(btn_ok)


# 유닛 정보 갱신
func update_unit_info(unit: Unit):
	if unit == null:
		lbl_unit_name.text = "선택된 유닛 없음"
		lbl_hp.text = "-"
		return
		
	lbl_unit_name.text = unit.unit_name
	lbl_hp.text = "HP: %d / %d" % [unit.current_hp, unit.max_hp]

# 턴 라벨 설정
func set_turn_label(text: String):
	if lbl_turn:
		lbl_turn.text = text

# ---------------------------------------------------------
# 버튼 이벤트 연결 (에디터 시그널 or 코드 연결)
# ---------------------------------------------------------
func _on_btn_move_pressed():
	emit_signal("on_btn_move_clicked")

func _on_btn_attack_pressed():
	emit_signal("on_btn_attack_clicked")

func _on_btn_host_pressed():
	emit_signal("on_btn_host_clicked")

func _on_btn_join_pressed():
	var ip = "127.0.0.1"
	if line_edit_ip:
		ip = line_edit_ip.text
	emit_signal("on_btn_join_clicked", ip)
