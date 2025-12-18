class_name MainMenu
extends Control

# ---------------------------------------------------------
# 메인 메뉴 (Main Menu)
# 게임 시작 시 가장 먼저 보여지는 화면입니다.
# 중세 테마 (Parchment, Dark Wood)를 적용합니다.
# ---------------------------------------------------------

func _ready():
	_setup_ui()

func _setup_ui():
	# 1. 배경 (전체 화면, 어두운 나무 느낌)
	var bg_panel = Panel.new()
	bg_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.1, 0.05, 0.02) # Very Dark Wood
	bg_panel.add_theme_stylebox_override("panel", bg_style)
	add_child(bg_panel)
	
	# 2. 타이틀 (중앙 상단)
	var lbl_title = Label.new()
	lbl_title.text = "Medieval Battlefield"
	lbl_title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	lbl_title.position.y = 100
	lbl_title.add_theme_font_size_override("font_size", 64)
	lbl_title.add_theme_color_override("font_color", Color(0.9, 0.7, 0.2)) # Gold
	lbl_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	lbl_title.add_theme_constant_override("shadow_offset_x", 4)
	lbl_title.add_theme_constant_override("shadow_offset_y", 4)
	bg_panel.add_child(lbl_title)
	
	var lbl_subtitle = Label.new()
	lbl_subtitle.text = "- Tactical Warfare -"
	lbl_subtitle.set_anchors_preset(Control.PRESET_CENTER_TOP)
	lbl_subtitle.position.y = 180
	lbl_subtitle.add_theme_font_size_override("font_size", 24)
	lbl_subtitle.add_theme_color_override("font_color", Color(0.7, 0.6, 0.5))
	bg_panel.add_child(lbl_subtitle)
	
	# 3. 버튼 컨테이너 (중앙)
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.size = Vector2(300, 200)
	# 중앙 정렬을 위해 position 조정은 anchor가 처리함
	vbox.add_theme_constant_override("separation", 20)
	bg_panel.add_child(vbox)
	
	# 버튼 생성
	var btn_start = _create_menu_button("Enter the Battlefield")
	btn_start.pressed.connect(_on_start_pressed)
	vbox.add_child(btn_start)
	
	var btn_exit = _create_menu_button("Exit Game")
	btn_exit.pressed.connect(_on_exit_pressed)
	vbox.add_child(btn_exit)
	
	# 4. 하단 크레딧
	var lbl_credit = Label.new()
	lbl_credit.text = "Ver 0.9.0"
	lbl_credit.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	lbl_credit.position = Vector2(DisplayServer.window_get_size().x - 100, DisplayServer.window_get_size().y - 30)
	lbl_credit.add_theme_color_override("font_color", Color(0.4, 0.3, 0.2))
	bg_panel.add_child(lbl_credit)

func _create_menu_button(text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 60)
	
	# 일반 스타일 (Parchment style)
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(0.8, 0.7, 0.5) 
	style_normal.border_width_bottom = 5
	style_normal.border_color = Color(0.5, 0.4, 0.3)
	style_normal.corner_radius_all = 4
	btn.add_theme_stylebox_override("normal", style_normal)
	
	# 호버 스타일
	var style_hover = style_normal.duplicate()
	style_hover.bg_color = Color(0.9, 0.8, 0.6)
	btn.add_theme_stylebox_override("hover", style_hover)
	
	# 눌림 스타일
	var style_pressed = style_normal.duplicate()
	style_pressed.bg_color = Color(0.6, 0.5, 0.4)
	style_pressed.border_width_bottom = 2
	btn.add_theme_stylebox_override("pressed", style_pressed)
	
	# 폰트 색상 (Dark Brown)
	btn.add_theme_color_override("font_color", Color(0.2, 0.1, 0.05))
	btn.add_theme_font_size_override("font_size", 20)
	
	return btn

func _on_start_pressed():
	# 로비 씬으로 이동
	# 주의: Lobby.gd 만 있고 .tscn 파일이 없을 경우 스크립트 기반 인스턴스화 필요
	# 일반적으로 get_tree().change_scene_to_file("res://scenes/Lobby.tscn") 을 쓰지만,
	# 파일이 없다면 Root Node 교체 방식으로 진행
	
	print("Lobby로 이동 시도...")
	
	# 방법 1: 파일이 있다면
	# get_tree().change_scene_to_file("res://scenes/Lobby.tscn")
	
	# 방법 2: 스크립트로 씬 교체 (현재 프로젝트 상황에 맞춤)
	var lobby = load("res://scripts/Lobby.gd").new()
	# Root에 추가하고 현재 씬 제거하는 복잡한 과정 대신, 
	# 유저에게 "Main 씬을 Lobby로 교체해주세요" 라고 안내하는게 나을 수도 있지만,
	# 여기선 일단 MainMenu 자체를 숨기고 Lobby를 띄우거나 함.
	
	# 가장 깔끔한건 SceneTree를 이용하는 것.
	# 임시로 유저에게 알림만 띄우거나, GameManager를 통해 상태 전환
	
	# 여기서는 Lobby 스크립트를 인스턴스화하여 현재 씬 트리에 붙입니다.
	var root = get_tree().root
	var current_scene = root.get_child(root.get_child_count() - 1)
	
	# 기존 씬 제거
	current_scene.queue_free()
	
	# 새 씬(Lobby) 추가 -> 스크립트만으로는 Control 노드가 아니면 UI가 안나올 수 있음 
	# Lobby.gd가 Control을 상속받도록 되어있는지 확인 필요. (Lobby.gd는 extends Control임)
	root.add_child(lobby)
	get_tree().current_scene = lobby

func _on_exit_pressed():
	get_tree().quit()
